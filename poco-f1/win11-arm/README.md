# POCO F1（beryllium）刷 Windows 11 on ARM 23H2 — 折腾档案

- 设备：Xiaomi POCO F1（beryllium / SDM845 / 天马屏 + 新思 Novatek 触控），fastboot serial `2b8c9438`
- 系统：Windows 11 23H2（build 22631）ARM64 专业版 zh-CN，hostname `WIN11ONPOCOF1`
- 状态：**重灌成功、可远程完全操作**；触控需电源策略锁死防假睡（见 docs/03）
- 记录时间：2026-11-29（覆盖 2026-10-27 首刷 → 11-29 重灌 + 排险全过程）
- 凭据：WinRM 密码不写入仓库；运行脚本前设 `WINRM_PASSWORD` 环境变量。

> 铁律一：**UI 只认真机屏幕**。WoA 上设备管理器显示 `OK` 不等于事件真的送到指尖。
> 铁律二：**绝不再用 AME / Atlas 精简**。10-27 的崩溃就是它埋的雷。
> 铁律三：**WoA 上不碰 DISM / WinSxS 清理**。DISM 永久挂死有前科。

## 目录

```
poco-f1/win11-arm/
├── README.md                      ← 本页：状态、时间线、结论
├── docs/
│   ├── 00-版本选型-23H2为何是甜点.md   ← 23H2 vs 24H2 vs Win10 取舍
│   ├── 01-重灌全过程.md               ← 快路失败 → 格式化 → wimlib 展开 → 切 UEFI
│   ├── 02-WinRM远程通道.md            ← SSH 装不上，WinRM 等价替代（含踩坑）
│   ├── 03-触控假睡与电源锁死.md        ← nvt-ts 熄屏假睡排查链与根治法
│   ├── 04-体检与轻量化.md             ← 空间/内存/驱动三本账 + 低风险优化
│   └── 05-镜像清单与出处.md           ← 所有镜像的 SHA256 与上游出处署名
├── scripts/woa_probe.py           ← WinRM 只读体检脚本（可复用）
├── scripts/winrm_run.py           ← WinRM 远程命令最小客户端（可复用）
├── logs/SHA256SUMS.txt            ← 镜像校验清单（与 docs/05 一致）
└── （镜像二进制走 Releases，不进仓库）
```

镜像（boot/UEFI/驱动/installer）一律走 Release，不进仓库：
[`poco-f1-win11arm-images-v1`](https://github.com/tomcat080/post80s-uncle/releases/tag/poco-f1-win11arm-images-v1)

展示线（Cloud 生成的只读记录页）：[zhengba-lab.pages.dev/#p/poco-f1](https://zhengba-lab.pages.dev/#p/poco-f1)

## 状态

| 能力 | 状态 | 说明 |
|---|---|---|
| 进桌面 | ✅ | 2026-11-29 重灌 23H2 后 UEFI 引导正常 |
| 远程操作（WinRM 5985） | ✅ | `woa/<WINRM_PASSWORD>` + basic 认证；实测 `run_ps` status 0 |
| SSH 22 | ❌ | WoA 上装不上（`0x800F0954`），WinRM 是等价替代 |
| 触控（熄屏唤醒后） | ⚠️→✅ | `nvt-ts` 假睡老坑；靠电源策略锁死触发条件根治（代价：常亮） |
| C 盘空间 | ✅ | 93.1 G / 已用 34.7 G / 剩 58.5 G（63% 空闲） |
| 内存 | ⚠️ 可用但紧 | 5.57 G 物理，优化后剩约 1.2 G；pagefile 只用了 140 M |
| 驱动 | ✅ | 106 个 oem inf 全装好，仅 1 个无害黄叹号（Trusted Runtime err31） |
| 精简 | ⛔ 禁用 | 10-27 AME/Atlas 精简导致崩溃，重灌后全程未碰 |

## 时间线

| 日期 | 进展 | 结论 |
|---|---|---|
| 10-27 | 首刷 23H2 成功，远程管控打通；当晚跑 Atlas v0.4.0 精简 | 内存 4.15 G→1.47 G，但 DISM 挂死 + Defender 被端 → 埋雷 |
| 10-27 之后 | "精简完整个系统崩溃" | 判定 AME 是病根，发誓不再用 |
| 11-28 | 手机下载 `-cn` 版 installer（730 MB） | 内置中文版本名，10-27 的补丁作废 |
| 11-29 上午 | 快路：boot 刷回天马 23H2 UEFI → 卡 UEFI 转圈 | UEFI 没问题，win 分区被精简污染是病根 |
| 11-29 中午 | 格式化 win → 脚本重灌 → wimlib 展开 ESD 196501 文件 → 切 23H2 UEFI | 全新干净系统起来了 |
| 11-29 12:07 | WinRM 通道打通（脚本拉了 5 版） | `R` 是 `Invoke-History` 别名坑反泄露情报 |
| 11-29 12:15 | 体检 + 低风险三件套优化 | 禁 OneDrive 自启、停遥测、退向日葵进程 |
| 11-29 14:00 | 触控假睡排查：软手段用尽 → 冷重启 ×2 → 电源锁死 | 掐断"熄屏"触发条件，触控稳住 |

## 三条硬结论

1. **刷机包别认错仓库**：实际用的是 `Kumar-Jy/Windows-in-PocoF1-Without-PC`（WOAFlasher/WinInstaller 系）；`n00b69/woa-beryllium` 是官方向导文档，不是安装包。
2. **23H2 是功能甜点，24H2 是坑**：24H2 上 SD 卡、重力旋转、睡眠后触控三处硬伤（edk2-msm #315 / WOA-Drivers #50），且 F1 的 SDM845 吃不到 Prism 加速红利。Win10 ARM 更差（x64 模拟从未正式支持）。
3. **触控假睡：掐触发比修驱动管用**。Novatek `nt36xxx` 是内核态 PnP 驱动，`Stop-Service` 停不下来、设备 disable/enable 只是摘挂牌。与其修假睡，不如 `standby=0` + `monitor-timeout=0` + `PBUTTONACTION=0` 让"熄屏"永不发生。

## 下一步（按优先级）

1. 若哪天要恢复熄屏/睡眠（比如改电池用），先解决 `nvt-ts` 假睡根因：查社区 FocalTech 驱动替换或睡眠前关 digitizer 的方案（23H2 上仍是猴子功夫）。
2. 重灌后账号 `woa` 的 WinRM basic 认证重启仍在（已验证持久化），但 IP 是 DHCP 拿的 `172.16.12.21`——若要当常驻小服务器，建议配静态租约。
3. 大镜像（ESD 5.9 G、installer 730 MB、驱动包 373 MB）不进 GitHub，见 docs/05 的出处表；本地冷备在 Mac 工作区。

## 出处署名

| 组件 | 出处 |
|---|---|
| 刷机包 / installer / GPT 修复脚本 | [Kumar-Jy/Windows-in-PocoF1-Without-PC](https://github.com/Kumar-Jy/Windows-in-PocoF1-Without-PC) |
| 分区指南 / 双系统 / woa-helper | [n00b69/woa-beryllium](https://github.com/n00b69/woa-beryllium) |
| UEFI / 驱动移植 | TAOcroatia 等社区贡献（随 installer 打包） |
| 面板适配 | Tianma 屏 + Novatek `nt36xxx` 触控 |
| 24H2 坑点依据 | edk2-msm #315、WOA-Drivers #50、tri-boot 指南 |
| 通用折腾参考 | [司徒大哥教学站](https://steward-fu.github.io/website/index.htm) |

# iPad mini 2（iPad4,4 / j85ap）

- **SoC**：Apple A7（CPID 0x8960 / BDID 0x0a）
- **ECID**：hex `0x6f44b985650`（十进制 7646310061648）
- **UDID/SN**：`944ddefc587fb729f669c2d1f4cc572abda2098f`
- **WiFi MAC**：`54:e4:3a:d3:10:c9`
- **容量**：128G
- **当前系统**：iOS **12.5.8 (16H88)**，ActivationState 仍为 `Unactivated`

## 方向索引

| 方向 | 状态 | 记录 |
|---|---|---|
| 10.3.3 在线降级 | **判死**：原装 SEP TSS 拒、futurerestore 多次失败，已确认放弃 | 历史记录，未入本仓库 |
| 12.5.8 绕激活进桌面 | **已进桌面**（2026-12-15） | [activation-bypass/README.md](activation-bypass/README.md) |
| 未激活机装软件（AppSync + 手动 ipa） | **已跑通**（2026-12-15，Delta v1.4 实测进入游戏扫描界面） | [software-install.md](software-install.md) |
| WiFi SSH 脱离 USB | **已通**（dropbear `-p 22` 独立进程，会被系统内存回收杀掉，用恢复脚本重起） | [scripts/](scripts/) |
| 重启回滚一键恢复 | **脚本交付**（Mac 版 11/11 实测 + 设备端免电脑版） | [scripts/ipad2_restore.sh](scripts/ipad2_restore.sh) |
| SMB 网络盘常驻 LaunchDaemon | 待做（原目标后半段） | — |

## 两条硬结论

1. **真激活走不通**：`albert.apple.com/deviceservices/drmHandshake` 对这台机器固定返回 **HTTP 500 Internal Server Error**（端点本身健康，空 plist 会正常回 400），命令行 `ideviceactivation`、Finder、走本地代理换出口 IP 三种方式全部失败 → 只能绕过激活门卫。
2. **绕过要连过三道门卫**，其中门卫②的数据源是死结（必须 patch 二进制），详见 [activation-bypass](activation-bypass/README.md)。

## 重启回滚与恢复

- **回滚现象**：完整关机重启后三件套全丢——`Setup.app` 复活、SpringBoard 偏移 `0x37b2a0` 还原为 `d6 02 00 34`、ForceNoBuddy plist 消失（挂载为 union 层，写入疑似进内存层）。
- **不回滚的操作**：`launchctl reboot userspace`（已验证扛住）。
- **恢复方式**：
  - 有电脑 + USB：`bash ipad2_restore.sh`（Mac 版，11/11 项实测通过）
  - 只有设备能 SSH（WiFi 22 活着时）：`bash /var/mobile/restore.sh`（设备端版，只用 `/binpack` 自带工具）
- **WiFi dropbear(22) 局限**：`nohup` 独立进程、无 launchd 保护，可能被 Jetsam 内存回收杀掉；binpack 的 launchd plist 只读且只绑 `127.0.0.1`，改不了。22 死了就插 USB 跑一次恢复脚本。

## 装软件路线（详见 software-install.md）

- **lockdown 死路**：`/var/db/lockdown/` 为空 → `Invalid HostID (-21)` → `ideviceinstaller` / `ideviceinfo` 全部不可用（与 Apple ID 登录失败同源）。
- **可行路径**：手动安装（`/Applications` + metadata plist + `uicache -p`）+ AppSync Unified 116.0（GitHub release deb，akemi 源已死）。
- **实战结果**：Delta v1.4 可玩；Delta v1.6 不兼容 iOS 12（chained fixups 是 iOS 14+ 二进制格式，`MinimumOSVersion=14.0`）。
- **越狱工具盘点**（iOS 12.5.8 / A7）：checkra1n 0.12.4（当前，半 tethered 要电脑）、unc0ver（11.0–14.8）、Chimera（12.0–12.5.8）——后两者 semi-untethered，重启后点 app 即可重越，免电脑，是下一步探索方向。

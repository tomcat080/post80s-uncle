# 红米 6 Pro（sakura）刷 Ubuntu Touch 全记录

> 设备代号 `sakura` · 序列号 `56a49c309905` · 骁龙 625（MSM8953）· A-only · **BL 已解锁**
> 记录时间：2026-12-30 · 状态：**Ubuntu Touch v0.1-alpha 已进系统，adb + SSH 打通**

从 fastboot 状态开始，把一台红米 6 Pro 刷成 Ubuntu Touch 小主机。本文按时间线记录关键操作、踩过的坑与回滚方法。同网段还有一台跑 Ubuntu Touch 的 Moto G5S Plus（sanders），两台对比见文末。

---

## 一、设备档案

| 项目 | 值 |
|---|---|
| 型号 / 代号 | 红米 6 Pro / `sakura`（印度版 vendor 为 `sakura_india`） |
| 序列号 | `56a49c309905`（fastboot / adb 一致） |
| SoC | 骁龙 625，8× Cortex-A53（与 sanders / potter 同芯） |
| 分区 | A-only；system 分区仅 ~3G，**装不下 3.3G 的 UT rootfs** |
| Bootloader | 已解锁（fastboot 可直接 flash） |
| 刷前系统 | 中国版 MIUI `V12.0.1.0.PDICNXM`（vendor fingerprint `xiaomi/sakura/sakura:9/...`） |
| 当前系统 | **Ubuntu Touch v0.1-alpha**（Ubuntu 24.04.5 / Halium 9 / 内核 3.18.120-halium） |
| 根分区 | rootfs.img **loop 挂载在 /userdata**（`/dev/loop0`，3.9G，用 73%） |
| 网络 | WiFi DHCP（IP 会漂）· 当前 `172.16.11.42/21` |
| SSH | `ssh phablet@172.16.11.42` 免密（Mac `~/.ssh/id_ed25519.pub` 已装入 authorized_keys） |
| sudo 密码 | `tom667613`（锁屏密码） |

## 二、移植出处（已署名，不掠人之美）

- **原始移植**：https://gitlab.com/xiaomi-redmi-6-pro/xiaomi-sakura （作者 prasanth_j，独立社区移植，**非 UBports 官方端口**）
- **唯一 release**：`v0.1-alpha`（2026-12-04 发布，4 个资产：boot.img / recovery.img / userdata.img.xz 等）
- **上游状态**：提交停在 2026-11-28，发布后一个月零提交——**发版即巅峰的一锤子买卖，无 OTA，更新=重刷清 userdata**
- SHA256（release 附带）：boot `7ab47068...62606` / recovery `44885b4b...b5ed` / userdata `baa84d21...cb2f`（本机实测全部通过）

## 三、刷入过程时间线

### 1. fastboot 刷三件套

```bash
fastboot flash boot boot.img
fastboot flash recovery recovery.img
fastboot flash userdata userdata.img    # ⚠️ 触发 anti-rollback，见坑1
```

- **坑 1：`fastboot flash userdata` 报 `rollback version downgrade`**
  - 解法：先 `fastboot flash antirbpass recovery.img`（**必须是带 AVB footer 的真实镜像，全零 dummy 会被拒**），再正常 flash。
  - vendor 分区后来重刷时同样报 rollback，**同一解法复用成功**。
- **坑 2：fastboot 协议间歇卡死**（数据传完不返回）
  - 唯一解法 = **物理拔插 USB**，本次共发生 2 次。
- **坑 3：userdata 第 7 块耗时 483 秒**
  - 看门狗须 ≥600s；中途 kill fastboot 会楔死协议，只能拔插重来。

### 2. 首启 / 二启均卡 Redmi logo —— 根因定位

recovery 取证路径：
- `ls /cache` 初看"缺 rootfs.img"是**挂载视图过期**（内核日志有 `EXT4-fs: recovery complete`），umount 重挂载后 rootfs.img / android-rootfs.img / Halium 目录全套齐全，dd 原始块与 fs 视图一致——文件系统健康。
- **真正根因**：chroot rootfs 读 `system.journal` + 对比 vendor 分区 `build.prop`——
  - 设备 vendor = **中国版** `xiaomi/sakura/sakura:9/.../V12.0.1.0.PDICNXM`
  - UT release 硬性要求 **印度版** `xiaomi/sakura_india/sakura_india:9/PKQ1.180917.001/V12.0.4.0.PDMMIXM`
- 次级线索：内核日志 `Failed to mount /dev/binderfs`。

### 3. vendor 换底（成功点亮的关键）

1. 下载源：小米官方 bigota CDN 全 403 → 改用**官方 OTA 对象存储**（支持 Range）：
   `https://bkt-sgp-miui-ota-update-alisgp.oss-ap-southeast-1.aliyuncs.com/V12.0.4.0.PDMMIXM/miui_HM6ProINGlobal_V12.0.4.0.PDMMIXM_ad48898cf1_9.0.zip`（1957965602 字节）
2. 远程 ZIP Range 定位 `vendor.new.dat.br`（数据偏移 1555719529，长 335671280，method=0 无压缩）
3. 8 线程并行下载（均速 ~4.6MiB/s）→ `pip install brotli` 解压（**user site 被禁，须全局装**）
4. 按 `vendor.transfer.list`（version 4，202204 块，行内逗号分隔 `new 6,0,73,...`）重建 raw ext4 → `img2simg` 转稀疏
5. 刷入：
   ```bash
   fastboot flash antirbpass recovery.img     # 又报 rollback，先过 anti-rollback
   fastboot flash vendor vendor-V12.0.4.0.PDMMIXM.img   # 两块 sparse，48.6s，rc=0
   fastboot reboot
   ```
6. **进系统** ✅ 当前 vendor fingerprint：`xiaomi/sakura_india/sakura_india:9/PKQ1.180917.001/V12.0.4.0.PDMMIXM:user/release-keys`

### 4. adb / SSH 打通

- adb 核验：`ro.product` 显示 `halium_arm64`（UT 正常表现）。本机 adb 另有 natrium `172.16.13.54:5555`，**所有调用必须 `-s 56a49c309905`**。
- UT 的 sshd 默认 inactive 且 **publickey-only**（`Permission denied (publickey)`）：
  1. `sudo systemctl start ssh`（需密码 `tom667613`）
  2. 把 Mac `~/.ssh/id_ed25519.pub` 装入 phablet `~/.ssh/authorized_keys`
  3. `ssh phablet@172.16.11.42` 免密直通 ✅

## 四、系统现状（2026-12-30 实测）

```
Ubuntu 24.04.5 LTS · kernel 3.18.120-halium-gaff5858b · Halium 9
uptime ~2h · 内存 3570MB（可用 ~2231MB）
/ = loop0 3.9G 用 73% · /userdata 24G 用 17%（3.7G）
lightdm/lomiri active · lxc-android-config active · K2P WiFi activated
waydroid 已装未初始化（`waydroid init` 未跑）
```

**官方 smoke test 覆盖面（v0.1-alpha 已知状态）**：触摸/Wi-Fi/指纹/手电筒待验证；相机 Broken、VoLTE 不可用。

## 五、⚠️ 硬红线（刷机前后都适用）

1. **绝不可读 `/sys/kernel/debug/gpio` 及 pinctrl pins/pinconf debugfs** —— 瞬间硬重启（TZ GPIO，NOTES.md 作者实测）。
2. **`systemctl restart lightdm` 会直接关机**（不是重启会话）。
3. 无 OTA：系统更新 = 重刷 boot/recovery/userdata，**userdata 会被清**（/etc 配置注意备份）。
4. 指纹数据存 /persist，重刷不丢；USB 默认 MTP/充电模式。

## 六、回滚物资（本机归档）

| 文件 | 说明 | SHA256 |
|---|---|---|
| `vendor-backup-V12.0.1.0.PDICNXM.img` | **原中国版 vendor 完整备份 1.0G，回滚用，勿删** | `796fcee51af8a860450f6a75e4cfa08cded4617fd4861efa5ab0f702a43bbf38` |
| `vendor-V12.0.4.0.PDMMIXM.img` | 当前在用的印度版 vendor（774M sparse） | `d981feb6882bc01ec84fb9b84978076e22b97ed78e5f2791b53bdce45b69b734` |
| `boot.img` / `recovery.img` / `userdata.img` | UT v0.1-alpha 三件套（已刷入） | 见第二节 |

工作目录：`~/Doubao/chats/2026-12-26/new-chat/ut-sakura/`（含 journal 取证、分区取证块、全部 fastboot 日志）。

## 七、与 Moto G5S Plus（sanders）双机对比

| | 红米 6 Pro (sakura) | Moto G5S Plus (sanders) |
|---|---|---|
| 移植出处 | GitLab 独立移植 PrasanthYT，v0.1-alpha | GitHub EEMuk，24.04-20261023（详见 `moto-g5s-plus/README.md`） |
| Halium / 内核 | 9 / 3.18.120 | 11 / 3.18.140 |
| 根分区 | loop 挂 /userdata（system 装不下） | 直接落 system 分区（3.7G 用 81%） |
| 持久化 | 无 OTA，重刷清数据 | /etc bind-mount /userdata，OTA 不覆盖 |
| Waydroid | 已装未初始化 | Android 13 跑通（HALIUM_11） |
| 稳定性 | 刚点亮 ~2h | uptime 54 天 |
| 上游活跃 | 停更 1 个月（11-28） | 停更 2 个月（10-26），时钟/耗电修复跳票 |

**结论**：两个都是"发版即巅峰"的个人端口、都不在 UBports 官方列表、都无 OTA——**后续只能自己动手**。sakura 的下一步是照 sanders 作业初始化 Waydroid，sanders 的 /etc 持久化方案可反向移植。

## 八、下一步

- [ ] Ubuntu Touch 基础功能验证：触摸、Wi-Fi、指纹、手电筒、设置向导
- [ ] Waydroid 初始化（照 sanders 流程：16 线代理并发拉镜像 → 预置跳过 OTA）
- [ ] /etc 关键目录 bind-mount 到 /userdata（持久化，重刷不丢）
- [ ] 固定 IP + WiFi powersave 修复（照 sanders 连接级 nmcli）
- [ ] **Droidian 刷入（清单下一方向）**

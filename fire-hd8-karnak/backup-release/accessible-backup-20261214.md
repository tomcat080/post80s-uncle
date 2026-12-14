# Fire HD 8 2018（karnak）LOS24 阶段备份说明

- 时间：2026-12-14 22:20（CST）
- 序列号：`G0W0T9059253F3WA`
- 当前系统：LineageOS 24.0 UNOFFICIAL，Android 17 / SDK 37，`armeabi-v7a`
- 安全补丁：`2026-12-01`
- 有线 ADB 实测回传速度：约 `10.6–12.4 MB/s`

## 本次已备份

### 1. 内置存储 `/sdcard`

- 本地目录：`sdcard/`
- 大小：约 58 MiB
- 文件数：96 个文件；含目录清单共 97 条哈希
- 哈希清单：`sdcard/SHA256SUMS.txt`

内容包括此前华为/OPPO 应用商店测试截图、WiFi 配置截图、TWRP 配置目录等。

### 2. 当前系统状态

- `device-state/current-state.txt`：完整 `getprop`、已安装包列表、APK 路径、电池和 WiFi 摘要。
- `device-state/rom-sha256.txt`：当前 LOS ROM 路径、大小和 SHA-256。

ROM：

```text
/Volumes/mac/TARGET-20261126/FireHD8-8th/downloads/lineage-24.0-20261212-UNOFFICIAL-karnak.zip
```

SHA-256：

```text
0e68623df86f57173b48f2d8887efa9af657896a0583902fd5cd9071720fdd37
```

### 3. 此前 Fire OS 阶段数据

- `../backup-20261213/twrp-data-data.tar.gz`
- 大小：677,477,209 字节
- SHA-256：`5451ec280c7007771bb0e0e31b497b4e67aa6468965dc204bd141f3c3cb82c76`

该文件是刷 LOS 前 TWRP 备份的 `/data/data`，不是当前 LOS 安装后的应用数据。

## TWRP 全分区备份当前状态

本次尝试进入 TWRP 时发现：

1. `adb reboot recovery` 和 `fastboot reboot recovery` 后均回到已完成启动的 LOS 系统，`sys.boot_completed=1`。
2. 当前 fastboot 为普通锁定状态：`secure: yes`、`unlock_status: false`。
3. `fastboot boot twrp.img` 被拒绝：`the command you input is restricted on locked hw`。
4. `fastboot flash recovery twrp.img` 发送镜像后被拒绝：`the command you input is restricted on locked hw`。
5. 因此当前不能直接从 fastboot 刷入或临时引导 TWRP。

若后续确实需要完整 TWRP 分区镜像，需要重新走一次 CLK 短接 BootROM 流程，进入 amonet 提供的 hacked fastboot，再执行 `fastboot-step.sh` 或等价的 recovery/MISC 写入。当前没有执行任何分区写入或格式化。

## 路线决定

当前先不刷 GApps，继续无 GMS 国内应用与系统实用化路线。原因：

- 本次目标是验证华为/OPPO 等国内应用在无 GMS 环境下的可用性；
- LOS24 已能正常启动，当前没有必须清数据重刷的故障；
- 若之后需要 Play 商店，应在 TWRP/LOS Recovery 中按“LOS ROM → MindTheGapps 17 **arm** → 首次开机前”的顺序安装；已经开机后补刷通常需要清数据。

## 恢复提示

- `/sdcard` 可直接通过 ADB 回传或复制到设备内置存储。
- 当前 LOS 的 `boot/system/vendor` 可由上述 ROM 压缩包重新刷写。
- 刷 LOS 前的应用私有数据使用 `twrp-data-data.tar.gz`，恢复前需确认设备序列号和备份来源。

# Amazon Fire HD 8 2018（karnak）解锁、LOS24 与国内应用商店测试

- 设备：Fire HD 8 2018 / `KFKAWI` / `karnak`
- 序列号：`G0W0T9059253F3WA`
- 原系统：Fire OS `7.3.3.1`，Android 9 / SDK 28，安全补丁 `2024-08-01`
- 最终系统：LineageOS 24.0，Android 17 / SDK 37，`armeabi-v7a`
- 记录时间：2026-12-13 至 2026-12-14
- 当前状态：**LOS24 已可正常使用；未刷 GApps；WiFi 静态地址和 WiFi ADB 已配置；华为/OPPO 应用商店完成基础可用性验证。**
- 在线展示页：<https://zhengba-lab.pages.dev/tutorial-fire-hd8-karnak.html>
- Pages 源码快照：[`pages/`](pages/)
- LOS24 原编译仓库：<https://github.com/sonseh/fire-hd8-karnak-lineage>
- XDA amonet 原帖：<https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/>
- 小型工具包/APK 归档：[`artifacts/`](artifacts/)；出处摘录：[`sources/`](sources/)

> 所有 ADB/Fastboot 操作均显式锁定 `G0W0T9059253F3WA`。同一台 Mac 上还有 `244dc841`（natrium）和 `c22f23ce`（SC-01E），不能混用序列号。

---

## 1. 短接进入 BootROM：最关键的一步

### 1.1 结论

这台机器在 Fire OS `7.3.3.1` 上，`mtk-su` r18/r20 都失败，`fireos-step.sh` 的版本阈值也不满足：

```text
PL=10，LK=6，TEE=267
max_tee=258，max_lk=1，max_pl=5
```

因此没有走免拆机软件漏洞路线，最终是**开盖短接 CLK 测试点到金属屏蔽罩/地，进入 MediaTek BootROM，再用 amonet 完成 RPMB 降级、preloader/TZ/LK 写入和 fastboot 注入**。

短接点实拍：

![karnak CLK 短接点](images/karnak-CLK短接图.png)

### 1.2 短接前准备

1. 设备完全关机，拔掉 USB。
2. 打开 amonet 目录，先运行等待脚本；Mac 可直接用：

   ```bash
   ./scripts/run-bootrom-mac.command
   ```

   脚本实际进入：

   ```text
   tools/amonet-full/amonet
   ```

   并使用 `tools/mac-check/venv` 里的 Python/pyserial。

3. 终端出现：

   ```text
   Waiting for bootrom
   ```

4. 用镊子或导线保持 **CLK 测试点与金属屏蔽罩/地**短接。
5. 保持短接状态插入 USB；通常不需要按电源键。
6. 看到下面提示后，再松开短接并在终端按回车：

   ```text
   * * * If you have a short attached, remove it now * * *
   * * * Press Enter to continue * * *
   ```

### 1.3 成功标志

Mac 识别到 BootROM 串口：

```text
Found port = /dev/cu.usbmodem142401
Handshake
Init crypto engine
Disable caches
Disable bootrom range checks
Load payload from ../brom-payload/build/payload.bin
Send payload
Let's rock
Wait for the payload to come online...
all good
```

随后应继续出现：

```text
Check GPT
gpt_parsed = {...}
Check boot0
Check rpmb
Clear preloader header
Downgrade rpmb
Recheck rpmb
rpmb downgrade ok
Flash preloader
Flash lk-payload
Flash tz
Flash lk
Inject microloader
Force fastboot
Flash preloader header
Reboot
```

本次完整日志：[`logs/bootrom-20261213-172649.log`](logs/bootrom-20261213-172649.log)。

### 1.4 失败判断与重试

- `0e8d:2000` / `MT65xx Preloader`：仍是普通 PreLoader，不是目标 BootROM。
- `0e8d:0003` / `MT6227`：才是 BootROM 设备。
- 第一次握手后出现 `Device not configured`：USB 枚举中断；重新关机、拔线、保持短接再插。
- 若反复回到 PreLoader：检查短接是否在插线瞬间可靠接触、USB 2.0 口/Hub 稳定性、供电是否充足；必要时断开电池后重新短接。
- 不要把 MTKClient 的 `WDT 100/100` 当成解锁成功；那只表示关闭看门狗这一步完成，不等于 BROM exploit、分区写入或解锁完成。
- 若多次无法进入 BROM，不要盲目执行 `brick.sh` 或 `brick-6312.sh`；当前固件版本和硬件修订可能已封旧利用链。

### 1.5 短接后的 fastboot/TWRP

amonet 成功后设备进入 hacked fastboot，序列号恢复为 `G0W0T9059253F3WA`。随后刷入 TWRP：

```bash
fastboot -s G0W0T9059253F3WA flash recovery bin/twrp.img
fastboot -s G0W0T9059253F3WA flash MISC bin/boot-recovery.bin
fastboot -s G0W0T9059253F3WA reboot
```

TWRP 版本为 `3.3.1-0`，ADB shell 为 root。

---

## 2. 数据备份与 LOS24 刷入

### 2.1 TWRP 数据备份

TWRP 中 `/data/data` 约 967 MB，ADB 实测约 3.2 MB/s。已流式备份：

```text
backup-20261213/twrp-data-data.tar.gz
大小：677,477,209 字节（约 646 MiB）
条目：24,605
gzip -t：OK
SHA-256：5451ec280c7007771bb0e0e31b497b4e67aa6468965dc204bd141f3c3cb82c76
```

备份元数据（包列表、属性、分区链接、共享存储清单等）在 [`backup-metadata/`](backup-metadata/)。646 MB 数据 tar 不进 Git，仍在原外置盘：

```text
/Volumes/mac/TARGET-20261126/FireHD8-8th/backup-20261213/twrp-data-data.tar.gz
```

### 2.2 清数据与 sideload

TWRP 中执行：

```bash
adb -s G0W0T9059253F3WA shell twrp wipe data
```

该操作清除 `/data`，但保留 `/data/media` 内部共享存储。

ROM：

```text
downloads/lineage-24.0-20261212-UNOFFICIAL-karnak.zip
大小：840,792,950 字节
SHA-256：0e68623df86f57173b48f2d8887efa9af657896a0583902fd5cd9071720fdd37
```

原编译仓库与 Release：

- 仓库：<https://github.com/sonseh/fire-hd8-karnak-lineage>
- Release：<https://github.com/sonseh/fire-hd8-karnak-lineage/releases/tag/24.0-20261212>
- 出处摘录与署名：[`sources/sonseh-lineage-24.md`](sources/sonseh-lineage-24.md)

刷入：

```bash
adb -s G0W0T9059253F3WA sideload \
  /Volumes/mac/TARGET-20261126/FireHD8-8th/downloads/lineage-24.0-20261212-UNOFFICIAL-karnak.zip
```

ADB 返回码 0，日志见 [`logs/los-sideload-20261213-173813.log`](logs/los-sideload-20261213-173813.log)。

ROM 的 updater-script 只写 `system`、`vendor`、`boot`，不覆盖 `recovery`，也不自动格式化 data。若首次开机长时间停在动画，优先回 TWRP `Format Data`，不要反复强制重启。

### 2.3 GApps 现状

当前未刷 GApps，也没有 `com.google.android.gms`、`com.google.android.gsf` 或 Play 商店。

若以后刷 GApps：

- 必须使用 MindTheGapps 17 的 **arm** 包，不是 arm64；
- 最好在 ROM 之后、首次开机之前刷入；
- 若已经进入系统，通常需要再次格式化 data；
- 1.5 GB 内存下 GApps 会增加后台回收压力。

---

## 3. 静态 IP 与 WiFi ADB

K2P 已配置静态地址：

| 项目 | 值 |
|---|---|
| SSID | `K2P` |
| IP | `172.16.11.97/21` |
| 网关 | `172.16.10.1` |
| DNS | `114.114.114.114`、`223.5.5.5` |
| WiFi ADB | `172.16.11.97:5555` |

普通 ADB shell 不能直接改 WiFi 静态 IP，`adb root` 也被 `ro.debuggable=0`、`ro.secure=1` 阻止；最终通过系统 WiFi 设置完成。自动化脚本：[`scripts/set_k2p_static.py`](scripts/set_k2p_static.py)。

WiFi ADB 开启方式：

```bash
adb -s G0W0T9059253F3WA tcpip 5555
adb connect 172.16.11.97:5555
```

`adb tcpip 5555` 重启后通常失效；若重启后 WiFi ADB 断连，需要重新插 USB 执行上述命令，或使用 Android 17 无线调试配对。

---

## 4. 国内应用商店无 GMS 测试

### 4.1 华为应用市场

- 包名：`com.huawei.appmarket`
- 当前版本：`16.10.1.300`，versionCode `161001300`
- 初始官方包：`11.3.2.302`，随后应用内更新成功
- 华为账号组件：`com.huawei.hwid 6.16.4.372`
- 已验证：启动、隐私协议、首页、分类、详情、自身更新、系统安装器流程
- 未完成：华为账号登录、付费/安装记录/游戏充值；未实际下载第三方 App

详见 [`docs/华为应用市场无GMS测试记录-20261214.md`](docs/华为应用市场无GMS测试记录-20261214.md)。

### 4.2 OPPO 软件商店

- 可安装旧版真实包名：`com.oppo.market`
- 版本：`9.4.0`，versionCode `90402`，minSdk 22，targetSdk 30，ABI `armeabi-v7a`
- 入口：`com.oppo.market.activity.MainActivity`
- 2026 年新版 `com.heytap.market` 只有 `arm64-v8a`，在本机报 `INSTALL_FAILED_NO_MATCHING_ABIS`
- 已验证：协议页、首页推荐、底部导航、权限预授权
- 未验证：搜索提交、第三方 App 下载安装、OPPO 账号登录和微软系应用实际运行

详见 [`docs/OPPO软件商店无GMS测试记录-20261214.md`](docs/OPPO软件商店无GMS测试记录-20261214.md)。

关键截图在 [`app-store-screenshots/`](app-store-screenshots/)。

---

## 5. 原始过程文档

| 文档 | 内容 |
|---|---|
| [`操作记录-20261213.md`](docs/操作记录-20261213.md) | 刷机前状态、备份、ROM 校验、分区、执行顺序和资料来源 |
| [`免拆机mtk-su尝试-20261213.md`](docs/免拆机mtk-su尝试-20261213.md) | mtk-su r18/r20 失败、版本阈值和停止条件 |
| [`Mac解锁环境检查-20261213.md`](docs/Mac解锁环境检查-20261213.md) | macOS 串口、Python/pyserial、USB 枚举和执行方式 |
| [`Windows-MTKClient卡点分析-20261213.md`](docs/Windows-MTKClient卡点分析-20261213.md) | PreLoader 与 BROM 的区别、watchdog 进度误判 |
| [`解锁刷入记录-20261213.md`](docs/解锁刷入记录-20261213.md) | 短接、amonet、TWRP、数据备份、LOS sideload 完整结果 |
| [`静态IP与WiFiADB记录-20261214.md`](docs/静态IP与WiFiADB记录-20261214.md) | K2P 静态地址、WiFi ADB、MAC 随机化和回退 |
| [`华为应用市场无GMS测试记录-20261214.md`](docs/华为应用市场无GMS测试记录-20261214.md) | 华为市场、HMS 账号组件和 GMS 检查 |
| [`OPPO软件商店无GMS测试记录-20261214.md`](docs/OPPO软件商店无GMS测试记录-20261214.md) | OPPO 旧版 32 位包、arm64-only 坑和未验证项 |

---

## 6. 二进制归档与冷备位置

小于 GitHub 单文件限制的原始工具压缩包、应用 APK 和压缩包清单已入库到 [`artifacts/`](artifacts/)：

- XDA amonet：`amonet-karnak-v3.0.1.zip`、`amonet-karnak-return-to-stock.zip`、`brick-karnak.zip`
- mtk-su：`r18`、`r19`、`r20`
- 应用商店：华为初始 APK、OPPO 32 位旧包、OPPO arm64-only 新包

840 MB LOS ROM 不重复上传，可从原编译者 Release 下载；646 MiB TWRP 数据备份、207 MiB 完整工作目录归档和 53 MiB LOS24 可访问数据备份已上传到**私有 GitHub Release**：

- 私有备份仓库：<https://github.com/tomcat080/fire-hd8-karnak-backup>
- Release：<https://github.com/tomcat080/fire-hd8-karnak-backup/releases/tag/fire-hd8-karnak-data-20261214>
- 发布元数据、哈希和上传脚本：[`backup-release/`](backup-release/)
- LOS24 阶段备份说明：[`backup-release/accessible-backup-20261214.md`](backup-release/accessible-backup-20261214.md)

当前 fastboot 为锁定状态，不能直接 `fastboot boot/flash recovery`；若后续要补 TWRP 全分区镜像或清数据刷 GApps，需要重新 CLK 短接进入 amonet hacked fastboot。

哈希、原路径和说明见 [`manifest/large-artifacts.md`](manifest/large-artifacts.md)。

关键文件仍在 Mac 外置盘：

```text
/Volumes/mac/TARGET-20261126/FireHD8-8th/
```

其中包括：

- `downloads/lineage-24.0-20261212-UNOFFICIAL-karnak.zip`（可重新下载）
- `backup-20261213/twrp-data-data.tar.gz`（已上传私有 Release）
- `backup-20261213/github-release/fire-hd8-karnak-workdir-excl-rom-and-data-20261214.tar.gz`（已上传私有 Release）
- `tools/amonet-full/`
- `tools/run-bootrom-mac.command`

---

## 7. 资料来源与致谢

完整出处摘录和原始 README 归档在 [`sources/`](sources/)：

- [`XDA amonet 指南摘录`](sources/xda-amonet-karnak-2019.md)
- [`LOS24 原编译仓库与署名`](sources/sonseh-lineage-24.md)
- [`LOS24 原始 README`](sources/sonseh-lineage-readme.md)

外部链接：

- XDA amonet 指南：<https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/>
- XDA 硬件短接说明（第 2 楼）：<https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/post-80166354>
- `@xyz\`` 原始降级/解锁线程：<https://xdaforums.com/hd8-hd10/orig-development/fire-hd-8-2018-downgrade-unlock-root-t3894256>
- `@diplomatic` 的 mtk-su 线程：<https://xdaforums.com/hd8-hd10/orig-development/experimental-software-root-hd-8-hd-10-t3904595>
- LOS24 仓库：<https://github.com/sonseh/fire-hd8-karnak-lineage>
- LOS24 发布：<https://github.com/sonseh/fire-hd8-karnak-lineage/releases/tag/24.0-20261212>
- LOS24 讨论：<https://xdaforums.com/t/rom-17-unofficial-lineageos-24-0-for-amazon-fire-hd-8-2018-karnak.4811787/>
- 华为应用市场说明：<https://consumer.huawei.com/cn/support/content/zh-cn15839388/>
- OPPO 软件商店下载页：<https://www.oppomobile.com/down.html>

致谢：`k4y0z`、`@xyz\``、`@diplomatic` 的 amonet/mtk-su 工作；`sonseh` 的 LOS24 非官方编译；`mt8163` 团队及 `488315`、`bengris32`、`R0rt1z2` 等贡献者。

---

*最后更新：2026-12-14*

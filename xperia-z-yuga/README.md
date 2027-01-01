# Sony Xperia Z（yuga / C6603）实测档案与折腾方向

> 设备代号 `yuga` · 序列号 `YT910B88QL` · 骁龙 S4 Pro APQ8064 · armv7 32 位
> 记录时间：2027-01-01 · 接入方式：Mac 本机 USB ADB
> 结论先行：本机已刷 LineageOS 16（Android 9）非官方包；安卓侧天花板是 LOS 20（Android 13）非官方 BETA；Linux 侧只有 postmarketOS 把玩级；**该机无 Firefox OS（B2G）移植**。

---

## 一、本机实测档案（ADB 实读）

| 项目 | 值 |
|---|---|
| 型号 / 代号 | Sony Xperia Z / `yuga`，市场名 C6603（LTE 国际版） |
| 序列号 | `YT910B88QL` |
| SoC | 高通 Snapdragon S4 Pro APQ8064 / MSM8960，4× Krait 1.5GHz，armv7 32 位，GPU Adreno 320 |
| 内存 / 存储 | RAM 总量约 1.84GB；eMMC 15.4GB，`/data` 12G（剩 11G），`/system` 1.9G |
| 屏幕 | 5.0" TFT 1080×1920，480dpi |
| 基带 | `9x15A-ACEFWMAZQ-30110223-85`，Qualcomm RIL |
| 电池 | 76%，4.02V，24.2℃，Li-ion，USB 500mA 慢充，健康状态 good |
| 传感器 | AK8963 磁力计/罗盘、BMA250 加速度计、APDS9702 距离、LM3533 光感、Invensense MPL 陀螺/旋转向量，共 9 个硬件传感器 |

### 当前系统状态

| 项目 | 值 |
|---|---|
| 系统 | **LineageOS 16.0-20191020-UNOFFICIAL-yuga**（Android 9 / SDK 28），userdebug、test-keys，构建者 cyberwalkman，安全补丁 2019-10-05 |
| 内核 | `3.4.113-yuga-gc42a6eeddc6` SMP PREEMPT armv7l |
| boot 镜像指纹 | 官方 5.1.1 `10.7.A.0.228`（Sony/C6603） |
| Google 服务 | **无 GApps**，仅 AOSP webview；无第三方应用，空机状态 |
| root | shell 当前无 su；无 Magisk / SuperSU。userdebug 包可在「设置 → 系统 → 开发者选项」打开 **ADB root** |
| 加密 | 数据分区未加密（unencrypted），ext4 + sdcardfs |
| 引导/分区 | 已刷第三方 ROM，Bootloader 应为已解锁（可进 fastboot 复核）；**无独立 recovery 分区**，recovery 位于 FOTAKernel（p23），boot（p17）体积偏大因内置 recovery；TA 分区 p1 仍在，DRM 密钥是否保留需 root 后确认 |

### 分区要点（mmcblk0）

- `boot` p17 · `system` p24 · `cache` p25 · `userdata` p26 · `FOTAKernel` p23 · `TA` p1
- 引导链：sbl1 p2 / sbl2 p3 / s1sbl2 p4 / sbl3 p5 / aboot p6 / tz p7 / rpm p14，另有 alt_* 备份槽 p8–p15；rpmb p32。

---

## 二、可折腾方向（按推荐度）

### 1. 升 Android 13 —— LOS 20.0 非官方 BETA（安卓侧天花板）

- XDA 有同系列作者的 **LineageOS 20.0（Android 13）yuga BETA**，基于 Android 13.0.0_r67、2023-09 补丁。
- 报告可用：启动、蓝牙（后期修复）、相机/摄像、双击唤醒、FM、手电、RIL（通话/短信/数据）、WiFi、热点、USB、NFC、LED、传感器、GPS、音视频播放、触摸、ExFAT SD 卡。
- 已知不行：硬件加密；SELinux permissive。
- 注意：帖子附件/镜像多已失效，需 archive.org / 存档站找包；评论提醒 Magisk 别装最新版，用 **25.2** 一类旧版。
- 官方 LineageOS wiki 对 yuga 最高只维护到 15.1（Android 8.1），当前 16.0（Android 9）本身已是个人非官方包；**没有 Android 14/15 成熟移植**，32 位 Krait + 2GB RAM 是硬上限。

### 2. postmarketOS —— Linux 把玩/学习板，不能日用

- pmOS 有 `device-sony-yuga` 设备包，testing 级别、armv7。
- **下游内核 3.4** 可用：充电、USB 网络、initramfs telnet、SSH、LED/手电/背光、触摸、Weston 显示、WiFi；蓝牙、移动网络、声音、通话、SD 卡未测；不支持 FDE。
- **主线内核**（apq8064-mainline 5.10 分支）早期阶段：显示不工作、开机后充电不工作（pm8921 充电器未支持）、一开 WiFi USB 就掉。只能当串口/USB 网络/SSH 开发板。

### 3. Root 与 Recovery 定制（当前系统上即可做）

- 路子 A：开发者选项打开 ADB root（userdebug 自带）；路子 B：提取 boot.img 用 Magisk 25.2 补丁后 fastboot 刷入。
- 刷 TWRP 用非标准方法：进 fastboot 后 `fastboot flash boot recovery.img`（yuga 无独立 recovery 分区，网上多数教程的分区写法是错的）。
- 若当年解锁前没备份 TA 分区，DRM 密钥（Widevine L1、Bravia Engine）已永久丢失、无法恢复；当前无 GApps 空机，DRM 实际价值不大。

### 4. 备用机 / Wi-Fi 平板

2GB RAM + S4 Pro 跑现代 App 已吃力，Android 9 无 GApps 状态适合轻量应用、离线播放器或遥控屏；要谷歌服务只能自行叠加 MindTheGapps 一类 Android 9 32 位包。

### 不建议投入的方向

- Android 14/15、日用 Ubuntu Touch / Droidian、Sailfish OS：yuga 均无成熟成品。Ubuntu Touch 只有 2013 年基于 CM 的 saucy 实验包和 Halium 7.1 基础记录；UBports 官方列表不含 yuga，Droidian 无对应镜像。
- 不指望 OTA / 上游维护：个人开发者一锤子买卖，无后续更新。
- 救砖回退：官方最高固件 5.1.1 `10.7.A.0.228`；Sony Companion/Emma 已不再支持老机，刷机只能靠老版 FlashTool（0.9.16.0）或 fastboot。

### 硬件老化提醒

2013 年机器，电池健康需实际循环验证；电池失效会慢闪红灯、开不了机，必要时拆背盖重插或换电；防水胶圈已老化，勿再泡水。

---

## 三、索尼可刷 Firefox OS（B2G）机型全景

Firefox OS = Boot to Gecko (B2G)，Mozilla 2016 年 2.6 后停止手机端开发，后继 KaiOS 只活在功能机。索尼是 Mozilla 早期合作 OEM，Z3 系列本身就是 B2G 参考开发机之一；这批移植基本基于 CyanogenMod 设备树（cm-b2g 项目），由 KonstaKang、stellirin 等个人打包，**无 OTA 维护、无官方支持**。

### 3.1 cm-b2g 官方更新通道（10 款，GitHub releases 留有 recovery + 系统镜像）

仓库：`cm-b2g/b2g-updates`（维护者 stellirin），2015-09 nightly → 2015-12 ~ 2016-02 全量 FOTA。

| 机型 | 型号 | 代号 | SoC | RAM | 屏幕 | 年代 |
|---|---|---|---|---|---|---|
| Xperia Z3 | D6603 | `leo` | 骁龙 801 MSM8974AC | 3GB | 5.2" FHD | 2014 |
| Xperia Z3 Compact | D5803 | `aries` | 骁龙 801 MSM8974AC | 2GB | 4.6" HD | 2014 |
| Xperia Z3 Tablet Compact | SGP612 | `scorpion` | 骁龙 801 | 2GB | 8" 1200×1920 | 2014 |
| Xperia Z2 | D6503 | `sirius` | 骁龙 801 MSM8974AB | 3GB | 5.2" FHD | 2014 |
| Xperia Z1 | C6903 | `honami` | 骁龙 800 MSM8974 | 2GB | 5" FHD | 2013 |
| Xperia Z1 Compact | D5503 | `amami` | 骁龙 800 MSM8974 | 2GB | 4.3" HD | 2014 |
| Xperia T2 Ultra | D5303 | `tianchi` | 骁龙 400 MSM8928 | 1GB | 6" 720p | 2014 |
| Xperia T3 | D5103 | `seagull` | 骁龙 400 MSM8928-2 | 1GB | 5.3" HD | 2014 |
| Xperia M2 | D2303 | `eagle` | 骁龙 400 MSM8926/8226 | 1GB | 4.8" qHD | 2014 |
| Xperia E3 | D2203 | `flamingo` | 骁龙 200 | 1GB | 4" WVGA | 2014 |

### 3.2 早期 / 独立移植（不在上述 OTA 通道）

| 机型 | 型号 | 代号 | 硬件 | 情况 |
|---|---|---|---|---|
| Xperia SP | C5303 | `huashan` | MSM8960T 双核 S4 Pro，1GB，4.6" HD，2013-04 | KonstaKang 类早期单独 B2G 包，无后续更新 |
| Xperia E | C1504/C1505 | `nanhu` | MSM7227A 单核，512MB，3.5" HVGA，2013 | 索尼服务器上只留有未编译 B2G 源码；老版 EMMA 曾出过预编译固件，官方通道现已下架 |

### 3.3 明确没有 B2G 移植的

- **本机 Xperia Z（`yuga` / C6603，APQ8064）**：XDA 只有 CM10.2 / AOSP / Paranoid Android / Ubuntu Touch，搜不到任何 Firefox OS 包；比 Z1 早一代，不在 B2G 支持树里。
- Xperia ZL（lagan）、Z Ultra、以及 S/P/U 等更老机型，均无记录。

### 3.4 cm-b2g 镜像资产核对（2027-01-01 实读 GitHub API）

**Recovery 包**（`release/tag/recovery`）：10 个代号全齐，`recovery_<代号>.img`，12.0–13.7MB。

**最新全量包 20160224（`.mar` FOTA）核对：**

| 代号 | 20160224 全量包 | 大小（字节） | 备注 |
|---|---|---|---|
| leo | ✅ 在 | 238,631,883 | |
| aries | ✅ 在 | 238,269,244 | |
| scorpion | ✅ 在 | 232,680,409 | |
| sirius | ✅ 在 | 236,425,001 | |
| honami | ❌ 缺 | — | 最新全量在 20160111（234,797,266 B） |
| amami | ❌ 缺 | — | 最新全量在 20160111（228,609,933 B） |
| tianchi | ✅ 在 | 229,313,148 | |
| seagull | ⚠ 异常小 | 20,161,083 | 同代其余均 200MB+；20160111 包为 201,990,246 B，20160224 这个疑似残缺/增量包，刷前需校验 |
| eagle | ✅ 在 | 200,809,742 | |
| flamingo | ✅ 在 | 226,443,993 | |

**Nightly 包**（`release/tag/nightly`，`B2G_MASTER-<年月>_<代号>.zip`）：201512 全 10 个；201602 缺 amami、honami。

**链接存活**：抽样 HEAD 预检 leo 20160224、seagull 20160224、honami 20160111、recovery_eagle、nightly amami 201512，均返回 HTTP 200。

### 3.5 刷机方式与可用度

- 刷机：fastboot 刷入 recovery（索尼部分机型可同时刷 boot 分区），wipe 后 `adb sideload` B2G zip；老 bootloader 要先刷一次最新索尼官方固件才能激活 recovery 按键组合。
- 可用度：同批 B2G 包通常 RIL（通话/短信/数据）、WiFi、音频、蓝牙、GPS、传感器、触摸可用，**相机多数不可用**，不支持 MTP；全部是"开机把玩"级别，不能日用。
- 淘机建议：B2G 吃内存很低，1GB 甚至 512MB 都能跑。低成本折腾优先看 Z1 / Z1 Compact / M2 / E3 / SP（残值低）；最完整体验选 Z3 / Z3 Compact（价高，且本身安卓可玩空间更大）。

---

## 五、补充深挖（2027-01-01 第二轮实读）

### 5.1 芯片身份辨析：S4 Pro APQ8064，与小米 2 同芯

属性里 `ro.product.board=MSM8960`、`ro.board.platform=msm8960` 是高通 S4 系列平台/内核名沿用，**不代表 die 是双核 MSM8960**。本机实锤为 **骁龙 S4 Pro APQ8064，4×Krait 1.5GHz + Adreno 320**：

| 证据 | 本机实测 | 说明 |
|---|---|---|
| CPU 核心数 | cpuinfo 4 个 processor，implementer 0x51 | 四核，排除双核 S4 Plus |
| GPU | `Adreno (TM) 320`，OpenGL ES 3.0，kgsl-3d0 270MHz | Adreno 320 属 S4 Pro/8064；双核 MSM8960(S4 Plus) 配 Adreno 225 |
| 平台代号 | Hardware `fusion3` | 索尼 APQ8064 平台 |
| 官方规格 | Xperia Z：APQ8064 四核 1.5G + Adreno320 + 2GB | 与实读吻合 |

| 机型 | SoC | CPU | GPU | RAM | 区别 |
|---|---|---|---|---|---|
| Xperia Z（本机） | APQ8064 | 4×Krait 1.5G | Adreno320 | 2GB | 1080p 5"，带 LTE |
| 小米 2（Mi2） | APQ8064 | 4×Krait 1.5G | Adreno320 | 2GB | **同芯**；720p 4.3"，WCDMA |
| 小米 2S | APQ8064T（骁龙600） | 4×Krait 1.7G | Adreno320 | 2GB | 超频版，非本机 |
| 小米 2A | MSM8960T Pro | 双核 | Adreno320 | 1GB | 双核，非本机 |

### 5.2 Ubuntu Touch / Plasma Mobile 可达版本

- **Ubuntu Touch**：yuga 最高只到 Halium 7.1 底座 → **UT 16.04（xenial，armhf）**；无 Halium 9/10/11 设备树，20.04 起要求 Halium 9+，24.04 noble 无路径。移植源：LNJ2 的 `android_device_sony_yuga`、`android_kernel_sony_apq8064`（halium-7.1 分支）；上游 issue open、无维护、无 OTA。自编译复测：短信/彩信/移动数据可用，通话接通无声，相机崩，WiFi 有 workaround。
- **Plasma Mobile**：与 UT 同一 Halium 7.1 底座只换桌面；2018 年初 Neon Qt5/KWin-Wayland 老镜像曾点亮桌面，后登录冻结、UI 异常；KDE 官方已弃用 Halium 转向主线内核；pmOS yuga 目前仅 Weston。**本机 UT 16.04 略优于 PM**，两者都非日用级。

### 5.3 安卓 9（现状） vs 安卓 13（LOS20 BETA）

- 本机 Android 9 基线：111 个包，空闲约 625MB，`/system` 899MB。
- Android 13 在 2GB RAM / Krait 1.5G / Adreno320 上**不会更快**，属于用流畅度换兼容性；13 已知：相机偶发、蓝牙后期修复、系统 codec 本地音视频读不出需第三方解码、无硬件加密、SELinux permissive。**求稳留 Android 9**；想要新 App 兼容性再评估 13。

### 5.4 A 组：同芯（APQ8064）家族与可借资源

**同芯机型**（APQ8064，4×Krait1.5，Adreno320，LPDDR2）：
- 索尼：`yuga`(Z)、`odin`(ZL)、`dogo`(ZR)、`pollux`/`pollux_windy`(Tablet Z)
- 其他厂：Nexus4 `mako`(LG)、小米2 `aries`、LG Optimus G、Oppo Find5、HTC Droid DNA/J Butterfly、Asus PadFone2、Pantech Vega No.6/R3、Sharp SH-02E、ZTE Nubia Z5/Z5mini、Panasonic P-02E、Xperia UL

**索尼家族 LOS 设备树现状**（直连 GitHub API 实读 2027-01-01，全部停 `lineage-16.0` / Android 9）：

| 仓库 | 分支 | 最后推送 | 备注 |
|---|---|---|---|
| LineageOS/android_kernel_sony_apq8064 | lineage-16.0 | 2022-11-20 | yuga/odin/dogo/pollux 共享下游内核 3.4.113 |
| LineageOS/android_device_sony_yuga | lineage-16.0 | 2019-10-19 | 与本机构建日期吻合 |
| LineageOS/android_device_sony_odin | lineage-16.0 | 2022-11-20 | ZL |
| LineageOS/android_device_sony_dogo | lineage-16.0 | 2019-10-19 | ZR |
| LineageOS/android_device_sony_pollux | lineage-16.0 | 2019-03-04 | Tablet Z |
| sonyxperiadev/device-sony-yuga | master | 2014-12-15 已归档 | 老 AOSP 树 |

**跨厂参照（比索尼家族活跃）**：
- **Nexus4 mako**：LOS18.1（voron00，2024-01）、CarbonROM Android10、DivestOS Android11（已停更）、derveror1 非官方 LOS23.2（Android16，3.4.113 内核，相机/蓝牙/WiFi/传感器可用，通话与移动数据待验证）；pmOS mako 用主线 linux-next/stable/lts，当前黑屏中。
- **Mi2/2S aries**：AOSP11（tiger-cave）、MoKee Android10、AOSP9/8/7.1；2S 另有国人 LOS20(Android13)，需先把 system 扩容到 2GB；pmOS Mi2 为 downstream armhf，3D/音频多半坏。
- **可借什么**：平台兼容 patch、camera stack 思路、SELinux 策略、vendor blob 适配方法、老机高分屏调优、system 扩容方案。注意 mako 相机传感器与本机不同，blob 不能直接搬；mi2/2S 包与 yuga 不通用。

**主线内核**：`apq8064-mainline/linux` v5.10 分支；mainline DTS 已含 `qcom-apq8064-sony-xperia-yuga.dtb`；yuga 主线显示/充电未通，mako 主线进展可作参照。

### 5.5 B 组：固定用途专用机（现有 Android 9 落地）

**本机兼容性基线**（ADB 实读 2027-01-01）：

| 项目 | 实测 |
|---|---|
| ABI | 纯 32 位 `armeabi-v7a`（无 arm64）；只能装带 32 位包、minSdk≤28 的老 APK |
| OTG 内核驱动 | usb-storage(U盘)、usbhid(键鼠/手柄)、snd-usb-audio(USB声卡)、asix/smsc75xx(USB网卡)、usbserial(串口)；控制器 msm_hsusb |
| 自带应用 | Jelly 浏览器、Eleven 音乐、Snap 相机、图库、日历、计算器、邮箱、FM 收音机、`com.android.terminal` 终端、DocumentsUI、AudioFX、天气 provider、桌钟/锁屏时钟、phototable 相框屏保、NFC、蓝牙栈（地址 4C:21:D0:35:90:73，当前关闭） |
| 音频 | 扬声器 + 3.5mm + USB headset；蓝牙 A2DP 待实测 |
| root | 无（shell uid=2000，无 su）；电池 97% good，4.188V，27.7℃；`/data` 剩 11G |

**方向矩阵**：

| 用途 | 选型 / 自带能力 | 可行性 |
|---|---|---|
| 复古游戏掌机 | RetroArch `ra32`（32 位 buildbot 包）多核心；专用：Snes9x EX+、MD.emu、GBA.emu / MyOldBoy（含 armv7）、ePSXe / FPse（PS1）；Mupen64Plus FZ（N64，8064 勉强）。OTG 接 USB/蓝牙手柄，BIOS 自备 | PS1 及以下流畅；N64/DC/PSP 以上不指望 |
| 本地音乐 / 收音机 | 自带 Eleven + FM 收音；OTG 接 USB DAC 声卡；本地播放不依赖网络 | 高，自带即可用 |
| 相框 / 时钟 / 天气站 | 自带 phototable 屏保 + deskclock + lockclock + weather provider，插电常亮全屏 | 高，自带即可用 |
| 终端 / SSH / 串口小终端 | 自带 `com.android.terminal`；可装 Termux GitHub/F-Droid armv7（`apt-android-7` 变体，Android 9 支持）；USB 串口接设备调试 | 中 |
| 副屏 / 监控小屏 / 热点 | OTG USB 网卡；浏览器全屏看监控面板；蓝牙热点（RIL 待实测） | 中 |

**限制**：现代主流 App 多已 arm64 或要求高 SDK，装不上；无 root 不能超频/换内核；N64 及以上模拟器不投入。

### 5.6 其他补充方向

- **全分区只读备份**：先把 boot、tz、rpm、modem、TA、aboot 等分区只读导出留底包（砖机兜底，不写设备）。
- **固件考古**：原厂 4.1.2 / 5.1.1 `10.7.A.0.228` FTF 留底；研究 TA 残留里 DRM 密钥能否抢救。
- **系统调优**：zram/swap、CPU governor、IO 调度、Adreno 调频；小幅超频到 1.7G 档有发热/稳定性风险，老电池谨慎。
- **硬件**：换电池、修 USB 口/背板、MHL 外接显示器、传感器/相机 HAL 二次开发。
- **不换内核的 Linux**：现有安卓里 chroot/proot 跑 armhf Debian 根文件；无 Sailfish OS、无其他完整发行版成品。

---

## 六、本轮实操记录（root / 分区备份 / 侧载 App，2027-01-01）

### 6.1 开启 root

- userdebug 包默认禁用 `adb root`。开发者选项对应的持久属性是 `persist.sys.root_access`，取值：`0=Disabled`、`1=Apps only`、`2=ADB only`、`3=Apps and ADB`。
- 命令行 `setprop persist.sys.root_access 3` 后 `adb root`，即得 `uid=0(root)`；本机 `/system/xbin/su` 存在（LOS extras_su）。**注意：误设 1（Apps only）不含 ADB 位，adb root 仍被拒。**
- 报错对照：`root access is disabled by system setting - enable in Settings -> System -> Developer options`。

### 6.2 全分区只读备份（砖机兜底）

- 落点：`/Volumes/mac/TARGET-20261126/xperia-z-yuga/`，镜像在 `partitions/`，共 21 个、62MB，逐分区大小+md5 校验见 `MANIFEST.txt`；复现脚本 `backup_partitions.sh`。
- 已备：TA、引导链 sbl1/sbl2/s1sbl2/sbl3、aboot、tz、rpm 及 alt_* 备份槽、LTALabel、boot、m9kefs1/2/3（基带 EFS）、FOTAKernel。
- 未备：system(约2GB，可重刷)、cache、userdata、ramdump、apps_log。
- 踩坑：设备端 toybox `dd` 不认 `K/M` 块大小后缀，`bs` 必须用纯字节（如 `bs=4194304`）；导出用 `adb exec-out dd ... > img`，不写设备分区。
- m9kefs1 为基带 EFS，运行中被改写过一次，按当前快照二次读取一致校验通过。

### 6.3 已侧载应用（均 armeabi-v7a，Android 9）

| 应用 | 包名 | 版本 | 大小 | 说明 |
|---|---|---|---|---|
| RetroArch | `com.retroarch.ra32` | 1.10.2_GIT（minSdk16/targetSdk28） | 174.7MB | buildbot stable 1.10.2 `RetroArch_ra32.apk`；主菜单启动正常，core/BIOS 需在 App 内按需下载 |
| Termux | `com.termux` | 0.118.3（minSdk24/targetSdk28） | 32.25MB | GitHub release `armeabi-v7a`；bootstrap 首次解包到 `usr`，bash 4.3.42(armv7l) 就位；进 App 后 `pkg update` 拉仓库 |

### 6.4 安装踩坑记录

1. **streamed install 挂起**：174MB 直接 `adb install` 推完后 base.apk 残留在 `/data/app/vmdl*.tmp` 未提交、CPU 空闲不继续；改为 `adb push` 到 `/data/local/tmp` 再设备侧 `pm install -r` 成功。
2. **Termux 后台 service 限制**：经 monkey 后台拉起报 `Not allowed to start service ... TermuxService`（Android 9 后台起服务限制）；亮屏后 `am start -n com.termux/.app.TermuxActivity` 前台拉起正常。
3. **bootstrap 首次解包**：Termux 首次启动把 bootstrap 解到 `usr-staging` 再迁移到 `usr` 并跑 second stage/postinst，老机需等待约 1 分钟，期间 `usr/bin` 暂为空属正常。
4. **下载源**：buildbot 经代理走 http 返回 Bad Gateway，改 `https://buildbot.libretro.com/...` 正常；代理 12334 当时可用（约 2.1MB/s）。

## 七、C 底层/固件考古 与 D 系统调优（2027-01-01 第三轮实读）

### 7.1 C 组：官方固件与线刷源现状

- 本机 boot 指纹为官方 5.1.1 `10.7.A.0.228`（索尼 yuga 最高正式版）。
- **官方直连渠道已下架**：XperiFirm v5.8.1 走索尼公开 API；索尼 2023-06 起把 2013-2014 设备移出公开列表，yuga(2013) 不在其中；旧固件服务器删除后无法再从官方拉取。
- 现存 FTF 只能找第三方存档：xperifirm 论坛资源、hovatek、onfix、4pda、xperiablog forum resources；历史版本含 10.7.A.0.228(5.1.1)、10.6.A.454、10.5.1.A.0.292/283、10.5.A.0.230、10.4.B.0.569、10.3.1（4.1.2/4.3）。
- 线刷工具：老版 **Flashtool 0.9.34.0**（Win/Linux/Mac）；Sony Emma/Companion 已不支持老机。流程：取固件 → Flashtool `Tools→Bundles→Create` 打包 FTF → Flashmode（关机，按住音量下插 USB，绿灯）刷入。
- 兜底：引导链 sbl*/aboot/tz/rpm、TA、基带 EFS 共 21 分区已备份 62MB，砖机可回写。

### 7.2 C 组：下载/救砖模式与按键

- APQ8064 属 msm8k 后平台，支持 **EDL（QHSUSB DLOAD，USB PID 0x9008）**，Sahara + firehose 协议；半砖 0x900E 可回 9008。
- 进法：EDL 线短接 D+/GND 强重启；或拆机短接 eMMC DAT0/GND（前提 XBL/SBL 未坏）；eMMC 机还可 SALT + SD 卡离线救砖（卡容量≥内部存储、Class10/UHS）。
- 正常模式按键（pmOS wiki 核实）：fastboot=拔线按住音量上插 USB（蓝灯）；recovery=开机反复按音量上；卡死后音量上+电源振一次；关机振三次。
- 救砖工具：QPST/QFIL、edl-unbrick（firehose/sahara）；yuga 无独立 recovery，刷 pmOS 会覆盖 FOTAkernel 里的 recovery。

### 7.3 C 组：解锁标记 / TA / DRM

- 已刷非官方 LOS，bootloader 必然已解锁（签名校验不通过无法启动）。
- 属性：`ro.bootloader=s1`、`ro.secure=1`、`ro.adb.secure=1`；cmdline `ta_info=1,16,256`、`s1boot=S1_Boot_Lagan_1.1_10`、`androidboot.selinux=permissive`。
- 索尼解锁走 developer.sony.com 输 IMEI 取码；**解锁动作清 TA 中 DRM 密钥（Widevine L1、Bravia），永久不可恢复**。
- 现状：无独立 widevine/wvm 包（LOS 精简），DRM HAL 1.0/mediadrm/keystore 在跑；无 GApps，DRM 播放价值低。TA p1 已备份留作离线考古。

### 7.4 D 组：调优基线（实读 2027-01-01）

| 项 | 实测现状 |
|---|---|
| 内存 | MemTotal 1.84G，空闲约 343MB，Cached 881MB，SwapCached 0；`/proc/swaps` 空，**无 zram、无 swap** |
| CPU | 4×Krait 1.5G；present/possible 0-3；当前 online=0（mpdecision 按负载热插拔，空闲只留 1 核）；governor=interactive；可用 msm-dcvs/interactive/conservative/ondemand/userspace/powersave/performance；频率 384M–1512000（1.512G） |
| IO | bfq（可用 noop/deadline/row/cfq/fiops/bfq） |
| GPU | Adreno320 档位 128/200/320/400MHz，待机 27MHz；旧 kgsl 驱动，用 pwrlevel/min_pwrlevel/max_pwrlevel，无标准 devfreq governor |
| 低内存 | lmkd running，minfree 18432,23040,27648,32256,36864,46080 页（约 72/90/108/126/144/180MB） |
| 内核 | 3.4.113；lsmod 空，无 /proc/config.gz |

### 7.5 D 组：可调项与结论

1. **zram/压缩交换：当前内核不支持**。kallsyms 无 zram/zsmalloc 符号，`/dev/zram0` 不存在；不换内核开不了 zram。最缺的内存兜底在现有 LOS16 内核上是死路，要 zram 只能换编译了 ZRAM+zsmalloc 的第三方内核。
2. **CPU 热插拔**：mpdecision 在跑、空闲只留 1 核；可停 mpdecision 并手动 online cpu2/3（`echo 1 > .../cpuN/online`）强制四核常驻，性能优先但发热/耗电上升；老电池建议保留自动调度。
3. **governor**：interactive 平衡；想更流畅可改 performance（常驻高频，费电发热）；msm-dcvs 是高通官方调度。节点 root 可写。
4. **IO scheduler**：bfq 适合多任务；老 eMMC 轻负载可试 noop/row 降开销，差异主观。
5. **GPU**：待机已压到 27MHz，上限 400MHz；旧驱动调 pwrlevel，不建议拉满。
6. **lmk minfree**：可放宽后台保留或收紧保前台；当前默认偏保守。
7. **超频**：频率表最高 1.512G，表内无 1.7G（8064T/骁龙600）档；3.4 内核频点表不支持，软超需改内核/调频表，稳定性与发热风险高，老电池不建议。
8. **持久化**：`/sys` 改动重启失效；固化需写 init.rc/属性/开机脚本，或换内核级参数。

### 7.6 D 组：可逆低风险实操（临时验证，重启还原）

- 强制四核：`stop mpdecision` → `echo 1 > /sys/devices/system/cpu/cpu2/online`、`cpu3/online`；恢复：`start mpdecision`。
- 调度：`echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor`（各核或 policy0）。
- IO：`echo noop > /sys/block/mmcblk0/queue/scheduler`。
- 不换内核前提下，D 组能做的就是调度器/IO/后台精简；2GB 无 zram 的内存瓶颈是硬约束，靠 lmk + 少装后台 App 缓解。

## 八、最终收线（收口，2027-01-01）

### 8.1 本机定位

高通 S4 Pro **APQ8064 四核 + Adreno320 + 2GB** 的 2013 年老机，折腾到此收口。已落地：root 持久化、21 分区只读备份留底、RetroArch ra32 / Termux 0.118.3 侧载并离线留档；安卓/Linux/UT/PM/B2G/同芯资源/专用机/固件考古/调优基线全部盘点完毕。

**最终用途建议**：留作轻量专用机——PS1 及以下复古游戏、本地音乐/FM、相框时钟天气站、终端/SSH/串口；不追新系统、不超频、不为换内核再投入。

### 8.2 明确死路（不再投入）

- Android 14/15、日用 Ubuntu Touch / Plasma Mobile / Droidian / Sailfish：无成熟成品。
- Firefox OS（B2G）：本机 yuga 无移植。
- zram/压缩交换：当前 3.4 内核不带 zram/zsmalloc，不换内核开不了。
- 超频到 1.7G：频率表无此档，需改内核频点表，发热/稳定性风险高。
- N64 / DC / PSP 以上模拟器；现代主流 App（多 arm64 或高 SDK，装不上）。
- 不指望 OTA / 上游维护：个人开发者一锤子买卖。

### 8.3 备份落点（三处）

| 位置 | 内容 |
|---|---|
| 本地 `/Volumes/mac/TARGET-20261126/xperia-z-yuga/` | 21 分区镜像 62MB + MANIFEST(md5) + 复现脚本 + RetroArch/Termux apk 留档 + 本地 README |
| GitHub `tomcat080/post80s-uncle` · `xperia-z-yuga/` | 全量实测档案、方向盘点、踩坑记录（本文件） |
| CF Pages `zhengba-lab.pages.dev/tutorial-xperia-z-yuga.html` | 镜像可读版本 |

### 8.4 风险与兜底

- 电池老化、防水胶圈已失效，勿再泡水；电池失效会慢闪红灯/开不了机，先拆背盖重插或换电。
- 砖机兜底：已备引导链 sbl*/aboot/tz/rpm、TA、基带 EFS 镜像；可走 fastboot 或 EDL(9008) 回写。yuga 无独立 recovery，recovery 在 FOTAkernel/boot。
- 另一台 `172.16.13.54:5555` 为非目标机，全程未触碰。

## 四、出处

- cm-b2g releases（recovery / 全量 / nightly 资产）：https://github.com/cm-b2g/b2g-updates/releases
- postmarketOS sony-yuga：https://wiki.postmarketos.org/wiki/Sony_Xperia_Z_(sony-yuga)
- LineageOS wiki yuga（最高 15.1）：https://wiki.lineageos.org/devices/yuga/install/
- Halium yuga：https://docs.halium.org/en/latest/supplementary/devices/yuga.html
- postmarketOS Nexus4 mako（同芯参照）：https://wiki.postmarketos.org/wiki/Lg-mako-(Google-Nexus-4)
- postmarketOS 小米2 aries（同芯参照）：https://wiki.postmarketos.org/wiki/Xiaomi_Mi_2
- APQ8064 主线内核：https://github.com/apq8064-mainline/linux
- RetroArch Android 安装（ra32 32 位包）：https://docs.libretro.com/guides/install-android/
- Firefox OS 移植机型列表（Wikipedia）：https://en.wikipedia.org/wiki/Firefox_OS

---

*最后更新：2027-01-01*

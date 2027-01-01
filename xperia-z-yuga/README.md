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

## 四、出处

- cm-b2g releases（recovery / 全量 / nightly 资产）：https://github.com/cm-b2g/b2g-updates/releases
- postmarketOS sony-yuga：https://wiki.postmarketos.org/wiki/Sony_Xperia_Z_(sony-yuga)
- LineageOS wiki yuga（最高 15.1）：https://wiki.lineageos.org/devices/yuga/install/
- Halium yuga：https://docs.halium.org/en/latest/supplementary/devices/yuga.html
- Firefox OS 移植机型列表（Wikipedia）：https://en.wikipedia.org/wiki/Firefox_OS

---

*最后更新：2027-01-01*

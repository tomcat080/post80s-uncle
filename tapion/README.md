# BQ Aquaris X3（tapion / SURO CARBON）折腾记录

> 记录时间：2026-11-17，GSI 折腾更新 2026-11-22　设备 adb serial：`ad75c25f`　定位：Wi-Fi 玩具 / 收藏机
> 安全边界：仅做只读备份、root 与本机分析；**不提供写 IMEI / 改号 / 恢复订阅的任何操作指引**。

- 📦 **下载（Release）**：[EDL 全分区备份 v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-edl-v1)（64 分区 6.8 GB，3 卷）· [Android 9 GSI 实验包 v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-gsi-v1)（phh v123 + Magisk boot）
- 🌐 **网页详情**：[zhengba-lab.pages.dev](https://zhengba-lab.pages.dev/#p/tapion-suro-carbon)

## 一、结论速览（TL;DR）

- 这台机器是 Mundo Reader SL（BQ）为加密通讯客户 **Suro** 定制的工程/小批量机型，代号 `tapion`，对外名 BQ Aquaris X3，机身标 **SURO CARBON**；从未正式零售。
- 系统版本 `1.0.0.6_20191129-1057`（Android 9，2019-11-29 构建）即终点版本；**官方 OTA 后端已随域名出售下线，无官方升级包可拿**。
- Bootloader 已解锁（orange），EDL 9008 可枚举、通用 SDM660 firehose 可读写；**已通过 Magisk 29.0 获取 root（双槽补丁镜像均已刷入）**。
- 公开渠道**不存在** tapion 原厂固件 / boot.img / TWRP / Lineage 适配；网上固件站（gofirmware、firmwareoficial 等）均为 SEO 垃圾页，无真实该机包。
- 基带 NV 已初始化但**未写号（IMEI 全 0）**；不具备正常通话条件，Wi-Fi / 蓝牙不受影响。
- **2026-11-22 更新**：Android 9 同代 GSI（phh v123 vanilla）已在 **b 槽完整点亮**，中文 / ADB / Wi-Fi / root 可用，重启持久化；相机黑屏真因为**左侧物理三档 Safety Switch 拨在了隐私档**（非软件/GSI 问题），拨到第 1 档 Normal 后**前后摄出图、拍照成功**（4032×3016 JPEG，详见第十二节）。设备当前停在 b 槽 GSI。

## 二、设备身份表

| 项目 | 值 |
|---|---|
| adb / fastboot serial | `ad75c25f` |
| brand / manufacturer | bq / bq |
| model | Aquaris X3 |
| device / product | tapion / tapion_bq |
| board / platform | sdm660 / sdm660 |
| SoC | Qualcomm SDM660（eMMC 版本） |
| Android 版本 | 9（API 28） |
| display.id | `1.0.0.6_20191129-1057` |
| fingerprint | `bq/tapion_bq/tapion:9/PKQ1.190908.001/3440:user/release-keys` |
| incremental | 3440 |
| 构建时间 | Fri Nov 29 11:09:54 CET 2019（内核 11:57:26 CET），host bqbot6 / jenkins |
| 安全补丁级别 | 2019-11-01 |
| 内核 | `4.4.153-perf+ #1 SMP PREEMPT Fri Nov 29 11:57:26 CET 2019 aarch64`（gcc 4.9.x） |
| 基带版本 | `S.AT.3.1-00826-SDM660_GEN_PACK-1` |
| ABI | arm64-v8a（兼容 armeabi-v7a / armeabi） |
| Treble | `ro.treble.enabled=true` |
| 活动槽位 | `_a`（A/B 双槽） |
| 时区 / 语言 | Asia/Shanghai / en-US |
| 别名 / 认证 | SURO CARBON；FCC ID `2AN87CARBON`；哥伦比亚 SIUST 注册名 BQ Carbon / BQ Aquaris X3 |

### 来历背景（据 HTCMania 考证帖）

- Mundo Reader SL（BQ）自 2019-06 起为 Suro 定制该机型，合作期约至 2020-07。
- 固件为 Encrochat 式"安全 fork"，设计上抑制用户通过 fastboot / recovery / EDL 刷写。
- 2020-06 Europol 联合行动拆解 Encrochat 加密通讯平台；BQ 2020-10 关停 JSON 更新服务，Mundo Reader SL 2021-02 破产清算。
- 另一台同机型 eMMC 为 KMDH6001DA-B422；本机为 SanDisk DH6DAB（eMMC 厂商在不同批次间有差异）。
- 硬件：USB-C、后置三摄、水滴前摄、三档硬件开关（可切断射频 / 摄像头 / 麦克风）、3600mAh 电池。

## 三、解锁 / Root 状态

| 项目 | 值 |
|---|---|
| flash.locked | 0（已解锁） |
| verifiedbootstate | orange |
| secureboot | 0 |
| veritymode | enforcing |
| ro.debuggable | 0 |
| ro.secure | 1 |
| 构建类型 | user / release-keys |
| Root 方案 | Magisk 29.0（29000），离线修补 boot 镜像后回刷 |
| magiskd | 以 root（uid=0）运行，PID 见本机进程表 |
| su | `/sbin/su -> ./magisk`；adb shell（com.android.shell）超级用户已授权 |
| Zygisk | 否（未启用） |
| Ramdisk | 是 |
| 复核命令结果 | `su -c id` → `uid=0(root) gid=0(root) context=u:r:magisk:s0`；`magisk -V` → 29000 |

## 四、本地备份清单（`edl-tool/dumps/`）

| 文件 | 大小 | 校验 / 备注 |
|---|---|---|
| `boot_a.img` | 67,108,864 B | 原厂 boot_a；SHA256 `db359a0ba23cced4715e5c573e8c8235f5da206a59c7556c3d60cde7a2c3f57f`；内核版本串与本机一致 |
| `boot_b.img` | 67,108,864 B | 与 boot_a 同哈希（双槽原厂镜像一致） |
| `magisk_patched.img` | 67,108,864 B | 当前已刷入的 Magisk 补丁镜像；SHA256 `869b266b321bbef65009cbd4c16d07653607d4e59ff46066719182d003ae3720` |
| `modemst1.img` | 2,097,152 B | NV 备份；md5 `757cdc608f0ed3bb1c56c4f25fafe82b`；几乎非零，无 15 位 IMEI 串 |
| `modemst2.img` | 2,097,152 B | NV 备份；md5 `86eb4b35d68ab150a80f6eeb77051957` |
| `persist.img` | 33,554,432 B | 98% 零字节 |
| `sec.img` | 16,384 B | 99% 零字节 |
| `storsec.img` | 131,072 B | 81% 零字节 |
| `gpt_tapion.txt` | 11,851 B | 完整 GPT 分区表（偏移 / 长度 / 标志 / UUID） |

### EDL 全分区离线备份（`dumps/partitions/`，2026-11-17 19:14）

- 方式：EDL 9008 下 `edl rl` 批量导出；合计 **6.8GB**，64 个分区镜像 + `gpt_main0.bin` / `gpt_backup0.bin`；**仅排除 `userdata`**（用户数据，不纳入刷机恢复备份）。
- 校验清单：`dumps/partitions/MANIFEST.sha256.txt`（每行 SHA256 + 字节数 + 文件名）。
- 主要大分区：`system_a.bin` / `system_b.bin` 各 2,684,354,560 B；`vendor_a.bin` / `vendor_b.bin` 各 536,870,912 B；`modem_a.bin` / `modem_b.bin` 各 115,343,360 B；`dsp_a/b.bin` 各 16,777,216 B；`mdtp_a/b.bin` 各 33,554,432 B；`persist.bin` 33,554,432 B；`logdump.bin` 67,108,864 B；`rawdump.bin` 134,217,728 B；`splash.bin` 34,226,176 B；`factory.bin` 33,554,432 B。
- boot 镜像对账：`partitions/boot_a.bin`、`partitions/boot_b.bin` 哈希 = 当前 Magisk 补丁镜像 `869b266b…3720`；原厂 boot `db359a0b…3f57f` 仍保留在 `dumps/boot_a.img`、`dumps/boot_b.img`，回滚双通道齐备。
- 备份完成后 `edl reset` 复位，设备正常回系统；复核 `su -c id` → uid=0，`magisk -V` → 29000，root 完好。
- 恢复思路：EDL `edl w <分区> <镜像> --memory=emmc --sectorsize=512` 逐分区回写；双槽分区（`*_a` / `*_b`）需两槽都写。

### NV / 基带状态结论

- modemst1/2 已初始化（非空、md5 不同），但未检出 IMEI 写入痕迹；系统侧 IMEI 全 0。
- persist / sec / storsec 基本为空。
- 跨机型 QCN 不通用（NV 项与 modem 固件绑定）；本机无同机型 QCN 可恢复。**写号不在操作范围内。**

## 五、OTA 通道排查结论（后端已死）

### 从 BqOta.apk（`/system/priv-app/BqOta`，versionName 8.3.7-12d32a）解包出的端点

| 端点 | 用途 | 实测状态 |
|---|---|---|
| `https://updates-apis.bq.com/v1/updates/devices/latest_versions` | 检查最新版本 | 不可达（HTTPS 000 / exit 35） |
| `https://apis.bq.com/v1/installedapps` | 上报已装应用 | 不可达 |
| `http://api.filters.ota.k8s.bq.com/get` | 过滤服务 | 不可达 |
| `http://devices.bq.com` | 设备信息 | 不可达 |
| `http://notification-messages.bq-services.k8s.bq.com/get` | 通知消息 | 不可达 |
| `https://bq-ota.firebaseio.com` | Firebase 同步 | 404 |

- HTTP 80 跳转至 `https://dn.com/sale/updates-apis.bq.com`（域名出售停放页，403）；DNS 多指向 GCP 停放地址 `35.173.228.115`。
- Wayback Machine（web.archive.org）CDX 核查：上述 6 个 API/通知主机均无 200 快照；`bq.com` / `www.bq.com` 主域仅有 1998 年无关旧页，`aquaris.bq.com` 无记录。即归档站未留存 OTA 接口响应或配置快照。
- 上报参数：serial / serialNumber / version / versionCode / versionName / model / deviceVersion / lastUpdateVersionCode / latestUpdate / updateType / updateTypeId / androidAppVersions。
- 已 `am force-stop com.bqreaders.ota`，停掉后台轮询死域名进程。

### 版本对照

| 机型 | 分支 / 版本 | 备注 |
|---|---|---|
| tapion（本机） | `1.0.0.6_20191129-1057` / incr 3440 | 独立分支，从未零售，预发布构建即终点 |
| Aquaris X2 Pro（zangyapro）Pie | `2.3.0_20191011-1351` / incr 1044 | 零售机型 |
| Aquaris X2 Pro（zangyapro）Q | `3.1.5_20201014-0835` / incr 666 | 零售机型 |
| Aquaris X2（zangya）Q | `3.1.5_20201014-0834` / incr 664 | 零售机型 |

零售 OTA 库中无 tapion 设备记录。

## 六、EDL 9008 评估与工具链

### 枚举与握手

- `adb reboot edl` 可进入 9008：`VID 0x05c6 / PID 0x9008`（Qualcomm QUSB_BULK，480Mb/s）；secure XBL 未拦截 EDL 枚举与 firehose 握手。
- 自动匹配通用加载器，TargetName `MSM8996`，DateTime `Feb 4 2018`。
- **无 tapion 专属 firehose / 编程器 / rawprogram / patch**；仅有 SDM660 通用 firehose（X2 / X2 Pro / Vsmart Active 1 应急包内 `prog_emmc_firehose_Sdm660_ddr_Z.elf` 等）。XDA 作者警告被篡改的 secure 定制固件与应急包不兼容，但本机实测通用加载器可完成握手与读写。

### 存储识别（getstorageinfo）

| 项目 | 值 |
|---|---|
| 存储类型 | eMMC |
| prod_name | DH6DAB |
| manufacturer_id | 21（SanDisk） |
| serial_num | 2910175839 |
| fw_version | "2" |
| block / page size | 512 / 512 字节 |
| num_physical | 4 |
| total_blocks | 122,142,720（约 64GB） |

### Mac 工具链（`edl-tool/`）

- 仓库：bkerler/edl V3.62 + Loaders 子模块；venv 为 Python 3.12，仅装核心依赖（cryptography 因 Rust 编译失败，属可选诊断链，不影响主流程）；keystone-engine 缺失（可选）。
- 运行前需存在 `logs/` 目录。
- 客户端默认误判为 UFS / 4096 扇区，必须显式指定 eMMC / 512。

可用命令形式：

```bash
# 读 GPT
./venv/bin/edl printgpt --vid=05c6 --pid=9008 --memory=emmc --sectorsize=512
# 读分区
./venv/bin/edl r <分区名> <输出文件> --memory=emmc --sectorsize=512
# 复位重启（reset 不接受 memory/sectorsize 参数）
./venv/bin/edl reset --vid=05c6 --pid=9008
```

## 七、Root 实施记录（Magisk 29.0）

1. EDL 只读备份原厂 `boot_a.img` / `boot_b.img`（哈希一致，内核串核对无误）。
2. `adb reboot` 回系统；推送 `boot_a.img` 到 `/sdcard/Download/`。
3. 安装 `magisk-v29.0.apk`（arm64-v8a）；授予存储权限。
4. Magisk 安装页：保持"强制加密"勾选 → 方式选"选择并修补一个文件" → 选 `boot_a.img`。
5. 补丁日志：识别原厂 boot → 修补 ramdisk → 重打包；产物 `/sdcard/Download/magisk_patched-29000_Takr3.img`，拉回 Mac 存为 `dumps/magisk_patched.img`。
6. fastboot 双槽回刷：
   ```bash
   fastboot flash boot_a dumps/magisk_patched.img
   fastboot flash boot_b dumps/magisk_patched.img
   fastboot reboot
   ```
7. 启动后 magiskd 以 root 运行；Magisk 主页识别"当前 29.0 (29000)"；超级用户列表中开启 Shell（com.android.shell）授权。

### 回滚 / 恢复原厂启动

```bash
# fastboot 方式（优先）
fastboot flash boot_a dumps/boot_a.img
fastboot flash boot_b dumps/boot_b.img
fastboot reboot

# 或在 Magisk App 内：卸载 Magisk → 恢复原厂 boot
# EDL 兜底（设备进 9008 后）
./venv/bin/edl w boot_a dumps/boot_a.img --memory=emmc --sectorsize=512
./venv/bin/edl w boot_b dumps/boot_b.img --memory=emmc --sectorsize=512
./venv/bin/edl reset --vid=05c6 --pid=9008
```

## 八、系统内与安全 fork 相关的预装组件

> 已 root，可离线解包分析；改动前必须先备份对应分区。

| 组件 / 包 | 作用判断 |
|---|---|
| `BqOta` | OTA 轮询（后端已死，已强制停止） |
| `BqFirstBoot` | 首次开机 / 激活流程，重点排查对象 |
| `BqTestSuite` | 产线测试套件 |
| `bqtool` | 厂商工具 |
| `BqMicIsolation` | 麦克风隔离（对应硬件静音开关） |
| `BqAccScan` | BqAccScan 软键盘（已禁用） |
| `FaceLock` | 面部解锁 |
| `SecureElement` | 安全元件服务 |
| `remoteSimLockAuthentication` / `remotesimlockservice` | 远程 SIM 锁 / 鉴权服务，重点排查对象 |
| `com.qualcomm.qti.services.secureui` | 高通安全 UI |
| `BlockedNumberProvider` | 号码拦截 |
| 第三方应用 | 仅 `com.topjohnwu.magisk` |

## 九、后续可折腾方向 · 可行性矩阵

| # | 方向 | 可行性 | 依据 / 约束 | 主要风险 | 建议下一步 |
|---|---|---|---|---|---|
| 1 | 整机分区离线备份（system_a / vendor_a / modem_a / xbl / abl / dsp / bluetooth / vbmeta 等） | **已完成** | EDL `rl` 全分区导出至 `dumps/partitions/`，含 SHA256 清单；仅排除 userdata | 占用 Mac 磁盘；误写分区可变砖 | 已作为后续动系统 / 移植的兜底回滚点 |
| 2 | 离线分析 secure fork 激活 / 远程锁逻辑 | 中 | root 后可读 `/system`、`/vendor`、init rc、`BqFirstBoot`、远程锁服务与 sepolicy | 误删系统组件可能导致无法启动；改动前先备份 | 解包 system/vendor，搜激活校验、远程鉴权、账号绑定相关包名与服务，判断是本地锁还是依赖已死后端 |
| 3 | GSI 通用系统镜像试用（Android 9 同代） | **已实测：Android 9 GSI 点亮 + 相机可用**；Android 14 跨代 bootloop | `ro.treble.enabled=true`；vendor 为 Android 9 blob，**必须选同代 GSI**。Android 9 / phh v123 vanilla 成功 | 相机黑屏是左侧物理开关在隐私档（非 HAL 不兼容），拨第 1 档即解决；userdata 需格式化为明文（见第十二节） | 已刷 b 槽验证；退路是 `set_active a` + EDL 全备份 |
| 4 | LineageOS 等第三方 ROM 移植 | 低 | 无 tapion 适配、无内核源码、社区基数为零；可参照 zangyapro（X2 Pro，同 SDM660），但设备树 / 分区布局 / 调制解调器差异大 | 工作量极大，变砖风险高 | 暂不投入；除非方向 1、2 产出可复用的分区与 blob 清单 |
| 5 | TWRP / 自定义 recovery | 低 | A/B 设备且 ramdisk 位于 boot；无现成适配 | 同上 | 暂缓；若 GSI 方向走通再评估 |
| 6 | 官方 OTA / 升级 Android 10+ | 死路 | OTA 后端域名出售下线，厂商破产，机型从未零售 | — | 不再追踪官方更新 |
| 7 | 获取原厂 stock ROM | 死路 | 公开渠道不存在；固件聚合站为 SEO 垃圾页，无真实 tapion 包 | 刷入来源不明的包有变砖 / 植入风险 | 不下载、不使用任何第三方站提供的"tapion 固件" |
| 8 | IMEI 修复 / 写号 | 不做 | 安全边界；NV 项与 modem 固件绑定，无同机型 QCN，跨机型 QCN 不通用 | 违规 / 变砖 | 仅保留只读 NV 备份，不生成写号步骤 |
| 9 | 基带通话 / 短信功能 | 低 | 本机 IMEI 全 0、NV 未写号，不具备正常通话条件；Wi-Fi / 蓝牙不受影响 | — | 按 Wi-Fi 玩具机使用 |
| 10 | 内核 / 驱动逆向 | 低（收藏向） | 无内核源码，成本极高 | 投入产出比低 | 仅在方向 1 备份完成后按需分析内核配置与驱动节点 |
| 11 | 硬件收藏 / 拆机记录 | 可行 | 三档硬件开关、机身 SURO CARBON 编号、FCC 认证齐全 | — | 记录硬件编号、主板 / 排线 / 电池标识，作为藏品档案 |

### 关于"是否定死在 Android 9"

- **官方路径**：是的，定死在 Android 9，且没有任何官方后续版本。
- **非官方路径**：唯一还沾边的升级可能是 GSI（方向 3），受 vendor Android 9 blob 与无适配限制，预期多数外设不可用；第三方 ROM / 内核移植在可预见条件下不具备社区与源码基础。
- 现实定位：在保住已 root 当前系统的前提下，价值最高的动作是**方向 1（整机离线备份）**与**方向 2（离线拆解锁机逻辑）**。

## 十、市场 / 流通情况

- price.com.hk 检索到一台二手挂牌（`https://www.price.com.hk/product.php?p=579474`），本次从本机网络抓取失败；据描述该机流通量极低，几乎没有二手固件或配件流转。
- HTCMania 同机型求固件帖（2021-05）最终结论：无公开 stock 固件，二手持有者可选退货、报警或留作收藏。

## 十补、刷机社区与固件资源普查（2026-11-17）

| 社区 / 渠道 | 检索关键词 | 结果 |
|---|---|---|
| XDA Forums | tapion / Aquaris X3 / Suro Carbon | 无对应机型帖，无补丁、附件或 recovery |
| 4PDA（4pda.to / w3bsit3-dns） | aquaris x3、tapion、suro、прошивка | 无机型帖；命中均为无关帖子与用户设备列表 |
| LineageOS 官方设备列表 | bq 全系列 | 收录 E5s / M5 / U / U Plus / X / X Pro / X2(zangya) / X2 Pro(zangyapro) / X5 / X5 Plus；**无 tapion**；zangya、zangyapro 已停止维护 |
| Needrom | aquaris x3、suro carbon | 仅有 X2 / X2 Pro 的 EDL/QFIL 应急包，无 X3 |
| Hovatek | bq aquaris x3、tapion | 无对应固件帖 |
| HalabTech | BQ 固件目录 | 仅 Aquaris X / X2 系列，无 X3 |
| GitHub | tapion device tree / boot / dump | 仅 zangyapro 占位设备树（androidblobs/device_bq_zangyapro），无 tapion 仓库 |
| 固件聚合站（gofirmware / firmwareoficial / easyfirmwarex 等） | suro carbon、aquaris x3 | SEO 垃圾页，无真实安装包；**不要下载此类站点提供的"tapion 固件"** |
| Telegram / 泄露渠道 | suro carbon dump leak | 未检索到存档或转存 |
| 规格库（Heureka、cena-vykon、DeviceAtlas、Camera FV-5） | aquaris x3 | 仅有硬件参数档案，无软件资源 |
| FCC / device.report | 2AN87CARBON | 认证测试报告 + 一份 Aquaris X3 用户手册 PDF；SAR 报告内列出的是工程测试机 IMEI，**不可写入本机** |
| 二手拍卖（bigvalleyauction.ca） | suro carbon | 一台零件机拍卖（parts only），无任何附件 |

**普查结论**：公开刷机社区不存在 tapion 可复用的固件、boot、recovery、设备树或 dump；与 OTA 后端下线、EDL 无专属编程器的结论互相印证。跨机型可参照的最近平台仍是 zangyapro（X2 Pro，SDM660），但设备树、分区布局、调制解调器与传感器配置差异显著，不能直接套用。

### 规格库交叉核对到的硬件参数

6.3" IPS 1080×2340、SDM660、4GB RAM / 64GB eMMC、3600mAh、Android 9、后置三摄 + 水滴前摄、后置指纹、NFC、双卡混合卡槽、USB-C。

## 十补二、与 Aquaris X / X2 / X2 Pro 硬件对比

| 维度 | Aquaris X（bardock） | Aquaris X2（zangya） | Aquaris X2 Pro（zangyapro） | tapion / Aquaris X3（本机） |
|---|---|---|---|---|
| 发布时间 | 2017-06 | 2018-05 | 2018-05 | 2019-11 构建，未零售 |
| SoC | SD626（MSM8953 Pro），8×A53 2.2GHz，Adreno 506 | SDM636，Kryo260 4×1.8+4×1.6，Adreno 509 | SDM660，Kryo260 4×2.2+4×1.8，Adreno 512 | SDM660，Adreno 512（本机实读 board.platform=sdm660） |
| RAM | 3/4GB LPDDR3 | 3/4GB LPDDR3 | 4/6GB LPDDR3 | 4GB |
| 存储 | 32/64GB，microSD≤256 混合槽 | 32/64GB，microSD≤256 | 64/128GB，microSD≤256 | 64GB eMMC SanDisk，microSD≤256 混合槽 |
| 屏幕 | 5.2" 1080×1920 16:9 IPS LTPS，423ppi | 5.65" 2160×1080 18:9 IPS LTPS，427ppi | 5.65" 2160×1080 2:1 IPS LTPS，427ppi | 6.3" 1080×2340 19.5:9 IPS，水滴前摄 |
| 后置相机 | 单摄 16MP f/2.0，双色调 LED | 12MP + 5MP 景深 | 12MP + 5MP 景深 | 12MP + 5MP + 8MP 三摄 |
| 前置相机 | 8MP f/2.0 | 8MP | 8MP | 13MP |
| 电池 | 3100mAh 不可拆 | 3100mAh | 3100mAh，QC4 18W | 3600mAh |
| 蓝牙 | 4.2 A2DP aptX | 5.0 aptX | 5.0 aptX | 系统属性 / 手册未标注版本 |
| Wi-Fi | a/b/g/n/ac 双频 | b/g/n/ac | b/g/n/ac | 2.4 / 5.5 / 5.8GHz 双频 |
| 3.5mm 耳机孔 | 有 | 有 | 有 | 无（内核无 h2w 开关节点，手册产品概览未列；未拆机复核） |
| USB | Type-C 2.0 OTG | Type-C 2.0 OTG | Type-C 2.0 OTG，支持 DP 输出 | Type-C 2.0 OTG |
| FM 收音机 | 有 | 有 | 有 | 手册未列 |
| NFC / 指纹 | 有 / 后置 | 有 / 后置 | 有 / 后置 | 有 / 后置 |
| 尺寸 / 重量 | 146.5×72.7×7.9mm | 150.7×72.3×8.25mm | 150.7×72.3×8.35mm | 158.92×75.49×8.31mm，176g |
| 出厂系统 | Android 7.1（可升 8.1） | Android 8.1 Android One | Android 8.1 Android One | Android 9 API 28 |

**要点**：tapion 与 X2 Pro 同属 SDM660 / Adreno 512 平台，性能高于 X2（636）和 X（626）；但 RAM 仅 4GB，低于 X2 Pro 的 6GB 顶配。屏幕尺寸与比例最新（6.3" 水滴全面屏），影像规格最高（三摄 + 13MP 前摄），电池大 500mAh，机身也最大最重；相对老三台砍掉了 3.5mm 耳机孔。平台同源是 EDL 通用 firehose 能在本机握手的硬件基础。

## 十一、参考链接

- HTCMania 考证帖：https://www.htcmania.com/archive/index.php/t-1597147.html
- FCC ID 图库（2AN87CARBON）：https://fccid.io/2AN87CARBON/External-Photos/External-photos-4663416
- 哥伦比亚 SIUST 注册 PDF：http://www.siust.gov.co/siic-archivos/modelos/pdf/2020513083.pdf
- Europol 拆解 Encrochat 公告：https://www.europol.europa.eu/newsroom/news/dismantling-of-encrypted-network-sends-shockwaves-through-organised-crime-groups-across-europe
- XDA Aquaris X2 / X2 Pro EDL 应急包指南：https://forums.xda-developers.com/t/howto-aquaris-x2-x2-pro-emergency-package-qfil-edl-unbrick.4239267/
- bkerler/edl 仓库：https://github.com/bkerler/edl
- Loaders 子模块：https://github.com/bkerler/Loaders

## 十二、GSI 折腾记（2026-11-22）

> 目标是验证"同代 GSI 能否点亮 + 中文 + 联网 + root + 相机"。结论：**Android 9 GSI 全部成功**，相机黑屏是物理开关档位问题（拨到第 1 档即出图），非 GSI 死结。

> 这一方向的配套文件（开机动画、Open Camera、相机自启修复脚本）已归到 [gsi/](gsi/README.md)。

### 12.1 两次尝试对比

| 轮次 | GSI | 结果 | 卡点 |
|---|---|---|---|
| 1 | TrebleDroid Android 14（`system-td-arm64-vanilla`，2.06GB） | ❌ bootloop | 版本跨太大（vendor Android 9 / system Android 14），直接起不来；已切回 a 槽 |
| 2 | phh v123 `system-arm64-ab-vanilla-nosu.img.xz`（AOSP 9.0，451MB 压 / 1441MB 解） | ✅ 完整点亮 | 卡开机动画 → 查出是 `/data` FDE 加密格式不匹配 |

### 12.2 Android 9 GSI 刷入步骤（已验证）

```bash
# 1. 镜像本身就是 sparse（magic ed26ff3a），免 img2simg 转换，直接刷
xz -dk phh-v123-arm64-ab-vanilla.img.xz        # 解压 1441MB
adb reboot bootloader
fastboot flash system_b phh-v123-arm64-ab-vanilla.img
fastboot flash boot_b  tapion_boot_a_magisk.img  # 用 a 槽已 Magisk patch 的 boot（两槽均 64MB）
fastboot erase vbmeta_b                          # 跳过 AVB 校验（本机 vbmeta 无 magic）
fastboot set_active b
fastboot reboot
```

**关键坑 1：`/data` 加密格式。** 首次启动卡开机动画——adb 能进、native HAL 全活（modem/audio/sensor），但无 zygote/system_server。查 footer 有 `aes-xts` / `DKMK` = 原厂 **FDE 全盘加密**，而 phh GSI 的 `/vendor/etc/fstab.qcom` 里 /data 行是明文（`wait,check,resize,crashcheck,quota,reservedsize=128M`），挂不上 → vold 报 `Read-only file system` → framework 起不来。
- `fastboot erase userdata` **不够**（全 0 后 fs_mgr 不认），必须 **`fastboot format:ext4 userdata`**（mke2fs 写空 ext4）。格式化后约 30s 点亮。
- `metadata` 分区不存在（erase 报 Check device console），无妨——本机用 FDE 不用 metadata 加密。
- userdata 是 a/b 共享分区：格式化后切回 a 槽原厂会因 FDE fstab 重新加密并走首次设置向导（EDL 全备份可完全恢复）。

**关键坑 2：dump boot 分区。** 本机 `dd` 是精简版，不认 `bs=1M`，必须用 `bs=1048576`。ramdisk 是 gzip 压缩的，`strings` 搜不到 magisk 标记属正常；boot_a ≠ boot_b 即证明 patch 过。

### 12.3 验收结果（重启后持久化）

| 项 | 状态 | 证据 |
|---|---|---|
| 系统 | ✅ | `ro.build.fingerprint=...treble_arm64_bvN/phhgsi_arm64_ab:9/PQ3B.190801.002/191210:userdebug/test-keys`，槽 `_b`，`boot_completed=1` |
| 中文 | ✅ | `persist.sys.locale=zh-CN` 重启后保持；锁屏"没有 SIM 卡/已充满电/12月11日周三"全简体中文 |
| 联网 | ✅ | wlan0 `172.16.11.239/21`；Google generate_204 探测被墙会误报"无网络"，实际内网通 |
| root | ✅ | boot 内 Magisk 29.0（29000），普通 shell `su -c id` → `uid=0(root) context=u:r:magisk:s0`。修复见下 |
| 相机 | ✅ 已修复并实测 | 物理三档 Safety Switch 拨到第 1 档 Normal 后，Open Camera 前后摄均出图，4032×3016 JPEG 拍摄成功；非 GSI 缺陷。已知瑕疵：快速连点切换偶发弹窗、再点一次恢复（见 12.4） |

### 12.3.1 root 修复（su 被拒的根因与三段修法）

Magisk 主页弹"异常状态：检测到不属于 Magisk 的 su 文件"——phh GSI 镜像自带 2019 年的 `/system/xbin/su`（`-rwsr-x--- root shell`），Magisk 检测冲突后**拒绝所有 su 请求**（`su: request rejected (2000)`），即使数据库 policies 表已授权也无效。SELinux permissive 也不能绕过（已排除 policy 问题）。

```bash
# ① 删除 GSI 预置老 su（本机 / 即 system，不是 /system 挂载点）
adb root
adb shell 'magisk --unlock-blocks; mount -o rw,remount /'
adb shell 'cp /system/xbin/su /data/local/tmp/su.phh-backup; rm -f /system/xbin/su'
adb shell 'mount -o ro,remount /'
# ② Magisk app 主页弹"修复运行环境"→ 确定（自动重装+重启）；若未弹则手动重启一次
# ③ 重启后 Magisk app → 超级用户 → [SharedUID] Shell / com.android.shell 开关打开
# 验证
adb shell 'su -c id'   # uid=0(root) ... context=u:r:magisk:s0
```

### 12.4 相机：修好服务自启 + 拨对物理开关，前后摄已出图

**问题 1（已根治）：相机 provider 服务不启动。** vendor rc `/vendor/etc/init/android.hardware.camera.provider@2.4-service.rc` 里有 `disabled`，且只在 `on property:vold.decrypt=trigger_restart_framework` 时 start。data 改为明文后该属性永不触发 → 服务永不启动。修法：

```bash
adb root
adb shell 'magisk --unlock-blocks; mount -o rw,remount /vendor'
adb shell 'cp /vendor/etc/init/android.hardware.camera.provider@2.4-service.rc /vendor/etc/init/camera.rc.bak'
adb shell 'sed -i "/^    disabled$/d" /vendor/etc/init/android.hardware.camera.provider@2.4-service.rc'
adb reboot   # 验证 init.svc.vendor.camera-provider-2-4 = running
```

摄像头硬件本身完全正常：`dumpsys media.camera` 识别 4 摄像头 / 8 逻辑设备，`/dev/video0-6,32,33` 齐全。

**问题 2（app 层绕过）：AOSP Camera2 必崩。** 自带 `com.android.camera2`（2.0.002）报 `CameraDeviceInfo.isFacingFront()` NPE。改用 F-Droid 版 **Open Camera**（`net.sourceforge.opencamera` v1.56.2 / vercode 96），app 稳定、中文界面、快门/切换/图库 UI 齐全。

**问题 3（真因已查明：物理硬件开关，非软件问题）：取景器黑屏。** Open Camera 能连上摄像头（Active Camera Clients 有它）但无画面，日志报：
```
processCaptureRequest: Function not implemented (-38)      ← 表象
sensor_write_i2c_setting: failed → sensor_apply_exposure: failed
mm_stream_streamon: Module StreamON failed: rc=-1
```
用完整 root 抓 **dmesg** 看到真正根因：
```
msm_sensor_power_up : Camera slider disabled                 ← 摄像头硬件开关关闭！
msm_sensor_match_id: imx486 / s5k4h7yx / s5k5e9yx: read id failed rc -22
i2c-msm-v2: NACK: slave not responding, ensure its powered   ← sensor 没供电
```
本机有**物理三档硬件开关**，BQ 官方用户手册（[FCC 文档](https://fccid.io/2AN87CARBON/User-Manual/User-manual-4663683.pdf)）明确定义，位于**机身左侧**（形态类似一加 1/2、iPhone 4/5 的静音拨键）：
- **第 1 档 Normal**：全部功能开启（摄像头可用）✅
- **第 2 档 Privacy**：禁用摄像头 + 麦克风
- **第 3 档 Total privacy**：禁用摄像头 + 麦克风 + 数据

之前拨在第 2/3 档 → sensor 不供电 → I2C 全 NACK → streamon 失败 → 连锁报 ENOSYS -38。
- **已排除**：① 强制 Camera1 API（底层仍走 Camera3 桥接）；② SELinux permissive（无 avc denied）；③ HAL ABI 不匹配（早期误判，dmesg 证明 HAL 正常，是 sensor 没电）；④ sendevent 注入 slider input 按键（驱动读 GPIO 物理电平，注入无效）；⑤ GPIO 234/235 被驱动独占无法 export。
- **解法（已实测有效）**：把左侧 Safety Switch 拨到**第 1 档 Normal**，无需重启，重开 Open Camera 即出图。软件无法绕过。
- **验收结果（2026-11-22）**：拨到第 1 档后 `slider_int0_state=1`、`slider state=1`；Open Camera 后摄取景器实时出图、前摄（ID:2）也出图；点击快门成功保存 `/sdcard/DCIM/OpenCamera/IMG_20191211_004532.jpg`，**4032×3016 全分辨率 JPEG（2.4MB）**，Exif 机型 `Phh-Treble vanilla` / `treble_arm64_bvN`，logcat 有 `jpeg_hw w 4032 h 3016` + `QCamera JPEG callback status=0`。成像正常无黑屏/花屏/绿屏。
- 4 个 sensor：imx486（主）/ s5k4h7yx / s5k5e9yx 等。原厂 BqCamera app 不在 vanilla GSI 中（vendor 配置的 `com.bq.camerabq`）。

**已知小瑕疵（未根治，可接受）：快速连点切换摄像头偶发弹窗。** 慢速单次切换前后摄完全正常；但快速连续点切换时，Open Camera 1.56.2 会弹"打开相机失败。相机可能正被其它程序使用？ID:2/ID:4"，**再点一次即恢复**。日志证据：`EVICT device 2 client ... Evicted by same PID`（app 自己抢占自己的旧实例）+ 副摄实例初始化 `Failed to initialize camera "1": Function not implemented (-38)`。本质是 Open Camera 切换时序竞态 + 高通老 HAL 的边界问题，非功能故障。
- 试过且无效：切 Camera2 API（已恢复 camera1）、升级 Open Camera（1.56.2 已是最新版）。
- 换 App 结论：Fossify/Simple Camera 要求 Android 10+（改 minSdk 强装会 `NoSuchMethodError` 崩溃），Libre Camera 1.9.1 兼容 Android 9 但无切换按钮（多摄切换是该 App 未实现的 roadmap）。**Open Camera 仍是本机最优解**。

> ⚠️ **折腾禁区**：这台机器读 `/sys/kernel/debug/gpio` 会触发内核 panic，掉进高通 ramdump 模式（USB PID 0x900e）。救援方法：底层发 SAHARA_RESET_STATE_MACHINE_ID(0x13) 复位协议状态机 + 带 sdm636 firehose loader 走 `sahara.cmd_reset()`，通常 1-2 轮即可拉回正常 adb（0x4ee7）。**永远不要读这个 debugfs 文件。**

**附带踩坑**：用 `sed -i 's/.../...\n.../'` 改 Open Camera 的 shared_prefs 时，本机 sed 不认 `\n`，会把 XML 写成一行损坏文件，app 启动后重建配置、注入的值丢失。改用本地生成完整 XML 再 `adb push` + `chown 10075:10075` + `chmod 660`。

### 12.5 当前状态与退路

- 设备停在 **b 槽 GSI 桌面**，SELinux enforcing，相机服务自启修复保留，Open Camera 已装且**前后摄均出图、拍照成功**（左侧 Safety Switch 已在第 1 档 Normal）。
- **退路完好**：EDL 64 分区全备份（see 第四节）+ a 槽原厂 system/boot 完好；`fastboot set_active a` 可随时切回。
- **配套镜像已上传仓库 Release**：[tapion-gsi-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-gsi-v1)（`phh-v123-arm64-ab-vanilla-nosu.img.xz` 451MB + `magisk_patched_boot-29.0.img` 67MB + `SHA256.txt`）；EDL 全分区 6.8GB 备份见 [tapion-edl-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-edl-v1)。

### 12.6 Android 10 GSI 一次点亮（phh v222，2026-11-22）

在 Android 9 v123 收官后转向 Android 10，b 槽一次点亮，体验整体优于 Android 9。

- **镜像**：phh v222 `system-quack-arm64-ab-vanilla.img.xz`（AOSP 10.0，2020-08-06，压缩 493MB，解压 1.6GB，sparse 魔数 `3aff26ed`）。GitHub 直连 2KB/s 死水，走代理 `172.16.14.227:12334` 达 1.14MB/s，10 分 19 秒下完，`xz -t` 校验通过。
- **刷机**：`fastboot flash boot_b tapion_boot_b_stock.img` → `flash system_b phh-v222-arm64-ab-vanilla.img`（sparse 4 片 46s）→ `erase vbmeta_b` → `format:ext4 userdata` → `reboot`。**Android 9 vendor 跑 Android 10 GSI 完全可行（跨 1 代）**，对比 Android 14 跨 5 代 bootloop 差别明显。
- **系统身份**：Android 10 / SDK 29 / 安全补丁 2020-08-05 / b 槽 / `Aquaris_X3` / `tapion` / flavor `treble_arm64_bvS-userdebug`。中文 `persist.sys.locale=zh-Hans-CN` 重启后生效。
- **root**：v222 是 userdebug，`adb root` 直通，`uid=0 context=u:r:su:s0`；Magisk 29.0（29000）+ Magisk app 亦在，systemless 挂载可用。SELinux Enforcing。
- **相机**：Open Camera 1.56.2 装好授权后，后摄 ID:0、前摄 ID:1 均出图；拍照 `IMG_20200805_202603.jpg` 4032×3016 / 2.2MB。**Android 9 的"快速连点切换弹窗"雷区在 v222 消失**：快速连点 5 次切换，event log 全程干净 DISCONNECT→CONNECT，无 EVICT/REJECT，进程存活。证实该竞态是 phh v123 HAL 层问题，v222 已修好。
- **回退**：`fastboot set_active a` 回原厂；或重刷 phh v123（Release `tapion-gsi-v1`）；boot_b stock 镜像已归档。

**硬件侦察（2026-12-12 续折腾）**：当前 b 槽 Android 10 稳定运行，逐项清点硬件底牌——
- **NFC**：NXP HAL `vendor.nxp.hardware.nfc@1.1-service` + `com.android.nfc` 均 running，`nfc.initialized=true`，chip `0x41` / fw `11.01.18`；`svc nfc enable` 后 `mState=on`。feature 含 `android.hardware.nfc.hce` + `hcef`，HCE 硬件支持确认。`Default route: secure element`，但 HCE 服务列表为空（需装卡模拟 App 注册 AID 才激活路由）。
- **指纹**：`android.hardware.biometrics.fingerprint@2.1-service` running，feature 声明有，但 `dumpsys biometrics` 无 sensor/enroll 记录 → 服务在、传感器未见响应，可用性待实机验证。
- **蓝牙**：`bluetooth@1.0-service-qti` + `com.android.bluetooth` running，`state: ON`。
- **GPS/GNSS**：`vendor.qti.gnss@2.0-service` + `qti_gnss_service` running；室内触发定位见 `GNSS_KPI_START/END`（引擎启动），`Gnss Location Data:: not valid` 系室内未搜到星，冷启动待户外验证。
- **性能**：小核/大核 governor 均 `interactive`；小核 available governors 含 `conservative/ondemand/userspace/powersave/performance`，小核当前 1843MHz / 大核 1114MHz。电池 74% / 22°C 健康。
- **Google 服务**：vanilla 版零 GMS（仅 4 个 AOSP cutout 包），可补 GApps。

**NFC 卡模拟（门禁/公交）可行性真相**：
- 硬件层完全支持——NFC 控制器 `0x41`（NXP）、固件 `11.01.18`，feature 声明 `android.hardware.nfc.hce` + `hcef`，系统 `/dev` 有 `qseecom`（高通 TrustZone 安全环境）+ `seemplog`，`dumpsys nfc` 显示 `Default route: secure element`。即 eSE/HCE 两条路都具备物理条件。
- 但 **`mTechMask=0`、HCE 服务列表为空**：HCE 路由默认不激活，须由 App 注册 AID 才开启。这是 Android 正常设计，不是故障。
- **现实结论**：门禁卡能否模拟，取决于门禁读头类型，不是纯软件问题——
  - 若门禁是 **Mifare Classic / 纯 UID 卡**（老小区常见）：需模拟卡片 UID，Android 标准 HCE 做不到，须 root 下改 NFC 固件/hook（GSI 上风险极高，且 eSE 通常不开放写入）。
  - 若门禁是 **CPU 卡 / 读 AID 的应用**（部分新门禁、公交）：HCE 可尝试，但需拿到卡片的 AID + APDU 交互脚本，且很多系统校验 SE 硬件而非 HCE。
  - 公交卡基本依赖厂商 SE + 证书，HCE 无法凭空模拟。
- 本机 `dumpsys nfc` 出现疑似 AID/密钥字串（已模糊处理），但无有效服务绑定。**不建议为门禁模拟 root hook NFC 固件**——投入产出比低，且可能触发 EDL。若确实要玩，先在备用机验证门禁类型，再决定是否在本机尝试。

**GApps 安装成功（2026-12-12）**：vanilla GSI 补上完整 Google 服务，Play 商店实测可开、界面中文。

- **镜像**：MindTheGapps-10.0.0-arm64（133.3MB，`arch=aarch64` / `version=29`，匹配 SDK 29）。archive.org 备份源 `MindTheGapps-10.0.0-arm64-20220224_161733.zip`，直连 ~250KB/s；用 curl 分 8 段并行下载再 `/bin/cat` 合并（`unzip -t` 校验通过）。
- **⚠️ aria2 踩坑**：WorkBuddy 环境的 aria2c 1.37 有配置坑——`--proxy-method` 报 must be get/tunnel、`--conf-path=/dev/null` 报配置文件不存在，反复秒退。**改用 curl 分段并行**，稳。
- **安装踩坑（关键，两条都踩了）**：
  1. **路径坑**：phh GSI 是 system-as-root，`/`（rootfs，inode 2）与 `/system`（inode 69）是**不同目录**。framework 只扫描 `/system/priv-app`。第一次 `adb push` 到 `/priv-app` → 系统不认，包没注册。
  2. **pm install 坑**：用 `pm install` 装 GMS apk 会装到 `/data/app` 成普通用户 app，缺签名级权限 → Play 商店启动崩 `SecurityException: reading GservicesProvider requires READ_GSERVICES`（`READ_GSERVICES` 是 prot=normal，`pm grant` 也拒："not a changeable permission type"）。**必须装成系统应用**。
- **正确做法（已验证）**：
  ```sh
  adb root
  # 卸载之前误装的普通版
  for p in com.android.vending com.google.android.gms com.google.android.gsf \
           com.google.android.googlequicksearchbox com.google.android.partnersetup \
           com.google.android.feedback; do pm uninstall $p; done
  magisk --unlock-blocks
  mount -o rw,remount /
  # 解压 zip，把 system/ 内容推到【/system/】而非 /
  cd <extracted>/system && adb push ./ /system/
  # 权限：目录 755；.sh 和无扩展名 755；其余 644；全部 root:root + system_file context
  # 删除 /system/product/priv-app/Provision 避免 SetupWizard 冲突
  mount -o ro,remount /
  adb reboot
  # 重启后 framework 自动扫描 /system/priv-app，codePath=系统路径，签名权限齐全
  ```
- **验收结果**：重启后 GMS 全家桶自动注册（`pm path com.android.vending` → `/system/priv-app/Phonesky/Phonesky.apk`）；8 个进程稳定（gms.persistent / gms / gservices / gapps / vending / 搜索 / PartnerSetup）；Play 商店 `com.google.android.finsky.unauthenticated.UnauthenticatedMainActivity` 正常 Resume，中文欢迎页 + 登录按钮完整显示，无崩溃。截图 `gapps/playstore-proof2.png`。Play 商店版本 15.2.67。
- **未装**：SetupWizardPrebuilt / AndroidMigratePrebuilt / MarkupGoogle（可选，避免触发首次设置向导）。`PrebuiltExchange3Google` 用 pm install 时装失败（v2 签名被剥离），走系统应用路径不影响。
- **root / 相机 / NFC 均未回退**：重启后 `adb root` 仍直通（`context=u:r:su:s0`），Open Camera 在，NFC `mState=on`。

### 12.7 Android 11 GSI 跨两代一次点亮（phh v312，2026-12-12）

Android 10 GApps 装成后继续向上冲，b 槽刷 phh v312 Android 11 GSI，**跨 2 代（vendor 仍是 Android 9）一次点亮，无 bootloop**。

- **镜像**：phh v312 `system-roar-arm64-ab-vanilla.img.xz`（AOSP 11.0「roar」，2021-08-11 发布，490MB，解压 1.575GB，sparse 魔数 `3aff26ed`）。GitHub 直连/代理均 ~350KB/s 单线程，8 段并发下载。
- **下载踩坑**：8 段中第 6 段中途断连只剩 31MB（应 61MB），合并后 `xz -t` 报 corrupt。**只补下坏的那一段**（`curl -r 起止`）再重新合并即可，不必整体重下。
- **刷机**：`flash boot_b tapion_boot_b_stock.img` → `flash system_b system-roar-arm64-ab-vanilla.img`（4 片 56s）→ `erase vbmeta_b` → `format:ext4 userdata` → `set_active b` → `reboot`。首次开机 dexopt 慢，约 2 分钟才 `boot_completed=1`；二次重启 42s。
- **身份**：Android 11 / SDK 30 / 安全补丁 2021-08-05 / b 槽 / `phhgsi_arm64_ab`（v312 build.prop 未继承 vendor 的 device 名，正常）。
- **验收全过**：`adb root` 直通（`uid=0 context=u:r:su:s0`，userdebug/debuggable=1）；桌面 launcher3 QuickstepLauncher 正常；中文 `persist.sys.locale=zh-Hans-CN` 重启后生效（桌面"图库"等中文可见）；NFC `mState=on` + NXP HAL running；相机 Open Camera 1.56.2 后摄 ID:0 取景器出图、拍照 `IMG_20210811_083523.jpg` **4032×3016 全分辨率 2.39MB**，跨代无降级。
- **⚠️ 限制**：v312 vanilla 解压后 1.575GB，`/system` 仅剩 **32MB**——**装不下 MindTheGapps**（需 ~234MB）。本代 GApps 放弃（Android 10 v222 上已实现完整 GApps，可随时回退）。若强要 GApps，改刷 v312 的 `gapps` 变体（743MB）。
- **退路完好**：a 槽原厂 + boot_b stock 镜像（~/Downloads）+ phh v123/v222 镜像（本目录）三重载；`fastboot set_active a` 回原厂，重刷 v222 回 Android 10+GApps。
- **证据**：`bq-x3/android11-desktop-proof.png`（中文桌面）、`camera-android11-proof.png`（取景器）、`camera-android11-shot.jpg`（4032×3016 实拍）。

### 12.8 系统镜像容量跨代对比 + vendor 约束调研（2026-12-12）

为判断"能否改 super 分区冲 A16"做的专题调研，结论是**分区不是真瓶颈，内核才是**。

**① 各代 GSI 镜像容量实测 + 官方数据**

| Android | 项目/版本 | vanilla 下载 | gapps 下载 | sparse 文件系统真实大小 | 来源 |
|---|---|---|---|---|---|
| 9 | phh v123 | 430MB | 574MB | **2048MB** | 本机镜像 sparse header 实测 |
| 10 | phh v222 | 493MB | 714MB | **1692MB** | 本机实测 |
| 11 | phh v312 | 468MB | 746MB | **1535MB** | 本机实测 |
| 12 | phh v416 | 578MB | 891MB | — | GitHub releases API |
| 13–15 | phh 停更（末版 v416 / 2022-11） | — | — | — | 无统一基线 |
| 16 | Infinity X 3.x | ~950–1100MB | ~1250–1400MB | — | GitHub releases API |
| 17 | Infinity X 4.3 | 987MB | 1574MB | — | GitHub releases API |

- **反直觉点**：A9→A11 的 vanilla 下载体积一直 430–493MB，但 phh 把稀疏镜像的 apparent size 从 2048MB **主动缩到 1535MB**，为兼容小分区老机。所以"下载包变大"≠"要占更大分区"——A11 只剩 32MB 是系统本体（1.4GB）撑满 1.5GB 容器所致，不是镜像变大。
- **真实拐点在 A13**：phh 停更后第三方 ROM 接盘，vanilla 跳到 ~1GB、GApps ~1.4GB；厂商完整系统更夸张（如 ColorOS 17 镜像展开后 12GB）。现代机 super 分区普遍 4–8GB 就是为此。
- **tapion 物理约束**：`system_a`/`system_b`（mmcblk0p15/p16）各 2684354560 B = 2.5GB 固定分区；vendor 488MB；data 50GB。A16 镜像虽下载 1GB，刷进去要占 2.5GB+，本机放不下。

**② 改 super 分区可行性（未执行，仅侦察）**

- ✅ 设备上 `/system/bin/sgdisk` 现成可用，GPT 可直接改；
- ✅ `/init` 含 liblp 动态分区符号（`CreateLogicalPartitions`/`ReadCurrentMetadata`），软件层认得 super；
- ✅ EDL 全量备份在 GitHub Release `tapion-edl-v1`（`tapion-edl-full.zip` 分卷），救命绳完好；
- ⚠️ vendor fstab 写死 `by-name/system` + `ext4` + `slotselect`，无 `super`/`logical`，需 patch boot ramdisk 的 fstab 绕过；
- ❌ **致命墙：内核 4.4.153-perf+（2019 年 BQ 编译）**。新版 GSI（如 v4.2+）要求内核 ≥4.19，A13+ 普遍 ≥4.14。tapion 机型太小众，无第三方内核维护。**改 super 只能解决"分区墙"，A13+ 撞的是"内核墙"，两者独立**。最现实成果是 A12/A12.1 装 GApps。

**③ 在线 resize2fs 救 A11 GApps：已证伪**

- `resize2fs` 报 `Read-only file system`；`mount -o rw,remount /` 返回 0 但无效——GSI system-as-root 的 `/dev/root` 被内核锁死只读，在线扩展无解。
- 设备上有 `resize2fs 1.45.4`，但离线扩展需先把 system dd 出来到电脑改（macOS 已有 `e2fsprogs 1.47.4` via brew）。**未执行**。

**④ 同芯片机型 vendor 手段借鉴（小米 6X wayne / 小米 A2 jasmine，均 SDM660）**

- 用户指正关键点：**小米 6X 是 A-only，小米 A2 才是 A/B（与 tapion 一致）**。
- **Mi A2（A/B，XDA 教程）**：标准流程只 `fastboot erase system` + `flash system system-arm64.img`（AB Arm64 GSI）+ `fastboot -w` + reboot；**不刷 vendor / 不刷 vbmeta / 不切槽位**；相机/WiFi/声音/充电作者实测可用；跨度仅 A8.1 vendor → A9 GSI（一代）。与 tapion 已走的路一致，tapion 甚至更完整（额外处理了 vbmeta、中文、相机、GApps）。
- **Mi 6X（A-only）**：`treble_fix_for_wayne` 补丁仓库修双摄/VoLTE/手电筒，手法是**刷厂商较新版本的 vendor/firmware**（换更新底包），而非改 vendor 结构；本质是同 SDM660 平台通用 blob 替换。
- **借鉴结论**：tapion 的 `ro.treble.enabled=true`、`namespace.default.isolated=true`、`ro.vndk.version=28`（锁定 A9）。"换更新 vendor"这条路对 tapion 是断的——BQ 破产、OTA 域名下线，没有更新的官方 vendor 可用。vendor 路线已到尽头。
- **总判**：A12 静态分区测试是验证本机上限的最直接方式；A16/A13 的 hope 应寄托在内核而非 vendor。

### 12.9 Android 12 GSI 跨三代一次点亮（phh v416，2026-12-12）

在 A11 基础上继续验证本机上限：b 槽刷 phh **v416** `system-squeak-arm64-ab-vanilla.img.xz`（AOSP 12，vendor 仍是 Android 9），**跨 3 代一次点亮，无 bootloop**。这是 phh 项目最后一代（A12.1 后停更），也是静态分区下 tapion 能舒服运行的最高版本。

**镜像与下载**

- 镜像：v416 `system-squeak-arm64-ab-vanilla.img.xz`，下载 578MB，解压 **1.8GB**。
- **格式差异**：与 A9/A10/A11 的 sparse 镜像（`3aff26ed`）不同，v416 是 **raw ext4**（`file` 识别 `ext2/ext3/ext4 filesystem`，superblock magic `0xef53` 在偏移 1080，文件系统约 1.7GB）；fastboot 两种格式通吃，无需转换。
- 下载：代理 `172.16.14.227:12334` 8 段并行时 4 段被挤断，改**串行补段**（`--retry 3`）成功；合并 606191932 字节，`xz -t` 通过。教训：代理并发 8 路不稳，坏段串行补比并行重下快。

**刷机步骤（与 A11 完全一致）**

```sh
adb reboot bootloader
fastboot flash boot_b tapion_boot_b_stock.img   # 原厂 stock boot
fastboot flash system_b system-squeak-arm64-ab-vanilla.img
fastboot erase vbmeta_b
fastboot format:ext4 userdata
fastboot set_active b
fastboot reboot
```
system_b 69 秒刷完，**48 秒开机完成**（比 A11 的 2 分钟 dexopt 还快）。

**验收结果（全过）**

| 项目 | 结果 |
|---|---|
| 系统身份 | Android **12** / SDK **32** / 补丁 2022-07-05 / b 槽 / `phhgsi_arm64_ab` |
| root | `adb root` 直通，`uid=0 context=u:r:su:s0` |
| 桌面 | launcher3 QuickstepLauncher 正常 |
| 服务 | camera-provider + cameraserver + NXP NFC HAL + zygote64 全 running |
| 中文 | `persist.sys.locale=zh-Hans-CN`，重启后保持 |
| 相机 | Open Camera 1.56.2 后摄 ID:0 出图 + 拍照 **IMG_20221109_224522.jpg，4032×3016 / 2.2MB**（跨 3 代零降级）；前后摄切换无 A9 的 EVICT/REJECT 雷区 |
| 二次启动 | 45 秒开机，中文/root 保持，稳定 |

**限制与结论**

- `/system` 同样只剩 **32MB**（99% 占用）——phh 把文件系统做小塞进 2.5GB 分区、系统本体撑满，A11/A12 同病。GApps（234MB）依然装不下，静态分区下无解（在线 resize 已被 A11 证伪，见 12.8）。
- **内核 4.4.153 是 A13+ 的硬墙**（行业门槛 A13≥4.14、新版 GSI≥4.19），tapion 无第三方内核维护。A12 是本机在静态分区 + 现有内核下能稳定运行的最高版本，也是"新系统可玩性"与"折腾成本"的最优平衡点。
- 退路三重叠加完好：a 槽原厂、`tapion_boot_b_stock.img`、v123/v222/roar/A12 全系镜像。

### 12.10 离线 resize 盘活闲置分区 + debugfs 内嵌 GApps（2026-12-12）

**这是本次折腾最有价值的一战**：破解了"A11/A12 system 只剩 32MB、装不下 GApps"的死局。核心思路——物理分区 2.5GB，但 phh 镜像文件系统只做到 1.66GB，**中间约 830MB 闲置**。设备端在线 resize 被内核锁死（`/dev/root` ro，remount 无效，见 12.8），那就**离线改镜像再刷回**。

**① 离线 resize2fs 扩展文件系统**

macOS 的 e2fsprogs 1.47.4 在 `/usr/local/Cellar/e2fsprogs/1.47.4/sbin/`（不在 PATH）。A12 是 **raw ext4**（非 sparse），可直接对镜像文件操作：

```sh
E=/usr/local/Cellar/e2fsprogs/1.47.4/sbin
cp system-squeak-arm64-ab-vanilla.img system-squeak-arm64-ab-vanilla.img.orig  # 留退路
$E/e2fsck -fn system-squeak-arm64-ab-vanilla.img          # 确认 clean
$E/resize2fs system-squeak-arm64-ab-vanilla.img 520000    # 4K块，从 436163 → 520000
```

- **关键坑 1**：第一次 resize 到 600000 块（2.46GB）→ `fastboot flash` 报 `Failed reading from system_b`。根因：**macOS fastboot 刷 >2GB 的 raw 镜像会失败**（A9 时代踩过）。520000 块 = 2129920000 字节 < 2GB（2147483648），刷写成功。
- 效果：文件系统 1.66GB → 1.98GB，空闲从 8219 块（32MB）→ 91988 块（**359MB**）。
- fastboot 自动把 raw ext4 当 sparse 分 4 片刷（`Sending sparse 4/4`），无需转换。

**② debugfs 把 GApps 内嵌进镜像（绕开设备端只读）**

设备端 `/system` 无法 remount rw（A12 用 stock boot、无 Magisk `--unlock-blocks`），Docker loop mount 也失败。最终用 `debugfs` 直接往 ext4 镜像写文件——**比 Android 10 的 pm install 路线更干净**（文件开机即被扫描为系统应用，零签名权限坑）。

用 Python 生成 204 条 debugfs 命令（23 目录 + 27 文件），每文件三步：
```sh
mkdir /system/priv-app/Phonesky
write <本地apk> /system/priv-app/Phonesky/Phonesky.apk
sif <dst> mode 0100644      # 关键坑 2：必须带类型位 0100（普通文件），写 0644 会被 e2fsck 认成坏 inode 删除
sif <dst> uid 0 / gid 0
ea_set <dst> security.selinux "u:object_r:system_file:s0\0"   # SELinux context
```
写完跑 `$E/e2fsck -fy` 修正 i_blocks（debugfs `write` 不自动更新该字段）。

- **关键坑 2（最坑）**：mode 写成 `0644` 缺类型位 → stat 显示 `Type: bad type` → e2fsck 修复时**直接清空文件 inode（inode 变 0，数据丢失）**。必须写 `0100644`（文件）/ `040755`（目录）。
- **关键坑 3**：设置 `sif blocks N` 手工填 i_blocks 是错的（e2fsck 期待值含 extent 元数据，算不准），交给 `e2fsck -fy` 自动重算最稳。
- phh vanilla 镜像无 `Provision`，省去删除步骤（A10 那次需要删）。
- 每次大改前先在**镜像副本**上全流程测试 + e2fsck 校验，通过后才应用到正式镜像。

**③ 结果（全过）**

| 项目 | 结果 |
|---|---|
| system 空间 | 32MB → **109MB**（装完 GApps 后仍剩，峰值为 359MB） |
| GMS 注册 | 5 核心包自动注册，`codePath=/system/priv-app/...`（真·系统应用身份） |
| Play 商店 | **中文欢迎页完整打开**（"登录即可查找..."+绿色登录按钮），零 READ_GSERVICES 崩溃 |
| 稳定性 | 二次启动 45s，中文 / GMS / Open Camera / root 全保持 |
| 退路 | `.orig` 原始镜像 + `.resized-nogapps` 中间镜像双备份 |

- 日志噪音：GMS 的 `FlpThread` FATAL（融合定位线程），Play 商店主进程正常、界面正常，不影响功能。
- **意义**：证明了"静态分区 + 内核 4.4"下，A12 也能同时拥有 GApps——把 phh 浪费的 830MB 闲置空间盘活，等价于一次无风险的"逻辑分区扩容"。A13+ 仍受内核墙限制，但 A12 已是可玩性完整的稳定终点。

## 十三、待办与遗留

- [x] K2P Wi-Fi：已连接。SSID `K2P`，BSSID `82:8f:d4:79:c2:69`，5GHz（5220MHz），IP `172.16.11.36/21`，网关 `172.16.10.1`，DNS `114.114.114.114`，外网 ping 0% 丢包；网络代理 `172.16.14.227:12334`。
- [x] 整机分区离线备份（方向 1）：`dumps/partitions/`，64 分区 + 双 GPT，清单 `MANIFEST.sha256.txt`；仅排除 userdata。
- [x] GSI 实测（方向 3）：Android 9 / phh v123 vanilla 点亮，中文 / ADB / Wi-Fi 持久化；Android 10 / v222 一次点亮 + GApps 装成；Android 11 / v312 跨两代一次点亮；Android 12 / v416 跨三代一次点亮（raw ext4 镜像，相机 4032×3016 零降级，45s 二次启动）；**A12 经离线 resize2fs + debugfs 内嵌 GApps 成功，Play 商店中文界面可开，system 剩 109MB**（见 12.10）；Android 14 跨五代 bootloop（预期内）。详见第十二节 12.6/12.7/12.9/12.10。
- [x] 相机：左侧 Safety Switch 拨到第 1 档 Normal → Open Camera 前后摄出图 + 4032×3016 JPEG 拍照成功（见 12.4）。
- [x] Magisk 普通 shell root 修复：GSI 预置老 `/system/xbin/su` 触发 Magisk"异常状态"→ 拒绝所有 su。三步修复：① `magisk --unlock-blocks` + `mount -o rw,remount /`（本机 / 即 system），备份后 `rm /system/xbin/su`；② Magisk app 弹"修复运行环境"点确定（重装+重启）；③ 超级用户标签把 `[SharedUID] Shell` 开关打开。最终 `su -c id` → `uid=0(root) context=u:r:magisk:s0`。
- [ ] secure fork 锁机逻辑离线分析（方向 2）。
- [ ] Magisk App 提示可升 30.6：建议保持 29.0；若升级需重新走"修补文件"流程并备份当前镜像。

### 12.11 榨干最后 500MB：镜像撑满物理分区 + sparse 刷写（2026-12-12）

**动机**：12.10 把 filesystem 从 1.66GB 扩到 1.98GB（520000 块），但 system 物理分区实为 **2684354560 字节 = 655360 块（2.5GB）**，中间还躺着 **135360 块 ≈ 529MB** 没吃。用户原话「整机才 64GB，能折腾的话也折腾起来」——继续挖。

**① 满格 resize（本地 CPU，零积分）**
```sh
E=/usr/local/Cellar/e2fsprogs/1.47.4/sbin
cp system-squeak-arm64-ab-vanilla.img system-squeak-arm64-ab-vanilla.img.pre-full   # 第四重退路
$E/e2fsck -fn system-squeak-arm64-ab-vanilla.img
$E/resize2fs system-squeak-arm64-ab-vanilla.img 655360    # 4K块，2.5GB 物理满格
$E/e2fsck -fy system-squeak-arm64-ab-vanilla.img
```
- 结果：空闲块 **32025（125MB）→ 167249（653MB）**，翻了 5 倍多；文件变 2.5GB raw。

**② 绕开 macOS fastboot 的 2GB 魔咒 → sparse 路线**
- 12.10 踩过：raw 镜像 2.46GB 刷写报 `Failed reading from system_b`。这次 2.5GB 更大，必须转 sparse。
- `img2simg` 就在 `/usr/local/bin`（和 `simg2img` 一起）。转换后 sparse 只有 **1.8GB**，过了 2GB 红线。
- **无损验证**：`simg2img` 回读成 raw，完整 md5 与源镜像一致（`f3b324c922148a7a9aadfe12e3779901`）——sparse 转换零损失。
- 刷写：`fastboot flash system_b system-squeak-full.sparse.img`，4 片 sparse 全部 OKAY，48.9 秒完成。
- 警告 `skip copying system_b image avb footer due to sparse image` 属正常（本机一贯 erase vbmeta，不依赖 AVB footer）。

**③ 意外：bootloader 卡在 fastboot 假死（未解决，待物理断电）**
- `fastboot continue` / `fastboot reboot` 指令能发出（显示 `Resuming boot` / `Rebooting`），但设备反复回到 fastboot，`getvar` 全部空返回，`fastboot devices` 仍能见到。
- 排查排除项：电量 100% + USB 供电正常、两台 Android 设备（MI 5s Plus 旁观者）曾抢 USB 通道（已 adb kill-server 清场）、所有残留 fastboot 进程已 pkill。
- 定性：**bootloader 层假死，软件放行指令执行不了**，需物理长按电源 20 秒断电唤醒。
- **验收未完成**，不虚报。刷写数据本身 md5 无损已确认，退路四重完好（a 槽原厂 / boot_b stock / `.orig` / `.pre-full` / `.resized-nogapps`）。
- 待用户物理断电重启后补验收：期望 `df -h /` 总量约 2.3G、可用约 600MB。

**意义**：即使 A13 暂时上不去，把 system 撑到物理满格也为后续大体积 GSI（A13 GSI 普遍 2GB+）铺好了路，属于零风险、零积分的基础设施升级。

### 12.12 路线 A 成功：4.4.153 原内核直上 Android 13（2026-12-13）⭐历史性突破

**结论先行**：A13 GSI 在 **不动 boot_b、保留 4.4.153-perf+ 原内核** 的前提下成功点亮并稳定运行。**「内核墙」判断被证伪**——至少对 Andy Yan 的 TrebleDroid(td) 系 GSI，4.4 内核完全够用。tapion 的天花板从 A12 一举抬到 **A13**。

**① 镜像选择（用户自行下载，960MB 压缩）**
- 文件：`lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img.gz`（996480399 字节）
- 变体解读：`bvN` = A/B + **vanilla（无 GApps）** + 无 root，`td` = TrebleDroid 系（对老内核/老 vendor 有兼容处理）
- 上次踩坑的 `bgN-vndklite-signed` 已弃用（超分区 131MB + inode 表下限不可破，见补记文档）
- 解压后 raw ext4 = 2242465792 字节 = 538818 块 × 4KB = **2.055GiB**，物理分区 655360 块（2.5GiB），**天生装得下、无需任何镜像手术**

**② 刷写（sparse 分段绕过 macOS 2GB 魔咒）**
```sh
gunzip -k lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img.gz
img2simg lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img lineage-20-bvN.sparse.img
# sparse 2.056GB，分 5 片，每片 ~524MB
fastboot flash system_b lineage-20-bvN.sparse.img    # 5/5 全 OKAY，80.6s
fastboot erase vbmeta_b                               # 关 AVB
fastboot reboot
```
- 关键澄清：macOS fastboot 的 2GB 限制只卡**单文件读取**，sparse 分段后每片 524MB，2GB+ 镜像照样刷得进。上次 bgN 卡 2.4GB sparse 是因为数据塞满、稀疏化无效；这次 vanilla 数据少，但 sparse 仍 2.056GB——**真相是分段本身绕过了限制，与稀疏率无关**。
- sparse 头：`magic=ed26ff3a total_blks=547477 chunks=89`（逻辑 2.088GiB）。刷写警告 `skip copying avb footer due to sparse image` 属正常。
- **三台设备同挂 USB 未再假死**：本次未 kill-server，直接 `adb -s ad75c25f reboot bootloader`，fastboot 只认 b 槽设备，干净放行。上次的假死教训是反复 continue/reboot 叠加多个 fastboot 进程导致，非多设备本身。

**③ 验收（全部通过）**
| 项目 | 结果 |
|---|---|
| 系统 | LineageOS 20 / Android 13 / SDK 33 / `lineage_arm64_bvN-userdebug` |
| 内核 | `4.4.153-perf+`（原内核，未换） |
| 槽位 | b |
| locale | `zh-Hans-CN` 中文已就位 |
| 包 | 20 个 Google/LineageOS 包 |
| 服务 | cameraserver / nfc / zygote64 / surfaceflinger 共 6 项在 |
| NFC | `android.hardware.nfc.hce` 刷卡能力在 |
| 稳定性 | 开机 1min+ 二次确认 `boot_completed=1` 不跳水 |
| 空间 | `df /` 2.0G 用满剩 16MB（bvN 紧凑镜像，正常；塞 GApps 走 debugfs 内嵌） |

**④ 重大认知修正：eBPF 不是死墙**
- 侦察时 `CONFIG_BPF=y` 但 `CONFIG_BPF_SYSCALL is not set`，曾判定「A13 init 加载 `/system/etc/bpf/*.o` 会 ENOSYS → bootloop」。
- **实测打脸**：系统正常点亮、服务齐全。说明 td GSI 内置了 eBPF 缺失的兼容处理（或 A13 对老内核有 fallback 路径）。**上一轮的"判死刑"结论作废**。
- 结合同门 X2/X2 Pro 官方 4.4 内核跑 A13 的先例，结论坐实：**4.4 内核可撑 A13，真正的门槛是 GSI 兼容性而非内核版本本身**。

**⑤ 后续可玩**
- A13 上 GApps：bvN 无 GApps，可用 A12 验证过的 debugfs 手法把 MindTheGapps 13 内嵌（需先腾空间，2.0G 已塞满）
- A14 试探：同法刷 `lineage-21` td GSI 试亮，继续摸天花板
- 回退：a 槽原厂 + A12 满格镜像（`.pre-full`）+ 本次 `.gz` 原件全在

**意义**：这是 tapion 折腾史的里程碑——从「A12 是山顶」到「A13 稳如老狗」，仅靠换 GSI、不动内核。路线 B（4.19 内核移植）降级为「仅在冲 A14+ 失败时才考虑」。

### 12.13 A13 再挖「半句容量」：filesystem 撑到物理满格（2026-12-13）

**动机**：用户点破——A13 的 `df /` 显示 2.0G 用满仅剩 16MB，但那是 bvN 紧凑镜像的 filesystem（538818 块 = 2.055GiB）自己画的小圈；物理分区 system_b 实为 655360 块（2.5GiB），中间 117098 块 ≈ 455MB 压根没纳入 fs。用户原话「咱之前说的我的半句容量」（半 G 容量）——继续挖。

**① 离线扩大（本地 CPU，零积分）**
```sh
E=/usr/local/Cellar/e2fsprogs/1.47.4/sbin
cp lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img lineage-20-bvN.img.pre-expand   # 退路
$E/resize2fs lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img 655360
$E/e2fsck -fy lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img
```
- 结果：块数 **538818 → 655360**（物理满格），空闲 **8236 块（32MB）→ 124668 块（487MB）**，比预估的 455MB 还多。e2fsck clean。

**② sparse 无损验证**
- `img2simg` → 2.056G sparse（5 片），`simg2img` 回读完整 md5 与源一致（`9cc6b79fca95cf4357c14bfee67f71dc`）。

**③ 刷写成功，bootloader 假死（同 12.11 老剧本）**
- `fastboot flash system_b lineage-20-bvN-full.sparse.img` 5 片全 OKAY，53.5s；`erase vbmeta_b`；`reboot`。
- 放行后设备弹回 fastboot，`getvar` 全空、`reboot`/`continue` 指令能发但执行不了 → bootloader 层假死，需物理长按电源 20 秒断电（上次 A12 满格同症状，断电即愈）。
- **✅ 验收通过（用户物理断电重启后）**：`df -h /` 总量 **2.4G**、可用 **471MB**（精确 482288 KB）、使用率 82%；A13 / b 槽 / `boot_completed=1`，6 个关键服务在，`zh-Hans-CN` 中文就位。从 16MB → 471MB，半句容量刨出。退路三重完好（`.pre-expand` / 原始 `.gz` / A12 满格镜像）。

**意义**：再次证明「系统撑满但物理有空」是可挖的矿——resize2fs 扩大是安全操作（不像缩小受 inode 表铁壁限制）。挖到的 ~480MB 正好够 debugfs 内嵌 GApps。

### 12.14 A13 内嵌 GApps 成功：debugfs 手术再下一城（2026-12-13）⭐

**动机**：用户要给 A13 补上 Google 服务。A13 的 bvN 是 vanilla 纯净版，只有 1 个 Google 相机包，无 Play 商店/GMS。12.13 已把 filesystem 撑到物理满格，腾出 471MB——正好够塞 GApps。

**① 选包：用现成的 MindTheGapps 10（不下载）**
- 目录里只有 `gapps/MindTheGapps-10.0.0-arm64.zip`（A10 时代），没有 GApps 13 包。
- 判断：GApps 10 的 GmsCore 是 19.2.75（2019），但 ABI=arm64 匹配、签名权限 XML 自带、A12 上已用同包内嵌成功——**值得一试，副本验证即可，无需下载**。
- 解包结构：23 目录 + 27 文件，合计 234.4MB（GmsCore 100MB / Velvet 77MB / Phonesky 31MB 为三大件）。

**② debugfs 内嵌（复用 12.10 手艺，副本全流程验证）**
```sh
E=/usr/local/Cellar/e2fsprogs/1.47.4/sbin
cp lineage-20.0-20251021-UNOFFICIAL-arm64_bvN.img /tmp/a13-gapps-test.img
$E/debugfs -w /tmp/a13-gapps-test.img < /tmp/gapps-debugfs.cmd   # 217条命令
$E/e2fsck -fy /tmp/a13-gapps-test.img
```
- A13 是 **system-as-root**，但 GApps 仍落 `/system/priv-app`（探镜像确认该目录存在且为空，非 `/priv-app`）。
- 坑：debugfs `mkdir` 不支持 `-p`，必须逐层建；`/system` 下顶层目录（app/priv-app/etc/framework/lib/lib64/addon.d）已存在，需跳过。
- 每文件五步：`write` + `sif mode 0100644`（类型位）+ `sif uid/gid 0` + `ea_set security.selinux "u:object_r:system_file:s0\0"`；目录用 `040755`。
- e2fsck 全 5 遍 clean（7985/9600 files，590638/655360 blocks）；三个核心 APK 镜像内 MD5 与本地逐一吻合。
- 结果：空闲 124668 → 64722 块（吃 234MB，剩 253MB）。

**③ sparse 刷写 + 一次成功（这次没假死）**
- `img2simg` → 2.2514GiB sparse，回读 md5 一致（`f52452af…`）。
- `fastboot flash system_b` 5 片全 OKAY、65.6s；`erase vbmeta_b`；`fastboot reboot`。
- **关键**：这次 reboot 报 `GetVar Variable Not found` 后弹回 fastboot，`pkill -9 -f fastboot` 清场 + 单次 reboot 即 OKAY 放行——印证 12.12 判断：假死是多个 fastboot 进程叠加所致，非刷写问题。GApps 首次扫描 45 秒开机。

**④ 验收（全过）**
| 项目 | 结果 |
|---|---|
| GMS 包注册 | 12 个 Google 包（此前仅 1 个） |
| Play 服务 | `com.google.android.gms` → `/system/priv-app/PrebuiltGmsCore` ✅ |
| Play 商店 | `com.android.vending` → `/system/priv-app/Phonesky` ✅ |
| Google 搜索 | `com.google.android.googlequicksearchbox` → Velvet ✅ |
| GSF | `com.google.android.gsf` → GoogleServicesFramework ✅ |
| Play 商店启动 | `AssetBrowserActivity` 成功，中文欢迎页 + 登录按钮，进程常驻不崩 |
| 崩溃 | 当前时间零 FATAL（logcat 里的 10-22 异常是包构建时的历史残留） |
| 空间 | `df /` 剩 **237MB**（471→237，吃 234MB，账本吻合） |
| 证据 | `gapps/playstore-a13-proof.png` |

**结论**：GApps 10 完全兼容 A13 td GSI——**A13 + GApps = tapion 在 2.5G 分区下的满配终点**。剩余 237MB 是安全垫，A14 若上（本体 ~2.4G）则 GApps 无处安放，需权衡。

**回退**：`lineage-20-bvN.img.pre-gapps`（内嵌前满格纯净版）+ 原始 `.gz` + a 槽原厂 + A12 满格镜像，四重退路完好。

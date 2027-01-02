# 80后大叔 · 折腾记录

> 浙江台州，爱折腾旧电子设备的 80 后。这里是我第一手折腾记录的**原始档案库**——只记录、不教学，踩过的坑比成功更值得留底。

- 🌐 **展示主页**：[zhengba-lab.pages.dev](https://zhengba-lab.pages.dev)
- 📖 **在线教程**：[POCO F1 刷 iOS 16.7.16](https://zhengba-lab.pages.dev/tutorial-poco-f1-ios16.html)（站点项目卡 `#p/poco-f1-ios16` 是同源内容）· [Moto G5S Plus 刷 Ubuntu Touch](https://zhengba-lab.pages.dev/tutorial-g5s-plus-ubuntutouch.html) · [Mac 本机本地翻译模型搭建](https://zhengba-lab.pages.dev/tutorial-mac-local-translation.html) · [Fire HD 8 2018 短接解锁与 LOS24](https://zhengba-lab.pages.dev/tutorial-fire-hd8-karnak.html)
- 📁 **本仓库**：过程记录、补丁、脚本、小体积素材；大镜像走 Releases，小型工具包/APK 可随设备目录归档
- 🔗 **参考资料**：[司徒大哥的教学站](https://steward-fu.github.io/website/index.htm)

## 目录约定

按**设备**分一级目录，每个设备内部再按**折腾方向**分二级目录；二进制一律走 Releases，仓库里只留“清单 + 链接 + 还原步骤”。

```
<设备>/                     # 一级：一台机器一个目录
├── README.md               # 这台机器做过什么
└── <方向>/                  # 二级：一个方向一个目录（ios16、linux、edl、…）
    ├── README.md           # 状态 / 时间线 / 结论 / 下一步
    ├── docs/               # 分主题的详细记录
    ├── patches/            # 自己写的补丁
    ├── scripts/            # 自己写的脚本
    ├── workflows/          # CI 工作流
    ├── images/             # 这台机器专属的实拍图、截图
    └── logs/               # 关键日志节选

firmware/                   # 只放跨机型通用的原厂包 / 工具链
images/                     # 只放跨项目复用的素材
```

为什么这样分：

- **大镜像不进仓库**：GitHub 单文件硬上限 100 MB、历史永久保留二进制；机型专属的 boot.img / 内核 / 根镜像优先发 Release，README 里挂链接。小于 100 MB 的原始工具压缩包、APK 和校验清单可随设备目录归档。
- **机型内部按方向分**：同一台机器可能先刷 Linux 再刷 iOS，方向混在一个 README 里会越来越难读。
- **firmware 只收通用件**：单机型专属的东西放回该机型目录，避免 `firmware/` 变成大杂烩。
- **只有一个方向的设备不套空壳**：像 iRiver D8、小米路由 4C 这种只干过一件事的机器，长文就是它的记录，`README.md` 直接放在设备目录下，不额外造一层空的方向目录；等出现第二个方向再拆。


## 目录结构

```
.
├── iriver-d8/      # iRiver D8 固件恢复（单方向，长文即记录）
│   ├── README.md
│   └── images/
├── tapion/         # BQ SURO CARBON 工程机（tapion / Aquaris X3）
│   ├── README.md   # 身份 / BL / root / EDL 备份 / OTA 排查 总记录
│   └── gsi/        # Android 9 GSI 方向：配套文件（开机动画、Open Camera、相机自启脚本）
├── poco-f1/        # POCO F1：两个方向各自成目录
│   ├── README.md   # 设备总览 + 两方向索引
│   ├── ios16/      # iOS16 档案：docs / patches / workflows / scripts / images / logs
│   └── linux/      # Kupfer Linux (Phosh)：过程记录待补
├── xiaomi-4c/      # 小米路由 4C 刷 OpenWrt（单方向）
├── moto-g5s-plus/  # Moto G5S Plus (sanders) 刷 Ubuntu Touch（单方向）
├── redmi-6-pro/    # 红米 6 Pro (sakura) 刷 Ubuntu Touch v0.1-alpha（单方向）
├── mac-local-translation/  # Mac 本机 7B GGUF 进程内翻译搭建方案（含 local.sh 启动器）
│   ├── README.md
│   └── tutorial-g5s-plus-ubuntutouch.html
├── r36s-arkos/     # R36S / R40S PRO（RK3326）ArkOS4Clone 双前端打通 + 无线 SSH 运维
│   ├── README.md
│   ├── scripts/    # 自写脚本 + SSH/SCP expect 封装
│   ├── docs/       # BIOS 清单 / 缺口扫描 / USB 拓扑
│   └── assets/     # 板级 DTB + 脱敏配置快照（无整盘镜像）
├── redmi-4/        # 红米 4（prada / MSM8937）postmarketOS + 自编 mainline 内核，黑屏排障
│   ├── README.md
│   ├── scripts/     # 开机现场抓日志、屏幕唤醒守护、镜像构建脚本
│   └── logs/        # 面板实测日志
├── fire-hd8-karnak/ # Amazon Fire HD 8 2018（karnak）：CLK 短接 BROM、amonet、TWRP、LOS24
│   ├── README.md    # 短接时序、备份、刷入、静态 IP/WiFi ADB 与应用商店测试总索引
│   ├── docs/        # 原始过程记录
│   ├── images/      # CLK 短接点实拍
│   ├── scripts/     # Mac bootrom 启动器、K2P 静态 IP 自动化
│   ├── logs/        # BROM 握手、RPMB 降级、LOS sideload 日志
│   ├── artifacts/   # 小型 amonet/mtk-su 压缩包、应用 APK 与 zip 清单
│   ├── sources/     # XDA、LOS 原编译仓库等出处摘录
│   ├── backup-release/ # 私有 GitHub Release 元数据、哈希和上传脚本
│   ├── backup-metadata/ # 包列表、属性、分区链接等备份元数据（不含 646MB 数据 tar）
│   └── manifest/    # 复制文件 SHA256 与大文件冷备清单
├── ipad-mini2/     # iPad mini 2（iPad4,4 / j85ap）：12.5.8 绕激活进桌面
│   ├── README.md   # 设备总览 + 方向索引
│   └── activation-bypass/  # 绕激活：三道门卫诊断、SpringBoard patch、黑屏排障
│       ├── README.md
│       └── scripts/patch_springboard.py
├── xperia-z-yuga/  # Sony Xperia Z（yuga / C6603 / APQ8064）：LOS9 实测档案 + 芯片辨析 + UT/PM/安卓版本对比 + 同芯家族资源 + 专用机方向 + 索尼 B2G 机型清单与镜像核对 + 固件考古/EDL救砖/TA-DRM 现状 + 系统调优基线与结论
│   └── README.md
├── firmware/       # 跨机型通用原厂包 / 工具链
└── images/         # 跨项目通用素材
```

## 折腾清单

| 设备 | 项目 | 状态 | 记录 |
|---|---|---|---|
| BQ Aquaris X3（工程机 tapion / SURO CARBON） | 身份鉴定 / BL 解锁 / root / EDL 全量备份 / Android 9 GSI | 已 root，6.8GB 备份完成；GSI 已点亮（中文+联网，相机黑屏真因已定位为物理开关） | [详情](tapion/README.md) |
| iRiver D8 | 固件恢复 / NAND 重写 | 刷机包自制成功，启动链排查中 | [详情](iriver-d8/README.md) |
| POCO F1 | 刷 Kupfer Linux (Phosh) | 已刷入 | [详情](poco-f1/linux/README.md) |
| POCO F1 | 刷 iOS 16.7.16（xnu-8796，纯 CPU） | 真机进桌面 + SSH 可操作；蓝牙 HCI 三条命令 status 0；音频 PAS_INIT 在 TZ 挂死、WiFi 封存；无音频 stage 的 `aud_stable` 已发 Release | [详情](poco-f1/ios16/README.md) |
| 小米路由 4C | Breed + OpenWrt | 已完成 | 整理中 |
| Moto G5S Plus（sanders） | 刷 Ubuntu Touch 24.04（系统出自第三方移植 [EEMuk/ubuntu-touch-motorola-sanders](https://github.com/EEMuk/ubuntu-touch-motorola-sanders)，已署名）/ SSH 打通 / Waydroid 跑 Android 13 / WiFi 假断线根治 + 静态 IP | 运行中，静态 IP `172.16.12.36` | [详情](moto-g5s-plus/README.md) |
| 红米 6 Pro（sakura / MSM8953） | 刷 Ubuntu Touch v0.1-alpha（系统出自第三方移植 [GitLab xiaomi-sakura](https://gitlab.com/xiaomi-redmi-6-pro/xiaomi-sakura)，已署名）：fastboot 卡死拔插解、antirbpass 过 anti-rollback、**卡 logo 根因=中国版 vendor 换印度版 V12.0.4.0.PDMMIXM** 点亮、adb + SSH 打通 | UT 进系统，`ssh phablet@172.16.11.42`（DHCP）；原版 vendor 已备份可回滚；上游停更无 OTA | [详情](redmi-6-pro/README.md) |
| Mac 本机（Intel / Sonoma） | 本地翻译模型：large-v3 识别 + Qwen2.5-7B GGUF 进程内翻译，`wsp 音频` 一行出片 | 已落地，不装 Ollama、不占端口 | [详情](mac-local-translation/README.md) |
| TS240 | 本地 Ollama 模型流水线 | 在跑，已优化 13 轮 | 整理中 |
| DOOV MT6771 | 安卓老机改家庭 NAS | 已落地 | 整理中 |
| R36S / R40S PRO（RK3326） | ArkOS4Clone 双前端打通：ES + MinUI、BIOS/素材回填、无线 SSH 运维 | ES 为主可切 MinUI，SSH 直连传文件改配置；本机型无整盘镜像，自制脚本/配置/DTB 随仓库走 | [详情](r36s-arkos/README.md) |
| 红米 4（prada / MSM8937） | postmarketOS v25.12 + 自编 mainline 内核 `7.1.3-msm89x7`；显示 / 触屏 / USB 网络可用，开机黑屏以用户态守护绕过 | pmOS 运行中，内核黑屏根因未解；含开机抓日志、屏幕唤醒守护与镜像构建脚本 | [详情](redmi-4/README.md) |
| Amazon Fire HD 8 2018（karnak） | Fire OS 7.3.3.1 免拆机失败后 CLK 短接 BROM，amonet 降级 RPMB/写引导，TWRP 备份数据并刷入 LOS24；K2P 静态 IP + WiFi ADB；华为/OPPO 商店无 GMS 基础验证 | LOS24/Android 17 运行中，未刷 GApps；短接时序、日志、备份哈希和应用商店兼容结论已归档 | [详情](fire-hd8-karnak/README.md) |
| iPad mini 2（iPad4,4 / j85ap / A7） | 12.5.8 绕激活进桌面：删 Setup.app + `ForceNoBuddy`（破门卫①）+ SpringBoard 单指令 patch `cbz→b`（破门卫②）+ 清缓存解黑屏死循环 | **已进桌面**（2026-12-15）；真激活仍 Unactivated（albert `drmHandshake` 500）；SMB 常驻待做 | [详情](ipad-mini2/activation-bypass/README.md) |
| 小米 5S Plus（natrium / MSM8976 Pro） | 工程固件满血真 root；BL 官方解锁被查找手机锁定、原生 aboot 路线判死；用户态 Samba 4.25.4 共享 `/sdcard`，静态 IP + WiFi ADB | SMB 运行中，写 10.3 MB/s / 读 5.5 MB/s；119M 二进制库树按 deb 清单可重建，仓库只留配置/脚本/shim/清单 | [详情](natrium-mi5splus/README.md) |
| 积成 iES-F50-D30（三遥 DTU 通信/交换板，LPC3250） | 串口/网络通道盘点：后门+gepon 登录、2323 免密 root、SNMP 团体与私有 OID 离线反查；Web/SSH 判定不可行 | 主线收口：SNMP 仅暴露系统组+社区表，三遥业务点视图锁死 noAccess；维护入口走 23 CLI / 2323 ash | [详情](ies-f50-d30/README.md) |
| Sony Xperia Z（yuga / C6603 / APQ8064） | LOS 16（Android 9）实测建档；实锤 APQ8064 四核与小米2同芯；UT 最高 16.04、PM 更弱；安卓天花板 LOS20 非官方 BETA；盘点同芯家族资源与 5 类专用机方向；已开 root、21 分区只读备份留底；侧载 RetroArch ra32 1.10.2 + Termux 0.118.3；核对索尼 10 款 cm-b2g Firefox OS 机型资产存活；C 组核官方 FTF 已下架/EDL(9008) 救砖/TA-DRM 现状，D 组实测内核无 zram 支持、mpdecision 热插拔、频率表无 1.7G 超频档；**已最终收口**，留作轻量专用机，死路与备份落点见档案第八节 | 纯 32 位 armv7；本机无 B2G 移植；索尼家族 LOS 树全停 Android 9，跨厂参照 mako/aries；root 靠 persist.sys.root_access=3；大包安装需 push+pm install；honami/amami 缺 20160224 全量包，seagull 该版疑似残缺 | [详情](xperia-z-yuga/README.md) |
| Sony Xperia XA Ultra（F3216 / ukulele / MT6755） | BL 解锁后双路线打通 root：路线 A 自提取 .86 整机包注入 `ro.secure=0` 回封 boot 实机验证可开机；路线 B Magisk v25.2 修补 boot 落地 `uid=0`；TWRP 入口破解——LK 无视一切 recovery 触发（adb/fastboot recovery 命令、fastboot boot、BCB 全失效且无 misc 分区），改为把 TWRP 刷进 boot 分区直进（ramdisk 无条件拉起 recovery）实测成功；mega 整机包/社区 boot 协议破解下载 | **已 root + TWRP 可进**（2027-01-02，Magisk 25.2 在线；实体组合键实测放弃，标准入口=boot 分区刷切脚本，fotakernel 常驻）；31 关键分区 624MB 兜底备份落 Mac；adbd 恒降权谜题未终判，不影响 su | [详情](xperia-xa-ultra/README.md) |

## 各机型 Release（刷机包都在这）

一个机型一份 Release，标题按机型定格；机型目录里也各自挂了链接，从任一入口都能进。

| 机型 | 方向 | Release | 归档目录 |
|---|---|---|---|
| POCO F1（beryllium / SDM845） | iOS 16.7.16 启动镜像 + AKS 内核 | [poco-f1-ios16-boot-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/poco-f1-ios16-boot-v1) | [poco-f1/ios16](poco-f1/ios16/README.md) |
| POCO F1（beryllium / SDM845） | iOS 16.7.16 音频/WiFi 封存后的稳定镜像 | [poco-f1-ios16-aud-stable-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/poco-f1-ios16-aud-stable-v1) | [poco-f1/ios16/docs/09](poco-f1/ios16/docs/09-音频线-实验索引.md) |
| BQ Aquaris X3（tapion / SURO CARBON） | EDL 全分区备份 6.8 GB（3 卷） | [tapion-edl-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-edl-v1) | [tapion](tapion/README.md) |
| BQ Aquaris X3（tapion / SURO CARBON） | Android 9 GSI 实验包（phh v123 + Magisk boot） | [tapion-gsi-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-gsi-v1) | [tapion/gsi](tapion/gsi/README.md) |
| iRiver D8（Dicple / JZ4755） | 原厂恢复包 + 4 GB NAND dump | [d8-restore-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/d8-restore-v1) | [iriver-d8](iriver-d8/README.md) |

> 小米路由 4C、POCO F1 的 Kupfer Linux 方向暂不放 Release：前者固件直接用 OpenWrt 官方镜像，后者镜像单独冷备在服务器。

## 镜像备份存放位置（可回滚）

- **BQ Aquaris X3（tapion / SURO CARBON）**：EDL 全分区备份 6.8GB（64 分区 + 双 GPT，排除 userdata，含 SHA256 清单）已冷备到服务器：
  `rock-tom@172.16.14.177:/home/rock-tom/backups/tapion-suro-carbon-20261117/`
  - **GitHub 副本**：[Release tapion-edl-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/tapion-edl-v1)，3 个分卷 `tapion-edl-full.z01` / `.z02` / `.zip`（合计约 5.2 GiB）。
  - 分卷合并：macOS / Linux 下 `zip -s 0 tapion-edl-full.zip --out merged.zip && unzip -t merged.zip && unzip merged.zip`；Windows 用 7-Zip 直接打开末卷 `.zip` 即可自动识别分卷。
  - 回滚方法：EDL 9008 下 `edl w <分区名> <镜像> --memory=emmc --sectorsize=512`，`*_a`/`*_b` 双槽分区两槽都要写。
  - 原厂 boot 在 `edl-tool/dumps/boot_a.img`（SHA256 `db359a0b…3f57f`），当前 Magisk 补丁 boot 为 `partitions/boot_a.bin`（SHA256 `869b266b…3720`），双通道都在。
  - 本机 Mac 工作区 `Doubao/chats/2026-11-17/new-chat-1/` 也留有一份（同源）。
- **iRiver D8**：成品恢复包 + 整片 NAND dump 分卷走 [Release d8-restore-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/d8-restore-v1)。
- **POCO F1 / iOS 16**：启动镜像（shim boot.img ×4）+ AKS 内核走 [Release poco-f1-ios16-boot-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/poco-f1-ios16-boot-v1)，附 `SHA256SUMS.txt`。
  - 音频/WiFi 封存后另发 [aud_stable](https://github.com/tomcat080/post80s-uncle/releases/tag/poco-f1-ios16-aud-stable-v1)：`sweetwlan=0`，不启动音频 stage；sha256 `b7475097…`，含 `SHA256SUMS.txt`。
  - 12.1GB 根文件系统与 21.4GB raw 镜像**不进 GitHub**（单文件上限 2GB，且体积/带宽不划算），冷备在 `rock-tom@172.16.14.177:~/backups/beryllium-poco-f1-ios16-20261119/`（67GiB / 165 文件，SHA 逐件核对通过）；重建方法见 [ios16/docs/04](poco-f1/ios16/docs/04-内核重建通道.md)。
- **Fire HD 8 2018（karnak）**：840 MB LOS24 ROM 不重复托管，直接引用原编译者 `sonseh` 的 [GitHub 仓库](https://github.com/sonseh/fire-hd8-karnak-lineage) 与 [24.0-20261212 Release](https://github.com/sonseh/fire-hd8-karnak-lineage/releases/tag/24.0-20261212)；amonet、mtk-su 和应用 APK 等小型原始包已归档在 [`fire-hd8-karnak/artifacts/`](fire-hd8-karnak/artifacts/)。646 MiB TWRP 数据备份、207 MiB 完整工作目录归档与 53 MiB LOS24 可访问数据备份已上传到[私有备份仓库 Release](https://github.com/tomcat080/fire-hd8-karnak-backup/releases/tag/fire-hd8-karnak-data-20261214)，公开仓库只保留元数据和哈希。
- **iPad mini 2（iPad4,4 / j85ap）**：本次无大镜像；SpringBoard patch 脚本、完整施工记录（三道门卫诊断 + 四个修复 + 回滚方法）随仓库走，见 [`ipad-mini2/activation-bypass/`](ipad-mini2/activation-bypass/README.md)。设备侧原版备份在设备 `/var/tmp/SpringBoard.bak`（11852848 B）。

## 关于这些记录

- **不保证能用**：都是我个人在特定设备上的操作记录，照做有风险，变砖自负。
- **图片随时补**：`images/` 里的占位说明会随实拍图逐步替换；机型专属图在各机型目录。
- **刷机包**：跨机型的放 `firmware/`，机型专属的走 Releases，详情页挂下载链接。

---

*最后更新：2027-01-02*

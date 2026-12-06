# R36S / R40S PRO（RK3326）ArkOS4Clone 调试归档：双前端打通 + 无线 SSH 运维

> 设备：GameConsole R36S（实测 R36S-V12 Panel4 clone）· SoC 瑞芯微 RK3326（4×A35 @1.5GHz，Mali-G31 MP2）
> 记录时间：2026-12-06 · 状态：EmulationStation 前端为主、可切 MinUI；常用 BIOS 就位；homebrew / 街机 / N64 素材已回填；**已脱离 SD 卡插拔，直接走 WiFi SSH 传文件、改配置、跑脚本**。
> 一句话：这台掌机是「全系统模拟器测试机」——不追游戏数量，目标是把 wiki 上每个系统的启动 / 退出 / 存档 / 按键链路在本机验证一遍。

---

## 一、机器档案

| 项目 | 值 |
|---|---|
| 型号 / 代号 | GameConsole R36S / R40S PRO（clone 板） |
| SoC | RK3326，4× Cortex-A35 @1.5GHz，Mali-G31 MP2 |
| 当前系统 | ArkOS4Clone 20261008（底座 Ubuntu 19.10 Eoan） |
| 内核 | `4.4.189` aarch64（2026-10-08 编译） |
| 前端 | EmulationStation（carbon 主题）；可切 MyMinUI-20260805b-0-r36s |
| 主机名 | `r36s` |
| 分区 | p1 253M `/boot`；p2 11G `/`（ext4，偏紧，剩约 2.7G）；p3 47G `/roms`（exFAT，剩约 35G） |
| 模拟器核心 | `retroarch/cores` 136 个；`retroarch32/cores` 49 个（两套目录，查 core 两边都要看） |
| 登录 | `ssh ark@<掌机内网IP>`；老版 KEX，需放宽 `diffie-hellman-group1/14-sha1`、`ssh-rsa` |

### 硬件 / 系统几个容易搞错的点

| 项 | 值 |
|---|---|
| 无独立 MENU 键 | 用 `Select + Start` 组合充当 MENU |
| 音量 | 侧边物理音量 +/-（odroidgo3-keys）；RA 内 `Select + L/R` |
| 亮度 | `Start + L / R1`；MinUI 有保底守护（见踩坑表） |
| 存储 | 单卡，无 `/roms2` 双卡槽，双卡相关操作直接跳过 |
| 低优先 BIOS 缺口 | Amiga kick A4000/CDTV、CD-i `cdimono2.zip`、PC98/X68000/X1、Atari ST TOS；均无对应游戏，不影响现有使用 |

---

## 二、走到这一步的路线（简）

1. **入手盘点**：ES 136 个系统、0 个可玩 ROM；先把 BIOS 从 15 项补到 309 项 / 129MB（现 `/roms/bios` 共 6443 文件，含 dat / cheats）。
2. **主链路验证**：放公开测试探针（SNES `ControllerLatency.sfc`、NES/GBA `HelloWorld`），跑通 libretro 启动 → RA 菜单 → 即时存读档 → 退出回 ES。
3. **双前端打通**：ES 为主，配 MinUI 切换脚本；提取 MinUI 平台目录命名规则，软链到 ArkOS Roms。
4. **配置修复**：MinUI 背光黑屏守护、Palm BIOS 路径与命名、ES Kiosk 单格大画面、ES 网格视图段。
5. **素材回填**：homebrew 跨平台 230 个、N64 中文 14 个、fbneo 1.0.0.3 best 集（CPS1 29 / CPS2 37 / CPS3 6 / FBNeo 413 / NeoGeo 100）+ 音效样本 42 个。
6. **清理**：删掉误入的 `j2me/jdk` Java 示例树（637 文件约 326MB）与各平台技术 demo / 探针 23 个。

---

## 三、踩坑速查表（都是实测否定或解决过的路，别再走）

| 坑 | 现象 | 结论 / 处理 |
|---|---|---|
| MinUI 启动背光归零黑屏 | 进 MinUI 后屏幕全黑 | 在 `…/MinUI.pak/launch.sh` 启动循环内加后台保底守护：每 2s 读背光，低于 12 拉回 70（max 160）；minui.elf 退出后自动杀守护。备份 `launch.sh.bak-bright`；系统升级覆盖 `.system` 后需重打补丁 |
| Palm `mu` core 闪退 | 进 Palm 即退 | BIOS 原先错放 `~/.config/retroarch/system/`，而 `system_directory=/roms/bios`；且 bootloader 应名 `bootloader-dbvz.rom`。已把 `palmos41/40/52/60-en-*.rom` + bootloader 放入 `/roms/bios/`，md5 校验通过 |
| ES 进 vMac 只剩一个 System7 大画面 | 像进了「简单模式」 | 两条运行时状态：`UIMode=Kiosk`（隐藏系统菜单）+ `macintosh.gridSize=1 1`（单格撑满）。改为 `Full` + `6 4`；备份 `es_settings.cfg.bak-mode` |
| 原生 carbon 无网格视图 | 游戏列表只有横向三图标 | ES 二进制本身支持 `grid`（`GridGameListView` 在），缺的是主题布局；已在 `carbon.xml` 末尾加 grid 段。用户 cfg 与 quirks 两处都要写 `grid`（开机 quirks 会覆盖用户配置）；备份 `.bak-grid` / `.bak-grid2` |
| 喇叭误判为硬件故障 | 以为喇叭不响 | 分层排查：codec（RK817）、ALSA 路由、音量、静音标志、耳机检测均正常；停 ES 后 `aplay` 三段测试音全 RC=0、无 busy/xrun；旁听确认喇叭会响。**无声是那个 PCE 游戏本身没声音**，不是硬件问题 |
| 大包中转堆 `/tmp` | 根分区写满 100%，SSH / 系统卡顿 | `/tmp` 在根分区 p2（仅 11G），两个 tar 包堆在这里写满。**大包中转一律走 `/roms/.upload/`（p3，47G）**，解包后即删；不要再往 `/tmp` 放大包 |
| SD 卡写散文件慢 | tar 解包被会话超时打断 | 设备 SD 随机写慢（尤其单文件偏大的 NeoGeo）。解包用 `nohup sh -c '…' &` 后台跑，轮询完成标志文件，别让 SSH 会话超时把 tar 进程杀掉 |
| WiFi 偶发休眠 | ping 全丢、ARP 仍在 | 等 6–8s 自愈；超时不要反复切代理 / 死磕重试 |
| FBNeo romset 版本不匹配 | 游戏报缺 good dump / missing | romset 必须与 core 版本对得上，这是街机最容易白忙的坑。本机 core `FinalBurn Neo v1.0.0.03`，配 `1.0.0.3` best 集 |
| 只查一个 core 目录 | 误以为 core 缺失 | 两套目录：`retroarch/cores` 主（136）、`retroarch32/cores` 32 位备选（49）；查 core 是否存在两边都要看 |
| 老 SSH 连不上 | KEX / 算法协商失败 | 需放宽 `KexAlgorithms=+diffie-hellman-group1-sha1,diffie-hellman-group14-sha1`、`HostKeyAlgorithms=+ssh-rsa`；用 expect 脚本免交互跑单条命令 |
| 以为有 88G 整卡镜像可回填 | 想从镜像扒 ROM | 本地 Mac、两台 Linux 服务器、设备本身均无该整卡镜像文件（当时是插卡核对分区容量，没 dd 导出成文件）；无源镜像可回填，素材另从本地待补目录走 |
| ES 游戏列表几乎为空，只剩几条 | 以为 ROM 没放对目录 | 根因是 `es_settings.cfg` 的 `ParseGamelistOnly=true`：该开关开启后 ES 不扫描 ROM 文件系统，只显示已抓进 `gamelist.xml` 的条目（本机当时仅 4 个 gamelist、共 6 条）。改为 `false` 重启后，界面实测 **858 款游戏可用**（文件系统按扩展名白名单口径 855 条） |
| 主菜单只剩「声音设定 / 离开」两项 | 像进了精简模式 | 根因是 `UIMode=Kiosk`：Kiosk 把设置、刮削、退出等管理菜单藏起来。备份 `es_settings.cfg.bak-uimode` 后改为 `Full`，重启 ES 即恢复完整主菜单；注意与开机瞬间压到 A 键触发的 **BaRT 引导菜单**（黑底白字 9 项）区分开，后者不是 UI 模式 |

---

## 四、无线 SSH（拔掉 SD 卡也能运维）

现在不用拔卡插读卡器，直接走 WiFi SSH 连机完成文件传输与配置修改：

| 操作 | 方式 |
|---|---|
| 登录 | `ssh ark@<掌机内网IP>`（老 KEX，算法放宽见上） |
| 免交互单命令 | `scripts/sshx2.exp <IP> <密码> "<cmd>"` |
| 通用 SSH | `scripts/ssh-generic.exp <IP> <用户> <密码> "<cmd>"` |
| 取 / 传文件 | `scripts/scp_dtb.exp`（拉回 DTB）、`scripts/scp_put.exp <本地> <远程> <IP> <密码>`（单文件）、`scripts/scp_putr.exp <本地目录> <远程> <IP> <密码>`（递归） |
| 可做的事 | ROM 归位、补 BIOS、改 ES / RA 配置、起停 `emulationstation.service`、读 `dmesg` / `journalctl -u emulationstation` |
| sudo | 链式多个 sudo 会卡住 expect，必须写成单次：`echo <密码> | sudo -S sh 脚本` |

> 通道稳定时 scp 实测 4–16 MB/s 波动；传 2GB 级大镜像别走 WiFi（本机也没有这种大镜像）。

---

## 五、产物与备份

### 5.1 本机型无大系统镜像

与手机端（红米 4 / POCO F1）不同，这台掌机**没有自编译、固化的系统镜像**；设备上需要备份的个人产物是**配置改动及其回滚备份**和**自写工具脚本**。ROM 素材属可再得的下载件，不进个人备份。

### 5.2 随仓库带走的自制件（公开可再得）

`scripts/` 目录下为自写 / 自改脚本与 SSH 封装；`assets/` 下为板级 DTB 与脱敏后的配置快照；`docs/` 为盘点清单与扫描记录。

| 文件 | 大小 | SHA256 | 说明 |
|---|---|---|---|
| `assets/r36s-panel4-type1-devicetree.dtb` | 93,978 B | `dc24380b0d76fa63b2d2c5256ba8b852f9d052260de33e50ffe5a270b651ff95` | Panel4 type1 板级设备树 |
| `assets/r36s-config.tgz` | 12,771 B | `aae1dbc5c9dd28995fb866e92139d5ae484e679b1fc06c325185c7c5508159bb` | ES 输入 / 系统定义、boot.ini、USB WiFi 规则、batteryplus 覆写；**已剔除含 WPA PSK 的网络连接配置** |

### 5.3 设备侧配置备份（回滚用，留机内）

| 类别 | 文件 | 备份位置 |
|---|---|---|
| ES 设置 | `es_settings.cfg`（grid / Kiosk / 网格尺寸 / UI 模式改动） | `~/.emulationstation/es_settings.cfg.bak-grid`、`.bak-grid2`、`.bak-mode`、`.bak3`、`.bak-uimode`、`.bak-parse`、`.bak-theme` |
| RetroArch 主 cfg | `retroarch.cfg`、音频相关 | `~/.config/retroarch/retroarch.cfg.bak`、`.bak2`、`.bak-audio` |
| RetroArch32 cfg | 32 位备选 | `~/.config/retroarch32/retroarch.cfg.bak`、`.bak-audio` |
| 核心选项 | `retroarch-core-options.cfg`（含 Palm 专项） | `.bak`、`.bak-palm`（两套目录各一） |
| ES 主题 | `carbon.xml` grid 段 | `/etc/emulationstation/themes/es-theme-carbon/carbon.xml.bak-grid` |
| MinUI 启动 | `launch.sh` 背光守护 | MinUI pak 同目录 `launch.sh.bak-bright` |
| MinUI 设备备份 | ES / RA / ES-RA 启动脚本 | `/roms/MyMinUI/r36s/bak/` |

### 5.4 版权边界（不进公开仓库）

以下材料受版权或许可约束，**只留本机 / 本地冷备，不推公开仓**：商业 ROM（仙剑 / PS1 / N64 汉化作等）、BIOS 固件集、Apple vMac 启动盘、fbneo 商业街机 romset、第三方打包的移植游戏安装体。

> **ROM 获取**：本仓库不随附任何 ROM / BIOS 镜像。需要游戏素材可自行访问 [老男人游戏网 OldmanEmu](https://www.oldmanemu.org/)（`oldmanemu.net` 自动跳转），感谢网友的分享；请按当地法律法规与各平台授权自行判断使用。

---

## 六、还没解决 / 待掌机实测

1. **vMac**：能否进 System 7 桌面；鼠标速度 / 右摇杆映射待屏幕实测。
2. **PSX 三作**（射雕 / 柯南 / 侍魂）：能否进游戏；ES PlayStation 分类是否递归列出中文子目录。
3. **PortMaster**：菜单能否正常弹出；移植游戏需另放 zip 到 autoinstall。
4. **ES 网格**：重载前端后排版 / 选中高亮 / 文件名标签待屏幕确认；当前全盘无封面图 / 缩略图 / gamelist.xml，网格先显色块 + 文件名。
5. **性能档**：N64 / NDS / PSP / Saturn / Dreamcast / Naomi 帧率待实测（预期后两者吃力）。
6. **RA 音频音量**：两套 cfg 的 `audio_volume` / `audio_mixer_volume` 出厂即 `0.000000`，该版本取值语义未核实，未改动。

---

## 七、文件清单

```
r36s-arkos/
├── README.md                  # 本文
├── scripts/
│   ├── Battery_Check.sh        # 按电压估算电量（库仑计未校准，capacity 不可信）
│   ├── Place_Assets.sh         # /roms/incoming 素材按系统 / BIOS 名归位
│   ├── Test_Readiness.sh       # ArkOS4Clone 就绪自检（逐系统 ROM 数 + BIOS 判定）
│   ├── Gap_Scan.py             # 按 es_systems.cfg 扩展名真实计数 + BIOS 缺口判定
│   ├── sshx2.exp              # 免交互 SSH 单命令（老 KEX 放宽）
│   ├── ssh-generic.exp         # 通用 SSH 封装
│   ├── scp_put.exp             # 上传单文件
│   ├── scp_putr.exp            # 递归上传目录
│   ├── scp_dtb.exp             # 拉回板级 DTB
│   ├── probe.exp / probe2.exp  # 设备环境探针
├── docs/
│   ├── bios-filelist.txt       # BIOS 盘点清单
│   ├── gap-raw.txt              # 缺口原始扫描
│   ├── gap2-精确扫描.txt        # 精确缺口扫描
│   ├── usb.txt / usbtree.txt   # USB 拓扑
└── assets/
    ├── r36s-panel4-type1-devicetree.dtb
    └── r36s-config.tgz
```

> 设备上的完整 `/roms/tools` 目录（含 ArkOS 自带脚本与 24MB 的 PortMaster 安装体）属第三方混装，未整体打包进公开仓；需要时按设备内清单自取。

---

## 八、展示站（同源记录）

同一份折腾记录也发布在展示站「80后大叔」：[#p/r36s-arkos](https://zhengba-lab.pages.dev/#p/r36s-arkos)，与本仓库 README 内容同源。

---

## 九、补充排查（2026-12-06）

### 9.1 ES 游戏偏少根因与修复

- **根因**：`~/.emulationstation/es_settings.cfg` 中 `ParseGamelistOnly=true`。开启后 ES 不遍历 ROM 目录，只显示已抓进 `gamelist.xml` 的条目；本机当时仅 4 个 gamelist、共 6 条，其余盘上 ROM 一律不显示。
- **处置**：备份 `es_settings.cfg.bak-parse` 后改为 `false`，重启 `emulationstation`。修复后界面实测 **858 款游戏可用**；文件系统按 `es_systems.cfg` 扩展名白名单口径为 855 条（差额来自子目录递归与计数口径）。
- **复核**：136 个系统定义无 `enabled=false` 禁用项、无空 path；PSX 三个中文子目录的 `.cue` 已被递归扫到；NDS 目录本身无 `.nds` ROM。

### 9.2 UI 模式：Kiosk / Full 与 BaRT 引导菜单

| 现象 | 机制 | 处置 |
|---|---|---|
| 图形界面 Start 呼出的主菜单只剩「声音设定 / 离开」 | `UIMode=Kiosk`（精简模式，隐藏管理菜单） | 备份 `es_settings.cfg.bak-uimode`，改为 `Full` 后重启 ES；Full 下也可在 Settings → UI Mode 界面内切换 |
| 黑底白字、9 项的文本引导菜单（ES / RA / Wifi / 关机…） | **BaRT**（Boot and Recovery Tools）：开机 / 重启瞬间 A 键（`BTN_SOUTH`，`event2`）被按住即触发，与 UI 模式无关 | 菜单选 `1) Emulationstation` 回 ES；引导期别压 A、别连点 A |

> `Quick Mode（快捷模式）`只管自动存读档与退出回上次游戏，不改变界面精简程度，与此现象无关。

### 9.3 BIOS / 固件来源与本机计数

- **公开补缺 / 校验来源**：
  - GitHub：<https://github.com/Compulsivo/RetroBios>（fork 自 Abdess/retrobios）；项目站点 <https://abdess.github.io/retrobios/>
  - 规模：520 个系统、22,235 个 BIOS / 固件；支持一行安装脚本或按平台下 ZIP；发布附 SHA-256 与签名。脚本 / 工具 MIT，**BIOS 固件本身为第三方系统软件**，仅作个人备份、归档与互操作，不进公开仓。
- **本机存放（2026-12-06 实测）**：
  - 主库 `/roms/bios`：顶层 **527** 个文件，含子目录全量 **6443** 个（fbneo 街机素材 4188、rtp 引擎资源 1150、MAME 机种定义 334 等）。
  - `~/.config/retroarch/system/`：Palm 专用 ROM 2 个 + ScummVM 资源；`retroarch32/system/` 为空。
  - 顶层文件名清单见 `docs/bios-filelist.txt`。

### 9.4 主题现状与可扒入口

- **本机已装**：`es-theme-carbon`（carbon v2.4，作者 Rookervik，基于 simple(c) Nils Bonenberger）；`es-theme-nes-box`（v1.8，Travis Wilson / Super RetroPie）；2026-12-06 另部署三个高人气测试主题（见下）。
- **主题来源站 / 仓库**：
  - carbon 本体：<https://github.com/RetroPie/es-theme-carbon>
  - ArkOS / 小屏掌机主题管理器：GitHub Topic 搜 `emulationstation`，如 `JohnIrvine1433/ThemeMaster`（面向 ArkOS / TheRA / JELOS / ROCKNIX 等小屏设备）
  - Batocera 主题画廊（82+ 主题，带截图 / 评分 / 体积）：<https://batocera.org/themes>
  - RetroPie 官方主题文档：<https://retropie.org.uk/docs/Themes/>
- **兼容性提醒**：本机是传统 EmulationStation 2.13（ArkOS4Clone），**不是 ES-DE**；优先选标注 RetroPie / Batocera / EmuELEC / ArkOS 的传统 ES 主题，带 `-es-de` 后缀的 ES-DE 专用主题引擎格式不通用。

#### 9.4.1 本次新增测试主题（2026-12-06）

公开主题站无真实下载计数，按 GitHub star 数 + Batocera 评分作热度代理，挑三个传统 ES 主题部署到 `/etc/emulationstation/themes/`，待掌机端逐个切换实测：

| 设备目录 | 主题名 / 作者 | 仓库 | star | 文件数 | 备注 |
|---|---|---|---:|---:|---|
| `es-theme-snes-mini` | SNES Mini v1.3，ruckage | <https://github.com/ruckage/es-theme-snes-mini> | 117 | 2050 | formatVersion 3；theme.xml / base.xml / config.xml 齐全 |
| `es-theme-epicnoir` | Epic Noir，Nico La Rosa (Chicuelo) 美术 + Nick L (c64-dev) 编码 | <https://github.com/c64-dev/es-theme-epicnoir> | 118 | 519 | theme.xml 齐全 |
| `es-theme-super-retroboy` | Super Retroby v2.4，Travis Wilson | <https://github.com/KALEL1981/es-theme-Super-Retroboy> | 57 | 321 | formatVersion 4，小屏 GPi 优化；原主 xml 为 `SuperRetroboy.xml` 且 `<?xml?>` 声明写在注释之后（严格解析器报错），已补标准 `theme.xml` 并把声明移到首行 |

- **排除项**：ES-DE 专用主题（`-es-de` 后缀）引擎格式不通用；超大体积仓库不下——PlayStation-X 约 1.6GB、next-pixel 约 5.5GB，WiFi 下载与 11G 根分区都吃不消。
- **下载路径**：直连 GitHub 60s 超时不通，走 Mac 代理 `http://127.0.0.1:12334` + `aria2c -x 8 -s 8` 分段；实测均速约 200–240 KiB/s。
- **切换入口**：Full 模式下 Settings → Theme（主题）列表选择，ES 自动重载。
- **待实测**：retroboy formatVersion 4 在本机 ES 2.13 的兼容性；三套主题的网格 / 列表视图与小屏排版。

### 9.5 次级漏扫（非主因，多为早期 homebrew）

以下条目因扩展名不在系统白名单、或压缩格式未解而未列出，数量小，不建议直接给 CD 类系统加 `.zip` 白名单（容易列出能看到但 core 加载失败的条目）：

| 系统 | 漏扫 | 根因 / 建议 |
|---|---|---|
| Dreamcast | 7 个 homebrew `.zip` | 内混 `.cdi` / 裸 `.bin` + 数据目录；解压整理成 `.cdi/.gdi/.chd` 标准结构 |
| PSP | 7 个 `.zip` + 1 个 `.rar` | RAR5，设备无 unrar；电脑端解压为 `.pbp/.iso/.cso/.chd` 回拷 |
| Saturn | 2 个 homebrew `.zip` + 仙剑 `.mdf` | 裸 `.bin` 源码包，SS core 兼容性存疑；`.mdf` 可转 `.cue/.chd` |
| Jaguar | 1 个 `.zip`；Vectrex | 1 个 `.bin` | 单文件 homebrew，可评估补扩展名并实测 |
| Mega Drive | 3 个 `.rar` | RAR5 未解；电脑端解压为 `.md/.bin/.gen/.zip` 回拷 |

---

*个人设备实测记录，命令以当时环境为准；刷机 / 改配置有风险，变砖自负。*

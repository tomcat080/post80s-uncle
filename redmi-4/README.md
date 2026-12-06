# 红米 4（prada）刷 postmarketOS + 自编 mainline 内核：开机黑屏排障全记录

> 设备代号 `prada` · 序列号 `a979c25e` · 骁龙 430（MSM8937）/ 2GB + 32GB
> 记录时间：2026-12-06 · 状态：pmOS v25.12 + 自编 `7.1.3-msm89x7` 内核，显示 / 触屏 / USB 网络可用；**开机黑屏已用用户态守护绕过**，内核根因未解

一句话：这台 2016 年的红米 4 现在跑 postmarketOS（Alpine + systemd + Phosh），内核是从 7.1.3 官方 tag 自己编的 mainline。显示是整台机器里最难的一段——从「完全黑屏」到「按一下电源键能亮」，再到「开机自己亮」，最后固化成可刷镜像。

---

## 一、机器档案

| 项目 | 值 |
|---|---|
| 型号 / 代号 | 红米 4 标准版 / `prada` |
| 序列号 | `a979c25e` |
| SoC | 高通骁龙 430（MSM8937），8× Cortex-A53，Adreno 505 |
| 内存 / 存储 | 2GB / 32GB eMMC（A-only，无 A/B） |
| 引导 | `lk2nd 0.5`（`fastboot flash boot lk2nd-msm8952.img`） |
| **当前系统** | **postmarketOS v25.12**（Alpine v3.23 + `postmarketOS/extra-repos/systemd` v25.12） |
| 桌面 | Phosh 0.51.0-r2（phoc + tinydm 起会话） |
| Mesa | 25.2.7-r1 |
| **内核** | **`7.1.3-msm89x7`**，自编，`#1 SMP PREEMPT Thu Dec 3 20:33:20 CST 2026 aarch64` |
| 主机名 | `midori` |
| 用户 | `momoi`（uid 10000，密码 `147147`） |
| 分区 | `userdata`（`mmcblk0p59`）里套了一层分区表：`p1` = boot（ext2 225M）、`p2` = root（ext4，镜像内已扩到 4G）；刷机就是整张镜像写进 `userdata` |
| 网络 | USB NCM：手机 `172.16.42.1`、Mac `172.16.42.2`，`ssh root@172.16.42.1` 免密 |

### 硬件里几个容易搞错的点

| 项 | 值 |
|---|---|
| 面板 | `xiaomi,prada-hx8394f-boe`，HX8394F 控制器 + BOE 屏，**4 lanes / RGB888**，VIDEO 模式 `mode_flags=0x613`（BURST + HSE + NO_EOT + CLOCK_NON_CONTINUOUS） |
| 面板 reset | `gpio60`，ACTIVE_LOW（实测 out high，未复位） |
| 背光 | `pmi8950_wled`，正常亮度 1257（插电时 2048 / 最大 4095） |
| 触屏 | 敦泰 `ft5426` @ i2c-1 `78b7000` 地址 `0x38`，驱动 `edt_ft5x06`，`/dev/input/event4`（编号每次启动会变） |
| 触屏 reset / irq | `gpio64` / `gpio65` |
| 背光使能 | `gpio98`（out high） |
| 原厂 platform-enable | `gpio99`，**实测悬空未使用**（in low） |

---

## 二、走到这一步的路线（简）

1. 出厂 Android → 解 BL → `lk2nd`。
2. 先试 Ubuntu Touch 路线（`mi8937-ubuntu`）：tty 能上屏，桌面起不来，中途还吃了一次砖（EDL 救回）。
3. 换 **postmarketOS 官方 `qcom-msm89x7` 镜像**（6.17.8 内核），能开机进桌面，但**触屏不响应**（`atmel 1-004a i2c -6`，驱动认错了芯片）。
4. 用 pmOS 官方 **`v7.1.3-r1` tag 重建内核**，触屏通了（`edt_ft5x06` 认到 ft5426）。
5. 显示仍然不对：**开机黑屏，必须按一次电源键（灭→亮）才出锁屏**。这是本文的主线。

> 用户态固定在 v25.12，**不升 edge**：升 edge 会覆盖 `/boot`，把手改的 dtb / initramfs / 模块树一起冲掉。

---

## 三、黑屏的现场取证

### 3.1 先装「黑匣子」

`scripts/prada-boot-capture.sh` + `prada-boot-capture.service`：开机后 T+40s、T+140s 各抓一份现场到 `/var/log/prada-boot/boot-<boot_id>-{early,late}.log`，保留最近 6 份。抓的内容：

- cmdline、`/sys/class/drm/card0-DSI-1/dpms`、connector 的 `status / enabled / modes`
- `/sys/module/msm/parameters/fbdev`、`brightness / actual_brightness`
- regulator `l8 / l10 / l11 / l17`（DSI 与面板供电）
- `/sys/kernel/debug/dri/0/state`（完整 atomic state）
- 完整 `dmesg`、完整 trace、`journalctl -b -u tinydm` 尾 400 行、`-t prada-wake` 尾 60 行

> 坑：`Type=oneshot` 的服务在 `ExecStart` 返回后会杀掉自己 cgroup 里的残留进程，后台脚本会被一起带走。必须 `RemainAfterExit=yes`，并且 `ExecStart` 用 `/bin/sh -c 'nohup ... &'` 立刻返回、不阻塞 `graphical.target`。

### 3.2 再给面板驱动插桩

面板驱动在 `drivers/gpu/drm/panel/msm89x7-generated/panel-xiaomi-prada-hx8394f-boe.c`，只加了 4 处 `pr_info`：`probe enter`、`prepare enter (mode_flags/lanes)`、`prepare on() ret=`、`unprepare enter` / `unprepare off() ret=`。

编译必须带交叉工具链，否则会用 host gcc，报 `-fsanitize=shadow-call-stack` 不支持：

```bash
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
make -j12 M=drivers/gpu/drm/panel/msm89x7-generated modules
```

> **不能热重载**。解绑面板会拆散 DRM 组件链（GPU OPP 报 `no supported OPPs`、`/dev/fb0` 消失），只能落盘等下次启动。

### 3.3 2026-12-06 08:01 冷启动的完整时间线

三份日志（面板插桩 / phoc / 守护）时间线完全对得上，原始日志在 `logs/`：

| 时刻 | 来源 | 事件 |
|---|---|---|
| `[24.816842]` | 内核 | `PRADA-PANEL: probe enter` |
| `[24.993983]` | 内核 | `prepare enter (mode_flags=0x613 lanes=4)` |
| `[25.158509]` | 内核 | `prepare on() ret=0` ← **面板首次上电初始化成功** |
| `08:00:18` | journal | `tinydm.service` active，phoc 启动 |
| `08:01:17` | phoc | `[backend/drm/util.c:65] Failed to parse EDID` |
| `08:01:27` | phoc | `[backend/drm/atomic.c:81] connector DSI-1: Atomic commit failed: Resource busy` ← **故障原样复现** |
| `08:01:28` | 守护 | `iface up (dpms=On) -> cycle` |
| `08:01:38` | 守护 | `cycle#1 off=Off on=On` / `cycle-done dpms=On` ← **屏幕亮起，直接出锁屏** |
| `[56.494424]` | 内核 | `unprepare enter`（守护 `SetActive(true)`） |
| `[56.619929]` | 内核 | `unprepare off() ret=0` |
| `[58.549668]` | 内核 | `prepare enter`（守护 `SetActive(false)`） |
| `[58.709068]` | 内核 | `prepare on() ret=0` |

### 3.4 结论（关键）

**面板在 25.16s 就已经初始化成功（`ret=0`），到 56.5s 之间没有任何 `unprepare / prepare`。**

也就是说：黑屏**不是**「屏没点亮」，**不是**「初始化失败」，**不是**背光没开。面板一直被 DRM 认为处于 prepared 状态，phoc 在 ~50s 的首次 modeset 没有让它重新初始化。真正没生效的是**启用链路**（DPU/DSI 扫描输出，或提交完成事件）在「开机首次组合」下没有走通；一次完整的 disable → enable 就能把它拉正。

这也解释了为什么「按一下电源键」总是有效的——它做的正好就是一次 DPMS off → on。

---

## 四、治标：用用户态守护复刻「电源键」

Phosh 把电源键的动作暴露在 D-Bus 上：

```bash
sudo -u momoi env DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus \
  gdbus call --session --dest org.gnome.ScreenSaver \
  --object-path /org/gnome/ScreenSaver \
  --method org.gnome.ScreenSaver.SetActive true     # 灭：phoc 打 "Turning off"，dpms=Off
  # false → "Modesetting"，dpms=On，提交干净通过，不再 busy
```

守护 `/usr/local/bin/prada-screen-watch.sh`（全文见 `scripts/`）的要点：

- **只**用 D-Bus `GetActive` 探活，判断「会话起来了没有」。`pgrep -x phoc` 匹配不到（`/usr/bin/phoc` 的 comm 与名字不一致），旧脚本因此每次空转 40 秒再盲做一遍，之前那次「验证成功」其实是撞上的。
- 状态机：接口从「无」变「有」（开机，或 phoc 崩溃重启）→ 触发一次 cycle。
- 必须看到 `dpms` 真实 `Off→On` 跳变才算成功（`d1=Off && d2=On`），否则最多重试 3 轮，每轮 `SetActive(true)` → sleep 2 → 读 dpms → `SetActive(false)` → sleep 2 → 读 dpms。
- `Restart=always` + `After=tinydm.service` + `WantedBy=graphical.target`。

实测：开机 1 秒内就绪，10 秒完成，不重复触发；phoc 崩溃重启也能自动恢复。

**回滚**：

```bash
sudo systemctl disable --now prada-screen-wake.service
sudo rm /usr/local/bin/prada-screen-watch.sh /etc/systemd/system/prada-screen-wake.service
```

---

## 五、固化镜像

### 5.1 镜像里有什么

`pmos-debugH.sparse.img` 在两个前作（base + G）的基础上加了三样：

1. 守护 + 取证两个 unit 及其脚本，已在 `graphical.target.wants` 里 enable；
2. 插桩版面板模块（保留 `PRADA-PANEL` 日志，方便以后回看）；
3. `/root/panel-backup/` 里的原版面板模块（129,474 B），随时可换回。

cmdline 也清理了：G 里那两个 `trace_buf_size=16M trace_event=dpu_crtc_vblank_cb,...` **实测全部失败**（dmesg 报 `Failed to enable trace event` 7 条，`trace` 为 0 entries），H 里直接删掉。

最终 cmdline：

```
pmos_boot_uuid=e3823ce3-f0bf-4b31-b14d-69d791950655 pmos_root_uuid=9de50237-4618-45e7-9322-ac982a38956c pmos_rootfsopts=defaults console=ttyMSM0,115200 consoleblank=0
```

### 5.2 镜像信息

| 项 | 值 |
|---|---|
| 文件 | `pmos-debugH.sparse.img` |
| 大小 | 2,038,222,432 B（约 1.90 GiB） |
| SHA256 | `fa43882fe803e3cb53ee670f57711f1a6337256648d6d9025d65c28b054ce747` |
| 根分区 | ext4，扩到 4.0G，占用 2.0G |
| 模块 | 766 个 `.ko.zst`，`modules.dep` 766 行 |
| 面板模块 | sha256 `f190376c17e31cc96271c0f2fc3dce0d6a143d4644c55612a126e3bdfc39c2a3` |

### 5.3 下载（GitHub Release）

| 文件 | 大小 | 链接 |
|---|---|---|
| `pmos-debugH.sparse.img` | 2,038,222,432 B | [redmi4-pmos-v1](https://github.com/tomcat080/post80s-uncle/releases/tag/redmi4-pmos-v1) |
| `lk2nd-msm8952.img` | 323,600 B（lk2nd 0.5，standalone） | 同一个 Release |
| `SHA256SUMS.txt` | 173 B（上面两个文件） | 同一个 Release |

> 单文件 1.9GiB，贴着 GitHub 2GiB 的单文件上限，所以单独发一个 Release；仓库历史里不放镜像。

### 5.4 刷写

```bash
fastboot flash boot lk2nd-msm8952.img
fastboot erase system
fastboot flash userdata pmos-debugH.sparse.img     # 约 2.0GB，sparse，分 4 段
```

`lk2nd-msm8952.img` 是 standalone 版（323,600 B，SHA256 `eea6c8c8764a055a8d1c1f705e2effc9fd09083bddbaf2fe0de67ffef93d0fba`），与镜像 P1 里内嵌的 `lk2nd.img`（315,408 B）不是同一个文件，刷 boot 用的是前者。

### 5.5 校验与重建

```bash
shasum -a 256 pmos-debugH.sparse.img
# fa43882fe803e3cb53ee670f57711f1a6337256648d6d9025d65c28b054ce747
```

重建用 `scripts/build-image-h.sh`：解 sparse → 扩根分区到 4G → 灌 boot 四件套 → 整树覆写模块 → overlay 守护/取证 → 改 momoi 密码与 dconf → 回收 sparse。物料（`h-materials/`，266MB）含 boot、模块树和上述新文件。

---

## 六、无线 SSH（拔掉数据线也能进）

设备自己连 WiFi，不依赖 USB 网卡。现状：

| 项 | 值 |
|---|---|
| SSID | `K2P`（NetworkManager 连接名同为 `K2P`） |
| 地址 | `172.16.11.7/21`，网关 `172.16.10.1`，DNS `172.16.10.1, 223.5.5.5` |
| 网卡 / 驱动 | `wlan0` / `wcn36xx`（1×1 802.11n） |
| 登录 | `ssh root@172.16.11.7` |

两条改动，都是为了让「拔线之后还能顺利用」：

**① 关无线省电。** `wcn36xx` 默认省电，空闲时进入打盹，发包前要等它醒来。关之前 30 次 ping 平均 145.7 ms（max 575 ms，stddev 158），关之后平均 5.1 ms（min 2.2 / max 37.2，0 丢包）。

```bash
nmcli con modify K2P 802-11-wireless.powersave 2 && nmcli con up K2P
```

**② 地址改静态。** 原来是 DHCP，重启后可能换 IP；`avahi-daemon` 又是 inactive，`midori.local` 解析不了，换了地址就只能去路由器翻租约。

```bash
nmcli con modify K2P ipv4.method manual ipv4.addresses 172.16.11.7/21 \
    ipv4.gateway 172.16.10.1 ipv4.dns "172.16.10.1,223.5.5.5"
```

配置落在 `/etc/NetworkManager/system-connections/K2P.nmconnection`（`powersave=2`、`address1=172.16.11.7/21`），重启后仍生效。

实测吞吐：scp 取 20MB 用时 4.09 s，约 **4.89 MB/s**，已接近这颗 1×1 芯片的上限。结论是 SSH 管理和传日志够用，**传 2GB 级镜像仍然别走 WiFi**。

两个注意点：

- 静态地址写在手机侧，万一 K2P 把 `.7` 又分给别的设备就会撞车；最稳的还是路由器里按 MAC 绑定，设备侧退回 DHCP。
- 无线连的是 `K2P`（2.4G），换 SSID 或换网络后需要重新配一遍。

---

## 七、踩坑速查表（都是实测否定过的路，别再走）

| 坑 | 现象 | 结论 |
|---|---|---|
| 以为 `Resource busy` 是病因 | 加 `console=ttyMSM0,115200` 后 busy 消失 | **不报 busy 照样黑屏**，busy 只是症状 |
| 以为 fbcon 能造出提交 | 运行时注入 60 行内核控制台输出 | dpu 提交计数 **0**，当前 tty0/fbcon 不接收 printk，造不出脏提交 |
| `msm.fbdev=0` | 以为参数写不进去 | 参数**写得进去**（现值 N），但对已建立的 fb0 无效；cmdline 正确写法是 `msm.fbdev=0`（裸 `fbdev=0` 无效） |
| `pgrep -x phoc` | 守护每次空转 40s 再盲做 | **匹配不到该进程**，别用它探活，用 D-Bus |
| `trace_event=` 裸事件名 | 想抓 dpu 事件 | 全部失败，须写 `dpu:*` 或 `subsys:event` |
| 会话重启兜底 | 重启 phoc 会话 | 二次会话**仍然 busy**，无效 |
| `systemctl stop/start tinydm` | 想复现冷启动故障 | **复现不出来**，必须是真冷启动 |
| 解绑面板/DPU 驱动 | 想热重载模块 | DRM 组件链被拆散（GPU OPP 报 `no supported OPPs`、`/dev/fb0` 消失），需手动上电恢复。**严禁热重载** |
| 解绑 fbcon（`vtcon1`） | 想换掉 fbcon | 无效 |
| 冻结面板供电 regulator | 想复现 | 无效，不解决 |

---

## 八、还没解决的

1. **内核根因**：为什么开机首次 modeset 的提交完成事件没生效。已写好一份只加 `pr_info` 的补丁（覆盖 `dsi_mgr_bridge_pre_enable` 的 power_on/host_enable 返回码、`dsi_mgr_bridge_post_disable`、`dpu_encoder_phys_vid_enable/disable` 的 `intf_status.is_en`、`dpu_crtc_atomic_flush` 的 `!enable` 跳过分支、`_dpu_crtc_complete_flip` 的 `event==NULL` 分支、`dpu_crtc_commit_kickoff` 的 first commit），**尚未应用**。下一步就是带上它做一次冷启动，看首次提交卡在哪一环。
2. 一个可疑点：`prepare_prev_first=true`（保证 DSI host 先上电、面板后初始化）在这条链上是否被正确遵守。目前看 `pre_enable` 顺序是对的，但 `post_disable / disable` 的配对没验证过。

---

## 九、文件清单

```
redmi-4/
├── README.md                 # 本文
├── scripts/
│   ├── prada-screen-watch.sh         # 守护：D-Bus 探活 + DPMS 灭→亮
│   ├── prada-screen-wake.service
│   ├── prada-boot-capture.sh         # 冷启动取证
│   ├── prada-boot-capture-wrapper.sh
│   ├── prada-boot-capture.service
│   └── build-image-h.sh              # 镜像 H 构建脚本
└── logs/
    └── panel-instrument.txt          # 面板插桩 + phoc 报错 + 守护日志节选
```

> 完整的冷启动档（689 行，含 dmesg / trace / dri state）留在设备 `/var/log/prada-boot/boot-cc96c77e-0e04-4d49-9382-5cb8b4c05b85-early.log`，机器相关噪音多，没往仓库塞。

镜像不进仓库历史（1.9GiB，接近 GitHub 单文件 2GB 上限），走 Release / 冷备。

---

*个人设备实测记录，命令以当时环境为准；刷机有风险，变砖自负。*

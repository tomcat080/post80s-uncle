# Sony Xperia XA Ultra（F3216 / ukulele / MT6755）root 实录

> 设备代号 `ukulele` · 型号 F3216（双卡版）· 联发科 MT6755V/B（Helio P10）
> 记录时间：2027-01-02 · 接入方式：Mac 本机 USB ADB / fastboot（序列号 `WUJ01N3AA2`）
> **结论先行：已 root**——路线 A（自提取 .86 固件注入 `ro.secure=0`）实机验证可开机；路线 B（Magisk v25.2 修补 boot）最终打通，`su -c id` = `uid=0(context=u:r:magisk:s0)`，Magisk 25.2 (25200) 运行中。TWRP 软件入口已破解——这台机的 LK 无视一切 recovery 触发（见第四节），破法是把 TWRP 刷进 boot 分区直进（ramdisk 无条件拉起 recovery，实测成功），fotakernel 留档一份；31 个关键分区 624MB 已只读兜底备份；adbd 恒降权谜题未终判（不影响 root）。

---

## 一、本机档案（ADB / fastboot 实读）

| 项目 | 值 |
|---|---|
| 型号 / 代号 | Sony Xperia XA Ultra / `ukulele`，F3216（双卡），市场港版 |
| 序列号 | `WUJ01N3AA2` |
| SoC | MediaTek MT6755V/B，arm64-v8a |
| 系统 | 36.1.A.1.86（HK），Android 7.0，安全补丁 2017-08-05 |
| 内核 | 3.18.35+（原厂）；社区包内核为 3.18.48 squall 自编（未采用） |
| Bootloader | 已解锁（`verifiedbootstate=orange`），fastboot 正常 |
| 分区 | boot 40MB、fotakernel 40MB、**无 recovery 分区**（recovery 实际住 fotakernel）；`getvar partition-size:recovery` 返回空 |
| 数据 | `/data` 走 dm-0（保持强制加密，正常开机解密） |
| 当前 root | **Magisk 25.2 (25200)**，magiskd 运行，shell 已在超级用户页放行 |

## 二、路线 A：自提取 .86 固件 + 注入 ro.secure（已实机验证）

1. 整机包 `.86` RAR（密码 `www.rom100.com`）解出 `kernel.sin`，SIN v3 解析取内核 ELF。
2. 注入 `ro.secure=0`、`ro.debuggable=1` 到 ramdisk，回封 **ANDROID! boot 镜像**（page=2048，kernel 字段 = gzip(Image) + 原始 DTB 追加在 gzip 流后，LDK 靠 inflate 到流尾取余下 DTB）。
3. `fastboot flash boot` 成功，正常开机，props 生效，数据无损（没动 fstab）。
4. **卡点**：`adb root` 回 "restarting adbd as root" 但 adbd 仍是 uid=2000。AOSP 7.0 `adb/daemon/main.cpp` 两处判断矛盾（`ALLOW_ADBD_ROOT` 疑似未编译），未终判——root 改由 Magisk 提供，不依赖 adbd。

**产物与回退件（Mac `xperia-xa-ultra/fw86/extracted/`）**

| 文件 | 大小 | SHA256 | 说明 |
|---|---|---|---|
| `boot_86.img` | 13,477,888 B | `31cacc1d2e5e529ac1a9543a1c2d76a182341c1664fda9cccce707ceb96c6f21` | 注入版（已被 Magisk 修补版取代在用） |
| `kernel.img` | 24,251,343 B | `ca9bebb222483746dd03d1c2c6462b1c3000acb261c841b4fd4c11ad78006ab0` | 原厂回退件 |

## 三、路线 B：Magisk v25.2 修补 boot（最终打通）

1. **素材**：社区包 `.182` boot 镜像（mega 协议下载破解：`g.api.mega.co.nz/cs` 的 g 请求 + packed node key `raw[0:16] XOR raw[16:32]` 解 AES-CTR）与 TWRP 附件本地留存；TWRP 结构与自封 boot 同构（page2048、同 addrs、gzip Image+DTB，ramdisk 是 LineageOS 14.1 UNOFFICIAL ukulele eng 底子）。
2. **TWRP 状态与入口破解**：`fastboot flash fotakernel recovery-XAU-3.1.1-0.img` OKAY（17558 KB），但**这台机的 LK 把所有 recovery 触发都无视了**——`adb reboot recovery`（安卓侧重启原因）进系统；`fastboot reboot recovery`（LK 自己的命令，回 OKAY）还是进系统；`fastboot boot` 报 OKAY 起来仍是系统；**连 misc 分区都不存在**，BCB 方案无从谈起。破法：解包 TWRP ramdisk 发现 `init.recovery.service.rc` 里 `service recovery /sbin/recovery` 无 `disabled`，主 init.rc `on boot → class_start default` 会无条件拉起——于是 `fastboot flash boot TWRP镜像`，重启直进 TWRP 3.1.1-0（adb 状态显示 `recovery` banner，root shell 可用，实测成功）。原厂 `fotakernel.sin` 回退件在 `fw86/`；当前布局：boot=Magisk（系统+root 在用），fotakernel=TWRP（待命），要进 TWRP 就刷 boot 切换（约30秒），物理组合键入口未测。
3. **修补**：Magisk v25.2 App 内「选择并修补一个文件」→ 选 `/sdcard/Download/boot_86.img` → 产物 `magisk_patched-25200_ifaJP.img`（13,477,888 B，`0c387e1e42585308a6f7864e38aed825d18ffa4922b56c317b8f4b92f046c16e`）。核验：kernel 重压缩后 Image 解出 19,251,224 B 与原一致、尾部 78,706 B DTB 完整；ramdisk 含 magisk cpio，`ro.secure=0` / `ro.debuggable=1` 保留。
4. **刷入**：`fastboot flash boot` OKAY → 开机 → magiskd 起、`/sbin/su` 存在。
5. **授权坑**：首次 `su` 弹窗超时被拒后，Magisk 把 shell（uid 2000）落成 deny 策略，后续请求直接拒绝不再弹窗；在 Magisk「超级用户」页把 `com.android.shell` 开关打开即通。

## 四、踩坑清单（复用价值）

- fastboot 对 boot 分区**强制 ANDROID! 头校验**，裸 ELF 直刷报 `image is not a boot image`。
- 自封 boot 的 id 字段只写 md5 16 字节到 hdr[576:592]；塞满 32 字节切片会把头缩短 16 字节、全镜像偏移错位（连挂三次才定位）。
- gzip level9 压缩 Image 时流内可能撞出假 FDT magic `d00dfeed`（LDK/解析误判），改 level1 规避。
- adb push 到 `/sdcard/Download` 的文件 **MediaStore 不索引**，DocumentsUI「下载内容/最近」里是空的；要走「显示根目录 → 本机存储 → Download」用文件系统视图选中。
- Magisk 授权弹窗有超时，超时即落 deny 策略；自动化点按必须在**同一会话内**轮询等弹窗出现再点「允许」，adb 客户端一断弹窗跟着自毁。
- 屏幕熄灭时 `uiautomator dump` 报 `could not get idle state`；RGBA PNG 直接 Read 显示全黑，要 `sips` 转 jpeg。
- `adb reboot bootloader` 可正常进 fastboot；`adb reboot recovery`、`fastboot reboot recovery`、`fastboot boot`、BCB 全部无效（见第三节，LK 无视 recovery 路径 + 无 misc 分区）。
- TWRP 的 adb 设备状态是字面量 `recovery` 而非 `device`，轮询 `adb devices` 只匹配 `device` 会误判"没起来"。
- 这台机 `/data` 出厂强制加密（forceencrypt/dm-0）但从未设过锁屏密码，TWRP 会弹 Enter Password——Cancel 即可用 TWRP（看不到 /data 文件），或试留空点勾 / `default_password`；回系统后此弹窗消失。
- TWRP 里 adbd 直接是 root + Permissive，`dd 分区 → /tmp(tmpfs) → adb pull` 即可做只读分区备份（sync 协议走原始字节，不经过 pty 不怕 CRLF 污染）。

## 五、共存方案：boot=系统 / fotakernel=TWRP 同机共存（2027-01-02 分析，组合键待实测）

### 5.1 当前分区布局（已是设计好的共存结构）

| 分区 | 内容 | 镜像头核验 |
|---|---|---|
| p23 `boot`（40MB） | **Magisk 修补版**（系统+root 在用），回退件本地 `magisk_patched.img`（k 8,010,147 / r 5,344,015） | — |
| p5 `fotakernel`（40MB） | **TWRP 3.1.1-0 常驻待命** | dump 头字段 k 8,065,530 / r 9,908,959，与源件 `recovery-XAU-3.1.1-0.img` 完全一致 |

> 勘误：兜底备份里的 `boot.img` 是「TWRP 刷进 boot 直进」那段时期的快照（头字段同 TWRP：k 8,065,530 / r 9,908,959），**不是当前 boot**；当前 boot 的回退件是 `magisk_patched.img`，别拿备份快照去刷。

### 5.2 LK 静态分析证据（dump `lk.img` / `lk2.img` 字符串层）

- LK 内部确有 **recovery/FOTA 加载分支**：`mboot_android_load_recoveryimg_hdr`、`> Recovery image size`、`Booting FOTA/recovery kernel...`、`Somc Recovery/FOTA boot`、分区名 `fotakernel`。
- bootmode 枚举：`[COLDBOOT]` / `[FASTBOOT]` / `[FOTA]` / `[RECOVERY]` / `[FOTA CRASH]`，另有 `[ONKEY PRESSED]`、`[WATCHDOG BYPASS POWER KEY]`、`[TOOL BYPASS POWER KEY]` 等原因态。
- LK 内存在按键检测模块：`mtk detect key function key = %d`、`key %d is pressed`、`KPOC+PWRKEY => change boot mode`、`Reset keys pressed long enough`。
- **软件触发全死（已实测）**：无 misc 分区→BCB 不存在；`adb reboot recovery` / `fastboot reboot recovery` / `fastboot boot` 全被 LK 无视回系统。LK 字符串层能看到 `boot-recovery` 原因串，但本机无 misc 可读，这条路在硬件上不成立。
- 未终判：LK 的 RECOVERY 分支到底由「物理按键」还是「warmboot 原因寄存器」触发——字符串层看到两类模块都在，但未做代码级交叉引用（LK 为位置相关二进制，字符串不取绝对地址字面量，基址枚举未命中，放弃硬解）。

### 5.3 实体组合键路线（已实测放弃）

社区 F31/F32 家族记载的流程：拔线关机 → 按住电源+音量下至震动 → 立刻同时按住音量上+音量下直到 TWRP。<RichMediaReference>["http://www.shturl.cc/7f77d58093575251061accb0fb2ed7b7","http://www.shturl.cc/8c13da00a7db9439bfb5332f86767c8f","https://4pda.to/forum/index.php?showtopic=771814"]</RichMediaReference>插线时按键语义：音量下+插线=flashmode 绿灯，音量上+插线=fastboot 蓝灯。

**本机实测结果：多轮按键只误进 Android 安全模式，未能进入 TWRP，路线放弃。** 重启后系统正常、Magisk root 完好（`su -c id` = uid=0 magisk context）。

### 5.4 标准软件入口：boot 分区刷切（本机唯一可靠入口）

本机无 misc、LK 无视一切软件 recovery 触发，实体键也进不去，TWRP 只能靠 boot 分区刷切：

```sh
# 进 TWRP（Mac 本机，tools/twrp-switch.sh 一键完成）
./tools/twrp-switch.sh twrp
# TWRP 会话结束后回正常系统
./tools/twrp-switch.sh system
```

脚本动作：`adb reboot bootloader` → 等 fastboot 上线 → `fastboot flash boot` 对应镜像 → `fastboot reboot`。进 TWRP 用 `downloads/recovery-XAU-3.1.1-0.img`；回系统用 `magisk_patched.img`。fotakernel 分区常驻 TWRP 不动。

**免电脑回系统（TWRP 内 adb shell，已预置镜像）**：Magisk 修补版已提前放到 `/cache/magisk_patched.img`（13,477,888 B，SHA256 `0c387e1e…`）。TWRP 里 adb root 直接 dd 回 boot 再重启即可，不用连 Mac：

```sh
adb shell
dd if=/cache/magisk_patched.img of=/dev/block/platform/mtk-msdc.0/11230000.msdc0/by-name/boot
reboot
```

注意 `/cache` 会在恢复出厂/清缓存时被清，镜像丢失后用脚本 `system` 分支经电脑补回。

### 5.5 两个方向的可行性边界（用户诉求拆解）

- **TWRP → 进系统**：可行。电脑走脚本 `system`；免电脑走上面 TWRP 内 dd 回 boot。
- **系统 ADB → 直进 TWRP**：**不改 boot ramdisk 做不到**。已实测全死的通道：`adb reboot recovery`、`fastboot reboot recovery`、`fastboot boot`、BCB/misc（无此分区）；LK 是 S1 boot，系统侧写的标记/属性它不读，社区同机型也没有 ADB 直进 TWRP 的先例。
- **完整共存（双向扳机互通）只能走方案③**：boot 镜像内同时带系统 init 与 TWRP 环境，系统 root 写标记文件（`/cache` 或 persist），ramdisk 早期 init 自检标记→拉起 TWRP；TWRP 清标记→重启回系统，两个方向都不依赖 LK、不依赖电脑。风险：单内核（TWRP 用户land 在原厂 3.18.35 内核上的显示/触摸/解密兼容性未验证）、ramdisk 改造有 bootloop 风险；31 分区备份 + fastboot 回退件兜底。

### 5.6 保留的未来备选

- **未确认点**：`fastboot flash recovery <img>` 在本机 LK 命令表里实际写到哪个分区（`getvar partition-size:recovery` 为空、by-name 无 recovery 条目，写回 OKAY，疑似别名到 fotakernel）。
- LK 字符串层能看到 FOTA / RECOVERY / FASTBOOT 等 bootmode 枚举与 warmboot reason 翻译模块，但未做代码级交叉引用；其他重启原因串（如 fwupgrade 类）是否能映射到 fotakernel，未上机实测。

## 六、当前状态与下一步

- **在用**：Magisk 修补版 boot（sha256 `0c387e…`），系统 36.1.A.1.86 + root 在线；原厂与注入版均留档可回退。
- **TWRP**：实体组合键实测放弃（误进安全模式，见 5.3）；标准入口 = `tools/twrp-switch.sh` 刷切 boot 分区（见 5.4），fotakernel 常驻一份。
- **兜底备份**：`backups/twrp-partdump-20270102/`——31 个关键分区 624MB 只读 dump + SHA256SUMS（ta/ltalabel、nvram/nvdata/protect1/2/proinfo、md1*、lk/lk2、seccfg、para、boot、fotakernel、tee1/2、keystore、oem 全量等）。注意其中 `boot.img` 是 TWRP 时期快照（见 5.1 勘误）。
- **可回退**：`fastboot flash boot magisk_patched.img`（当前 Magisk 版）；原厂回退件 `fw86/extracted/kernel.img`；fotakernel 回退件同目录。
- 待办：adbd 降权谜题终判（`setprop service.adb.root 1` 未测完）；下一步折腾候选——Magisk 模块生态、LOS14.1（7.1.2）升级、postmarketOS sony-ukulele 移植（pmOS wiki 已有条目：已能开机、USB SSH 可用、触屏 ELAN ektf3249、需 msm-fb-refresher，无预构建包需自编）、社区 .182 内核对比（WiFi NVRAM 风险，nvram 已备份）；插卡/蓝牙/相机日常项随缘测。

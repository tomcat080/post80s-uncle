# Sony Xperia XA Ultra（F3216 / ukulele / MT6755）root 实录

> 设备代号 `ukulele` · 型号 F3216（双卡版）· 联发科 MT6755V/B（Helio P10）
> 记录时间：2027-01-02 · 接入方式：Mac 本机 USB ADB / fastboot（序列号 `WUJ01N3AA2`）
> **结论先行：已 root**——路线 A（自提取 .86 固件注入 `ro.secure=0`）实机验证可开机；路线 B（Magisk v25.2 修补 boot）最终打通，`su -c id` = `uid=0(context=u:r:magisk:s0)`，Magisk 25.2 (25200) 运行中。TWRP 已刷入 fotakernel 但软件入口进不去；adbd 恒降权谜题未终判（不影响 root）。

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
2. **TWRP 状态**：`fastboot flash fotakernel recovery-XAU-3.1.1-0.img` OKAY（17558 KB），但 `adb reboot recovery` 直接进正常系统（stock init 不认 recovery 原因）、`fastboot boot` 报 OKAY 起来仍是系统——软件入口两路都不通，物理入口未试；原厂 `fotakernel.sin` 回退件在 `fw86/`。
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
- `adb reboot bootloader` 可正常进 fastboot；`adb reboot recovery` 不行（见上）。

## 五、当前状态与下一步

- **在用**：Magisk 修补版 boot（sha256 `0c387e…`），原厂与注入版均留档可回退。
- **可回退**：`fastboot flash boot fw86/extracted/kernel.img`（原厂）；fotakernel 回退件同目录。
- 待办：adbd 降权谜题终判（`setprop service.adb.root 1` 未测完）；TWRP 物理入口（音量下+电源）未验证；插卡/蓝牙/相机等日常项随缘测。

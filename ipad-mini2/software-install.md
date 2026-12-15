# 未激活机装软件战记（AppSync + 手动 ipa + WiFi SSH）

> 2026-12-15 实战记录。前提：12.5.8 已绕激活进 SpringBoard，Cydia/dpkg/substrate 已装。

## 0. 为什么 App Store 走不通

- 设备端登录 Apple ID：Mac 双重认证通过后，iPad 弹「验证失败 / 无法联系服务器」——登录流最后要拿设备身份向 albert 验证，未激活被拒。与历史 iOS 10.3.3 现象一致。
- **结论**：未激活机装软件只能走越狱侧通道。

## 1. lockdown 死路（ideviceinstaller 不可用）

```
ideviceinfo -k DeviceName
→ ERROR: Could not connect to lockdownd: Invalid HostID (-21)
```

- 设备 `/var/db/lockdown/` 目录为空（无 HostID/配对记录），未激活设备无法完成主机配对，lockdown 一切服务拒绝。
- **影响**：Mac 端 `ideviceinstaller`（走 installation_proxy over lockdown）彻底不可用。
- **绕过**：设备本地进程直连 installd 不需要 lockdown——但设备上没有 `ipainstaller`/`appinst` CLI（akemi 源已死拿不到 deb）。于是走**纯手动安装**。

## 2. 手动安装法（已验证跑通）

原理：绕过 installd，直接把 app 放进系统路径 + 写 MCM 元数据 + `uicache` 注册。AppSync 的作用是让 installd/AMFI 放行未签名 app（本路径下 ldid adhoc 即可）。

```bash
# Mac 端（iproxy 4444 44 已起，或直接 WiFi ssh -p 22）
UUID=$(uuidgen | tr 'A-Z' 'a-z')
ssh root@dev 'mkdir -p /var/mobile/Containers/Data/Application/'$UUID
# 1) 解包 ipa，把 Payload/X.app 整个推到 /Applications/X.app
tar -C Payload -cf - X.app | ssh root@dev 'tar -C /Applications -xf -'
# 2) MCM 元数据（bundle + data 两个容器各一份，MCMMetadataIdentifier = bundle id）
ssh root@dev 'cat > /Applications/X.app/.com.apple.mobile_container_manager.metadata.plist' < meta.plist
# 3) 权限 + adhoc 签名（必须保留原 entitlements，用 ldid -e 提取后再 -S 写回）
ldid -e X.app/X > ent.xml && ldid -S ent.xml X.app/X
ssh root@dev 'chown -R mobile:mobile /Applications/X.app; chmod 755 /Applications/X.app/X'
# 4) 注册图标（系统 uicache 只认 /Applications 路径）
ssh root@dev '/usr/bin/uicache -p /Applications/X.app'
```

**坑位记录**：

1. **设备端 ldid 是老版**：`ldid -S` 会破坏 Mach-O（`missing LC_DYLD_INFO load command`）。签名一律在 Mac 端做（Legacy-iOS-Kit 自带 ldid v2.1.5-procursus7，不破坏 load commands）。
2. **`uicache -p` 只接受 `/Applications/` 下路径**（报 `Path must be within /Applications/`），所以手动安装的 app 放 `/Applications` 而不是容器 UUID 目录。
3. **没有 URL scheme 的 app 远程启动**：`uiopen <url>` 只能开注册了 scheme 的 app；实测 Delta 的 `uiopen delta://` 三次变体全部静默失败（无进程、无崩溃日志），**手点图标即可正常进入**——图标点击与 uiopen 是不同代码路径。
4. **scp 不可用**：设备无 `/usr/libexec/sftp-server`，传文件用 `ssh 'cat > remote' < local` 或 tar 管道。

## 3. AppSync Unified 116.0 安装

- `cydia.akemi.ai` 官方源已死（2024-12 起失效，Wayback 可查）。改走 GitHub release：
  - rootful 版（本机用）：`ai.akemi.appsyncunified_116.0_iphoneos-arm.deb`（`iphoneos-arm64` 是 rootless 专用，不要）
  - `https://github.com/akemin-dayo/AppSync/releases/tag/116.0`
- 依赖 substrate 从 apt 缓存反查：`apt.bingner.com/debs/1443.00/mobilesubstrate_0.9.7102_iphoneos-arm.deb` + `com.saurik.substrate.safemode_0.9.6001.1_iphoneos-arm.deb`
- 三个 deb 推到设备 `dpkg -i`，postinst 自动 reload installd，再 `launchctl reboot userspace` 激活。

## 4. Delta 版本兼容实测

| 版本 | MinimumOSVersion | Mach-O 格式 | iOS 12.5.8 结果 |
|---|---|---|---|
| v1.6（2024-07） | **14.0** | `LC_DYLD_CHAINED_FIXUPS` + `LC_DYLD_EXPORTS_TRIE`（iOS 14+） | **死**：`Termination Description: DYLD, missing LC_DYLD_INFO load command`；改 plist 也救不了（dyld 层拒绝） |
| **v1.4（2023-02）** | **12.2** | `LC_DYLD_INFO_ONLY`（classic） | **活**：手动安装 + adhoc 签，进入游戏扫描界面 |

**通用规律**：iOS 14+ 用新 Xcode 编译的 ipa 用 chained fixups，iOS 12 dyld 不认——**装 ipa 前先验 `otool -l | grep LC_DYLD` 和 `MinimumOSVersion`**。

## 5. WiFi SSH（脱离 USB）

```bash
# 设备端起独立 dropbear（binpack 的 launchd plist 只读且只绑 127.0.0.1，改不了）
nohup /binpack/usr/sbin/dropbear -p 22 -S /binpack/bin/bash -r /private/var/dropbear_rsa_host_key &
# Mac 端
ssh -p 22 root@<iPad局域网IP>   # 密码 alpine
```

- **局限**：`nohup` 进程无 launchd 保护，可能被 Jetsam 杀；重启后消失。恢复：插 USB 跑 `scripts/ipad2_restore.sh`（会自动重起 22 并实测）。
- **历史 IP 陷阱**：`192.168.80.20` 是旧网络的 IP；用设备端 `/binpack/sbin/ifconfig en0 | grep 'inet '` 取当前 IP。

## 6. 越狱工具盘点（iOS 12.5.8 / A7 iPad mini 2）

| 工具 | 支持范围 | 类型 | 状态 |
|---|---|---|---|
| **checkra1n 0.12.4** | iOS 12.0+（A7–A11，checkm8 硬件漏洞） | 半 tethered，**重启需电脑引导** | **当前在用**，最稳 |
| **unc0ver** | iOS **11.0–14.8**（官网） | semi-untethered，**重启后点 app 重越，免电脑** | 待实验：ipa 需手动 adhoc 签 + 手动安装 |
| **Chimera** | iOS **12.0–12.5.8**（A11 及以下，含 A7） | semi-untethered，免电脑 | 待实验：同上 |
| palera1n | iOS 15+ | — | 不支持 12.x |
| Electra | iOS 11.x | — | 不支持 12.x |

**方向**：unc0ver/Chimera 是「没电关机不找电脑」的正解候选——重启后点 app 重新越狱，再 WiFi SSH 跑恢复脚本。风险点：exploit app 的 adhoc 签名有效性、与 checkra1n bootstrap 的共存。

## 7. 10.3.3 vs 12.5.8 对比（题外话备忘）

| 维度 | iOS 10.3.3 | iOS 12.5.8 |
|---|---|---|
| App Store 可装 app | 2026 年主流 app 基本要求 iOS 12/13+，**10 已被主流抛弃** | 覆盖面大一截（大量 app 最低线停在 12） |
| 32 位老 app | **能跑**（iOS 11 砍 32 位，10 是最后支持线） | 不能 |
| 越狱工具 | H3lix/Meridian/g0blin 等老工具，基本停维护、签名渠道死 | checkra1n 活跃 + unc0ver/Chimera 可选 |
| 越狱生态/插件 | 老 tweak 黄金末期 | AppSync 116、现代源、substrate 现代版 |
| 未激活装软件 | 同样要越狱手动装 | 同样要越狱手动装（本篇路线） |

**结论**：能折腾的范围差不多，**12.5.8 明显更好折腾**（工具现代、app 覆盖广）；10.3.3 唯一独特价值是 32 位老应用兼容。10.3.3 降级线已判死，两边只能选 12.5.8 这条路继续。

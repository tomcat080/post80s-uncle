# iPad mini 2 → iOS 12.5.8 绕激活进桌面施工记录（2026-12-15，MBP8,2）

## 设备
- iPad4,4 / j85ap / A7 / CPID 0x8960
- ECID hex `0x6f44b985650`（十进制 7646310061648），SN `944ddefc587fb729f669c2d1f4cc572abda2098f`
- WiFi MAC `54:e4:3a:d3:10:c9`，Wi-Fi IP `192.168.80.20`，128G
- iOS **12.5.8 (16H88)**，ActivationState 仍是 **Unactivated**
- USB PID：DFU `0x1227` / Recovery `0x1281` / 正常模式 `0x12ab`

## 本次达成

**已进 SpringBoard 桌面。** Setup.app 已删、`ForceNoBuddy` 已写入、SpringBoard 已 patch、黑屏死循环已解。
真激活依然是失败的（albert `drmHandshake` 返回 500），本次是**绕过**激活门卫。

---

## 诊断链：SpringBoard 的三个“门卫”

反汇编 SpringBoard（11.8MB，`otool -tV` 169 万行）得到的硬逻辑，
`-[SBSetupManager _isInSetupMode]`（`0x10037b0f4` 起）顺序检查三个条件，任一命中即进 Setup 模式：

| 门卫 | 判断条件 | 本次解法 |
|---|---|---|
| ① | `_BYSetupAssistantNeedsToRun()` | 写 `ForceNoBuddy=true` ✅ |
| ② | `-[SBLockdownManager brickedDevice]` | **patch SpringBoard 单指令** ✅ |
| ③ | 迁移标记（ivar，默认 0） | 不挡路 ✅ |

### 门卫②为什么必须 patch（数据源是死结）

```
brickedDevice = (lockdownState != 2)              ← 0x1002c587c
lockdownState  ← _state (ivar @ 0x100a9bd44)      ← 0x1002c58a0
_state         ← _setupActivationState            ← 0x1002c5648
               ← MAEGetActivationStateWithError() (MobileActivation.framework)
               ← mobileactivationd ← activation_record.plist
```

`_state` 的映射（`0x1002c5648` 反汇编）：

| MobileActivation 返回 | `_state` | `brickedDevice` |
|---|---|---|
| `kMAActivationStateActivated` / `FactoryActivated` | **2** | NO（放行） |
| `kMAActivationStateUnactivated` | 1 | YES |
| 未知状态 | 3 | YES |
| 返回错误 / 空值 | 0 | YES |

设备实测：`/var/containers/Shared/SystemGroup/systemgroup.com.apple.pisco.suinfo/Library/`
**只有 `Caches`，根本没有 `activation_records/` 目录** → 从未激活成功。
有效激活记录要 Apple 私钥签名，伪造不可能 → **只能绕过判断本身**。

---

## 四个修复（按执行顺序）

### 1. 删除 Setup.app（门卫①的前提）

根分区重挂，**三个条件缺一不可**：

```bash
mount -t apfs -o rw,update,union /dev/disk0s1s1 /
```

- **必须带 `-t apfs`**：macOS 的 mount 在给“设备+路径”时缺 `-t` 会直接报
  `You must specify a filesystem type with -t.`（本次实测踩过，RC=1）
- **必须带 `union`**：`-u`/update 重建挂载时若不写 union，会把 union 层掀掉 →
  `/bin` 只剩 `df`/`ps`、dropbear 的 `/etc` 跟着没 → **新 SSH 连接全部
  `kex_exchange_identification: Connection closed by remote host`**（复现两次）
- 成功标志：`mount` 输出里 `/dev/disk0s1s1 on /` **不再有 `read-only`**，
  且 `echo t > /.wtest` 能写进去

然后删：

```bash
/binpack/bin/rm -rf /Applications/Setup.app
```

**注意工具位置**：根 `/bin` 只有 `df` 和 `ps`，**没有 `rm`/`ls`/`touch`/`mkdir`**！
完整工具集在 `/binpack/bin/`（ls rm cp mkdir mv…）和 `/binpack/usr/bin/`
（grep find head killall…）。所有命令都要用全路径，否则 `command not found`。

### 2. 写 `ForceNoBuddy`（门卫①）

文件：`/var/mobile/Library/Preferences/com.apple.purplebuddy.plist`

**坑：直接改文件会被 `cfprefsd` 的内存缓存覆盖。**
实测：写入成功后，cfprefsd 用旧内容回写，日志一直
`found no value for key ForceNoBuddy in CFPrefsPlistSource`。

正确顺序（必须在同一个 SSH 会话里一气呵成）：

```bash
killall -9 SpringBoard      # 先停掉调用方
killall -9 cfprefsd         # 再停缓存服务（launchd 会按需重启它）
# 立即写 plist（XML 格式），含 SetupDone / ForceNoBuddy / SetupFinishedAllSteps
# SpringBoard 重启时触发 cfprefsd 拉起 → 它第一次读该 domain 就是新文件
```

验证日志（决定性证据）：

```
SpringBoard(SetupAssistant) <Notice>: BYSetupAssistantNeedsToRun is NO due to ForceNoBuddy.
```

### 3. SpringBoard 单指令 patch（门卫②）

- 虚拟地址 `0x10037b2a0`，文件偏移 `0x37b2a0`（Mach-O `__TEXT` vmaddr `0x100000000` → fileoff 0）
- `cbz w22, 0x10037b2f8`（`0x340002d6`）→ `b 0x10037b2f8`（`0x14000016`）
- 效果：**忽略 brickedDevice 的结果**，直接走门卫③ → migration=0 → `reason=0` → 不进 Setup

脚本见 [`scripts/patch_springboard.py`](scripts/patch_springboard.py)。

**签名**：checkra1n 的 AMFI patch **直接放行，无需重签**，替换后 SpringBoard 正常启动（实测）。

**替换顺序**（避免 launchd 拉起时读到半截文件）：

```bash
cp -p SpringBoard /var/tmp/SpringBoard.bak        # 1. 备份原版
# 2. patch 后的推到 /var/tmp/SpringBoard.new
killall -9 SpringBoard                            # 3. 停进程
mv /var/tmp/SpringBoard.new /System/Library/CoreServices/SpringBoard.app/SpringBoard
chown root:wheel ...; chmod 755 ...               # 4. 立即原子替换
```

### 4. 黑屏死循环 → 清 SpringBoard 缓存（**最关键的一步**）

patch 后 SpringBoard 起来了、不崩溃，但**纯黑屏**，CPU **91–94% 持续满载**
（12 分钟烧掉 11 分 26 秒）→ 典型死循环。

根因：`/var/mobile/Library/Caches/com.apple.springboard/` 里的缓存损坏。

清掉这四项再重启：

```bash
rm -rf /var/mobile/Library/Caches/com.apple.springboard/Cache.db*
rm -rf /var/mobile/Library/Caches/com.apple.springboard/com.apple.metal
rm -rf /var/mobile/Library/Caches/com.apple.springboard/com.apple.opengl
rm -rf /var/mobile/Library/Caches/com.apple.springboard/fsCachedData
killall -9 SpringBoard
```

实测效果：CPU **立刻从 94% 降到 2.7–4.5%**，**桌面出来**。

> 历史上 12.5.8 那次“一直黑屏看不到桌面”，很可能就是同一类问题
> （Setup.app 被动过 / 系统状态异常后 SpringBoard 缓存卡死）。

---

## 关键文件与回滚

| 文件 | 位置 | 说明 |
|---|---|---|
| SpringBoard 原版 | Mac `/tmp/SpringBoard.bin` | 从设备拉取，11852848 B |
| SpringBoard patch 版 | Mac `/tmp/SpringBoard.patched` | 改了 4 字节 |
| **设备侧原版备份** | 设备 `/var/tmp/SpringBoard.bak` | **回滚用** |
| plist 原版备份 | 设备 `.../com.apple.purplebuddy.plist.bak` | 回滚用 |
| 完整反汇编 | Mac `/tmp/sb.asm` | 169 万行，otool -tV |

回滚：

```bash
cp -p /var/tmp/SpringBoard.bak /System/Library/CoreServices/SpringBoard.app/SpringBoard
killall -9 SpringBoard
cp /var/mobile/Library/Preferences/com.apple.purplebuddy.plist.bak \
   /var/mobile/Library/Preferences/com.apple.purplebuddy.plist
# plist 回滚同样要先 killall cfprefsd，否则被缓存挡住
```

---

## 遗留 / 下一步

- **SMB 常驻 LaunchDaemon**（原目标后半段）未做 —— 下一步
- 真激活仍 `Unactivated`（albert `drmHandshake` 500），本次是绕过不是修复
- `idevicesyslog` 抓不到日志（全盘找不到 `syslog_relay`），诊断只能靠 `ps` 采样 CPU
- **持久性**：`ForceNoBuddy`、patch、Setup.app 删除都写在**真实系统卷**（rw），
  **重启不丢**；但 checkra1n 是 tethered → 重启后 dropbear 没了，
  要 SSH 必须重新 DFU 越狱（本次已配合 6 次）
- 旁挂系统卷不可行：`mount -t apfs -o rw /dev/disk0s1s1 <path>` 报 `Resource busy`（RC=73），
  APFS 不允许同卷二次挂载

## 环境

- MBP8,2 / macOS Monterey 12.7.6 / x86_64
- checkra1n 0.12.4（`/Applications/checkra1n.app`，`LANG=en_US.UTF-8` 启动防中文崩溃）
- Legacy-iOS-Kit `~/Legacy-iOS-Kit/bin/macos/`
- SSH：`iproxy 4444 44` + `sshpass -p alpine ssh -p 4444 root@127.0.0.1`（**端口 44**，不是 22）
- 设备侧工具：`/binpack/bin/`、`/binpack/usr/bin/`

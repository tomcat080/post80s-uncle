# Windows MTKClient 卡点分析

时间：2026-12-13 16:49

截图：`tools/windows-mtkclient-watchdog-stuck.png`

## 截图判断

Windows 设备管理器显示：

- `MediaTek PreLoader USB VCOM_V2023 (Android) (COM87)`

MTKClient 输出停在：

```text
正在等待 PreLoader 或 BROM 设备连接...
已检测到设备，works by jackson's MtkClient
握手成功
CPU: MT81630
WDT: 10007000
...
关闭 WatchDogTimer...
100/100 (100.0%)
```

这组信息说明：

1. 电脑已经和 MediaTek PreLoader 建立基础串口通信。
2. `100/100` 只是关闭看门狗这一步的进度，不代表分区读取、DA 加载或解锁成功。
3. 截图里没有继续出现 `BROM mode detected`、`HW code`、`SBC enabled`、`DA payload`、`Kamakiri` 等后续阶段。
4. 设备管理器名称是 `PreLoader USB VCOM`，因此当前更像停在 PreLoader/看门狗交互，而不是 amonet 所需的纯 BootROM 阶段。

## 对 karnak 的意义

amonet 的 `bootrom-step.sh` 会先等待一个新出现的串口，然后执行 BROM handshake、加载 `brom-payload/build/payload.bin`、检查 GPT/boot0/rpmb，再降级 preloader/TZ/LK。它不能把普通 PreLoader 连接当成成功的 BROM exploit。

XDA 原指南要求 BootROM 设备在 Linux `lsusb` 中表现为：

```text
0e8d:0003 MediaTek Inc. MT6227 phone
```

如果是：

```text
0e8d:2000 MediaTek Inc. MT65xx Preloader
```

则说明当前仍在 PreLoader，短接时机、供电、电池连接或 USB 通道需要重试。

## Mac 端准备结果

完整 amonet 包已经下载并解压：

- 压缩包：`amonet-karnak-v3.0.1.zip`
- 解压目录：`tools/amonet-full/amonet/`
- 关键文件齐全：
  - `bootrom-step.sh`
  - `fastboot-step.sh`
  - `bin/preloader.bin`
  - `bin/lk.bin`
  - `bin/tz.img`
  - `bin/microloader.bin`
  - `bin/twrp.img`
  - `brom-payload/build/payload.bin`

Mac Python 环境：

```text
tools/mac-check/venv/bin/python
Python 3.14.7
pyserial 3.5
```

## 插回 Mac 后的执行顺序

### 1. 先只插 USB，不短接

在 Mac 终端运行：

```bash
system_profiler SPUSBDataType | grep -A10 -iE 'MediaTek|MT65xx|MT6227|PreLoader|BootROM'
```

预期：

- `0e8d:2000` / `MT65xx Preloader`：普通 PreLoader，不是目标 BROM。
- `0e8d:0003` / `MT6227`：BootROM，可继续。

### 2. 先启动 amonet 等待脚本

```bash
cd "/Volumes/mac/TARGET-20261126/FireHD8-8th/tools/amonet-full/amonet"
PATH="/Volumes/mac/TARGET-20261126/FireHD8-8th/tools/mac-check/venv/bin:$PATH" ./bootrom-step.sh
```

脚本应显示：

```text
Waiting for bootrom
```

### 3. 再断电、短接、插线

1. 关机并拔掉 USB。
2. 按 CLK 测试点与金属屏蔽罩/地的位置保持短接。
3. 保持短接插入 Micro-USB；通常不需要按电源键。
4. 脚本出现 `Remove the short and press Enter` 后再松开短接并回车。
5. 若脚本仍等待或设备回到 `0e8d:2000`，拔掉重试；必要时断开电池后再短接。

### 4. 成功标志

成功时应依次出现：

```text
Found port = /dev/cu.usbmodem...
Handshake
Init crypto engine
Load payload .../payload.bin
Check GPT
gpt_parsed = ...
```

只有进入 GPT 检查和后续写分区阶段，才说明 BROM exploit 已真正生效。

## 停止条件

如果多次重试仍只有：

- `0e8d:2000` PreLoader；
- watchdog kick / serial mismatch；
- 无法进入 BROM；
- 或 MTKClient 明确提示 BROM 被修补、efuse/安全启动阻止；

则不要运行 `brick.sh` 或 `brick-6312.sh`。当前 7.3.3.1 上的软砖路径不是免拆机降级路径，且新硬件若封 BROM，brick 后可能没有已知恢复方法。

## Mac 端实测

2026-12-13 16:52，Mac 系统信息确认设备经 USB 2.0 Hub 接入：

```text
MT65xx Preloader
产品 ID：0x2000
厂商 ID：0x0e8d (MediaTek Inc.)
```

这仍是 PreLoader，不是 `0e8d:0003` BootROM。下一步应先启动 `bootrom-step.sh` 等待新串口，再断电、保持 CLK 短接并插入 USB；脚本提示松开短接后再松开并回车。若反复回到 `0e8d:2000`，再尝试断开电池后重新短接。

# iPad mini 2（iPad4,4 / j85ap）

- **SoC**：Apple A7（CPID 0x8960 / BDID 0x0a）
- **ECID**：hex `0x6f44b985650`（十进制 7646310061648）
- **UDID/SN**：`944ddefc587fb729f669c2d1f4cc572abda2098f`
- **WiFi MAC**：`54:e4:3a:d3:10:c9`
- **容量**：128G
- **当前系统**：iOS **12.5.8 (16H88)**，ActivationState 仍为 `Unactivated`

## 方向索引

| 方向 | 状态 | 记录 |
|---|---|---|
| 10.3.3 在线降级 | **判死**：原装 SEP TSS 拒、futurerestore 多次失败，已确认放弃 | 历史记录，未入本仓库 |
| 12.5.8 绕激活进桌面 | **已进桌面**（2026-12-15） | [activation-bypass/README.md](activation-bypass/README.md) |
| SMB 网络盘常驻 LaunchDaemon | 待做（原目标后半段） | — |

## 两条硬结论

1. **真激活走不通**：`albert.apple.com/deviceservices/drmHandshake` 对这台机器固定返回 **HTTP 500 Internal Server Error**（端点本身健康，空 plist 会正常回 400），命令行 `ideviceactivation`、Finder、走本地代理换出口 IP 三种方式全部失败 → 只能绕过激活门卫。
2. **绕过要连过三道门卫**，其中门卫②的数据源是死结（必须 patch 二进制），详见 [activation-bypass](activation-bypass/README.md)。

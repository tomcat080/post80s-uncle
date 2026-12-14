# K2P 静态 IP 与 WiFi ADB 记录

日期：2026-12-14  
设备：Fire HD 8 2018 / karnak，序列号 `G0W0T9059253F3WA`  
系统：LineageOS 24.0（Android 17）

## 结果

K2P 已从 DHCP 改为静态地址，保存后网络验证通过：

| 项目 | 值 |
|---|---|
| SSID | `K2P` |
| IP 地址 | `172.16.11.97/21` |
| 网关 | `172.16.10.1` |
| DNS 1 | `114.114.114.114` |
| DNS 2 | `223.5.5.5` |
| 网关 ping | 2/2 收到，约 13 ms |
| WiFi ADB | `172.16.11.97:5555` 已连接 |

`ip addr` 中地址为 `scope global` 且 `valid_lft forever preferred_lft forever`，说明不是临时 DHCP 租约。

系统同时启用了 Private DNS，当前验证到的私有 DNS 地址为 `223.5.5.5`；这是 Android 的专用 DNS 设置，不影响上述静态 IP、网关和路由。

## 操作方式

普通 ADB shell 无法直接修改 WiFi 配置：

- `cmd wifi` 没有静态 IP 子命令。
- `adb root` 被系统设置阻止。
- 当前 `ro.debuggable=0`、`ro.secure=1`，即使写入 `adb_root_enabled` 也不能获得 adbd root。
- 尝试从 fastboot 临时启动/重刷 TWRP 时，当前 fastboot 返回 `the command you input is restricted on locked hw`，因此没有继续走 TWRP 改 `WifiConfigStore.xml` 的路线。

最终通过系统 WiFi 设置界面完成：

1. 打开 K2P 网络详情。
2. 点击“修改”。
3. 展开“高级选项”。
4. 将“IP 设置”从 DHCP 改为“静态”。
5. 填写 IP、网关、前缀长度和 DNS。
6. 保存并验证。

自动化脚本：

```text
tools/set_k2p_static.py
```

验证日志：

```text
logs/static-ip-20261214.txt
```

界面抓取与过程截图保存在：

```text
tools/wifi-static/
```

## WiFi ADB 注意事项

本次通过 USB ADB 执行：

```bash
adb -s G0W0T9059253F3WA tcpip 5555
adb connect 172.16.11.97:5555
```

`adb tcpip 5555` 通常在设备重启后失效。若重启后 WiFi ADB 断开，需要重新用 USB 连接并执行上述命令；也可以在开发者选项中使用 Android 17 的“无线调试”并完成配对。

## 回退

如需恢复 DHCP：

1. 设置 → 网络和互联网 → WLAN → K2P 详情 → 修改。
2. 高级选项 → IP 设置 → 改回 `DHCP`。
3. 保存。

若静态地址与路由器 DHCP 池冲突，建议在 K2P 路由器中按设备 MAC `fc:49:2d:fe:88:36` 做 DHCP 保留；当前设备使用的是随机化 MAC，路由器保留时需以当前 MAC 为准，或在 WiFi 详情中关闭 MAC 随机化。

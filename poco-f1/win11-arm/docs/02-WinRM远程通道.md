# 02 · WinRM 远程通道（2026-11-29）★关键突破

> 结论：**SSH 在这台 WoA 上装不上，WinRM 就是等价替代**，已打通、可持续复用。

## 连接参数（可直接复用）

- 地址 `http://172.16.12.21:5985/wsman`（IP 是 DHCP 拿的，重启可能变）
- hostname `WIN11ONPOCOF1`，用户域 `win11onpocof1`
- 账号 `woa` / 密码 `<WINRM_PASSWORD>`（不要写进仓库，运行时设环境变量），transport=`basic`
- 前提：服务端已开 `auth Basic=true`（`winrm set winrm/config/service/auth '@{Basic="true"}'`）
- 本地客户端：`pywinrm 0.5.0`（`pyspnego`/`requests_ntlm` 也在，ntlm 未必需要）

最小客户端见 `scripts/winrm_run.py`，体检见 `scripts/woa_probe.py`。

## 为什么走"HTTP 投放台"这条路

Windows 默认 Public 网络，入站（ping/3389/5985/22）全丢，但**出站 HTTP 放行**。鸡生蛋困局：远程服务没开 → 我没法远程开门 → 第一推动必须在手机屏幕上点一下。

解法：Mac 起临时 HTTP 投放台（带 480 s 自杀开关），手机 `iex (irm http://<Mac-IP>:8899/vX.ps1)` 主动拉脚本执行，脚本把每步结果 POST 回投放台。用完显式关掉投放台、复验端口无残留。

## 五版脚本的踩坑链

| 版本 | 问题 |
|---|---|
| o.ps1 | 卡在装 OpenSSH（蹭 Windows Update，WoA 上 `0x800F0954`） |
| fix.ps1 | 用户误按上箭头粘了旧命令 o.ps1 → 防呆把 o.ps1 覆盖成 fix 版 |
| v3.ps1 | 砍掉 `winrm set` 求快 → 5985 开了但 Basic 没开，认证被拒 |
| v4.ps1 | 满屏红字但**情报全泄露**：账号存在 / 在管理员组 / Basic=true / Listen=True |
| 重试 | basic 认证连接 → SUCCESS |

## 四个必记的坑

1. **`R` 是 PowerShell 里 `Invoke-History` 的别名**。`function R(){}` 会被别名劫持，所有 `R "xxx"` 变成"找不到命令行历史记录"红字，回传 POST 从不执行。日志函数**绝不能命名为 R**，用 `Log`/`Say`。这次因祸得福——红字反而把每个变量值都打印出来，等于自动写了份体检报告。
2. **防火墙中文显示名**：Windows 自带 RDP 规则是中文名，按英文名匹配失败。自建规则一律按 `-Name` 建。
3. **诊断脚本别吞错误**：`net user ... /add 2>$null` 看不到状态，要 `2>&1 | Out-String` 原文回传。
4. **WoA 上 `Enable-PSRemoting`/`Test-NetConnection` 会长时间挂起**，开门脚本别用；`winrm set` 会挂进度条但不是死锁，让它跑完。

## 通道脾气

连着操作后 `open_shell` 阶段会瞬时超时（端口 5985 仍 OPEN、服务活着，只是会话建不起来），过十几分钟自愈。排查时先探端口、有界重试一次，仍不通就等自愈或用向日葵兜底——**别死磕**。

`ping` 不通是正常的（防火墙挡 ICMP），不代表通道死了。

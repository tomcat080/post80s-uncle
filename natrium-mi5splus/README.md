# 小米 5S Plus（natrium / MSM8976 Pro）

工程固件 FCJ139B_B7，Android 6.0.1，内核 3.18.20-perf，aarch64，BL locked。

## 状态

- **root**：满血真 root（uid=0，context `u:r:su:s0`，SELinux Permissive，`/system/xbin/su` 真 setuid，`ro.debuggable=1`）。`/system` 为 dm-verity 只读，`mount -o rw,remount` 被内核拒；可写持久分区为 `/data`、`/persist`、`/cache`。
- **BL 解锁**：官方签名解锁链路被非本人账号查找手机锁定（返回 20038）；2016 原生 aboot + 三组 xbl 对照全掉 9008；改字节 / testkey 重签 / devinfo 补丁 / 未签名 TWRP / 跨机 CM13 包均已否决。启动链安全限制不可逆，不再走解锁路线。
- **SMB 文件服务器**：工程固件内用户态 Samba 4.25.4 已跑通，`/sdcard` 局域网共享给 Mac，实测写 10.3 MB/s / 读 5.5 MB/s；**开机自启已固化**（复用 init `cs-early-boot` 服务钩子，重启后 445 自动监听）。详见 [smb/部署报告_20261220.md](smb/部署报告_20261220.md)。

## 网络（2026-12-20 固化）

- 静态 IP `172.16.13.54/21`，网关 `172.16.10.1`，DNS `114.114.114.114`。
- 网络 ADB `172.16.13.54:5555`；USB 序列号 `1234567890ABCDEF`。
- 时区 `Asia/Shanghai`。

## 目录

- `smb/` — 用户态 Samba 部署：配置、启停脚本、bionic 缺口 shim 源码与编译产物、43 个依赖 deb 清单、开机自启钩子（`qdss.agent.sh` / 回滚备份 `qdss.agent.sh.orig`）、部署报告。

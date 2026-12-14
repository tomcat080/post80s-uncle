# 私有 GitHub Release 完整数据备份

完整非 ROM 数据已上传到**私有仓库**：

- 仓库：<https://github.com/tomcat080/fire-hd8-karnak-backup>
- Release：<https://github.com/tomcat080/fire-hd8-karnak-backup/releases/tag/fire-hd8-karnak-data-20261214>
- 标签：`fire-hd8-karnak-data-20261214`
- 上传时间：2026-12-14

原档案库 `tomcat080/post80s-uncle` 是公开仓库，因此完整 `/data/data` 备份没有放进 Git 或公开 Release；这里只保存发布说明、资产哈希、源文件清单和上传脚本。

## Release 资产

| 文件 | 大小 | SHA-256 |
|---|---:|---|
| `twrp-data-data.tar.gz` | 677,477,209 字节（约 646 MiB） | `5451ec280c7007771bb0e0e31b497b4e67aa6468965dc204bd141f3c3cb82c76` |
| `fire-hd8-karnak-workdir-excl-rom-and-data-20261214.tar.gz` | 216,694,316 字节（约 207 MiB） | `6ae9fa2604327579c45fda213ec27797ffaca94574aba96c28c8829190b1f302` |
| `fire-hd8-karnak-accessible-backup-20261214.tar.gz` | 55,177,907 字节（约 53 MiB） | `241b5f2f96aa194f2309a67a63e912884fc1c44a22aeec0d1dbf9ac00322cf9e` |
| `SHA256SUMS.release.txt` | 234 字节 | 见 Release 资产摘要 |
| `SHA256SUMS.source.txt` | 137,540 字节 | `24a78cddfc5a22ba4f3c92fdf7607bec8a8c7830159f17a2e77a6bde71d9105b` |

`fire-hd8-karnak-accessible-backup-20261214.tar.gz` 是 LOS24 阶段的可访问数据备份，包含 `/sdcard` 回传（96 个文件）、当前包列表/属性、ROM 哈希和备份说明。它不是 TWRP 全分区镜像；当时 fastboot 处于锁定状态，`fastboot boot/flash recovery` 被拒绝，`adb/fastboot reboot recovery` 也回到系统。若需要完整 TWRP 分区镜像，需重新 CLK 短接进入 amonet hacked fastboot。

工作目录归档包含 971 个源文件，排除：

- 可从原编译者 Release 下载的 LOS24 ROM；
- 单独上传的 `twrp-data-data.tar.gz`；
- 临时上传目录 `backup-20261213/github-release/`；
- macOS 的 `.DS_Store`。

## 本地原始位置

```text
/Volumes/mac/TARGET-20261126/FireHD8-8th/backup-20261213/twrp-data-data.tar.gz
/Volumes/mac/TARGET-20261126/FireHD8-8th/backup-20261213/github-release/fire-hd8-karnak-workdir-excl-rom-and-data-20261214.tar.gz
```

## 恢复注意

- `twrp-data-data.tar.gz` 是 TWRP 备份的 `/data/data`，恢复前确认设备序列号仍为 `G0W0T9059253F3WA`，并优先在 TWRP 中按原备份结构还原。
- 工作目录归档保留原始相对路径，可解压回外置盘同名目录。
- 上传脚本 [`upload-release.sh`](upload-release.sh) 仅用于重新上传；它从本机 Git 凭据读取 GitHub Token，脚本本身不包含 Token。

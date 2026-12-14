# Fire HD 8 karnak 非 ROM 数据备份

- 设备：Fire HD 8 2018 / karnak / `G0W0T9059253F3WA`
- 备份时间：2026-12-14
- 说明：LOS24 ROM 可从原编译者 Release 下载，未重复上传；本 Release 保存 TWRP `/data/data` 备份和完整工作目录（排除 ROM、大数据包自身和临时上传目录）。
- 仓库为私有仓库；其中可能包含应用私有数据、账号状态或聊天记录，请勿公开转发。

## 资产

1. `twrp-data-data.tar.gz`：TWRP 备份的 `/data/data`，646 MiB，24,605 个条目。
2. `fire-hd8-karnak-workdir-excl-rom-and-data-20261214.tar.gz`：脚本、日志、截图、APK、工具包、备份元数据等工作目录快照，207 MiB。
3. `SHA256SUMS.release.txt`：两个大资产的 SHA-256 和字节数。
4. `SHA256SUMS.source.txt`：工作目录归档内 971 个源文件的哈希清单。

## 恢复提示

- 数据 tar 可在 TWRP 中解压到 `/data/data`，或在恢复环境中按实际目录结构还原；还原前确认设备序列号和分区。
- 工作目录归档包含原始路径结构，可直接解压到外置盘同名目录。
- LOS24 原编译 Release：https://github.com/sonseh/fire-hd8-karnak-lineage/releases/tag/24.0-20261212
- 公开操作档案：https://github.com/tomcat080/post80s-uncle/tree/main/fire-hd8-karnak

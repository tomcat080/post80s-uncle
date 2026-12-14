# 大文件与冷备清单

## 已上传私有 GitHub Release

完整非 ROM 数据已上传到私有仓库 `tomcat080/fire-hd8-karnak-backup` 的 Release `fire-hd8-karnak-data-20261214`：

<https://github.com/tomcat080/fire-hd8-karnak-backup/releases/tag/fire-hd8-karnak-data-20261214>

| 文件 | 大小 | SHA-256 | 说明 |
|---|---:|---|---|
| `twrp-data-data.tar.gz` | 677,477,209 | `5451ec280c7007771bb0e0e31b497b4e67aa6468965dc204bd141f3c3cb82c76` | TWRP `/data/data` 备份，24,605 个条目。 |
| `fire-hd8-karnak-workdir-excl-rom-and-data-20261214.tar.gz` | 216,694,316 | `6ae9fa2604327579c45fda213ec27797ffaca94574aba96c28c8829190b1f302` | 排除 ROM、数据 tar 和临时上传目录后的完整工作目录快照，含 971 个源文件清单。 |
| `SHA256SUMS.release.txt` | 234 | 见 Release 资产 | 两个大资产的字节数与哈希。 |
| `SHA256SUMS.source.txt` | 137,540 | `24a78cddfc5a22ba4f3c92fdf7607bec8a8c7830159f17a2e77a6bde71d9105b` | 工作目录归档内源文件哈希清单。 |

公开档案库只保存 Release 说明、资产元数据、哈希和上传脚本，目录为 [`../backup-release/`](../backup-release/)。

## 仍未重复上传的大文件

| 文件 | 大小 | SHA-256 | 说明 |
|---|---:|---|---|
| `downloads/lineage-24.0-20261212-UNOFFICIAL-karnak.zip` | 840,792,950 | `0e68623df86f57173b48f2d8887efa9af657896a0583902fd5cd9071720fdd37` | 约 802 MiB；原编译者 Release 可重新下载，见 [`../sources/sonseh-lineage-24.md`](../sources/sonseh-lineage-24.md)。 |

原外置盘根目录：

```text
/Volumes/mac/TARGET-20261126/FireHD8-8th/
```

## 已入库的小型二进制

以下文件均小于 GitHub 单文件限制，已复制到 [`../artifacts/`](../artifacts/)，并在该目录列出大小、SHA-256、来源和压缩包清单：

- XDA amonet：`amonet-karnak-v3.0.1.zip`、`amonet-karnak-return-to-stock.zip`、`brick-karnak.zip`
- mtk-su：`mtk-su_r18.zip`、`mtk-su_r19.zip`、`mtk-su_r20.zip`
- 应用商店 APK：华为初始包、OPPO 32 位旧包、OPPO arm64-only 新包

## 未入库但可重新获取的内容

- LOS24 源码包、内核源码和模块源码：由 `sonseh/fire-hd8-karnak-lineage` 对应 Release 提供，本次未下载归档。
- 华为/OPPO 应用商店的后续更新包：应用内更新后的 APK 未单独导出；初始包和关键失败版本已归档。
- `tools/amonet-full/` 解压目录：其核心压缩包 `amonet-karnak-v3.0.1.zip` 已入库；解压后的脚本、payload 和 bin 可由该 zip 还原。

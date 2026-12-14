# 大文件与冷备清单

## 仍不入库的大文件

| 文件 | 大小 | SHA-256 | 说明 |
|---|---:|---|---|
| `downloads/lineage-24.0-20261212-UNOFFICIAL-karnak.zip` | 840,792,950 | `0e68623df86f57173b48f2d8887efa9af657896a0583902fd5cd9071720fdd37` | 约 802 MiB；原外置盘留存，原编译 Release 见 [`../sources/sonseh-lineage-24.md`](../sources/sonseh-lineage-24.md)。 |
| `backup-20261213/twrp-data-data.tar.gz` | 677,477,209 | `5451ec280c7007771bb0e0e31b497b4e67aa6468965dc204bd141f3c3cb82c76` | 约 646 MiB；TWRP `/data/data` 备份，原外置盘留存。 |

原外置盘根目录：

```text
/Volumes/mac/TARGET-20261126/FireHD8-8th/
```

## 已入库的小型二进制

以下文件均小于 GitHub 单文件 100 MB 限制，已复制到 [`../artifacts/`](../artifacts/)，并在该目录列出大小、SHA-256、来源和压缩包清单：

- XDA amonet：`amonet-karnak-v3.0.1.zip`、`amonet-karnak-return-to-stock.zip`、`brick-karnak.zip`
- mtk-su：`mtk-su_r18.zip`、`mtk-su_r19.zip`、`mtk-su_r20.zip`
- 应用商店 APK：华为初始包、OPPO 32 位旧包、OPPO arm64-only 新包

## 未入库但可重新获取的内容

- LOS24 源码包、内核源码和模块源码：由 `sonseh/fire-hd8-karnak-lineage` 对应 Release 提供，本次未下载归档。
- 华为/OPPO 应用商店的后续更新包：应用内更新后的 APK 未单独导出；初始包和关键失败版本已归档。
- `tools/amonet-full/` 解压目录：其核心压缩包 `amonet-karnak-v3.0.1.zip` 已入库；解压后的脚本、payload 和 bin 可由该 zip 还原。

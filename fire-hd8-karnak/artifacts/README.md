# 小型原始压缩包与安装包

这些文件均小于 GitHub 单文件 100 MB 限制，作为原始出处和离线复现材料归档。大型 ROM、646 MiB 数据备份仍不进 Git，见 [`../manifest/large-artifacts.md`](../manifest/large-artifacts.md)。

## XDA amonet 工具

| 文件 | 大小（字节） | SHA-256 | 说明 |
|---|---:|---|---|
| [`xda-amonet/amonet-karnak-v3.0.1.zip`](xda-amonet/amonet-karnak-v3.0.1.zip) | 17,874,513 | `d5365d360d3fb2d515e69501b176544b237d4d20818993064efe2815065173a6` | XDA 原帖当前 amonet 包；本次成功路径使用。 |
| [`xda-amonet/amonet-karnak-return-to-stock.zip`](xda-amonet/amonet-karnak-return-to-stock.zip) | 18,477,247 | `ec8f58b6a83ab85473b02cb10832f636baad0f06f1c7eb49a9ef76f5f84c8a32` | 回原厂流程包；本次未执行。 |
| [`xda-amonet/brick-karnak.zip`](xda-amonet/brick-karnak.zip) | 4,532,207 | `42fc58cb650ef792a1c81ed1b53525dabe6a7e0e4cc6e6056786dc4457043a6d` | 旧固件软砖/降级流程包；本次未执行，当前固件版本也不适用旧利用链。 |

压缩包内容清单：

- [`zip-listings/amonet-karnak-v3.0.1.txt`](zip-listings/amonet-karnak-v3.0.1.txt)
- [`zip-listings/amonet-karnak-return-to-stock.txt`](zip-listings/amonet-karnak-return-to-stock.txt)
- [`zip-listings/brick-karnak.txt`](zip-listings/brick-karnak.txt)

## mtk-su 实验性 root 包

| 文件 | 大小（字节） | SHA-256 | 说明 |
|---|---:|---|---|
| [`mtk-su/mtk-su_r18.zip`](mtk-su/mtk-su_r18.zip) | 43,460 | `1455bbe63722076627363bdcb89d983c220fe1445cf4ce7fbe084c12ec9ba177` | 本机尝试失败的版本之一。 |
| [`mtk-su/mtk-su_r19.zip`](mtk-su/mtk-su_r19.zip) | 44,221 | `25eae9d8ed71dc5c249fecc653bf9e9988323f1df2a7239ca61263aab482bed3` | 本地留存版本。 |
| [`mtk-su/mtk-su_r20.zip`](mtk-su/mtk-su_r20.zip) | 82,447 | `35074de50087b7f34dffb1252bd271eee5b59401933e757855bc89e473505b37` | 本机尝试失败的版本之一。 |

来源线程：<https://xdaforums.com/hd8-hd10/orig-development/experimental-software-root-hd-8-hd-10-t3904595>。本地目录名保留为 `tools/mtk-su/pikpikcu-mtk-su/`，原始下载页和解压结构未在本次重新核验。

## 应用商店 APK

| 文件 | 大小（字节） | SHA-256 | 说明 |
|---|---:|---|---|
| [`app-apks/com.huawei.appmarket.2108131129.apk`](app-apks/com.huawei.appmarket.2108131129.apk) | 44,150,012 | `22b7ccda2dd286a4c15321f0356b07c56394fdc8b63b09b3435bdde08e279f04` | 华为应用市场初始包 `11.3.2.302`；应用内更新到 `16.10.1.300`。 |
| [`app-apks/com.heytap.market-20220429-armv7.apk`](app-apks/com.heytap.market-20220429-armv7.apk) | 32,629,391 | `0504c906c50492431ab2e8487c8b206d0e4dba35bb6182ef70c35369f700218e` | OPPO 旧版 32 位可安装包，真实包名 `com.oppo.market 9.4.0`。 |
| [`app-apks/com.heytap.market-latest.apk`](app-apks/com.heytap.market-latest.apk) | 88,243,884 | `701e329905dc2d0f4c21d157e416ac742b9603f78b9442da56e0118b8c87ab1a` | 2026 新版，仅 arm64-v8a；在本机报 `INSTALL_FAILED_NO_MATCHING_ABIS`。 |

OPPO 旧版直链记录在 [`../docs/OPPO软件商店无GMS测试记录-20261214.md`](../docs/OPPO软件商店无GMS测试记录-20261214.md)；华为初始包临时下载地址记录在 [`../docs/华为应用市场无GMS测试记录-20261214.md`](../docs/华为应用市场无GMS测试记录-20261214.md)。这些 APK 是第三方应用二进制，仅作本机测试留档，不代表对其授权、分发或修改的许可。

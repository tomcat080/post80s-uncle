# LineageOS 24 镜像出处与署名

- 原编译仓库：<https://github.com/sonseh/fire-hd8-karnak-lineage>
- 仓库说明：Amazon Fire HD 8 2018（karnak）非官方 LineageOS 24.0（Android 17）构建。
- 本次使用版本：`24.0-20261212`
- Release 页面：<https://github.com/sonseh/fire-hd8-karnak-lineage/releases/tag/24.0-20261212>
- 实际下载资产：<https://github.com/sonseh/fire-hd8-karnak-lineage/releases/download/24.0-20261212/lineage-24.0-20261212-UNOFFICIAL-karnak.zip>
- XDA 讨论帖：<https://xdaforums.com/t/rom-17-unofficial-lineageos-24-0-for-amazon-fire-hd-8-2018-karnak.4811787/>
- 原始 README 归档：[`sonseh-lineage-readme.md`](sonseh-lineage-readme.md)
- 归档时间：2026-12-14

## 原作者说明中的关键限制

- 这些是实验性非官方构建，原作者说明只在一台平板上测试。
- 仓库本身不提供解锁工具和 TWRP；安装前需要已解锁 Bootloader 并具备 TWRP。
- 从 Fire OS 或其他 ROM 刷入时必须清除数据。
- ROM zip 只写 `boot`、`system`、`vendor`，不覆盖 TWRP/recovery。
- 本机为 32 位 `armeabi-v7a`；若安装 MindTheGapps，必须使用 **arm** 包，而不是 arm64 包。
- 原作者说明 Google Play services 不内置，可自行添加 MindTheGapps 17 arm。
- 原作者说明每个 Release 附带 GPL 源码包；内核、模块源码和补丁可在对应 Release 资产中获取。

## 署名

原 README 的 Credits 列出：

- LineageOS 项目；
- `mt8163` 团队及贡献者，包括 `488315`、`bengris32`、`R0rt1z2` 等，用于 karnak 设备、内核、vendor 和 hardware 树；
- `k4y0z` 与 `xyz\`` 的 amonet；
- `amazon-oss` 发布的 MediaTek 连接模块源码；
- AOSPA（Paranoid Android）的 Dolby manager 应用；
- XDA 测试者。

## 本机校验

```text
文件名：lineage-24.0-20261212-UNOFFICIAL-karnak.zip
大小：840,792,950 字节
SHA-256：0e68623df86f57173b48f2d8887efa9af657896a0583902fd5cd9071720fdd37
```

ROM 本体约 802 MiB，未提交到 Git；原外置盘路径和 Release 链接见 [`../manifest/large-artifacts.md`](../manifest/large-artifacts.md)。

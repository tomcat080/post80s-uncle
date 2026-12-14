# XDA 出处：Fire HD 8 2018（karnak）amonet 指南

- 线程：<https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/>
- 标题：`[UNLOCK][ROOT][TWRP][UNBRICK] Fire HD 8 2018 (karnak) amonet-3`
- 作者：`k4y0z`
- 首帖时间：2019-09-01；页面显示最后编辑：2020-04-04
- 首帖：<https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/post-80166353>
- 硬件短接/救砖说明（第 2 楼）：<https://xdaforums.com/t/unlock-root-twrp-unbrick-fire-hd-8-2018-karnak-amonet-3.3963496/post-80166354>
- 归档时间：2026-12-14

## 原帖关键信息

1. 该指南面向第 8 代 Fire HD 8（karnak），当前附件版本为 `amonet-karnak-v3.0.1.zip`。
2. 原帖说明该工作基于 `@xyz\`` 的原始工作，并增加了重启到 hacked bootloader 等功能。
3. 原帖明确：固件低于 `6.3.1.2` 时，该过程不要求拆机；但如果出现严重错误，仍需准备拆机。
4. 对 `6.3.1.2` 及更新固件，`mtk-su` 已被修复；若没有现成 root，旧的临时 root/brick 路线可能不可用，硬件方法被原作者描述为当前最安全的选项。
5. 原帖给出的硬件流程：
   - 设备关机；
   - 先运行 `bootrom-step.sh`，等待 `Waiting for bootrom`；
   - 按附图把指定测试点短接到地，同时插入 USB；
   - 脚本提示 `Remove the short and press Enter` 后松开短接并回车；
   - 等待脚本完成，设备进入 unlocked fastboot；
   - 再运行 `fastboot-step.sh`，等待进入 TWRP。
6. USB 判据：
   - BootROM：`0e8d:0003`，Linux 下显示 `MediaTek Inc. MT6227 phone`；
   - PreLoader：`0e8d:2000`，显示 `MediaTek Inc. MT65xx Preloader`；
   - 若看到 PreLoader，应重新尝试，而不是把它当成 BROM 握手成功。
7. 原帖还提醒：
   - 不要从 FireOS 直接刷 boot/recovery 镜像；
   - TWRP 会阻止更新覆盖 LK/Preloader/TZ；
   - 增量更新可能不适用，完整更新才是原帖讨论的范围；
   - 不建议在未评估前更新 LK。

## 原帖附件与本地归档

XDA 页面列出的附件：

| XDA 附件 | 页面显示大小 | 本地归档 | SHA-256 |
|---|---:|---|---|
| `amonet-karnak-v3.0.1.zip` | 约 17 MB | [`../artifacts/xda-amonet/amonet-karnak-v3.0.1.zip`](../artifacts/xda-amonet/amonet-karnak-v3.0.1.zip) | `d5365d360d3fb2d515e69501b176544b237d4d20818993064efe2815065173a6` |
| `amonet-karnak-return-to-stock.zip` | 约 17.6 MB | [`../artifacts/xda-amonet/amonet-karnak-return-to-stock.zip`](../artifacts/xda-amonet/amonet-karnak-return-to-stock.zip) | `ec8f58b6a83ab85473b02cb10832f636baad0f06f1c7eb49a9ef76f5f84c8a32` |
| `brick-karnak.zip` | 约 4.3 MB | [`../artifacts/xda-amonet/brick-karnak.zip`](../artifacts/xda-amonet/brick-karnak.zip) | `42fc58cb650ef792a1c81ed1b53525dabe6a7e0e4cc6e6056786dc4457043a6d` |

压缩包内文件清单保存在 [`../artifacts/zip-listings/`](../artifacts/zip-listings/)。其中 `brick-karnak.zip` 解压后包含约 114 MB 的 `brick-6312.img`、`brick.img`，本次成功路径没有执行 brick 脚本；归档仅用于保留原始工具和出处。

## 相关原始线程

- `@xyz\`` 的原始降级/解锁线程：<https://xdaforums.com/hd8-hd10/orig-development/fire-hd-8-2018-downgrade-unlock-root-t3894256>
- `@diplomatic` 的 `mtk-su` 实验性 root 线程：<https://xdaforums.com/hd8-hd10/orig-development/experimental-software-root-hd-8-hd-10-t3904595>
- `k4y0z` 作者主页：<https://xdaforums.com/m/k4y0z.7104332/>
- `@xyz\`` 作者主页：<https://xdaforums.com/m/9667509/>
- `@diplomatic` 作者主页：<https://xdaforums.com/m/8132642/>

## 与本次实测的对应关系

本机 Fire OS `7.3.3.1`、安全补丁 `2024-08-01`，实测 `PL=10、LK=6、TEE=267`，高于 amonet 脚本阈值 `max_pl=5、max_lk=1、max_tee=258`；`mtk-su r18/r20` 均失败。因此最终采用第 2 楼的硬件 BootROM 路径。成功日志见 [`../logs/bootrom-20261213-172649.log`](../logs/bootrom-20261213-172649.log)。

# tapion 内核升级路线图（4.4.153 → A13+）

调研日期：2026-12-12
设备：BQ Aquaris X3 / codename `tapion` / SDM660 家族 / 内核 4.4.153 / A/B 分区 / Android 9 vendor
目标：突破「内核墙」，让 Android 13+ GSI 能在本机稳定运行

---

## 〇、颠覆性前提：4.4 内核不是 A13 的绝对死墙

上一轮判断「内核 4.4.153 是 A13+ 的硬墙（行业门槛 A13≥4.14）」**需要修正**。关键反证：

- 同门 **BQ Aquaris X2（`zangya`，SDM636）** 和 **X2 Pro（`zangyapro`，SDM660）** 在 LineageOS 官方**就是顶着 4.4 内核跑到了 Android 13（lineage-20）**，wiki 明确写「内核版本 4.4，先前支持版本 16.0 (A9) / 20 (A13)」。
- AOSP 在 LineageOS 19（A12）用 eBPF 取代 iptables，要求内核 ≥4.9；但 **4.4 有官方 backport 版本**，这正是 X2 系列能在 4.4 上跑 A13 的原因。4.4.153 属于树末端而非中间态，`aquaris-dev/android_kernel_bq_sdm660-pie` 那个 rebase 本就是为「Android P 及未来版本」准备的。
- 结论：**内核版本数字本身不卡死 A13，卡死的是 eBPF backport 有没有做、vendor 与 GSI 是否自洽**。之前 A14 bootloop 未必是内核墙，也可能是跨代太远 / vendor 不匹配，需实测才能定性。

推论：**先走路线 A 低成本实测，再决定要不要投入路线 B 的大工程。**

---

## 一、三条路线总览

| 路线 | 做法 | 成本 | 收益 | 建议 |
|---|---|---|---|---|
| A · 先验证 | 4.4.153 直接刷 A13 GSI 试亮 | 几天，零移植 | 若成，直接登顶 A13 | **首选，先做** |
| B · 换树干 | 4.19.325 树干 + tapion 板级 bring-up | 数周~数月 | 后续 14/15 路线顺畅 | A 失败且铁了心才做 |
| C · 换宿主 | 同芯片活跃机型冲高版本 | 低 | 借别人板级成果 | 只想要高版本体验时 |

---

## 二、路线 A：4.4.153 直接上 A13 GSI（先做这个）

**前提确认（实机只读）**
```sh
adb shell getprop ro.treble.enabled      # 必须为 true
adb shell getprop ro.product.cpu.abi     # 应为 arm64-v8a
adb shell zcat /proc/config.gz | grep BPF  # 看 eBPF backport 是否存在
adb shell getprop ro.boot.slot_suffix    # 当前 b 槽
```

**步骤**
1. 选 GSI：Andy Yan 的 `lineage-20.0-*-arm64_bvN.img`（bvN = binder64 + vanilla，避开 GApps 体积问题）；或 phh A13 对应版本。
2. 保留现有 boot_b（4.4.153），只刷 system_b；A/B 双槽退路保持不变。
3. 刷前务必：`fastboot erase vbmeta_b`（本机一贯做法，绕开 AVB 校验）。
4. 刷后 `set_active b` + reboot，观察是否过开机动画。
5. 失败判定：bootloop / 卡动画 → 回退 A12；能进系统 → 检查相机、NFC、Wi-Fi、VoLTE（旧 vendor + 新 system 通病）。

**A12 满格镜像挖矿的协同价值**：A13 GSI 的 system.img 通常比 A12 更大（2GB+），把 system 分区撑到物理满格 2.5GB 正好为 A13 铺路——这是本轮挖矿的另一层意义。

---

## 三、路线 B：4.19 换树干移植（大工程，A 失败再启动）

### 核心认知
4.4 → 4.19 **不是 patch 升级，而是换树干 + 板级代码重写**。CAF msm-4.4 与 msm-4.19 在驱动组织上差异巨大：
- 4.19 把音频拆到 `techpack/`，`asoc`/`dsp`/`ipc` 分家
- DTS 写法、pinctrl/clock 框架、SMMU、显示（MDP5→DPU 演进）全变
- 两边几乎没有可 diff-apply 的路径，心理准备是**重写而非搬移**

### 现成资源（不用重复造轮子）

| 项目 | 版本 | 用途 |
|---|---|---|
| `LineageOS/android_kernel_qcom_sdm660`（lineage-20） | **4.19.325** | **首选树干**，Xiaomi/ASUS/Nubia 共用，仍在被 lineage-24 合并 |
| `aquaris-dev/android_kernel_bq_sdm660`（lineage-17.1） | 4.4.x | BQ 板级现成参考：defconfig、panel、audio、zangya 定制 |
| `aquaris-dev/android_kernel_bq_sdm660-pie` | 4.4.153 rebase | 理解 BQ 在 4.4 上的 Treble/P 适配改了什么 |
| `SonicBSV/android_device_asus_sdm660-common-4.19` | device tree | **最好的板级移植范本**，提交里明写 camera hal for 4.19 / config.fs adapt |
| `SDM660-Project/device_xiaomi_sdm660-common` | device tree | 第二套范本 |
| postmarketOS `sdm660-mainline`（6.17/6.19） | mainline | 器件驱动参考，非 GSI 底座，缺 Android HIDL/AIDL HAL |

### 工作量拆解

**第一段 · 树干与编译（数天）**
1. fork `LineageOS/android_kernel_qcom_sdm660` 4.19.325，新建分支
2. 建 `tapion_defconfig`：从 `zangya_defconfig` 或 ASUS X00TD 起步，`make olddefconfig` 后按 tapion 硬件裁剪
3. 分区布局：A/B + `BoardConfig` + bootctrl + dynamic partitions，配错就是「编得出、刷不进/起不来」

**第二段 · DTS/板级 bring-up（周~月，主要工作量）**
4. SoC 级 DTS 用 CAF 4.19 的 `sdm660.dtsi`；板级节点从 BQ 4.4 DTS 搬/重写：PM660/PM660L regulator & GPIO、USB(qusb2phy0)、eMMC(sdhc_1 HS400)、SD、WLED 背光、WiFi/BT(wcn3990)、按键、霍尔
5. **显示/panel**：最易「编译过但黑屏」。4.19 下 MDSS/DSI panel 时序、电源寄存器、ESD check、phy-poweroff 逐机型调；多 panel 供应商要分 DT 变体
6. **触摸**：中断/唤醒源、input 子系统协议差异、pinctrl 逐个校准复位/中断脚；「4.19 下触摸编译过但中断无响应」是高发区
7. **音频（改动量最大）**：`techpack/audio`，codec 是 `sdm660_cdc`，machine driver `sdm660-common.c`/`sdm660-external.c`；外放/耳机/听筒 codec 与功放 + mixer_paths/routing。ASUS 的提交序列几乎就是一份「4.4→4.19 音频踩坑清单」
8. **相机（最难保全功能）**：CAMSS/csiphy 参数、PHY ctrl26、dual VFE sync、camera hal for 4.19 OSS；需重新 extract-files 一套 4.19 兼容 blob + tapion sensor 校准数据
9. 其他：传感器、指纹、NFC、热管理(msm_lmh_dcvs)、振动、USB、config.fs/sepolicy

**第三段 · Android 侧配套**
10. device tree 按 4.19 重做：`BoardConfigCommon`、manifest/compatibility matrix（有 set kernel target-level 5 前例）、AIDL 化 light/thermal/touch/usb-gadget HAL
11. vendor blobs：确认与 4.19 ioctl/节点接口一致，不一致就换 lavender/platina/X00TD 的 blob 组合（又牵出 sepolicy）
12. GSI 收尾：dynamic partitions、vbmeta/AVB、`namespace.default.isolated`；旧 vendor + 新 system 的相机/VoLTE/指纹/加密失效是通病，非内核升级能解

### 推进顺序与证据
先只求 boot + adb + framebuffer，再按 **显示 → 触摸 → 存储/USB → WiFi/BT → 音频 → 相机** 推进，每步用 dmesg/pstore 留证据（打开 `CONFIG_PSTORE`，X2 树上就有该配置）。

### 风险排序
1. 无 tapion 现成 4.19 结果（X2 做到 A13 但用的是 4.4，板级代码只能抄结构）
2. 「4.4 已够跑 A13」是最大干扰：升内核的真正收益是长期维护路线，不是解锁 A13 能力
3. 4.4.153 是树末端，与 4.19 无 diff-apply 路径
4. techpack audio + 相机是两大深坑
5. SMMU/IOMMU 与 WiFi 耦合（ath10k_snoc firmware 签名，modem 崩 WiFi 一起崩）
6. A/B + dynamic partitions + GSI 的 bootctrl/vbmeta/system-as-root 坑（4.19 默认 two-stage init，与 4.4 的 switch_root 不同）
7. fork 后需自己承担 CAF tag 跟进
8. 合规：GPL 内核源码可用，但 camera/modem/WiFi 的 blob 不随 GPL 提供，只从自己设备 vendor 提取，勿外传

---

## 四、编译场地（零积分路线）

两台 Linux 服务器互为镜像，都可独立编译，**全程本地 CPU，零积分**：

- **tom-pan**：`tom-pan@192.168.200.209` / 12 核 / 15GB / 534GB 空闲 / 免密 sudo
- **rock-tom**：`rock-tom@172.16.14.177` / 4 核 / 15GB / root 密码同 667613 / 无免密 sudo

建议：内核源码包先在本地归档备份，编译放 tom-pan（12 核），rock-tom 做交叉验证。模型/大文件下载按用户规矩——列清单自己下，不在沙箱里死磕限速。

---

## 五、待办

- [x] 路线 A：**已成功（2026-12-13）**！4.4.153 原内核 + Andy Yan td A13 GSI 点亮，`boot_completed=1` 稳定。内核墙证伪，eBPF 缺失未致 bootloop（td GSI 有兼容）。见 README 12.12
- [x] 500MB 挖矿验收通过：断电重启后 `df /` 可用 637MB（见 README 12.11）
- [ ] 路线 B（4.19 移植）：路线 A 已成功，降级为「仅冲 A14+ 失败时才考虑」
- [ ] 源码仓库备份到知识库（用户已提过「最后备份」）

# 积成 iES-F50-D30 三遥 DTU（通信/交换板）调试收口知识库

> 归档日期：2026-12-22　来源：DESKTOP-HJSCSUJ（Win10）会话　状态：主线收口，SNMP 线已挖透
> 说明：本条目为跨会话复用知识条目；原始脚本/二进制存于 Windows 机项目目录（见末尾清单），Windows 离线时不可达。

## 1. 设备与固件基线
- 设备：积成电子 iES-F50-D30 站所 DTU（三遥配电自动化终端），配套 DMN500 后备电源模块；本次调试对象是其内嵌通信/交换板（VSOL 芯德 rswitch / NXP LPC3250）。
- 固件基线：VSOL v-solution rswitch v1.10；RP0101，HW XD-2.171.014R1A，编译 2016-10-28 17:01:40 +0800；LPC3250/ARM926EJ-S，64MB RAM，16MB NOR；Linux 2.6.27.8 #223；BusyBox v1.11.2；U-Boot 1.3.3-dirty；BCM53125 robo switch。
- 主 daemon：`/vs/vs04pl`（6,332,940 B，ELF ARM）。
- mtd 分区：mtd0 bootloader 0x20000；mtd1 bootrecord 0x20000；mtd2/3 kernel1/2 各 0x300000；mtd4/5 app1/2 各 0x400000；mtd6 config 0x100000(jffs2)；mtd7 key；mtd8 Ponmac；mtd9 HardwareVersion。
- 固件身份（离线串）：AN5006/CTC 系 MDU/OLT 交换控制面；内嵌 IDB/SNMP MIB 模块（an5006_04p4_mib ecu04 95 个、an5006_20_mib 5、ngponsystimemanage 10、ngpon_test 15、gepon*Command 32）。

## 2. 网络 / 串口 / MAC
- 板管理 IP：`169.254.65.136/16`，vlan4088 SVI（`eth0.4088`），已 `write` 落盘到 `/vs/config/usrcfg.conf`（mtd6 jffs2）；PC 以太网 APIPA 169.254.65.50/16 直连板 LAN3（FE0/3，100M 全双工），ping 通、ARP 解析到板 MAC。
- 串口：COM18，FTDI FT232R 序列号 FT97EEU2A，**9600 8N1 无流控**（115200 乱码）。
- MAC：CPU `c4:f0:ec:ea:4f:16`；Pon-1 `c4:f0:ec:e9:59:70`；Pon-2 `c4:f0:ec:e9:69:10`。
- 面板实拍：左列 LAN1–LAN4，右列 COM1–COM4，CONS 口插灰串口线、ALM 空 RJ45；A/B LOS 红、PON 绿。

## 3. 凭据与管理通道
### 登录凭据
- 通用后门（CVE-2020-29376/29378）：用户名 `admin`，口令 `!j@l#y$z%x6x7q8c9z)`；口令首字符 `!` 被行编辑吃掉、回显不显示、不掩码。
- 本机唯一真实账号：`gepon` / `gepon`，角色 ADMIN_USER，enable 口令也是 `gepon`。

### 端口与通道
| 端口 | 服务 | 说明 |
|---|---|---|
| TCP 23 | vs04pl AAA telnet | 后门/gepon 登录到 `Router(config)#`；单会话，僵尸 CLOSE_WAIT 需重启/超时释放 |
| TCP 2323 | BusyBox `telnetd -l /bin/sh` | **免密直接 root ash** `/ #` |
| UDP 161 | SNMP agent | v1/v2c，无 v3 |
| 21/22/80/443/2404/8000/8080/8443 | — | 全部关闭；无 SSH、无 Web |

- 串口 CONS 9600 走 AAA；23 为 AAA；2323 免密 ash。
- Web 不可行（离线反证）：vs04pl 内无 http/https/www/cgi/html/htm 关键字、无 boa/httpd/thttpd；串里的 `web` 只是管理 ACL 协议标签。

## 4. 救援 Shell（内存态，不 saveenv 不擦除）
- U-Boot 倒计时按 `u` → `setenv bootargs quiet noinitrd root=/dev/ram rw rdinit=/bin/sh console=ttyTX0,9600 ethaddr=c4:f0:ec:ea:4f:16 panic=1` → `bootm 0xe0380000`。
- 救援覆盖（内存态）；在救援内直跑 vs04pl 会触发自检重启。

## 5. SNMP 基线（UDP 161，实测）
### 团体名
- `public` **只读 RO**【实测】：SET 被拒，errstatus=16 authorizationError。
- `adsl` **读写 RW**【实测】：SET sysContact/sysLocation 写 T1 回读生效，已还原原值；社区表 `.3807.2.1900.2.1.4.2` 权限值=2。例外：sysName 标量被 agent 忽略写（noError 但不落地）。
- 其余候选 private/gepon/admin/123/stdONU101/123456/0001/2000 均无效；团体名明文弱默认。

### 可读系统组（MIB-II）
- sysDescr=`FHN-Platform`；sysObjectID=`0.0`(空)；sysContact=`WuHan-Fengine`；sysLocation=`WuHan-China`；sysName=空；sysServices=79；sysUpTime=TimeTicks；sysORLastChange=0。
- MIB-II 只暴露系统组 `.1` + SNMP 组 `.11`（snmpInPkts/OutPkts 等计数器）；**无接口组 `.2`、无 IP 组 `.4`、无 ARP/路由表**。

### 私有 OID 子树（离线 ELF 注册表还原 + 运行时实测）
企业号：3807 = 武汉邮科院/烽火 Fengine（与 sysContact 一致）；5875 = CAINONET（China Advanced Info-Optical Network）。

| OID 前缀 | 含义 | 运行时状态 |
|---|---|---|
| `.3807.2.1900.1/.2.1/.3.1` | 社区/ACL 配置表 | **可读**（已暴露） |
| `.5875.800` | 根/通知描述符（含 SNMPv2 通知关联 OID） | noAccess |
| `.5875.801.1.2/.3` | 运行时长 / 实时时间 | noAccess |
| `.5875.88.4` | 空表（列 17~23，行 0 全空/NULL） | 暴露但为空 |
| `.5875.88.5.888…` | 另一张业务表 | noAccess |
| `.5875.91.1.1.1` | 通用功能表索引 | noAccess |
| `.5875.91.1.12` | 系统对时管理配置/状态 | noAccess |
| `.5875.92.1.11.3` | 告警确认 | noAccess |
| `.5875.97.1.1/.2/.10` | ecu04 系统/业务/IGMP 配置与状态表（8 个索引对象） | noAccess |

- 实测 `.97/.91/.92/.801` 对 public 与 adsl 均只返回根节点 NULL 容器，子节点全部 noAccess；**adsl 视图与 public 相同，RW 团体也看不到业务子节点**。
- 叶子级 OID 由表索引在运行时生成，静态仅还原到表级前缀；完整叶子 OID 需运行时代理注册表。
- **结论：SNMP 侧摸不到三遥点表，通用 MIB 浏览器无法做图形化对点；对点/定值/点表下装只能走厂商本地维护上位机（不公开）或已打通的 CLI/ash。**

## 6. 可用命令速查
### 23 CLI（`Router(config)#`）
`show version` / `show running-config` / `show startup-config` / `show interface vlan 4088` / `show interface fastethernet 0/3` / `user list` / `write` / `switch`（退 ash）；长列表 `--More--` 发 q 或 Ctrl-C 退出；`show interface vlan` 不带编号会枚举 1–4088 全 VLAN，慎用。

### 2323 ash（BusyBox 受限）
- 可用：dd/tar/bunzip2/insmod/ip/arping/nc/ping/ifconfig/ps/dmesg/mount/ls/netstat/route/wget/tftp/ftpget。
- 无：id/strings/od/xxd/grep/sed/awk/head/tail。

## 7. 已验证死路 / 限制
- 115200 串口乱码；救援内直跑 vs04pl 自检重启；板上无 SSH 服务端；无 Web；Ctrl-C/Z/Enter 转义 AAA 不通。
- 连续 3 次 AAA 失败 `Too many failer` 整机重启锁定；23 单会话，避免与前台终端窗口抢连。
- 遥控传动、带点操作必须停电并落实安全措施、由持证电力人员执行；DMN500 电源只供电，不参与通信对点。

## 8. 待办 / 缺口
- 三遥点表、最新维护口令、点表模板需向项目集成方或积成售后索取；端子定义/定值区间/面板口令以出厂资料为准。
- ecu04 叶子级完整 OID 需读运行时代理注册表；静态表级前缀已还原。
- 若要进一步：可反汇编 IDB 注册表把 ecu04 对象名映射到叶子 OID 弧（纯离线，不动板子）。

## 9. 原始产物清单（Windows 机项目目录 `C:\Users\Administrator\Doubao\chats\2026-12-19\new-chat-1\`）
- 记录：`救援盘点与解锁路线_20261219.md`（含硬件/启动链/AAA 卡点/通道/Web 不可行/SNMP 与 OID 章节）。
- SNMP：`snmp_raw.py`(GET/团体名)、`snmp_walk.py`/`snmp_walk2.py`(去重 GETNEXT walk)、`snmp_set.py`/`snmp_set2.py`(SET 实测)、`snmp_baseline.txt`、`mib_modules.txt`(MIB 模块清单)、`mib_oid_map.txt`(私有 OID 映射)。
- 离线分析：`vs04pl.bin`(主 daemon 6.3MB)、`analyze_mib.py`/`analyze_mib2.py`、`analyze_elf2.py`~`analyze_elf7.py`(ELF 节解析/指针 xref/OID 弧提取)。
- 终端：`telnet_term.ps1`(前台终端，-Port 23 AAA 自动后门登录 / -Port 2323 免密 ash)、`shell2323.ps1`(批量 ash 命令)、`cli_run.ps1`、`recv_file.ps1`(PC 侧 TCP 接收板子推送文件)、`telnet常用命令.txt`。
- 备注：MBA42-WIN10 旧解压产物在另一离线环境，跨环境文件系统不互通；回传优先有线 USB/ADB 序列号精准锁定，不用默认 WiFi。

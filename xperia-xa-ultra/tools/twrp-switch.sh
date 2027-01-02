#!/bin/bash
# F3216 / ukulele TWRP 软件入口切换（boot 分区刷切）
# 实体组合键路线已实测放弃（误进安全模式，进不去 TWRP），本机无 misc、LK 无视软件 recovery 触发，
# 唯一可靠入口 = 重启进 fastboot → 刷 boot 分区 → 重启。fotakernel 分区常驻 TWRP 不动。
#
# 用法:
#   ./twrp-switch.sh twrp     进 TWRP
#   ./twrp-switch.sh system   回正常系统（Magisk root）
set -e

DEV="WUJ01N3AA2"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
TWRP_IMG="$DIR/downloads/recovery-XAU-3.1.1-0.img"
SYS_IMG="$DIR/magisk_patched.img"

case "$1" in
  twrp)   IMG="$TWRP_IMG" ;;
  system) IMG="$SYS_IMG" ;;
  *) echo "用法: $0 twrp|system"; exit 1 ;;
esac

[ -f "$IMG" ] || { echo "镜像不存在: $IMG"; exit 1; }

echo "[1/3] adb 重启进 fastboot ..."
adb -s "$DEV" reboot bootloader

echo "[2/3] 等待 fastboot 上线 ..."
for i in $(seq 1 20); do
  fastboot devices | grep -q "$DEV" && break
  sleep 1
done
fastboot devices | grep -q "$DEV" || { echo "fastboot 未上线，检查线/按键模式"; exit 1; }

echo "[3/3] 刷入 $(basename "$IMG") 到 boot 分区并重启 ..."
fastboot flash boot "$IMG"
fastboot reboot

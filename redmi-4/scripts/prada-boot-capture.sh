#!/bin/sh
# prada: 冷启动取证 —— 把内核日志/DRM trace/显示状态落盘，供事后分析
D=/var/log/prada-boot
mkdir -p "$D"
B=$(cat /proc/sys/kernel/random/boot_id 2>/dev/null || echo unknown)
TAG=${1:-snap}
F="$D/boot-$B-$TAG.log"
{
  echo "### boot_id $B tag=$TAG"
  echo "### date"; date; uptime
  echo "### cmdline"; cat /proc/cmdline
  echo "### dpms"; cat /sys/class/drm/card0-DSI-1/dpms 2>/dev/null
  echo "### status/enabled/modes"; cat /sys/class/drm/card0-DSI-1/status /sys/class/drm/card0-DSI-1/enabled /sys/class/drm/card0-DSI-1/modes 2>/dev/null
  echo "### fbdev param"; cat /sys/module/msm/parameters/fbdev 2>/dev/null
  echo "### brightness"; cat /sys/class/backlight/*/brightness /sys/class/backlight/*/actual_brightness 2>/dev/null
  echo "### regulators"; grep -E 'l8|l10|l11|l17' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null
  echo "### dri state"; cat /sys/kernel/debug/dri/0/state 2>/dev/null
  echo "### dmesg"; dmesg
  echo "### trace"; cat /sys/kernel/tracing/trace 2>/dev/null
  echo "### journal tinydm"; journalctl -b --no-pager -u tinydm 2>/dev/null | tail -400
  echo "### journal wake"; journalctl -b --no-pager -t prada-wake 2>/dev/null | tail -60
} > "$F" 2>&1
logger -t prada-capture "wrote $F ($(wc -c < "$F" 2>/dev/null) bytes)"
ls -1t "$D"/boot-*-*.log 2>/dev/null | tail -n +7 | while read f; do rm -f "$f"; done

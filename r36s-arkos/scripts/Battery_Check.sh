#!/bin/bash
# Battery_Check.sh — 按电压估算电量（本机 rk817 库仑计未校准，capacity 不可信）
# 用法：bash /roms/tools/Battery_Check.sh       单次
#       bash /roms/tools/Battery_Check.sh -w    持续刷新（Ctrl+C 退出）

V_MIN=3300000   # 3.30V 视为 0%
V_MAX=4200000   # 4.20V 视为 100%
BAT=/sys/class/power_supply/battery

rd(){ cat "$BAT/$1" 2>/dev/null || echo 0; }

show(){
  v=$(rd voltage_now); c=$(rd capacity); s=$(rd status); i=$(rd current_now)
  awk -v v="$v" -v c="$c" -v s="$s" -v i="$i" -v vmin="$V_MIN" -v vmax="$V_MAX" 'BEGIN{
    pct=int((v-vmin)*100/(vmax-vmin));
    if(pct<0)pct=0; if(pct>100)pct=100;
    printf "电压 %.2fV  |  电压估算 %3d%%  |  内核报告 %3s%%  |  %-11s |  电流 %.2fA\n", v/1e6, pct, c, s, i/1e6;
  }'
  # 低电阈值提示（电量真到 10% 以下会提醒，别再被内核的 0 骗）
  if [ "$(awk -v v="$v" -v vmin="$V_MIN" -v vmax="$V_MAX" 'BEGIN{printf "%d",(v-vmin)*100/(vmax-vmin)}')" -lt 10 ] 2>/dev/null; then
    echo "  ⚠ 电压已接近下限，建议充电"
  fi
}

banner(){
  echo "== 电池实况 $(date '+%H:%M:%S') =="
  echo "  （本机库仑计未校准：capacity 恒 0，仅电压可信；估算为线性近似，中段 ±10%）"
}

if [ "$1" = "-w" ]; then
  while true; do clear; banner; show; sleep 5; done
else
  banner; show
  if [ -t 0 ] && [ "$1" != "-q" ]; then echo; read -n1 -r -p "按任意键返回..." _; fi
fi

#!/bin/bash
set -u

BASE="/Volumes/mac/TARGET-20261126/FireHD8-8th"
LOGDIR="$BASE/logs"
mkdir -p "$LOGDIR"
LOG="$LOGDIR/bootrom-$(date +%Y%m%d-%H%M%S).log"

cd "$BASE/tools/amonet-full/amonet" || {
  echo "无法进入 amonet 目录：$BASE/tools/amonet-full/amonet"
  exit 1
}

export PATH="$BASE/tools/mac-check/venv/bin:$PATH"
export PYTHONUNBUFFERED=1

echo "[$(date '+%F %T')] bootrom-step 启动，日志：$LOG"
echo "现在请：拔掉 USB -> 关机 -> 保持 CLK 短接 -> 插入 USB。"
echo "看到 “Remove the short and press Enter” 后，松开短接并在本窗口按回车。"
echo

./bootrom-step.sh 2>&1 | tee "$LOG"
STATUS=${PIPESTATUS[0]}

echo
echo "[$(date '+%F %T')] bootrom-step 退出码：$STATUS"
read -r -p "按回车关闭窗口..."

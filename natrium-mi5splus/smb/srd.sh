#!/system/bin/sh
# natrium 定时录音守护：每天 08:00-17:00 用系统 SoundRecorder 自动录音
# 用法: srd.sh          启动守护（已在跑则退出）
#       srd.sh test     跑一次 启录->10秒->停录 完整周期，用于验证
# 挂载点: /system/bin/qdss.agent.sh 开机钩子 nohup 拉起
PATH=/system/bin:/system/xbin:/sbin:/vendor/bin
PIDF=/data/local/tmp/srd.pid
LOG=/data/local/tmp/srd.log
D=/data/local/tmp/srd.xml
SEG=${SRD_SEG:-600}          # 每段时长(秒)，默认600=10分钟，可用SRD_SEG覆盖
DIR=/sdcard/Recordings       # 分段归档目录
APP=com.android.soundrecorder/.SoundRecorder
RID=com.android.soundrecorder:id

log(){ echo "$(date '+%F %T') $*" >> $LOG; }
uidump(){ uiautomator dump $D >/dev/null 2>&1; }
has(){ uidump; grep -q "resource-id=\"[^\"]*/$1\"" $D; }
timer(){ uidump; grep -o 'text="[0-9:]*"[^>]*resource-id="[^"]*/timerView"' $D | head -1 | sed 's/text="//; s/".*//'; }
is_rec(){ t=$(timer); [ -n "$t" ] && [ "$t" != "00:00" ]; }

tapid(){
  uidump
  line=$(grep -o "resource-id=\"[^\"]*/$1\"[^>]*bounds=\"\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]\"" $D | head -1)
  [ -z "$line" ] && return 1
  bb=$(echo "$line" | sed 's/.*bounds="//; s/"$//')
  nums=$(echo "$bb" | sed 's/]\[/,/g' | tr -cd '0-9,')
  x1=${nums%%,*}; nums=${nums#*,}
  y1=${nums%%,*}; nums=${nums#*,}
  x2=${nums%%,*}; y2=${nums#*,}
  input tap $(( (x1+x2)/2 )) $(( (y1+y2)/2 ))
}

wake(){ input keyevent KEYCODE_WAKEUP; sleep 1; wm dismiss-keyguard; }
appfg(){ am start -n $APP >/dev/null 2>&1; sleep 2; }

saveleft(){ # 上次录音停在"完成/放弃"界面则先保存
  if has acceptButton; then tapid acceptButton; sleep 1; log "保存遗留录音"; fi
}

grant(){ # 运行时权限弹窗（麦克风/存储）自动点允许
  i=0
  while has permission_allow_button && [ $i -lt 3 ]; do
    tapid permission_allow_button; sleep 1; i=$((i+1))
    log "自动授予权限 #$i"
  done
}

start_rec(){
  wake; appfg; grant
  saveleft
  if is_rec; then log "已在录音"; SEGSTART=$(date +%s); return 0; fi
  input keyevent 13           # 工程版AAC编码键（每次启动app需重按）
  if has recordButton; then
    tapid recordButton; sleep 3
    if is_rec; then log "录音开始"; SEGSTART=$(date +%s); return 0; fi
  fi
  log "启动录音失败"
  return 1
}

stop_rec(){
  wake; appfg; grant
  if is_rec; then tapid stopButton; sleep 2; fi
  if has acceptButton; then tapid acceptButton; sleep 1; log "录音停止并保存"
  elif is_rec; then log "停止失败(仍在录音)"
  else log "停止:当前无录音"; fi
}

archive(){
  mkdir -p "$DIR"
  for f in /sdcard/recording*; do
    [ -f "$f" ] || continue
    mv "$f" "$DIR/$(date +%Y%m%d_%H%M%S).${f##*.}" && log "归档 ${f##*/} -> $DIR"
  done
}

inwin(){ h=$(date +%H); h=${h#0}; [ -z "$h" ] && h=0; [ "$h" -ge 8 ] && [ "$h" -lt 17 ]; }

case "$1" in
  test) start_rec; sleep 10; stop_rec; exit 0;;
esac

# ---- 守护 ----
if [ -f $PIDF ]; then
  old=$(cat $PIDF)
  if [ -n "$old" ] && [ -d /proc/$old ] && grep -q srd.sh /proc/$old/cmdline 2>/dev/null; then exit 0; fi
fi
echo $$ > $PIDF
trap 'rm -f $PIDF' EXIT
log "守护启动 pid=$$"
REC=0
# 启动时若不在窗口但发现有录音在跑（守护曾中途重启），兜底停掉
if ! inwin; then
  if is_rec; then stop_rec; archive; fi
  input keyevent KEYCODE_SLEEP
fi
while true; do
  if inwin; then
    if [ $REC -eq 0 ]; then
      if start_rec; then REC=1; SEGSTART=$(date +%s); fi
    else
      if ! is_rec; then
        log "检测到录音丢失，立即重启"
        start_rec && SEGSTART=$(date +%s)
      fi
      now=$(date +%s)
      if is_rec && [ $((now - SEGSTART)) -ge $SEG ]; then
        log "到 $SEG 秒，切下一段"
        stop_rec; archive
        if start_rec; then SEGSTART=$(date +%s); else REC=0; fi
      fi
    fi
  else
    if [ $REC -eq 1 ]; then stop_rec; archive; REC=0; input keyevent KEYCODE_SLEEP; fi
  fi
  sleep 30
done

#=============================================================================
# Copyright (c) 2014-2015 Qualcomm Technologies, Inc.  All Rights Reserved.
# Qualcomm Technologies Proprietary and Confidential.
#=============================================================================

# --- natrium samba autostart hook ---
# 由 cs-early-boot 服务（init.qcom.rc, class core, root, oneshot）开机早期触发；
# start.sh 内部已等待 wlan0 拿到 IP，后台启动不阻塞开机流程。
nohup /system/bin/sh /data/local/tmp/samba/start.sh >/data/local/tmp/samba/boot.log 2>&1 &
# --- end samba autostart ---
# --- natrium recorder daemon autostart hook ---
# 定时录音守护（每天08:00-17:00自动录，脚本自身按时间窗起停）
nohup /system/bin/sh /data/local/tmp/srd.sh >/dev/null 2>&1 &
# --- end recorder autostart ---

HERE=/persist/coresight
ENABLE_FILE=$HERE/enable

# check if qdss agent is enabled
if [ ! -f $ENABLE_FILE ]
then
    ENABLE=1
else
    ENABLE=`cat $ENABLE_FILE`
fi

if [ $ENABLE -ne 1 ]
then
    exit
fi

QDSS_AGENT_COMPLETED=`getprop ro.dbg.coresight.cfg_file`

# Choose config file based upon given event name
CONFIG_FILE=$HERE/coresight.config.on.boot.txt
LOG_FILE=$HERE/qdss.log

# Prevent running qdss agent multiple times.
if [ ! -z $QDSS_AGENT_COMPLETED ]
then
    exit
fi

# Check if running during early-boot.
if [ $1 == "early-boot" ]
then
    if [ -f $CONFIG_FILE ]
    then
        # Delay execution of user config script till boot completed.
        exit
    fi
    CONFIG_FILE=$2
fi

if [ -f $CONFIG_FILE ]
then
    if [ -f $LOG_FILE ]
    then
            mv $LOG_FILE  $LOG_FILE.old
    fi
    # If the file exists... execute the agent
    echo "START: $CONFIG_FILE" > $LOG_FILE
    chmod 0664 $LOG_FILE
    /system/bin/sh $HERE/qdss.config.sh $CONFIG_FILE  >> $LOG_FILE 2>&1
    echo "QDSS Is Configured" > /dev/coresight-stm
    setprop ro.dbg.coresight.cfg_file $CONFIG_FILE
fi

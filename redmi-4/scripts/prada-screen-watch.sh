#!/bin/sh
# prada: 守护 phosh 的 ScreenSaver 接口；每次接口从无到有(开机或 phoc 重启)，
# 做一次 灭->亮 循环，清掉首次 modeset 的挂起提交，让锁屏直接可见。
B="unix:path=/run/user/10000/bus"
DPMS=/sys/class/drm/card0-DSI-1/dpms
run() { sudo -u momoi env DBUS_SESSION_BUS_ADDRESS="$B" gdbus call --session \
        --dest org.gnome.ScreenSaver --object-path /org/gnome/ScreenSaver "$@" >/dev/null 2>&1; }

state=down
while true; do
  if run --method org.gnome.ScreenSaver.GetActive; then
    if [ "$state" = down ]; then
      state=up
      logger -t prada-wake "iface up (dpms=$(cat $DPMS 2>/dev/null)) -> cycle"
      sleep 6
      n=0
      while [ $n -lt 3 ]; do
        n=$((n+1))
        run --method org.gnome.ScreenSaver.SetActive true
        sleep 2
        d1=$(cat $DPMS 2>/dev/null)
        run --method org.gnome.ScreenSaver.SetActive false
        sleep 2
        d2=$(cat $DPMS 2>/dev/null)
        logger -t prada-wake "cycle#$n off=$d1 on=$d2"
        if [ "$d1" = "Off" ] && [ "$d2" = "On" ]; then break; fi
        if [ "$d1" = "On" ]; then
          logger -t prada-wake "cycle#$n did not take effect, retry"
          sleep 3
        fi
        sleep 2
      done
      logger -t prada-wake "cycle-done dpms=$(cat $DPMS 2>/dev/null)"
    fi
  else
    if [ "$state" = up ]; then logger -t prada-wake "iface down"; fi
    state=down
  fi
  sleep 5
done

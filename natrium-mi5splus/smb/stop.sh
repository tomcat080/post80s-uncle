#!/system/bin/sh
# 停止 natrium 上的 Samba（notifyd/cleanupd 是 smbd 子进程，随父退出）
pkill -f 'bin/smbd'
pkill -f 'bin/nmbd'

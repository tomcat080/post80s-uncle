#!/system/bin/sh
# 启动 natrium 上的用户态 Samba（smbd + nmbd）
P=/data/local/tmp/samba
. "$P/env.sh"
CONF="$P/usr/etc/samba/smb.conf"

# samba-dcerpcd 的 pidfile 路径 = piddir + progname全路径 + .pid，
# bionic 下 getprogname() 返回全路径，中间目录必须预建，否则 dcerpcd
# 启动即退（rpc_host_pidfile_create failed: No such file or directory），
# 导致 IPC$/srvsvc 管道 Broken pipe、共享枚举失败。
mkdir -p "$P/usr/var/run/samba/data/data/com.termux/files/usr/libexec/samba"

# 等待 wlan0 拿到 IPv4 地址（最多 30 秒）
i=0
while [ "$i" -lt 30 ]; do
  if ip addr show wlan0 2>/dev/null | grep -q 'inet '; then break; fi
  sleep 1; i=$((i+1))
done

# 清掉残留进程（pkill -f 按二进制路径匹配，避免误杀本脚本）
pkill -f 'bin/smbd'
pkill -f 'bin/nmbd'
sleep 1

"$P/usr/bin/nmbd" -D -s "$CONF"
"$P/usr/bin/smbd" -D -s "$CONF"

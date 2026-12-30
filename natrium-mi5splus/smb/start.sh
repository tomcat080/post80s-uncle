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

# WiFi ADB(5555) 防火墙：仅放行 Mac(172.16.14.227)，其余同网段一律丢弃。
# 先追加 DROP 再把 ACCEPT 插到最顶，保证顺序正确；-C 幂等防重复。
iptables -C INPUT -p tcp --dport 5555 -j DROP 2>/dev/null || iptables -A INPUT -p tcp --dport 5555 -j DROP
iptables -C INPUT -p tcp --dport 5555 -s 172.16.14.227 -j ACCEPT 2>/dev/null || iptables -I INPUT 1 -p tcp --dport 5555 -s 172.16.14.227 -j ACCEPT

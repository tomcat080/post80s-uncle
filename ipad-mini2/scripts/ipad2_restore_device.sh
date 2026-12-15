#!/bin/bash
# ============================================================
# iPad mini 2 (iOS 12.5.8) 设备端一键恢复 —— 无需电脑
# ------------------------------------------------------------
# 场景：没电关机 / 重启后三件套回滚（黑屏、Setup 复活）。
# 只要能 SSH 进设备（USB iproxy 或 WiFi 22），本机跑：
#     bash /var/mobile/restore.sh
# 全部命令只用设备自带工具（/binpack/*），不依赖 Mac。
#
# 注意：WiFi dropbear(22) 是无 launchd 保护的独立进程，
#       可能被系统内存回收杀掉；若 22 连不上，
#       插 USB 跑一次本脚本即可重新拉起。
# ============================================================
NC=/binpack/bin
NU=/binpack/usr/bin
SB=/System/Library/CoreServices/SpringBoard.app/SpringBoard
PB=/var/mobile/Library/Preferences/com.apple.purplebuddy.plist
PASS=0; FAIL=0
ok(){ echo "  [OK] $1"; PASS=$((PASS+1)); }
bad(){ echo "  [!!] $1"; FAIL=$((FAIL+1)); }

echo ">>> [1/5] SpringBoard 补丁 (0x37b2a0 -> 16 00 00 14)"
printf '\x16\x00\x00\x14' | $NC/dd of=$SB bs=1 seek=3650208 conv=notrunc 2>/dev/null
if $NU/hexdump -C -s 3650208 -n 4 $SB 2>/dev/null | $NU/grep -q "16 00 00 14"; then ok "补丁就位"; else bad "补丁校验失败"; fi

echo ">>> [2/5] ForceNoBuddy plist"
$NC/killall -9 cfprefsd 2>/dev/null
cat > "$PB" << 'PBEOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>ForceNoBuddy</key>
	<true/>
	<key>GuessedCountry</key>
	<string>CN</string>
	<key>SetupDone</key>
	<true/>
	<key>SetupFinishedAllSteps</key>
	<true/>
	<key>UserChoseLanguage</key>
	<true/>
	<key>UserChoseLocale</key>
	<true/>
	<key>setupMigratorVersion</key>
	<integer>9</integer>
</dict>
</plist>
PBEOF
if $NU/grep -q ForceNoBuddy "$PB" 2>/dev/null; then ok "plist 已写入"; else bad "plist 写入失败"; fi

echo ">>> [3/5] 删除复活的 Setup.app"
if [ -d /Applications/Setup.app ]; then
  rm -rf /Applications/Setup.app
  [ -d /Applications/Setup.app ] && bad "Setup.app 删除失败" || ok "Setup.app 已删除"
else
  ok "Setup.app 本就不存在"
fi

echo ">>> [4/5] 清缓存 + respring (防黑屏)"
rm -rf /var/mobile/Library/Caches/com.apple.springboard/Cache.db* \
       /var/mobile/Library/Caches/com.apple.springboard/com.apple.metal \
       /var/mobile/Library/Caches/com.apple.springboard/com.apple.opengl \
       /var/mobile/Library/Caches/com.apple.springboard/fsCachedData 2>/dev/null
$NC/killall -9 SpringBoard 2>/dev/null
echo "  等待 SpringBoard 拉起 (12 秒)..."
sleep 12
if $NC/launchctl list 2>/dev/null | $NU/grep -q SpringBoard; then ok "SpringBoard 已重启"; else bad "SpringBoard 未起来"; fi

echo ">>> [5/5] WiFi dropbear (0.0.0.0:22)"
# 用 bash /dev/tcp 探测端口（实测可用）；busybox ps 对 dropbear 输出不稳，设备也没有 awk/nc
probe22() { timeout 2 bash -c 'exec 3<>/dev/tcp/127.0.0.1/22' 2>/dev/null; }
if probe22; then
  ok "22 端口在监听"
else
  nohup /binpack/usr/sbin/dropbear -p 22 -S /binpack/bin/bash -r /private/var/dropbear_rsa_host_key >/dev/null 2>&1 &
  sleep 2
  if probe22; then ok "dropbear 22 已启动"; else bad "dropbear 22 启动失败(可插 USB 重跑本脚本)"; fi
fi

echo ""
echo "=========================================="
echo " 恢复完成: $PASS 通过 / $FAIL 失败"
echo " WiFi SSH: ssh -p 22 root@<iPad的IP>  (密码 alpine)"
echo " IP 查询: /sbin/ifconfig en0 | grep 'inet '"
echo "=========================================="
[ "$FAIL" -eq 0 ]

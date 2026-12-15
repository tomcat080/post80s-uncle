#!/bin/bash
# ============================================================
# iPad mini 2 (iPad4,4 / iOS 12.5.8 Unactivated) 重启后一键恢复
# ------------------------------------------------------------
# 完整关机重启会回滚三件套（Setup.app 复活 / SpringBoard 补丁还原 /
# ForceNoBuddy 消失），本脚本一次跑完全部修复 + WiFi SSH：
#   1) iproxy USB 通道（4444 -> 44）
#   2) SpringBoard 补丁：偏移 0x37b2a0  cbz w22 -> b
#   3) purplebuddy plist：ForceNoBuddy/SetupDone 等
#   4) 删除复活的 Setup.app
#   5) 清 SpringBoard 缓存 + respring（防黑屏）
#   6) 起 WiFi dropbear（监听 0.0.0.0:22，绕过只读 binpack plist）
#   7) 终验并打印状态表
#
# 用法:   bash ipad2_restore.sh
# 前提:   USB 已连（C-to-C 或扩展坞 USB-A 转 C），Legacy-iOS-Kit 已装
# 作者:   2026-12-15 折腾实战固化（所有命令均已在本机验证跑通）
# ============================================================
set -u
export PATH="$HOME/Legacy-iOS-Kit/bin/macos:$PATH"

SSH_CMD=(sshpass -p alpine ssh -p 4444 -o StrictHostKeyChecking=no -o ConnectTimeout=8 root@127.0.0.1)
NC=/binpack/bin
NU=/binpack/usr/bin
SB=/System/Library/CoreServices/SpringBoard.app/SpringBoard
PB=/var/mobile/Library/Preferences/com.apple.purplebuddy.plist
PASS=0; FAIL=0

step() { echo ""; echo ">>> $1"; }
ok()   { echo "  [OK] $1"; PASS=$((PASS+1)); }
bad()  { echo "  [!!] $1"; FAIL=$((FAIL+1)); }
run()  { "${SSH_CMD[@]}" "$1" 2>&1 | grep -v "^Warning: Permanently added"; }

step "[1/7] iproxy USB 通道"
if pgrep -f "iproxy 4444" >/dev/null 2>&1; then
  ok "iproxy 已在运行"
else
  nohup ~/Legacy-iOS-Kit/bin/macos/iproxy 4444 44 >/tmp/iproxy.log 2>&1 &
  sleep 2
  pgrep -f "iproxy 4444" >/dev/null 2>&1 && ok "iproxy 已启动" || bad "iproxy 启动失败(查 /tmp/iproxy.log)"
fi
if run 'echo CONN_OK' | grep -q CONN_OK; then ok "SSH 连通"; else bad "SSH 不通，检查 USB 连接"; echo "中止"; exit 1; fi

step "[2/7] SpringBoard 补丁 (offset 3650208 → 16 00 00 14)"
run "printf '\\x16\\x00\\x00\\x14' | $NC/dd of=$SB bs=1 seek=3650208 conv=notrunc 2>/dev/null"
if run "$NU/hexdump -C -s 3650208 -n 4 $SB" | grep -q "16 00 00 14"; then
  ok "补丁已就位"
else
  bad "补丁写入后校验失败"
fi

step "[3/7] ForceNoBuddy plist"
run "killall -9 cfprefsd 2>/dev/null; true" >/dev/null
"${SSH_CMD[@]}" "cat > $PB" 2>/dev/null << 'PBEOF'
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
if run "$NU/grep -c ForceNoBuddy $PB" | grep -q "1"; then ok "plist 已写入(ForceNoBuddy 在)"; else bad "plist 写入失败"; fi

step "[4/7] 删除复活的 Setup.app"
if run "ls -d /Applications/Setup.app 2>/dev/null" | grep -q Setup.app; then
  run "rm -rf /Applications/Setup.app" >/dev/null
  run "ls -d /Applications/Setup.app 2>/dev/null" | grep -q Setup.app && bad "Setup.app 删除失败" || ok "Setup.app 已删除"
else
  ok "Setup.app 本就不存在"
fi

step "[5/7] 清缓存 + respring (防黑屏)"
run "rm -rf /var/mobile/Library/Caches/com.apple.springboard/Cache.db* /var/mobile/Library/Caches/com.apple.springboard/com.apple.metal /var/mobile/Library/Caches/com.apple.springboard/com.apple.opengl /var/mobile/Library/Caches/com.apple.springboard/fsCachedData" >/dev/null
run "/usr/bin/killall -9 SpringBoard" >/dev/null
echo "  等待 SpringBoard 拉起 (约 12 秒)..."
sleep 12
if run "$NC/launchctl list | $NU/grep SpringBoard" | grep -q SpringBoard; then ok "SpringBoard 已重启"; else bad "SpringBoard 未起来"; fi

step "[6/7] WiFi dropbear (0.0.0.0:22)"
# 以 Mac 侧 nc 实测设备 IP:22 为准（进程检测 ps 输出格式不稳，仅作参考）
wifi_probe() {
  local ip
  ip=$(run "/binpack/sbin/ifconfig en0 2>/dev/null" | grep "inet " | head -1 | awk '{print $2}')
  [ -n "${ip:-}" ] && nc -z -G 3 "$ip" 22 2>/dev/null && echo "$ip"
}
DEV_IP=$(wifi_probe || true)
if [ -n "${DEV_IP:-}" ]; then
  ok "WiFi SSH 实测通: ssh -p 22 root@$DEV_IP"
else
  run "nohup /binpack/usr/sbin/dropbear -p 22 -S /binpack/bin/bash -r /private/var/dropbear_rsa_host_key >/dev/null 2>&1 &" >/dev/null
  sleep 2
  DEV_IP=$(wifi_probe || true)
  if [ -n "${DEV_IP:-}" ]; then
    ok "dropbear 22 已启动, WiFi SSH 实测通: ssh -p 22 root@$DEV_IP"
  else
    bad "WiFi 22 端口实测不通 (检查 iPad 与 Mac 是否同一 WiFi / WiFi 是否连上)"
  fi
fi

step "[7/7] 终验"
run "$NU/hexdump -C -s 3650208 -n 4 $SB" | grep -q "16 00 00 14" && ok "SpringBoard 补丁" || bad "SpringBoard 补丁"
run "$NU/grep -c ForceNoBuddy $PB" | grep -q "1" && ok "ForceNoBuddy plist" || bad "ForceNoBuddy plist"
run "ls -d /Applications/Setup.app 2>/dev/null" | grep -q Setup.app && bad "Setup.app 仍存在" || ok "Setup.app 不存在"
run "$NU/grep -c Delta /var/mobile/Library/SpringBoard/IconState.plist 2>/dev/null || echo 0" >/dev/null
run "/usr/bin/uicache -l 2>/dev/null | $NU/grep -c Delta" | grep -qE "^[1-9]" && ok "Delta 图标注册" || echo "  [--] Delta 图标未注册(不影响桌面)"

echo ""
echo "=========================================="
echo " 完成: $PASS 项通过 / $FAIL 项失败"
echo " WiFi SSH: ssh -p 22 root@<iPad的IP>  (密码 alpine)"
echo " IP 查询: 设备端 /binpack/sbin/ifconfig | grep 'inet '"
echo "=========================================="
[ "$FAIL" -eq 0 ]

#!/usr/bin/env python3
"""WinRM 远程命令最小客户端：python3 winrm_run.py "whoami; hostname"

默认连 172.16.12.21:5985，账号 woa。参数可覆盖：
  python3 winrm_run.py "<ps命令>" [host] [user] [password]
"""
import os
import re
import sys
import winrm

cmd = sys.argv[1] if len(sys.argv) > 1 else "$env:COMPUTERNAME; whoami"
host = sys.argv[2] if len(sys.argv) > 2 else "172.16.12.21"
user = sys.argv[3] if len(sys.argv) > 3 else "woa"
password = sys.argv[4] if len(sys.argv) > 4 else os.environ.get("WINRM_PASSWORD")
if not password:
    sys.exit("缺少密码：请设 WINRM_PASSWORD 环境变量，或作为第 4 个参数传入")

s = winrm.Session(f"http://{host}:5985/wsman", auth=(user, password), transport="basic")
s.protocol.read_timeout = 90
try:
    r = s.run_ps("$ProgressPreference='SilentlyContinue'; " + cmd)
    out = re.sub(r"<Objs.*?</Objs>", "", r.std_out.decode("utf-8", "replace"), flags=re.S).strip()
    print("STATUS", r.status_code)
    print(out[:6000])
    if r.std_err:
        print("ERR:", r.std_err.decode("utf-8", "replace").strip()[:1000])
except Exception as e:
    print("FAIL:", type(e).__name__, str(e)[:300])
    print("提示：端口通但 open_shell 超时是 WoA WinRM 老毛病，等十几分钟自愈；别死磕。")

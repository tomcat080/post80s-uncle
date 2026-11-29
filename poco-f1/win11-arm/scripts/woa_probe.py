#!/usr/bin/env python3
"""POCO F1 Win11 ARM 只读体检脚本（通过 WinRM）。

用法：
  python3 woa_probe.py [host] [user] [password]
默认参数取自 2026-11-29 病历；只读，不修改目标系统。
依赖：pip install pywinrm
"""
import os
import re
import sys
import winrm

HOST = sys.argv[1] if len(sys.argv) > 1 else "172.16.12.21"
USER = sys.argv[2] if len(sys.argv) > 2 else "woa"
PASS = sys.argv[3] if len(sys.argv) > 3 else os.environ.get("WINRM_PASSWORD")

if not PASS:
    sys.exit("缺少密码：请设 WINRM_PASSWORD 环境变量，或作为第 3 个参数传入")


def strip_clixml(text: str) -> str:
    return re.sub(r"<Objs.*?</Objs>", "", text, flags=re.S).strip()


def main():
    s = winrm.Session(f"http://{HOST}:5985/wsman", auth=(USER, PASS), transport="basic")
    s.protocol.read_timeout = 120
    checks = {
        "SYSTEM": r"""
$o = Get-CimInstance Win32_OperatingSystem
"CAPTION=" + $o.Caption
"BUILD=" + $o.BuildNumber + " ARCH=" + $o.OSArchitecture
"BOOT=" + $o.LastBootUpTime.ToString("yyyy-MM-dd HH:mm:ss")
"COMPUTER=" + $env:COMPUTERNAME
""",
        "MEMORY": r"""
$o = Get-CimInstance Win32_OperatingSystem
"TOTAL_GB=" + [math]::Round($o.TotalVisibleMemorySize/1MB,2)
"FREE_GB=" + [math]::Round($o.FreePhysicalMemory/1MB,2)
Get-CimInstance Win32_PageFileUsage | ForEach-Object { "PAGEFILE_MB=" + $_.CurrentUsage }
""",
        "DISK": r"""
Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" | ForEach-Object {
  "C_TOTAL_GB=" + [math]::Round($_.Size/1GB,2)
  "C_FREE_GB=" + [math]::Round($_.FreeSpace/1GB,2)
}
""",
        "DRIVERS": r"""
$b = Get-PnpDevice | Where-Object { $_.Status -ne 'OK' -and $_.Status -ne 'Unknown' }
"PROBLEM_COUNT=" + @($b).Count
$b | Select-Object Status,FriendlyName | Format-Table -AutoSize | Out-String
""",
        "TOUCH": r"""
Get-PnpDevice | Where-Object { $_.InstanceId -like '*NTTS3667*' -and $_.FriendlyName -match 'touch|Novatek' } |
  ForEach-Object { $_.Status + " / " + $_.FriendlyName }
""",
        "POWER": r"""
$g = '381b4222-f694-41f0-9685-ff5bb260df2e'
"MONITOR:"; (powercfg /q $g SUB_VIDEO VIDEOIDLE) | Where-Object {$_ -match '0x[0-9a-f]+'}
"STANDBY:"; (powercfg /q $g SUB_SLEEP STANDBYIDLE) | Where-Object {$_ -match '0x[0-9a-f]+'}
""",
    }
    for name, cmd in checks.items():
        try:
            r = s.run_ps("$ProgressPreference='SilentlyContinue'; " + cmd)
            print(f"\n===== {name} (status {r.status_code}) =====")
            print(strip_clixml(r.std_out.decode("utf-8", "replace"))[:2500])
        except Exception as e:
            print(f"\n===== {name} FAILED: {type(e).__name__}: {str(e)[:200]}")


if __name__ == "__main__":
    main()

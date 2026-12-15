#!/usr/bin/env python3
"""iPad mini 2 / iOS 12.5.8 —— SpringBoard 单指令 patch

绕过 SBLockdownManager 的 brickedDevice 判断。未激活设备会被判成“变砖”，
导致 inSetupMode=YES、反复拉起已删除的 Setup.app、SpringBoard 死循环黑屏。

原始指令（文件偏移 0x37b2a0，虚拟地址 0x10037b2a0）：
    cbz w22, 0x10037b2f8   ; 0x340002d6
    —— brickedDevice != 0 就进 Setup 模式

改为无条件跳转：
    b   0x10037b2f8        ; 0x14000016
    —— 忽略 brickedDevice，直接走“迁移检查”分支（默认 0 → 不进 Setup）

checkra1n 的 AMFI patch 直接放行，改完无需重签。

用法：
    python3 patch_springboard.py SpringBoard            # 原地 patch（先备份 .orig）
    python3 patch_springboard.py SpringBoard --check    # 只校验，不改
"""
import struct
import shutil
import sys

OFFSET = 0x37b2a0
EXPECT = 0x340002D6    # cbz w22, 0x10037b2f8
PATCHED = 0x14000016   # b  0x10037b2f8


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    path = sys.argv[1]
    check_only = "--check" in sys.argv

    with open(path, "rb") as f:
        f.seek(OFFSET)
        raw = struct.unpack("<I", f.read(4))[0]

    if raw == PATCHED:
        print(f"OK 已是 patch 状态（offset 0x{OFFSET:x} = 0x{PATCHED:08x}）")
        return
    if raw != EXPECT:
        sys.exit(
            f"FAIL offset 0x{OFFSET:x} 读到 0x{raw:08x}，期望 0x{EXPECT:08x}"
            "（SpringBoard 版本不匹配？）"
        )

    if check_only:
        print(f"OK 原始指令匹配（offset 0x{OFFSET:x} = 0x{raw:08x}），可以 patch")
        return

    shutil.copy2(path, path + ".orig")
    with open(path, "r+b") as f:
        f.seek(OFFSET)
        f.write(struct.pack("<I", PATCHED))
    print(f"PATCHED 0x{raw:08x} -> 0x{PATCHED:08x}，原文件备份为 {path}.orig")


if __name__ == "__main__":
    main()

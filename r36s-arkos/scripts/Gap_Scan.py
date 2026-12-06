#!/usr/bin/env python3
# 真实计数（按 es_systems.cfg 的扩展名），排除菜单占位文件；同时判 BIOS
import os, sys, xml.etree.ElementTree as ET

CFG = "/etc/emulationstation/es_systems.cfg"
BIOS = "/roms/bios"
SKIP_NAMES = {"menu.scummvm", "Scan_for_new_games.scummvm"}

BIOS_MAP = {
    "psx": ["scph5501.bin", "scph1001.bin"],
    "psp": [],
    "segacd": ["bios_CD_U.bin", "bios_CD_E.bin", "bios_CD_J.bin"],
    "saturn": ["saturn_bios.bin"],
    "dreamcast": ["dc/dc_boot.bin", "dc/flash.bin"],
    "naomi": ["dc/naomi.zip", "dc/awbios.zip"],
    "pcenginecd": ["syscard3.pce"],
    "turbografxcd": ["syscard3.pce"],
    "pcfx": ["pcfx.rom"],
    "neogeo": ["neogeo.zip"],
    "neogeocd": ["neogeo.zip"],
    "msx": ["MSX.ROM", "MSX2.ROM"],
    "msx2": ["MSX2.ROM", "MSX2EXT.ROM"],
    "pc98": ["np2"],
    "x68000": ["keropi"],
    "x1": ["xmil"],
    "amiga": ["kick13.rom", "kick31.rom"],
    "amigacd32": ["kick13.rom", "kick31.rom"],
    "atari800": ["ATARIOSA.ROM", "ATARIXL.ROM"],
    "atarilynx": ["lynxboot.img"],
    "gba": ["gba_bios.bin"],
    "intellivision": ["exec.bin", "grom.bin"],
    "coleco": ["coleco.rom", "colecovision.rom"],
    "3do": ["panafz1.bin", "panafz10.bin"],
    "pccengine": ["syscard3.pce"],
    "arcade": ["neogeo.zip"],
    "cps1": ["neogeo.zip"],
    "cps2": ["neogeo.zip"],
    "cps3": ["neogeo.zip"],
    "fbneo": ["neogeo.zip"],
    "mame2003": ["neogeo.zip"],
    "mame2010": ["neogeo.zip"],
    "macintosh": ["MacII.rom"],
    "vmac": ["MacII.rom"],
    "pico": ["bios_MD.bin"],
    "megadrive": ["bios_MD.bin"],
    "genesis": ["bios_MD.bin"],
    "mastersystem": [],
    "zxspectrum": [],
    "msdos": [],
}

def count_roms(path, exts):
    n = 0
    for root, dirs, files in os.walk(path):
        depth = root[len(path):].count(os.sep)
        if depth >= 3:
            dirs[:] = []
        for f in files:
            if f in SKIP_NAMES or f.startswith("."):
                continue
            if exts and os.path.splitext(f)[1].lower() not in exts:
                continue
            n += 1
    return n

def main():
    import re
    raw = open(CFG, encoding="utf-8", errors="replace").read()
    raw = re.sub(r"&(?!(amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);)", "&amp;", raw)
    tree = ET.fromstring(raw)
    tree = ET.ElementTree(tree)
    rows = []
    for sysn in tree.getroot().iter("system"):
        name = (sysn.findtext("name") or "").strip()
        path = (sysn.findtext("path") or "").strip()
        exts = set()
        for e in sysn.findall("extension"):
            if e.text:
                for x in e.text.split():
                    x = x.strip().lower()
                    if x.startswith("."):
                        exts.add(x)
        if not exts:
            exts = {".zip", ".7z", ".iso", ".cue", ".chd", ".rom", ".bin"}
        c = count_roms(path, exts) if os.path.isdir(path) else 0
        need = BIOS_MAP.get(name, [])
        if need:
            ok = all(os.path.exists(os.path.join(BIOS, b)) for b in need)
            st = "BIOS-OK" if ok else "BIOS-MISS:" + ",".join(b for b in need if not os.path.exists(os.path.join(BIOS, b)))
        else:
            st = "-"
        rows.append((name, c, st))
    with open("/tmp/gap2.txt", "w") as w:
        for r in rows:
            w.write("%s|%d|%s\n" % r)
    ready = [r for r in rows if r[1] > 0]
    empty = [r for r in rows if r[1] == 0]
    print("total=%d ready=%d empty=%d" % (len(rows), len(ready), len(empty)))
    for r in ready:
        print("有内容 %-14s %4d  %s" % r)

main()

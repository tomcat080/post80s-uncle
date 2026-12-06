#!/bin/bash
# Test_Readiness.sh — ArkOS4Clone 测试就绪自检
# 用法： bash /roms/tools/Test_Readiness.sh
# 输出同时存到 /roms/tools/Test_Report.txt

R=/roms
OUT="$R/tools/Test_Report.txt"
exec > >(tee "$OUT") 2>&1

count_roms(){
  local d="$R/$1"
  [ -d "$d" ] || { echo 0; return; }
  find "$d" -maxdepth 2 -type f \( \
    -iname '*.zip' -o -iname '*.7z' -o -iname '*.iso' -o -iname '*.chd' -o -iname '*.cue' \
    -o -iname '*.bin' -o -iname '*.sfc' -o -iname '*.smc' -o -iname '*.nes' -o -iname '*.fds' \
    -o -iname '*.gba' -o -iname '*.gb' -o -iname '*.gbc' -o -iname '*.md' -o -iname '*.gen' \
    -o -iname '*.sms' -o -iname '*.gg' -o -iname '*.32x' -o -iname '*.n64' -o -iname '*.z64' \
    -o -iname '*.nds' -o -iname '*.cso' -o -iname '*.pbp' -o -iname '*.pce' -o -iname '*.gdi' \
    -o -iname '*.cdi' -o -iname '*.wad' -o -iname '*.pak' -o -iname '*.solarus' -o -iname '*.p8' \
    -o -iname '*.p8.png' -o -iname '*.jar' -o -iname '*.st' -o -iname '*.dsk' -o -iname '*.adf' \
    -o -iname '*.atr' -o -iname '*.a26' -o -iname '*.a52' -o -iname '*.a78' -o -iname '*.vec' \
    -o -iname '*.ngp' -o -iname '*.ngc' -o -iname '*.ws' -o -iname '*.wsc' -o -iname '*.vb' \
    -o -iname '*.min' -o -iname '*.tic' -o -iname '*.uze' -o -iname '*.hex' -o -iname '*.mgw' \
    -o -iname '*.vec' -o -iname '*.col' -o -iname '*.rom' -o -iname '*.int' -o -iname '*.j64' \
    -o -iname '*.lnx' -o -iname '*.stx' -o -iname '*.msa' -o -iname '*.d64' -o -iname '*.tap' \
    -o -iname '*.cas' -o -iname '*.mx1' -o -iname '*.dx1' -o -iname '*.2hd' -o -iname '*.dim' \
    -o -iname '*.hdf' -o -iname '*.lha' -o -iname '*.cpr' -o -iname '*.szx' -o -iname '*.tap' \
    -o -iname '*.crv' -o -iname '*.sna' -o -iname '*.z80' -o -iname '*.cof' -o -iname '*.scummvm' \
    -o -iname '*.doom' -o -iname '*.vms' -o -iname '*.easyrpg' -o -iname '*.pex' -o -iname '*.pfi' \
  \) 2>/dev/null | wc -l | tr -d ' '
}

allof(){
  local IFS=','
  local f
  for f in $1; do [ -n "$f" ] && [ ! -e "$R/bios/$f" ] && return 1; done
  return 0
}

anyof(){
  local IFS='|'
  local f
  for f in $1; do [ -n "$f" ] && [ -e "$R/bios/$f" ] && return 0; done
  return 1
}

printf "=== ArkOS4Clone 就绪自检  %s ===\n" "$(date '+%F %T')"
printf "%-14s %-6s %s\n" "系统" "ROM数" "状态"
printf "%-14s %-6s %s\n" "--------------" "-----" "----------------------------"

okc=0; needb=0; needr=0
check(){
  local sys=$1 all=$2 any=$3 opt=$4
  local n st
  n=$(count_roms "$sys")
  if [ "$n" -eq 0 ]; then st="缺ROM"; needr=$((needr+1)); else st="就绪"; okc=$((okc+1)); fi
  if [ "$n" -gt 0 ] && [ -n "$all" ] && ! allof "$all"; then st="缺BIOS"; needb=$((needb+1)); fi
  if [ "$n" -gt 0 ] && [ -n "$any" ] && ! anyof "$any"; then st="缺BIOS"; needb=$((needb+1)); fi
  [ -n "$opt" ] && [ "$n" -gt 0 ] && anyof "$opt" && st="$st(BIOS可选已置)"
  printf "%-14s %-6s %s\n" "$sys" "$n" "$st"
}

# 无 BIOS 依赖
check snes "" "" ""
check nes "" "" ""
check famicom "" "" ""
check gb "" "" "gb_bios.bin"
check gbc "" "" "gbc_bios.bin"
check gba "" "" "gba_bios.bin"
check genesis "" "" "bios_MD.bin"
check megadrive "" "" "bios_MD.bin"
check mastersystem "" "" ""
check gamegear "" "" "bios.gg"
check pcengine "" "" ""
check supergrafx "" "" ""
check atari2600 "" "" ""
check atarilynx "" "" "lynxboot.img"
check arcade "" "" ""
check cps1 "" "" ""
check cps2 "" "" ""
check cps3 "" "" ""
check mame2003 "" "" ""
check mame "" "" ""
check fbneo "" "" ""
check vectrex "" "" ""
check virtualboy "" "" ""
check wonderswan "" "" ""
check wonderswancolor "" "" ""
# 有 BIOS 依赖
check neogeo "" "neogeo.zip" ""
check psx "" "scph1001.bin|scph5501.bin|scph7001.bin|scph101.bin|psxonpsp660.bin" ""
check saturn "" "saturn_bios.bin" "saturn_bios.bin"
check dreamcast "dc/dc_boot.bin,dc/dc_flash.bin" "" ""
check naomi "" "dc/naomi.zip" ""
check atomiswave "" "dc/awbios.zip" ""
check segacd "" "bios_CD_U.bin|bios_CD_E.bin|bios_CD_J.bin" ""
check pcenginecd "" "syscard3.pce" ""
check turbografxcd "" "syscard3.pce" ""
check pcfx "" "pcfx.rom" ""
check fds "" "disksys.rom" ""
check satellaview "" "BS-X.bin" ""
check sufami "" "STBIOS.bin" ""
check 3do "" "panafz1.bin|panafz10.bin|panafz1j.bin|goldstar.bin" ""
check intellivision "exec.bin,grom.bin" "" ""
check atari5200 "" "5200.rom" ""
check atari7800 "" "7800 BIOS (U).rom" ""
check atarist "" "tos.img" ""
check atari800 "ATARIOSA.ROM,ATARIBAS.ROM" "" ""
check msx "" "" ""
check pc98 "" "" ""
check colecovision "" "coleco.rom" ""
check odyssey2 "" "o2rom.bin" ""
check channelf "sl31253.bin,sl31254.bin,sl90025.bin" "" ""
check n64 "" "" ""
check nds "" "" ""
check psp "" "" ""
# 独立引擎
check scummvm "" "" ""
check doom "" "" ""
check openbor "" "" ""
check solarus "" "" ""
check pico-8 "" "" ""
check easyrpg "" "" ""
check j2me "" "" ""
check wolf "" "" ""

echo
printf "小结：可直接测 %s 个 / 缺BIOS %s 个 / 缺ROM %s 个\n" "$okc" "$needb" "$needr"
echo "BIOS 目录现状："
ls -1 "$R/bios" 2>/dev/null | sed 's/^/  /' | head -20
echo
echo "报告已写入 $OUT"

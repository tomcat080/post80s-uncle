#!/bin/bash
# Place_Assets.sh — 把 /roms/incoming 里的素材自动归位
# 规则：
#   1) 放在 /roms/incoming/<系统名>/ 里的文件 → 整体搬到 /roms/<系统名>/
#   2) 已知名字的 BIOS/固件 → 搬到 /roms/bios（或对应子目录）
#   3) 认不出来的 → 原地不动，记一条 WARN
# 用法： bash /roms/tools/Place_Assets.sh

INC=/roms/incoming
LOG=/roms/tools/Place_Assets.log
mkdir -p "$INC"
: > "$LOG"

say(){ echo "$*" | tee -a "$LOG"; }

bios_target(){
  local low="$1"
  case "$low" in
    macii.rom|macii*.rom|macplus.rom|mac2*.rom)        echo /roms/bios ;;
    scph1001.bin|scph5501.bin|scph7001.bin|scph101.bin|scph5500.bin|scph5120.bin|psxonpsp660.bin) echo /roms/bios ;;
    openbios.bin|psx-openbios.bin)                     echo /roms/bios ;;
    dc_boot.bin|dc_flash.bin|dc_bios.bin)              echo /roms/bios/dc ;;
    naomi.zip|awbios.zip|naomi2.zip|naomigd.zip)       echo /roms/bios/dc ;;
    syscard3.pce|syscard*.pce)                         echo /roms/bios ;;
    bios_cd_u.bin|bios_cd_e.bin|bios_cd_j.bin|bios_md.bin|bios_gg.bin|bios.sms) echo /roms/bios ;;
    disksys.rom|bs-x.bin|stbios.bin|pcfx.rom|tos.img)  echo /roms/bios ;;
    5200.rom|atarios*.rom|atariba*.rom|atarixl.rom)    echo /roms/bios ;;
    *7800*.rom)                         echo /roms/bios ;;
    o2rom.bin|g7400.bin|coleco.rom|exec.bin|grom.bin)  echo /roms/bios ;;
    neogeo.zip|aes.zip)                                echo /roms/bios ;;
    saturn_bios.bin|saturnbios.bin)                    echo /roms/bios ;;
    lynxboot.img|gb_bios.bin|gbc_bios.bin|gba_bios.bin|sgb_bios.bin|bios.min) echo /roms/bios ;;
    panafz1.bin|panafz10.bin|panafz1j.bin|goldstar.bin|sanyotry.bin) echo /roms/bios ;;
    sl31253.bin|sl31254.bin|sl90025.bin)               echo /roms/bios ;;
    upd7801g.s01|vircon32bios.v32|iplrom*.x1|iplrom*.dat|cgrom.dat) echo /roms/bios ;;
    ti-994a.ctg|palmos41-en-m515.rom)                  echo /roms/bios ;;
    *) echo "" ;;
  esac
}

placed=0; warned=0

# --- 1) 子目录按系统名整体搬运 ---
for d in "$INC"/*/; do
  [ -d "$d" ] || continue
  sys=$(basename "$d")
  lowsys=$(echo "$sys" | tr '[:upper:]' '[:lower:]')
  if [ -d "/roms/$lowsys" ] && [ "$lowsys" != "incoming" ]; then
    cnt=$(find "$d" -type f | wc -l | tr -d ' ')
    if [ "$cnt" -gt 0 ]; then
      cp -r "$d"/* "/roms/$lowsys"/
      say "MOVE  $sys ($cnt 个文件) → /roms/$lowsys"
      placed=$((placed+cnt))
      rm -rf "$d"
    fi
  else
    say "WARN  子目录 '$sys' 在 /roms 下没有同名系统，跳过"
    warned=$((warned+1))
  fi
done

# --- 2) 顶层 BIOS/固件按名字归位 ---
shopt -s nullglob
for f in "$INC"/*; do
  [ -f "$f" ] || continue
  base=$(basename "$f")
  low=$(echo "$base" | tr '[:upper:]' '[:lower:]')
  dst=$(bios_target "$low")
  if [ -n "$dst" ]; then
    mkdir -p "$dst"
    cp -f "$f" "$dst/$base" && rm -f "$f"
    say "MOVE  $base → $dst/"
    placed=$((placed+1))
  else
    say "WARN  认不出 '$base'：请把它放进 /roms/incoming/<系统名>/ 再跑一次"
    warned=$((warned+1))
  fi
done

# --- 3) BIOS 需要的特殊子目录先建好 ---
for p in bios/dc bios/np2 bios/xmil bios/keropi bios/same_cdi/bios bios/mame/hash bios/fbneo/samples bios/mame/artwork; do
  mkdir -p "/roms/$p"
done

say ""
say "完成：归位 $placed 个文件，待人工 $warned 个。"
say "下一步： bash /roms/tools/Test_Readiness.sh"

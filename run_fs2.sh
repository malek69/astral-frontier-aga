#!/usr/bin/env bash
LANG_TAG="${1:-pl}"
CPU_MODEL="${2:-68040}"
LANG_UPPER=$(echo "$LANG_TAG" | tr '[:lower:]' '[:upper:]')
ZIP_FILE="/home/malek69/freespace2-thea1200/releases/AstralFrontier_Solaris_AGA_${LANG_UPPER}_FSUAE.zip"
rm -rf /tmp/fs2_run
unzip -q "$ZIP_FILE" -d /tmp/fs2_run
exec fs-uae --grab_input=1 --amiga_model=A1200 --cpu="${CPU_MODEL}" --mmu=0 --fast_memory=8192 --chip_memory=2048 --jit_compiler=1 --accuracy=-1 --uae_cpu_speed=max --uae_cpu_cycle_exact=false --uae_cpu_compatible=false --uae_blitter_cycle_exact=false --video_standard=PAL --zoom=full --automatic_aspect_ratio=0 --floppy_drive_0_sounds=0 --hard_drive_0=/tmp/fs2_run

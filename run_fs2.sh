#!/usr/bin/env bash
rm -rf /tmp/fs2_run
unzip -q /home/malek69/freespace2-thea1200/releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip -d /tmp/fs2_run
exec fs-uae --grab_input=1 --amiga_model=A1200 --cpu=68040 --mmu=0 --fast_memory=8192 --chip_memory=2048 --jit_compiler=1 --video_standard=PAL --zoom=full --automatic_aspect_ratio=0 --floppy_drive_0_sounds=0 --hard_drive_0=/tmp/fs2_run

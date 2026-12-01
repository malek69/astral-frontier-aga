#!/usr/bin/env bash
rm -rf /tmp/fs2_run
unzip -q /home/malek69/freespace2-thea1200/releases/FreeSpace2_AGA_THEA1200_FSUAE.zip -d /tmp/fs2_run
exec fs-uae --amiga_model=A1200 --cpu=68040 --fast_memory=8192 --chip_memory=2048 --jit_compiler=1 --video_standard=PAL --hard_drive_0=/tmp/fs2_run

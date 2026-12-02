#!/usr/bin/env bash
set -e
ZIP="/home/malek69/freespace2-thea1200/releases/FreeSpace2_AGA_CLEANROOM_FSUAE.zip"
STAGE="/tmp/astral_frontier_dh0"
rm -rf "$STAGE"
mkdir -p "$STAGE"
unzip -q "$ZIP" -d "$STAGE"
exec fs-uae --amiga-model=A1200/020 --cpu=68060 --fast-memory=8192 --chip-memory=2048 --hard-drive-0="$STAGE" --fullscreen=0

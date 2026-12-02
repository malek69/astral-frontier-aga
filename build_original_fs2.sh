#!/usr/bin/env bash
set -e
FS2_DIR="${1:-$FS2_DATA_DIR}"
if [ -z "$FS2_DIR" ] || [ ! -d "$FS2_DIR" ]; then
  echo "Uzycie: ./build_original_fs2.sh \"/sciezka/do/Freespace 2\""
  echo "Podaj katalog zawierajacy oryginalne pliki .vp gry (Root_fs2.vp, sparky_fs2.vp, Stu_fs2.vp)."
  exit 1
fi
python3 tools/build_release.py --fs2-dir "$FS2_DIR"
echo "GOTOWE! Paczki z oryginalnymi zasobami zapisano w katalogu releases/:"
ls -lh releases/FreeSpace2_AGA_THEA1200*

#!/usr/bin/env python3
import os, subprocess, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(root)
for sc in ("tools/fs2_pof_extract.py", "tools/fs2_tbl_extract.py", "tools/fs2_dpcm_pack.py"):
    subprocess.run([sys.executable, sc], check=True)
print("GOTOWE: Zasoby wygenerowane.")

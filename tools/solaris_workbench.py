#!/usr/bin/env python3
import os, sys

WB_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "workbench")
if WB_DIR not in sys.path: sys.path.insert(0, WB_DIR)

from wb_server import run_workbench

if __name__ == "__main__":
    run_workbench(8766)

#!/usr/bin/env python3
"""patch.py IN.v32 OUT.v32 STAGE BOT SEED -- sets the dev switches in a cartridge
made by "build.sh NAME 987651 987652 987653", so a test needs no new build."""
import sys, struct, shutil, os
d = bytearray(open(sys.argv[1], "rb").read())
for mark, v in zip((987651, 987652, 987653), sys.argv[3:6]):
    m = struct.pack("<I", mark); n = 0; i = d.find(m)
    while i >= 0: d[i:i+4] = struct.pack("<I", int(v)); n += 1; i = d.find(m, i + 4)
    assert n == 1, (mark, n)
open(sys.argv[2], "wb").write(d)
for e in ("vbin.debug", "asm.sym", "vbin.vars"):
    a, b = sys.argv[1][:-3] + e, sys.argv[2][:-3] + e
    if os.path.exists(a): shutil.copy(a, b)
a, b = sys.argv[1][:-3] + "asm", sys.argv[2][:-3] + "asm"
if os.path.exists(a): shutil.copy(a, b)

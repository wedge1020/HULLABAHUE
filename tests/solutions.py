#!/usr/bin/env python3
"""solutions.py -- plays every line of all 15 puzzle boards with the C rules:
each must be quiet at the start and winnable, and the numbers must be the stored ones."""
import os, sys, subprocess
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H + "/../tools")
import boards, make_boards
make_boards.build()
q = "".join(" ".join(map(str, [len(b[1])] + [x for p in b[1] for x in p] + b[2])) + "\n" for b in boards.BOARDS)
out = subprocess.check_output([H + "/../obj/solve", "check"], input=q, text=True).splitlines(); assert len(out) == 15
for b, l in zip(boards.BOARDS, out):
    v = l.split(); assert int(v[0]) > 0 and v[3] == "1" and abs(int(v[0]) / int(v[1]) - b[4]) < 1e-4, (b, l)
    print(f"puzzle {b[0]//3+1}-5, board {b[0]%3+1}: {v[0]} of {v[1]} lines win ({b[4]*100:.2f}%), longest chain {v[2]}")

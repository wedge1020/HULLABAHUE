#!/usr/bin/env python3
"""make_boards.py [SEED] -- new puzzle boards: builds solve.c, runs it (a few minutes),
writes tools/boards.py (with a solution each, for the tests) and src/boards.lua.
make_boards.py lua -- only src/boards.lua, from tools/boards.py"""
import os, sys, subprocess
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); os.makedirs(H + "/../obj", exist_ok=True)
def build(): subprocess.check_call(["gcc", "-O3", "-march=native", "-Wall", "-o", H + "/../obj/solve", H + "/solve.c", "-lm"])
if __name__ == "__main__":
    if sys.argv[1:] != ["lua"]:
        build(); seed = (sys.argv[1:2] or ["1"])[0]
        P = [subprocess.Popen([H + "/../obj/solve", "make", seed, a, b], stdout=subprocess.PIPE, text=True) for a, b in (("0", "8"), ("8", "15"))]
        out = "".join(p.communicate()[0] for p in P); assert not any(p.returncode for p in P)
        open(H + "/boards.py", "w").write('"""Written by make_boards.py: board, falling pairs, bottom four rows, one solution (column, turn), share of winning lines, longest chain."""\nBOARDS = [\n' + out + "]\n"); print(out)
    import boards
    arr = lambda v: "{ " + ", ".join(map(str, v)) + " }"
    with open(H + "/../src/boards.lua", "w") as o:
        o.write("-- boards.lua: written by tools/make_boards.py, do not edit. Three puzzle boards an act:\n-- the pairs that fall, and the bottom four rows.\n")
        o.write("XP = {\n" + "".join("    " + arr(x for p in b[1] for x in p) + ",\n" for b in boards.BOARDS) + "}\nXB = {\n" + "".join("    " + arr(b[2]) + ",\n" for b in boards.BOARDS) + "}\n")

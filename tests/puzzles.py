#!/usr/bin/env python3
"""puzzles.py DEV.v32 [ACT..] -- plays the solver's solution of all 15 puzzle boards
through the gamepad in v32sim. The Lua rules must agree with the C rules: each stage
has to end with a gold medal (no retry)."""
import sys, os, subprocess
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H + "/../tools")
import boards
STEP = 420; bad = 0
def presses(w, t):
    """the buttons for the three boards of act w, the first pair falling from frame t"""
    ev = []
    for b in boards.BOARDS[(w-1)*3:w*3]:
        for c, rot in b[3]:
            f = t + 60
            for k in {0: "B", 1: "", 2: "A", 3: "AA"}[rot]: ev.append(f"{k}@{f}-{f+1}"); f += 12
            for _ in range(abs(c - 2)): ev.append(("RIGHT" if c > 2 else "LEFT") + f"@{f}-{f+1}"); f += 12
            ev.append(f"UP@{f}-{f+1}"); t += STEP
        t += 60
    return ev, t
if __name__ == "__main__":
    for w in [int(x) for x in sys.argv[2:]] or range(1, 6):
        ev, t = presses(w, 70); ev = ["A@30-31"] + ev + [f"A@{t+60}-{t+61}"]
        cart = H + f"/../obj/exp{w}.v32"
        subprocess.check_call([sys.executable, H + "/patch.py", sys.argv[1], cart, str(w*5), "0", "5"])
        p = subprocess.run(["v32sim","-r","-q","--turbo",f"--max-frames={t+400}","--input="+",".join(ev),"--dump=1@d_done","--dump=1@d_rank",cart], stdin=subprocess.DEVNULL, capture_output=True, text=True)
        out = p.stdout.split(); ok = out[-2:] == ["1", "3"]; bad += not ok
        print(f"puzzle {w}-5: levels done {out[-2:][0] if out else '?'}, medal {out[-1] if out else '?'}:", "ok" if ok else "FAILED " + p.stderr[-300:])
    sys.exit(bad > 0)

#!/usr/bin/env python3
"""buttons.py DEV.v32 -- a button that closes a screen must not act on the next one:
B before a level leads to level select, and START does not pause what it has just started."""
import os, subprocess, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
subprocess.run([sys.executable, "tests/patch.py", sys.argv[1], "obj/btn.v32", "0", "0", "7"], check=True, stdout=subprocess.DEVNULL)
def run(keys, var):
    o = subprocess.run(["v32sim", "-r", "-q", "--turbo", "--max-frames=260", "--input=" + keys, "--dump=1@" + var, "obj/btn.v32"], stdin=subprocess.DEVNULL, capture_output=True, text=True).stdout
    return int(o.split()[-1])
PLAY = "A@24-25,UP@50,A@60-61,A@90-91,"               # language, title, level select, level 1-1
PAUSED = ",DOWN@170,RIGHT@180"                        # in the pause menu this picks song 1
bad = 0
for what, keys, var, want in [
    ("B before a level goes to level select", PLAY + "B@120-121,A@160-161", "song", 1),            # A there opens the level again
    ("B in level select goes to the title", "A@24-25,UP@50,A@60-61,B@90-91,DOWN@120", "m_cur", 2),
    ("the pause menu opens with START", PLAY + "A@120-121,START@150-151" + PAUSED, "o_song", 1),
    ("START starts a level", PLAY + "START@120-121" + PAUSED, "o_song", 0),
    ("START starts endless", "A@24-25,DOWN@50,START@60-61" + PAUSED, "o_song", 0),
    ("START starts a duel", "A@24-25,DOWN@50,DOWN@54,START@60-61,START@90-91" + PAUSED, "o_song", 0)]:
    n = run(keys, var); ok = n == want; bad += not ok
    print("%s: %s" % (what, "ok" if ok else "FAILED (%s is %d)" % (var, n)))
sys.exit(bad > 0)

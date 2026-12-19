#!/usr/bin/env python3
"""card.py CART.v32 -- the memory card: a blank card gets our save, another
game's card is left alone, and a finished save leads through the last
puzzle to the ending. Screenshots in obj/card-*.png."""
import sys, os, struct, subprocess
H = os.path.dirname(os.path.abspath(__file__)); O = H + "/../obj/"; sys.path.insert(0, H)
import puzzles as play
CART = sys.argv[1]; WORDS = 262144; BASE = 24      # data position 0 is word 24 of the card
def card(title="", data={}):
    w = [0]*WORDS
    for i, c in enumerate(title): w[i] = ord(c)
    for k, v in data.items(): w[BASE + k] = v
    return w
def run(name, w, inp, frames, shots):
    open(O + "card.memc", "wb").write(b"V32-MEMC" + struct.pack("<%dI" % WORDS, *w))
    subprocess.run(["v32sim","-r","-q","--fast",f"--max-frames={frames}","--noextra","--input="+inp,"--screenshot-at="+shots,f"--screenshot-file={O}card-{name}-%d.png","-M",O+"card.memc",CART], stdin=subprocess.DEVNULL, capture_output=True)
    return list(struct.unpack("<%dI" % WORDS, open(O + "card.memc", "rb").read()[8:]))
def check(what, ok):
    print(what + ":", "ok" if ok else "FAILED"); global bad; bad |= not ok
bad = False
opt = "DOWN@20,A@30-31,UP@50,UP@60,A@70-71,UP@90,UP@100,LEFT@110,LEFT@120,B@140"   # Spanish, options, effects two steps down
w = run("blank", card(), opt, 600, "25,130")
check("blank card gets the save", "".join(map(chr, w[:10])) == "HULLABAHUE" and w[BASE] == 5502 and w[BASE+33] == 13 and w[BASE+35] == 1)
o = card("OTHER GAME", {0: 5, 1: 6}); w = run("other", o, opt, 600, "25,130")
check("another game's card is not touched", w == o)
d = {0: 5502, 30: 1234, 31: 1, 32: 12, 33: 15, 34: 1, 35: 1, 36: 1}; d.update({i: 3 for i in range(1, 25)})
w = run("song", card("HULLABAHUE", d), "A@40-41,UP@60,UP@64,UP@68,UP@72,LEFT@76,LEFT@80,LEFT@84,LEFT@88,A@100-101,A@130-131,START@170,DOWN@180,RIGHT@190,RIGHT@200,B@230", 500, "210,300")
check("the music picked in the pause menu is saved", w[BASE+37] == 2 and w[BASE] == 5502)
ev, t = play.presses(5, 160); ev = ["A@40-41", "A@70-71", "A@100-101"] + ev + [f"A@{t+60}-{t+61}"]
w = run("end", card("HULLABAHUE", d), ",".join(ev), t + 900, f"60,{t+30},{t+300}")
check("the last puzzle is won and saved", w[BASE+25] == 3)
sys.exit(bad)

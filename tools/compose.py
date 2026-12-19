#!/usr/bin/env python3
"""compose.py -- writes src/hullabahue.tone: nine songs from hand-written melodies and
chord charts, and the effects from tools/effects.tone.

A song has two tunes (A and B, eight bars each) and a form: a list of sections, each
with the instruments and the patterns that play it. A melody is written as notes with
their length in eighths, "c5:2 a4 f4", bars separated by |. Nothing here sounds above e5.
Then: v32tone check src/hullabahue.tone; v32tone render src/hullabahue.tone title a.wav"""
import os, re
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PC = dict(c=0, d=2, e=4, f=5, g=7, a=9, b=11)
NAMES = "c c+ d d+ e f f+ g g+ a a+ b".split()
KIND = {"": (0,4,7,9), "6": (0,4,7,9), "m6": (0,3,7,9), "maj7": (0,4,7,11), "7": (0,4,7,10), "m7": (0,3,7,10), "m": (0,3,7,10)}

def pitch(s):
    m = re.fullmatch(r"([a-g])([#b]?)(\d)", s); return 12*(int(m[3])+1) + PC[m[1]] + {"#": 1, "b": -1, "": 0}[m[2]]
def tune(t):
    """-> [(start, length, note)] in eighths, checked bar by bar"""
    out = []
    for b, bar in enumerate(t.split("|")):
        p = 0
        for k in bar.split():
            n, _, l = k.partition(":"); l = int(l or 1)
            if n != "r": out.append((b*8 + p, l, pitch(n)))
            p += l
        assert p == 8, (bar, p)
    return out
def chord(s):
    m = re.fullmatch(r"([A-G])([#b]?)(.*)", s); return PC[m[1].lower()] + {"#": 1, "b": -1, "": 0}[m[2]], KIND[m[3]]
def chart(t):
    """-> [(start, length, root, kind)]; a bar holds one chord or two"""
    out = []
    for b, bar in enumerate(t.split("|")):
        c = bar.split(); l = 8 // len(c)
        for i, x in enumerate(c): out.append((b*8 + i*l, l) + chord(x))
    return out

# ---- patterns: hits in eighths inside a bar -----------------------------------
COMP = {"pad": [(0,8)], "half": [(0,4),(4,4)], "off": [(1,1),(3,1),(5,1),(7,1)], "skank": [(2,1),(6,1)], "charleston": [(0,2),(3,1)],
        "bossa": [(0,1),(3,1),(6,1)], "bossa2": [(1,1),(4,1),(7,1)], "pop": [(0,3),(3,3),(6,2)], "stab": [(0,1),(5,1)], "push": [(0,2),(3,2),(7,1)]}
BASS = {"long": [(0,8,0)], "two": [(0,4,0),(4,4,7)], "pop": [(0,3,0),(3,3,0),(6,2,7)], "bossa": [(0,3,0),(3,1,7),(4,3,7),(7,1,0)],
        "walk": None, "dub": [(0,2,0),(3,1,0),(4,2,7),(6,1,12)], "octave": [(0,1,0),(1,1,12),(3,1,0),(4,1,0),(5,1,12),(6,1,7),(7,1,12)], "funk": [(0,1,0),(2,1,0),(3,1,12),(5,1,7),(6,1,10)], "run": [(0,2,0),(2,1,12),(3,2,0),(6,1,7),(7,1,10)]}
# kick, snare (or rim), hat; the second pattern of a pair comes every fourth bar
DRUM = {None: None, "hats": ([], [], [2,6]), "soft": ([0,5], [], [0,2,4,6]), "brush": ([0], [2,6], [0,2,3,4,6,7]), "pop": ([0,3,4], [2,6], [0,1,2,3,4,5,6,7]),
        "bossa": ([0,3,4,7], [0,3,6], [0,1,2,3,4,5,6,7]), "dub": ([4], [4], [0,2,3,4,6,7]), "city": ([0,3,4,7], [2,6], [0,1,2,3,4,5,6,7]), "funk": ([0,3,5], [2,6], [0,1,2,4,5,6]), "four": ([0,2,4,6], [2,6], [1,3,5,7]), "kick": ([0,4], [], [])}

def ticks(p, swing): e = int(p); return e*24 + (8 if swing and e % 2 else 0)
LEN = {192:"1", 144:"2.", 96:"2", 72:"4.", 64:"3", 48:"4", 36:"8.", 32:"6", 24:"8", 16:"12", 12:"16", 8:"24", 6:"32", 4:"48", 2:"96", 1:"192"}
def lens(t):
    o = []
    for k in sorted(LEN, reverse=True):
        while t >= k: o.append(LEN[k]); t -= k
    return o
def mml(ev, bars, swing, gate=1.0):
    """[(start, length, note, instrument, volume)] in eighths -> MML lines, one for every four bars"""
    ev = sorted(ev); lines = []; inst = vol = octv = None; pos = 0; cur = []; nextline = 4*192
    def rest(t):
        nonlocal pos, nextline, cur
        while t > 0:
            s = min(t, nextline - pos) if pos < nextline else t
            cur += ["r" + x for x in lens(s)]; pos += s; t -= s
            if pos >= nextline: lines.append(" ".join(cur)); cur = []; nextline += 4*192
    for i, (s, l, n, ins, v) in enumerate(ev):
        a, b = ticks(s, swing), ticks(s + l, swing)
        if i + 1 < len(ev): b = min(b, ticks(ev[i+1][0], swing))
        if a < pos: continue
        rest(a - pos)
        if ins != inst: cur.append("@" + ins); inst = ins
        if v != vol: cur.append("v%d" % v); vol = v
        o = n//12 - 1
        if o != octv: cur.append("o%d" % o); octv = o
        L = lens(b - a); cur.append("&".join(NAMES[n % 12] + x for x in L)); pos = b
        while pos >= nextline: lines.append(" ".join(cur)); cur = []; nextline += 4*192
    rest(bars*192 - pos)
    if cur: lines.append(" ".join(cur))
    return lines

def arrange(song):
    name, tempo, swing, root, A, Ac, B, Bc, form = song
    T = {"A": (tune(A), chart(Ac)), "B": (tune(B), chart(Bc))}
    ch = [[] for _ in range(8)]; at = 0; voi = [57, 60, 64]
    for sec in form:
        what = sec["t"]; notes, chords = T[what[0]]; n = sec.get("bars", 8); k = sec.get("k", 0); first = sec.get("from", 0)
        sel = [(s - first*8, l, x) for s, l, x in notes if first*8 <= s < (first+n)*8]; har = [(s - first*8, l, r, q) for s, l, r, q in chords if first*8 <= s < (first+n)*8]
        # the tune, and something under it
        if sec.get("lead"):
            for s, l, x in sel: ch[0].append((at+s, l, x+k, sec["lead"], sec.get("v", 13)))
            two = sec.get("two")
            if two and two[0] == "echo":
                for s, l, x in sel:
                    if s + 3 < n*8: ch[1].append((at+s+3, l, x+k, two[1], 6))
            if two and two[0] == "low":                      # the same tune an octave down
                for s, l, x in sel: ch[1].append((at+s, l, x+k-12, two[1], 10))
            if two and two[0] == "under":                    # the chord note below each tune note
                for s, l, x in sel:
                    h = [c for c in har if c[0] <= s < c[0]+c[1]][0]; y = x - 3
                    while (y - h[2]) % 12 not in h[3]: y -= 1
                    ch[1].append((at+s, l, y+k, two[1], 10))
        two = sec.get("two")
        if two and two[0] == "guide":                        # one long note a chord: third and seventh in turn
            last = 64
            for s, l, r, q in har:
                c = [m for m in range(59, 72) if (m - r) % 12 in (q[1], q[3])]; last = min(c, key=lambda m: abs(m-last)); ch[1].append((at+s, l, last+k, two[1], 9))
        # chords: three voices that move as little as they can
        for s, l, r, q in har:
            want = [(r + q[1]) % 12, (r + (q[2] if len(sec.get("comp", "pad")) % 2 else q[2])) % 12, (r + q[3]) % 12] if q[3] != 9 else [(r + q[0]) % 12, (r + q[1]) % 12, (r + q[2]) % 12]
            best = None
            for p in ((0,1,2),(0,2,1),(1,0,2),(1,2,0),(2,0,1),(2,1,0)):
                v = []
                for i in range(3):
                    c = [m for m in range(52, 69) if m % 12 == want[p[i]]]; v.append(min(c, key=lambda m: abs(m - voi[i])))
                cost = sum(abs(x-y) for x, y in zip(v, voi)) + (9 if len(set(v)) < 3 else 0)
                if best is None or cost < best[0]: best = (cost, v)
            voi = best[1]; sv = sorted(voi)
            if sec.get("comp"):
                ins = sec["chords"]
                if sec["comp"] == "broken":                  # one note after the other, up and down
                    order = [0, 1, 2, 1, 0, 1, 2, 1]
                    for e in range(l): ch[2].append((at+s+e, 2 if at+s+e < at+n*8-1 else 1, sv[order[(s+e) % 8]]+k, ins, 11 if e % 4 == 0 else 8))
                    for i in (1, 2): ch[2+i].append((at+s, l, voi[i]+k, sec.get("pad", ins), 6))
                else:
                    bar = (s // 8) % 2; pat = COMP["bossa2"] if sec["comp"] == "bossa" and bar else COMP[sec["comp"]]
                    for a, d in pat:
                        if s % 8 <= a < s % 8 + l:
                            for i in range(3): ch[2+i].append((at + s//8*8 + a, min(d, s % 8 + l - a), voi[i]+k, ins, sec.get("cv", 10)))
            # bass: around e2 to e3
            if sec.get("bass"):
                low = 36 + r if r >= 4 else 48 + r; low += k
                if low > 50: low -= 12
                ins = sec.get("bi", "bass")
                if sec["bass"] == "walk":
                    after = [c for c in har if c[0] == s + l]; nx = (after[0][2] if after else har[0][2]); steps = [0, q[1], q[2], None]
                    for b in range(l//2):
                        if b == l//2 - 1:
                            t = min([m for m in range(34, 54) if m % 12 == (nx + k) % 12], key=lambda m: abs(m - low)); x = t + (1 if t < low else -1)
                        else: x = low + steps[b]
                        ch[5].append((at+s+b*2, 2, x, ins, 13 if b % 2 == 0 else 11))
                else:
                    for a, d, iv in BASS[sec["bass"]]:
                        if s % 8 <= a < s % 8 + l:
                            if iv == 10 and 10 not in q: iv = 7
                            ch[5].append((at + s//8*8 + a, d, low+iv, ins, 13 if a == 0 else 10))
        D = DRUM[sec.get("drums")]
        if D:
            kit = sec.get("kit", "snare")
            for b in range(n):
                fill = b == n-1 and len(D[1]) > 0
                hits = {}
                for e in D[0]: hits[e] = ("kick", 12)
                for e in D[1]: hits[e] = (kit, 12)
                if fill: hits[7] = (kit, 7); hits[5] = ("tom", 9); hits[6] = ("tom", 11)
                for e, (i, v) in hits.items(): ch[6].append((at+b*8+e, 1, 60, i, v))
                for e in D[2]: ch[7].append((at+b*8+e, 1, 60, "hat" if not (sec.get("drums") == "four") else "shaker", 12 if e % 4 == 0 else 8))
        at += n*8
    out = ["# %s: %d bars, %d s" % (name, at//8, round(at/2*60/tempo)), "song %s loop tempo=%d" % (name, tempo)]
    c = 0
    for v in ch:
        if v: c += 1; out += ["%d: %s" % (c, x) for x in mml(v, at//8, swing)]
    assert not any(x > 79 for v in ch[:6] for _, _, x, _, _ in v), name
    return out + ["end", ""]

S = lambda t, **k: dict(t=t, **k)
SONGS = [
 ("title", 112, True, "F",
  "c5:2 a4 f4 g4 a4:3 | c5:2 a4 f#4 a4:4 | bb4:2 g4 d4 f4 g4:3 | bb4:2 g4 e4 g4:4 | c5:2 a4 f4 g4 a4:3 | c5 d5 c5 a4 eb5:3 c5 | d5:3 c5 db5:3 bb4 | a4:2 g4:2 f4:3 r",
  "F6 | D7 | Gm7 | C7 | F6 | F7 | Bb6 Bbm6 | C7 F6",
  "d5:3 bb4 g4:2 bb4:2 | db5:3 bb4 g4:2 bb4:2 | c5:3 a4 f4:2 a4:2 | c5:2 a4:2 f#4:4 | bb4:3 a4 g4:2 f4:2 | b4:3 a4 g4:4 | e4 g4 bb4 d5 c5:4 | r:4 c4 d4 e4 g4",
  "Bb6 | Bbm6 | F6 | D7 | Gm7 | G7 | C7 | C7",
  [S("A", bars=4, comp="charleston", chords="piano", bass="two", drums="hats"),
   S("A", lead="horn", comp="charleston", chords="piano", bass="walk", drums="brush"),
   S("A", lead="clarinet", two=("under","horn"), comp="charleston", chords="organ", bass="walk", drums="brush"),
   S("B", lead="horn", two=("guide","strings"), comp="half", chords="piano", bass="walk", drums="brush"),
   S("A", lead="piano2", two=("echo","mallet"), comp="off", chords="organ", bass="two", drums="soft"),
   S("B", comp="broken", chords="mallet", pad="strings", bass="long"),
   S("A", lead="flute", two=("guide","choir"), comp="pad", chords="strings", bass="two", drums="hats"),
   S("B", lead="clarinet", two=("echo","piano2"), comp="charleston", chords="piano", bass="walk", drums="brush"),
   S("A", lead="horn", two=("under","clarinet"), k=2, comp="charleston", chords="piano", bass="walk", drums="pop"),
   S("A", bars=4, **{"from": 4}, k=0, lead="mallet", comp="half", chords="strings", bass="long")]),
 ("skip", 98, False, "C",
  "g4 e4 g4 a4:3 g4:2 | e4 c4 e4 g4:3 e4:2 | f4 d4 f4 a4:3 g4 f4 | d4:2 g4:6 | g4 b4 g4 e4:3 d4:2 | c4 e4 a4 g4:3 e4:2 | f4:2 e4 d4 b3:2 d4:2 | c4:6 r:2",
  "C | Am7 | Dm7 | G7 | Em7 | Am7 | Dm7 G7 | C",
  "a4:3 c5 a4:2 f4:2 | b4:3 d5 b4:2 g4:2 | g4:3 b4 g4:2 e4:2 | c5:3 b4 a4:4 | a4 a4 c5:2 a4:2 f4:2 | g4 g4 b4:2 d5:4 | c5:3 b4 g4:2 e4:2 | d4:4 r:4",
  "Fmaj7 | G | Em7 | Am7 | Fmaj7 | G | C | G7",
  [S("A", bars=4, comp="pop", chords="guitar", bass="long"),
   S("A", lead="mallet", comp="pop", chords="guitar", bass="pop", drums="soft"),
   S("A", lead="flute", two=("echo","mallet"), comp="pop", chords="guitar", bass="pop", drums="pop", kit="rim"),
   S("B", lead="clarinet", two=("guide","strings"), comp="half", chords="piano", bass="pop", drums="pop"),
   S("B", lead="mallet", two=("low","piano2"), comp="pad", chords="strings", bass="two", drums="soft"),
   S("A", comp="broken", chords="guitar", pad="choir", bass="long", drums="hats"),
   S("A", lead="piano2", two=("under","flute"), comp="off", chords="organ", bass="two", drums="pop", kit="rim"),
   S("B", lead="horn", two=("guide","choir"), comp="pop", chords="guitar", bass="pop", drums="pop"),
   S("A", lead="clarinet", two=("echo","piano2"), k=-3, comp="pop", chords="piano", bass="pop", drums="soft"),
   S("A", lead="mallet", two=("under","mallet"), comp="half", chords="strings", bass="two", drums="hats")]),
 ("cruise", 106, False, "F#m",
  "r f#4 a4 c#5:2 a4 r f#4 | r f4 g#4 b4:2 g#4:3 | r a4 c#5 e5:2 c#5 b4 a4 | b4:2 g4 b4 a4:4 | r f#4 a4 c#5:2 d5 c#5 a4 | b4:2 g#4 f4 g#4:4 | a4 a4 r c#5 b4 a4 f#4:2 | e4:2 f#4:6",
  "Dmaj7 | C#7 | F#m7 | Em7 A7 | Dmaj7 | C#7 | F#m7 | F#m7",
  "d5:3 b4 a4:2 f#4:2 | e4 g#4 b4:2 d5:4 | c#5:3 b4 a4:2 g#4:2 | a4:2 c#5:6 | d5 d5 r b4 a4:2 f#4:2 | f4 g#4 b4:2 c#5:4 | c#5:3 a4 f#4:2 a4:2 | g#4:4 r:4",
  "Bm7 | E7 | Amaj7 | F#m7 | Bm7 | C#7 | Dmaj7 | C#7",
  [S("A", bars=4, comp="push", chords="piano", bass="octave", drums="city"),
   S("A", lead="horn", comp="push", chords="piano", bass="octave", drums="city"),
   S("A", lead="clarinet", two=("under","horn"), comp="push", chords="guitar", bass="octave", drums="city"),
   S("B", lead="piano2", two=("guide","strings"), comp="push", chords="organ", bass="octave", drums="city"),
   S("A", comp="stab", chords="organ", bass="funk", drums="funk", kit="rim"),
   S("B", lead="horn", two=("under","clarinet"), comp="push", chords="piano", bass="octave", drums="city"),
   S("A", lead="mallet", two=("low","piano2"), comp="off", chords="guitar", bass="funk", drums="funk", kit="rim"),
   S("B", lead="clarinet", two=("guide","strings"), comp="push", chords="piano", bass="octave", drums="city"),
   S("A", lead="horn", two=("under","piano2"), k=2, comp="push", chords="piano", bass="octave", drums="city"),
   S("A", bars=4, **{"from": 4}, lead="piano2", comp="stab", chords="organ", bass="octave", drums="hats")]),
 ("breeze", 112, False, "D",
  "f#4:3 a4:3 f#4:2 | e4:2 d4:6 | g4:3 b4:3 g4:2 | f#4 e4:7 | a4:3 c#5:3 a4:2 | a4:2 f#4:2 d#4:4 | e4:2 g4:2 b4:3 a4 | g4:2 e4:6",
  "Dmaj7 | Dmaj7 | Em7 | A7 | F#m7 | B7 | Em7 | A7",
  "b4:3 d5 b4:4 | bb4:3 d5 bb4:4 | a4:3 c#5 a4:4 | a4:3 f#4 d#4:4 | g4:2 f#4 e4 b4:4 | c#5:2 b4 a4 g4:4 | f#4:6 e4:2 | e4:4 r:4",
  "Gmaj7 | Gm6 | F#m7 | B7 | Em7 | A7 | Dmaj7 | A7",
  [S("A", bars=4, comp="bossa", chords="guitar", bass="bossa", drums="hats"),
   S("A", lead="flute", comp="bossa", chords="guitar", bass="bossa", drums="bossa", kit="rim"),
   S("A", lead="clarinet", two=("guide","strings"), comp="bossa", chords="guitar", bass="bossa", drums="bossa", kit="rim"),
   S("B", lead="piano2", two=("guide","choir"), comp="bossa", chords="guitar", bass="bossa", drums="bossa", kit="rim"),
   S("A", lead="mallet", two=("echo","flute"), comp="bossa", chords="piano", bass="bossa", drums="soft"),
   S("B", comp="broken", chords="guitar", pad="strings", bass="two"),
   S("A", lead="horn", two=("under","clarinet"), comp="pad", chords="strings", bass="bossa", drums="bossa", kit="rim"),
   S("B", lead="flute", two=("low","piano2"), comp="bossa", chords="guitar", bass="bossa", drums="bossa", kit="rim"),
   S("A", lead="piano2", two=("guide","choir"), k=-2, comp="bossa", chords="guitar", bass="bossa", drums="soft"),
   S("A", lead="flute", two=("under","flute"), comp="half", chords="guitar", bass="two", drums="hats")]),
 ("island", 92, False, "G",
  "d4 g4 b4:2 a4 g4:3 | e4 g4 c5:2 b4 g4:3 | d4 g4 b4:2 d5:2 b4:2 | a4:6 r:2 | b4 a4 g4:2 d4 g4:3 | c5 b4 g4:2 e4 g4:3 | f#4:2 a4:2 c5:2 a4:2 | g4:6 r:2",
  "G | C | G | D7 | G | C | D7 | G",
  "b4:3 g4 e4:4 | c5:3 a4 e4:4 | c5:2 a4:2 f#4:2 a4:2 | b4:6 r:2 | b4 b4 r g4 e4:4 | c5 c5 r a4 e4:4 | f#4 g4 a4:2 c5:2 a4:2 | d5:4 r:4",
  "Em7 | Am7 | D7 | G | Em7 | Am7 | D7 | D7",
  [S("A", bars=4, comp="skank", chords="organ", bass="dub", drums="dub"),
   S("A", lead="horn", comp="skank", chords="organ", bass="dub", drums="dub"),
   S("A", lead="mallet", two=("under","mallet"), comp="skank", chords="organ", bass="dub", drums="dub"),
   S("B", lead="clarinet", two=("guide","strings"), comp="skank", chords="guitar", bass="dub", drums="dub"),
   S("B", lead="horn", two=("under","horn"), comp="off", chords="organ", bass="dub", drums="dub"),
   S("A", comp="broken", chords="mallet", pad="organ", bass="long", drums="hats"),
   S("A", lead="flute", two=("echo","mallet"), comp="skank", chords="guitar", bass="dub", drums="dub", kit="rim"),
   S("B", lead="piano2", two=("guide","choir"), comp="skank", chords="organ", bass="dub", drums="dub"),
   S("A", lead="horn", two=("under","clarinet"), k=-2, comp="skank", chords="organ", bass="dub", drums="dub")]),
 ("tiptoe", 104, True, "Em",
  "e4 r g4 a4 a#4 b4:3 | r:2 d5 b4 a#4 a4:3 | g4 r e4 g4 c5:2 b4:2 | a4 f#4 d#4:6 | e4 r g4 a4 a#4 b4:3 | c5:2 a4 e4 g4:4 | g4:2 e4:2 c4:2 e4:2 | d#4:4 f#4:2 r:2",
  "Em7 | Em7 | Cmaj7 | B7 | Em7 | Am7 | Cmaj7 | B7",
  "c5:3 b4 a4:4 | b4:3 a4 f#4:4 | g4:3 f#4 e4:4 | g#4:2 b4:2 d5:4 | c5 c5 r a4 e4:4 | d#4:2 f#4:2 a4:4 | g4:2 e4:6 | r:8",
  "Am7 | B7 | Em7 | E7 | Am7 | B7 | Em7 | B7",
  [S("A", bars=4, bass="walk", drums="hats"),
   S("A", lead="clarinet", bass="walk", comp="stab", chords="guitar", drums="brush"),
   S("A", lead="mallet", two=("low","clarinet"), bass="walk", comp="stab", chords="piano", drums="brush"),
   S("B", lead="flute", two=("guide","strings"), comp="charleston", chords="piano", bass="walk", drums="brush"),
   S("A", comp="broken", chords="guitar", pad="choir", bass="two", drums="hats"),
   S("B", lead="horn", two=("guide","choir"), comp="pad", chords="strings", bass="two", drums="soft"),
   S("A", lead="piano2", two=("echo","mallet"), comp="stab", chords="organ", bass="walk", drums="brush", kit="rim"),
   S("B", lead="clarinet", two=("under","flute"), comp="charleston", chords="guitar", bass="walk", drums="brush"),
   S("A", lead="horn", two=("low","piano2"), k=-2, comp="stab", chords="piano", bass="walk", drums="brush")]),
 ("ponder", 72, False, "F",
  "a4:4 c5:4 | a4:6 f4:2 | d4:4 f4:4 | e4:8 | c5:4 a4:4 | f4:6 a4:2 | bb4:4 a4:2 g4:2 | g4:8",
  "Fmaj7 | Dm7 | Bbmaj7 | C7 | Am7 | Dm7 | Gm7 | C7",
  "d5:6 c5:2 | c5:4 a4:4 | bb4:4 g4:4 | a4:8 | f4:2 a4:2 bb4:4 | a4:4 g4:2 e4:2 | d4:4 f4:4 | e4:8",
  "Bbmaj7 | Am7 | Gm7 | Fmaj7 | Bbmaj7 | Am7 | Gm7 | C7",
  [S("A", comp="broken", chords="piano", pad="strings", bass="long"),
   S("A", lead="flute", comp="broken", chords="piano", pad="strings", bass="long"),
   S("B", lead="piano2", two=("guide","choir"), comp="pad", chords="strings", bass="long", drums="hats"),
   S("A", lead="mallet", two=("echo","flute"), comp="broken", chords="guitar", pad="choir", bass="two"),
   S("B", comp="broken", chords="mallet", pad="strings", bass="long"),
   S("A", lead="clarinet", two=("guide","strings"), comp="half", chords="piano", bass="long", drums="hats")]),
 ("duel", 116, False, "Cm",
  "c4 r eb4 f4 g4:2 bb4:2 | g4 f4 eb4 c4:5 | c4 r eb4 ab4 g4:2 eb4:2 | f4 g4 f4 d4:5 | c4 r eb4 f4 g4:2 c5:2 | bb4 g4 f4 g4:5 | ab4:2 f4:2 c5:2 ab4:2 | g4:3 f4 d4:2 b3:2",
  "Cm7 | Cm7 | Abmaj7 | Bb | Cm7 | Cm7 | Fm7 | G7",
  "ab4:3 g4 f4:2 c5:2 | bb4:3 ab4 f4:4 | g4:3 f4 eb4:2 bb4:2 | c5:6 r:2 | ab4 ab4 r c5 ab4:2 f4:2 | g4 g4 r b4 d5:4 | c5:3 bb4 g4:2 eb4:2 | d4:4 r:4",
  "Fm7 | Bb7 | Ebmaj7 | Abmaj7 | Fm7 | G7 | Cm7 | G7",
  [S("A", bars=4, bass="funk", comp="stab", chords="guitar", drums="funk"),
   S("A", lead="horn", bass="funk", comp="stab", chords="guitar", drums="funk"),
   S("A", lead="clarinet", two=("under","horn"), bass="funk", comp="charleston", chords="organ", drums="funk"),
   S("B", lead="horn", two=("guide","strings"), comp="pop", chords="piano", bass="pop", drums="pop"),
   S("A", comp="broken", chords="guitar", pad="organ", bass="funk", drums="soft"),
   S("B", lead="piano2", two=("low","horn"), comp="off", chords="organ", bass="pop", drums="pop"),
   S("A", lead="mallet", two=("echo","piano2"), comp="stab", chords="guitar", bass="funk", drums="funk", kit="rim"),
   S("B", lead="clarinet", two=("guide","choir"), comp="pad", chords="strings", bass="two", drums="pop"),
   S("A", lead="horn", two=("under","clarinet"), k=2, comp="stab", chords="organ", bass="funk", drums="funk")]),
 ("rush", 122, False, "Dm",
  "d4 f4 a4:2 g4 f4 g4:2 | a4:3 f4 d4:4 | d4 g4 b4:2 a4 g4 a4:2 | b4:3 g4 d4:4 | bb4:2 a4 g4 f4:4 | g4:2 a4 bb4 c5:4 | a4:2 f4:2 d4:2 f4:2 | e4:6 r:2",
  "Dm7 | Dm7 | G | G | Bbmaj7 | C | Dm7 | A7",
  "d5:3 c5 bb4:2 f4:2 | e4 g4 c5:6 | c5:3 a4 g4:2 e4:2 | f4:2 a4:6 | d5 c5 bb4:2 f4:4 | g4 a4 bb4:2 c5:4 | a4:3 g4 f4:2 e4:2 | d4:8",
  "Bbmaj7 | C | Am7 | Dm7 | Bbmaj7 | C | Dm7 | Dm7",
  [S("A", bars=4, bass="run", drums="kick", comp="pad", chords="strings"),
   S("A", lead="piano2", bass="run", comp="off", chords="guitar", drums="four"),
   S("A", lead="flute", two=("echo","mallet"), bass="run", comp="off", chords="guitar", drums="four"),
   S("B", lead="horn", two=("guide","strings"), bass="pop", comp="pop", chords="piano", drums="four"),
   S("A", comp="broken", chords="mallet", pad="strings", bass="long", drums="hats"),
   S("B", lead="clarinet", two=("guide","choir"), bass="pop", comp="pad", chords="strings", drums="soft"),
   S("A", lead="mallet", two=("under","mallet"), bass="run", comp="stab", chords="organ", drums="four"),
   S("B", lead="flute", two=("low","piano2"), bass="run", comp="off", chords="guitar", drums="four"),
   S("A", lead="horn", two=("under","clarinet"), bass="run", comp="stab", chords="piano", drums="four"),
   S("B", comp="broken", chords="piano", pad="choir", bass="two", drums="kick")]),
]
if __name__ == "__main__":
    o = ["# hullabahue.tone -- all music and effects, as notes (V32SYNTH).", "# Written by tools/compose.py (the songs) from melodies and chords, with tools/effects.tone in front.",
         "# Listen without a cartridge:  v32tone render hullabahue.tone title title.wav", ""]
    o += open(ROOT + "/tools/effects.tone").read().splitlines() + [""]
    for s in SONGS: o += arrange(s)
    open(ROOT + "/src/hullabahue.tone", "w").write("\n".join(o))

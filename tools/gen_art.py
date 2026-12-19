#!/usr/bin/env python3
"""gen_art.py -- draws every texture of HULLABAHUE (art/sheet.png, art/back.png)
and writes glyph widths and sprite positions to src/atlas.lua.
Needs Pillow, numpy, and the fonts Poppins and Anton."""
import os, math, random, subprocess
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ART = ROOT + "/art"
_f = {}
def font(name, size):
    if name not in _f: _f[name] = subprocess.check_output(["fc-match", "-f", "%{file}", name], text=True)
    return ImageFont.truetype(_f[name], size)
BODY, BOLD, HEAD = "Poppins:style=SemiBold", "Poppins:style=Bold", "Anton"

# red, yellow, orange, blue, purple, green: the number is the set of paints
GEM = {1: (244,24,60), 2: (255,224,36), 3: (232,88,0), 4: (36,116,255), 5: (170,62,255), 6: (34,206,84)}
NIGHT = (22,14,48)
def mix(a, b, t): return tuple(int(a[i] + (b[i]-a[i])*t) for i in range(3))
def lit(c, k):
    if k > 1: return mix(c, (255,255,255), min(1, (k-1)*.9))
    if c == GEM[3]: return (int(232*min(1, k+.06)), int(88*k**1.2), 0)                        # burnt orange, well away from yellow
    if c == GEM[2]: return (int(255*min(1, k+.16)), int(216*k**1.25), int(20*k))            # dark yellow turns gold, not olive
    return tuple(int(v*k) for v in c)

# ---- gems: every color has its own cut, so shape alone tells them apart ----
def ngon(n, turn=0, rx=1, ry=1): return [(math.cos(2*math.pi*i/n + turn)*rx, math.sin(2*math.pi*i/n + turn)*ry) for i in range(n)]
def chamfer(p, k):
    o = []
    for i, (x, y) in enumerate(p):
        a, b = p[i-1], p[(i+1) % len(p)]
        o += [(x+(a[0]-x)*k, y+(a[1]-y)*k), (x+(b[0]-x)*k, y+(b[1]-y)*k)]
    return o
def shape(k):
    if k == 1: return ngon(14, math.pi/14)                                                   # red: round
    if k == 2: return [(x*1.45, y*1.42+.22) for x, y in chamfer(ngon(3, -math.pi/2), .16)]   # yellow: triangle
    if k == 3: return ngon(6, 0, 1.04, 1.04)                                                 # orange: hexagon
    if k == 4: return chamfer([(-.88,-.88),(.88,-.88),(.88,.88),(-.88,.88)], .10)            # blue: square
    if k == 5: return chamfer([(0,-1.1),(1.02,0),(0,1.1),(-1.02,0)], .08)                    # purple: diamond
    if k == 6: return [(x*1.45, -y*1.42-.22) for x, y in chamfer(ngon(3, -math.pi/2), .16)]  # green: triangle, point down
    if k == 7: return [(math.cos(-math.pi/2 + i*math.pi/5)*(1.12 if i % 2 == 0 else .58), math.sin(-math.pi/2 + i*math.pi/5)*(1.12 if i % 2 == 0 else .58)+.06) for i in range(10)]
    return ngon(28)

def gem(k, size, rad, ss=8):
    S = size*ss; c = S/2; R = rad*ss
    im = Image.new("RGBA", (S, S)); d = ImageDraw.Draw(im)
    P = shape(k); at = lambda p, s, dx=0, dy=0: (c + (p[0]*s+dx)*R, c + (p[1]*s+dy)*R)
    L = (-.5, -.86)
    if k == 8:                                                                               # clear glass
        yy, xx = np.mgrid[0:S, 0:S]; r = np.hypot(xx-c, yy-c)/R; a = np.zeros((S, S, 4), np.float32)
        a[..., :3] = (206, 232, 255); a[..., 3] = np.where(r < 1, 34 + 200*np.clip((r-.70)/.3, 0, 1)**2.4, 0)
        im = Image.fromarray(a.astype(np.uint8), "RGBA"); d = ImageDraw.Draw(im)
        d.arc([c-.74*R, c-.74*R, c+.74*R, c+.74*R], 195, 262, fill=(255,255,255,245), width=int(.17*R))
        d.arc([c-.74*R, c-.74*R, c+.74*R, c+.74*R], 30, 62, fill=(255,255,255,150), width=int(.10*R))
        return im.resize((size, size), Image.LANCZOS)
    if k == 9:                                                                               # ink: a blot that swallows light
        rnd = random.Random(5); pts = []
        for i in range(96):
            a = i*2*math.pi/96; rr = .82 + .10*math.sin(a*7+.6) + .06*math.sin(a*3+2)
            pts.append((c + math.cos(a)*rr*R, c + math.sin(a)*rr*R))
        d.polygon(pts, fill=(120,104,160,255)); q = [(c+(x-c)*.89, c+(y-c)*.89) for x, y in pts]; d.polygon(q, fill=(17,12,30,255))
        for x, y, r in ((-.30,-.34,.20),(.02,-.48,.09)): d.ellipse([c+(x-r)*R, c+(y-r*.7)*R, c+(x+r)*R, c+(y+r*.7)*R], fill=(176,164,216,255))
        d.arc([c-.6*R, c-.6*R, c+.6*R, c+.6*R], 20, 100, fill=(70,50,112,255), width=int(.09*R))
        return im.resize((size, size), Image.LANCZOS)
    base = GEM.get(k, (236,236,244)); n = len(P); tb = .56 if k != 7 else .50
    d.polygon([at(p, 1.0) for p in P], fill=lit(base, .26)+(255,))
    for i in range(n):                                                                       # the crown: three facets an edge
        a, b = P[i], P[(i+1) % n]; m = ((a[0]+b[0])/2, (a[1]+b[1])/2); ln = math.hypot(*m); e = math.hypot(b[0]-a[0], b[1]-a[1])
        l = (m[0]*L[0] + m[1]*L[1])/ln; j = .07 if i % 2 else -.05
        A, B, a2, b2 = at(a, .92), at(b, .92), at(a, tb), at(b, tb); M = at(m, .92)
        f = .80 + .50*l + j
        d.polygon([A, M, a2], fill=lit(base, f+.10)+(255,)); d.polygon([M, B, b2], fill=lit(base, f-.12)+(255,)); d.polygon([M, a2, b2], fill=lit(base, f+.02)+(255,))
        if e < .3: d.polygon([A, B, b2, a2], fill=lit(base, f+.04)+(255,))
    T = [at(p, tb) for p in P]; d.polygon(T, fill=lit(base, 1.16)+(255,))                    # the table, lit from below
    g = Image.new("L", (S, S)); ImageDraw.Draw(g).polygon(T, fill=255)
    ramp = Image.linear_gradient("L").resize((S, int(2.2*tb*R))); gr = Image.new("L", (S, S)); gr.paste(ramp, (0, int(c - 1.1*tb*R)))
    im.paste(Image.new("RGBA", (S, S), lit(base, 1.62)+(255,)), (0, 0), ImageChops.multiply(g, gr.point(lambda v: int(v*.9))))
    s = Image.new("L", (S, S)); sd = ImageDraw.Draw(s)                                       # one hard window of light
    sd.polygon([at((x, y), 1) for x, y in ((-.40,-.16),(-.02,-.46),(.16,-.40),(-.36,.04))], fill=235)
    s = ImageChops.multiply(s, g); im.paste(Image.new("RGBA", (S, S), (255,255,255,255)), (0, 0), s)
    hl = Image.new("L", (S, S)); ImageDraw.Draw(hl).line([at(p, .86) for p in P + P[:1]], fill=255, width=max(1, int(.07*R)), joint="curve")
    w = np.asarray(hl).astype(np.float32); yy, xx = np.mgrid[0:S, 0:S]; w *= np.clip(((xx-c)*L[0] + (yy-c)*L[1])/R, 0, 1)
    im.paste(Image.new("RGBA", (S, S), (255,255,255,255)), (0, 0), Image.fromarray((w*.95).astype(np.uint8)))
    return im.resize((size, size), Image.LANCZOS)

def outline(k, size, rad, width, ss=8):                                                      # the cut as a white line (the ghost)
    S = size*ss; c = S/2; R = rad*ss; im = Image.new("RGBA", (S, S)); d = ImageDraw.Draw(im); P = [(c+x*R, c+y*R) for x, y in shape(k)]
    d.line(P + P[:2], fill=(255,255,255,255), width=int(width*ss), joint="curve"); return im.resize((size, size), Image.LANCZOS)
def white(k, size, rad, ss=8):
    S = size*ss; c = S/2; R = rad*ss; im = Image.new("RGBA", (S, S), (255,255,255,0)); ImageDraw.Draw(im).polygon([(c+x*R, c+y*R) for x, y in shape(k)], fill=(255,255,255,255))
    return im.resize((size, size), Image.LANCZOS)

# ---- the sheet --------------------------------------------------------------
sheet = Image.new("RGBA", (1024, 1024)); REG = []; NAMES = []; px = py = rowh = 0
def place(rid, pic, hx=0, hy=0, pad=1):
    global px, py, rowh
    if px + pic.width > 1024: px = 0; py += rowh + pad; rowh = 0
    assert py + pic.height <= 1024, (rid, py)
    sheet.paste(pic, (px, py)); REG.append((rid, px, py, pic.width, pic.height, hx, hy)); px += pic.width + pad; rowh = max(rowh, pic.height)
def newrow():
    global px, py, rowh
    if px: px = 0; py += rowh + 1; rowh = 0
NEXT = 700
def icon(name, pic, hx=0, hy=0):
    global NEXT
    place(NEXT, pic, hx, hy); NAMES.append((name, NEXT)); NEXT += 1
def mid(name, pic): icon(name, pic, pic.width//2, pic.height//2)

def rounded(w, h, r, fill, line=None, lw=2, ss=4):
    im = Image.new("RGBA", (w*ss, h*ss)); d = ImageDraw.Draw(im)
    d.rounded_rectangle([0,0,w*ss-1,h*ss-1], r*ss, fill=line or fill)
    if line: d.rounded_rectangle([lw*ss,lw*ss,w*ss-1-lw*ss,h*ss-1-lw*ss], max(0,(r-lw))*ss, fill=fill)
    return im.resize((w, h), Image.LANCZOS)
def field(w, h, f):                                                                           # white, alpha from f(x, y) in 0..1
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); a = np.zeros((h, w, 4), np.uint8); a[..., :3] = 255
    a[..., 3] = (np.clip(f(xx + .5, yy + .5), 0, 1)*255).astype(np.uint8); return Image.fromarray(a, "RGBA")

# the letters Spanish and French need, as characters 1 to 31 of every font (tools/lang.py uses the same list)
ACC = "áéíóúñüàâçèêëîïôùûœ¡¿ÉÀÊÇÁÚÓÍÑÔ"
def fonts():
    W = []
    for fi, (name, size, h, base) in enumerate([(BODY, 13, 20, 15), (HEAD, 24, 32, 26), (BOLD, 18, 26, 20)]):
        f = font(name, size); w = [0]*128
        for c in (range(48, 58) if fi == 1 else [*range(1, 32), *range(32, 127)]):             # the headline font is for numbers only
            ch = ACC[c-1] if c < 32 else chr(c); adv = f.getlength(ch); im = Image.new("RGBA", (math.ceil(adv) + 3, h), (255,255,255,0))
            ImageDraw.Draw(im).text((1, base), ch, font=f, fill=(255,255,255,255), anchor="ls"); w[c] = round(adv); place(fi*128 + c, im, 1, 0, 0)
        W.append(w); newrow()
    f = font(HEAD, 40); w = [0]*128                                                           # big shiny capitals, to be tinted
    for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!?.,+-':/":
        w[ord(ch)] = round(f.getlength(ch)) + 2; place(384 + ord(ch), chrome(ch, f, 56, 47, 3), 4, 0, 0)
    for i, ch in enumerate(ACC, 1): U = ch.upper(); w[i] = round(f.getlength(U)) + 2; place(384 + i, chrome(U, f, 56, 47, 3), 4, 0, 0)
    for c in range(97, 123): w[c] = w[c - 32]                                                 # small letters are drawn as capitals
    w[32] = 12; W.append(w); newrow(); return W

def chrome(ch, f, h, base, rim, k=4):
    """a letter in greys with a dark rim: a tint gives it its color"""
    F = font(HEAD, int(f.size*k)); w = math.ceil(f.getlength(ch)) + 2*rim + 4
    def mask(st, dy=0):
        m = Image.new("L", (w*k, h*k)); ImageDraw.Draw(m).text(((rim+2)*k, (base+dy)*k), ch, font=F, fill=255, anchor="ls", stroke_width=int(st*k), stroke_fill=255); return m
    im = Image.new("RGBA", (w*k, h*k), (12,6,26,0)); im.paste((12,6,26,255), (0,0), mask(rim, 0)); im.paste((12,6,26,255), (0,0), mask(rim, rim*.7)) 
    top = base - f.size*.87; g = np.zeros((h*k, w*k, 4), np.uint8); y = (np.arange(h*k)/k - top)/(base-top)
    v = np.where(y < .48, 255 - 34*y/.48, 176 + 79*(y-.48)/.52); g[..., :3] = np.clip(v, 0, 255)[:, None, None]; g[..., 3] = 255
    im.paste(Image.fromarray(g, "RGBA"), (0, 0), mask(0)); return im.resize((w, h), Image.LANCZOS)

def title_letters():
    f = font(HEAD, 104)
    for ch in "HULABE":
        a = chrome(ch, f, 128, 112, 6); icon("T_" + ch, a, a.width//2, 64)
    TW.update({ch: round(f.getlength(ch)) for ch in "HULABE"})
TW = {}

TY, TH, OX = 10, 330, 16
def tank():
    """the marquee around a tank, 212 x 360; the 180 x 330 inside is dark glass. Sockets for the bulbs are in it"""
    k = 4; W, H = 212, 360; a = Image.new("RGBA", (W*k, H*k)); d = ImageDraw.Draw(a)
    R = lambda x0,y0,x1,y1,r,c: d.rounded_rectangle([x0*k,y0*k,x1*k-1,y1*k-1], r*k, fill=c)
    R(0, -12, W, H, 9, (96,16,64,255)); R(1.5, -12, W-1.5, H-1.5, 8, (214,38,108,255)); R(3, -12, W-3, H-4, 7, (168,22,84,255))
    R(OX-3, -12, OX+183, TY+TH+3, 3, (255,206,92,255)); R(OX-1.5, -12, OX+181.5, TY+TH+1.5, 2, (94,40,20,255))
    d.rectangle([OX*k, 0, (OX+180)*k-1, (TY+TH)*k-1], fill=(10,6,26,222))
    for c in range(1, 6, 2): d.rectangle([(OX+c*30)*k, 0, (OX+c*30+30)*k-1, (TY+TH)*k-1], fill=(20,13,44,222))
    for x, y in BULBS: d.ellipse([(x-4.2)*k,(y-4.2)*k,(x+4.2)*k,(y+4.2)*k], fill=(84,12,44,255)); d.ellipse([(x-3)*k,(y-3)*k,(x+3)*k,(y+3)*k], fill=(255,196,120,255)); d.ellipse([(x-1.9)*k,(y-2.1)*k,(x+.3)*k,(y-.1)*k], fill=(255,244,214,255))
    return a.resize((W, H), Image.LANCZOS)
BULBS = [(7, 13 + i*21.2) for i in range(16)] + [(7 + i*22, 350) for i in range(1, 9)] + [(205, 331 - i*21.2) for i in range(16)]

def medal(face, size, ss=8):
    """a round medal on a ribbon; face None: not won (an outline)"""
    w, h = size, size*6//5; S = w*ss; im = Image.new("RGBA", (S, h*ss)); d = ImageDraw.Draw(im); u = S/22
    P = lambda pts, f: d.polygon([(x*u, y*u) for x, y in pts], fill=f); C = lambda r, f: d.ellipse([(11-r)*u, (17-r)*u, (11+r)*u, (17+r)*u], fill=f)
    if face is None:
        P([(4,0),(10,0),(13,9),(8,11)], (62,46,104,255)); P([(18,0),(12,0),(9,9),(14,11)], (50,36,88,255)); C(9, (104,84,160,255)); C(7.4, (26,18,52,255))
    else:
        P([(4,0),(10,0),(13,9),(8,11)], (222,44,84,255)); P([(18,0),(12,0),(9,9),(14,11)], (58,108,240,255))
        C(9, tuple(int(v*.42) for v in face)+(255,)); C(8.2, face+(255,)); C(6.3, tuple(int(v*.76) for v in face)+(255,)); C(5.6, mix(face, (255,255,255), .22)+(255,))
        d.arc([(11-7.2)*u, (17-7.2)*u, (11+7.2)*u, (17+7.2)*u], 180, 290, fill=(255,255,255,235), width=int(1.1*u))
    return im.resize((w, h), Image.LANCZOS)

def build():
    for k in range(1, 10): place(512 + k, gem(k, 32, 14), 16, 16)
    for k in range(1, 10): place(528 + k, white(k, 32, 14.4), 16, 16)
    for k in range(1, 10): place(544 + k, outline(k, 32, 13.2, 2), 16, 16)
    newrow()
    for k in range(1, 10): place(576 + k, gem(k, 52, 23), 26, 26)
    for k in range(1, 10): place(560 + k, gem(k, 22, 9.6), 11, 11)
    newrow()
    for k in range(1, 8): place(592 + k, gem(k, 84, 38), 42, 42)
    mid("GLOW", field(64, 64, lambda x, y: np.clip(1-np.hypot(x-32, y-32)/32, 0, 1)**1.8))
    mid("RING", field(96, 96, lambda x, y: np.exp(-((np.hypot(x-48, y-48)-40)/3.2)**2)))
    mid("FLARE", field(48, 48, lambda x, y: np.clip(1.15-np.abs(x-24)/24-np.abs(y-24)/2.6, 0, 1) + np.clip(1.15-np.abs(y-24)/24-np.abs(x-24)/2.6, 0, 1) + np.clip(1-np.hypot(x-24,y-24)/10, 0, 1)**1.5))
    newrow(); W = fonts()
    title_letters()
    mid("TWINKLE", field(16, 16, lambda x, y: np.clip(1.1-np.abs(x-8)/8-np.abs(y-8)/1.5, 0, 1) + np.clip(1.1-np.abs(y-8)/8-np.abs(x-8)/1.5, 0, 1)))
    mid("DOT", field(8, 8, lambda x, y: np.clip(4.3-np.hypot(x-4, y-4), 0, 1)))
    mid("BULB", field(22, 22, lambda x, y: np.clip(1-np.hypot(x-11, y-11)/11, 0, 1)**1.6 + np.clip(4-np.hypot(x-11, y-11), 0, 1)))
    sh = Image.new("RGBA", (12*8, 12*8)); ImageDraw.Draw(sh).polygon([(40,0),(92,60),(14,92)], fill="white"); mid("SHARD", sh.resize((12,12), Image.LANCZOS))
    mid("LINKH", rounded(18, 12, 4, (255,255,255,255))); mid("LINKV", rounded(12, 18, 4, (255,255,255,255)))
    icon("PIX", Image.new("RGBA", (8, 8), (255,255,255,255)))
    mid("BEAMH", field(8, 40, lambda x, y: np.clip(1-np.abs(y-20)/20, 0, 1)**1.7 + np.clip(4-np.abs(y-20), 0, 1)))
    mid("BEAMV", field(40, 8, lambda x, y: np.clip(1-np.abs(x-20)/20, 0, 1)**1.7 + np.clip(4-np.abs(x-20), 0, 1)))
    for i, f in enumerate((None, (206,122,62), (202,212,230), (255,200,56))): icon("MED%d" % i, medal(f, 20))
    for i, f in enumerate((None, (206,122,62), (202,212,230), (255,200,56))): icon("BMED%d" % i, medal(f, 50))
    a = Image.new("RGBA", (14*8, 14*8)); ImageDraw.Draw(a).polygon([(10,4),(104,56),(10,108)], fill="white"); icon("ARROW", a.resize((14,14), Image.LANCZOS)); mid("DOWN", a.rotate(-90).resize((14,14), Image.LANCZOS).resize((26,26), Image.LANCZOS))
    b = rounded(32, 32, 10, (18,11,42,232), (142,108,224,255), 2)                              # a plate in nine pieces, for boxes of any size
    for j in range(3):
        for i in range(3): icon("BOX%d" % (j*3+i), b.crop(((0,12,20)[i], (0,12,20)[j], (12,20,32)[i], (12,20,32)[j])))
    for n, c, l, w in (("NODE", (58,36,112,255), (134,100,214,255), 2), ("NODEON", (255,206,92,255), (255,255,255,255), 3), ("NODEOFF", (26,18,52,255), (54,40,94,255), 2)): icon(n, rounded(54, 40, 9, c, l, w))
    newrow()
    plate = lambda w, h: rounded(w, h, 10, (18,11,42,206), (142,108,224,255), 2)
    icon("TANK", tank()); icon("WHEEL", plate(212, 216)); icon("PLATE", plate(212, 104)); icon("PLATE2", plate(212, 122)); 
    return W

def back():
    """left: a velvet gradient in greys (tinted by the world); right: the rays that turn over it"""
    im = np.zeros((536, 1024, 4), np.uint8); im[:360, :640, 3] = 255
    yy, xx = np.mgrid[0:360, 0:640].astype(np.float32); r = np.hypot((xx-320)/430, (yy-170)/270); rnd = np.random.default_rng(3)
    v = 205*np.clip(1.08-.66*r, .2, 1) * (.93 + .07*np.cos(xx*2*math.pi/40 + 1.1*np.sin(yy/70)))      # folds of a curtain
    im[:360, :640, :3] = np.clip(v + rnd.random((360, 640))*5, 0, 255)[..., None]
    yy, xx = np.mgrid[0:384, 0:384].astype(np.float32); dx, dy = xx-191.5, yy-191.5; r = np.hypot(dx, dy)/192; a = np.arctan2(dy, dx)
    s = np.clip(.5 + 2.6*np.cos(a*12)*np.clip(r*3, .2, 1), 0, 1) * np.clip(1.04-r, 0, 1)**.75 * np.clip(r*2.4, 0, 1)
    im[:384, 640:, :3] = 255; im[:384, 640:, 3] = s*255
    im = Image.fromarray(im, "RGBA"); im.paste(rounded(440, 150, 14, (22,12,50,246), (255,206,92,255), 3), (0, 384)); im.save(ART + "/back.png")

def main():
    os.makedirs(ART, exist_ok=True); W = build(); sheet.save(ART + "/sheet.png"); back()
    with open(ROOT + "/src/atlas.lua", "w") as o:
        o.write("-- atlas.lua: written by tools/gen_art.py, do not edit.\n-- Sprites of art/sheet.png: region = font * 128 + character; 512 and up the gems; 700 and up the rest.\nfunction atlas_init()\n")
        for r in sorted(REG): o.write("    reg(%d, %d, %d, %d, %d, %d, %d)\n" % r)
        o.write("end\n\n-- character widths of the four fonts\nfw = {\n" + "".join("    { " + ", ".join(map(str, w[1:])) + " },\n" for w in W) + "}\n\n")
        for n, r in NAMES: o.write(f"I_{n} = {r}\n")
        o.write("TW_H, TW_U, TW_L, TW_A, TW_B, TW_E = " + ", ".join(str(TW[c]) for c in "HULABE") + "\n")
        o.write("\n-- the bulbs of a marquee, clockwise from the top left, in tank pixels\nBX = { " + ", ".join(str(round(x - OX)) for x, y in BULBS) + " }\nBY = { " + ", ".join(str(round(y)) for x, y in BULBS) + " }\n")
    print("sheet used to y =", py + rowh)
main()

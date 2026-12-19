#!/usr/bin/env python3
"""mkrom.py XML OUT.v32 -- stand-in for png2vircon + packrom (the tests use it
where the Vircon32 DevTools are not installed). Converts each texture from the
PNG of the same name in art/ and packs the cartridge."""
import sys, os, re, struct
import xml.etree.ElementTree as ET
from PIL import Image
xml, out = sys.argv[1:3]; d = os.path.dirname(os.path.abspath(xml)); art = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")
r = ET.parse(xml).getroot(); rom = next(x for x in r.iter("rom"))
title = rom.get("title"); ver = [int(x) for x in rom.get("version").split(".")]
b = open(os.path.join(d, r.find(".//binary").get("path")), "rb").read()
def vtex(p):
    p = os.path.join(d, p); png = os.path.join(art, os.path.splitext(os.path.basename(p))[0] + ".png")
    if os.path.exists(png): im = Image.open(png).convert("RGBA"); return b"V32-VTEX" + struct.pack("<II", *im.size) + im.tobytes()
    return open(p, "rb").read()
tx = [vtex(t.get("path")) for t in r.iter("texture")]; sn = [open(os.path.join(d, s.get("path")), "rb").read() for s in r.iter("sound")]
v, a = b"".join(tx), b"".join(sn)
h = b"V32-CART" + struct.pack("<II", 1, 0) + title.encode()[:63].ljust(64, b"\0") + struct.pack("<II", *ver[:2])
h += struct.pack("<8I", len(tx), len(sn), 128, len(b), 128 + len(b), len(v), 128 + len(b) + len(v), len(a)) + b"\0" * 8
open(out, "wb").write(h + b + v + a)
print(f"{out}: program {len(b)} B, {len(tx)} textures {len(v)} B, {len(sn)} sounds {len(a)} B")

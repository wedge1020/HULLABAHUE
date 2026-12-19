#!/usr/bin/env python3
"""rules.py -- src/rules.lua against tools/rules.h: 400 random tanks, one step each.
The Lua rules run in a small cartridge, the C rules in a small program; every cell must agree."""
import os, subprocess
H = os.path.dirname(os.path.abspath(__file__)); R = H + "/.."; O = R + "/obj/rules"; os.makedirs(O, exist_ok=True)
open(O + "/r.c", "w").write('''#define NEED 3
#include "%s/tools/rules.h"
int main(void) { int s = 7, sum = 0; for (int n = 0; n < 400; n++) { Tank t = {0};
 for (int i = 0; i < N; i++) { s = (s * 75 + 74) %% 65537; int r = s %% 13; t.g[i] = r < 10 ? (r < 7 && n %% 2 ? (r < 3 ? 1 : r < 5 ? 2 : 4) : r) : 0; }
 settle(&t); int g = step(&t, 0); sum = (sum * 31 + g) %% 1000003; for (int i = 0; i < N; i++) sum = (sum * 31 + t.g[i]) %% 1000003; } printf("%%d\\n", sum); }''' % os.path.abspath(R))
open(O + "/r.lua", "w").write('''--#int
--#include "%s/src/rules.lua"
done = 0
function main()
    rules_init()
    local s, sum, g, off, E = 7, 0, cells(), cells(), newfind()
    for n = 0, 399 do
        for i = 1, NC do
            s = (s * 75 + 74) %% 65537
            local r = s %% 13
            if r > 9 then r = 0 elseif r < 7 and n %% 2 == 1 then r = (r < 3) and 1 or (r < 5) and 2 or 4 end
            g[i] = r
        end
        settle(g, off)
        local k = find(g, E)
        sum = (sum * 31 + k) %% 1000003
        for i = 1, NC do
            if k > 0 then if E.used[i] ~= 0 then g[i] = 0 elseif E.new[i] ~= 0 then g[i] = E.new[i] end end
            sum = (sum * 31 + g[i]) %% 1000003
        end
        system.wait()
    end
    done = sum
    while true do system.wait() end
end
''' % os.path.abspath(R))
sh = lambda *a: subprocess.check_output(a, cwd=O, text=True, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
sh("gcc", "-O2", "-o", "r", "r.c"); sh("v32lua", "--no-build-scripts", "-w", "-o", "r.asm", "r.lua"); sh("v32as", "-g", "-o", "r.vbin", "r.asm")
import sys; sh(sys.executable, os.path.abspath(R) + "/tools/mkrom.py", "r.xml", "r.v32")
a = sh("./r").strip(); b = subprocess.run(["v32sim", "-r", "-q", "--turbo", "--max-frames=3000", "--dump=1@done", "r.v32"], cwd=O, text=True, capture_output=True, stdin=subprocess.DEVNULL).stdout.split()[-1]
print("rules: C", a, "Lua", b, "- the same" if a == b else "- DIFFERENT"); raise SystemExit(a != b)

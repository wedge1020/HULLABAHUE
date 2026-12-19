#!/bin/sh
# tests/tutorial.sh DEV.v32 -- the scripted player has to get through all ten lessons and the tour of the screen
cd "$(dirname "$0")/.."
python3 tests/patch.py "$1" obj/tut.v32 99 4 77
n=$(v32sim -r -q --turbo --max-frames=9000 --dump=1@d_done obj/tut.v32 </dev/null 2>/dev/null | tail -1)
[ "$n" = 1 ] && echo "tutorial: every lesson can be done" || { echo "tutorial: FAILED (d_done $n)"; exit 1; }

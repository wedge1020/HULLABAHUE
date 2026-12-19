#!/bin/sh
# tests/run.sh -- everything that can be checked without a person. Takes about fifteen minutes.
set -e
cd "$(dirname "$0")/.."
python3 tools/lang.py
python3 tests/rules.py
python3 tests/solutions.py
${V32TONE:-v32tone} check src/hullabahue.tone | grep -iE "drift|loud" && exit 1 || echo "music: no drift, no overload"
tests/build.sh dev 987651 987652 987653
python3 tests/puzzles.py obj/dev.v32
python3 tests/buttons.py obj/dev.v32
tests/tutorial.sh obj/dev.v32
tests/heap.sh obj/dev.v32
tests/bot.sh obj/dev.v32 2
python3 tests/card.py bin/HULLABAHUE.v32

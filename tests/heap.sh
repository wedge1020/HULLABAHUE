#!/bin/sh
# tests/heap.sh DEV.v32 -- a level, the tutorial, an endless game and a duel, 4000 frames each: the heap must stay as it is
cd "$(dirname "$0")/.."; bad=0
for s in 3 99 100 101; do
  python3 tests/patch.py "$1" obj/heap.v32 $s 2 77
  n=$(v32sim -r -q --turbo --max-frames=4000 --heap obj/heap.v32 </dev/null 2>&1 | grep 'HEAP F' | awk 'NR>15{print $3}' | sort -u | wc -l)
  [ "$n" = 1 ] && echo "switch $s: heap does not move" || { echo "switch $s: heap moved ($n values)"; bad=1; }
done
exit $bad

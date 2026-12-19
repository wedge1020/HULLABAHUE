#!/bin/sh
# tests/bot.sh DEV.v32 BOT [STAGES] -- the computer player plays each stage; prints how it went
cd "$(dirname "$0")/.."; C=$1; B=$2; shift 2; bad=0
for s in ${*:-1 2 3 4 6 7 8 9 11 12 13 14 16 17 18 19 21 22 23 24}; do
  python3 tests/patch.py $C obj/bot$s.v32 $s $B $((s*37+${SEED:-5}))
  set -- $(v32sim -r -q -x --turbo --max-frames=${FRAMES:-9000} --dump=1@d_first --dump=1@d_pieces --dump=1@d_best --dump=1@d_fails --dump=1@d_rank --frame-stats=obj/fs$s.csv obj/bot$s.v32 </dev/null 2>obj/bot$s.err | tail -5)
  if grep -q "system error" obj/bot$s.err; then echo "stage $s: CRASHED $(grep 'system error' obj/bot$s.err)"; bad=1
  else echo "stage $(((s-1)/5+1))-$(((s-1)%5+1)): cleared after $(($1/60)) s, $2 pairs, best chain $3, $4 lost tanks, medal $((4-$5))   $(grep -o 'cpu.cycles.*' obj/bot$s.err | awk '{printf "cpu %d%% max %d%%", $2/2500, $5/2500}') $(grep -o 'gpu.pixels.*' obj/bot$s.err | awk '{printf "gpu %d%% max %d%%", $2/20736, $6/20736}')"; fi
  rm -f obj/bot$s.*
done
exit $bad

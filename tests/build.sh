#!/bin/sh
# tests/build.sh NAME [STAGE BOT SEED] -- builds obj/NAME.v32 with the given dev switches.
# V32LUA, V32OPT, V32AS name the tools (default: on the PATH). NOOPT=1 skips v32opt.
set -e
cd "$(dirname "$0")/.."; N=$1; D=obj/$N.d; rm -rf "$D"; mkdir -p "$D/src"
cp src/*.lua src/*.tone "$D/src/"; ln -s ../../art "$D/art"
printf 'DEV_STAGE = %s\nDEV_BOT = %s\nDEV_SEED = %s\n' "${2:-0}" "${3:-0}" "${4:-0}" > "$D/src/dev.lua"
${V32LUA:-v32lua} --no-build-scripts $LUAFLAGS -o "$D/$N.asm" "$D/src/main.lua"
if [ -z "$NOOPT" ]; then cp "$D/$N.asm" "$D/$N.O0.asm"; ${V32OPT:-v32opt} -L lua -O3 -fint-assume-no-tag-wrap "$D/$N.O0.asm" -o "$D/$N.asm"; fi
${V32AS:-v32as} -g -o "$D/$N.vbin" "$D/$N.asm"
python3 tools/mkrom.py "$D/$N.xml" "obj/$N.v32"
for e in vbin.debug asm.sym vbin.vars; do [ -f "$D/$N.$e" ] && cp "$D/$N.$e" "obj/$N.$e"; done; cp "$D/$N.asm" "obj/$N.asm"

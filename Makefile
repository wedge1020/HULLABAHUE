# HULLABAHUE -- needs v32lua 20261219-dev or newer, v32as, png2vircon and
# packrom on the PATH; v32opt 20261214-dev or newer for the optimized cartridge.
#
#   make            bin/HULLABAHUE.v32 (through v32opt; the optimizer takes a minute or two)
#   make plain      bin/hullabahue-plain.v32, without v32opt (quick, for trying changes)
#   make art        draw the textures again (Python 3 with Pillow and numpy)
#   make text       the texts in three languages, checked for size (after make art)
#   make music      the songs, from tools/compose.py
#   make boards     new puzzle boards (gcc; a few minutes)
#   make wav        the music and effects as WAV files in obj/wav
#   make test       the checks that need v32sim and v32as (tests/README.md)
#   make archive    ../hullabahue-project-$(DATE).zip

V32LUA     ?= v32lua
V32OPT     ?= v32opt
V32TONE    ?= v32tone
ASSEMBLER  ?= v32as
PACKROM    ?= packrom
PNG2VIRCON ?= png2vircon
OPTFLAGS   ?= -L lua -O3 -fint-assume-no-tag-wrap
DATE       ?= $(shell date +%Y%m%d)

TEX  = sheet back
VTEX = $(TEX:%=obj/%.vtex)
SRC  = $(wildcard src/*.lua) src/hullabahue.tone

.PHONY: all plain boards art text music wav test archive clean
all: bin/HULLABAHUE.v32
plain: bin/hullabahue-plain.v32

# one compile writes the assembly, both XML files and the synth's wave sounds
obj/hullabahue.asm: $(SRC)
	@mkdir -p obj bin
	$(V32LUA) --no-build-scripts -o $@ src/main.lua
obj/hullabahueOpt.asm: obj/hullabahue.asm
	$(V32OPT) $(OPTFLAGS) $< -o $@
obj/%.vbin: obj/%.asm
	$(ASSEMBLER) -o $@ $<
obj/%.vtex: art/%.png
	@mkdir -p obj
	$(PNG2VIRCON) $< -o $@
bin/HULLABAHUE.v32: obj/hullabahueOpt.vbin $(VTEX)
	$(PACKROM) obj/hullabahueOpt.xml -o $@
bin/hullabahue-plain.v32: obj/hullabahue.vbin $(VTEX)
	$(PACKROM) obj/hullabahue.xml -o $@

boards:
	python3 tools/make_boards.py
art:
	python3 tools/gen_art.py
text:
	python3 tools/lang.py
music:
	python3 tools/compose.py
wav:
	@mkdir -p obj/wav
	for s in title skip cruise breeze island tiptoe ponder duel rush clear over burst paint star clink pick win bad; do $(V32TONE) render src/hullabahue.tone $$s obj/wav/$$s.wav; done
test:
	tests/run.sh
archive:
	cd .. && rm -f HULLABAHUE-project-$(DATE).zip && zip -qr HULLABAHUE-project-$(DATE).zip HULLABAHUE.git -x 'HULLABAHUE.git/obj/*' 'HULLABAHUE.git/*/__pycache__/*' 'HULLABAHUE.git/bin/*' 'HULLABAHUE.git/.git/*'
clean:
	rm -rf obj bin/*.v32

# Tests

`tests/run.sh` runs all of it (v32lua, v32opt, v32as, v32sim, v32tone, gcc, Python 3 with Pillow).

- `tools/lang.py`: every text in all three languages fits the place it is drawn in.
- `rules.py`: the Lua rules and the C rules on 400 random tanks; every cell must agree.
- `solutions.py`: plays every line of all 15 puzzle boards with the C rules; each can be won.
- `puzzles.py DEV.v32`: plays one winning line of each board in the cartridge, through the gamepad.
- `bot.sh DEV.v32 LEVEL [STAGES]`: the computer player plays the 20 normal stages; prints time, pairs used, lost tanks, the medal and the CPU and GPU load. Fails if a cartridge crashes.
- `buttons.py DEV.v32`: a button that closes one screen does not act on the next (B before a level leads to level select; START does not pause what it starts).
- `tutorial.sh DEV.v32`: a scripted player does all ten lessons and the tour of the screen.
- `heap.sh DEV.v32`: the heap pointer must not move once the title is up.
- `card.py CART.v32`: run it on the real cartridge (`bin/HULLABAHUE.v32`). A blank card gets the save with the chosen language, another game's card is not written, the music picked in the pause menu is saved, and the last puzzle leads to the ending.

`build.sh dev 987651 987652 987653` builds one cartridge with markers in place of the switches of `src/dev.lua`; `patch.py` sets them, so a test needs no new build. `tools/mkrom.py` stands in for png2vircon and packrom here.
`tools/sim.c` plays thousands of games of one mix in a second, to see how hard it is before it becomes a stage.

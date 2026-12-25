# HULLABAHUE

[![The title screen: HULLABAHUE in rainbow letters above the menu](screenshots/title.png)](https://wedge1020.github.io/HULLABAHUE/)

**[Play it in your browser](https://wedge1020.github.io/HULLABAHUE/)**, with nothing to install.

A  falling-pair color  game for  the [Vircon32](https://www.vircon32.com)
fantasy console, written in Lua with  v32lua, music by V32SYNTH. Pairs of
cut gems fall into a tank. Three of a color burst, the burst splashes its
color over the gems beside it, and with luck they burst too.

Version 20261219-dev. English, Spanish and  French: the first start asks,
and OPTIONS changes it.

## Screenshots

| | |
|---|---|
| ![A pair of yellow gems falls; outlines show where it will land](screenshots/level.png) | ![The words CHAIN 2 over a star's beams](screenshots/chain.png) |
| A level: the outlines show where the pair will land | A chain: the new colors burst as well |
| ![A star clears a row and a column with beams of light](screenshots/star.png) | ![A puzzle board with the last pair falling](screenshots/puzzle.png) |
| A star clears its row and its column | A puzzle: a few pairs to empty the tank |
| ![Two tanks side by side, one filled with glass](screenshots/duel.png) | ![Lesson 10 of the tutorial, about ink](screenshots/tutorial.png) |
| A duel: bursts send glass to the other tank | The tutorial: ten lessons, one task each |

![The first page of HOW TO PLAY: the color wheel and what mixes into what](screenshots/colors.png)

## The rules

1. **Match.** Three or more touching gems of one color burst.
2. **Splash.** A burst colors every group of gems beside it. Red on yellow makes orange, yellow on blue makes green, blue on red makes purple.
3. **Chain.** When the new colors match, they burst as well. Each step of a chain is worth more.
4. **Star.** A gem that gets all three basic colors becomes a star. A burst beside a star sets it off: it clears its row and its column, and any star in the way goes off as well.
5. **Glass** has no color yet. It takes the color of the first burst beside it.
6. **Ink** takes no color. Only a star can clear it.

Inside there  is one  rule: a  gem is  a set  of basic  colors (1  red, 2
yellow, 4 blue), a splash adds to the set, and 7 is a star.

Every color has  its own shape (red round, yellow  triangle, blue square,
orange hexagon, green triangle on its  tip, purple diamond shape), so the
game does not depend on telling colors apart.

| | |
|---|---|
| left / right | move |
| A / B | turn the pair |
| down / up | fall faster / drop it now |
| X | in a puzzle: start the board again |
| START | pause |

While a pair falls,  its outline shows where it will  land, the gems that
would burst blink,  and the gems that  would change show a  spot of their
new color.  OPTIONS can turn this  off (Preview), and has  RELAXED, where
nothing falls until you press down or up.

The pause menu  also picks the music: AUTOMATIC gives  each level its own
song, any other choice stays until it is changed back (it is saved on the
memory card).

## Modes

- **PLAY**: 25 levels in five groups. Each asks for something else: gems of some colors, chains, stars, colored glass. Fewer pairs win a better medal (gold, silver, bronze). Every fifth level is a puzzle: three boards, a few pairs each, to be left empty.
- **TUTORIAL**: ten short lessons, each with one task in a prepared tank (moving, turning, bursting, mixing, the three mixes, chains, making and using a star, glass, ink), then a tour of what the screen shows.
- **ENDLESS**: one tank, level after level, faster and faster.
- **DUEL**: two players with gamepads 1 and 2, or against the computer at three strengths; best of three. Bursts, chains and stars send glass (and a little ink) to the other tank.
- **HOW TO PLAY**: eight pages. The first is about the colors, the next six show one rule each while the tank beside the text plays it, the last has the buttons.

| Group | New | Song |
|---|---|---|
| 1 Colors | three colors and what they make | skip |
| 2 Stars | making stars on purpose | cruise |
| 3 Glass | glass, some of it there from the start | breeze |
| 4 Six colors | mixed colors fall too | island |
| 5 Ink | ink | tiptoe |

## Build

    make          # bin/HULLABAHUE.v32
    make plain    # bin/hullabahue-plain.v32, without v32opt

Needs v32lua 20261219-dev or newer (the soft waves `epiano` to `choir` of
V32SYNTH,  and  `cond  and  x  or  y` with  a  float  in  integer  mode),
`png2vircon`, `packrom` and `v32as` (the stock `assemble` refuses the
accented letters of the texts, which are characters 1 to 31); `make` also
needs v32opt 20261214-dev or newer, which takes a few minutes on this
program. The textures, texts, songs and boards are already made.

## Change it

| To change | Edit | Then |
|---|---|---|
| levels, goals, pieces, lessons, duel mixes, levels of endless | `src/stages.lua` | |
| any text, or add a language | `tools/lang.py` | `make text` (it says when a text does not fit) |
| how hard a mix is | `tools/sim.c` plays thousands of games of it | |
| the puzzle boards | `tools/solve.c` (what a board must hold) | `make boards` |
| the look | `tools/gen_art.py` | `make art`, `make text` |
| the songs | `tools/compose.py` | `make music`, `make wav` to listen |
| the effects | `tools/effects.tone` | `make music` |
| the rules | `src/rules.lua` **and** `tools/rules.h` | `tests/rules.py` compares them |

## How it is built

- **V32SYNTH** for nine songs, two jingles and the effects. The songs run 141 to 186 seconds before they repeat and stay in the middle and low range. The game plays along: each burst adds a note of the running song's key, higher with every chain (`chime` in `draw.lua`). The synth steps once a frame, so counting the tempo along gives the beat, and the lamps, the rays and the title letters move on it.
- **Integer mode** (`--#int`): board, positions and scores are whole numbers; only scales and angles are floats.
- **No garbage collection.** All tables are made before the title screen and numbers are drawn digit by digit, so no string is ever built and the heap does not grow (`tests/heap.sh`).
- **Languages.** `src/lang.lua` is written by `tools/lang.py`: one table of texts for each language, and a constant for each text. The accented letters sit in the fonts at characters 1 to 31.
- **Light** is additive blending of white sprites tinted on the way. Two textures: one 1024 x 1024 sheet, and the backdrop.
- `rules.lua` (what bursts), `play.lua` (the tank and its effects), `bot.lua` (the computer player), `tutorial.lua` (lessons, tour, how to play), `screens.lua` (everything else around it), `save.lua` (memory card: a card that holds another game's save is never written). A save of version 0.1 is started anew, because the levels are different ones.

## Fonts

The textures contain glyphs of Poppins and Anton (both SIL Open Font License 1.1).

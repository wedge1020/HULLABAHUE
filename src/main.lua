--#title "HULLABAHUE"
--#version "0.3"
--#no-diff-opt-title
--#int
--#tone snd "hullabahue.tone"
--#texture T_S "../art/sheet.png"
--#texture T_B "../art/back.png"
--
-- HULLABAHUE: pairs of gems fall into a tank. Three of a color burst, and a
-- burst splashes its color over the gems beside it.
--
-- Integer mode: the board, the scores and the positions are whole numbers; the
-- few scales and angles are floats where they are used.
-- No garbage collection: every table is made before the title screen and no
-- string is built afterwards, so there is nothing to collect (tests/heap.sh).
--#include "dev.lua"
--#include "atlas.lua"
--#include "lang.lua"
--#include "draw.lua"
--#include "rules.lua"
--#include "stages.lua"
--#include "boards.lua"
--#include "play.lua"
--#include "bot.lua"
--#include "save.lua"
--#include "screens.lua"
--#include "tutorial.lua"

-- read by the tests
d_done, d_rank, d_first, d_pieces, d_best, d_fails = 0, 0, 0, 0, 0, 0

function main()
    draw_init()
    rules_init()
    load_card()
    L = LANG[o_lang + 1]
    synth.volume(o_music, "music")
    synth.volume(o_sfx, "sfx")
    ioports.gpu.blending("alpha")
    if DEV_SEED ~= 0 then rng = DEV_SEED end
    if DEV_STAGE == 100 then
        while true do play_endless() end
    elseif DEV_STAGE == 99 then
        tutorial()
        d_done = 1
    elseif DEV_STAGE > 100 then
        while true do play_duel(DEV_STAGE - 100, DEV_BOT, (DEV_BOT ~= 0) and DEV_BOT or 2, false) end
    elseif DEV_STAGE > 0 then
        local s = DEV_STAGE
        while s <= 25 do
            local f = stage(s)
            d_done = d_done + 1
            if d_done == 1 then d_rank = f end
            if DEV_BOT ~= 0 then s = s + ((s % 5 == 4) and 2 or 1) end
        end
    end
    if firstrun then pickLanguage() end
    while true do titlescreen() end
end

-- save.lua: the memory card. Only a blank card or one of our own is ever written.
stars = {}                               -- medals, level by level: 3 gold, 2 silver, 1 bronze
for i = 1, 25 do stars[i] = 0 end        -- 0: not cleared
hiscore = 0
o_speed = 1                              -- 0 chill, 1 normal, 2 brisk
o_music = 12
o_sfx = 15
o_help = 1                               -- show what a landing would do
o_lang = 0                               -- 0 English, 1 Spanish, 2 French
o_song = 0                               -- 0: each level plays its own song, 1 to 9: always this one
tutdone = 0                              -- the tutorial has been played
firstrun = true                          -- no settings on the card yet: ask for the language
card = 0                                 -- 0 none, 1 ours or blank, 2 another game's
savedirty = false
SAVEID = "HULLABAHUE"
SAVEVER = 5502

function load_card()
    if not ioports.mem.connected then return end
    local t = memcard.title()
    local blank, ours = true, true
    for i = 1, 20 do if t[i] ~= 0 then blank = false end end
    for i = 1, #SAVEID do if t[i] ~= SAVEID:byte(i) then ours = false end end
    if not blank and not ours then card = 2; return end
    card = 1
    if ours and memcard.load(0) == SAVEVER then
        for i = 1, 25 do stars[i] = memcard.load(i) end
        hiscore = memcard.load(30)
        o_speed = memcard.load(31)
        o_music = memcard.load(32)
        o_sfx = memcard.load(33)
        o_help = memcard.load(34)
        o_lang = memcard.load(35)
        tutdone = memcard.load(36)
        o_song = memcard.load(37)               -- 0 on a card of version 0.2
        if o_song < 0 or o_song > 9 then o_song = 0 end
        firstrun = false
    end
end

function save_card()
    savedirty = false
    if card ~= 1 or DEV_BOT ~= 0 then return end
    memcard.title(SAVEID)
    for i = 1, 25 do memcard.save(stars[i], i) end
    memcard.save(hiscore, 30)
    memcard.save(o_speed, 31)
    memcard.save(o_music, 32)
    memcard.save(o_sfx, 33)
    memcard.save(o_help, 34)
    memcard.save(o_lang, 35)
    memcard.save(tutdone, 36)
    memcard.save(o_song, 37)
    memcard.save(SAVEVER, 0)
end

-- tutorial.lua: ten lessons on prepared tanks, a tour of the screen, and HOW TO PLAY with live demonstrations.

function setlesson(T, n)
    starttank(T, LSQ[n], 0, 1)
    T.queue = LSQ[n]
    T.qpos = 0
    T.qlen = #LSQ[n]
    T.air = 0
    for i = 1, 24 do T.g[NC - 24 + i] = LSB[n][i] end
    links(T)
    nextpair(T)
    for i = 1, 40 do xbag[i] = 0 end
    for i = 1, T.qlen do xbag[i] = LSQ[n][i] end
    for i = 1, 24 do local k = LSB[n][i]; xbag[i + 16] = (k < STAR) and k or 0 end
    setwheel(xbag)
    gn = 0
end

function lessondone(T, n)
    local c, k = LSC[n], LSK[n]
    if c == 101 then return T.pieces >= k end
    if c == 102 then return T.up >= k end
    if c > 20 then return T.pn[c - 20] >= k end
    return T.made[c] >= k
end

-- a + b = c, with gems
function mixline(a, b, c, x, y)
    gemat(a, x, y, 0)
    gemat(b, x + 40, y, 3)
    gemat(c, x + 80, y, 6)
    tint(C_WHITE)
    text(2, x + 14, y - 14, "+")
    text(2, x + 54, y - 14, "=")
    plain()
end

-- what goes with lesson n, under its text
function lessonart(n, x, y)
    if n == 4 then mixline(1, 2, 3, x - 40, y)
    elseif n == 5 then
        mixline(1, 2, 3, x - 168, y)
        mixline(2, 4, 6, x - 40, y)
        mixline(1, 4, 5, x + 88, y)
    elseif n == 6 then picture(1, x, y)
    elseif n == 7 then mixline(3, 4, 7, x - 168, y); mixline(6, 1, 7, x - 40, y); mixline(5, 2, 7, x + 88, y)
    elseif n == 8 then picture(3, x, y)
    elseif n == 9 then picture(4, x, y)
    elseif n == 10 then picture(5, x, y)
    elseif n == 1 then                                   -- the pair walks left and right, then comes down
        local t = now % 150
        local dx = 0
        local dy = -18
        if t < 30 then dx = -30 elseif t < 60 then dx = 0 elseif t < 90 then dx = 30 else dx = 30; dy = (t - 90) * 2 - 18 end
        if dy > 18 then dy = 18 end
        gemat(1, x - 15 + dx, y + dy, 0)
        gemat(4, x + 15 + dx, y + dy, 0)
    elseif n == 2 then                                   -- the four ways a pair can stand
        gemat(1, x - 144, y, 0); gemat(2, x - 114, y, 0)
        gemat(1, x - 36, y - 15, 0); gemat(2, x - 36, y + 15, 0)
        gemat(2, x + 24, y, 0); gemat(1, x + 54, y, 0)
        gemat(2, x + 132, y - 15, 0); gemat(1, x + 132, y + 15, 0)
        tint(C_GOLD)
        put(I_ARROW, x - 80, y - 8); put(I_ARROW, x - 10, y - 8); put(I_ARROW, x + 90, y - 8)
        plain()
    elseif n == 3 then for i = 1, 3 do gemat(1, x - 110 + i * 30, y, i); gemat(4, x + 70, y - 60 + i * 30, i) end end
end

-- one lesson; returns 1 on to the next, 3 out
function lesson(n)
    local T = T1
    duel = false
    endless = false
    T.ox = 26
    T.bot = (DEV_BOT ~= 0) and 4 or 0
    script = LSS[n]
    light(n % 6 + 1)
    while true do
        clearfx()
        setlesson(T, n)
        local state, t = 0, 0                           -- 0 playing, 1 done, 2 not yet
        while true do
            local p = PX[1]
            t = t + 1
            if state ~= 1 then steptank(T, p) end
            if state == 0 and (T.ph == F_DONE or T.ph == F_LOST or (T.ph == F_REST and T.t == 2)) then
                if lessondone(T, n) then state = 1; t = 0; synth.sfx(snd.win); T.glow = 90; for i = 1, 5 do explode(116, 120, i, 7) end
                elseif T.ph ~= F_REST then state = 2; t = 0; synth.sfx(snd.bad) end
            end
            backdrop((n - 1) / 2 + 1)
            -- where the pair has to go
            local aim = n > 2 and state == 0 and T.ph == F_FALL
            drawtank(T)
            if aim then
                local s = LSS[n]
                fill(T.ox + s[1] * 30, TOP, 30, 330, rgb(255, 255, 255, 14 + pulse / 12))
                tint(C_GOLD)
                put(I_DOWN, T.ox + s[1] * 30 + 15, TOP + 190 - pulse / 16)
                plain()
            end
            drawfx()
            box(226, 6, 406, 350)
            tint(C_DIM)
            text(0, num(0, text(0, 246, 16, L[S_LESSON]), 16, n), 16, " / 10")
            local s = L[S_LT1 + n * 3 - 3]
            showword(246 + width(3, s) * 33 / 100, 56, 66, s, tick)
            tint(C_CREAM)
            para(246, 82, L[S_LX1 + n * 3 - 3], 368)
            plain()
            lessonart(n, 429, (n == 3) and 212 or 202)
            box(236, (n == 3) and 264 or 240, 386, (n == 3) and 82 or 106)
            local y = (n == 3) and 270 or 250
            if state == 0 then
                tint(C_GOLD)
                text(0, 256, y, L[S_TASK])
                put(I_ARROW, 250 + pulse / 80, y + 26)
                tint(C_WHITE)
                para(272, y + 22, L[S_LK1 + n * 3 - 3], 336)
            elseif state == 1 then
                tint(C_MINT)
                text(2, 256, y, L[S_GOODJOB])
                tint(C_GOLD)
                if pulse > 40 then text(0, 256, y + 32, L[(n < LSN) and S_F_LESSON or S_F_CONT]) end
            else
                tint(C_GOLD)
                text(2, 256, y, L[S_NOTYET])
            end
            plain()
            frame()
            if state == 1 and t > 20 and (PX[1].a == 1 or PX[1].st == 1 or DEV_BOT ~= 0) then PX[1].a = 2; PX[1].st = 2; return 1 end
            if state == 2 and t > 90 then break end
            if PX[1].st == 1 then
                frame()
                local c = pause(L[S_SKIPLESSON])
                if c > 1 then frame(); return (c == 2) and 1 or 3 end
                frame()
            end
        end
    end
end

-- the parts of the screen, one after the other, on the first level's screen
TX, TY, TW, TH = { 427, 427, 427, 1, 214 }, { 116, 6, 244, 6, 0 }, { 212, 212, 212, 212, 212 }, { 122, 104, 104, 216, 358 }
function tour()
    local T = T1
    T.ox = 230
    T.bot = 0
    clearfx()
    setwheel(SB[1])
    starttank(T, SB[1], 0, 1)
    nextpair(T)
    setgoals(1)
    T.made[1] = 6
    T.made[2] = 3
    T.pieces = 7
    T.best = 2
    for i = 1, 24 do T.g[NC - 24 + i] = SXB[3][i] end
    links(T)
    local n = 1
    local e = 0                                           -- where the text ended a frame ago: the box follows it
    while n <= 5 do
        backdrop(1)
        T.high = (n == 5) and 9 or 0
        hud(T, 1)
        drawtank(T)
        local x, y, w, h = TX[n], TY[n], TW[n], TH[n]
        local c = fade(C_GOLD, 120 + pulse / 2)
        fill(x, y, w, 4, c); fill(x, y + h - 4, w, 4, c); fill(x, y, 4, h, c); fill(x + w - 4, y, 4, h, c)
        local bx, bw = 60, 340
        if n == 4 then bx = 226 end
        if n == 5 then bx = 2; bw = 208 end
        local by = 110
        local shown = e > 0
        if shown then box(bx, by, bw, e + 38 - by) end
        tint((e > 0) and C_CREAM or 0)
        e = para(bx + 18, by + 14, L[S_TOUR1 + n - 1], bw - 34)
        if shown then tint(C_GOLD) end
        text(0, bx + 18, e + 6, L[S_F_CONT])
        plain()
        frame()
        if PX[1].a == 1 or PX[1].st == 1 or DEV_BOT ~= 0 then n = n + 1; e = 0; synth.sfx(snd.pick) end
        if PX[1].b == 1 and n > 1 then n = n - 1; e = 0; synth.sfx(snd.move) end
    end
    T.high = 0
end

function tutorial()
    levelsong(SONG_PONDER)
    for n = 1, LSN do
        if lesson(n) == 3 then frame(); return end
    end
    tour()
    tutdone = 1
    m_cur = 1
    savedirty = false
    save_card()
    local t = 0
    clearfx()
    while true do
        t = t + 1
        backdrop(1)
        if t % 14 == 0 and t < 300 then local q = rand(6) + 1; local u, v = 60 + rand(520), 30 + rand(60); ring(u, v, q); explode(u, v, q, 7) end
        drawfx()
        sign(104)
        showword(320, 142, 80, L[S_H_TUTDONE], t)
        tint(C_CREAM)
        para(320, 178, L[S_TUTDONE], 390, true)
        tint(C_GOLD)
        if pulse > 40 then ctext(0, 320, 226, L[S_F_CONT]) end
        plain()
        frame()
        if t > 20 and (PX[1].a == 1 or PX[1].st == 1 or DEV_BOT ~= 0) then PX[1].a = 2; return end
    end
end

-- ---- how to play: eight pages. Pages 2 to 7 play a demonstration over and over --------------
HDEMO = { 0, 3, 4, 11, 12, 9, 10, 0 }
function howto()
    local T = T1
    local n, shown, t = 1, 0, 0
    duel = false
    endless = false
    while true do
        local p = PX[1]
        if rep(p.l) and n > 1 then n = n - 1; synth.sfx(snd.move) end
        if (rep(p.r) or p.a == 1) and n < 8 then n = n + 1; synth.sfx(snd.move) end
        local demo = HDEMO[n]
        if shown ~= n then
            shown = n
            clearfx()
            t = 0
            if demo == 0 then setwheel(VB[1]) else T.ox = 26; T.bot = 4; script = LSS[demo]; setlesson(T, demo) end
        end
        backdrop((n - 1) % 5 + 1)
        local s = L[(n == 1) and S_HT1 or (n == 8) and S_HT8 or S_HT1 + n * 2 - 2]
        if demo > 0 then
            -- stop once the point is made, show the result for a while, start again
            if T.ph == F_DONE or (T.ph == F_REST and T.t == 2 and lessondone(T, demo)) then t = t + 1 end
            if t == 0 then steptank(T, p) elseif t > 100 then t = 0; setlesson(T, demo) end
            drawtank(T)
            drawfx()
            box(226, 6, 406, 316)
            showword(246 + width(3, s) * 33 / 100, 44, 66, s, tick)
            tint(C_CREAM)
            para(246, 76, L[S_HX1 + n * 2 - 2], 368)
            plain()
            if n == 3 then mixline(1, 2, 3, 261, 262); mixline(2, 4, 6, 389, 262); mixline(1, 4, 5, 517, 262)
            elseif n == 2 then lessonart(3, 429, 240)
            elseif n == 4 then                           -- a mixed color beside one of its own two
                for i = 1, 6 do
                    local k = (i < 3) and 3 or (i < 5) and 6 or 5
                    local b = (i == 1 or i == 5) and 1 or (i == 2 or i == 3) and 2 or 4
                    local x, y = 285 + (i - 1) % 3 * 130, 216 + (i - 1) / 3 * 44
                    gemat(k, x, y, 0)
                    gemat(b, x + 30, y, 0)
                end
            elseif n == 6 then picture(4, 429, 262)
            elseif n == 7 then picture(5, 429, 240)
            elseif n == 5 then mixline(3, 4, 7, 261, 262); mixline(6, 1, 7, 389, 262); mixline(5, 2, 7, 517, 262) end
        elseif n == 1 then
            wheel(118, 168)
            box(236, 60, 392, 258)
            heading(s)
            tint(C_CREAM)
            para(256, 74, L[S_HX1], 354)
            plain()
            mixline(1, 2, 3, 264, 248); mixline(2, 4, 6, 392, 248); mixline(1, 4, 5, 520, 248)
            gemat(1, 340, 290, 0); gemat(2, 388, 290, 2); gemat(4, 436, 290, 4); gemat(7, 484, 290, 6)
            tint(C_WHITE)
            text(2, 358, 276, "+"); text(2, 406, 276, "+"); text(2, 454, 276, "=")
        else
            box(60, 58, 520, 256)
            heading(s)
            for i = 1, 6 do
                tint(C_GOLD)
                text(2, 84, 42 + i * 38, L[S_B1 + i * 2 - 2])
                tint(C_CREAM)
                text(0, 290, 46 + i * 38, L[S_B1X + i * 2 - 2])
            end
        end
        for i = 1, 8 do tint((i == n) and C_GOLD or 0xFF805868); putz(I_DOT, 496 + i * 14, 22, (i == n) and 130 or 90) end
        tint(C_GOLD)
        if demo > 0 then text(0, 246, 331, L[S_F_PAGES]) else ctext(0, 320, 334, L[S_F_PAGES]) end
        plain()
        frame()
        if p.b == 1 or p.st == 1 then clearfx(); return end
    end
end

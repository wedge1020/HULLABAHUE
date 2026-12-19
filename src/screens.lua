-- screens.lua: everything around the tank. Each screen is a function with its own loop.

m_cur = 1                                              -- the line of the title menu; a new player starts on TUTORIAL

-- ---- the color wheel: each mixed color sits between the two it is made of --------
WX = { 0, 64, 64, -64, -64, 0, 0 }
WY = { -74, 37, -37, 37, -37, 74, 0 }
wx, wy = { 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0 }
on = cells()                                           -- kinds that can turn up in this stage
function setwheel(bag)
    local all = 0
    for i = 1, 9 do on[i] = 0 end
    for i = 1, #bag do if bag[i] < STAR then all = all | bag[i] end end
    for i = 1, 7 do if i & all == i then on[i] = 1 end end
end

function wheel(x, y)
    put(I_WHEEL, x - 106, y - 108)
    -- the rim: dots run from each plain color towards the mixed ones
    for i = 0, 2 do
        local k = 1 << i
        for j = 3, 6 do
            if j ~= 4 and j & k ~= 0 then
                local lit = on[k] == 1 and on[j] == 1
                ioports.gpu.multiply = lit and GC[k] or 0xFF603C48
                for s = 1, 3 do
                    local f = (s * 64 + (lit and (tick * 2) % 64 or 0)) % 256
                    if f > 70 and f < 190 then put(I_DOT, x + (WX[k] * (256 - f) + WX[j] * f) / 256, y + (WY[k] * (256 - f) + WY[j] * f) / 256) end
                end
            end
        end
    end
    plain()
    for k = 1, 7 do
        local t = wh[k]
        local px, py = x + WX[k], y + WY[k]
        if t > 0 then
            wh[k] = t - 1
            adds()
            ioports.gpu.multiply = fade(GC[k], t * 6)
            putz(I_GLOW, px, py, 190)
            norm()
        end
        if on[k] == 1 then
            if k == STAR then ioports.gpu.multiply = starhue(0) end
            if t > 0 then putz(MGEM + k, px, py, 100 + t / 2) else put(MGEM + k, px, py) end
            plain()
        else
            ioports.gpu.multiply = 0x30FFFFFF
            put(MGEM + k, px, py)
            plain()
        end
    end
end

-- ---- a row of gems that shows one idea, over and over ------------------------------
pict = 0
function picture(l, x, y)
    local a, b = LA[l], LB[l]
    local t = tick % 170
    pict = t
    for i = 1, 6 do
        local p, q = a[i], b[i]
        local gx = x + i * 30 - 105
        if p ~= 0 then
            if t < 60 or (p == q and t < 150) then gemat(p, gx, y, i)
            elseif t < 76 then
                if q == 0 then putz(GEM + p, gx, y, 100 + t - 60); adds(); ioports.gpu.multiply = rgb(255, 255, 255, (t - 60) * 15); putz(WGEM + p, gx, y, 100 + t - 60); norm()
                else gemat(p, gx, y, i) end
            elseif q == 0 then
                if t < 92 then
                    adds()
                    ioports.gpu.multiply = fade(GC[p], (92 - t) * 15)
                    putz(I_GLOW, gx, y, 100)
                    putz(I_RING, gx, y, 20 + (t - 76) * 4)
                    norm()
                end
            else
                local at = 80 + i * 4
                if t < at then gemat(p, gx, y, i)
                elseif t < at + 10 then putz(GEM + q, gx, y, 130 - (t - at) * 3); adds(); ioports.gpu.multiply = rgb(255, 255, 255, 250 - (t - at) * 25); putz(WGEM + q, gx, y, 130); norm()
                elseif t < 150 then gemat(q, gx, y, i) end
            end
        end
    end
end

function plates()
    put(I_PLATE, 1, 230)
    put(I_PLATE, 427, 6)
    put(I_PLATE2, 427, 116)
    put(I_PLATE, 427, 244)
end

function goalicon(k, x, y)
    if k == ALL then gemsmall(1 + tick / 20 % 6, x, y)
    elseif k == CHAINS then gemsmall(1, x - 5, y); gemsmall(3, x + 6, y)
    elseif k == COLORED then gemsmall(GLASS, x - 5, y); gemsmall(4, x + 6, y)
    else gemsmall(k, x, y) end
end

-- which reminders this mix needs: splash, make a star, use a star, glass, ink
TIPS = { { 1, 2, 3, 1 }, { 1, 2, 3, 4 }, { 1, 2, 3, 5 } }
function settips(T, air, ink) T.tips = ink and 3 or air and 2 or 1 end

function hud(T, s)
    wheel(107, 114)
    plates()
    -- left, below: one reminder after the other
    local l = TIPS[T.tips][tick / 510 % 4 + 1]
    tint(C_GOLD)
    ctext(0, 107, 235, L[S_TIPT1 + l * 2 - 2])
    plain()
    picture(l, 107, 273)
    tint(C_CREAM)
    para(107, 293, L[S_TIPX1 + l * 2 - 2], 198, true)
    -- right, above: what comes next, the points, the best chain
    tint(C_DIM)
    text(0, 440, 11, L[S_NEXT])
    plain()
    if T.na ~= 0 then gemat(T.na, 456, 52, 0); gemat(T.nb, 486, 52, 4) end
    fill(437, 78, 192, 1, 0xFF804C5C)
    tint(C_DIM)
    if T.queue ~= nil then
        local x = 524
        plain()
        for i = T.qpos + 1, T.qlen, 2 do
            gemsmall(T.queue[i], x, 52)
            gemsmall(T.queue[i + 1], x + 22, 52)
            x = x + 54
        end
        tint(C_DIM)
        text(0, 440, 84, L[S_XAGAIN])
    else
        rtext(0, 628, 11, L[S_POINTS])
        text(0, 440, 84, L[S_BESTCHAIN])
        tint(C_GOLD)
        rnum(1, 628, 32, T.shown)
        rnum(0, 628, 84, T.best)
    end
    -- right, middle: the goals
    tint(C_DIM)
    if endless then
        text(0, 440, 121, L[S_ENDLESS])
        rtext(0, rnumw(0, 628, 121, elevel), 121, L[S_LEVEL])
    else
        if gn > 0 then text(0, 440, 121, L[S_GOALS]) end
        tint(C_CREAM)
        rtext(0, stagename(0, 628, 121, s), 121, L[(gn > 0) and S_LEVEL or S_PUZZLE])
    end
    if gn == 0 then
        tint(C_WHITE)
        para(440, 150, L[S_EMPTYIT], 188)
        tint(C_DIM)
        text(0, num(0, text(0, 440, 206, L[S_BOARD]), 206, xboard), 206, L[S_OF3])
    end
    for j = 1, gn do
        local y = 111 + j * 31
        local k = gm[j]
        local m, n = T.made[k], gc[j]
        plain()
        goalicon(k, 451, y + 12)
        local done = m >= n
        if m > n then m = n end
        tint(done and C_MINT or C_CREAM)
        text(0, 470, y, L[S_K1 + k - 1])
        local e = rnumw(0, 628, y, n) - width(0, "/")
        text(0, e, y, "/")
        rnum(0, e, y, m)
        fill(470, y + 20, 158, 6, 0xFF48283A)
        if m > 0 then
            fill(470, y + 20, 158 * m / n, 6, done and HUE[(tick + j * 9) % 60 + 1] or (k > 9) and C_GOLD or GC[k])
            fill(470, y + 20, 158 * m / n, 2, 0x60FFFFFF)
        end
    end
    plain()
    -- right, below: the pairs used, and the medal they still give
    tint(C_DIM)
    if endless then
        text(0, 440, 256, L[S_RECORD])
        tint(C_CREAM)
        rnum(0, 628, 256, hiscore)
        tint(C_DIM)
        text(0, 440, 286, L[S_BURSTED])
        tint(C_CREAM)
        rnum(0, 628, 286, egems + T.made[ALL])
    elseif gn > 0 then
        local m = rank(T, s)
        text(0, 440, 256, L[S_PAIRS])
        tint(C_CREAM)
        rnum(1, 628, 249, T.pieces)
        fill(437, 286, 192, 1, 0xFF804C5C)
        put(I_MED0 + m, 440, 302)
        tint(C_CREAM)
        local e = text(0, 470, 304, L[(m == 3) and S_M3 or (m == 2) and S_M2 or S_M1])
        if m > 1 then num(0, e, 304, (m == 3) and SQ[s] or SQ[s] * 3 / 2) end
    else
        put(I_MED3, 440, 252)
        tint(C_CREAM)
        para(468, 252, L[S_FIRSTTRY], 160)
    end
    plain()
end

function gemsmall(k, x, y)
    if k == STAR then ioports.gpu.multiply = starhue(0); put(SGEM + k, x, y); plain() else put(SGEM + k, x, y) end
end

-- medal for the pairs used so far: 3 gold, 2 silver, 1 bronze
function rank(T, s) return (T.pieces <= SQ[s]) and 3 or (T.pieces <= SQ[s] * 3 / 2) and 2 or 1 end


function rnumw(f, x, y, n) local w = nwidth(f, n); num(f, x - w, y, n); return x - w end

function stagewidth(f, s) return nwidth(f, (s - 1) / 5 + 1) + width(f, "-") + nwidth(f, (s - 1) % 5 + 1) end
function stagename(f, x, y, s)                    -- "3-2", right aligned; returns where it starts
    local w = rnumw(f, x, y, (s - 1) % 5 + 1) - width(f, "-")
    text(f, w, y, "-")
    return rnumw(f, w, y, (s - 1) / 5 + 1)
end

-- ---- dark panel with a headline, used over a frozen tank --------------------
function sign(y)                                       -- 440 x 150
    ioports.gpu.texture = T_B
    put(2, 100, y)
    ioports.gpu.texture = T_S
end
-- a button that closed one screen must not count in the next: 2 is "held since before"
function eat()
    for i = 1, 2 do
        local p = PX[i]
        p.a = 2; p.b = 2; p.x = 2; p.st = 2
    end
end
function panel(title, tall)                            -- tall: room for a medal, a sentence and the buttons
    fill(0, 0, 640, 360, 0x90180418)
    if tall then
        ioports.gpu.texture = T_B
        ioports.gpu.region = 2
        ioports.gpu.x = 100; ioports.gpu.y = 92; ioports.gpu.scaleX = 1.0; ioports.gpu.scaleY = 1.2
        ioports.gpu.draw("zoom")
        ioports.gpu.texture = T_S
        showword(320, 124, 70, title, tick)
    else
        sign(104)
        showword(320, 138, 70, title, tick)
    end
end

-- a short list to pick from; returns 1.. or 0 for B
function pick(y, a, b, c, cur)
    local n = (c ~= nil) and 3 or 2
    local p, p2 = PX[1], PX[2]
    if rep(p.u) then cur = (cur + n - 2) % n + 1; synth.sfx(snd.move) end
    if rep(p.d) then cur = cur % n + 1; synth.sfx(snd.move) end
    for i = 1, n do
        tint((i == cur) and C_CREAM or C_DIM)
        local s = (i == 1) and a or (i == 2) and b or c
        ctext(2, 320, y + i * 25 - 25, s)
        if i == cur then
            tint(C_GOLD)
            put(I_ARROW, 320 - width(2, s) / 2 - 22 + pulse / 80, y + i * 25 - 20)
        end
    end
    plain()
    return cur
end

-- ---- before and after a stage -----------------------------------------------

function intro(s)
    local t = 0
    while true do
        local p = PX[1]
        t = t + 1
        backdrop((s - 1) / 5 + 1)
        hud(T1, s)
        put(I_TANK, T1.ox - 16, 0)
        bulbs(T1, T1.ox)
        fill(0, 0, 640, 360, 0x90180418)
        box(90, 62, 460, 220)
        local a = L[(gn > 0) and S_LEVEL or S_PUZZLE]
        local w = width(2, a) + stagewidth(2, s)
        tint(C_GOLD)
        stagename(2, text(2, 320 - w / 2, 74, a) + stagewidth(2, s), 74, s)
        tint(C_CREAM)
        para(320, 110, L[S_LV1 + s - 1], 400, true)
        plain()
        for j = 1, gn do                               -- the goals: how many of what
            local x = 320 + (j * 2 - gn - 1) * 70
            local k = gm[j]
            local iw = (k == 11) and 44 or 30           -- icon and number together in the middle over the word
            local e = x - (iw + 8 + nwidth(2, gc[j])) / 2
            if k < 10 then gemat(k, e + iw / 2, 188, j) else goalicon(k, e + iw / 2, 188) end
            tint(C_WHITE)
            num(2, e + iw + 8, 175, gc[j])
            tint(C_DIM)
            ctext(0, x, 212, L[S_K1 + k - 1])
            plain()
        end
        tint(C_GOLD)
        if pulse > 40 then ctext(0, 320, 252, L[S_F_START]) end
        plain()
        frame()
        if t > 8 and (p.a == 1 or p.st == 1 or DEV_BOT ~= 0) then return true end
        if p.b == 1 then return false end
    end
end

function setgoals(s)
    local g = SG[s]
    gn = #g / 2
    for j = 1, gn do gm[j] = g[j * 2 - 1]; gc[j] = g[j * 2] end
end

function goalsmet(T)
    if gn == 0 then return false end
    for j = 1, gn do if T.made[gm[j]] < gc[j] then return false end end
    return true
end

function fallspeed(v)
    if o_speed == 0 then return 0 end
    if o_speed == 2 then return v * 3 / 5 end
    return v
end

xboard = 1
elevel = 1

function setboard(T, s, b)
    local x = (s / 5 - 1) * 3 + b
    starttank(T, XP[x], 0, 1)
    T.queue = XP[x]
    T.qpos = 0
    T.qlen = #XP[x]
    for i = 1, 24 do T.g[NC - 24 + i] = XB[x][i] end
    links(T)
    nextpair(T)
end

function left(T)
    local n = 0
    for i = 1, NC do if T.g[i] ~= 0 then n = n + 1 end end
    return n
end

-- returns 1 resume, 2 again, 3 leave. The second row picks the music, and plays it at once.
function pause(a)
    ioports.spu.cmd("pauseall")
    local cur = 1
    local live, changed = false, false                  -- live: the music is running, to hear the choice
    -- the game does not draw over itself: the dark picture goes on once
    fill(0, 0, 640, 360, 0x90180418)
    box(90, 92, 460, 182)
    fill(106, 104, 428, 158, 0xFF290A12)
    while true do
        if live then frame()
        else
            -- WAIT by hand: system.wait() would also move the music on
            __rawasm__("WAIT")
            tick = tick + 1
            readpad(1)
            readpad(2)
        end
        local p = PX[1]
        if rep(p.u) then cur = (cur + 2) % 4 + 1; synth.sfx(snd.move) end
        if rep(p.d) then cur = cur % 4 + 1; synth.sfx(snd.move) end
        local d = rep(p.l) and -1 or rep(p.r) and 1 or 0
        if cur == 2 then
            if p.a == 1 then d = 1 end
            if d ~= 0 then
                o_song = (o_song + 10 + d) % 10
                changed = true
                if not live then live = true; synth.stop(); ioports.spu.cmd("resumeall") end
                play((o_song > 0) and o_song or ownsong)
            end
        end
        fill(106, 104, 428, 158, 0xFF290A12)
        showword(320, 126, 70, L[S_H_PAUSED], tick)
        for i = 1, 4 do
            local y = 125 + i * 27
            local x, e
            tint((i == cur) and C_CREAM or C_DIM)
            if i == 2 then
                local v = L[S_MU0 + o_song]
                x = 320 - (width(2, L[S_MUSICIS]) + width(2, "<  >") + width(2, v)) / 2
                e = text(2, text(2, text(2, x, y, L[S_MUSICIS]), y, "< "), y, v)
                text(2, e, y, " >")
            else
                local s = (i == 1) and L[S_KEEPGOING] or (i == 3) and a or L[S_LEAVE]
                x = 320 - width(2, s) / 2
                text(2, x, y, s)
            end
            if i == cur then tint(C_GOLD); put(I_ARROW, x - 24 + pulse / 80, y + 5) end
        end
        plain()
        local out = p.b == 1 or p.st == 1 or PX[2].st == 1
        if out or (p.a == 1 and cur ~= 2) then
            ioports.spu.cmd("resumeall")
            p.a = 2; p.b = 2; p.st = 2
            if changed then save_card() end
            return (out or cur == 1) and 1 or cur - 1
        end
    end
end

-- the mix of a puzzle board, for the wheel
xbag = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
function puzzlewheel(x)
    for i = 1, 40 do xbag[i] = 0 end
    for i = 1, #XP[x] do xbag[i] = XP[x][i] end
    for i = 1, 24 do local k = XB[x][i]; xbag[i + 16] = (k < STAR) and k or 0 end
    setwheel(xbag)
end

-- plays one stage; returns the medal won (1 to 3), or 0 for leaving
function stage(s)
    local exp = s % 5 == 0
    duel = false
    T1.ox = 230
    T1.bot = DEV_BOT
    local act = (s - 1) / 5 + 1
    settips(T1, act == 3 or act == 5, act == 5)
    endless = false
    light((act == 1) and 5 or (act == 2) and 4 or (act == 3) and 6 or (act == 4) and 3 or 5)
    setgoals(s)
    xboard = 1
    local tries = 0
    levelsong(exp and SONG_PONDER or act)
    while true do                                      -- one attempt
        clearfx()
        if exp then setboard(T1, s, xboard); puzzlewheel((s / 5 - 1) * 3 + xboard)
        else
            setwheel(SB[s])
            starttank(T1, SB[s], fallspeed(SV[s]), rand(60000) + 1)
            T1.air = SA[s]
            if SX[s] > 0 then
                for i = 1, 24 do T1.g[NC - 24 + i] = SXB[SX[s]][i] end
                links(T1)
                for i = 1, 24 do if SXB[SX[s]][i] < STAR then on[SXB[SX[s]][i]] = 1 end end
            end
            nextpair(T1)
        end
        if tries == 0 and xboard == 1 then
            local go = intro(s)
            eat()
            if not go then return 0 end
        end
        local over, won, t = false, false, 0
        while true do
            local p = PX[1]
            steptank(T1, p)
            backdrop(act)
            hud(T1, s)
            drawtank(T1)
            drawfx()
            if not over then
                if T1.ph == F_REST and T1.t == 2 and goalsmet(T1) then over = true; won = true; T1.wait = 99999999; T1.chain = 0
                elseif T1.ph == F_REST and exp and T1.t == 2 and T1.na == 0 then
                    over = true
                    won = left(T1) == 0
                    T1.wait = 99999999
                elseif T1.ph == F_LOST or T1.ph == F_DONE then over = true end
                if over then
                    t = 0
                    if won then synth.sfx(snd.win) elseif T1.ph ~= F_LOST then synth.sfx(snd.bad) end
                end
                if exp and p.x == 1 and T1.pieces > 0 then tries = tries + 1; break end
                if p.st == 1 and not over then
                    local c = pause(L[S_STARTOVER])
                    if c == 2 then tries = tries + 1; break end
                    if c == 3 then return 0 end
                end
            else t = t + 1 end
            if over and t > 50 then
                if won and exp and xboard < 3 then xboard = xboard + 1; tries = tries + 0; break end
                local n = left(T1)
                local f = 1
                if exp then f = (tries == 0) and 3 or (tries < 6) and 2 or 1
                else f = rank(T1, s) end
                if t == 51 then
                    if won then
                        synth.play(snd.clear); clearfx()
                        if f > stars[s] then stars[s] = f; savedirty = true end
                        if d_first == 0 then d_first = tick; d_pieces = T1.pieces; d_best = T1.best end
                    else synth.play(snd.over); if d_first == 0 then d_fails = d_fails + 1 end end
                    panelcur = 1
                end
                panel(L[won and S_H_CLEARED or (T1.ph == F_LOST) and S_H_FULL or S_H_LEFT], won)
                if won then
                    local z = (t < 75) and 100 + (75 - t) * 8 or 100
                    local name = L[(f == 3) and S_GOLDMEDAL or (f == 2) and S_SILVERMEDAL or S_BRONZEMEDAL]
                    local mx = 320                     -- a puzzle has no count of pairs: medal and name in the middle
                    if exp then mx = 320 - (width(0, name) + 12) / 2 end
                    putz(I_BMED0 + f, mx - z / 4, 148 - (z - 100) / 4, z)
                    if t == 75 then chime(4 + f * 2, true); ring(mx, 178, 2); for q = 1, 6 do explode(mx, 178, rand(6) + 1, 5) end end
                    if t % 12 == 0 and t < 260 then local q = rand(6) + 1; local u, v = 60 + rand(520), 30 + rand(60); ring(u, v, q); explode(u, v, q, 7) end
                    drawfx()
                    tint(C_GOLD)
                    if exp then text(0, mx + 32, 176, name) else rtext(0, 278, 176, name) end
                    tint(C_CREAM)
                    if exp then ctext(0, 320, 211, L[(tries == 0) and S_PERFECT or S_CLEAN])
                    else text(0, num(0, 362, 176, T1.pieces), 176, L[S_USED]) end
                    tint(C_GOLD)
                    if pulse > 40 then ctext(0, 320, 238, L[S_F_NEXTLEVEL]) end
                    plain()
                    if t > 80 and (p.a == 1 or DEV_BOT ~= 0) then frame(); return f end
                    if t > 80 and p.b == 1 then frame(); return 0 end
                else
                    panelcur = pick(180, L[S_TRYAGAIN], L[S_LEVELSELECT], nil, panelcur)
                    if p.a == 1 or DEV_BOT ~= 0 then
                        if panelcur == 2 then frame(); return 0 end
                        tries = tries + 1
                        levelsong(exp and SONG_PONDER or act)
                        break
                    end
                end
            end
            frame()
        end
        frame()
    end
end

-- ---- endless: level after level in one tank ----------------------------------
egems = 0
function nextlevel(T)
    local e = math.min(elevel, 11)
    gn = 1
    gm[1] = ALL
    gc[1] = 40 + elevel * 6
    T.bag = EB[e]
    T.air = EA[e]
    T.speed = (o_speed == 0) and 0 or math.max(6, (o_speed == 2) and 32 - elevel * 2 or 48 - elevel * 3)
    T.opos = 999
    for i = 1, NC do T.made[i] = 0 end
    local ink = false
    for i = 1, #T.bag do if T.bag[i] == INK then ink = true end end
    settips(T, T.air > 0, ink)
    setwheel(T.bag)
end

function newendless()
    elevel = 1
    egems = 0
    clearfx()
    light(5)
    starttank(T1, EB[1], 44, rand(60000) + 1)
    nextlevel(T1)
    nextpair(T1)
end

function play_endless()
    duel = false
    endless = true
    T1.ox = 230
    T1.bot = DEV_BOT
    newendless()
    levelsong(SONG_RUSH)
    local t, up = 0, 0
    while true do
        local p = PX[1]
        steptank(T1, p)
        if T1.ph == F_REST and T1.t == 2 and T1.made[ALL] >= gc[1] then
            elevel = elevel + 1
            egems = egems + T1.made[ALL]
            nextlevel(T1)
            synth.sfx(snd.win)
            up = 100
            glare = 90
            spin = 200
            T1.glow = 100
        end
        backdrop((elevel - 1) % 5 + 1)
        hud(T1, 1)
        drawtank(T1)
        drawfx()
        if up > 0 then
            up = up - 1
            showword(320, 150, (up > 90) and 100 + (up - 90) * 8 or 100, L[S_LEVELUP], up)
        end
        if T1.ph == F_LOST then
            t = t + 1
            if t == 60 then
                synth.play(snd.over)
                d_fails = d_fails + 1
                if T1.pts > hiscore then hiscore = T1.pts; savedirty = true; up = -1 end
            end
            if t > 60 then
                panel(L[(up == -1) and S_H_RECORD or S_H_OVER])
                tint(C_CREAM)
                cnum(1, 320, 166, T1.pts)
                tint(C_DIM)
                local w = nwidth(0, hiscore) + width(0, L[S_BESTSOFAR])
                num(0, text(0, 320 - w / 2, 204, L[S_BESTSOFAR]), 204, hiscore)
                tint(C_GOLD)
                if pulse > 40 then ctext(0, 320, 230, L[S_F_CONT]) end
                plain()
                if t > 90 and (p.a == 1 or p.st == 1 or DEV_BOT ~= 0) then endless = false; frame(); return end
            end
        elseif p.st == 1 then
            local c = pause(L[S_STARTOVER])
            if c == 3 then endless = false; frame(); return end
            if c == 2 then newendless() end
        end
        frame()
    end
end

-- ---- duel --------------------------------------------------------------------
function duelhud(v, w1, w2)
    wheel(320, 114)
    put(I_PLATE, 214, 232)
    tint(C_DIM)
    ctext(0, 320, 238, L[S_NEXT])
    tint(C_GOLD)
    num(0, 224, 310, T1.shown)
    rnum(0, 416, 310, T2.shown)
    plain()
    for i = 1, 2 do
        put((i <= w1) and I_MED3 or I_MED0, 200 + i * 23, 238)
        put((i <= w2) and I_MED3 or I_MED0, 420 - i * 23, 238)
    end
    gemat(T1.na, 240, 282, 0); gemat(T1.nb, 270, 282, 4)
    gemat(T2.na, 370, 282, 0); gemat(T2.nb, 400, 282, 4)
    if T1.owed + T2.owed > 0 then tint(C_CREAM); ctext(0, 320, 310, L[S_GLASSDUE]) end
    plain()
end

-- b1, b2: 0 a person, 1 to 3 the computer. demo: ends at any button
function play_duel(v, b1, b2, demo)
    duel = true
    gn = 0
    T1.ox = 18
    T2.ox = 442
    T1.bot = b1
    T2.bot = b2
    if not demo then levelsong(SONG_DUEL) end
    local w1, w2, age = 0, 0, 0
    setwheel(VB[v])
    while true do
        clearfx()
        local seed = rand(60000) + 1
        starttank(T1, VB[v], (o_speed == 0) and 60 or 40, seed)
        starttank(T2, VB[v], (o_speed == 0) and 60 or 40, seed)
        nextpair(T1)
        nextpair(T2)
        T1.wait = 60
        T2.wait = 60
        local t, who, ra = 0, 0, 0
        while true do
            age = age + 1
            if who == 0 then
                steptank(T1, PX[1])
                steptank(T2, PX[2])
                ra = ra + 1
                if ra % 900 == 0 then                   -- it speeds up, and after a minute
                    T1.speed = math.max(8, T1.speed - 4)    -- glass drifts into both tanks
                    T2.speed = T1.speed
                    if ra >= 3600 then
                        T1.owed = T1.owed + ra / 1200
                        T2.owed = T2.owed + ra / 1200
                    end
                end
                if T1.ph == F_LOST then who = 2 elseif T2.ph == F_LOST then who = 1 end
                if who == 1 then w1 = w1 + 1 elseif who == 2 then w2 = w2 + 1 end
            else
                t = t + 1
                T1.t = T1.t + 1
                T2.t = T2.t + 1
            end
            backdrop(v)
            duelhud(v, w1, w2)
            drawtank(T1)
            drawtank(T2)
            drawfx()
            if demo then
                showword(320, 176, 60 + pulse / 32, L[S_PRESSSTART], tick)
                if PX[1].st == 1 or PX[1].a == 1 or PX[1].b == 1 or (who > 0 and t > 120) then duel = false; PX[1].st = 2; PX[1].a = 2; frame(); return end
            elseif who > 0 and t > 60 then
                local x = (who == 1) and 108 or 532
                showword(x, 130, 90, L[S_WINS], tick)
                if t % 8 == 0 and t < 240 then local q = rand(6) + 1; local u, w = x - 80 + rand(160), 60 + rand(140); ring(u, w, q); explode(u, w, q, 8) end
                if t == 61 then synth.play(snd.clear) end
                if w1 == 2 or w2 == 2 then
                    if tick % 40 < 28 then tint(C_CREAM); ctext(0, 320, 340, L[S_F_AGAIN]); plain() end
                    if t > 100 and (PX[1].a == 1 or PX[2].a == 1) then w1 = 0; w2 = 0; levelsong(SONG_DUEL); break end
                    if t > 100 and (PX[1].b == 1 or PX[2].b == 1) then duel = false; frame(); return end
                elseif t > 200 then levelsong(SONG_DUEL); break end
            elseif PX[1].st == 1 or PX[2].st == 1 then
                local c = pause(L[S_STARTOVER])
                if c == 3 then duel = false; frame(); return end
                if c == 2 then break end
            end
            frame()
        end
        frame()
    end
end

function heading(s)
    showword(320, 34, 90, s, tick)
end

function duelsetup()
    local row, foe, v = 1, 2, 1
    while true do
        local p = PX[1]
        if rep(p.u) or rep(p.d) then row = 3 - row; synth.sfx(snd.move) end
        local d = rep(p.l) and -1 or rep(p.r) and 1 or 0
        if d ~= 0 then
            synth.sfx(snd.move)
            if row == 1 then foe = (foe - 1 + d) % 4 + 1 else v = (v - 1 + d) % 5 + 1 end
        end
        backdrop(1)
        setwheel(VB[v])
        wheel(130, 190)
        box(250, 76, 372, 240)
        heading(L[S_H_DUEL])
        for i = 1, 2 do
            local y = 34 + i * 54
            tint((row == i) and C_GOLD or C_DIM)
            text(0, 276, y, L[(i == 1) and S_AGAINST or S_MIX])
            tint((row == i) and C_WHITE or C_DIM)
            text(2, 294, y + 18, L[(i == 1) and S_C1 + foe * 1 - 1 or S_V1 + v - 1])
            if row == i then tint(C_GOLD); put(I_ARROW, 274 + pulse / 80, y + 24) end
        end
        plain()
        local bag = VB[v]
        for i = 1, #bag do gemsmall(bag[i], 264 + i * 25, 204) end
        tint(C_CREAM)
        para(276, 230, L[S_DUELX], 330)
        tint(C_DIM)
        if foe == 1 then text(0, 276, 288, L[S_DUEL2]) end
        tint(C_GOLD)
        ctext(0, 320, 334, L[S_F_DUEL])
        plain()
        frame()
        if p.a == 1 or p.st == 1 then
            eat()
            play_duel(v, 0, foe - 1, false)
            clearfx()
            play(SONG_TITLE)
        end
        if p.b == 1 then return end
    end
end

-- ---- level select: 25 levels -----------------------------------------------------
function opened(s)
    local top = 0
    for i = 1, 25 do if stars[i] > 0 then top = i end end
    return s <= top + 2                                -- one hard stage can be left for later
end

function golds()
    local n = 0
    for i = 1, 25 do if stars[i] == 3 then n = n + 1 end end
    return n
end

function levels()
    local cur = 1
    while cur < 25 and stars[cur] > 0 do cur = cur + 1 end
    while true do
        local p = PX[1]
        local was = cur
        if rep(p.l) and cur > 1 then cur = cur - 1 end
        if rep(p.r) and cur < 25 then cur = cur + 1 end
        if rep(p.u) and cur > 5 then cur = cur - 5 end
        if rep(p.d) and cur <= 20 then cur = cur + 5 end
        if cur ~= was then synth.sfx(snd.move) end
        backdrop((cur - 1) / 5 + 1)
        fill(0, 296, 640, 64, 0xB0180418)
        showword(320, 28, 70, L[S_H_LEVELS], tick)
        put(I_MED3, 540, 12)
        tint(C_WHITE)
        text(0, num(2, 568, 12, golds()), 17, " / 25")
        plain()
        for i = 1, 25 do
            local x, y = 236 + (i - 1) % 5 * 76, 48 + (i - 1) / 5 * 49
            local op = opened(i)
            if (i - 1) % 5 == 0 then
                tint(op and C_CREAM or C_DIM)
                text(2, 30, y + 8, L[S_W1 + (i - 1) / 5])
                plain()
            end
            if i == cur then
                adds()
                tint(fade(hue(tick), 90 + pulse / 2))
                ioports.gpu.region = I_GLOW
                ioports.gpu.x = x + 27; ioports.gpu.y = y + 20; ioports.gpu.scaleX = 1.9; ioports.gpu.scaleY = 1.5
                ioports.gpu.draw("zoom")
                norm()
            end
            put((i == cur) and I_NODEON or op and I_NODE or I_NODEOFF, x, y)
            tint((i == cur) and C_INK or op and C_CREAM or 0xFF805060)
            stagename(0, x + 29, y + 10, i)
            plain()
            if op then putz(I_MED0 + stars[i], x + 33, y + 11, 75) end
        end
        local op = opened(cur)
        tint(C_GOLD)
        local e = text(2, 24, 301, L[(cur % 5 == 0) and S_PUZZLE or S_LEVEL])
        stagename(2, e + stagewidth(2, cur), 301, cur)
        tint(C_CREAM)
        text(0, 24, 326, L[op and S_LV1 + cur - 1 or S_LOCKED])
        tint(C_GOLD)
        rtext(0, 622, 305, L[S_F_PLAYBACK])
        plain()
        frame()
        if p.a == 1 or p.st == 1 then
            if op then
                synth.sfx(snd.pick)
                local f = 1
                while f > 0 do
                    f = stage(cur)
                    if savedirty then save_card() end
                    if f > 0 then
                        if cur == 25 then ending(); f = 0
                        else cur = cur + 1 end
                    end
                end
                clearfx()
                play(SONG_TITLE)
            else synth.sfx(snd.bad) end
        end
        if p.b == 1 then return end
    end
end

function ending()
    local t = 0
    clearfx()
    play(SONG_TITLE)
    while true do
        t = t + 1
        if t % 40 == 0 then light(rand(6) + 1); spin = 60 end
        backdrop(t / 200 % 5 + 1)
        if t % 7 == 0 then local q, u, v = rand(6) + 1, 40 + rand(560), 30 + rand(200); ring(u, v, q); explode(u, v, q, 8) end
        drawfx()
        logo(120)
        tint(C_WHITE)
        ctext(2, 320, 226, L[S_THEEND])
        put(I_MED3, 320 - width(2, L[S_GOLDS]) / 2 - 50, 268)
        tint(C_GOLD)
        text(2, num(2, text(2, 320 - width(2, L[S_GOLDS]) / 2 - 20, 268, L[S_GOLDS]), 268, golds()), 268, " / 25")
        tint(C_CREAM)
        if t > 90 then ctext(0, 320, 322, L[S_F_CONT]) end
        plain()
        frame()
        if t > 90 and (PX[1].a == 1 or PX[1].st == 1) then return end
    end
end

-- ---- options and help --------------------------------------------------------
function slider(x, y, n, c) for i = 1, 15 do fill(x + i * 12, y + 16 - i, 8, 3 + i, (i <= n) and c or 0xFF603C48) end end

function options()
    local row = 1
    while true do
        local p = PX[1]
        if rep(p.u) then row = (row + 3) % 5 + 1; synth.sfx(snd.move) end
        if rep(p.d) then row = row % 5 + 1; synth.sfx(snd.move) end
        local d = rep(p.l) and -1 or rep(p.r) and 1 or 0
        if d ~= 0 then
            if row == 1 then o_speed = (o_speed + 3 + d) % 3
            elseif row == 2 then o_help = 1 - o_help
            elseif row == 3 then o_music = math.max(0, math.min(15, o_music + d)); synth.volume(o_music, "music")
            elseif row == 4 then o_sfx = math.max(0, math.min(15, o_sfx + d)); synth.volume(o_sfx, "sfx")
            else o_lang = (o_lang + 3 + d) % 3; L = LANG[o_lang + 1] end
            savedirty = true
            synth.sfx(snd.tick)
        end
        backdrop(1)
        box(76, 66, 488, 252)
        heading(L[S_H_OPTIONS])
        for i = 1, 5 do
            local y = 42 + i * 38
            tint((i == row) and C_WHITE or C_DIM)
            text(2, 120, y, L[S_O1 + i - 1])
            if i == 1 then text(0, 296, y + 4, L[S_SP0 + o_speed]) end
            if i == 2 then text(0, 296, y + 4, L[(o_help == 1) and S_ON or S_OFF]) end
            if i == 5 then text(0, 296, y + 4, LNAME[o_lang + 1]) end
            if i == row then tint(C_GOLD); put(I_ARROW, 96 + pulse / 80, y + 5) end
        end
        slider(284, 158, o_music, C_PINK)
        slider(284, 196, o_sfx, C_GOLD)
        tint(C_DIM)
        ctext(0, 320, 284, L[S_CARD0 + card])
        tint(C_GOLD)
        ctext(0, 320, 334, L[S_F_CHANGE])
        plain()
        frame()
        if p.b == 1 or p.a == 1 or p.st == 1 then
            if savedirty then save_card() end
            return
        end
    end
end

LNAME = { "ENGLISH", "ESPA\030OL", "FRAN\025AIS" }
LASK = { "Choose your language", "Elige tu idioma", "Choisis ta langue" }
function pickLanguage()                                -- the very first screen, without a save
    play(SONG_TITLE)
    while true do
        local p = PX[1]
        rand(2)
        if rep(p.u) then o_lang = (o_lang + 2) % 3; synth.sfx(snd.move) end
        if rep(p.d) then o_lang = (o_lang + 1) % 3; synth.sfx(snd.move) end
        backdrop(1)
        rain()
        marquee()
        logo(96)
        box(200, 176, 240, 148)
        for i = 1, 3 do
            tint((i == o_lang + 1) and C_WHITE or C_DIM)
            ctext(2, 320, 188 + i * 30, LNAME[i])
            if i == o_lang + 1 then tint(C_GOLD); put(I_ARROW, 226 + pulse / 60, 193 + i * 30) end
        end
        tint(C_GOLD)
        ctext(0, 320, 188, LASK[o_lang + 1])
        plain()
        frame()
        if p.a == 1 or p.st == 1 then
            L = LANG[o_lang + 1]
            synth.sfx(snd.pick)
            firstrun = false
            PX[1].a = 2
            PX[1].st = 2
            save_card()
            return
        end
    end
end


-- ---- the title: ten letters that dance, each in its own color --------------------
LET = { I_T_H, I_T_U, I_T_L, I_T_L, I_T_A, I_T_B, I_T_A, I_T_H, I_T_U, I_T_E }
LTW = { TW_H, TW_U, TW_L, TW_L, TW_A, TW_B, TW_A, TW_H, TW_U, TW_E }
function logo(y)
    local w = 0
    for i = 1, 10 do w = w + LTW[i] + 7 end
    local x = 320 - w / 2
    for i = 1, 10 do
        x = x + (LTW[i] + 7) / 2
        local up = 0
        if (b_count + i) % 2 == 0 then up = pulse / 24 end
        local s = (tick * 2 + 600 - i * 12) % 240
        local ly = y - up + (i * 13) % 7 - 3
        ioports.gpu.multiply = hue(tick / 3 + i * 6)
        put(LET[i], x, ly)
        if s < 20 then                                  -- a glint runs along the word
            adds()
            ioports.gpu.multiply = rgb(255, 255, 255, 250 - s * 12)
            put(LET[i], x, ly)
            putz(I_FLARE, x + 12, ly - 34, 60 + s * 4)
            norm()
        end
        x = x + (LTW[i] + 7) / 2
    end
    plain()
end

q_x, q_y, q_k, q_v = {}, {}, {}, {}                    -- gems that rain behind the title
for i = 1, 16 do q_x[i] = (i * 211) % 620 + 10; q_y[i] = (i * 97) % 400; q_k[i] = i % 6 + 1; q_v[i] = i % 3 + 1 end
function rain()
    for i = 1, 16 do
        q_y[i] = q_y[i] + q_v[i]
        if q_y[i] > 400 then q_y[i] = -40; q_k[i] = rand(7) + 1; q_x[i] = rand(620) + 10 end
        ioports.gpu.multiply = (q_k[i] == STAR) and starhue(i * 5) or 0xFFFFFFFF
        if q_v[i] == 3 then put(BGEM + q_k[i], q_x[i], q_y[i]) elseif q_v[i] == 2 then put(MGEM + q_k[i], q_x[i], q_y[i]) else put(GEM + q_k[i], q_x[i], q_y[i]) end
    end
    plain()
end

function marquee()                                     -- lamps around the whole screen
    adds()
    for i = 0, 63 do
        local x, y
        if i < 21 then x = 10 + i * 31; y = 8 elseif i < 32 then x = 632; y = 8 + (i - 20) * 31 - 14
        elseif i < 53 then x = 630 - (i - 32) * 31; y = 352 else x = 8; y = 352 - (i - 52) * 31 + 14 end
        ioports.gpu.multiply = ((i + b_count) % 3 == 0) and 0xFF70C8FF or 0xFF102838
        put(I_BULB, x, y)
    end
    norm()
end

function titlescreen()
    local idle = 0
    if song ~= SONG_TITLE then play(SONG_TITLE) end
    if tutdone == 0 then m_cur = 2 end
    while true do
        local p = PX[1]
        idle = idle + 1
        rand(2)                                        -- the moment of the first press picks the pieces
        if idle % 80 == 0 then light(rand(6) + 1) end
        if rep(p.u) then m_cur = (m_cur + 4) % 6 + 1; synth.sfx(snd.move); idle = 1 end
        if rep(p.d) then m_cur = m_cur % 6 + 1; synth.sfx(snd.move); idle = 1 end
        backdrop(1)
        rain()
        marquee()
        logo(100)
        box(200, 170, 240, 166)
        for i = 1, 6 do
            local y = 154 + i * 24
            local s = L[(i == 1) and S_PLAY or (i == 2) and S_TUTORIAL or (i == 3) and S_ENDLESS or (i == 4) and S_DUEL or (i == 5) and S_HOWTO or S_OPTIONS]
            tint((i == m_cur) and C_WHITE or C_DIM)
            ctext(2, 320, y, s)
            if i == m_cur then tint(C_GOLD); put(I_ARROW, 320 - width(2, s) / 2 - 24 + pulse / 60, y + 5) end
        end
        if hiscore > 0 then                            -- the best score of ENDLESS, with its name
            box(470, 290, 150, 46)
            tint(C_CREAM)
            ctext(0, 545, 294, L[S_ENDLESSBEST])
            tint(C_GOLD)
            num(0, 545 - nwidth(0, hiscore) / 2, 312, hiscore)
        end
        plain()
        frame()
        if p.a == 1 or p.st == 1 then
            synth.sfx(snd.pick)
            idle = 1
            eat()
            if m_cur == 1 then levels()
            elseif m_cur == 2 then tutorial(); clearfx(); play(SONG_TITLE)
            elseif m_cur == 3 then play_endless(); if savedirty then save_card() end; clearfx(); play(SONG_TITLE)
            elseif m_cur == 4 then duelsetup()
            elseif m_cur == 5 then howto()
            else options() end
            PX[1].b = 2
        end
        if idle > 1500 then
            play_duel(rand(5) + 1, 2, 2, true)
            clearfx()
            idle = 1
        end
    end
end

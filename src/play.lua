-- play.lua: a tank in play: the falling pair, what happens when it lands, and how it all shines.

F_REST, F_FALL, F_SETTLE, F_FLASH, F_BURST, F_LOST, F_DONE = 0, 1, 2, 3, 4, 5, 6
TOP = 10                                 -- screen y of the first visible row

function newtank(i)
    return {
        id = i, ox = 230, g = cells(), off = cells(), lk = cells(), E = newfind(),
        old = cells(), pt = cells(), bump = cells(),
        pv = cells(), P = newfind(), pkey = -1, ga = 0, gb = 0,
        bag = SB[1], speed = 40, queue = nil, qpos = 0, qlen = 0,
        ph = 0, t = 0, v = 0, len = 0,
        a = 0, b = 0, c = 2, r = 1, rot = 0, vx = 0, vy = 0, va = 0, drop = 0, lock = 0, kicks = 0,
        na = 0, nb = 0, order = cells(), opos = 0, seed = 1,
        chain = 0, best = 0, pts = 0, shown = 0, made = cells(), pn = cells(), up = 0, pieces = 0, tips = 1, ntip = 1, air = 0, aired = 0, fed = 0, wait = 0, owed = 0, flash = 0,
        glow = 0, high = 0,
        bot = 0, bi = 0, bv = 0, bc = 0, br = 0, bt = 0, lost = false
    }
end

duel = false
endless = false
shake = 0
gn = 0                                   -- goals: kind, how many
gm, gc = { 0, 0, 0 }, { 0, 0, 0 }
ALL, CHAINS, COLORED = 10, 11, 12        -- made[]: gems of any kind, chains, glass that got a color
wh = {}                                  -- the color wheel: how long each kind still shines
for i = 1, 9 do wh[i] = 0 end

T1 = newtank(1)
T2 = newtank(2)

-- ---- pools: splinters, drops of paint, rings, beams, words -----------------
NP = 150                                 -- splinters; places and speeds in sixteenths of a pixel
p_x, p_y, p_u, p_v, p_t, p_k, p_s = {}, {}, {}, {}, {}, {}, {}
for i = 1, NP do p_x[i] = 0; p_y[i] = 0; p_u[i] = 0; p_v[i] = 0; p_t[i] = 0; p_k[i] = 0; p_s[i] = 0 end
pnext, plive = 1, 0
ND = 80                                  -- drops fly from a burst to the gem they paint
d_x, d_y, d_u, d_v, d_t, d_n, d_k = {}, {}, {}, {}, {}, {}, {}
for i = 1, ND do d_x[i] = 0; d_y[i] = 0; d_u[i] = 0; d_v[i] = 0; d_t[i] = 0; d_n[i] = 0; d_k[i] = 0 end
dnext, dlive = 1, 0
NR = 14
r_x, r_y, r_t, r_k = {}, {}, {}, {}
for i = 1, NR do r_x[i] = 0; r_y[i] = 0; r_t[i] = 0; r_k[i] = 0 end
rnext = 1
NBM = 12
b_x, b_y, b_t, b_o = {}, {}, {}, {}
for i = 1, NBM do b_x[i] = 0; b_y[i] = 0; b_t[i] = 0; b_o[i] = 0 end
bnext = 1
NW = 12                                  -- kind 1 points, 2 chain
w_k, w_n, w_x, w_y, w_t, w_c = {}, {}, {}, {}, {}, {}
for i = 1, NW do w_k[i] = 0; w_n[i] = 0; w_x[i] = 0; w_y[i] = 0; w_t[i] = 0; w_c[i] = 0 end
wnext = 1

function splinter(x, y, k, u, v)
    local i = pnext
    pnext = i % NP + 1
    p_x[i] = x * 16; p_y[i] = y * 16; p_u[i] = u; p_v[i] = v; p_k[i] = k
    p_t[i] = 26 + rand(14)
    p_s[i] = rand(3)
    plive = 42
end

function explode(x, y, k, n)
    for i = 1, n do splinter(x, y, k, rand(81) - 40, rand(80) - 60) end
end

function drop(x0, y0, x1, y1, k, t)
    local i = dnext
    dnext = i % ND + 1
    d_x[i] = x0; d_y[i] = y0; d_u[i] = x1; d_v[i] = y1; d_k[i] = k
    d_t[i] = t; d_n[i] = t
    dlive = 60
end

function ring(x, y, k)
    local i = rnext
    rnext = i % NR + 1
    r_x[i] = x; r_y[i] = y; r_k[i] = k; r_t[i] = 22
end

function word(T, kind, n, x, y, k)
    local i = wnext
    x = math.max(T.ox + 30, math.min(T.ox + 150, x))
    y = math.max(40, math.min(312, y))
    wnext = i % NW + 1
    w_k[i] = kind; w_n[i] = n; w_x[i] = x; w_y[i] = y; w_c[i] = k; w_t[i] = (kind == 2) and 70 or 48
end

function clearfx()
    for i = 1, NP do p_t[i] = 0 end
    for i = 1, ND do d_t[i] = 0 end
    for i = 1, NR do r_t[i] = 0 end
    for i = 1, NBM do b_t[i] = 0 end
    for i = 1, NW do w_t[i] = 0 end
    for i = 1, 9 do wh[i] = 0 end
    plive = 0
    dlive = 0
    shake = 0
    glare = 0
end

function cx(T, i) return T.ox + (i - 1) % 6 * 30 + 15 end
function cy(i) return TOP + ((i - 1) / 6 - 2) * 30 + 15 end

-- ---- pieces -----------------------------------------------------------------
function trand(T, n)                     -- each tank has its own dice, so a duel deals both the same
    T.seed = (T.seed * 75 + 74) % 65537
    return T.seed % n
end

function deal(T)
    local bag, o = T.bag, T.order
    if T.queue ~= nil then
        if T.qpos >= T.qlen then return 0 end
        T.qpos = T.qpos + 1
        return T.queue[T.qpos]
    end
    if T.opos >= #bag then
        for i = 1, #bag do o[i] = bag[i] end
        for i = #bag, 2, -1 do
            local j = trand(T, i) + 1
            o[i], o[j] = o[j], o[i]
        end
        T.opos = 0
    end
    T.opos = T.opos + 1
    return o[T.opos]
end

function nextpair(T)
    T.na = deal(T)
    T.nb = deal(T)
end

function starttank(T, bag, speed, seed)
    for i = 1, NC do T.g[i] = 0; T.off[i] = 0; T.lk[i] = 0; T.made[i] = 0; T.pn[i] = 0; T.E.used[i] = 0; T.pt[i] = 0; T.bump[i] = 0; T.pv[i] = 0 end
    T.bag = bag; T.speed = speed; T.seed = seed
    T.queue = nil; T.opos = 999
    T.ph = F_REST; T.t = 0; T.wait = 30; T.a = 0
    T.chain = 0; T.best = 0; T.pts = 0; T.shown = 0; T.pieces = 0; T.owed = 0; T.air = 0; T.aired = 0; T.fed = 0
    T.up = 0
    T.flash = 0; T.glow = 0; T.high = 0; T.lost = false; T.pkey = -1
end

function free(T, c, r)
    if c < 0 or c > 5 or r > 12 then return false end
    if r < 0 then return true end
    return T.g[r * 6 + c + 1] == 0
end

DX, DY = { 0, 1, 0, -1 }, { -1, 0, 1, 0 }          -- second half: above, right, below, left

function fits(T, c, r, rot) return free(T, c, r) and free(T, c + DX[rot + 1], r + DY[rot + 1]) end

function spawn(T)
    T.a = T.na
    T.b = T.nb
    nextpair(T)
    if T.a == 0 then T.ph = F_DONE; return end
    if T.g[15] ~= 0 or T.g[16] ~= 0 then T.ph = F_LOST; T.t = 0; T.lost = true; synth.sfx(snd.bad); return end
    T.c = 2; T.r = 2; T.rot = 1
    T.vx = 0; T.vy = -30; T.va = 0
    T.drop = 0; T.lock = 0; T.kicks = 0
    T.chain = 0
    T.pieces = T.pieces + 1
    T.pkey = -1
    T.ph = F_FALL
    T.bi = 1; T.bv = -99999; T.bt = 0
end

function shift(T, d)
    if fits(T, T.c + d, T.r, T.rot) then
        T.c = T.c + d
        T.vx = T.vx - d * 30
        T.lock = 0
        synth.sfx(snd.move)
        return true
    end
    return false
end

function turn(T, d)
    local n = (T.rot + d) % 4
    local ok = true
    if fits(T, T.c, T.r, n) then                     -- in place
    elseif fits(T, T.c - DX[n + 1], T.r, n) then T.c = T.c - DX[n + 1]; T.vx = DX[n + 1] * 30
    elseif n == 2 and fits(T, T.c, T.r - 1, n) and T.kicks < 4 then T.r = T.r - 1; T.kicks = T.kicks + 1; T.vy = 30
    else                                              -- in a shaft one cell wide: swap the halves
        n = (n + d) % 4
        ok = fits(T, T.c, T.r, n)
        if not ok and n == 2 and fits(T, T.c, T.r - 1, n) and T.kicks < 4 then T.r = T.r - 1; T.kicks = T.kicks + 1; ok = true end
    end
    if ok then
        T.rot = n
        T.va = -d * 90
        T.lock = 0
        synth.sfx(snd.turn)
    end
end

function land(T)
    if T.rot % 2 == 0 then T.up = T.up + 1 end
    local c2, r2 = T.c + DX[T.rot + 1], T.r + DY[T.rot + 1]
    if T.r >= 0 then T.g[T.r * 6 + T.c + 1] = T.a end
    if r2 >= 0 then T.g[r2 * 6 + c2 + 1] = T.b end
    T.a = 0
    beginsettle(T)
end

function beginsettle(T)
    settle(T.g, T.off)
    T.ph = F_SETTLE
    T.v = 4
    T.t = 0
end

-- drops the pair all the way
function slam(T)
    local r0 = T.r
    while fits(T, T.c, T.r + 1, T.rot) do T.r = T.r + 1 end
    for h = 1, 2 do                                    -- it leaves a streak
        local c = (h == 1) and T.c or T.c + DX[T.rot + 1]
        local k = (h == 1) and T.a or T.b
        for r = r0, T.r do if (r + h) % 2 == 0 then splinter(T.ox + c * 30 + 15, TOP + (r - 2) * 30 + 15, k, rand(17) - 8, -8) end end
    end
    synth.sfx(snd.land)
    land(T)
end

-- ---- a burst ----------------------------------------------------------------
CHAINPTS = { 1, 3, 6, 10, 16, 24, 32, 40 }
gx, gy = cells(), cells()

function react(T)
    local E, g, old, pt = T.E, T.g, T.old, T.pt
    local used, new, dep, src = E.used, E.new, E.dep, E.src
    local n, last = E.n, 0
    T.chain = T.chain + 1
    local ch = T.chain
    local mul = CHAINPTS[math.min(ch, 8)]
    for q = 1, n do gx[q] = 0; gy[q] = 0 end
    local gone = 0
    local few = (duel or n > 3) and 2 or 4             -- splinters a gem
    for i = 1, NC do
        local k = g[i]
        pt[i] = 0
        if k ~= 0 then
            local u = used[i]
            local x, y = cx(T, i), cy(i)
            if u ~= 0 then
                g[i] = 0
                T.made[k] = T.made[k] + 1
                gone = gone + 1
                if u > 0 then
                    gx[u] = gx[u] + x
                    gy[u] = gy[u] + y
                    explode(x, y, k, few)
                elseif u == -1 then
                    explode(x, y, 7, 8)
                    ring(x, y, 7)
                    local b = bnext
                    bnext = b % NBM + 1
                    b_x[b] = x; b_y[b] = y; b_t[b] = 30; b_o[b] = T.ox
                else explode(x, y, k, 3) end
            elseif new[i] ~= 0 then                    -- painted: the color arrives a little later
                old[i] = k
                T.pn[new[i]] = T.pn[new[i]] + 1
                if k == GLASS then T.made[COLORED] = T.made[COLORED] + 1 end
                g[i] = new[i]
                local t = 12 + dep[i] * 4
                if t > 40 then t = 40 end
                pt[i] = t
                if t > last then last = t end
                local s = src[i]
                local paint = g[s]
                if dep[i] == 0 then paint = E.col[used[s]] else paint = new[i] end
                drop(cx(T, s), cy(s), x, y, paint, t)
                if dep[i] == 0 then drop(cx(T, s) + 6, cy(s) - 4, x - 5, y + 5, paint, t - 3) end
            end
        end
    end
    T.made[ALL] = T.made[ALL] + gone
    local pts = 0
    for q = 1, n do
        local k, m = E.col[q], E.cnt[q]
        local p = m * ((k == 1 or k == 2 or k == 4) and 10 or 20) * mul + (m - 3) * 10
        local x, y = gx[q] / m, gy[q] / m
        pts = pts + p
        ring(x, y, k)
        word(T, 1, p, x, y, k)
        wh[k] = 40
        light(k)
        if q < 4 then chime(ch + q - 2, true) end
    end
    if E.ns > 0 then
        pts = pts + E.ns * 100 * mul
        wh[7] = 60
        gl_r, gl_g, gl_b = 255, 240, 255
        shake = 12
        spin = math.min(160, spin + 60)
        glare = math.min(110, glare + 40 + E.ns * 20)
        synth.sfx(snd.star)
        last = math.max(last, 22)
    else synth.sfx(snd.burst) end
    T.pts = T.pts + pts
    T.glow = 40
    T.len = last + 8
    if ch > T.best then T.best = ch end
    if ch == 2 then T.made[CHAINS] = T.made[CHAINS] + 1 end
    if ch > 1 then
        word(T, 2, ch, T.ox + 90, 92, 7)
        spin = math.min(200, spin + ch * 20)
        if ch > 2 then shake = math.max(shake, ch * 2); glare = math.min(110, glare + ch * 12) end
    end
    if duel then
        local power = gone / 4 + (ch - 1) * 2 + E.ns * 2
        local O = (T.id == 1) and T2 or T1
        if T.owed >= power then T.owed = T.owed - power
        else
            O.owed = O.owed + power - T.owed
            T.owed = 0
            O.flash = 20
        end
    end
end

-- the colors arrive one gem after the other
function paintstep(T)
    local pt, t = T.pt, T.t
    local rang = false
    for i = 1, NC do
        if pt[i] == t and t > 0 then
            local k = T.g[i]
            T.bump[i] = 12
            explode(cx(T, i), cy(i), k, duel and 1 or 2)
            wh[k] = 30
            if not rang then rang = true; chime(T.chain + t / 4, false) end
            if k == STAR then ring(cx(T, i), cy(i), 7); synth.sfx(snd.paint) end
        end
    end
end

-- gems of one color that touch hold hands; the height decides whether the lamps go red
function links(T)
    local g, lk = T.g, T.lk
    T.high = 0
    for i = 1, NC do
        local v = 0
        local t = g[i]
        if t ~= 0 then
            if i < 31 then T.high = T.high + 1 end
            if t < STAR then
                if i % 6 ~= 0 and g[i + 1] == t then v = 1 end
                if i <= NC - 6 and g[i + 6] == t then v = v + 2 end
            end
        end
        lk[i] = v
    end
end

-- glass falls in from the top; in a duel some of it is ink
function glass(T)
    local n = T.owed
    if n > 6 then n = 6 end                            -- one row at a time
    T.owed = T.owed - n
    local c = rand(6)
    while n > 0 do
        local i = c + 1
        local k = (duel and rand(9) == 0) and INK or GLASS
        if T.g[i] == 0 then T.g[i] = k elseif T.g[i + 6] == 0 then T.g[i + 6] = k end
        c = (c + 1) % 6
        n = n - 1
    end
    synth.sfx(snd.clink)
    beginsettle(T)
    T.chain = 0
end

-- what would happen if the pair landed here: marks for the gems that would burst or change
function preview(T)
    local key = T.c * 4 + T.rot
    if key == T.pkey then return end
    T.pkey = key
    local g, pv, P = T.g, T.pv, T.P
    for i = 1, NC do pv[i] = g[i] end
    local r = T.r
    while fits(T, T.c, r + 1, T.rot) do r = r + 1 end
    local c2, r2 = T.c + DX[T.rot + 1], r + DY[T.rot + 1]
    -- the halves fall on their own once one of them lands
    local ra, rb = r, r2
    while free(T, T.c, ra + 1) and not (T.c == c2 and ra + 1 == rb) do ra = ra + 1 end
    while free(T, c2, rb + 1) and not (T.c == c2 and rb + 1 == ra) do rb = rb + 1 end
    if T.c == c2 then while free(T, T.c, ra + 1) and ra + 1 ~= rb do ra = ra + 1 end end
    T.ga = ra * 6 + T.c + 1
    T.gb = rb * 6 + c2 + 1
    if T.ga > 0 then pv[T.ga] = T.a end
    if T.gb > 0 then pv[T.gb] = T.b end
    find(pv, P)
end

function steptank(T, P)
    local ph = T.ph
    T.t = T.t + 1
    if T.flash > 0 then T.flash = T.flash - 1 end
    if T.glow > 0 then T.glow = T.glow - 1 end
    if T.shown < T.pts then
        T.shown = T.shown + (T.pts - T.shown) / 8 + 1
        if T.shown > T.pts then T.shown = T.pts end
    end
    if ph == F_FALL then
        if T.bot ~= 0 then botstep(T)
        else
            if rep(P.l) then shift(T, -1) end
            if rep(P.r) then shift(T, 1) end
            if P.a == 1 then turn(T, 1) end
            if P.b == 1 then turn(T, -1) end
            if P.u == 1 then slam(T); return end
            if o_help == 1 then preview(T) end
        end
        if T.ph ~= F_FALL then return end
        local soft = P.d > 0 and T.bot == 0
        T.drop = T.drop + 1
        local open = fits(T, T.c, T.r + 1, T.rot)
        if open then
            if (T.speed > 0 and T.drop >= T.speed) or (soft and T.drop >= 2) then
                T.drop = 0
                T.r = T.r + 1
                T.vy = T.vy - 30
                T.lock = 0
            end
        else
            T.lock = T.lock + 1
            if (T.speed > 0 and T.lock > 34) or (soft and T.lock > 6) then
                synth.sfx(snd.land)
                land(T)
                return
            end
        end
        -- the picture catches up with the piece
        if T.vx > 0 then T.vx = math.max(0, T.vx - 8) elseif T.vx < 0 then T.vx = math.min(0, T.vx + 8) end
        if T.vy < 0 then T.vy = math.min(0, T.vy + (soft and 15 or 5)) elseif T.vy > 0 then T.vy = math.max(0, T.vy - 5) end
        if T.va > 0 then T.va = T.va - 15 elseif T.va < 0 then T.va = T.va + 15 end
    elseif ph == F_SETTLE then
        local off = T.off
        local busy = false
        T.v = T.v + 1
        local v = T.v
        for i = 1, NC do
            local o = off[i]
            if o > 0 then
                o = o - v
                if o <= 0 then o = 0 else busy = true end
                off[i] = o
            end
        end
        if not busy then
            links(T)
            if find(T.g, T.E) > 0 then
                T.ph = F_FLASH
                T.t = 0
            else
                T.ph = F_REST
                T.t = 0
                T.wait = 6
                if T.high > 9 and T.bot == 0 and not duel then synth.sfx(snd.warn) end
            end
        end
    elseif ph == F_FLASH then
        if T.t >= 16 then
            react(T)
            T.ph = F_BURST
            T.t = 0
        end
    elseif ph == F_BURST then
        paintstep(T)
        if T.t >= T.len then beginsettle(T) end
    elseif ph == F_REST then
        if T.t >= T.wait then
            if T.air > 0 and T.pieces % 8 == 0 and T.pieces ~= T.aired then
                T.aired = T.pieces
                T.owed = T.owed + T.air
                T.chain = 0
            end
            if T.owed > 0 and T.chain == 0 and T.pieces ~= T.fed then T.fed = T.pieces; glass(T)
            else spawn(T) end
        end
    end
end

-- ---- drawing ----------------------------------------------------------------
function starhue(n) return PALE[(tick * 2 + n) % 60 + 1] end

function gemat(k, x, y, n)
    if k == STAR then
        ioports.gpu.multiply = PALE[(tick * 2 + n * 7) % 60 + 1]
        put(GEM + STAR, x, y)
        ioports.gpu.multiply = -1
    else put(GEM + k, x, y) end
end

function bulbs(T, ox)
    adds()
    local c = 0xFF50B8FF                                -- warm white; red when the tank is nearly full
    if T.high > 5 and T.ph ~= F_LOST then c = 0xFF3C28FF end
    local all = T.glow > 0
    ioports.gpu.multiply = c
    ioports.gpu.region = I_BULB
    for i = 1, 40 do
        if all or (i + b_count) % 3 == 0 then
            if all then ioports.gpu.multiply = HUE[(i * 3 + tick) % 60 + 1] end
            ioports.gpu.x = ox + BX[i]
            ioports.gpu.y = BY[i]
            ioports.gpu.draw()
        end
    end
    norm()
end

function drawtank(T)
    local ox = T.ox
    if shake > 0 then ox = ox + ((shake % 4 < 2) and shake / 3 or -shake / 3) end
    local g, off, lk, pt = T.g, T.off, T.lk, T.pt
    put(I_TANK, ox - 16, 0)
    bulbs(T, ox)
    if T.flash > 0 and T.flash % 6 < 3 then fill(ox, TOP, 180, 4, C_WHITE) end
    -- gems that touch hold hands
    if T.ph == F_FALL or T.ph == F_REST or T.ph == F_FLASH then
        for i = 13, NC do
            local v = lk[i]
            if v ~= 0 then
                local x, y = ox + (i - 1) % 6 * 30 + 15, TOP + ((i - 1) / 6 - 2) * 30 + 15
                ioports.gpu.multiply = GC[g[i]]
                if v % 2 == 1 then put(I_LINKH, x + 15, y) end
                if v >= 2 then put(I_LINKV, x, y + 15) end
            end
        end
        plain()
    end
    -- glass on its way: waiting above the tank (a duel), or due after the next pair
    local due = T.owed
    if T.air > 0 and T.pieces % 8 >= 6 then due = T.air end
    for i = 1, math.min(due, 9) do put(SGEM + GLASS, ox + i * 18, 10 + (tick / 8 + i) % 2) end
    local ph, t = T.ph, T.t
    local used = T.E.used
    local sweep = tick % 200 / 4                        -- a glint runs over the board now and then
    for i = 1, NC do
        local k = g[i]
        if k ~= 0 then
            local x, y = ox + (i - 1) % 6 * 30 + 15, TOP + ((i - 1) / 6 - 2) * 30 + 15 - off[i]
            if ph == F_FLASH and used[i] ~= 0 then
                local z = 100 + t
                if k == STAR then ioports.gpu.multiply = starhue(i * 7) end
                putz(GEM + k, x + t % 3 - 1, y, z)
                adds()
                ioports.gpu.multiply = rgb(255, 255, 255, t * 15)
                putz(WGEM + k, x, y, z)
                norm()
            elseif ph == F_BURST and pt[i] > t then gemat(T.old[i], x, y, i)
            elseif T.bump[i] > 0 then
                local z = T.bump[i]
                T.bump[i] = z - 1
                if k == STAR then ioports.gpu.multiply = starhue(i * 7) end
                putz(GEM + k, x, y, 100 + z * 3)
                adds()
                ioports.gpu.multiply = rgb(255, 255, 255, z * 20)
                putz(WGEM + k, x, y, 100 + z * 3)
                norm()
            elseif ph == F_LOST then
                if t < 90 then put(GEM + k, x, y + math.max(0, t * t / 6 - i % 6 * 40)) end
            else
                gemat(k, x, y, i)
                if k ~= INK and (i - 1) % 6 + (i - 1) / 6 == sweep then
                    adds()
                    ioports.gpu.multiply = 0x58FFFFFF
                    put(WGEM + k, x, y)
                    norm()
                    if tick % 4 == 1 and (i * 7 + tick / 50) % 3 == 0 then splinter(x - 6, y - 7, 7, 0, 0) end
                end
            end
        end
    end
    if ph == F_FALL then
        if T.bot == 0 and o_help == 1 and T.pkey >= 0 then drawpreview(T, ox) else drawghost(T, ox) end
        local x, y = ox + T.c * 30 + 15 + T.vx, TOP + (T.r - 2) * 30 + 15 + T.vy
        local x2, y2
        if T.va == 0 then x2 = x + DX[T.rot + 1] * 30; y2 = y + DY[T.rot + 1] * 30
        else
            local ang = (T.rot * 90 + T.va) * 0.0174533
            x2 = x + int(math.sin(ang) * 30.0)
            y2 = y - int(math.cos(ang) * 30.0)
        end
        adds()                                          -- the pair has a light of its own
        ioports.gpu.multiply = fade(GC[T.a], 112)
        put(I_GLOW, x, y)
        ioports.gpu.multiply = fade(GC[T.b], 112)
        put(I_GLOW, x2, y2)
        norm()
        if T.a == T.b and T.va == 0 then
            ioports.gpu.multiply = GC[T.a]
            put((T.rot % 2 == 1) and I_LINKH or I_LINKV, (x + x2) / 2, (y + y2) / 2)
            plain()
        end
        gemat(T.a, x, y, 0)
        gemat(T.b, x2, y2, 4)
    end
end

-- the plain ghost: two outlines where the pair will land
function drawghost(T, ox)
    local r = T.r
    while fits(T, T.c, r + 1, T.rot) do r = r + 1 end
    local c2, r2 = T.c + DX[T.rot + 1], r + DY[T.rot + 1]
    local ra, rb = r, r2
    while free(T, T.c, ra + 1) and not (T.c == c2 and ra + 1 == rb) do ra = ra + 1 end
    while free(T, c2, rb + 1) and not (T.c == c2 and rb + 1 == ra) do rb = rb + 1 end
    ioports.gpu.multiply = GC[T.a]
    put(OGEM + T.a, ox + T.c * 30 + 15, TOP + (ra - 2) * 30 + 15)
    ioports.gpu.multiply = GC[T.b]
    put(OGEM + T.b, ox + c2 * 30 + 15, TOP + (rb - 2) * 30 + 15)
    plain()
end

-- with HELP on: what would burst blinks, and what would be painted shows a spot of its new color
function drawpreview(T, ox)
    local P, pv = T.P, T.pv
    local used, new = P.used, P.new
    for h = 1, 2 do
        local i = (h == 1) and T.ga or T.gb
        local k = (h == 1) and T.a or T.b
        if i > 0 then
            ioports.gpu.multiply = GC[k]
            put(OGEM + k, ox + (i - 1) % 6 * 30 + 15, TOP + ((i - 1) / 6 - 2) * 30 + 15)
        end
    end
    if P.n > 0 then
        local shine = 60 + pulse * 3 / 4
        for i = 1, NC do
            if used[i] ~= 0 then
                local x, y = ox + (i - 1) % 6 * 30 + 15, TOP + ((i - 1) / 6 - 2) * 30 + 15
                ioports.gpu.multiply = rgb(255, 255, 255, shine)
                put(OGEM + pv[i], x, y)
            elseif new[i] ~= 0 and i ~= T.ga and i ~= T.gb then
                local x, y = ox + (i - 1) % 6 * 30 + 15, TOP + ((i - 1) / 6 - 2) * 30 + 15
                ioports.gpu.multiply = 0xFF200818
                put(I_DOT, x, y + 1)
                ioports.gpu.multiply = (new[i] == STAR) and starhue(i) or GC[new[i]]
                put(I_DOT, x, y)
            end
        end
    end
    plain()
end

function drawfx()
    if shake > 0 then shake = shake - 1 end
    adds()
    for i = 1, NBM do                                   -- beams: the whole row and the whole column
        local t = b_t[i]
        if t > 0 then
            b_t[i] = t - 1
            local a = math.min(255, t * 12)
            local z = math.min(t, 10)
            local x, y = b_x[i], b_y[i]
            ioports.gpu.region = I_BEAMH
            ioports.gpu.multiply = fade(starhue(0), a)
            ioports.gpu.x = b_o[i] + 90
            ioports.gpu.y = y
            ioports.gpu.scaleX = 22.5
            ioports.gpu.scaleY = z * 0.1
            ioports.gpu.draw("zoom")
            ioports.gpu.region = I_BEAMV
            ioports.gpu.multiply = fade(starhue(30), a)
            ioports.gpu.x = x
            ioports.gpu.y = 175
            ioports.gpu.scaleX = z * 0.1
            ioports.gpu.scaleY = 41.25
            ioports.gpu.draw("zoom")
            ioports.gpu.multiply = rgb(255, 255, 255, a)
            putz(I_FLARE, x, y, 100 + t * 8)
        end
    end
    for i = 1, NR do
        local t = r_t[i]
        if t > 0 then
            r_t[i] = t - 1
            local z = 30 + (22 - t) * 5
            ioports.gpu.multiply = fade(GC[r_k[i]], t * 11)
            putz(I_RING, r_x[i], r_y[i], z)
            if t > 10 then putz(I_GLOW, r_x[i], r_y[i], 190 - t * 3) end
        end
    end
    if plive > 0 then
        plive = plive - 1
        for i = 1, NP do
            local t = p_t[i]
            if t > 0 then
                p_t[i] = t - 1
                local x, y = p_x[i] + p_u[i], p_y[i] + p_v[i]
                p_x[i] = x
                p_y[i] = y
                if p_v[i] ~= 0 then p_v[i] = p_v[i] + 3 end
                local a = math.min(255, t * 12)
                local s = p_s[i]
                ioports.gpu.multiply = fade(GC[p_k[i]], a)
                put((s == 0) and I_SHARD or (s == 1) and I_TWINKLE or I_DOT, x // 16, y // 16)
            end
        end
    end
    if dlive > 0 then
        dlive = dlive - 1
        for i = 1, ND do
            local t = d_t[i]
            if t > 0 then
                d_t[i] = t - 1
                local n = d_n[i]
                local e = (n - t + 1) * 256 / n
                local u = e * (256 - e) / 256
                local x = d_x[i] + (d_u[i] - d_x[i]) * e / 256
                local y = d_y[i] + (d_v[i] - d_y[i]) * e / 256 - u / 3
                ioports.gpu.multiply = GC[d_k[i]]
                put(I_BULB, x, y)
                put(I_DOT, x, y)
            end
        end
    end
    norm()
    for i = 1, NW do
        local t = w_t[i]
        if t > 0 then
            w_t[i] = t - 1
            local x, n = w_x[i], w_n[i]
            if w_k[i] == 1 then
                local y = w_y[i] - (48 - t) / 2 - 8
                local w = nwidth(2, n) / 2
                tint(0xE0200818)
                num(2, x - w + 1, y + 2, n)
                tint(GC[w_c[i]])
                num(2, x - w, y, n)
            else
                local z = 100
                if t > 60 then z = 100 + (t - 60) * 9 elseif t < 8 then z = t * 12 end
                local y = w_y[i]
                showword(x, y, z * 4 / 5, L[S_CH2 + math.min(n, 7) - 2], t)
            end
        end
    end
    plain()
    drawglare()
end

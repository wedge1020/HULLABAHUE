-- bot.lua: the other player. It tries all 24 ways to land a pair, one a frame,
-- asks the same rules what would happen, and steers to the best one.
BG, BO = cells(), cells()
BE = newfind()

function botvalue(T, c, rot)
    if not fits(T, c, 2, rot) then return -99999 end
    local g = T.g
    for i = 1, NC do BG[i] = g[i] end
    local c2 = c + DX[rot + 1]
    BG[2 * 6 + c + 1] = T.a
    BG[(2 + DY[rot + 1]) * 6 + c2 + 1] = T.b
    settle(BG, BO)
    local v = 0
    for h = 1, 2 do                                     -- where the halves ended up
        local col = (h == 1) and c or c2
        local i = col + 1
        while BG[i] == 0 do i = i + 6 end
        if h == 2 and c == c2 then i = i + 6 end
        local t = BG[i]
        local row = (i - 1) / 6
        v = v + row * 3
        if row < 4 then v = v - 60 end
        if col == 2 and row < 6 then v = v - 40 end
        for d = i * 4 - 3, i * 4 do
            local j = NB[d]
            if j ~= 0 then
                local u = BG[j]
                if u ~= 0 then
                    if u == t then v = v + 10 elseif u | t == u then v = v + 2 else v = v - 2 end
                end
            end
        end
    end
    local chain = 0
    while chain < 4 and find(BG, BE) > 0 do             -- look up to four bursts ahead
        chain = chain + 1
        v = v + 12 * chain
        local used, new = BE.used, BE.new
        for i = 1, NC do
            local k = BG[i]
            if used[i] ~= 0 then
                v = v + 8
                if not duel then for j = 1, gn do if gm[j] == k and T.made[k] < gc[j] then v = v + 12 end end end
                BG[i] = 0
            elseif new[i] ~= 0 then
                k = new[i]
                if not duel then for j = 1, gn do if gm[j] == k and T.made[k] < gc[j] then v = v + 5 end end end
                BG[i] = k
            end
        end
        settle(BG, BO)
    end
    return v + rand(duel and 12 or 3)
end

script = LSS[1]                                      -- column and turn of each pair, for the demonstrations
function botstep(T)
    local level = T.bot                              -- 1 slow and careless, 2, 3 quick, 4 plays what script[] says
    T.bt = T.bt + 1
    if level == 4 and T.bi == 1 then
        T.bi = 99
        T.bc = script[T.pieces * 2 - 1]
        T.br = script[T.pieces * 2]
        T.bt = -40
    end
    if T.bi <= 24 then
        local i = T.bi - 1
        local n = (level == 1) and 3 or 1
        if T.bt % n == 0 then
            local v = botvalue(T, i % 6, i / 6)
            if level == 1 then v = v + rand(60) end
            if v > T.bv then T.bv = v; T.bc = i % 6; T.br = i / 6 end
            T.bi = T.bi + 1
        end
        return
    end
    local pace = (level == 4) and 18 or (level == 1) and 14 or (level == 2) and 8 or 3
    if T.bt > 0 and T.bt % pace == 0 then
        if T.rot ~= T.br then
            if (T.br - T.rot) % 4 == 3 then turn(T, -1) else turn(T, 1) end
            T.kicks = T.kicks + 1
            if T.kicks > 12 then T.br = T.rot end
        elseif T.c < T.bc then if not shift(T, 1) then T.bc = T.c end
        elseif T.c > T.bc then if not shift(T, -1) then T.bc = T.c end
        elseif level == 1 then
            if fits(T, T.c, T.r + 1, T.rot) then T.r = T.r + 1; T.vy = T.vy - 30; T.drop = 0 else T.lock = 99 end
        else slam(T) end
    end
end

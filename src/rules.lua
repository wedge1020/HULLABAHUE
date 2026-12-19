-- rules.lua: what bursts, and what gets painted. tools/rules.h is the same thing in C.
--
-- A gem is a set of paints: 1 red, 2 yellow, 4 blue, so 3 orange, 5 purple,
-- 6 green and 7, all three, a star. 8 is clear glass (no paint yet), 9 is ink.
--   * Three or more touching gems of one color (1 to 6) burst.
--   * A burst splashes: the paint is added to every group of gems beside it.
--     Glass takes any paint, ink never does.
--   * A star beside a burst goes off and clears its row and its column, ink
--     too. A star in the way of a beam goes off as well.
--
-- A tank is 13 rows of 6 cells, numbered 1 to 78 from the top left; rows 0 and
-- 1 are above the glass.

NC = 78
NEED = 3
STAR, GLASS, INK = 7, 8, 9
NB = {}                                  -- neighbours of cell i: NB[i * 4 - 3 .. i * 4], 0 outside
function rules_init()
    for i = 0, NC - 1 do
        NB[i * 4 + 1] = (i >= 6) and (i - 5) or 0
        NB[i * 4 + 2] = (i < NC - 6) and (i + 7) or 0
        NB[i * 4 + 3] = (i % 6 > 0) and i or 0
        NB[i * 4 + 4] = (i % 6 < 5) and (i + 2) or 0
    end
end

function cells()
    local t = {}
    for i = 1, NC do t[i] = 0 end
    return t
end

-- what one look at a tank found. used: the number of the group a cell bursts
-- with, -1 a star that goes off, -2 in the way of a beam. new: the kind a cell
-- is painted to (0: not painted), dep: how many gems away from the burst,
-- src: the burst cell the paint comes from.
function newfind()
    return { n = 0, ns = 0, used = cells(), new = cells(), dep = cells(), src = cells(),
             col = cells(), cnt = cells(), st = cells() }
end

local fl, fseen = cells(), cells()
local stamp = 0

function find(g, E)
    local used, new = E.used, E.new
    local n, ns = 0, 0
    stamp = stamp + 1
    local st = stamp
    for i = 1, NC do used[i] = 0; new[i] = 0 end
    for i0 = 1, NC do
        local c = g[i0]
        if c > 0 and c < STAR and fseen[i0] ~= st then
            local m, h = 1, 1
            fl[1] = i0
            fseen[i0] = st
            while h <= m do
                local i = fl[h] * 4
                for d = i - 3, i do
                    local j = NB[d]
                    if j ~= 0 and g[j] == c and fseen[j] ~= st then
                        fseen[j] = st
                        m = m + 1
                        fl[m] = j
                    end
                end
                h = h + 1
            end
            if m >= NEED then
                n = n + 1
                E.col[n] = c
                E.cnt[n] = m
                for h = 1, m do used[fl[h]] = n end
            end
        end
    end
    E.n = n
    E.ns = 0
    if n == 0 then return 0 end
    -- stars beside a burst, then whatever their beams reach
    local sl = E.st
    for i = 1, NC do
        if g[i] == STAR then
            for d = i * 4 - 3, i * 4 do
                local j = NB[d]
                if j ~= 0 and used[j] > 0 and used[i] == 0 then
                    used[i] = -1
                    ns = ns + 1
                    sl[ns] = i
                end
            end
        end
    end
    local h = 1
    while h <= ns do
        local s = sl[h] - 1
        for i = 1, NC do
            if g[i] ~= 0 and used[i] == 0 and ((i - 1) % 6 == s % 6 or (i - 1) / 6 == s / 6) then
                used[i] = -2
                if g[i] == STAR then used[i] = -1; ns = ns + 1; sl[ns] = i end
            end
        end
        h = h + 1
    end
    E.ns = ns
    -- the splash runs through the whole group it touches
    stamp = stamp + 1
    st = stamp
    local dep, src = E.dep, E.src
    for i0 = 1, NC do
        local c = g[i0]
        if c ~= 0 and c ~= INK and c ~= STAR and used[i0] == 0 and fseen[i0] ~= st then
            local m, h, add = 1, 1, 0
            fl[1] = i0
            fseen[i0] = st
            while h <= m do
                local k = fl[h]
                dep[k] = 99
                for d = k * 4 - 3, k * 4 do
                    local j = NB[d]
                    if j ~= 0 then
                        if used[j] > 0 then
                            add = add | g[j]
                            dep[k] = 0
                            src[k] = j
                        elseif used[j] == 0 and g[j] == c and fseen[j] ~= st then
                            fseen[j] = st
                            m = m + 1
                            fl[m] = j
                        end
                    end
                end
                h = h + 1
            end
            local c2 = add
            if c ~= GLASS then c2 = c | add end
            if add ~= 0 and c2 ~= c then
                for h = 1, m do new[fl[h]] = c2 end
                local again = m > 1
                while again do                            -- distances, for the look of it
                    again = false
                    for h = 1, m do
                        local k = fl[h]
                        for d = k * 4 - 3, k * 4 do
                            local j = NB[d]
                            if j ~= 0 and new[j] ~= 0 and g[j] == c and dep[j] + 1 < dep[k] then
                                dep[k] = dep[j] + 1
                                src[k] = j
                                again = true
                            end
                        end
                    end
                end
            end
        end
    end
    return n
end

-- let everything fall. off[] gets how many pixels each gem falls; returns true if anything moved
function settle(g, off)
    local moved = false
    for c = 1, 6 do
        local w = NC - 6 + c
        for i = NC - 6 + c, 1, -6 do
            local t = g[i]
            if t ~= 0 then
                if w ~= i then
                    g[w] = t
                    off[w] = (w - i) / 6 * 30
                    g[i] = 0
                    moved = true
                end
                w = w - 6
            end
        end
    end
    return moved
end

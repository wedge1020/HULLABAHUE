-- draw.lua: the screen, text, colors, the beat, the pads, and the one place that waits for a frame.

PX = {}                                  -- pads: frames held (> 0) or since release
PX[1] = { l = -9, r = -9, u = -9, d = -9, a = -9, b = -9, x = -9, y = -9, q = -9, w = -9, st = -9 }
PX[2] = { l = -9, r = -9, u = -9, d = -9, a = -9, b = -9, x = -9, y = -9, q = -9, w = -9, st = -9 }


function rgb(r, g, b, a) return rgba(r, g, b, a) end
-- In integer mode the words 0x7F000000 and up are strings, tables and nil, not
-- numbers: a color put together by hand must not have an alpha of exactly 127.
function fade(c, a)                      -- color c with another alpha
    if a == 127 then a = 126 end
    return c & 0x00FFFFFF | a << 24
end

C_INK   = 0xFF2A1020
C_WHITE = 0xFFFFFFFF
C_CREAM = 0xFFEAF2FF
C_DIM   = 0xFFC898A8
C_GOLD  = 0xFF5CCEFF
C_PINK  = 0xFF9850FF
C_MINT  = 0xFFB4F08C

-- the gems as light: red, green, blue of kind 1 to 9
GR = { 255, 255, 240, 60, 190, 50, 255, 190, 120 }
GG = { 50, 224, 96, 130, 80, 230, 255, 224, 90 }
GB = { 84, 60, 10, 255, 255, 110, 255, 255, 190 }
GC = {}                                  -- the same, as a tint
for i = 1, 9 do GC[i] = rgb(GR[i], GG[i], GB[i], 255) end
HUE = {}                                 -- 60 bright colors around the wheel
PALE = {}                                -- and pale ones, for the star
for i = 0, 59 do
    local f = i % 10 * 20
    local k = i / 10
    local r, g, b = 255, 55, 55
    if k == 0 then g = 55 + f elseif k == 1 then r = 255 - f; g = 255 elseif k == 2 then r = 55; g = 255; b = 55 + f
    elseif k == 3 then r = 55; g = 255 - f; b = 255 elseif k == 4 then r = 55 + f; b = 255 else b = 255 - f end
    HUE[i + 1] = rgb(r, g, b, 255)
    PALE[i + 1] = rgb(128 + r / 2, 128 + g / 2, 128 + b / 2, 255)
end
function hue(n) return HUE[n % 60 + 1] end

tick = 0

function reg(n, x, y, w, h, hx, hy)
    ioports.gpu.region = n
    ioports.gpu.minX = x
    ioports.gpu.minY = y
    ioports.gpu.maxX = x + w - 1
    ioports.gpu.maxY = y + h - 1
    ioports.gpu.hotX = x + hx
    ioports.gpu.hotY = y + hy
end

-- gem sprites: GEM + kind 32 x 32, then white, outline, small (22), middle (52), big (84)
GEM, WGEM, OGEM, SGEM, MGEM, BGEM = 512, 528, 544, 560, 576, 592

function draw_init()
    ioports.gpu.texture = T_S
    atlas_init()
    ioports.gpu.texture = T_B
    reg(0, 0, 0, 640, 360, 0, 0)
    reg(1, 640, 0, 384, 384, 192, 192)
    reg(2, 0, 384, 440, 150, 0, 0)
    ioports.gpu.texture = T_S
end

-- ---- the beat ----------------------------------------------------------------
-- The synth steps once a frame, so counting the tempo along gives the beat.
song = 0
b_tempo, b_phase, b_count, pulse = 120, 0, 0, 0      -- pulse: 255 on the beat, then down to 0
function play(n)
    song = n
    synth.play(SC[n])
    b_tempo = STEMPO[n]
    b_phase = 0
    b_count = 0
end

-- the song of a level, unless the player picked another one in the pause menu
ownsong = 1
function levelsong(n)
    ownsong = n
    play((o_song > 0) and o_song or n)
end

PENTA = { 0, 2, 4, 7, 9, 0, 3, 5, 7, 10 }            -- major, minor
ch_v = 0
-- a note of the running song's scale: step 0 is its key, 5 an octave higher
function chime(step, long)
    local s = (song > 0) and song or SONG_TITLE
    if step > 10 then step = 10 end
    local n = SROOT[s] + step / 5 * 12 + PENTA[step % 5 + 1 + SMIN[s] * 5]
    ch_v = 1 - ch_v
    if long then synth.note(11 + ch_v, snd.chime, n, 26, 15) else synth.note(11 + ch_v, snd.chimeb, n, 10, 12) end
end

-- ---- the backdrop: a curtain and turning rays that take the color of the last burst ----
gl_r, gl_g, gl_b = 160, 80, 220                        -- the light now
gt_r, gt_g, gt_b = 160, 80, 220                        -- where it is going
glare = 0                                              -- a white-out, counts down
spin = 0                                               -- extra turn after a chain
rayang = 0
function light(k) gt_r = GR[k]; gt_g = GG[k]; gt_b = GB[k] end
function backdrop(w)
    local up = pulse / 8
    ioports.gpu.texture = T_B
    ioports.gpu.multiply = rgb(math.min(255, WR[w] + up), math.min(255, WG[w] + up), math.min(255, WB[w] + up), 255)
    put(0, 0, 0)
    gl_r = gl_r + (gt_r - gl_r) / 8
    gl_g = gl_g + (gt_g - gl_g) / 8
    gl_b = gl_b + (gt_b - gl_b) / 8
    rayang = (rayang + 4 + spin) % 25133                -- thousandths of a quarter radian
    if spin > 0 then spin = spin - 1 end
    ioports.gpu.blending("add")
    ioports.gpu.multiply = rgb(gl_r, gl_g, gl_b, 70 + pulse / 5 + math.min(60, spin))
    ioports.gpu.region = 1
    ioports.gpu.x = 320
    ioports.gpu.y = 150
    ioports.gpu.scaleX = 2.1
    ioports.gpu.scaleY = 2.1
    ioports.gpu.angle = rayang * 0.00025
    ioports.gpu.draw("rotozoom")
    ioports.gpu.blending("alpha")
    ioports.gpu.multiply = -1
    ioports.gpu.texture = T_S
end

function adds() ioports.gpu.blending("add") end
function norm() ioports.gpu.blending("alpha"); ioports.gpu.multiply = -1 end

-- the white-out, drawn last
function drawglare()
    if glare > 0 then
        glare = glare - 6
        if glare < 0 then glare = 0 end
        adds()
        fill(0, 0, 640, 360, rgb(255, 240, 255, glare))
        norm()
    end
end

function put(r, x, y)
    ioports.gpu.region = r
    ioports.gpu.x = x
    ioports.gpu.y = y
    ioports.gpu.draw()
end

-- z in percent
function putz(r, x, y, z)
    ioports.gpu.region = r
    ioports.gpu.x = x
    ioports.gpu.y = y
    ioports.gpu.scaleX = z * 0.01
    ioports.gpu.scaleY = z * 0.01
    ioports.gpu.draw("zoom")
end

function tint(c) ioports.gpu.multiply = c end
function plain() ioports.gpu.multiply = -1 end

function fill(x, y, w, h, c)
    ioports.gpu.multiply = c
    ioports.gpu.region = I_PIX
    ioports.gpu.x = x
    ioports.gpu.y = y
    ioports.gpu.scaleX = w * 0.125
    ioports.gpu.scaleY = h * 0.125
    ioports.gpu.draw("zoom")
    ioports.gpu.multiply = -1
end

-- fonts: 0 text, 1 headline, 2 large text, 3 big shiny capitals with a rim (tint them)
function text(f, x, y, s)
    local w = fw[f + 1]
    local b = f * 128
    for i = 1, #s do
        local c = s:byte(i)
        ioports.gpu.region = b + c
        ioports.gpu.x = x
        ioports.gpu.y = y
        ioports.gpu.draw()
        x = x + w[c]
    end
    return x
end

function width(f, s)
    local w = fw[f + 1]
    local x = 0
    for i = 1, #s do x = x + w[s:byte(i)] end
    return x
end

-- a word in the big capitals, centred on x, y; z percent, every letter its own color
function showword(x, y, z, s, n)
    local w = fw[4]
    local p = x * 100 - width(3, s) * z / 2
    for i = 1, #s do
        local c = s:byte(i)
        if c > 96 then c = c - 32 end
        if c ~= 32 then
            ioports.gpu.multiply = hue(n + i * 5)
            putz(384 + c, p / 100, y - 28 * z / 100, z)
        end
        p = p + w[c] * z
    end
    ioports.gpu.multiply = -1
end

-- a plate of any size: nine pieces of one sprite
function box(x, y, w, h)
    ioports.gpu.multiply = -1
    for j = 0, 2 do
        ioports.gpu.y = (j == 0) and y or (j == 1) and y + 12 or y + h - 12
        ioports.gpu.scaleY = (j == 1) and (h - 24) * 0.125 or 1.0
        for i = 0, 2 do
            ioports.gpu.region = I_BOX0 + j * 3 + i
            ioports.gpu.x = (i == 0) and x or (i == 1) and x + 12 or x + w - 12
            ioports.gpu.scaleX = (i == 1) and (w - 24) * 0.125 or 1.0
            ioports.gpu.draw("zoom")
        end
    end
end

-- text broken at spaces to w pixels; mid: centred on x, otherwise from x. Returns the y after it
function para(x, y, s, w, mid)
    local f = fw[1]
    local i, n = 1, #s
    while i <= n do
        local j, k, lx, lw = i, 0, 0, 0                  -- k: the last space that fits, lw: the width up to it
        while j <= n and lx <= w do
            local c = s:byte(j)
            if c == 32 then k = j; lw = lx end
            lx = lx + f[c]
            j = j + 1
        end
        if lx <= w then k = n + 1; lw = lx elseif k == 0 then k = j - 1; lw = lx end
        local p = mid and x - lw / 2 or x
        for q = i, k - 1 do
            local c = s:byte(q)
            put(c, p, y)
            p = p + f[c]
        end
        i = k + 1
        y = y + 18
    end
    return y
end

function ctext(f, x, y, s) text(f, x - width(f, s) / 2, y, s) end
function rtext(f, x, y, s) text(f, x - width(f, s), y, s) end

-- numbers are drawn digit by digit: no string is ever built while playing
function nwidth(f, n)
    local w = fw[f + 1]
    local x = 0
    if n < 0 then x = w[45]; n = -n end
    repeat
        x = x + w[48 + n % 10]
        n = n / 10
    until n == 0
    return x
end

function num(f, x, y, n)
    local w = fw[f + 1]
    local e = x + nwidth(f, n)
    local p = e
    if n < 0 then put(f * 128 + 45, x, y); n = -n end
    repeat
        local c = 48 + n % 10
        p = p - w[c]
        put(f * 128 + c, p, y)
        n = n / 10
    until n == 0
    return e
end

function rnum(f, x, y, n) num(f, x - nwidth(f, n), y, n) end
function cnum(f, x, y, n) num(f, x - nwidth(f, n) / 2, y, n) end

function readpad(i)
    local p = PX[i]
    ioports.inp.gamepad = i - 1
    p.l = ioports.inp.left
    p.r = ioports.inp.right
    p.u = ioports.inp.up
    p.d = ioports.inp.down
    p.a = ioports.inp.A
    p.b = ioports.inp.B
    p.x = ioports.inp.X
    p.y = ioports.inp.Y
    p.q = ioports.inp.L
    p.w = ioports.inp.R
    p.st = ioports.inp.START
end

function frame()
    system.wait()
    tick = tick + 1
    b_phase = b_phase + b_tempo
    if b_phase >= 3600 then b_phase = b_phase - 3600; b_count = b_count + 1 end
    pulse = 255 - b_phase * 255 / 2400
    if pulse < 0 then pulse = 0 end
    readpad(1)
    readpad(2)
end

-- first press, then repeats while held
function rep(v) return v == 1 or (v > 12 and v % 3 == 0) end

rng = 7001
function rand(n)                         -- 0 .. n - 1; stays under 2^24
    rng = (rng * 75 + 74) % 65537
    return rng % n
end

function ease(t) return t * t * (768 - 2 * t) / 65536 end        -- 0..256 to 0..256, slow ends

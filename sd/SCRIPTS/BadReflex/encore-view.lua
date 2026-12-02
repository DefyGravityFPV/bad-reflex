local display, assets = ...
local lcd, Bitmap = display or lcd, assets or Bitmap
local view = {}
local folder = "/SCRIPTS/BadReflex/"
local floor, min, max = math.floor, math.min, math.max
local rect, fill = lcd.drawRectangle, lcd.drawFilledRectangle
local circle, disk = lcd.drawCircle, lcd.drawFilledCircle
local text = lcd.drawText
local rgb = lcd.RGB
local small, medium, bold = SMLSIZE or 0, MIDSIZE or 0, BOLD or 0
local compact = lcd.projected
local solid, dotted = SOLID or 0, DOTTED or 0
local ink, deep, paper = rgb(0x08091A), rgb(0x101325), rgb(0xFFF1E0)
local mist, dim, rust = rgb(0xD0CCDC), rgb(0x676D88), rgb(0xB07B91)
local ruby, guideBlue, good = rgb(0xFF6B91), rgb(0x77DEFB), rgb(0xC4FFD7)
local laneColors = { rgb(0xFED27E), rgb(0x83F2E0), rgb(0xFAA3DC), rgb(0xC9BDFF) }
local laneShade = { rgb(0x211926), rgb(0x12232C), rgb(0x241A31), rgb(0x1A1D39) }
local metal, seam, slate = rgb(0x20263C), rgb(0x455270), rgb(0x151B32)
local chamberColors = { [2] = rgb(0x221B31), [3] = rgb(0x182A38) }
local laneKeys = { "I", "II", "III", "IV" }
local stickLabels = { LEFT = true, UP = true, DOWN = true, RIGHT = true }
local phases = { study = "WATCH", reply = "ANSWER", rest = "BREATHE", result = "QUIET" }
local stageLeft, stageRight, stageTop, stageBottom = 16, 463, 74, 231

local chapters = {
    [2] = {
        name = "THE HOUR THAT WOULDN'T END",
        { key = "bellmouth", name = "THE BELLMOUTH", tag = "RHYTHM · THE FOUNDRY", color = 0xFFBC76,
            title = "THE BELLS WON'T STOP",
            line = "The sunrise comes back. The city still rings.",
            second = "Something in the foundry has swallowed the hour." },
        { key = "wax-usher", name = "THE WAX USHER", tag = "RESTS · THE CANDLE FOYER", color = 0xFFBC8C,
            title = "HE LEAVES A BEAT EMPTY",
            line = "A wax usher opens one eye as you enter.",
            second = "'Even a bell has to breathe,' he says." },
        { key = "organ", name = "THE FOUR-TONGUED ORGAN", tag = "ANSWER · THE PIPE WELL", color = 0xD7F284,
            title = "SOMETHING CALLS BACK",
            line = "Four tongues roll out of the organ pipes.",
            second = "One calls to you. A different one wants an answer." },
        { key = "widow", name = "THE MNEMONIC WIDOW", tag = "MEMORY · THE LOOM", color = 0xFFA1D1,
            title = "SHE KEEPS THE LAST SOUND",
            line = "The Bellmouth coughs up four sounds.",
            second = "The Widow knots them into a road through the dark." },
        { key = "porcelain", name = "THE PORCELAIN ECHO", tag = "FILTER · THE MIRROR ROOM", color = 0xAFE8FF,
            title = "THE ECHO HAS A CRACK",
            line = "Your last sound passes from cup to cup.",
            second = "Some of the cups break before they can answer." },
        { key = "knock", name = "THE KNOCK BEHIND THE WALL", tag = "TIMING · THE PAPER HALL", color = 0xFFD086,
            title = "DON'T OPEN THE DOOR",
            line = "Something knocks from behind the wallpaper.",
            second = "It knows exactly how long you've been awake." },
        { key = "chairs", name = "THE CONDUCTOR OF EMPTY CHAIRS", tag = "MISSING MARK · THE RECITAL", color = 0xF5A1CB,
            title = "ONE CHAIR IS TOO QUIET",
            line = "Every chair gets a turn except for one.",
            second = "The Conductor raises a hand for the empty part." },
        { key = "minute-eater", name = "THE MINUTE EATER", tag = "TEMPO · THE EMPTY TOWER", color = 0xD6C5FF,
            title = "IT BITES THE NEXT MINUTE",
            line = "A tower moth bites through the ribbon of time.",
            second = "The minute it eats leaves an open stair." },
        { key = "clock", name = "THE CLOCK WITH NO HANDS", tag = "REVERSE · THE OBSERVATORY", color = 0x93EFE0,
            title = "TURN THE HOUR OVER",
            line = "The road ends at a clock with no hands.",
            second = "It has put the next minute on the wrong side." },
        { key = "clock", sound = "encore-end2", name = "RETURN TO THE STREET", color = 0x93EFE0,
            title = "THE CITY SKIPS A BEAT",
            line = "The bells stop. You can hear the fuse breathing.",
            second = "Something inside it has been listening." },
    },
    [3] = {
        name = "THE CITY INSIDE THE FUSE",
        { key = "teeth", name = "THE CARTOGRAPHER OF TEETH", tag = "ROUTE · THE BURIED STREETS", color = 0xC5E884,
            title = "A CITY INSIDE THE FUSE",
            line = "The fuse splits and a little city opens below.",
            second = "Its street map has teeth. They know your name." },
        { key = "stairwell", name = "THE STAIRWELL THAT BREATHES", tag = "CROSS · THE LUNG STAIRS", color = 0x8DF0CB,
            title = "THE STAIRS DRAW BREATH",
            line = "The map ends at a stair that inhales.",
            second = "Its landings change while you stand on them." },
        { key = "lantern-eel", name = "THE LANTERN EEL", tag = "FOLLOW · THE BLACK CANAL", color = 0xFFDB80,
            title = "A LANTERN SWIMS PAST",
            line = "In the canal, a string of lights looks back.",
            second = "Stay near the wake. The dark moves differently." },
        { key = "cabinet", name = "THE CABINET OF HANDS", tag = "THREAD · THE GLOVE ROOM", color = 0x97ECD4,
            title = "THE DRAWERS REACH OUT",
            line = "The canal ends in a cabinet of borrowed gloves.",
            second = "Each drawer holds a hand waiting for a signal." },
        { key = "winder", name = "THE HAND THAT WOUND THE WORLD", tag = "ANCHOR · THE WINDING ROOM", color = 0xFFAC90,
            title = "THE WORLD HANGS BY THREADS",
            line = "A hand lifts the city by its wires.",
            second = "The streets stay in place only while you anchor them." },
        { key = "glass-choir", name = "THE CHOIR UNDER GLASS", tag = "ECHO · THE GLASS VAULT", color = 0xCABFFF,
            title = "THE GLASS HOLDS AN ECHO",
            line = "The wires sing into a vault behind the street.",
            second = "The Choir moves one mouth at a time." },
        { key = "count-door", name = "THE DOOR THAT COUNTS", tag = "STEP · THE DOOR WITHIN", color = 0xFFA3AD,
            title = "IT COUNTS WHO GOES IN",
            line = "Beyond the vault is a door inside a door.",
            second = "Every crossing makes it open its eyes wider." },
        { key = "seamstress", name = "THE SEAMSTRESS OF GRAVITY", tag = "TURN · THE THREAD LOFT", color = 0xFFC6FC,
            title = "THE STREETS TURN OVER",
            line = "A seamstress lifts the rooftops by a single thread.",
            second = "She hems the pavement to the underside of the sky." },
        { key = "audience", name = "THE LAST AUDIENCE", tag = "RELAY · THE EMPTY THEATRE", color = 0xCDB2FF,
            title = "THE BALCONIES WATCH BACK",
            line = "One unused theatre waits at the center of the fuse.",
            second = "Its audience has been waiting for your entrance." },
        { key = "audience", sound = "encore-end3", name = "THE STREET ABOVE", color = 0xCDB2FF,
            title = "THE LIGHT STAYS ON",
            line = "When the curtain falls, the city hears itself.",
            second = "The Clerk leaves the window open." },
    },
}

local function round(x) return floor(x + 0.5) end
local function clamp(x, low, high) return min(high, max(low, x)) end

local function line(x, y, x2, y2, color, pattern)
    lcd.drawLine(round(x), round(y), round(x2), round(y2), pattern or solid, color)
end

local function width(label, flags)
    if lcd.sizeText then return lcd.sizeText(label, flags) end
    return #label * ((flags & medium) ~= 0 and 12 or 7)
end

local function lettering(label, x, y, w, color, style, centered)
    if not label or label == "" then return end
    if lcd.translate then label = lcd.translate(label) or label end
    style = style or small
    if width(label, style) > w and style ~= small then style = small end
    if width(label, style) > w then
        while label ~= "" and width(label .. "...", style) > w do
            local shorter, removed = string.gsub(label, "[%z\1-\127\194-\244][\128-\191]*$", "")
            label = removed > 0 and shorter or ""
        end
        label = label .. "..."
    end
    text(centered and round(x + (w - width(label, style)) / 2) or x, y, label, color + style)
end

local function brackets(x, y, w, h, color)
    local l = min(11, floor(w * 0.3), floor(h * 0.45))
    line(x, y, x+l, y, color)
    line(x, y, x, y+l, color)
    line(x+w, y, x+w-l, y, color)
    line(x+w, y, x+w, y+l, color)
    line(x, y+h, x+l, y+h, color)
    line(x, y+h, x, y+h-l, color)
    line(x+w, y+h, x+w-l, y+h, color)
    line(x+w, y+h, x+w, y+h-l, color)
end

local function sigil(lane, x, y, size, color)
    if lane == 1 then
        rect(x-size, y-size, 2*size+1, 2*size+1, color)
    elseif lane == 2 then
        line(x, y-size, x+size, y, color)
        line(x+size, y, x, y+size, color)
        line(x, y+size, x-size, y, color)
        line(x-size, y, x, y-size, color)
    elseif lane == 3 then
        circle(x, y, size, color)
    else
        line(x, y-size, x+size, y+size, color)
        line(x, y-size, x-size, y+size, color)
        line(x-size, y+size, x+size, y+size, color)
    end
    fill(x-1, y-1, 3, 3, color)
end

view.signalMark = sigil

local images = {}
local artGroup
local function beginArt(group)
    if artGroup ~= group then
        images = {}
        artGroup = group
    end
end

local function drawArt(file, x, y)
    if not file or not Bitmap or not Bitmap.open or not lcd.drawBitmap then return false end
    local image = images[file]
    if image == nil then
        local ok, opened = pcall(Bitmap.open, folder .. file)
        image = ok and opened or false
        images[file] = image
    end
    if image then lcd.drawBitmap(image, x, y) end
    return image ~= false
end

function view.releaseArt()
    images, artGroup = {}, nil
    if assets then assets.reset() end
end

function view.signalBackdrop()
    return assets and assets.paint and assets.paint(lcd, folder .. "backdrop-signal-hall.bmp", ink)
end

function view.tuningBackdrop()
    return assets and assets.paint and assets.paint(lcd, folder .. "backdrop-undertone-lock.bmp", ink)
end

function view.title(chapter)
    return chapters[chapter] and chapters[chapter].name
end

function view.scene(chapter, boss)
    local group = chapters[chapter]
    local card = group and group[boss]
    if not card then return end
    return {
        chapter = chapter, bossIndex = boss, place = card.name, title = card.title,
        line = card.line, second = card.second, color = card.color,
        art = "encore-" .. card.key .. ".bmp", sound = card.sound or "encore-" .. card.key,
    }
end

local function fallbackArt(color, top, bottom)
    local center = floor((bottom + top) / 2)
    for i = 0, 6 do
        local x = 24 + i * 61
        local ridge = top + 7 + i % 3 * 20
        line(x, bottom, x+27, ridge, dim)
        line(x+27, ridge, x+47, center, dim)
        line(x+47, center, x+32, bottom, laneShade[4])
    end
    for r = 20, 48, 14 do circle(240, center, r, dim) end
    sigil(2, 240, center, 17, color)
    disk(240, center, 3, paper)
end

local function drawCabinetScene(card, elapsed, duration)
    local accent = rgb(card.color)
    local chamber = chamberColors[card.chapter]
    local key = string.sub(card.art, 1, -5)
    if not (lcd.encoreBackdrop and lcd.encoreBackdrop(key)) then
        fill(0, 0, 480, 320, ink)
        fill(0, 37, 480, 167, chamber)
        for i = 0, 7 do
            local x = i * 62
            local ridge = 117 + i % 3 * 13
            fill(x, ridge, 45, 204 - ridge, slate)
            line(x + 6, ridge - 4, x + 23, ridge - 24, metal)
            line(x + 23, ridge - 24, x + 39, ridge - 4, metal)
            fill(x + 8, ridge + 9, 28, 2, metal)
            fill(x + 19, ridge + 20, 3, 21, metal)
        end
        fill(147, 51, 186, 119, ink)
        brackets(147, 51, 185, 118, accent)
        fill(160, 62, 160, 10, metal)
        fill(160, 146, 160, 10, metal)
        if not lcd.encorePicture(key, 160, 72) then
            fill(160, 72, 160, 73, slate)
            circle(240, 109, 27, seam)
            circle(240, 109, 18, accent)
            sigil(2, 240, 109, 8, paper)
        end
        for i = 0, 8 do
            local x = 161 + i * 19
            fill(x, 63, 4, 2, i < card.bossIndex and accent or seam)
            fill(x, 153, 4, 2, seam)
        end
    end
    fill(0, 0, 480, 36, ink)
    fill(0, 34, 480, 2, seam)
    fill(16, 9, 3, 17, accent)
    lettering(string.format("CHAPTER %02d / %s", card.chapter, view.title(card.chapter)), 27, 10, 340, mist, small)
    lettering(string.format("%02d / 09", min(9, card.bossIndex)), 388, 10, 72, accent, bold, true)
    brackets(11, 44, 457, 152, accent)
    fill(0, 204, 480, 116, ink)
    fill(0, 204, 480, 2, seam)
    local covered = floor(480 * clamp(elapsed / duration, 0, 1))
    if covered > 0 then fill(0, 204, covered, 2, accent) end
    fill(15, 214, 450, 44, slate)
    fill(15, 214, 4, 44, accent)
    lettering(card.place, 29, 219, 421, accent, small)
    lettering(card.title, 29, 235, 421, paper, medium)
    lettering(card.line, 29, 267, 420, paper, bold)
    lettering(card.second, 29, 288, 420, mist, small)
end

function view.drawScene(card, elapsed, duration)
    if not assets and lcd.encorePicture then return drawCabinetScene(card, elapsed or 0, duration or 6) end
    beginArt(card.art)
    local color = rgb(card.color)
    if not assets or not assets.paint(lcd, folder .. card.art, ink) then
        fill(0, 0, 480, 320, ink)
        if not drawArt(card.art, 0, 0) then fallbackArt(color, 0, 219) end
    end
    brackets(10, 10, 458, 198, dim)
    local hold = duration or 6
    local covered = floor(480 * clamp(elapsed or 0, 0, hold) / hold)
    fill(0, 220, 480, 2, dim)
    if covered > 0 then fill(0, 220, covered, 2, color) end
    lettering(string.format("CHAPTER %d / %s", card.chapter, card.place), 19, 230, 440, color, small)
    lettering(card.title, 19, 249, 440, paper, medium)
    lettering(card.line, 19, 280, 440, mist, small)
    lettering(card.second, 19, 299, 440, mist, small)
end

local function drawHeader(cue, card, accent)
    fill(0, 0, 480, 71, chamberColors[cue.chapter])
    fill(8, 0, 284, 53, deep)
    fill(8, 0, 2, 53, accent)
    local art = "encore-head-" .. card.key .. ".bmp"
    if not drawArt(art, 298, 0) then sigil(4, 424, 26, 19, dim) end
    fill(294, 0, 4, 54, seam)
    fill(470, 0, 2, 54, seam)
    fill(298, 53, 172, 1, accent)
    lettering(string.format("%02d / %d OF %d", cue.chapter, cue.bossIndex, cue.bossCount or 9), 16, 5, 83, accent, small)
    lettering(view.title(cue.chapter), 105, 5, 182, mist, small)
    lettering(card.name, 16, 22, 275, paper, bold)
    lettering(string.gsub(card.tag, " · ", " / "), 16, 41, 272, mist, small)
    fill(15, 55, 450, 15, ink)
    local total, phase = cue.phrases or 1, cue.phrase or 1
    for i = 1, total do
        local band = floor(161 / total)
        local x = 19 + (i-1) * band
        fill(x, 60, band-3, 5, i < phase and good or i == phase and accent or dim)
    end
    lettering((cue.practice and "REHEARSAL" or string.format("PHRASE %d/%d", phase, total)), 187, 55, 135, mist, small)
    lettering(tostring(cue.score or 0), 307, 55, 77, mist, small)
    for i = 1, cue.maxContacts or 3 do sigil(2, 409+(i-1)*17, 62, 4, i <= (cue.contacts or 0) and ruby or dim) end
end

local function drawBackdrop(card, accent, cue)
    fill(10, 72, 462, 161, metal)
    if not drawArt("encore-arena-"..card.key..".bmp", stageLeft, stageTop) then
        fill(stageLeft, stageTop, 448, 158, ink)
        for i = 1, 8 do
            local x = 17 + i * 48
            local y = stageTop + 19 + i % 3 * 12
            line(x, 230, x, y + 12, slate)
            line(x, y + 12, x + 13, y, slate)
            line(x + 13, y, x + 32, y, slate)
        end
        if cue.moves then
            for i = 1, 4 do
                local y = 96 + i * 27
                line(19, y, 460, y, slate)
            end
        end
    end
    rect(stageLeft, stageTop, 448, 158, dim)
    -- The set flickers a few small practical lights. The hit line and instructions stay steady.
    local beat = floor((cue.elapsed or 0) * 4)
    for i = 1, 5 do
        local x = 23 + i * 72
        if (beat + i * 2) % 13 < 3 then fill(x, stageTop+2, 5, 2, accent) end
    end
    brackets(stageLeft, stageTop, stageRight-stageLeft, stageBottom-stageTop, accent)
end

local function phaseLine(cue, accent)
    local y = cue.moves and 70 or 81
    local label = phases[cue.phase] or "READY"
    if cue.restBeat then label = "SILENCE"
    elseif cue.phase == "reply" and cue.open and not cue.strikeLine then label = "PLAY NOW" end
    fill(26, y, 93, 15, ink)
    lettering(label, 31, y, 82, cue.open and good or accent, small)
    if cue.mode and cue.mode ~= "" then
        fill(330, y, 123, 15, ink)
        lettering(cue.mode, 332, y, 119, accent, small, true)
    end
    if cue.duration and cue.duration > 0 then
        local progress = clamp((cue.remaining or 0) / cue.duration, 0, 1)
        fill(128, y+5, 190, 3, deep)
        local left = floor(190 * progress)
        if left > 0 then fill(128, y+5, left, 3, cue.open and good or accent) end
    end
end

local function drawTimeline(cue)
    local center = 99
    local judgement = 196
    for lane = 1, 4 do
        local x = center + (lane-1) * 94
        local onLine = cue.lane == lane and cue.open
        local answered = cue.strikeLine and cue.lane == lane and cue.phase == "rest"
        fill(x-35, 102, 71, 120, laneShade[lane])
        fill(x-32, 104, 65, 116, deep)
        line(x-32, 104, x-32, 218, seam)
        line(x+32, 104, x+32, 218, seam)
        line(x, 111, x, 215, slate, dotted)
        for i = 0, 3 do
            local y = 120 + i*20
            fill(x-29, y, 6, 1, seam)
            fill(x+24, y, 6, 1, seam)
        end
        if onLine or answered then
            fill(x-28, judgement-13, 56, 27, laneShade[lane])
            brackets(x-27, judgement-13, 54, 26, answered and good or paper)
        end
        local lineColor = cue.strikeLine and (answered and good or onLine and paper or mist) or laneColors[lane]
        fill(x-31, judgement-1, 63, 3, lineColor)
        if answered then sigil(lane, x, judgement, 8, good) end
    end
    for _, note in ipairs(cue.notes or {}) do
        local lane = note.lane
        local y = round(108 + clamp(note.progress or 0, 0, 1) * (judgement-108))
        if lane and lane >= 1 and lane <= 4 then
            local x = center + (lane-1) * 94
            fill(x-14, y-9, 29, 19, laneShade[lane])
            sigil(lane, x, y, note.open and 8 or 6, note.open and paper or laneColors[lane])
        elseif lane == 0 then
            fill(217, y-7, 46, 16, deep)
            lettering("REST", 217, y-7, 46, cue.restBeat and paper or mist, small, true)
        end
    end
    if cue.phase == "study" and cue.lane then
        local x = center + (cue.lane-1) * 94
        brackets(x-26, 125, 52, 45, laneColors[cue.lane])
        sigil(cue.lane, x, 147, 10, laneColors[cue.lane])
    end
end

local function drawMemory(cue, accent)
    local history = cue.history or {}
    local count = #history
    local step = min(57, floor(380 / max(1, count)))
    local x = floor(240 - (count-1)*step/2)
    for i, lane in ipairs(history) do
        local active = i == cue.historyIndex
        local cracked = cue.cracked and cue.cracked[i]
        local answered = cue.motif == "porcelain" and cue.phase == "reply" and i < cue.historyIndex and not cracked
        fill(x-20, 119, 41, 45, laneShade[lane])
        brackets(x-20, 119, 40, 44, cracked and dim or active and paper or answered and good or accent)
        sigil(lane, x, 140, active and 9 or 7, cracked and dim or active and paper or answered and good or laneColors[lane])
        if cracked then
            line(x-12, 128, x+12, 152, ruby)
            line(x+12, 128, x-12, 152, ruby)
        end
        lettering(tostring(i), x-14, 168, 28, active and paper or mist, small, true)
        x = x + step
    end
    if cue.lane and cue.open then
        fill(141, 185, 198, 28, deep)
        lettering("ANSWER " .. laneKeys[cue.lane], 141, 187, 198, laneColors[cue.lane], bold, true)
    elseif cue.phase == "study" then
        lettering("WATCH THE ORDER", 70, 186, 340, accent, bold, true)
    end
end

local function drawCall(lane)
    if not lane then return end
    fill(24, 118, 35, 58, deep)
    lettering("CALL", 25, 122, 33, dim, small, true)
    sigil(lane, 42, 150, 8, laneColors[lane])
end

local function drawHazards(cue)
    for _, bar in ipairs(cue.hazards or {}) do
        local x = clamp(round(bar.x), stageLeft+1, stageRight)
        local y = clamp(round(bar.y), stageTop+1, stageBottom)
        local x2 = clamp(round(bar.x + bar.w), stageLeft+1, stageRight)
        local y2 = clamp(round(bar.y + bar.h), stageTop+1, stageBottom)
        if x2 > x and y2 > y then
            if bar.active then fill(x, y, x2-x, y2-y, rgb(0x48223B)) end
            brackets(x, y, x2-x, y2-y, bar.active and ruby or rust)
            line(x, y, x2, y, bar.active and ruby or rust, bar.active and solid or dotted)
            line(x, y2, x2, y2, bar.active and ruby or rust, bar.active and solid or dotted)
        end
    end
end

local function drawMovement(cue)
    drawHazards(cue)
    local target = cue.target
    local waypoint = cue.waypoint
    if waypoint then
        local x, y = round(waypoint.x), round(waypoint.y)
        local radius = min(round(waypoint.r or 10), x-stageLeft, stageRight-x, y-stageTop, stageBottom-y)
        if radius > 2 then
            brackets(x-radius, y-radius, radius*2, radius*2, guideBlue)
            sigil(2, x, y, min(4, radius), guideBlue)
        end
    end
    if target then
        local x, y = round(target.x), round(target.y)
        local radius = min(round(target.r or 13), x-stageLeft, stageRight-x, y-stageTop, stageBottom-y)
        local color = cue.open and good or guideBlue
        if radius > 2 then
            circle(x, y, radius, color)
            if radius > 6 then circle(x, y, radius-4, dim) end
            local mark = cue.lane or (target.kind == "cross" and 2 or target.kind == "relay" and 4 or 1)
            sigil(mark, x, y, min(radius-1, 6), cue.lane and laneColors[cue.lane] or color)
            if target.charge and target.charge > 0 then
                local barY = min(stageBottom-2, y + radius + 2)
                local progress = round((radius*2) * clamp(target.charge, 0, 1))
                fill(x-radius, barY, radius*2, 2, deep)
                if progress > 0 then fill(x-radius, barY, progress, 2, color) end
            end
        end
    end
    if cue.x and cue.y then
        local x, y = round(cue.x), round(cue.y)
        disk(x, y, 5, ruby)
        fill(x-1, y-1, 3, 3, paper)
    end
end

local function drawBank(cue, bindings)
    fill(10, 236, 462, 32, metal)
    fill(16, 240, 447, 24, ink)
    fill(20, 249, 30, 4, seam)
    fill(429, 249, 30, 4, seam)
    for lane = 1, 4 do
        local x = 57 + (lane-1) * 94
        local current = not cue.strikeLine and cue.lane == lane
        fill(x, 238, 85, 28, laneShade[lane])
        fill(x, 238, 85, 2, current and laneColors[lane] or dim)
        if current and cue.open then brackets(x, 238, 84, 27, paper) end
        sigil(lane, x+14, 253, 5, laneColors[lane])
        lettering(bindings and bindings[lane] or laneKeys[lane], x+23, 245, 58, paper, small, true)
    end
end

local function laneAction(lane, bindings)
    local label = bindings and bindings[lane]
    if not label then return "PLAY LANE " .. laneKeys[lane] .. " NOW" end
    if bindings.downOnly then return "MOVE " .. label .. " DOWN NOW", "Flip each fully up to play it again." end
    if stickLabels[label] then return "NUDGE " .. label .. " NOW", "Return to center after the note." end
    local lever, direction = string.match(label, "^(S%u) (%u+)$")
    if lever then
        return "MOVE " .. lever .. " " .. (direction == "DN" and "DOWN" or direction) .. " NOW",
            "Return the lever to center after the note."
    end
    return "FLIP " .. label .. " NOW", "Move the switch once, then wait."
end

local function battleCopy(cue, bindings)
    local action, rearm
    if cue.open and cue.lane and not cue.strikeLine then action, rearm = laneAction(cue.lane, bindings) end
    if cue.feedback == "WAIT FOR THE MARK" then
        return "TOO EARLY", cue.strikeLine and cue.detail or "Wait for the solid mark.", ruby
    elseif cue.feedback == "WRONG MARK / WATCH IT AGAIN" then
        return "WRONG SIGNAL / TRY THE SAME PHRASE", "Watch the marks before answering.", ruby
    elseif cue.feedback == "TIME TO LISTEN AGAIN" then
        return "MISSED / LISTEN AGAIN", "The same phrase will return.", ruby
    elseif cue.feedback == "LET THE SILENT BEAT PASS" then
        return "REST BEAT / LEAVE THE SWITCHES STILL", "The same phrase will return.", ruby
    elseif cue.feedback == "SETTLE INSIDE THE BLUE MARK" then
        return cue.feedback, cue.detail, guideBlue
    elseif cue.feedback == "THE RED PLATE CAUGHT YOU" then
        return cue.feedback, cue.detail, ruby
    elseif cue.feedback == "MARK ANSWERED" then
        return "CORRECT / NEXT NOTE", "Wait for the next cue.", good
    elseif action then
        return action, rearm or cue.detail, paper
    elseif cue.teachingBell and cue.phase == "study" then
        return "WATCH THE FOUR NOTES", "Keep the switches still. Your turn comes next.", paper
    end
    return cue.feedback or cue.instruction, cue.detail, cue.feedback and good or paper
end

function view.drawBattle(cue, bindings)
    local group = chapters[cue.chapter]
    local card = group and group[cue.bossIndex]
    if not card then return end
    local accent = rgb(card.color)
    beginArt(card.key)
    fill(0, 0, 480, 320, ink)
    drawHeader(cue, card, accent)
    drawBackdrop(card, accent, cue)
    local memorizing = cue.motif == "memory" or cue.mode == "REVERSE" or cue.history and #cue.history > 0
    if cue.moves and not (cue.phase == "study" and memorizing) then drawMovement(cue)
    elseif memorizing then drawMemory(cue, accent)
    else drawTimeline(cue) end
    drawCall(cue.callLane)
    phaseLine(cue, accent)
    drawBank(cue, bindings)
    local instruction, detail, inkColor = battleCopy(cue, bindings)
    fill(10, 272, 462, 44, slate)
    fill(10, 272, 4, 44, inkColor)
    lettering(instruction, 22, 274, 440, inkColor, bold)
    lettering(detail, 22, compact and 293 or 296, 440, mist, small)
end

function view.drawResult(cue, campaignComplete, selected)
    local group = chapters[cue.chapter]
    local card = group and group[cue.bossIndex]
    if not card then return end
    view.drawBattle(cue)
    local accent = rgb(card.color)
    local failed = cue.screen == "dead"
    fill(53, 100, 374, 130, ink)
    brackets(53, 100, 373, 129, failed and ruby or accent)
    lettering(failed and "YOU LOST THE COUNT" or campaignComplete and "CHAPTER CLEARED" or "THE ROOM IS QUIET", 65, 118, 350, failed and ruby or paper, medium, true)
    local retry = failed and "Retry this boss" or "Play again"
    local second = "Return to chapters"
    lettering((selected == 2 and "  " or "> ") .. retry, 83, 161, 317, selected == 2 and mist or accent, bold, true)
    lettering((selected == 2 and "> " or "  ") .. second, 83, 189, 317, selected == 2 and accent or mist, bold, true)
end

return view

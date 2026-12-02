-- Reference color LCD composition. All play effects leave the exact collision boundary visible.
local display, images = ...
local lcd, Bitmap = display or lcd, images or Bitmap
local view = {}
local fill, rect, line, text = lcd.drawFilledRectangle, lcd.drawRectangle, lcd.drawLine, lcd.drawText
local circle, disk, triangle = lcd.drawCircle, lcd.drawFilledCircle, lcd.drawFilledTriangle
local floor, ceil, min, max, abs = math.floor, math.ceil, math.min, math.max, math.abs
local sin, cos = math.sin, math.cos
local small, medium, bold = SMLSIZE or 0, MIDSIZE or 0, BOLD or SMLSIZE or 0
local solid = SOLID or 0
local dotted = DOTTED or solid
local rgb = lcd.RGB
local ink, night, panel = rgb(0x070A15), rgb(0x0B1023), rgb(0x111A36)
local outline, cityNear = rgb(0x29345C), rgb(0x131C3C)
local rain, wire, glassShade = rgb(0x243C5D), rgb(0x214F75), rgb(0x172659)
local blue, ice, aqua = rgb(0x3C64FF), rgb(0x86DCFF), rgb(0x75FFE1)
local bone, muted, gold = rgb(0xF5F5FF), rgb(0xA9B8D7), rgb(0xFFD263)
local red, coral, rose = rgb(0xFF375E), rgb(0xFF8194), rgb(0xAE2254)
local railFill, railBright, railWarn = rgb(0x5F34A1), rgb(0xE9BBFF), rgb(0x956FED)
local lime, limeDark, limeWarn = rgb(0xDBFF6F), rgb(0x60881F), rgb(0x82AA51)
local glassEdge, glassFace, eyeShade = rgb(0x536FC5), rgb(0x3760B1), rgb(0xB78F49)
local beamFloor, beamSpark = rgb(0x17434B), rgb(0xF0FFD1)
local guardEdge, guardStripe = rgb(0xFF769C), rgb(0x622747)
local clerkCoat, clerkSkin, clerkDesk = rgb(0x383C37), rgb(0x9D9479), rgb(0x49313B)
local inkpad, stampEdge, stampWarn = rgb(0x6B303C), rgb(0xFFB166), rgb(0xB57C64)
local x0, y0, x1, y1 = 18, 67, 462, 271
local artFolder = "/SCRIPTS/BadReflex/"

local encounters = {
    { label="BLACKOUT SIGN", name="THE BLACK GLASS HERON", key="heron" },
    { label="AFTER HOURS", name="THE NIGHT CLERK", key="clerk" },
    { label="SERVICE BELOW", name="THE BELL BENEATH", key="bell" },
    { label="LOST PROPERTY", name="THE COAT COLLECTOR", key="coat" },
    { label="TERMINAL RESERVOIR", name="THE DROWNED CONDUCTOR", key="conductor" },
    { label="NIGHT AQUARIUM", name="THE AQUARIUM MOON", key="moon" },
    { label="LANTERN CHAMBER", name="THE PARLIAMENT OF MOTHS", key="moth" },
    { label="CITY PATTERN", name="THE UNMAKER", key="unmaker" },
    { label="DAWN OFFICE", name="THE FALSE SUN", key="sun" },
}
local titleChoices = { "Start", "Input Setup", "Credits", "Exit to EdgeTX" }
local fullTitleChoices = { "Start Chapter 1", "Input Setup", "Credits", "Chapters 2 + 3", "Exit to EdgeTX" }
local pauseChoices = { "Resume", "Input Setup", "Exit to Title", "Exit to EdgeTX" }
local defeatChoices = { "Retry Fight", "New Story", "Title" }
local victoryChoices = { "Replay Story", "New Seed", "Title" }
local rooms = {
    stairs = { sky=rgb(0x101829), face=rgb(0x263754), shadow=rgb(0x202846), edge=rgb(0x435E74), cue=ice },
    hall = { sky=rgb(0x1E1228), face=rgb(0x362140), shadow=rgb(0x2B1A35), edge=rgb(0x62465D), cue=railBright },
    orbit = { sky=rgb(0x0B2029), face=rgb(0x204650), shadow=rgb(0x173137), edge=rgb(0x416368), cue=coral },
    stamps = { sky=rgb(0x231522), face=rgb(0x462B3A), shadow=rgb(0x2E1E31), edge=rgb(0x5D495C), cue=stampEdge },
    ladders = { sky=rgb(0x13252A), face=rgb(0x254542), shadow=rgb(0x1E3339), edge=rgb(0x465B5D), cue=railBright },
    doors = { sky=rgb(0x191528), face=rgb(0x46354C), shadow=rgb(0x2B233C), edge=rgb(0x62536A), cue=lime },
    bell = { sky=rgb(0x171925), face=rgb(0x3F374C), shadow=rgb(0x2B283F), edge=rgb(0x676179), cue=gold },
    coats = { sky=rgb(0x21182B), face=rgb(0x482F52), shadow=rgb(0x351F3D), edge=rgb(0x654964), cue=railBright },
    conductor = { sky=rgb(0x0A2129), face=rgb(0x234952), shadow=rgb(0x16333B), edge=rgb(0x41646B), cue=ice },
    tide = { sky=rgb(0x0A202F), face=rgb(0x17465B), shadow=rgb(0x112D49), edge=rgb(0x375C76), cue=aqua },
    moths = { sky=rgb(0x221B2A), face=rgb(0x442F3A), shadow=rgb(0x362435), edge=rgb(0x6F4F58), cue=gold },
    seam = { sky=rgb(0x131E34), face=rgb(0x263F5A), shadow=rgb(0x192E49), edge=rgb(0x476680), cue=railBright },
    eclipse = { sky=rgb(0x251D23), face=rgb(0x4D3A34), shadow=rgb(0x3B292B), edge=rgb(0x695147), cue=stampEdge },
}
local art, artTried
local fightArt, resultArt, resultArtEncounter
local lastScreen

local function rounded(value)
    return floor(value + 0.5)
end

local function clamp(value, low, high)
    return min(high, max(low, value))
end

local function measured(value, style)
    if lcd.sizeText then return lcd.sizeText(value, style) end
    return #value * (style == medium and 11 or 7)
end

local function centered(x, y, value, color, style)
    style = style or small
    text(floor(x - measured(value, style) / 2), y, value, color + style)
end

local function fitLine(x, y, w, h, value, color, style)
    local width, height = measured(value, style)
    if width > w and style == medium then
        style = bold
        width, height = measured(value, style)
    end
    if width > w and style ~= small then
        style = small
        width, height = measured(value, style)
    end
    if width <= w then
        height = height or (style == medium and 24 or style == bold and 16 or 12)
        text(x, y + max(0, floor((h - height) / 2)), value, color + style)
    end
end

local function paragraph(x, y, w, value, color, limit)
    if lcd.translate then value = lcd.translate(value) or value end
    local words, used = "", 0
    local characters = value and string.find(value, "[\227-\237]") and not string.find(value, "%s")
    local pattern = characters and "[%z\1-\127\194-\244][\128-\191]*" or "%S+"
    for word in string.gmatch(value or "", pattern) do
        local joined = words == "" and word or words .. (characters and "" or " ") .. word
        if words ~= "" and measured(joined, small) > w then
            text(x, y + used * 18, words, color + small)
            used, words = used + 1, word
            if used == limit then return end
        else
            words = joined
        end
    end
    if words ~= "" then text(x, y + used * 18, words, color + small) end
end

local function cornerFrame(x, y, w, h, color, corners)
    rect(x, y, w, h, color)
    local right, bottom = x + w - 1, y + h - 1
    line(x, y, x + 13, y, solid, corners)
    line(x, y, x, y + 11, solid, corners)
    line(right - 13, y, right, y, solid, corners)
    line(right, y, right, y + 11, solid, corners)
    line(x, bottom, x + 13, bottom, solid, corners)
    line(x, bottom - 11, x, bottom, solid, corners)
    line(right - 13, bottom, right, bottom, solid, corners)
    line(right, bottom - 11, right, bottom, solid, corners)
end

local function option(x, y, w, label, selected, value)
    if selected then
        fill(x, y, w, 25, blue)
        fill(x, y, 4, 25, ice)
    end
    local color = selected and bone or muted
    text(x + 11, y + 4, label, color + bold)
    if value and value ~= "" then
        local valueX = x + w - 10 - measured(value, small)
        if valueX > x + 20 + measured(label, bold) then text(valueX, y + 5, value, bone + small) end
    end
end

-- The fallback and the live boss use the same angled glass-pane silhouette.
local function heron(x, y, spread, lift, alert, miniature)
    local left, right = x - spread, x + spread
    local upper, down = max(2, y - lift), min(309, y + floor(spread * 0.21))
    local shoulder = floor(spread * 0.30)
    local bend = floor(spread * 0.70)
    local crown = miniature and 9 or 23
    local pane = alert and wire or glassShade
    local edges = alert and ice or wire
    triangle(left, upper, x - bend, down, x - 6, y, pane)
    triangle(left, upper, x - 6, y, x - shoulder, max(2, y - crown), cityNear)
    triangle(x + 7, y, x + bend, down, right, upper, pane)
    triangle(x + 7, y, right, upper, x + shoulder, max(2, y - crown), cityNear)
    line(left, upper, x - bend, down, solid, edges)
    line(left, upper, x - 6, y, solid, edges)
    line(x + 7, y, right, upper, solid, edges)
    line(x + bend, down, right, upper, solid, edges)
    line(x - bend, down, x - shoulder, max(2, y - crown), solid, edges)
    line(x + bend, down, x + shoulder, max(2, y - crown), solid, edges)
    triangle(x - crown, y - crown, x + crown, y - crown, x + crown - 3, down + 5, glassShade)
    triangle(x - crown, y - crown, x - 2 * crown, y - 1, x + crown, y - crown + 3, pane)
    line(x - 2 * crown, y - 1, x - crown, y - crown, solid, edges)
    line(x - crown, y - crown, x + crown, y - crown, solid, edges)
    disk(x - crown + 5, y - crown + 5, alert and 4 or 2, alert and gold or rain)
end

local function clerkFigure(x, y, struck)
    local brass = struck and beamSpark or clerkSkin
    -- An oval room-key tag hangs inside an angular black paper coat.
    triangle(x - 36, y + 26, x - 12, y - 10, x + 3, y + 31, clerkCoat)
    triangle(x + 11, y - 9, x + 36, y + 26, x - 2, y + 31, clerkCoat)
    fill(x - 6, y - 18, 12, 3, brass)
    fill(x - 10, y - 15, 20, 4, brass)
    fill(x - 13, y - 11, 26, 21, brass)
    fill(x - 10, y + 10, 20, 4, brass)
    fill(x - 6, y + 14, 12, 3, brass)
    fill(x - 2, y - 15, 4, 4, ink)
    fill(x - 10, y - 3, 8, 6, ink)
    fill(x + 2, y - 3, 8, 6, ink)
    fill(x - 9, y - 2, 6, 4, gold)
    fill(x + 3, y - 2, 6, 4, gold)
    line(x - 9, y + 9, x + 8, y + 9, solid, inkpad)
    line(x - 31, y + 24, x - 12, y + 12, solid, railWarn)
    line(x + 11, y + 12, x + 31, y + 23, solid, railWarn)
    fill(x - 47, y + 26, 92, 13, clerkDesk)
    fill(x - 48, y + 26, 94, 3, inkpad)
    fill(x - 40, y + 22, 15, 7, brass)
    fill(x + 31, y + 19, 8, 8, inkpad)
    fill(x + 27, y + 17, 17, 5, brass)
    fill(x + 27, y + 25, 17, 3, stampEdge)
end

local function bellFigure(x, y, t, color, p)
    local swing = floor(7 * sin(t * 4))
    line(x, y0, x, y - 13, solid, p.edge)
    triangle(x - 13, y - 13, x - 41, y + 24, x + 39, y + 24, p.face)
    triangle(x + 13, y - 13, x - 39, y + 24, x + 42, y + 24, p.face)
    for band = 0, 2 do fill(x - 36 - 4 * band, y + 16 + 4 * band, 72 + 8 * band, 2, p.edge) end
    fill(x - 50, y + 27, 100, 4, color)
    line(x, y + 19, x + swing, y + 35, solid, color)
    disk(x + swing, y + 35, 5, color)
    fill(x - 10, y + 3, 20, 4, color)
end

local function coatFigure(x, y, t, color, p)
    local drift = floor(5 * sin(t * 2.3))
    line(x - 42, y - 15, x + 42, y - 15, solid, p.edge)
    triangle(x, y - 12, x - 47, y + 37, x - 10, y + 28, p.face)
    triangle(x, y - 12, x + 45, y + 38, x + 10, y + 27, p.face)
    triangle(x, y - 9, x - 22, y + 35, x + 23, y + 35, ink)
    line(x - 13, y - 6, x - 33, y + 27, solid, p.edge)
    line(x + 13, y - 6, x + 30, y + 27, solid, p.edge)
    fill(x - 7 - drift, y + 4, 5, 3, color)
    fill(x + 4 - drift, y + 4, 5, 3, color)
end

local function conductorFigure(x, y, t, color, p)
    local beat = floor(11 * sin(t * 5))
    triangle(x - 36, y + 35, x, y - 9, x + 34, y + 35, p.face)
    fill(x - 19, y - 12, 37, 20, p.edge)
    fill(x - 23, y - 9, 45, 5, p.shadow)
    fill(x - 10, y - 2, 20, 5, color)
    line(x - 19, y + 17, x - 53, y + 7 + beat, solid, p.edge)
    line(x + 18, y + 17, x + 49, y + 4 - beat, solid, p.edge)
    line(x + 48, y + 4 - beat, x + 66, y - 6 - beat, solid, color)
    fill(x - 34, y + 34, 69, 3, p.edge)
end

local function moonFigure(x, y, t, color, p)
    disk(x, y + 9, 26, p.edge)
    disk(x + 11, y + 6, 23, p.sky)
    circle(x, y + 9, 27, p.face)
    fill(x - 13, y + 11, 12, 3, color)
    disk(x + 38, y + 11 + floor(8 * sin(t * 2)), 3, p.edge)
    disk(x - 36, y + 19 + floor(9 * cos(t * 2)), 4, p.edge)
    line(x - 41, y + 40, x + 42, y + 40, dotted, color)
end

local function mothFigure(x, y, t, color, p)
    local flutter = floor(6 * sin(t * 12))
    for side = -1, 1, 2 do
        triangle(x, y + 18, x + side * 57, y - 10 + flutter, x + side * 38, y + 19, p.face)
        triangle(x, y + 15, x + side * 37, y + 36, x + side * 21, y + 34, p.edge)
        line(x + side * 5, y + 2, x + side * 16, y - 9, solid, color)
        disk(x + side * 33, y + 10 + flutter, 4, p.cue)
    end
    fill(x - 7, y + 2, 14, 31, p.edge)
    fill(x - 4, y + 6, 8, 4, color)
end

local function seamFigure(x, y, t, color, p)
    local fold = floor(sin(t * 3) * 6)
    triangle(x, y - 16, x - 42, y + 38, x + fold, y + 30, p.face)
    triangle(x, y - 16, x + fold, y + 30, x + 42, y + 38, p.edge)
    line(x, y - 16, x + fold, y + 30, dotted, color)
    for i = 1, 4 do
        local offset = i * 7
        line(x - 12, y - 4 + offset, x + 13, y - 9 + offset, solid, p.edge)
    end
    disk(x - 11, y + 2, 4, color)
    disk(x + 12, y + 2, 4, color)
end

local function sunFigure(x, y, t, color, p)
    for i = 1, 10 do
        local a = i * 0.628 + t * 0.24
        local length = 30 + 7 * (i % 2)
        local x1, y1 = x + rounded(cos(a) * 21), y + rounded(sin(a) * 19)
        local x2, y2 = x + rounded(cos(a) * length), max(y0, y + rounded(sin(a) * length * 0.82))
        line(x1, y1, x2, y2, solid, p.edge)
    end
    disk(x, y, 24, p.edge)
    disk(x + 5, y + 1, 20, p.shadow)
    disk(x, y, 16, p.sky)
    fill(x - 12, y - 3, 24, 5, color)
    disk(x, y - 1, 3, p.shadow)
end

local figures = { false, false, bellFigure, coatFigure, conductorFigure, moonFigure, mothFigure, seamFigure, sunFigure }

local function openArt(path)
    if Bitmap and Bitmap.open and lcd.drawBitmap then
        local ok, image = pcall(Bitmap.open, path)
        if not ok or not image then return end
        if Bitmap.getSize then
            local sized, width, height = pcall(Bitmap.getSize, image)
            if not sized or not width or not height or width <= 0 or height <= 0 then return end
        end
        return image
    end
end

local function titleAsset()
    if not artTried then
        artTried = true
        art = openArt(artFolder .. "title.bmp")
        if art and Bitmap.getSize then
            local ok, width, height = pcall(Bitmap.getSize, art)
            if not ok or width ~= 480 or height ~= 185 then art = nil end
        end
    end
    return art
end

function view.preloadFightArt(encounter)
    local key = encounters[encounter].key
    if not fightArt or fightArt.key ~= key then
        resultArt, resultArtEncounter = nil, nil
        fightArt = { key = key }
        fightArt.header = openArt(artFolder .. "header-" .. key .. ".bmp")
        if not fightArt.header then fightArt.portrait = openArt(artFolder .. key .. "-fight.bmp") end
    end
    return fightArt
end

function view.releaseArt()
    art, artTried, fightArt, resultArt, resultArtEncounter = nil, false, nil, nil, nil
end

local function resultAsset(encounter)
    if resultArtEncounter ~= encounter then
        fightArt = nil
        resultArtEncounter = encounter
        resultArt = openArt(artFolder .. encounters[encounter].key .. "-fight.bmp")
    end
    return resultArt
end

local function confirmLabel(state)
    return state.confirmLabel or "ENTER / SF"
end

local function drawTitle(state)
    local striped = images and images.paint(lcd, artFolder .. "title.bmp", ink)
    if striped then fill(0, 185, 480, 135, ink)
    else fill(0, 0, 480, 320, ink) end
    local image = not striped and titleAsset()
    if image then
        lcd.drawBitmap(image, 0, 0)
    elseif not striped then
        fill(4, 6, 472, 176, night)
        for i = 1, 6 do
            local x = 190 + i * 40
            line(x - 42, 175, x + 27, 15, solid, i % 2 == 0 and wire or rain)
        end
        heron(356, 100, 115, 48, true, false)
        text(26, 51, "VARIABLE GRAVITY", ice + small)
        fitLine(25, 72, 249, 49, "BAD REFLEX", bone, medium)
        fill(26, 128, 36, 2, gold)
    end
    fill(26, 185, 428, 1, outline)
    fitLine(26, 202, 236, 34, "The city went dark.", bone, medium)
    text(26, 238, "Recover the last fuse.", muted + small)
    if (state.best or 0) > 0 then text(26, 261, "BEST  " .. state.best, ice + small) end
    local items = state.moreChapters and fullTitleChoices or titleChoices
    for i = 1, #items do
        local y = 198 + (i - 1) * (state.moreChapters and 18 or 22)
        local selected = i == (state.titleIndex or 1)
        if selected then
            fill(281, y, 173, 20, panel)
            fill(281, y, 2, 20, gold)
            triangle(439, y + 6, 439, y + 13, 443, y + 10, gold)
        end
        local label = i == 1 and state.resumeChapterOne and "Resume Chapter 1" or items[i]
        fitLine(295, y, 134, 20, label, selected and bone or muted, state.moreChapters and small or bold)
    end
    fill(26, 289, 428, 1, outline)
    fitLine(26, 294, 428, 18, state.status or ("WHEEL - CHOOSE   " .. confirmLabel(state) .. " - CONFIRM"), muted, small)
end

local function menuPanel(overline, heading)
    fill(0, 0, 480, 320, ink)
    fill(18, 17, 444, 286, panel)
    cornerFrame(18, 17, 444, 286, outline, ice)
    fitLine(36, 25, 406, 18, overline, ice, small)
    fitLine(36, 48, 406, 32, heading, bone, medium)
end

local function drawCredits(state)
    menuPanel("BAD REFLEX", "CREDITS")
    fitLine(36, 105, 406, 28, "Based on Bad Reflex,", bone, medium)
    fitLine(36, 135, 406, 20, "created by DefyGravityFPV / Variable Gravity.", bone, small)
    text(36, 177, "Bad Reflex Free Distribution License 1.0", muted + small)
    text(36, 273, confirmLabel(state) .. " - BACK   RTN - BACK", ice + small)
end

local function spark(x, y, radius, center, rim)
    x, y = rounded(x), rounded(y)
    radius = floor(radius or 5)
    if x - radius < 0 or x + radius >= 480 or y - radius < 0 or y + radius >= 320 then return end
    disk(x, y, radius, rim or bone)
    disk(x, y, max(1, radius - 1), center or red)
end

local function hitMarks(x, y, run)
    for i = 1, run.maxContacts or 3 do
        local active = i <= (run.contacts or 0)
        circle(x, y, 5, active and coral or outline)
        if active then disk(x, y, 3, red) end
        x = x + 16
    end
end

local function stickPad(x, y, inputX, inputY, label)
    rect(x - 26, y - 26, 53, 53, outline)
    line(x - 23, y, x + 23, y, solid, wire)
    line(x, y - 23, x, y + 23, solid, wire)
    local sx = clamp(inputX or 0, -1, 1) * 23
    local sy = clamp(inputY or 0, -1, 1) * 23
    spark(x + sx, y + sy, 4)
    centered(x, y + 31, label, muted)
end

local function drawControls(state)
    menuPanel("BAD REFLEX / SETUP", "INPUT PREVIEW")
    local rows = state.controlRows or {
        { label = "Throttle", value = "Normal" }, { label = "Deadband" },
        { label = "Calibrate center" }, { label = "Right X" },
        { label = "Right Y" }, { label = "Back" },
    }
    for i = 1, #rows do
        local row = rows[i]
        option(37, 89 + (i - 1) * 27, 248, row.label, i == (state.controlsIndex or 1), row.value)
    end
    stickPad(325, 144, state.leftX, state.leftY, state.leftPadLabel or "LEFT")
    stickPad(409, 144, state.inputX, state.inputY, state.steeringPadLabel or "RIGHT")
    paragraph(299, 199, 143, state.controlsNote or "Center both steering axes to calibrate.", muted, 4)
    local status = state.controlsStatus or state.status
    if status then text(37, 254, status, gold + small) end
    text(37, 278, "WHEEL - CHOOSE   " .. confirmLabel(state) .. " - SELECT   RTN - BACK", muted + small)
end

local function drawPause(state)
    menuPanel("BAD REFLEX", "PAUSED")
    for i = 1, #pauseChoices do option(37, 96 + (i - 1) * 34, 406, pauseChoices[i], i == (state.pauseIndex or 1)) end
    text(37, 274, "WHEEL - CHOOSE   " .. confirmLabel(state) .. " - CONFIRM   RTN - EXIT", muted + small)
end

local function drawResult(state, run)
    local passed = state.screen == "cleared" or run.screen == "cleared" or run.status == "cleared"
    local encounter = run.encounter or 1
    local enemy = encounters[encounter]
    local tone = passed and aqua or coral
    local final = encounter == #encounters
    local success = final and "FUSE RETURNED" or "BOSS CLEARED"
    menuPanel(enemy.name, passed and success or "OUT OF HITS")
    fill(37, 87, 406, 2, tone)
    local recovered = final and "The real sun comes up. Room Zero leaves the door unlocked." or "The next door is open."
    local outcome = passed and recovered or run.reason or "Your spark went out."
    fitLine(37, 100, 406, 18, outcome, bone, small)
    if not passed then
        text(37, 127, "HITS LEFT", muted + small)
        hitMarks(118, 134, run)
        text(164, 127, (run.contacts or 0) .. " / " .. (run.maxContacts or 3), coral + bold)
    end
    local score = state.campaignScore or run.score or 0
    local canRetry = not passed and not state.arcade
    text(37, 146, (canRetry and "BANKED  " or "SCORE  ") .. score, ice + medium)
    local scoreNote = canRetry and ("ATTEMPT  " .. (run.score or 0) .. "  /  LOST")
        or ("BEST  " .. (state.best or run.score or 0))
    text(37, 178, scoreNote, muted + small)
    local perfect = run.perfect
    if final and state.campaignPerfect ~= nil then perfect = state.campaignPerfect end
    if passed and perfect then text(37, 197, "PERFECT CLEAR", aqua + bold) end
    if canRetry then
        fitLine(37, 191, 272, 18, "Retry restores " .. (run.maxContacts or 3) .. " hits. Unlimited tries.", aqua, small)
        fitLine(37, 209, 406, 17, "Earlier bosses stay cleared.", muted, small)
    end
    local portrait = resultAsset(encounter)
    if portrait then
        lcd.drawBitmap(portrait, 314, 145)
    elseif encounter == 2 then
        clerkFigure(363, 162, passed)
    elseif figures[encounter] then
        local palette = run.room and rooms[run.room.kind] or rooms.stairs
        figures[encounter](363, 161, 0, passed and beamSpark or palette.cue, palette)
    else
        heron(365, 173, 67, 35, passed, true)
    end
    local choices = passed and victoryChoices or defeatChoices
    for i = 1, #choices do
        option(37 + (i - 1) * 136, 229, 132, choices[i], i == (state.resultIndex or 1))
    end
    local confirm = confirmLabel(state) .. " - CONFIRM"
    local prompt = passed and ("WHEEL - CHOOSE   " .. confirm) or (confirm .. "   RTN - TITLE")
    text(37, 273, state.status or prompt, muted + small)
end

local function stairs(x, y, count, step, rise, horizontal, vertical, p)
    for i = 0, count - 1 do
        local sx, sy = x + horizontal * i * step, y + vertical * i * rise
        fill(sx, sy, step + 2, 19, p.shadow)
        fill(sx, sy, step + 2, 4, p.edge)
        fill(sx + 3, sy + 4, step - 1, 5, p.face)
    end
end

local function arch(x, y, w, h, p)
    local opening = floor(w * 0.48)
    local sx = x + floor((w - opening) * 0.5)
    fill(x, y + 17, w, h - 17, p.shadow)
    fill(x + 5, y + 10, w - 10, h - 10, p.face)
    fill(x + 15, y + 4, w - 30, 10, p.face)
    fill(x + 21, y, w - 42, 5, p.edge)
    fill(sx + 8, y + 29, opening - 16, 8, p.sky)
    fill(sx + 4, y + 37, opening - 8, 7, p.sky)
    fill(sx, y + 44, opening, h - 44, p.sky)
    fill(sx - 3, y + 44, 3, h - 46, p.edge)
    fill(sx + opening, y + 44, 3, h - 46, p.shadow)
end

local function eyeWindow(x, y, scale, p)
    fill(x - 6 * scale, y - scale, 12 * scale, 2 * scale, p.shadow)
    fill(x - 4 * scale, y - 2 * scale, 8 * scale, 4 * scale, p.face)
    fill(x - 2 * scale, y - 3 * scale, 4 * scale, 6 * scale, p.edge)
    fill(x - scale, y - 2 * scale, 2 * scale, 4 * scale, p.sky)
end

local function suspended(x, y, w, h, p)
    fill(x + 9, y0, 4, y - y0, p.shadow)
    fill(x + w - 12, y0, 3, y - y0, p.shadow)
    fill(x + 6, y - 5, w, 5, p.edge)
    fill(x, y, w, h, p.face)
    fill(x + w, y + 4, 7, h, p.shadow)
    fill(x + 7, y + h, w, 5, p.shadow)
    fill(x + 9, y + 10, w - 18, h - 17, p.sky)
end

local orbitPieces = {
    { 198, 101, 85, 7 }, { 174, 108, 23, 8 }, { 156, 116, 20, 10 },
    { 141, 126, 17, 22 }, { 133, 146, 14, 31 }, { 144, 178, 17, 25 },
    { 157, 203, 22, 12 }, { 176, 215, 24, 8 }, { 197, 223, 85, 7 },
    { 283, 101, 24, 7 }, { 307, 108, 19, 10 }, { 325, 118, 16, 18 },
    { 338, 135, 14, 40 }, { 327, 177, 19, 20 }, { 311, 197, 17, 14 },
    { 288, 210, 24, 9 },
}

local function ladder(x, y, height, p)
    fill(x, y, 4, height, p.face)
    fill(x + 42, y, 4, height, p.shadow)
    for rung = y + 10, y + height - 3, 15 do fill(x + 4, rung, 38, 3, p.face) end
end

local function staffDoor(x, y, w, h, p)
    fill(x - 4, y - 4, w + 8, h + 4, p.edge)
    fill(x, y, w, h, p.face)
    fill(x + 4, y + 5, w - 8, h - 5, p.shadow)
    fill(x + w - 12, y + floor(h * 0.55), 5, 4, p.edge)
    eyeWindow(x + floor(w / 2), y + 20, 2, p)
end

local function bellRoom(p, t)
    arch(54, 85, 121, 170, p)
    arch(305, 85, 121, 170, p)
    for i = 0, 4 do
        fill(186 + i * 25, 158 + 13 * (i % 2), 11, 100 - 13 * (i % 2), p.shadow)
        fill(190 + i * 25, 158 + 13 * (i % 2), 3, 100 - 13 * (i % 2), p.edge)
    end
    for r = 24, 84, 20 do circle(240, 174, r, r % 3 == 0 and p.face or p.shadow) end
end

local function coatRoom(p, t)
    fill(25, 116, 430, 4, p.edge)
    fill(25, 219, 430, 4, p.shadow)
    for i = 0, 8 do
        local x, y = 53 + i * 47, 140 + i % 3 * 28
        line(x, 118, x, y + 4, solid, p.face)
        triangle(x, y, x - 15, y + 26, x + 16, y + 26, p.face)
        fill(x - 9, y + 19, 19, 12 + i % 3 * 7, p.shadow)
    end
    stairs(62, 250, 6, 17, 4, 1, -1, p)
    stairs(419, 250, 6, 17, 4, -1, -1, p)
end

local function conductorRoom(p, t)
    for i = 0, 4 do
        local y = 89 + i * 39
        line(28, y, 445, y, dotted, p.edge)
        fill(22, y - 4, 13, 8, p.face)
        fill(439, y - 4, 13, 8, p.face)
    end
    for i = 0, 7 do
        local x = 78 + i * 45
        fill(x, 98 + i % 2 * 29, 3, 145 - i % 2 * 58, p.shadow)
        fill(x - 8, 236 - i % 3 * 7, 16, 4, p.face)
    end
end

local function tideRoom(p, t)
    fill(22, 125, 433, 36, p.shadow)
    fill(22, 192, 433, 31, p.shadow)
    for i = 1, 9 do
        local x = 24 + i * 43
        local y = 86 + (i * 21 - floor(t * 17)) % 147
        circle(x, y, 4 + i % 4, p.edge)
        fill(x - 10, 250 - i % 3 * 7, 28, i % 3 * 7 + 6, p.face)
    end
    line(25, 162, 452, 162, dotted, p.edge)
end

local function mothRoom(p, t)
    for i = 0, 5 do
        local x, y = 66 + 69 * i, 112 + i % 3 * 33
        line(x, 69, x, y, solid, p.edge)
        triangle(x - 24, y + 19, x, y - 8, x + 24, y + 19, p.shadow)
        fill(x - 12, y + 7, 25, 10, p.face)
        fill(x - 3, y + 8, 7, 6, p.edge)
        triangle(x - 12, y + 20, x + 12, y + 20, x + 31, 247, p.shadow)
    end
end

local function seamRoom(p, t)
    for i = 0, 8 do
        local y = 86 + i * 20
        line(25, y, 104 + i * 41, y + 7, solid, p.shadow)
        line(444 - i * 31, 78, 451 - i * 35, 261, dotted, p.edge)
    end
    stairs(30, 218, 10, 15, 5, 1, -1, p)
    stairs(450, 225, 10, 15, 6, -1, -1, p)
end

local function sunriseRoom(p, t)
    for r = 34, 130, 24 do
        line(240, 107, 240 - r, 253, solid, p.shadow)
        line(240, 107, 240 + r, 253, solid, p.shadow)
    end
    fill(23, 211, 433, 56, p.shadow)
    for i = 0, 10 do
        local x = 25 + i * 39
        local y = 220 - (i * 13) % 38
        fill(x, y, 36, 46, p.face)
        fill(x + 4, y + 5, 7, 2, p.edge)
    end
end

local roomBackdrop = { bell = bellRoom, coats = coatRoom, conductor = conductorRoom, tide = tideRoom,
    moths = mothRoom, seam = seamRoom, eclipse = sunriseRoom }

local function drawRoom(kind, p, t)
    fill(x0, y0, x1 - x0 + 1, y1 - y0 + 1, p.sky)
    if roomBackdrop[kind] then roomBackdrop[kind](p, t)
    elseif kind == "practice" or kind == "stairs" then
        arch(59, 102, 91, 145, p)
        arch(336, 110, 77, 109, p)
        stairs(24, 234, 10, 20, 8, 1, -1, p)
        stairs(426, 236, 8, 19, 8, -1, -1, p)
        stairs(219, 96, 7, 18, 7, 1, 1, p)
        eyeWindow(372, 171, 3, p)
    elseif kind == "hall" then
        arch(18, 106, 112, 155, p)
        arch(346, 102, 116, 160, p)
        suspended(204, 99, 67, 61, p)
        stairs(79, 229, 9, 19, 6, 1, -1, p)
        stairs(388, 111, 7, 15, 6, -1, 1, p)
        eyeWindow(237, 129, 3, p)
        eyeWindow(75, 185, 4, p)
    elseif kind == "orbit" then
        for i = 1, #orbitPieces do
            local a = orbitPieces[i]
            fill(a[1], a[2], a[3], a[4], i % 3 == 0 and p.edge or p.face)
        end
        suspended(211, 89, 53, 49, p)
        stairs(34, 235, 7, 14, 6, 1, -1, p)
        stairs(427, 105, 7, 15, 6, -1, 1, p)
        eyeWindow(238, 111, 2, p)
        eyeWindow(240, 179, 6, p)
    elseif kind == "stamps" then
        suspended(39, 113, 99, 61, p)
        suspended(349, 106, 81, 70, p)
        fill(26, 211, 147, 49, p.shadow)
        fill(288, 217, 155, 47, p.shadow)
        fill(25, 209, 160, 7, p.edge)
        fill(280, 215, 164, 6, p.edge)
        fill(52, 127, 36, 30, p.face)
        for y = 133, 151, 6 do fill(57, y, 25, 2, p.edge) end
        eyeWindow(390, 137, 4, p)
    elseif kind == "ladders" then
        suspended(56, 103, 84, 52, p)
        suspended(331, 120, 78, 60, p)
        ladder(38, 116, 138, p)
        ladder(139, 138, 127, p)
        ladder(301, 127, 137, p)
        ladder(397, 96, 155, p)
        eyeWindow(367, 144, 3, p)
    else
        staffDoor(40, 156, 66, 103, p)
        staffDoor(122, 119, 57, 88, p)
        staffDoor(209, 107, 59, 80, p)
        staffDoor(304, 119, 56, 91, p)
        staffDoor(376, 150, 64, 108, p)
        triangle(34, 262, 223, 219, 445, 262, p.shadow)
        fill(34, 261, 412, 4, p.edge)
    end
end

local function drawDust(p, t)
    for i = 1, 8 do
        local x = x0 + 12 + (i * 71 + floor(t * 31)) % 416
        local y = y0 + 12 + (i * 43 + floor(t * 68)) % 176
        fill(x, y, 2, 3, p.face)
    end
end

local function electricFlare(run, p)
    local elapsed = run.room and run.room.cycleTime or run.patternTime or 1
    if elapsed > 0.135 then return end
    local left = (run.roomSerial or run.patternIndex or 1) % 2 == 1
    local x = left and 28 or 451
    local sign = left and 1 or -1
    -- The bright vertices stay in a small patch at the frame. No full-field swaps.
    line(x, 69, x + 28 * sign, 78, solid, blue)
    line(x + 28 * sign, 78, x + 23 * sign, 93, solid, p.cue)
    line(x + 23 * sign, 93, x + 42 * sign, 105, solid, blue)
    line(x + 3 * sign, 75, x + 30 * sign, 88, solid, wire)
    fill(x - 3, 67, 7, 2, p.cue)
end

local function cutIcon(kind, x, y, color)
    if kind == "stairs" then
        for step = 0, 2 do fill(x - 18 + step * 11, y + 12 - step * 10, 14, 6, color) end
    elseif kind == "hall" then
        rect(x - 18, y - 18, 13, 36, color)
        rect(x + 5, y - 18, 13, 36, color)
        line(x - 4, y, x + 4, y, solid, color)
    elseif kind == "orbit" then
        circle(x, y, 15, color)
        rect(x - 3, y - 18, 7, 6, color)
        rect(x + 12, y - 3, 6, 7, color)
        rect(x - 3, y + 12, 7, 6, color)
    elseif kind == "stamps" then
        fill(x - 5, y - 17, 10, 18, color)
        fill(x - 15, y, 30, 6, color)
        rect(x - 16, y + 11, 32, 6, color)
    elseif kind == "ladders" then
        line(x - 11, y - 18, x - 11, y + 18, solid, color)
        line(x + 11, y - 18, x + 11, y + 18, solid, color)
        for rung = -13, 13, 8 do fill(x - 10, y + rung, 21, 2, color) end
    elseif kind == "bell" then
        circle(x, y, 17, color)
        circle(x, y, 9, color)
        fill(x + 6, y - 10, 15, 19, ink)
    elseif kind == "conductor" then
        for shelf = -12, 12, 8 do line(x - 19, y + shelf, x + 20, y + shelf, dotted, color) end
        for note = 0, 2 do disk(x - 12 + note * 13, y + 9 - note * 9, 3, color) end
    elseif kind == "tide" then
        for wave = -10, 10, 10 do
            line(x - 18, y + wave, x - 7, y + wave + 5, solid, color)
            line(x - 7, y + wave + 5, x + 16, y + wave - 1, solid, color)
        end
    elseif kind == "moths" then
        triangle(x - 21, y - 12, x - 2, y - 1, x - 13, y + 14, color)
        triangle(x + 21, y - 12, x + 2, y - 1, x + 13, y + 14, color)
        disk(x, y - 1, 2, color)
    elseif kind == "seam" then
        line(x - 18, y, x - 7, y, solid, color)
        line(x + 7, y, x + 18, y, solid, color)
        line(x, y - 18, x, y - 7, solid, color)
        line(x, y + 7, x, y + 18, solid, color)
        rect(x - 3, y - 3, 7, 7, color)
    elseif kind == "eclipse" then
        disk(x, y, 17, color)
        disk(x + 5, y - 3, 15, ink)
    else
        rect(x - 14, y - 16, 28, 35, color)
        rect(x - 9, y - 11, 18, 30, color)
        fill(x + 3, y + 3, 4, 3, color)
    end
end

local function drawCut(room, p)
    if not room or room.kind == "coats" or room.beat ~= "study" or room.cycleTime >= 0.38 or not room.callout then return end
    fill(35, 116, 410, 69, ink)
    cornerFrame(35, 116, 410, 69, p.edge, p.cue)
    fill(102, 130, 1, 39, p.edge)
    cutIcon(room.kind, 69, 151, p.cue)
    fitLine(115, 122, 315, 23, room.name or "INCOMING", p.cue, bold)
    fitLine(115, 145, 315, 33, room.callout, bone, medium)
    if room.cycleTime < 0.085 then
        fill(50, 117, 380, 3, p.cue)
        fill(50, 181, 380, 3, p.cue)
    end
end

local function fightHeron(boss, t, patternTime, alert)
    local x = clamp(rounded(boss.x), x0 + 156, x1 - 156)
    local y = clamp(rounded(boss.y), 81, 103)
    local snap = max(0, 1 - (patternTime or 1) / 0.44)
    local spread = 124 + floor(12 * sin(t * 3.2) + 14 * snap)
    local lift = min(y - y0, 9 + floor(3 * sin(t * 2.5) + 11 * snap))
    heron(x, y, spread, lift, alert, true)

    -- Face and crooked neck separate the bird from its wing-shaped attack geometry.
    triangle(x - 39, y + 8, x - 11, y - 9, x + 5, y - 4, glassShade)
    triangle(x - 11, y - 9, x + 7, y - 9, x + 18, y + 24, glassFace)
    triangle(x + 18, y + 24, x + 30, y + 20, x + 10, y + 36, glassShade)
    line(x - 39, y + 8, x - 11, y - 9, solid, glassEdge)
    line(x - 10, y - 9, x + 7, y - 9, solid, glassEdge)
    line(x + 7, y - 9, x + 18, y + 24, solid, glassEdge)
    line(x + 18, y + 24, x + 30, y + 20, solid, glassEdge)
    disk(x - 5, y - 4, alert and 4 or 3, alert and gold or eyeShade)
    fill(x - 6, y - 5, 2, 3, ink)
end

local function hazardPoint(x, y, distance, angle)
    return clamp(rounded(x + cos(angle) * distance), x0, x1),
        clamp(rounded(y + sin(angle) * distance), y0, y1)
end

local function projectileVisible(x, y, r)
    return x >= x0 - r and x <= x1 + r and y >= y0 - r and y <= y1 + r
end

local function projectileRim(x, y, r, color)
    local cx, cy, bound = rounded(x), rounded(y), ceil(r)
    if cx - bound >= x0 and cx + bound <= x1 and cy - bound >= y0 and cy + bound <= y1 then
        circle(cx, cy, bound, color)
    end
end

local function shards(list, kind)
    if not list then return end
    for i = 1, #list do
        local shard = list[i]
        local x, y, r = shard.x, shard.y, shard.r or 6
        if projectileVisible(x, y, r) then
            local a = shard.angle or 0
            local noseX, noseY = hazardPoint(x, y, r, a)
            local baseX, baseY = hazardPoint(x, y, r, a + 2.39)
            local sideX, sideY = hazardPoint(x, y, r, a - 2.39)
            if kind == "bell" or kind == "tide" then
                local cx, cy = hazardPoint(x, y, 0, 0)
                local edge = kind == "bell" and gold or aqua
                projectileRim(x, y, r, shard.active and edge or wire)
                if shard.active then
                    line(baseX, baseY, sideX, sideY, solid, edge)
                    disk(cx, cy, 2, edge)
                end
                line(cx, cy, noseX, noseY, shard.active and solid or dotted, edge)
            elseif kind == "moths" then
                local cx, cy = hazardPoint(x, y, 0, 0)
                local edge = shard.active and gold or railWarn
                projectileRim(x, y, r, shard.active and rose or wire)
                if shard.active then
                    triangle(noseX, noseY, cx, cy, sideX, sideY, rose)
                    triangle(noseX, noseY, cx, cy, baseX, baseY, stampWarn)
                end
                line(baseX, baseY, cx, cy, solid, edge)
                line(cx, cy, sideX, sideY, solid, edge)
            elseif shard.active then
                projectileRim(x, y, r, rose)
                triangle(noseX, noseY, baseX, baseY, sideX, sideY, rose)
                line(noseX, noseY, baseX, baseY, solid, coral)
                line(noseX, noseY, sideX, sideY, solid, red)
            else
                line(noseX, noseY, baseX, baseY, solid, blue)
                line(noseX, noseY, sideX, sideY, solid, (shard.hotIn or 1) < 0.14 and coral or ice)
            end
        end
    end
end

local blockColors = {
    stamp = { inkpad, stampEdge, stampWarn }, door = { limeDark, lime, limeWarn },
    coat = { rgb(0x4A346A), railBright, railWarn }, tide = { rgb(0x194D63), aqua, ice },
    sun = { rgb(0x64312D), stampEdge, coral },
}

local function drawLock(x, y, color)
    fill(x - 8, y - 8, 17, 17, ink)
    rect(x - 4, y - 6, 9, 8, color)
    fill(x - 6, y, 13, 7, color)
    fill(x - 1, y + 2, 3, 3, ink)
end

local function fallingBlocks(list)
    if not list then return end
    for i = 1, #list do
        local block = list[i]
        local stamp = block.style == "stamp"
        local colors = blockColors[block.style] or blockColors.door
        local face, edge, warn = colors[1], colors[2], colors[3]
        local halfW, halfH = block.w * 0.5, block.h * 0.5
        local left, right = max(x0, floor(block.x - halfW)), min(x1, ceil(block.x + halfW))
        local top, bottom = max(y0, floor(block.y - halfH)), min(y1, ceil(block.y + halfH))
        if left <= right and top <= bottom then
            local w, h = right - left + 1, bottom - top + 1
            if block.active then
                fill(left, top, w, h, face)
                fill(left, bottom - min(2, h - 1), w, min(3, h), edge)
                rect(left, top, w, h, edge)
                if w > 14 and h > 10 then
                    if stamp then
                        fill(left + floor(w / 2) - 3, top + 3, 7, h - 7, ink)
                        fill(left + 4, bottom - 6, w - 8, 2, edge)
                    elseif block.style == "door" then
                        for rx = left + 12, right - 8, 17 do fill(rx, top + 5, 2, h - 10, ink) end
                        fill(left + floor(w / 2) - 2, top + floor(h / 2), 5, 4, edge)
                    elseif block.style == "coat" then
                        for rx = left + 7, right - 8, 22 do
                            triangle(rx, top + 3, rx - 4, bottom - 5, rx + 8, bottom - 5, ink)
                        end
                    elseif block.style == "tide" then
                        for ry = top + 9, bottom - 4, 16 do
                            line(left + 3, ry, right - 3, ry + 3, dotted, edge)
                        end
                    elseif block.style == "sun" then
                        for rx = left + 5, right - 12, 21 do
                            line(rx, top + 4, rx + 6, bottom - 5, solid, stampWarn)
                        end
                    else
                        fill(right - 8, top + floor(h / 2), 4, 3, edge)
                    end
                end
            else
                local color = (block.hotIn or 1) < 0.14 and edge or warn
                line(left, top, right, top, dotted, color)
                line(right, top, right, bottom, dotted, color)
                line(right, bottom, left, bottom, solid, color)
                line(left, bottom, left, top, dotted, color)
            end
            if stamp and w >= 19 and h >= 19 then
                drawLock(floor((left + right) / 2), floor((top + bottom) / 2), block.active and edge or warn)
            end
        end
    end
end

local function railCapsule(ax, ay, bx, by, r, active, urgent)
    local edge = active and railBright or railWarn
    local body = active and railFill or glassShade
    if abs(bx - ax) < 1 then
        local x = rounded(ax)
        local top, bottom = clamp(rounded(min(ay, by)), y0, y1), clamp(rounded(max(ay, by)), y0, y1)
        local left, right = max(x0, x - r), min(x1, x + r)
        if left > right then return end
        if active then
            fill(left, top, right - left + 1, bottom - top + 1, body)
            if x - r >= x0 and x + r <= x1 and top - r >= y0 and top + r <= y1 then disk(x, top, r, body) end
            if x - r >= x0 and x + r <= x1 and bottom - r >= y0 and bottom + r <= y1 then disk(x, bottom, r, body) end
        end
        line(left, top, left, bottom, active and solid or dotted, edge)
        line(right, top, right, bottom, active and solid or dotted, edge)
        if urgent or active then line(clamp(x, x0, x1), top, clamp(x, x0, x1), bottom, solid, edge) end
    else
        local y = rounded(ay)
        local left, right = clamp(rounded(min(ax, bx)), x0, x1), clamp(rounded(max(ax, bx)), x0, x1)
        local top, bottom = max(y0, y - r), min(y1, y + r)
        if top > bottom then return end
        if active then
            fill(left, top, right - left + 1, bottom - top + 1, body)
            if y - r >= y0 and y + r <= y1 and left - r >= x0 and left + r <= x1 then disk(left, y, r, body) end
            if y - r >= y0 and y + r <= y1 and right - r >= x0 and right + r <= x1 then disk(right, y, r, body) end
        end
        line(left, top, right, top, active and solid or dotted, edge)
        line(left, bottom, right, bottom, active and solid or dotted, edge)
        if urgent or active then line(left, clamp(y, y0, y1), right, clamp(y, y0, y1), solid, edge) end
    end
end

local function rails(list)
    if not list then return end
    for i = 1, #list do
        local rail = list[i]
        local r = ceil(rail.r or 3)
        if max(rail.x1, rail.x2) + r >= x0 and min(rail.x1, rail.x2) - r <= x1
            and max(rail.y1, rail.y2) + r >= y0 and min(rail.y1, rail.y2) - r <= y1 then
            railCapsule(rail.x1, rail.y1, rail.x2, rail.y2, r, rail.active, (rail.hotIn or 1) < 0.14)
        end
    end
end

local function diamonds(list)
    if not list then return end
    for i = 1, #list do
        local shape = list[i]
        local x, y, r = shape.x, shape.y, shape.r or 8
        if projectileVisible(x, y, r) then
            -- These four axis-aligned tips match the diamond used by the collision test.
            local centerX, centerY = clamp(rounded(x), x0, x1), clamp(rounded(y), y0, y1)
            local tipTop, tipRight = clamp(rounded(y - r), y0, y1), clamp(rounded(x + r), x0, x1)
            local tipBottom, tipLeft = clamp(rounded(y + r), y0, y1), clamp(rounded(x - r), x0, x1)
            if shape.active then
                triangle(centerX, tipTop, tipRight, centerY, tipLeft, centerY, gold)
                triangle(centerX, tipBottom, tipRight, centerY, tipLeft, centerY, rose)
                line(tipLeft, centerY, tipRight, centerY, solid, bone)
            else
                line(centerX, tipTop, tipRight, centerY, solid, (shape.hotIn or 1) < 0.14 and gold or ice)
                line(tipRight, centerY, centerX, tipBottom, solid, wire)
                line(centerX, tipBottom, tipLeft, centerY, solid, wire)
                line(tipLeft, centerY, centerX, tipTop, solid, ice)
            end
        end
    end
end

local function targetRings(run)
    if not run.sockets then return end
    for index = 1, #run.sockets do
        local socket = run.sockets[index]
        local x, y, r = rounded(socket.x), rounded(socket.y), floor(socket.r or 13)
        local color = socket.done and ice or socket.active and aqua or muted
        if socket.active then
            disk(x, y, r, beamFloor)
            circle(x, y, r + 3, color)
            line(x - r + 3, y, x - 6, y, solid, color)
            line(x + 6, y, x + r - 3, y, solid, color)
        elseif socket == run.target then
            circle(x, y, r + 2, wire)
        end
        circle(x, y, r, color)
        if socket.done then
            line(x - 7, y + 1, x - 2, y + 6, solid, color)
            line(x - 2, y + 6, x + 8, y - 5, solid, color)
        else
            centered(x, y - 11, tostring(index), color)
            local segments = socket.maxHP or 4
            local progress = clamp(socket.progress or 0, 0, 1) * segments
            local barWidth = max(4, floor((r * 2 - 12 - (segments - 1) * 2) / segments))
            local left = x - floor((segments * (barWidth + 2) - 2) / 2)
            for cell = 0, segments - 1 do
                local bx = left + cell * (barWidth + 2)
                fill(bx, y + 11, barWidth, 3, beamFloor)
                local amount = clamp(progress - cell, 0, 1)
                if amount > 0 then fill(bx, y + 11, max(1, floor(amount * barWidth)), 3, socket.active and aqua or ice) end
            end
        end
    end
end

local function guideEdge(ax, ay, bx, by)
    local dx, dy = ax == bx and 1 or 0, ay == by and 1 or 0
    fill(ax - dx, ay - dy, bx - ax + 1 + dx * 3, by - ay + 1 + dy * 3, ink)
    line(ax, ay, bx, by, dotted, aqua)
    line(ax + dx, ay + dy, bx + dx, by + dy, dotted, aqua)
end

local function guideArrow(x, y, dx, dy, color)
    local backX, backY = x - dx * 6, y - dy * 6
    triangle(x + dx * 9, y + dy * 9, backX - dx - dy * 12, backY - dy + dx * 12,
        backX - dx + dy * 12, backY - dy - dx * 12, ink)
    triangle(x + dx * 7, y + dy * 7, backX - dy * 8, backY + dx * 8,
        backX + dy * 8, backY - dx * 8, color)
end

local function guideCorners(left, top, right, bottom, size)
    for row = 1, 2 do
        local y = row == 1 and top or bottom - 1
        local vertical = row == 1 and top or bottom - size
        fill(left, y, size, 2, aqua)
        fill(right - size + 1, y, size, 2, aqua)
        fill(left, vertical, 2, size + 1, aqua)
        fill(right - 1, vertical, 2, size + 1, aqua)
    end
end

local function drawPrimaryGuide(room, radius)
    if not room or not (room.guideX or room.guideY) then return end
    local half = room.guideHalf or 13
    local movingGap = room.kind == "hall" or room.kind == "ladders"
    local inset = movingGap and radius + 5 or 0
    if room.guideX and not room.guideY then
        local left = clamp(rounded(room.guideX - half) + inset, x0 + 3, x1 - 3)
        local right = clamp(rounded(room.guideX + half) - inset, x0 + 3, x1 - 3)
        local top, bottom = y0 + 4, y1 - 4
        if movingGap then top, bottom = y0 + 22, y0 + 91 end
        guideEdge(left, top, left, bottom)
        guideEdge(right, top, right, bottom)
        return
    end
    if room.guideY and not room.guideX then
        local top = clamp(rounded(room.guideY - half) + inset, y0 + 3, y1 - 3)
        local bottom = clamp(rounded(room.guideY + half) - inset, y0 + 3, y1 - 3)
        local left, right = x0 + 4, x1 - 4
        if movingGap then left, right = x0 + 104, x1 - 104 end
        guideEdge(left, top, right, top)
        guideEdge(left, bottom, right, bottom)
        return
    end

    local span = clamp(rounded(half), 9, 24)
    local x = clamp(rounded(room.guideX), x0 + 8, x1 - 8)
    local y = clamp(rounded(room.guideY), y0 + 8, y1 - 8)
    if room.guideKind == "point" or room.guideKind == "seam" then
        local height = room.guideKind == "seam" and 8 or span
        guideCorners(max(x0 + 2, x - span), max(y0 + 2, y - height),
            min(x1 - 2, x + span), min(y1 - 2, y + height), 5)
    end
    local diamond = room.guideKind == "wedge" and 7 or 4
    line(x, y - diamond, x + diamond, y, solid, aqua)
    line(x + diamond, y, x, y + diamond, solid, aqua)
    line(x, y + diamond, x - diamond, y, solid, aqua)
    line(x - diamond, y, x, y - diamond, solid, aqua)
end

local function drawHookLane(room, radius)
    if not room or room.kind ~= "coats" or not room.hookX then return end
    local center = clamp(rounded(room.hookX), x0 + 12, x1 - 12)
    local direction = room.hookDirection
    local left = clamp(rounded(room.hookX - room.hookHalf) + radius + 1, x0 + 3, x1 - 3)
    local right = clamp(rounded(room.hookX + room.hookHalf) - radius - 1, x0 + 3, x1 - 3)
    local y = clamp(rounded(room.hookY), y0 + 14, y1 - 14)
    local near, far = y - 8, y + 8
    local marker = room.hookIn > 0 and aqua or beamSpark

    -- The guides leave one spark radius between their centers and the rack.
    for side = 1, 2 do
        local edge = side == 1 and left or right
        local inset = side == 1 and edge - 1 or edge - 7
        guideEdge(edge, y0 + 4, edge, y1 - 4)
        fill(edge - 1, near, 4, far - near + 1, marker)
        fill(inset, near, 10, 3, marker)
        fill(inset, far - 2, 10, 3, marker)
    end
    guideArrow(center, y, 0, direction, marker)
end

local function sweepDirection(guard)
    local direction = -guard.side
    if guard.axis == "x" then return direction, 0, direction > 0 and "RIGHT" or "LEFT" end
    return 0, direction, direction > 0 and "DOWN" or "UP"
end

local function sweepTrack(guard, target)
    local gx = clamp(rounded(guard.x), x0 + 13, x1 - 13)
    local gy = clamp(rounded(guard.y), y0 + 13, y1 - 13)
    local dx, dy = sweepDirection(guard)
    local endX, endY = gx, gy
    if guard.active then
        if dx ~= 0 then endX = guard.x + guard.vx * guard.endsIn end
        if dy ~= 0 then endY = guard.y + guard.vy * guard.endsIn end
    elseif target then
        if dx ~= 0 then endX = target.x * 2 - guard.x end
        if dy ~= 0 then endY = target.y * 2 - guard.y end
    end
    endX, endY = clamp(rounded(endX), x0 + 5, x1 - 5), clamp(rounded(endY), y0 + 5, y1 - 5)
    local track = (guard.active or guard.hotIn <= 0.45) and guardEdge or guardStripe
    line(gx, gy, endX, endY, dotted, track)
    for step = 25, abs(endX - gx) + abs(endY - gy) - 2, 24 do
        local x, y = gx + dx * step, gy + dy * step
        local backX, backY = x - dx * 5, y - dy * 5
        line(backX - dy * 4, backY + dx * 4, x, y, solid, guardEdge)
        line(x, y, backX + dy * 4, backY - dx * 4, solid, guardEdge)
    end
    guideArrow(gx, gy, dx, dy, guardEdge)
end

local function drawGuard(guard, target)
    if not guard then return end
    local left, right = max(x0, floor(guard.x - guard.w * 0.5)), min(x1, ceil(guard.x + guard.w * 0.5))
    local top, bottom = max(y0, floor(guard.y - guard.h * 0.5)), min(y1, ceil(guard.y + guard.h * 0.5))
    if left > right or top > bottom then return end
    if guard.active then
        rect(left, top, right - left + 1, bottom - top + 1, guardEdge)
        for stripe = top + 4, bottom - 2, 8 do fill(left, stripe, right - left + 1, 2, guardStripe) end
    else
        line(left, top, right, top, dotted, guardEdge)
        line(right, top, right, bottom, dotted, guardEdge)
        line(right, bottom, left, bottom, dotted, guardEdge)
        line(left, bottom, left, top, dotted, guardEdge)
    end
    if guard.mode == "split" then
        drawLock(floor((left + right) / 2), floor((top + bottom) / 2), guardEdge)
    else
        sweepTrack(guard, target)
    end
    if guard.safeX and guard.safeY then
        local x, y = clamp(rounded(guard.safeX), x0 + 5, x1 - 5), clamp(rounded(guard.safeY), y0 + 5, y1 - 5)
        fill(x - 5, y - 5, 2, 11, aqua)
        fill(x + 4, y - 5, 2, 11, aqua)
        fill(x - 1, y - 1, 3, 3, aqua)
    end
end

local function gateMotion(darts)
    local box = darts and darts[1]
    if not box then return 0, 0 end
    local vx, vy = box.vx, box.vy
    if abs(vx) > abs(vy) and abs(vx) >= 1 then return vx > 0 and 1 or -1, 0 end
    if abs(vy) >= 1 then return 0, vy > 0 and 1 or -1 end
    return 0, 0
end

local function drawGate(room, darts)
    if not room or not room.gateX then return end
    local x, y = rounded(room.gateX), rounded(room.gateY)
    local extension = rounded(room.gateWidth * 0.5)
    local half = rounded(room.gateHalf)
    if (room.shadowIn or 0) > 0 then
        local dx, dy = room.shadowDX, room.shadowDY
        local cx, cy = clamp(x, x0 + 13, x1 - 13), clamp(y, y0 + 13, y1 - 13)
        local ox = dx == 0 and cx or dx > 0 and x0 + 13 or x1 - 13
        local oy = dy == 0 and cy or dy > 0 and y0 + 13 or y1 - 13
        cx, cy = ox + dx * 41, oy + dy * 41
        line(ox, oy, cx, cy, dotted, coral)
        for side = -1, 1, 2 do
            local px, py = dy * half * side, dx * half * side
            line(ox + px, oy + py, cx + px, cy + py, solid, aqua)
        end
        guideArrow(ox, oy, dx, dy, stampEdge)
    end
    if room.gateDirection and (room.gateDirection > 0 and x < x0 or room.gateDirection < 0 and x > x1) then
        guideArrow(clamp(x, x0 + 12, x1 - 12), clamp(y, y0 + 13, y1 - 13), room.gateDirection, 0, aqua)
    end
    if not projectileVisible(x, y, extension) then return end
    if room.gateVertical then
        local top, bottom = max(y0, y - extension), min(y1, y + extension)
        line(x - half + 1, top, x - half + 1, bottom, dotted, aqua)
        line(x + half - 1, top, x + half - 1, bottom, dotted, aqua)
    else
        local left, right = max(x0, x - extension), min(x1, x + extension)
        line(left, y - half + 1, right, y - half + 1, dotted, aqua)
        line(left, y + half - 1, right, y + half - 1, dotted, aqua)
    end
    if x >= x0 + 4 and x <= x1 - 4 and y >= y0 + 4 and y <= y1 - 4 then
        local dx, dy = gateMotion(darts)
        if dx ~= 0 or dy ~= 0 then
            guideArrow(clamp(x, x0 + 13, x1 - 13), clamp(y, y0 + 13, y1 - 13), dx, dy, aqua)
        else
            line(x - 3, y, x + 3, y, solid, aqua)
            line(x, y - 3, x, y + 3, solid, aqua)
        end
    end
end

local function drawBeam(beam, time)
    if not beam or not beam.x1 or (not beam.active and (beam.pulse or 0) <= 0) then return end
    local sx, sy = clamp(rounded(beam.x1), x0 + 1, x1 - 1), clamp(rounded(beam.y1), y0 + 1, y1 - 1)
    local tx, ty = clamp(rounded(beam.x2), x0 + 1, x1 - 1), clamp(rounded(beam.y2), y0 + 1, y1 - 1)
    local mx = clamp(rounded((sx + tx) * 0.5 + sin(time * 31) * 4), x0 + 1, x1 - 1)
    local my = rounded((sy + ty) * 0.5)
    local hit = (beam.pulse or 0) > 0
    local pattern, color = hit and solid or dotted, hit and beamSpark or aqua
    line(sx, sy, mx, my, pattern, color)
    line(mx, my, tx, ty, pattern, color)
    if hit then
        line(sx - 1, sy, mx + 1, my, solid, aqua)
        line(mx + 1, my, tx - 1, ty, solid, aqua)
        disk(tx, ty, 4, beamSpark)
    end
end

local function drawBossHealth(boss)
    local health = boss and clamp((boss.hp or 0) / (boss.maxHP or 1), 0, 1) or 0
    local left = x0 + 7 + measured("BOSS HP", small)
    local w = floor((x1 - left - 3) / 3)
    text(x0, 52, "BOSS HP", gold + small)
    for section = 0, 2 do
        local sx = left + section * (w + 3)
        local portion = clamp(health * 3 - section, 0, 1)
        fill(sx, 59, w, 4, outline)
        if portion > 0 then fill(sx, 59, max(1, floor(w * portion)), 4, gold) end
    end
end

local function drawCycle(room)
    if not room or not room.cycleLength then return end
    local amount = floor(clamp((room.cycleTime or 0) / room.cycleLength, 0, 1) * (x1 - x0 + 1))
    local color = room.exposed and aqua or room.beat == "attack" and coral or wire
    fill(x0, y1 + 3, x1 - x0 + 1, 2, outline)
    if amount > 0 then fill(x0, y1 + 3, amount, 2, color) end
end

local function countdown(seconds)
    return string.format("%.1fs", max(0.1, seconds))
end

local function actionHint(run, room)
    local beam, guard = run.beam, run.guard
    if room and room.gateX and (room.kind == "doors" or room.kind == "eclipse") then
        local label, color = room.kind == "doors" and "SLIT" or "SHADOW", room.kind == "doors" and lime or stampEdge
        local dx, dy = gateMotion(run.darts)
        local moving = dx ~= 0 or dy ~= 0
        if room.lingering then
            return label .. (moving and " MOVING" or " SETTLED") .. " / Charge inside the opening.", color
        end
        if moving then return label .. " MOVING / Follow the opening.", color end
        if room.warning or (room.shadowIn or 0) > 0 then
            return label .. " WILL MOVE / Line up with the opening.", room.kind == "eclipse" and stampEdge or color
        end
        return label .. " SETTLED / Stay in the opening.", color
    end
    if room and room.kind == "coats" and room.hookX then
        local heading = (room.hookDirection > 0 and "DOWN " or "UP ") .. room.hookPass .. "/2"
        if room.hookIn > 0 then return heading .. " IN " .. countdown(room.hookIn) .. " / Line up with the marked gap.", aqua end
        return heading .. " / Stay in the gap.", aqua
    end
    if guard and room and (room.exposed or guard.hotIn <= 0.75) then
        if guard.mode == "split" then
            if guard.active then return "FIXED - USE MARKED SIDE", guardEdge end
            return "FIXED - USE MARKED SIDE / " .. countdown(guard.hotIn), guardEdge
        end
        local _, _, direction = sweepDirection(guard)
        local label = "SWEEP " .. direction .. " - STEP OUT"
        if guard.active then return label, guardEdge end
        return label .. " / " .. countdown(guard.hotIn), guardEdge
    end
    if beam and beam.charging then
        if (beam.pulse or 0) > 0 then return "Hit! Stay in the circle to keep charging.", beamSpark end
        return "Charging. Stay in the lit circle.", aqua
    end
    if run.phase == "practice" then return "Practice: Stay in the lit circle to charge.", aqua end
    if room and room.exposed then
        if room.guardMode == "sweep" and room.guardEndsIn == 0 then return "SWEEP CLEAR - RETURN TO THE LIT CIRCLE", aqua end
        return "Enter the lit circle and stay to charge.", aqua
    end
    if room and room.exposureIn and room.exposureIn > 0 then
        if room.beat == "reset" then
            return "Charge is saved. " .. (room.guardMode == "split" and "Sweep" or "Split") .. " next.", bone
        end
        local hint = room.kind == "stamps" and "FIXED STAMPS / USE THE CLEAR STRIP" or room.callout or "Find a safe gap."
        if (room.attackIn or 0) > 0 then return hint .. " / ATTACK IN " .. countdown(room.attackIn), bone end
        return hint .. " / RING IN " .. countdown(room.exposureIn), bone
    end
    return "Dodge the sweep. The circle lights when it passes.", bone
end

local function drawGame(state, run)
    fill(0, 0, 480, 320, ink)
    local encounter = run.encounter or 1
    local enemy = encounters[encounter]
    local artwork = view.preloadFightArt(encounter)
    if not state.arcade and not artwork.arenaTried then
        artwork.arenaTried = true
        artwork.arena = openArt(artFolder .. "arena-" .. enemy.key .. ".bmp")
    end
    local room = run.room
    local kind = room and room.kind or "practice"
    local palette = rooms[kind] or rooms.stairs
    local t = run.time or 0
    local boss = run.boss
    local struck = (run.bossFlash or 0) > 0

    fill(x0, 2, 212, 48, palette.shadow)
    fill(x0, 2, 2, 48, palette.cue)
    fill(239, 1, 223, 55, palette.sky)
    if artwork.header then lcd.drawBitmap(artwork.header, 241, 1)
    elseif artwork.portrait then lcd.drawBitmap(artwork.portrait, 289, 1) end
    rect(239, 0, 224, 57, struck and beamSpark or palette.edge)

    if artwork.arena and not state.arcade then
        lcd.drawBitmap(artwork.arena, x0, y0)
        if kind == "doors" then
            line(34, 262, 223, 219, solid, palette.edge)
            line(223, 219, 445, 262, solid, palette.edge)
            fill(34, 262, 412, 3, palette.shadow)
        end
    else
        drawRoom(kind, palette, t)
    end
    drawDust(palette, t)
    if boss then
        if encounter == 2 then
            clerkFigure(rounded(boss.x), max(86, rounded(boss.y)), struck)
        elseif figures[encounter] then
            figures[encounter](rounded(boss.x), rounded(boss.y), t, struck and beamSpark or palette.cue, palette)
        else
            fightHeron(boss, t, run.patternTime, struck)
        end
    end
    electricFlare(run, palette)
    drawPrimaryGuide(room, run.r or 5)
    drawHookLane(room, run.r or 5)
    if not (room and room.lingering) then targetRings(run) end
    rails(run.rails)
    shards(run.shards, kind)
    diamonds(run.diamonds)
    fallingBlocks(run.darts)
    if room and room.lingering then targetRings(run) end
    drawGuard(run.guard, run.target)
    drawGate(room, run.darts)
    drawBeam(run.beam, t)
    cornerFrame(x0, y0, x1 - x0 + 1, y1 - y0 + 1, outline, wire)
    drawCut(room, palette)

    if run.x and run.y then
        local x, y = rounded(run.x), rounded(run.y)
        local r = floor(run.r or 5)
        if (run.invulnerable or 0) > 0 then circle(x, y, r + 4, coral) end
        spark(x, y, r)
    end
    local progress = string.format("%02d/%02d", encounter, #encounters)
    text(25, 3, progress, palette.cue + small)
    fitLine(25 + measured(progress, small) + 7, 3, 153, 13, enemy.label, muted, small)
    fitLine(25, 15, 199, 23, enemy.name, bone, medium)
    local roomName = room and room.name or run.patternName
    if roomName then
        local changed = (room and room.cycleTime or run.patternTime or 1) < 0.44
        if changed then fill(25, 42, 3, 5, palette.cue) end
        fitLine(33, 37, 192, 13, roomName, changed and palette.cue or muted, small)
    end
    drawBossHealth(boss)
    drawCycle(room)

    local instructions, color = actionHint(run, room)
    if state.reentry and state.reentry > 0 then instructions = "READY   " .. ceil(state.reentry) end
    if run.reason and (run.recovery or 0) > 0 then instructions, color = "HIT LOST / " .. run.reason, coral end
    fill(x0, 278, 445, 19, palette.shadow)
    fill(x0, 278, 3, 19, color)
    local preview = room and room.gateX and (room.shadowIn or 0) > 0
    fitLine(27, 277, preview and 365 or 428, 19, instructions, color,
        (color == guardEdge or room and room.hookX) and bold or small)
    if preview then fitLine(405, 277, 51, 19, countdown(room.shadowIn), stampEdge, bold) end
    local label = state.steerLabel or "RIGHT STICK"
    fitLine(x0, 298, 146, 16, label .. " - MOVE", ice, bold)
    fitLine(172, 298, 130, 16, "FIGHT SCORE  " .. (run.score or 0), muted, small)
    text(305, 301, "HITS", muted + small)
    hitMarks(347, 307, run)
    local back = state.arcade and "BACK - EXIT" or "RTN - PAUSE"
    text(x1 - measured(back, small), 301, back, muted + small)
end

function view.draw(state, now)
    local run = state.run or state
    local screen = state.screen or run.screen or run.status
    now = now or (getTime and getTime() / 100) or 0
    if lastScreen == "title" and screen ~= "title" then art, artTried = nil, false end
    if lastScreen ~= "title" and screen == "title" then
        fightArt, resultArt, resultArtEncounter = nil, nil, nil
        if images then images.reset() end
    end
    lastScreen = screen
    if screen == "playing" then drawGame(state, run)
    elseif screen == "title" then drawTitle(state)
    elseif screen == "credits" then drawCredits(state)
    elseif screen == "controls" then drawControls(state)
    elseif screen == "paused" then drawPause(state)
    elseif screen == "cleared" and state.drawEnding then state.drawEnding(state)
    elseif screen == "dead" or screen == "cleared" then drawResult(state, run)
    elseif screen == "rf" then
        menuPanel("BAD REFLEX / RAID LOCKED", "RF SAFETY CHECK")
        paragraph(37, 103, 408, state.rfReason or "RF status unavailable.", coral, 3)
        paragraph(37, 161, 408, "Open Bad Reflex from a dedicated game model with internal and external RF disabled.", bone, 3)
        text(37, 268, "RTN - EXIT TO EDGETX", ice + bold)
    end
end

return view

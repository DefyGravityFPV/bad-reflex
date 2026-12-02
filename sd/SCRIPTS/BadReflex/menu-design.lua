local lcd, artwork = ...
local design = {}
local fill, rect, line, text = lcd.drawFilledRectangle, lcd.drawRectangle, lcd.drawLine, lcd.drawText
local triangle, circle = lcd.drawFilledTriangle, lcd.drawCircle
local rgb, floor, max = lcd.RGB, math.floor, math.max
local small, medium, bold = SMLSIZE or 0, MIDSIZE or 0, BOLD or SMLSIZE or 0
local tiny, solid = TINSIZE or small, SOLID or 0
local ink, field, shelf = rgb(0x080B17), rgb(0x101629), rgb(0x161F34)
local edge, muted, cream = rgb(0x344265), rgb(0xB6C4DA), rgb(0xFFF1D8)
local gold, teal, violet, rose = rgb(0xFFD263), rgb(0x81EBDD), rgb(0xC6B4FF), rgb(0xFF8FA7)
local shadow, haze, plum = rgb(0x0C1020), rgb(0x243250), rgb(0x271D38)
local artPath = "/SCRIPTS/BadReflex/chapter-menu.bmp"
local chapterImage, triedChapterArt

local function label(x, y, w, h, value, color, style)
    if not value or value == "" then return end
    style = style or small
    local width, height
    if lcd.sizeText then
        width, height = lcd.sizeText(value, style)
        if width > w or height > h then
            style = small
            width, height = lcd.sizeText(value, style)
        end
        if width > w or height > h then
            style = tiny
            width, height = lcd.sizeText(value, style)
        end
        if width > w or height > h then return end
    end
    text(x, y + floor(max(0, h - (height or 13)) / 2), value, color + style)
end

local function stroke(x, y, toX, toY, color)
    line(x, y, toX, toY, solid, color)
end

local function diamond(x, y, size, color)
    stroke(x, y - size, x + size, y, color)
    stroke(x + size, y, x, y + size, color)
    stroke(x, y + size, x - size, y, color)
    stroke(x - size, y, x, y - size, color)
end

local function frame(x, y, w, h, color)
    rect(x, y, w, h, edge)
    fill(x, y, 16, 1, color)
    fill(x, y, 1, 11, color)
    fill(x + w - 16, y + h - 1, 16, 1, color)
    fill(x + w - 1, y + h - 11, 1, 11, color)
end

local function city(x, y, span, color, dark, lights)
    for i = 0, 9 do
        local width = 9 + (i * 7 % 11)
        local left = x + i * span // 10
        local height = 8 + (i * 13 % 25)
        fill(left, y - height, width, height, i % 3 == 0 and color or dark)
        fill(left + 3, y - height + 3, 2, 2, i % 3 == 0 and lights or color)
        if i % 4 == 1 then fill(left + 7, y - height - 4, 1, 5, color) end
    end
end

local titleItems = { "Start Chapter 1", "Input Setup", "Credits", "Chapters 2 + 3", "Exit to EdgeTX" }

local function title(state)
    fill(0, 185, 480, 135, ink)
    fill(16, 192, 246, 94, field)
    fill(267, 192, 197, 94, field)
    frame(16, 192, 246, 94, edge)
    frame(267, 192, 197, 94, gold)
    fill(16, 185, 448, 1, edge)
    fill(16, 185, 72, 2, teal)
    city(28, 280, 220, haze, shelf, gold)
    label(29, 196, 216, 31, "The city went dark.", cream, medium)
    label(29, 233, 213, 19, "Recover the last fuse.", muted, small)
    if (state.best or 0) > 0 then
        fill(26, 257, 137, 20, ink)
        fill(26, 257, 2, 20, teal)
        label(33, 257, 126, 20, "BEST  " .. state.best, teal, small)
    else
        diamond(35, 269, 4, gold)
        stroke(44, 269, 102, 269, edge)
    end
    for index, item in ipairs(titleItems) do
        local y = 198 + (index - 1) * 17
        local selected = index == (state.titleIndex or 1)
        if selected then
            fill(281, y, 171, 16, shelf)
            fill(281, y, 2, 16, gold)
            triangle(443, y + 4, 443, y + 11, 448, y + 8, gold)
        else
            fill(281, y + 15, 170, 1, shadow)
        end
        local value = index == 1 and state.resumeChapterOne and "Resume Chapter 1" or item
        label(292, y, 146, 16, value, selected and cream or muted, bold)
    end
    fill(16, 293, 448, 1, edge)
    local hint = state.menuHint or ("WHEEL - CHOOSE   " .. (state.confirmLabel or "ENTER / SF") .. " - CONFIRM")
    label(26, 297, 427, 18, state.status or hint, muted, small)
end

local panelColors = {
    ["CHAPTER SELECT"] = violet, ["SIGNAL CONTROLS"] = teal, ["CHECK THE SIGNALS"] = teal,
    ["INPUT PREVIEW"] = teal, ["USE YOUR FREE HAND"] = teal, ["OUT OF HITS"] = rose,
    ["CREDITS"] = violet,
}

function design.panel(tag, heading)
    local accent = panelColors[heading] or gold
    fill(0, 0, 480, 320, ink)
    fill(15, 15, 450, 290, field)
    fill(17, 17, 446, 67, shelf)
    fill(17, 17, 446, 3, haze)
    fill(17, 17, 87, 2, accent)
    fill(17, 271, 446, 32, shadow)
    fill(17, 270, 446, 1, edge)
    frame(15, 15, 450, 290, accent)
    fill(26, 86, 289, 1, edge)
    fill(26, 85, 49, 2, accent)
    stroke(431, 29, 449, 29, haze)
    stroke(415, 71, 448, 71, haze)
    diamond(438, 48, 12, edge)
    diamond(438, 48, 5, accent)
    label(33, 24, 382, 18, tag, accent, small)
    label(32, 48, 395, 32, heading, cream, medium)
end

local mainPanels = { paused = gold, controls = teal, credits = violet, dead = rose, cleared = teal }

function design.decorateMain(state)
    if state.screen == "title" then
        title(state)
        return
    end
    local accent = mainPanels[state.screen]
    if not accent then return end
    if state.screen == "cleared" and type(state.drawEnding) == "function" then return end
    frame(14, 13, 452, 294, accent)
    fill(22, 21, 29, 2, accent)
    fill(22, 25, 3, 55, haze)
    fill(454, 240, 3, 53, haze)
    stroke(399, 28, 445, 28, edge)
    diamond(449, 28, 5, accent)
    local hint = state.screen == "controls" and state.menuHint or state.screen == "paused" and state.pauseHint
    if hint then
        fill(30, 272, 422, 22, shadow)
        label(37, 272, 410, 22, hint, muted, small)
    end
    stroke(26, 294, 94, 294, edge)
    diamond(101, 294, 3, accent)
end

function design.option(x, y, w, value, selected)
    if selected then
        fill(x, y, w, 25, shelf)
        frame(x, y, w, 25, gold)
    else
        fill(x, y + 24, w, 1, shadow)
    end
    label(x + 11, y, w - 21, 25, value, selected and cream or muted, bold)
end

function design.releaseChapter()
    chapterImage, triedChapterArt = nil, nil
end

function design.chapterArt()
    local x, y, w, h = 321, 85, 136, 176
    if not triedChapterArt then
        triedChapterArt = true
        if artwork and artwork.open and lcd.drawBitmap then
            local image, width, height = artwork.open(artPath)
            if image and width == w and height == h then chapterImage = image end
        end
    end
    if chapterImage then
        lcd.drawBitmap(chapterImage, x, y)
    else
        fill(x, y, w, h, plum)
        triangle(x, y + h - 2, x + 52, y + 22, x + 113, y + h - 2, shelf)
        triangle(x + 13, y + h - 2, x + 99, y + 21, x + w - 1, y + h - 2, shadow)
        local centerX, centerY = x + w // 2, y + 73
        circle(centerX, centerY, 39, haze)
        circle(centerX, centerY, 31, edge)
        diamond(centerX, centerY, 20, violet)
        diamond(centerX, centerY, 12, gold)
        fill(centerX - 1, centerY - 8, 3, 16, cream)
        stroke(centerX - 30, centerY, centerX - 24, centerY, gold)
        stroke(centerX + 24, centerY, centerX + 30, centerY, gold)
        city(x + 6, y + h - 8, w - 22, edge, shelf, teal)
    end
    frame(x, y, w, h, violet)
end

local function chapterMark(index, x, y, accent)
    if index == 1 then
        stroke(x - 5, y + 5, x + 5, y + 5, accent)
        stroke(x - 5, y + 5, x - 4, y - 1, accent)
        stroke(x + 5, y + 5, x + 4, y - 1, accent)
        stroke(x - 4, y - 1, x - 2, y - 4, accent)
        stroke(x + 4, y - 1, x + 2, y - 4, accent)
        fill(x - 2, y - 5, 5, 1, accent)
        fill(x, y + 7, 2, 2, accent)
    elseif index == 2 then
        diamond(x, y, 7, accent)
        rect(x - 2, y - 2, 5, 5, accent)
    elseif index == 3 then
        stroke(x - 6, y - 4, x + 6, y - 4, accent)
        stroke(x - 6, y + 4, x + 6, y + 4, accent)
        fill(x - 2, y - 6, 3, 5, accent)
        fill(x + 2, y + 2, 3, 5, accent)
    else
        stroke(x - 6, y, x + 6, y, accent)
        stroke(x - 6, y, x - 2, y - 4, accent)
        stroke(x - 6, y, x - 2, y + 4, accent)
    end
end

function design.chapterRow(index, name, prefix, selected, locked)
    local x, y, w, h = 27, 96 + (index - 1) * 35, 285, 33
    local accent = index == 1 and gold or index == 2 and violet or teal
    fill(x, y, w, h, selected and shelf or shadow)
    frame(x, y, w, h, selected and accent or edge)
    fill(x + 2, y + 3, 27, 25, selected and field or ink)
    chapterMark(index, x + 15, y + 15, selected and accent or muted)
    if prefix and prefix ~= "" then
        label(x + 35, y, 22, h, prefix, accent, small)
    end
    local labelX = prefix and prefix ~= "" and x + 59 or x + 36
    if locked then
        label(labelX, y, x + w - labelX - 7, 17, name, selected and cream or muted, bold)
        label(labelX, y + 17, x + w - labelX - 7, 16, "LOCKED", accent, tiny)
    else
        label(labelX, y, x + w - labelX - 7, h, name, selected and cream or muted, bold)
    end
end

local laneColors = { gold, teal, violet, rose }

function design.lane(x, lane, value, ready)
    local accent = laneColors[lane]
    fill(x, 130, 93, 66, ready and shelf or shadow)
    frame(x, 130, 93, 66, ready and accent or edge)
    fill(x + 10, 140, 27, 23, ready and accent or field)
    label(x + 19, 140, 17, 23, tostring(lane), ready and ink or accent, bold)
    diamond(x + 68, 151, 8, ready and accent or edge)
    label(x + 11, 168, 75, 22, value, ready and cream or muted, small)
    fill(x + 10, 189, 73, 2, ready and accent or edge)
end

function design.line(x, y, value, color, style, width)
    label(x, y, width or 425, 20, value, color, style)
end

return design

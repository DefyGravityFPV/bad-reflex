local target, artwork = ...
local lcd = target or lcd
local endings = {}
local ink, paper, muted = lcd.RGB(0x0A0C16), lcd.RGB(0xFFF1DD), lcd.RGB(0xBEC8DA)
local small, heading, bold = SMLSIZE or 0, MIDSIZE or 0, BOLD or 0
local large = DBLSIZE or heading
local solid = SOLID or 0
local stories = {
    { 0xFFCB81, 0x2E1D2C, "THE SUN IS HOME", "You returned the last fuse.", "Real morning reaches Room Zero.", "finish-fuse" },
    { 0x8DF3DD, 0x112938, "TIME MOVES AGAIN", "You rang the city into the next hour.", "The bells finally let it be quiet.", "finish-bell" },
    { 0xFFC49F, 0x242040, "THE CITY WAKES", "You brought both cities out of rehearsal.", "The Clerk leaves the window open for you.", "finish-dawn" },
}

local function text(value, x, y, width, color, font)
    if font == large and lcd.sizeText and lcd.sizeText(value, font) > width then font = heading end
    if lcd.sizeText and lcd.sizeText(value, font) > width then font = small end
    lcd.drawText(x, y, value, color + font)
end

local function skyline(accent, shade)
    lcd.drawFilledRectangle(0, 0, 480, 320, shade)
    lcd.drawFilledCircle(361, 89, 63, accent)
    lcd.drawFilledCircle(345, 77, 57, shade)
    for i = 0, 7 do
        local x, top = i * 60, 146 - i % 3 * 23
        lcd.drawFilledRectangle(x, top, 58, 180 - top, ink)
        lcd.drawLine(x + 6, top - 5, x + 51, top - 5, solid, accent)
        for j = 1, 3 do lcd.drawFilledRectangle(x + j * 13, top + 9, 3, 8, accent) end
    end
end

function endings.draw(chapter, score, actions, selected)
    local story = stories[chapter]
    local accent, shade = lcd.RGB(story[1]), lcd.RGB(story[2])
    local painted = lcd.encoreBackdrop and lcd.encoreBackdrop(story[6])
    if not painted and artwork then painted = artwork.paint(lcd, "/SCRIPTS/BadReflex/backdrop-" .. story[6] .. ".bmp", ink) end
    if not painted then skyline(accent, shade) end
    lcd.drawFilledRectangle(15, 12, 155, 24, ink)
    lcd.drawFilledRectangle(15, 12, 3, 24, accent)
    text("CHAPTER COMPLETE", 24, 18, 141, accent, small)
    lcd.drawFilledRectangle(12, 179, 316, 83, ink)
    lcd.drawFilledRectangle(12, 179, 316, 2, accent)
    text(story[3], 20, 188, 302, paper, large)
    text(story[4], 20, 222, 285, paper, bold)
    text(story[5], 20, 243, 290, muted, small)
    lcd.drawFilledRectangle(338, 221, 130, 41, ink)
    text("9 BOSSES CLEARED", 344, 225, 117, accent, small)
    text(score .. " POINTS", 344, 244, 117, paper, bold)
    lcd.drawFilledRectangle(0, 265, 480, 55, ink)
    local width = math.floor(448 / #actions)
    for index, action in ipairs(actions) do
        local x = 16 + (index - 1) * width
        if index == selected then
            lcd.drawFilledRectangle(x, 269, width - 3, 27, accent)
        else
            lcd.drawFilledRectangle(x, 269, width - 3, 27, shade)
        end
        text(action, x + 8, 276, width - 15, index == selected and ink or paper, small)
    end
    text("ENTER / CONFIRM     RTN / BACK", 17, 302, 446, muted, small)
end

return endings

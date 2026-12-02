local display, images = ...
local lcd, Bitmap = display or lcd, images or Bitmap
local story = {}
local folder = "/SCRIPTS/BadReflex/"
local hold = 600
local medium, small = MIDSIZE or 0, SMLSIZE or 0
local black = lcd.RGB(0x080B14)
local white = lcd.RGB(0xF6F1E5)
local pale = lcd.RGB(0xB7C8DB)
local blue = lcd.RGB(0x70DBFA)
local gold = lcd.RGB(0xFFD173)
local pink = lcd.RGB(0xFF64AD)
local green = lcd.RGB(0x7CE8BE)
local violet = lcd.RGB(0xC4A9FF)
local orange = lcd.RGB(0xFF9D69)
local cards = {
    { art = "story-city.bmp", place = "LEVEL 1 / BLACKOUT SIGN", title = "ONE SIGN STILL SHINES",
        line = "Every light in town went out. One sign stayed on.", color = blue },
    { art = "story-theft.bmp", place = "THE ROOF", title = "THE HERON TOOK IT",
        line = "It stole the city's last fuse. Take it back.", color = pink },
    { art = "story-clerk.bmp", place = "ROOM ZERO", title = "THE FUSE TICKS",
        line = "There's a room number scratched into it.", second = "Downstairs, the Night Clerk is waiting.", color = gold },
    { art = "story-bell.bmp", place = "UNDER THE HOTEL", title = "SOMETHING RINGS BELOW",
        line = "The Clerk slips you a brass key.", second = "Wake the bell so Lost & Found will open.", color = gold },
    { art = "story-flood.bmp", place = "LEVEL 2 / FLOODED LOST & FOUND", title = "THE CITY LOST THE DAWN",
        line = "Everything the city loses washes up down here.", second = "Someone has filed the sunrise under Missing.", color = green },
    { art = "story-coat.bmp", place = "CLOAKROOM", title = "AN EMPTY COAT BOWS",
        line = "The Collector won't give up the claim ticket.", second = "It says you've left something in your pockets.", color = green },
    { art = "story-conductor.bmp", place = "THE PLATFORM BELOW", title = "LAST TRAIN TO YESTERDAY",
        line = "The ticket says Platform Minus One.", second = "The Conductor has never heard of tomorrow.", color = green },
    { art = "story-moon.bmp", place = "THE END OF THE LINE", title = "THE MOON IS STILL AWAKE",
        line = "The Moon saw who took the dawn.", second = "It won't let anybody leave until they listen.", color = violet },
    { art = "story-dawn.bmp", place = "LEVEL 3 / DEPARTMENT OF DAWN", title = "THE MORNING IS A SET",
        line = "The Department replaced the dawn with a prop.", second = "The Clerk's key fits the door marked Backstage.", color = orange },
    { art = "story-moths.bmp", place = "THE ASSEMBLY", title = "THE MOTHS CALL A VOTE",
        line = "All in favor of keeping the city dark?", second = "A thousand little wings go up.", color = pink },
    { art = "story-unmaker.bmp", place = "BEHIND THE CURTAIN", title = "SHE UNPICKS THE HORIZON",
        line = "The Unmaker pulls on one loose thread.", second = "The city starts to come apart at the edges.", color = orange },
    { art = "story-sun.bmp", place = "THE STAGE", title = "THE FALSE SUN WAKES",
        line = "Put the fuse back while the thing is looking.", second = "The real sun has waited in the dark all night.", color = gold },
    { art = "story-window.bmp", place = "THE FIRST REAL MORNING", title = "ROOM ZERO HAS A WINDOW",
        line = "The Clerk crosses Missing off your ticket.", second = "Then, at last, it opens the window.", color = blue },
}

local ranges = { {1, 2}, {3, 3}, {4, 4}, {5, 6}, {7, 7}, {8, 8}, {9, 10}, {11, 11}, {12, 12} }
local chapterSalt = { 0x13579BDF, 0x5EAF10D5, 0x36A9F2B7 }
story.count = #ranges
story.finishFirst, story.finishLast = 13, 13

function story.chapterFor(encounter)
    return math.floor((encounter - 1) / 3) + 1
end

function story.rangeFor(encounter)
    local range = ranges[encounter]
    return range[1], range[2]
end

function story.seed(base, encounter)
    local mixed = (base ~ chapterSalt[story.chapterFor(encounter)]) & 0x7FFFFFFF
    return math.max(1, mixed % 2147483647)
end

local function loadCard(index)
    if not Bitmap or not Bitmap.open or not lcd.drawBitmap then return end
    local path = folder .. cards[index].art
    if images and images.hasBands(path) then return end
    local ok, image = pcall(Bitmap.open, path)
    if ok then return image end
end

function story.new(first, last, now, shortOpening)
    return { index = first, last = last, started = now, hold = shortOpening and 500 or hold }
end

function story.clip(scene)
    return "scene-" .. string.sub(cards[scene.index].art, 7, -5)
end

function story.step(scene, now)
    local elapsed = now - scene.started
    if elapsed >= scene.hold then
        if scene.index >= scene.last then return true end
        scene.index = scene.index + 1
        scene.started = now
        scene.hold = hold
        scene.image, scene.tried = scene.nextImage, scene.nextTried
        scene.nextImage, scene.nextTried = nil, false
        return false, true
    end
    -- Open only the next panel after the current one has been painted.
    if scene.tried and not scene.nextTried and scene.index < scene.last and elapsed >= 48 then
        scene.nextTried = true
        scene.nextImage = loadCard(scene.index + 1)
    end
    return false
end

local function nextLine(value, y, style, fallback)
    local _, height
    if lcd.sizeText then _, height = lcd.sizeText(value, style) end
    return math.ceil(y + (height or fallback) + 4)
end

function story.draw(scene, now)
    local card = cards[scene.index]
    local backdrop = lcd.sceneBackdrop and lcd.sceneBackdrop(card.art)
    local streamed = backdrop or images and images.paint(lcd, folder .. card.art, black)
    if not scene.tried then
        scene.tried = true
        if not streamed then scene.image = loadCard(scene.index) end
    end
    if not streamed then
        lcd.drawFilledRectangle(0, 0, 480, 320, black)
        if scene.image then lcd.drawBitmap(scene.image, 0, 0) end
    end
    local elapsed = math.max(0, math.min(scene.hold, now - scene.started))
    local width = math.floor(444 * elapsed / scene.hold)
    lcd.drawFilledRectangle(18, 224, 444, 92, black)
    lcd.drawFilledRectangle(18, 224, 3, 92, card.color)
    if width > 0 then lcd.drawFilledRectangle(18, 221, width, 2, card.color) end
    lcd.drawText(28, 230, card.place, card.color + small)
    local titleStyle = medium
    if lcd.sizeText and lcd.sizeText(card.title, titleStyle) > 424 then titleStyle = small end
    local titleY = nextLine(card.place, 230, small, 14)
    local bodyY = nextLine(card.title, titleY, titleStyle, 23)
    lcd.drawText(28, titleY, card.title, white + titleStyle)
    lcd.drawText(28, bodyY, card.line, pale + small)
    if card.second then lcd.drawText(28, nextLine(card.line, bodyY, small, 14), card.second, pale + small) end
end

return story

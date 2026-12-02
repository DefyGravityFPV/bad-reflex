-- Draw real game states through the standalone viewport on a modeled native LCD.
TINSIZE, SMLSIZE, MIDSIZE, DBLSIZE, XXLSIZE, BOLD = 0x200, 0x300, 0x400, 0x500, 0x600, 0x100
SOLID, DOTTED = 0, 1

local root = "sd/SCRIPTS/BadReflex/"
local display = dofile(root .. "display.lua")
local fight = dofile(root .. "fight.lua")
local drive = assert(loadfile("tools/replay.lua"))("route")
local encore = dofile(root .. "encore.lua")
local driveEncore = assert(loadfile("tools/encore-smoke.lua"))("driver")
local sizes = {
    [0] = { 7, 17 }, [BOLD] = { 7, 17 }, [TINSIZE] = { 4, 10 }, [SMLSIZE] = { 6, 14 },
    [MIDSIZE] = { 10, 23 }, [DBLSIZE] = { 14, 33 }, [XXLSIZE] = { 27, 54 },
}

local function artSize(path)
    if string.find(path, "encore-head-", 1, true) then return 172, 54 end
    if string.find(path, "encore-arena-", 1, true) then return 448, 158 end
    if string.find(path, "encore-", 1, true) then return 480, 220 end
    if string.find(path, "title.bmp", 1, true) then return 480, 185 end
    if string.find(path, "chapter-menu.bmp", 1, true) then return 136, 176 end
    if string.find(path, "story-", 1, true) then return 480, 220 end
    if string.find(path, "arena-", 1, true) then return 445, 205 end
    if string.find(path, "header-", 1, true) then return 220, 55 end
    return 124, 55
end

local function checkLayout(width, height, expectedPercent)
    local native, texts, bitmaps = {}, {}, {}
    local artAvailable, draws = true, 0
    local ringProbe

    function native.RGB(value) return (value << 16) | 0x8000 end
    function native.sizeText(value, flags)
        local size = assert(sizes[flags & 0x700], "Unknown native font.")
        return #value * size[1], size[2]
    end

    local function point(x, y)
        assert(x >= 0 and x < width and y >= 0 and y < height
            and x == math.floor(x) and y == math.floor(y), "Pixel outside native LCD.")
    end

    local function box(x, y, w, h)
        assert(w >= 1 and h >= 1, "Empty native box.")
        point(x, y)
        point(x + w - 1, y + h - 1)
        draws = draws + 1
    end

    native.drawRectangle = box
    function native.drawFilledRectangle(x, y, w, h, color)
        box(x, y, w, h)
        if ringProbe and x == ringProbe.x - ringProbe.radius and y == ringProbe.barY and h == 2 then
            ringProbe.chargeColor = color
        end
    end
    function native.drawLine(x, y, x2, y2)
        point(x, y)
        point(x2, y2)
        draws = draws + 1
    end

    function native.drawFilledTriangle(x, y, x2, y2, x3, y3)
        point(x, y)
        point(x2, y2)
        point(x3, y3)
        draws = draws + 1
    end

    function native.drawCircle(x, y, r, color)
        point(x, y)
        assert(r >= 1 and r == math.floor(r), "Missing native circle.")
        draws = draws + 1
        if ringProbe and x == ringProbe.x and y == ringProbe.y and r == ringProbe.radius then
            ringProbe.ringColor = color
        end
    end
    native.drawFilledCircle = native.drawCircle

    function native.drawText(x, y, value, flags)
        local w, h = native.sizeText(value, flags)
        box(x, y, w, h)
        texts[value] = { top = y, bottom = y + h }
    end

    local function assertTextGap(upper, lower)
        local first, second = assert(texts[upper], upper), assert(texts[lower], lower)
        assert(first.bottom < second.top, "No gap between " .. upper .. " and " .. lower)
    end

    Bitmap = {
        open = function(path)
            if not artAvailable then return end
            local w, h = artSize(path)
            return { path = path, w = w, h = h }
        end,
        getSize = function(image) return image.w, image.h end,
    }
    function native.drawBitmap(image, x, y, percent)
        percent = percent or 100
        assert(percent == expectedPercent, "Bitmap and geometry proportions disagree.")
        if image.w > 0 then
            box(x, y, math.floor(image.w * percent / 100 + 0.5), math.floor(image.h * percent / 100 + 0.5))
            bitmaps[image.path] = true
        end
    end

    local viewport = assert(display.new(native, width, height))
    local view = assert(loadfile(root .. "view.lua"))(viewport)
    local story = assert(loadfile(root .. "story.lua"))(viewport)
    local stage = assert(loadfile(root .. "encore-view.lua"))(viewport)
    local chapterArtOpens = 0
    local menus = assert(loadfile(root .. "menu-design.lua"))(viewport, {
        open = function(path)
            chapterArtOpens = chapterArtOpens + 1
            local image = Bitmap.open(path)
            if image then return image, image.w, image.h end
        end,
    })

    view.draw({ screen = "title" })
    assert(texts["Start"] and texts["Input Setup"] and texts["Credits"] and bitmaps["/SCRIPTS/BadReflex/title.bmp"])
    view.draw({ screen = "title", moreChapters = true, resumeChapterOne = true })
    assertTextGap("Resume Chapter 1", "Input Setup")
    menus.decorateMain({ screen = "title", titleIndex = 4, resumeChapterOne = true })
    assertTextGap("The city went dark.", "Recover the last fuse.")
    assertTextGap("Resume Chapter 1", "Input Setup")
    assertTextGap("Input Setup", "Credits")
    assertTextGap("Credits", "Chapters 2 + 3")
    assertTextGap("Chapters 2 + 3", "Exit to EdgeTX")
    local menuHint = "STICK / WHEEL   ENTER / SF - OK   RTN - BACK"
    local pauseHint = "STICK / WHEEL   ENTER / SF - OK   RTN - EXIT"
    menus.decorateMain({ screen = "paused", pauseHint = pauseHint })
    menus.decorateMain({ screen = "controls", menuHint = menuHint })
    menus.panel("BAD REFLEX", "CHAPTER SELECT")
    assertTextGap("BAD REFLEX", "CHAPTER SELECT")
    menus.chapterArt()
    menus.chapterArt()
    menus.chapterRow(1, "The Hour That Wouldn't End", "02", true, true)
    menus.chapterRow(2, "The City Inside the Fuse", "03", false, false)
    menus.chapterRow(3, "Signal Controls", "", false, false)
    menus.chapterRow(4, "Back to Title", "", false, false)
    menus.lane(34, 1, "LEFT", true)
    menus.lane(343, 4, "RIGHT", false)
    assert(texts["Resume Chapter 1"] and texts["Chapters 2 + 3"] and texts["CHAPTER SELECT"]
        and texts["The Hour That Wouldn't End"] and texts["The City Inside the Fuse"] and texts["LOCKED"]
        and texts[menuHint] and texts[pauseHint])
    assert(bitmaps["/SCRIPTS/BadReflex/chapter-menu.bmp"] and chapterArtOpens == 1)
    menus.releaseChapter()
    artAvailable, bitmaps["/SCRIPTS/BadReflex/chapter-menu.bmp"] = false, nil
    local before = draws
    menus.chapterArt()
    menus.chapterArt()
    assert(not bitmaps["/SCRIPTS/BadReflex/chapter-menu.bmp"] and chapterArtOpens == 2 and draws > before)
    menus.releaseChapter()
    artAvailable = true
    view.draw({ screen = "credits" })
    view.draw({ screen = "controls" })
    view.draw({ screen = "paused" })
    view.draw({ screen = "rf" })

    for index = 1, 13 do
        local scene = story.new(index, index, 0)
        story.draw(scene, 200)
        if index == 1 then assertTextGap("LEVEL 1 / BLACKOUT SIGN", "ONE SIGN STILL SHINES") end
    end
    assert(texts["ONE SIGN STILL SHINES"] and texts["THE FALSE SUN WAKES"])
    stage.drawScene(assert(stage.scene(3, 1)), 2, 6)
    assertTextGap("CHAPTER 3 / THE CARTOGRAPHER OF TEETH", "A CITY INSIDE THE FUSE")

    for encounter = 1, 9 do
        local run = fight.new(13131, encounter)
        for _ = 1, 160 do
            view.draw({ screen = "playing", run = run })
            local x, y = drive(run, 1 / 60)
            fight.step(run, 1 / 60, x, y)
        end
        view.draw({ screen = "dead", run = run })
        view.draw({ screen = "cleared", run = run })
    end
    assert(texts["THE BLACK GLASS HERON"] and texts["RTN - PAUSE"] and texts["RIGHT STICK - MOVE"])
    assert(bitmaps["/SCRIPTS/BadReflex/header-heron.bmp"] and bitmaps["/SCRIPTS/BadReflex/arena-heron.bmp"])

    local frames, peak = 0, 0
    for chapter = 2, 3 do
        for index = 1, 10 do
            local card = stage.scene(chapter, index)
            stage.drawScene(card, 3)
            assert(bitmaps["/SCRIPTS/BadReflex/" .. card.art])
        end
        for encounter = 1, 9 do
            local run, driver = encore.new(chapter, encounter, 13131), driveEncore(0.45, 15)
            for tick = 1, 5400 do
                local cue = encore.observe(run)
                if tick % 9 == 0 then
                    local before = draws
                    stage.drawBattle(cue, { "SA", "SB", "SE", "SF" })
                    frames, peak = frames + 1, math.max(peak, draws - before)
                end
                encore.step(run, 1 / 40, driver(cue, 1 / 40))
                if run.screen ~= "playing" then break end
            end
            assert(run.screen == "cleared")
            stage.drawResult(encore.observe(run), encounter == 9, 1)
        end
    end
    assert(texts["REVERSE"] and texts["STEER TO THE BLUE RING"] and texts["PLAY NOW"]
        and texts["CHAPTER CLEARED"], "Alternate and mixed phases must be legible at the native size.")
    assert(bitmaps["/SCRIPTS/BadReflex/encore-head-audience.bmp"]
        and bitmaps["/SCRIPTS/BadReflex/encore-arena-audience.bmp"])

    local lesson = encore.new(2, 1, 13131)
    local cue = encore.observe(lesson)
    stage.drawBattle(cue, { "SA", "SB", "SE", "SF" })
    assert(texts["WATCH THE FOUR NOTES"])
    for _ = 1, 240 do
        if lesson.phase == "reply" then break end
        encore.step(lesson, 1/40, {})
    end
    cue = encore.observe(lesson)
    assert(cue.phase == "reply" and not cue.open)
    stage.drawBattle(cue, { "SA", "SB", "SE", "SF" })
    assert(texts["PLAY ON THE STRIKE LINE"] and texts["Play when the note's center reaches the line."])
    encore.step(lesson, 1/40, { lane = 1 })
    stage.drawBattle(encore.observe(lesson), { "SA", "SB", "SE", "SF" })
    assert(texts["TOO EARLY"])
    for _ = 1, 100 do
        if cue.open then break end
        encore.step(lesson, 1/40, {})
        cue = encore.observe(lesson)
    end
    assert(cue.open and cue.lane == 1 and cue.notes[1].progress == 1, "The note should open with its center on the strike line.")
    texts = {}
    stage.drawBattle(cue, { "SA", "SB", "SE", "SF", downOnly = true })
    assert(texts["SA"] and texts["PLAY ON THE STRIKE LINE"] and not texts["MOVE SA DOWN NOW"],
        "Rhythm play should retain a static switch legend and direct attention to the line.")
    encore.step(lesson, 1/40, { lane = 1 })
    stage.drawBattle(encore.observe(lesson), { "SA", "SB", "SE", "SF" })
    assert(texts["CORRECT / NEXT NOTE"])

    if expectedPercent == 100 then
        local winder, steer = encore.new(3, 5, 13131), driveEncore()
        local dt = 1 / 40
        local charging, ready
        for _ = 1, 240 do
            local movement = encore.observe(winder)
            local target = movement.target
            if target and target.ready and target.charge > 0 and (not charging or movement.open) then
                local x, y = math.floor(target.x + 0.5), math.floor(target.y + 0.5)
                ringProbe = { x = x, y = y, radius = target.r, barY = y + target.r + 2 }
                stage.drawBattle(movement, { "SA", "SB", "SC", "SD" })
                local expectedColor = native.RGB(movement.open and 0xC4FFD7 or 0x77DEFB)
                assert(ringProbe.ringColor == expectedColor and ringProbe.chargeColor == expectedColor,
                    "The movement ring and charge bar should turn green only when the game accepts a switch.")
                ringProbe = nil
                if movement.open then
                    ready = true
                    break
                end
                charging = true
            end
            encore.step(winder, dt, steer(movement, dt))
        end
        assert(charging and ready, "The ring color regression must exercise both charging and ready states.")
    end

    artAvailable, texts = false, {}
    view.releaseArt()
    stage.releaseArt()
    view.draw({ screen = "title" })
    story.draw(story.new(1, 1, 0), 200)
    view.draw({ screen = "playing", run = fight.new(13131) })
    stage.drawScene(stage.scene(2, 1), 0)
    stage.drawBattle(encore.observe(encore.new(3, 1, 13131)), { "UP", "RIGHT", "DOWN", "LEFT" })
    assert(texts["BAD REFLEX"] and texts["ONE SIGN STILL SHINES"] and texts["THE BLACK GLASS HERON"],
        "Missing bitmaps must leave a working title, story, and fight.")
    assert(draws > 1000)
    assert(texts["THE BELLS WON'T STOP"] and texts["THE CARTOGRAPHER OF TEETH"],
        "Encore story and mechanics must work without bitmaps.")
    assert(frames >= 500 and peak <= 200, "Encore must keep a bounded drawing budget.")
    print(string.format("%dx%d: twenty-seven encounters and missing-art fallback in bounds, %d encore frames, peak %d calls",
        width, height, frames, peak))
end

local reference = {}
assert(display.new(reference, 480, 320) == reference, "Reference LCD must keep its original drawing calls.")
assert(display.new(reference, 128, 64) == nil, "Monochrome display must be rejected.")
checkLayout(480, 320, 100)
checkLayout(320, 240, 66)
checkLayout(480, 272, 85)
checkLayout(800, 480, 150)
checkLayout(320, 480, 66)

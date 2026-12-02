-- Run after tools/export-arcade.ps1 with Lua 5.3 from the project root.
local packageRoot = arg[1] or "dist/arcade-cabinet/bad-reflex"
local makePilot = assert(loadfile("tools/encore-smoke.lua"))("driver")
local sandbox = setmetatable({ assert = assert, ipairs = ipairs, pairs = pairs, math = math, string = string,
    table = table, type = type, tonumber = tonumber, tostring = tostring, pcall = pcall, setmetatable = setmetatable }, {
    __index = function(_, key) error("Unexpected cabinet global: " .. key) end,
    __newindex = function(_, key) error("Cabinet leaked a global: " .. key) end,
})
local segment = assert(loadfile(packageRoot .. "/segments/encore.lua", "t", sandbox))()
local dt, seed = 1 / 60, 13131
local directions = { { -1, 0 }, { 0, -1 }, { 0, 1 }, { 1, 0 } }
local keyboard = { "J", "I", "K", "L" }
local neutral = { x = 0, y = 0, auxX = 0, auxY = 0 }
assert(segment.api == 1 and segment.id == "bad-reflex" and segment.chapters[1] == 2 and segment.chapters[2] == 3)

local checkedMedia = {}
local function checkMedia(key, extension)
    local name = key .. extension
    if checkedMedia[name] then return end
    local file = assert(io.open(packageRoot .. "/media/" .. name, "rb"))
    local bytes = file:read("*a")
    file:close()
    assert(#bytes <= 384 * 1024, "Oversized media: " .. name)
    if extension == ".bmp" then
        local width, height, planes, depth, compression = string.unpack("<I4I4I2I2I4", bytes, 19)
        assert(bytes:sub(1, 2) == "BM" and width * height <= 12000 and planes == 1 and depth == 24 and compression == 0,
            "Invalid cabinet bitmap: " .. key)
    else
        assert(bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WAVE", "Invalid sound: " .. key)
        local formatStart = assert(bytes:find("fmt ", 13, true)) + 8
        local format, channels, rate, _, _, bits = string.unpack("<I2I2I4I4I2I2", bytes, formatStart)
        assert(format == 1 and channels == 1 and rate == 32000 and bits == 16, "Invalid cabinet WAV: " .. key)
    end
    checkedMedia[name] = true
end

local function noop() end
local widths = { small = 6, normal = 8, heading = 11 }
local function makeHost(labels, allowBitmap)
    local frameImages, sounded, artwork, rendered = 0, {}, {}, {}
    local function draw(session)
        frameImages = 0
        session:draw()
        assert(frameImages <= 1, "An Encore frame requested more than one bitmap.")
    end
    return {
        fill = noop, line = noop, tri = noop,
        text = function(x, y, value, _, font)
            assert(x >= 0 and y >= 0 and y < 320 and x + #value * widths[font] <= 480)
            rendered[value] = true
        end,
        measure = function(value, font) return #value * widths[font] end,
        bitmap = function(key, x, y)
            assert(x >= 0 and y >= 0 and x + 172 <= 480 and y + 73 <= 320)
            frameImages = frameImages + 1
            if not allowBitmap then return false end
            checkMedia(key, ".bmp")
            artwork[key] = true
            return true
        end,
        play = function(key)
            checkMedia(key, ".wav")
            sounded[key] = true
        end,
        signalLabels = function() return labels end,
    }, draw, sounded, artwork, rendered
end

local function stepSignal(session, lane, analog)
    local position = directions[lane]
    if analog then session:step(dt, { auxX = position[1], auxY = position[2] })
    else session:step(dt, { lane = lane }) end
    session:step(dt, neutral)
end

local function playChapter(chapter, startingScore, analog)
    local host, draw, sounds, art, labels = makeHost(not analog and keyboard or nil, true)
    local session = segment.new(host, seed, { chapter = chapter, boss = 1, score = startingScore })
    draw(session)
    assert(labels["CHECK THE SIGNALS"] and labels[analog and "LEFT" or "J"])
    session:step(dt, neutral)
    for lane = 1, 4 do
        stepSignal(session, lane, analog)
        assert(sounds["encore-lane-" .. lane], "The practice bank must recognize every lane.")
    end
    draw(session)
    assert(labels["ALL SIGNALS HEARD"])

    local cleared, boss = (chapter - 1) * 9, 0
    local pilot, pendingLane, signalAt
    for tick = 1, 60 * 360 do
        local cue = session:observe()
        local x, y, lane
        if cue then
            if cue.bossIndex ~= boss then
                boss = cue.bossIndex
                pilot, pendingLane = makePilot(0.45, 15, 0.82), nil
            end
            local sample = pilot(cue, dt)
            x, y = sample.x, sample.y
            if sample.lane then pendingLane, signalAt = sample.lane, tick + 6 end
            if pendingLane and tick >= signalAt then lane, pendingLane = pendingLane, nil end
        end
        local position = analog and lane and directions[lane]
        local level, score, finished = session:step(dt, { x = x or 0, y = y or 0,
            lane = not analog and lane or nil, auxX = position and position[1] or 0, auxY = position and position[2] or 0 })
        if tick % 11 == 0 then draw(session) end
        if level > cleared then
            assert(level == cleared + 1 and score > startingScore)
            cleared = level
        end
        if finished then
            assert(level == chapter * 9 and boss == 9, "The cabinet chapter ended before clearing every boss.")
            local portraitCount, sceneCount = 0, 0
            for key in pairs(art) do
                if key:match("^encore%-head%-") then portraitCount = portraitCount + 1
                else sceneCount = sceneCount + 1 end
            end
            assert(portraitCount == 9 and sceneCount >= 9)
            assert(sounds["encore-finish-" .. chapter] and labels["CHAPTER COMPLETE"])
            if chapter == 2 then
                assert(sounds["encore-lesson-watch"] and sounds["encore-lesson-play"])
                assert(labels["PLAY ON THE STRIKE LINE"] and labels["J"], "Show the strike cue and its control legend.")
            else
                assert(labels[analog and "NUDGE LEFT NOW" or "PRESS J NOW"], "Match the played controls in the cue text.")
            end
            print(string.format("Chapter %d: all nine encounters, story art, finale and audio via %s in %.1fs.",
                chapter, analog and "spare-stick signals with independent steering" or "lane edges", tick / 60))
            return score
        end
    end
    error("Chapter timed out at boss " .. boss)
end

local bank = playChapter(2, 2400, false)
playChapter(3, bank, true)

local host, draw, _, _, rendered = makeHost(keyboard, false)
local checkpoint = { chapter = 3, boss = 7, score = 3850 }
local failed = segment.new(host, seed, checkpoint)
local pilot = makePilot(0.45, 15, 0.82)
local sawScore, finished
for tick = 1, 60 * 90 do
    local cue = failed:observe()
    local input = cue and cue.phrase == 1 and pilot(cue, dt) or neutral
    local level, score, done = failed:step(dt, input)
    assert(level == 24, "A resumed encounter must retain its global milestone.")
    sawScore = sawScore or score > checkpoint.score
    if tick % 41 == 0 or done then draw(failed) end
    if done then
        assert(sawScore and score == checkpoint.score and rendered["THE SIGNAL WENT DARK"])
        finished = true
        break
    end
end
assert(finished, "A loss should end the session with only banked progress.")
local retry = segment.new(host, seed, checkpoint)
local level, score, done = retry:step(dt, neutral)
draw(retry)
assert(level == 24 and score == checkpoint.score and not done)
print("Encore loss, chapter checkpoint retry, score rollback, and declined bitmap rendering passed.")

local fullHost, drawFull, _, _, overlay = makeHost(keyboard, false)
local backdrop
fullHost.backdrop = function(key)
    backdrop = key
    return true
end
fullHost.fill = function(x, y, width, height)
    assert(x > 0 or y > 0 or width < 480 or height < 320, "A live overlay covered the entire backdrop.")
end
fullHost.bitmap = function() error("The accepted backdrop should skip the compact bitmap.") end
local full = segment.new(fullHost, seed, { chapter = 2, boss = 1 })
drawFull(full)
assert(backdrop == "signal-hall" and overlay["CHECK THE SIGNALS"] and overlay["J"])
full:step(dt, { action = true })
drawFull(full)
assert(backdrop == "encore-bellmouth" and overlay["THE BELLS WON'T STOP"]
    and overlay["The sunrise comes back. The city still rings."])
print("Encore full backdrops preserved live signal controls and captions.")

for chapter = 2, 3 do
    local radio = { "SA", "SB", "SC", "SD", downOnly = true, positions = { -1, -1, -1, -1 } }
    local radioHost, radioDraw, sounds, _, painted = makeHost(radio, true)
    local backdrop
    radioHost.backdrop = function(key) backdrop = key; return true end
    local run = segment.new(radioHost, seed, { chapter = chapter, boss = 1 })
    radioDraw(run)
    assert(backdrop == "undertone-lock" and painted["UNDERTONE LOCK"])
    assert(painted["Start with all four switches fully up."] and painted["SA"] and painted["SB"]
        and painted["SC"] and painted["SD"], "Both radio chapters must start with the switch check.")
    local heldSteering = { x = 0.7, y = -0.45 }
    run:step(dt, heldSteering)
    assert(next(sounds) == nil, "Radio axes must stay silent in tuning.")
    radio.positions[2] = 1
    run:step(dt, { lane = 2 })
    radioDraw(run)
    assert(painted["Follow the numbered switch order."])
    radio.positions[2] = -1
    run:step(dt, neutral)
    for lane = 1, 4 do
        radio.positions[lane] = 1
        run:step(dt, { lane = lane, x = heldSteering.x, y = heldSteering.y })
        assert(sounds["encore-lane-" .. lane])
        radio.positions[lane] = 0
        for _ = 1, 30 do run:step(dt, neutral) end
        radioDraw(run)
        assert(backdrop == "undertone-lock", "The middle position must not advance tuning.")
        radio.positions[lane] = -1
        run:step(dt, neutral)
    end
    radioDraw(run)
    assert(painted["UNDERTONE LOCK OPEN"])
    for _ = 1, 30 do run:step(dt, heldSteering) end
    local _, phase = run:observe()
    assert(phase == "story")
end
print("Encore Undertone Lock passed for both radio chapters with switch-only entry, ordered notes, full-up release and live art.")

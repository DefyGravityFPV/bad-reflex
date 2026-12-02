-- Exercise the generated API using only the cabinet's documented host calls.
local root = arg[1] or "dist/arcade-cabinet/bad-reflex"
local expectedTelegraph = arg[2]
local dt, seed = 1 / 60, 13131
local storyTicks = 6 * 60
local load = { assert = assert, error = error, ipairs = ipairs, pairs = pairs, next = next,
    math = math, string = string, table = table, type = type, tonumber = tonumber,
    tostring = tostring, select = select, pcall = pcall, setmetatable = setmetatable }
setmetatable(load, {
    __index = function(_, key) error("Unexpected cabinet global: " .. key) end,
    __newindex = function(_, key) error("Cabinet leaked a global: " .. key) end
})

local function read(path)
    local file = assert(io.open(root .. "/" .. path, "rb"))
    local bytes = file:read("*a")
    file:close()
    return bytes
end

local api = assert(loadfile(root .. "/arcade.lua", "t", load))()
assert(api.api == 1 and api.id == "bad-reflex" and type(api.new) == "function")
local notice = read("LICENSE.txt")
assert(string.match(notice, "Source version: ([%d.]+)") == api.version)
assert(api.credits.title == "Bad Reflex" and api.credits.creator == "DefyGravityFPV / Variable Gravity")
assert(api.credits.text == "Based on Bad Reflex, created by DefyGravityFPV / Variable Gravity.")
assert(string.find(notice, api.credits.text, 1, true))
local licenseFile = assert(io.open("LICENSE", "rb"))
local license = string.gsub(licenseFile:read("*a"), "\r\n?", "\n")
licenseFile:close()
assert(string.sub(notice, -#license) == license, "The cabinet must include the full project license.")
local drive = assert(loadfile("tools/replay.lua"))("route")
local fight = dofile("sd/SCRIPTS/BadReflex/fight.lua")
local story = assert(loadfile("sd/SCRIPTS/BadReflex/story.lua", "t", {
    lcd = { RGB = function(color) return color end }, math = math, string = string
}))()
local bosses = {
    "THE BLACK GLASS HERON", "THE NIGHT CLERK", "THE BELL BENEATH", "THE COAT COLLECTOR",
    "THE DROWNED CONDUCTOR", "THE AQUARIUM MOON", "THE PARLIAMENT OF MOTHS", "THE UNMAKER", "THE FALSE SUN"
}

local portraits = { "heron", "clerk", "bell", "coat", "conductor", "moon", "moth", "unmaker", "sun" }
local panels = { "city", "theft", "clerk", "bell", "flood", "coat", "conductor", "moon", "dawn", "moths", "unmaker", "sun", "window" }
local pictures, requiredPictures = {}, {}
local function checkBitmap(key, width, height, used)
    local bm = read("media/" .. key .. ".bmp")
    assert(string.sub(bm, 1, 2) == "BM")
    local w, h = string.unpack("<i4i4", bm, 19)
    local planes, depth, compression = string.unpack("<I2I2I4", bm, 27)
    assert(w == width and h == height and h * w <= 12000 and #bm <= 384 * 1024, "Invalid cabinet bitmap size " .. key)
    assert(planes == 1 and depth == 24 and compression == 0, "Unsupported cabinet bitmap " .. key)
    pictures[key] = { w, h }
    if used then requiredPictures[key] = true end
end
for _, name in ipairs(portraits) do
    checkBitmap(name .. "-fight", 124, 55, name == "sun")
    checkBitmap("header-" .. name, 218, 55, true)
end
for _, name in ipairs(panels) do checkBitmap("story-" .. name, 160, 73, true) end

local tones = {}
local function checkWav(key)
    local wav = read("media/" .. key .. ".wav")
    assert(#wav <= 384 * 1024 and string.sub(wav, 1, 4) == "RIFF" and string.sub(wav, 9, 12) == "WAVE")
    local fmt = assert(string.find(wav, "fmt ", 13, true))
    local format, channels, rate, _, _, bits = string.unpack("<I2I2I4I4I2I2", wav, fmt + 8)
    assert(format == 1 and channels == 1 and rate == 32000 and bits == 16, "Invalid cabinet WAV " .. key)
    tones[key] = true
end
for _, key in ipairs({ "beam", "hit", "pattern", "guard", "clear" }) do checkWav(key) end
for _, name in ipairs(panels) do checkWav("scene-" .. name) end
local voices = { "practice", "stairs", "hall", "orbit", "stamps", "ladders", "doors", "bell", "coats",
    "conductor", "tide", "moths", "seam", "eclipse" }
for _, name in ipairs(voices) do checkWav("voice-" .. name) end

local widths = { tiny = 5, small = 6, normal = 8, heading = 11 }
local function newHost(hasArt)
    local drawn, sounds, fills, text, currentArt = {}, {}, 0, {}, nil
    local host = {}
    local function point(x, y)
        assert(x >= 0 and x < 480 and y >= 0 and y < 320, "Drawing outside the LCD")
    end
    local function rgb(color)
        assert(type(color) == "number" and color >= 0 and color <= 0xFFFFFF, "Unmasked LCD style")
    end
    function host.fill(x, y, w, h, color)
        point(x, y)
        assert(w > 0 and h > 0 and x + w <= 480 and y + h <= 320, "Invalid fill rectangle")
        rgb(color)
        if x == 0 and y == 0 and w == 480 and h == 320 then fills, currentArt = fills + 1, nil end
    end
    function host.line(x, y, x2, y2, color)
        point(x, y)
        point(x2, y2)
        rgb(color)
    end
    function host.tri(x, y, x2, y2, x3, y3, color)
        point(x, y)
        point(x2, y2)
        point(x3, y3)
        rgb(color)
    end
    function host.text(x, y, value, color, size)
        point(x, y)
        assert(type(value) == "string" and widths[size], "Invalid cabinet font")
        assert(x + host.measure(value, size) <= 480 and not string.find(value, "[\r\n]"), "Text overflows the cabinet: " .. value)
        text[value] = true
        rgb(color)
    end
    function host.measure(value, size)
        return #value * assert(widths[size])
    end
    function host.bitmap(key, x, y)
        point(x, y)
        assert(not currentArt or currentArt == key, "Multiple cabinet bitmaps in one frame")
        currentArt = key
        local size = assert(pictures[key], "Undeclared bitmap " .. key)
        assert(x + size[1] <= 480 and y + size[2] <= 320, "Bitmap exceeds LCD")
        drawn[key] = true
        return hasArt
    end
    function host.play(key)
        assert(tones[key], "Undeclared audio key " .. key)
        sounds[key] = (sounds[key] or 0) + 1
    end
    if hasArt == nil then host.bitmap, host.play = nil, nil end
    return host, drawn, sounds, text, function() return fills end
end

-- Firmware omits the optional method lookup on strings.
debug.setmetatable("", nil)
local artHost, drawn, sounds, labels, artFrames = newHost(true)
local fallbackHost, fallbackArt, _, fallbackLabels, fallbackFrames = newHost(false)
local run = api.new(artHost, seed)
local noDraw = api.new(newHost(nil), seed)
local fallback = api.new(fallbackHost, seed)

local function step(x, y, expectedLevel, expectedScore, expectedDone, tick)
    local input = { x = x, y = y, throttle = 0.5, action = tick % 173 == 0 }
    local level, score, done = run:step(dt, input)
    assert(type(level) == "number" and level == math.floor(level) and level >= 0 and level <= 1000000)
    assert(type(score) == "number" and score == math.floor(score) and score >= 0 and score <= 1000000)
    assert(type(done) == "boolean")
    assert(level == expectedLevel and score == expectedScore and done == expectedDone,
        string.format("Step %d diverged: level=%d score=%d finished=%s, expected %d/%d/%s",
            tick, level, score, tostring(done), expectedLevel, expectedScore, tostring(expectedDone)))
    local quietLevel, quietScore, quietDone = noDraw:step(dt, input)
    local plainLevel, plainScore, plainDone = fallback:step(dt, input)
    assert(quietLevel == level and quietScore == score and quietDone == done, "Skipping draw changed gameplay")
    assert(plainLevel == level and plainScore == score and plainDone == done, "Missing media changed gameplay")
    if tick % 7 == 0 or done then run:draw(); run:draw() end
    if tick % 11 == 0 or done then fallback:draw() end
end

local tick = 0
local heronInputs = {}
local function driveStory(first, last, level, score, final)
    local started = tick
    local scene = story.new(first, last, math.floor(tick * 5 / 3))
    local done
    repeat
        tick = tick + 1
        done = story.step(scene, math.floor(tick * 5 / 3))
        step(0, 0, level, score, done and final, tick)
    until done
    assert(tick - started == storyTicks * (last - first + 1), "Story panels did not each hold six seconds.")
end

run:draw()
fallback:draw()
assert(not sounds["scene-city"], "Drawing a still must not replay its cue.")
local banked = 0
local chapterSeeds = {}
local expectedCallouts = {}
assert(story.count == #bosses and api.version == "3.2.2")
for encounter = 1, story.count do
    local first, last = story.rangeFor(encounter)
    driveStory(first, last, encounter - 1, banked, false)
    local chapter, bossSeed = story.chapterFor(encounter), story.seed(seed, encounter)
    if not chapterSeeds[chapter] then chapterSeeds[chapter] = bossSeed end
    assert(bossSeed == chapterSeeds[chapter])
    local oracle = fight.new(bossSeed, encounter)
    for _ = 1, 60 * 150 do
        local x, y = drive(oracle, dt)
        fight.step(oracle, dt, x, y, false)
        if oracle.room.beat == "study" and oracle.room.callout and oracle.room.kind ~= "coats" then
            expectedCallouts[oracle.room.callout] = true
        end
        if encounter == 1 then heronInputs[#heronInputs + 1] = { x, y } end
        tick = tick + 1
        local cleared = oracle.screen == "cleared"
        assert(oracle.screen ~= "dead", "Fixture pilot lost " .. bosses[encounter])
        step(x, y, cleared and encounter or encounter - 1, banked + oracle.score, false, tick)
        if cleared then break end
    end
    assert(oracle.screen == "cleared" and oracle.perfect, "Fixture did not clear cleanly: " .. bosses[encounter])
    if encounter == 1 and expectedTelegraph then
        assert(labels[expectedTelegraph] and fallbackLabels[expectedTelegraph],
            "The exported cabinet did not draw the expected Heron telegraph.")
        print("Exported cabinet drew the expected Heron telegraph.")
    end
    banked = banked + oracle.score
end
assert(chapterSeeds[1] ~= chapterSeeds[2] and chapterSeeds[1] ~= chapterSeeds[3] and chapterSeeds[2] ~= chapterSeeds[3])
driveStory(story.finishFirst, story.finishLast, story.count, banked, true)

for key in pairs(requiredPictures) do assert(drawn[key] and fallbackArt[key], "Missed art " .. key) end
assert(artFrames() > 100 and fallbackFrames() > 100)
for _, boss in ipairs(bosses) do assert(labels[boss] and fallbackLabels[boss], "Missed title " .. boss) end
for label in pairs(expectedCallouts) do assert(labels[label] and fallbackLabels[label], "Missed or clipped callout " .. label) end
assert(labels["BACK - EXIT"] and fallbackLabels["BACK - EXIT"], "The cabinet must show its host's exit action.")
assert(not labels["RTN - PAUSE"] and not fallbackLabels["RTN - PAUSE"], "The cabinet must not show the standalone RTN prompt.")
for _, seen in ipairs({ labels, fallbackLabels }) do
    for _, pass in ipairs({ "DOWN 1/2", "UP 2/2" }) do
        local warning = false
        for label in pairs(seen) do
            if string.find(label, pass .. " IN ", 1, true) == 1
                and string.find(label, "Line up with the marked gap.", 1, true) then
                warning = true
                break
            end
        end
        assert(warning and seen[pass .. " / Stay in the gap."], "Missing readable rack cues for " .. pass)
    end
end
assert(labels["ROOM ZERO HAS A WINDOW"] and fallbackLabels["ROOM ZERO HAS A WINDOW"])
assert(fallbackLabels["THE HERON TOOK IT"] and fallbackLabels["THE FUSE TICKS"])
assert(sounds.beam and sounds.pattern and sounds.guard and sounds.clear == story.count)
for _, name in ipairs(panels) do assert(sounds["scene-" .. name] == 1, "Missing or repeated story cue " .. name) end
for _, name in ipairs(voices) do assert(sounds["voice-" .. name], "Missing chapter voice for " .. name) end

local terminalLevel, terminalScore, terminalDone = run:step(dt, { x = 1, y = -1, throttle = 1, action = true })
assert(terminalLevel == story.count and terminalScore == banked and terminalDone)
local fresh = api.new(artHost, seed)
fresh:draw()
local level, score, finished = fresh:step(dt, { x = 0, y = 0, throttle = 0.5, action = false })
assert(level == 0 and score == 0 and not finished, "A clean restart inherited an earlier run.")
local oldLevel, oldScore, oldFinished = run:step(dt, { x = 0, y = 0, throttle = 0.5, action = false })
assert(oldLevel == terminalLevel and oldScore == terminalScore and oldFinished, "New session changed the old one.")

local losingHost, lossArt, lossSounds, lossText = newHost(false)
local losing = api.new(losingHost, seed)
local function loseStep(x, y)
    return losing:step(dt, { x = x, y = y, throttle = 0.5, action = false })
end
for _ = 1, 2 * storyTicks do loseStep(0, 0) end
for _, input in ipairs(heronInputs) do level, score, finished = loseStep(input[1], input[2]) end
assert(level == 1 and score > 0 and not finished)
local earned = score
for _ = 1, storyTicks do loseStep(0, 0) end
local clerk = fight.new(story.seed(seed, 2), 2)
for _ = 1, 2700 do
    local tx, ty, nearest = clerk.x, clerk.y, math.huge
    for _, family in ipairs({ "diamonds", "rails", "shards", "darts" }) do
        for _, item in ipairs(clerk[family]) do
            if item.active then
                local x = math.max(23, math.min(457, item.x or (item.x1 + item.x2) / 2))
                local y = math.max(72, math.min(266, item.y or (item.y1 + item.y2) / 2))
                local dx, dy = x - clerk.x, y - clerk.y
                local distance = dx * dx + dy * dy
                if distance < nearest then tx, ty, nearest = x, y, distance end
            end
        end
    end
    local dx, dy = tx - clerk.x, ty - clerk.y
    local scale = math.max(3, math.sqrt(dx * dx + dy * dy))
    local x, y = dx / scale, dy / scale
    fight.step(clerk, dt, x, y, false)
    level, score, finished = loseStep(x, y)
    assert(level == 1 and score == earned + clerk.score and finished == (clerk.screen == "dead"))
    if finished then break end
end
assert(finished and lossSounds.hit == 3, "The natural loss did not report its earned cabinet result.")
losing:draw()
assert(lossArt["clerk-fight"] and lossText["OUT OF HITS"] and lossText["0 / 3"])
assert(lossText["SCORE  " .. score], "The completed cabinet run must display its reported score.")

-- The host can hold a paused frame or leave a session without forwarding any input.
local inputHost = newHost(false)
local fill = inputHost.fill
local left, right, top, bottom
function inputHost.fill(x, y, w, h, color)
    fill(x, y, w, h, color)
    if color == 0xFF375E and y >= 67 and y < 272 then
        left, right = math.min(left, x), math.max(right, x + w - 1)
        top, bottom = math.min(top, y), math.max(bottom, y + h - 1)
    end
end
local inputRun = api.new(inputHost, seed)
local function sparkPosition()
    left, right, top, bottom = 480, -1, 320, -1
    inputRun:draw()
    assert(left <= right and top <= bottom, "The host did not draw the spark.")
    return (left + right) / 2, (top + bottom) / 2
end
local function inputStep(x, y, throttle, action)
    local reached, points, done = inputRun:step(dt, { x = x, y = y, throttle = throttle, action = action })
    assert(reached == 0 and points == 0 and not done, "Ordinary input changed cabinet lifecycle.")
end
for _ = 1, 2 * storyTicks do inputStep(0, 0, 0.5, false) end
local startX, startY = sparkPosition()
inputStep(0, 0, 0.5, true)
inputStep(0, 0, 0.5, false)
local neutralX, neutralY = sparkPosition()
assert(neutralX == startX and neutralY == startY, "Neutral input or the action edge moved the spark.")
for _ = 1, 6 do inputStep(1, 1, 1, false) end
local movedX, movedY = sparkPosition()
assert(movedX > startX and movedY > startY, "Full positive cabinet input must steer right and down.")
for _ = 1, 5 do
    local pausedX, pausedY = sparkPosition()
    assert(pausedX == movedX and pausedY == movedY, "A host pause must hold the spark while drawing.")
end
for _ = 1, 6 do inputStep(-1, -1, 0, false) end
local resumedX, resumedY = sparkPosition()
assert(resumedX < movedX and resumedY < movedY, "Full negative cabinet input must steer left and up after a host pause.")
inputRun = api.new(inputHost, seed)
inputStep(0, 0, 0.5, false)

local checkpointHost, _, _, checkpointText = newHost(false)
local checkpointRun = api.new(checkpointHost, seed, {chapter = 1, boss = 2, score = 1600})
local completed, bank, ended = checkpointRun:step(dt, {x = 0, y = 0, throttle = 0.5, action = false})
assert(completed == 1 and bank == 1600 and not ended, "Chapter 1 resume must restore the earned checkpoint.")
checkpointRun:draw()
assert(checkpointText["THE FUSE TICKS"] and not checkpointText["ONE SIGN STILL SHINES"],
    "Reopening a checkpoint must start at the saved boss's story.")

print(string.format("Cabinet API %d, %s %s: Chapter 1 clear, %d encounters, %d points in %d fixed steps.",
    api.api, api.id, api.version, terminalLevel, terminalScore, tick))
print("Six-second stills, scene cues, single resident art, fresh session, Clerk loss, media limits and draw independence passed.")
print("Neutral and full axes, single action edge, host-held pause, and fresh host re-entry passed.")

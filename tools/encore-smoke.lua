-- The review pilot reads the same observation used by the EdgeTX renderer.
local abs, floor, max, min, sqrt = math.abs, math.floor, math.max, math.min, math.sqrt

local function visibleDriver(reaction, sampleRate, axisSpeed, trackingDelay)
    local sampleEvery = 1 / (sampleRate or 15)
    local delay = reaction or 0.48
    local speed = axisSpeed or 0.82
    local clock, sampleAt, laneAt, nextSwitchAt = 0, 0, nil, 0
    local aimAt, markerKey, activeMark, answered = 0, nil, nil, nil
    local steerX, steerY = 0, 0
    local response = {}
    local positions = trackingDelay and {} or nil
    local function quantize(value)
        return (value < 0 and -1 or 1) * floor(abs(value) * 10 + 0.5) / 10
    end
    return function(cue, dt)
        clock = clock + dt
        response.lane = nil
        if clock >= sampleAt then
            sampleAt = clock + sampleEvery - 0.000001
            local key = cue.phrase * 100 + cue.beat
            local geometry = cue.waypoint or cue.target
            local nextMarker = geometry and (cue.marker == "carry" and key + 0.5 or key) or nil
            if markerKey ~= nextMarker then
                markerKey, aimAt = nextMarker, clock + delay
                if positions then positions = {} end
            end
            steerX, steerY = 0, 0
            if geometry then
                local dx, dy = geometry.x - cue.x, geometry.y - cue.y
                if positions then
                    -- Use an older visible position when modeling continuous tracking.
                    positions[#positions + 1] = { time = clock, x = dx, y = dy }
                    while positions[2] and positions[2].time + trackingDelay <= clock do table.remove(positions, 1) end
                    local seen = positions[1]
                    if seen.time + trackingDelay <= clock then dx, dy = seen.x, seen.y
                    else dx, dy = 0, 0 end
                end
                local distance = sqrt(dx * dx + dy * dy)
                local park = positions and cue.marker == "still" and geometry == cue.target and distance <= geometry.r * 0.6
                if clock >= aimAt and distance > 2 and not park then
                    local scale = min(speed, distance / 27) / distance
                    steerX, steerY = quantize(dx * scale), quantize(dy * scale)
                end
            end
            local lane = cue.lane or (cue.historyIndex and cue.history[cue.historyIndex])
            local mark = cue.open and lane and key * 10 + lane or nil
            if mark ~= activeMark then
                activeMark, laneAt = mark, mark and clock + delay or nil
                if not mark then answered = nil end
            end
            if laneAt and mark ~= answered and clock >= laneAt and clock >= nextSwitchAt then
                answered, nextSwitchAt, response.lane = mark, clock + 0.34, lane
            end
        end
        response.x, response.y = steerX, steerY
        return response
    end
end

if ... == "driver" then return visibleDriver end

local encore = dofile("sd/SCRIPTS/BadReflex/encore.lua")
local encounterCount, total = encore.bossCount, 0
local function runBoss(chapter, boss, seed, scenario)
    local dt = 1 / scenario.hz
    local run = encore.new(chapter, boss, seed)
    local drive = visibleDriver(scenario.delay, scenario.sample, scenario.stick, scenario.trackingDelay)
    local beforeX, beforeY = run.x, run.y
    local stickX, stickY = 0, 0
    local observed, switchCount, moved, ready = {}, 0, false, false
    local turns = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 }
    local sounded, demoLanes, nextLane, switchAt = {}, {}, nil, nil
    for tick = 1, scenario.hz * 60 do
        local cue = encore.observe(run)
        local input = drive(cue, dt)
        if cue.teachingBell and cue.phase == "study" then
            assert(not cue.open and not input.lane, "Bellmouth's demonstration must not expect a response.")
            if cue.historyIndex then demoLanes[cue.historyIndex] = cue.history[cue.historyIndex] end
        end
        if input.lane then
            assert(cue.open and cue.lane and input.lane == cue.lane or cue.open and cue.history[cue.historyIndex] == input.lane,
                "The pilot may only act on a visible mark")
            assert(input.lane >= 1 and input.lane <= 4)
            turns[input.lane] = turns[input.lane] + 1
            switchCount = switchCount + 1
            nextLane, switchAt = input.lane, tick + scenario.leverFrames
        end
        observed[cue.mode], observed[cue.phase] = true, true
        if cue.restBeat then observed.restBeat = true end
        if cue.callLane then observed.callLane = true end
        if cue.marker then observed[cue.marker] = true end
        for _, cracked in ipairs(cue.cracked) do if cracked then observed.cracked = true end end
        if cue.target and cue.target.ready then ready = true end
        if run.x ~= beforeX or run.y ~= beforeY then moved = true end
        beforeX, beforeY = run.x, run.y
        if run.screen ~= "playing" then break end
        local lane = nextLane and tick >= switchAt and nextLane or nil
        if lane then nextLane = nil end
        if scenario.stickTravel then
            local travel = dt / scenario.stickTravel
            stickX = stickX + max(-travel, min(travel, input.x - stickX))
            stickY = stickY + max(-travel, min(travel, input.y - stickY))
        else
            stickX, stickY = input.x, input.y
        end
        encore.step(run, dt, { x = stickX, y = stickY, lane = lane })
        if run.sound then sounded[run.sound] = true end
    end
    assert(run.screen == "cleared", string.format("%s: %d:%d, seed %d, %d ms and %d Hz ended %s (%s; %.1fs)",
        scenario.name, chapter, boss, seed, scenario.delay * 1000, scenario.sample,
        run.screen, tostring(run.feedback), run.elapsed))
    local required = 0
    for _, phrase in ipairs(run.phrases) do
        for _, lane in ipairs(phrase.lanes) do
            if lane ~= 0 then required = required + 1 end
        end
    end
    assert(#run.phrases == 3 and observed.study and observed.reply and observed.rest and switchCount >= required and run.contacts > 0)
    assert((chapter == 2 and not moved) or (chapter == 3 and moved and ready), "Every hand has its own role")
    if (chapter == 2 and (boss == 4 or boss == 9)) or (chapter == 3 and boss == 9) then assert(observed.FORWARD) end
    if boss == 9 then assert(observed.REVERSE) end
    if chapter == 2 and boss == 2 then assert(observed.restBeat) end
    if chapter == 2 and (boss == 3 or boss == 6) then assert(observed.callLane) end
    if chapter == 2 and boss == 5 then assert(observed.cracked) end
    if chapter == 3 and (boss == 3 or boss == 8) then assert(observed.arm and observed.carry) end
    if chapter == 2 and boss == 1 then
        for lane = 1, 4 do
            assert(demoLanes[lane] == lane, "Bellmouth must show all four signals in order before the player answers.")
            assert(turns[lane] > 0 and sounded["lane-" .. lane], "The first exercise should use all four lit and audible switches")
        end
        assert(sounded["lesson-watch"] and sounded["lesson-play"], "Give Bellmouth's demonstration and reply distinct voices.")
    end
    total = total + 1
    return run
end

local presets = {
    { name = "quick read", delay = 0.35, sample = 20, hz = 60, stick = 0.84, leverFrames = 0 },
    { name = "review capture timing", delay = 0.45, sample = 15, hz = 60, stick = 0.82, leverFrames = 6 },
    { name = "deliberate read and physical control travel", delay = 0.50, sample = 12, hz = 40, stick = 0.78,
        leverFrames = 6, trackingDelay = 0.09, stickTravel = 0.10 },
}
for _, scenario in ipairs(presets) do
    for chapter = 2, 3 do
        local combatSeconds = {}
        for boss = 1, encounterCount do
            local shortest, longest, contacts = math.huge, 0, 3
            for _, seed in ipairs({ 31, 809, 4231, 13131, 907823, 728158337 }) do
                local run = runBoss(chapter, boss, seed, scenario)
                combatSeconds[seed] = (combatSeconds[seed] or 0) + run.elapsed
                shortest, longest = min(shortest, run.elapsed), math.max(longest, run.elapsed)
                contacts = min(contacts, run.contacts)
            end
            print(string.format("Chapter %d boss %d, %s: 6/6 cleared, %.1f-%.1f seconds, at least %d hits remaining.",
                chapter, boss, scenario.name, shortest, longest, contacts))
        end
        if scenario.name == "review capture timing" then
            assert(combatSeconds[13131] >= 219 and combatSeconds[13131] <= 244,
                string.format("Chapter %d expected five-minute pacing, combat alone took %.1fs", chapter, combatSeconds[13131]))
            print(string.format("Chapter %d review route totals %.1f seconds of combat before story and menus.", chapter, combatSeconds[13131]))
        end
    end
end

-- Keep reaction time and lever travel the same while ignoring the route hint
-- or parking at the first ready ring. Missing a note is not a blocked route.
local function movementShortcut(boss, seed, shortcut)
    local scenario = presets[3]
    local dt = 1 / scenario.hz
    local run = encore.new(3, boss, seed)
    local drive = visibleDriver(scenario.delay, scenario.sample, scenario.stick)
    local beat, previewAt, pendingLane, switchAt, parked
    local greatestRingSpeed, greatestPlateTravel = 0, 0
    local previousX, previousY, firstShadowEdge
    for tick = 1, scenario.hz * 60 do
        local cue = encore.observe(run)
        if run.screen ~= "playing" then break end
        local liveBeat = not cue.practice and cue.phase == "reply" and cue.phrase * 100 + cue.beat or nil
        if liveBeat ~= beat then
            beat, previewAt, parked = liveBeat, nil, false
            previousX, previousY, firstShadowEdge = nil, nil, nil
        end
        local guide = cue.waypoint
        if liveBeat then
            local ring = cue.target
            if previousX then
                local dx, dy = ring.x - previousX, ring.y - previousY
                greatestRingSpeed = math.max(greatestRingSpeed, sqrt(dx * dx + dy * dy) / dt)
            end
            previousX, previousY = ring.x, ring.y
            for _, plate in ipairs(cue.hazards) do
                if plate.w > 0 and plate.h > 0 and not plate.active then previewAt = previewAt or run.age end
            end
            local topShadow = shortcut == "park" and cue.hazards[1]
            if topShadow and topShadow.active then
                local edge = topShadow.y + topShadow.h
                firstShadowEdge = firstShadowEdge or edge
                greatestPlateTravel = math.max(greatestPlateTravel, abs(edge - firstShadowEdge))
            end
            if shortcut == "direct" then cue.waypoint = nil end
            if cue.open then parked = true end
        end
        local sample = drive(cue, dt)
        cue.waypoint = guide
        -- The review driver reuses its sample. Don't replace its held axes.
        local holdStill = liveBeat and shortcut == "park" and parked
        local input = { x = holdStill and 0 or sample.x, y = holdStill and 0 or sample.y }
        if sample.lane then pendingLane, switchAt = sample.lane, tick + scenario.leverFrames end
        if pendingLane and switchAt <= tick then input.lane, pendingLane = pendingLane, nil end
        local contacts = run.contacts
        encore.step(run, dt, input)
        if liveBeat and run.contacts < contacts and run.feedback == "THE RED PLATE CAUGHT YOU" then
            local contact = false
            for _, plate in ipairs(run.hazards) do
                if plate.active and plate.w > 0 and plate.h > 0
                    and run.x + 5 > plate.x and run.x - 5 < plate.x + plate.w
                    and run.y + 5 > plate.y and run.y - 5 < plate.y + plate.h then
                    contact = true
                end
            end
            assert(contact, "A blocked route must hit a solid plate shown on screen.")
            assert(previewAt and cue.duration - cue.remaining - previewAt >= 0.50,
                "The obstacle must preview before it punishes this shortcut.")
            return true, greatestRingSpeed, greatestPlateTravel
        end
    end
    return false, greatestRingSpeed, greatestPlateTravel
end

local movementSeeds = { 31, 809, 4231, 13131, 907823, 728158337 }
for _, boss in ipairs({ 3, 4, 8 }) do
    local collisions = 0
    for _, seed in ipairs(movementSeeds) do
        if movementShortcut(boss, seed, "direct") then collisions = collisions + 1 end
    end
    assert(collisions >= 3, string.format("Chapter 3 boss %d gate caught only %d straight routes", boss, collisions))
    print(string.format("Chapter 3 boss %d gate caught %d/%d straight routes.", boss, collisions, #movementSeeds))
end

local winderCollisions, winderRingSpeed, shadowTravel = 0, 0, 0
for _, seed in ipairs(movementSeeds) do
    local collision, ringSpeed, plateTravel = movementShortcut(5, seed, "park")
    if collision then winderCollisions = winderCollisions + 1 end
    winderRingSpeed = math.max(winderRingSpeed, ringSpeed)
    shadowTravel = math.max(shadowTravel, plateTravel)
end
assert(winderCollisions > 0 and winderRingSpeed >= 65 and shadowTravel >= 18,
    "The Winder's ring needs tracking and moving shadows must catch a parked spark.")
print(string.format("Chapter 3 Winder shadows caught %d/%d parked sparks. Ring reached %.1f pixels per second and shadow swept %.1f pixels.",
    winderCollisions, #movementSeeds, winderRingSpeed, shadowTravel))

-- A missed practice note never costs a hit, a late phrase rewinds exactly, and
-- three missed live attempts end the fight. Chapter 2 ignores stick movement.
local dt, run = 1 / 40, encore.new(2, 9, 13131)
local practice = encore.observe(run)
assert(practice.phase == "study" and practice.practice and practice.contacts == 3)
for _ = 1, 18 * 40 do encore.step(run, dt, { x = 1, y = -1 }) end
assert(run.x == 240 and run.y == 208 and run.contacts == 3 and run.misses > 0)
local drive = visibleDriver()
for _ = 1, 18 * 40 do
    local cue = encore.observe(run)
    if cue.phrase == 2 and cue.phase == "study" then break end
    encore.step(run, dt, drive(cue, dt))
end
assert(run.phrase == 2 and run.contacts == 3 and run.score == 100)
local shown, repeated = {}, 0
local sawMarks
for _ = 1, 32 * 40 do
    local cue = encore.observe(run)
    if cue.phase == "study" and #cue.history == cue.beats then
        local key = table.concat(cue.history, "")
        if sawMarks and not shown[run.contacts] then
            repeated = repeated + 1
            assert(sawMarks == key, "A rewind must show exactly the same marks")
        end
        sawMarks, shown[run.contacts] = key, true
    end
    encore.step(run, dt, {})
    if run.screen == "dead" then break end
end
assert(run.screen == "dead" and run.contacts == 0 and run.score == 100 and repeated == 2)
print(string.format("%d delayed cue-only clears. Practice, immutable rewind, and natural three-hit loss passed.", total))

local function firstReply(boss, phrase)
    local run, drive = encore.new(2, boss, 13131), visibleDriver()
    for _ = 1, 20 / dt do
        local cue = encore.observe(run)
        if cue.phase == "reply" and cue.phrase == phrase then return run end
        encore.step(run, dt, drive(cue, dt))
    end
    error("The requested phrase did not reach its first reply.")
end

local function atBeatAge(run, age, lane)
    local duration = age - run.age
    local steps = math.ceil(duration / dt)
    for _ = 2, steps do encore.step(run, duration / steps, {}) end
    encore.step(run, duration / steps, { lane = lane })
    return encore.observe(run)
end

local early = firstReply(1, 1)
local cue = atBeatAge(early, early.openAt - 0.36, 1)
assert(cue.phase == "reply" and not cue.open and cue.feedback == "WAIT FOR THE MARK" and early.misses == 0,
    "Bellmouth must ignore a throw before its early grace period.")
cue = atBeatAge(early, early.openAt - 0.34, 2)
assert(cue.phase == "reply" and not cue.open and cue.lane == 1 and early.misses == 0
    and cue.notes[1] and not cue.notes[1].open and cue.notes[1].progress < 1,
    "An early wrong lane must be ignored and the approaching note must stay visually closed.")
cue = atBeatAge(early, early.openAt - 0.33, cue.lane)
assert(cue.phase == "reply" and not cue.open and not cue.feedback
    and cue.notes[1] and not cue.notes[1].open and cue.notes[1].progress < 1,
    "A matching early throw must be remembered while the note continues to the line.")
cue = atBeatAge(early, early.openAt - 0.01)
assert(cue.phase == "reply" and cue.notes[1].progress < 1,
    "An accepted early throw must not advance the beat before the line.")
cue = atBeatAge(early, early.openAt + 0.01)
assert(cue.phase == "rest" and cue.feedback == "MARK ANSWERED" and early.misses == 0,
    "The buffered throw must count at the strike line without another press.")

local strike = firstReply(1, 1)
cue = atBeatAge(strike, strike.openAt - 0.36, 1)
assert(cue.feedback == "WAIT FOR THE MARK", "The premature throw must set a timing warning.")
cue = atBeatAge(strike, strike.openAt - 0.01)
assert(not cue.open and not cue.notes[1].open and cue.notes[1].progress < 1,
    "The approaching note must remain visually closed just before the strike line.")
cue = atBeatAge(strike, strike.openAt + 0.01)
assert(cue.open and cue.lane == 1 and not cue.feedback
    and cue.notes[1] and cue.notes[1].open and cue.notes[1].progress == 1,
    "The timing cue must appear and clear the old warning at the strike line.")

local lateWindows = {
    { boss = 1, phrase = 1, window = 2.00 },
    { boss = 1, phrase = 2, window = 1.75 },
    { boss = 8, phrase = 2, window = 1.75 },
}
for _, timing in ipairs(lateWindows) do
    local late = firstReply(timing.boss, timing.phrase)
    local endAge = late.openAt + timing.window
    cue = atBeatAge(late, endAge - 0.02)
    assert(cue.phase == "reply" and cue.open and cue.notes[1] and cue.notes[1].open and cue.notes[1].progress == 1,
        "The note must stay on the strike line through the late window.")
    cue = atBeatAge(late, endAge - 0.01, cue.lane)
    assert(cue.phase == "rest" and cue.feedback == "MARK ANSWERED" and late.misses == 0,
        "A matching throw near the late deadline must count in rehearsal and live play.")
end

local wrong = firstReply(1, 2)
cue = atBeatAge(wrong, wrong.openAt + 1.60)
cue = atBeatAge(wrong, wrong.openAt + 1.61, cue.lane % 4 + 1)
assert(cue.feedback == "WRONG MARK / WATCH IT AGAIN" and wrong.misses == 1 and cue.contacts == 2,
    "A wrong lane still costs a hit during the extended live window.")

local timeout = firstReply(1, 2)
cue = atBeatAge(timeout, timeout.openAt + 1.76)
assert(cue.feedback == "TIME TO LISTEN AGAIN" and timeout.misses == 1 and cue.contacts == 2,
    "A live note still times out when the extended deadline passes.")

local knock = firstReply(6, 1)
cue = atBeatAge(knock, knock.openAt - 0.20)
assert(cue.callLane and not cue.lane and not cue.open, "The hollow first knock must remain a decoy.")
cue = atBeatAge(knock, knock.openAt - 0.10, cue.callLane)
assert(cue.feedback == "WAIT FOR THE MARK" and knock.misses == 0,
    "Early grace must not make the hollow first knock playable.")
cue = atBeatAge(knock, knock.openAt + 0.01)
assert(cue.open and cue.lane and cue.lane ~= cue.callLane and not cue.feedback,
    "The second knock must light at the strike line and clear the earlier timing warning.")
print("Bellmouth strike-line cue, early and late timing, feedback recovery, wrong lane, timeout, and the Knock decoy passed.")

local porcelain = encore.new(2, 5, 13131)
local studyEnd = porcelain.span
cue = atBeatAge(porcelain, studyEnd - 0.64)
local firstWhole, cracked, secondWhole = table.unpack(cue.history)
assert(not cue.open and #cue.history == 3 and not cue.cracked[1] and cue.cracked[2] and not cue.cracked[3],
    "The Porcelain demonstration must show the cracked mark between the two whole marks.")
cue = atBeatAge(porcelain, studyEnd - 0.62, firstWhole)
assert(cue.phase == "study" and not cue.open and porcelain.misses == 0,
    "A correct switch before the demonstration handoff must leave the demonstration playing.")
cue = atBeatAge(porcelain, studyEnd + 0.01)
assert(cue.phase == "reply" and cue.open and cue.lane == firstWhole and cue.historyIndex == 1,
    "Porcelain must listen from the first reply frame without carrying input from outside the handoff.")
encore.step(porcelain, dt, { lane = firstWhole })
cue = encore.observe(porcelain)
assert(cue.phase == "reply" and cue.open and cue.beat == 2 and cue.lane == secondWhole
    and cue.historyIndex == 3 and cue.history[2] == cracked and cue.cracked[2],
    "The first answer must immediately open the next whole mark while keeping the cracked mark visible.")
encore.step(porcelain, dt, { lane = secondWhole })
cue = encore.observe(porcelain)
assert(cue.feedback == "PASSAGE OPEN" and cue.score == 100 and porcelain.misses == 0,
    "Correct consecutive switch edges must clear the rehearsal without a pause between marks.")

local handoff = encore.new(2, 5, 13131)
cue = atBeatAge(handoff, studyEnd - 0.58, cracked)
assert(cue.phase == "study" and handoff.misses == 0, "Cracked switches are ignored during the demonstration.")
cue = atBeatAge(handoff, studyEnd - 0.55, firstWhole)
assert(cue.phase == "reply" and cue.open and cue.beat == 2 and cue.lane == secondWhole and handoff.misses == 0,
    "A matching throw near the handoff must count immediately and open the next whole mark.")
encore.step(handoff, dt, { lane = secondWhole })
assert(encore.observe(handoff).score == 100, "The second whole mark must accept a prompt throw after an early first answer.")

local porcelainLate = firstReply(5, 2)
cue = encore.observe(porcelainLate)
cue = atBeatAge(porcelainLate, 3.99, cue.lane)
assert(cue.phase == "reply" and cue.open and cue.beat == 2 and porcelainLate.misses == 0,
    "Porcelain must accept a correct live answer within the four-second window.")
cue = atBeatAge(porcelainLate, 4.01)
assert(cue.feedback == "TIME TO LISTEN AGAIN" and cue.contacts == 2 and porcelainLate.misses == 1,
    "The new four-second window must still time out if the player skips a whole mark.")

local porcelainCrack = firstReply(5, 2)
cue = encore.observe(porcelainCrack)
encore.step(porcelainCrack, dt, { lane = cue.lane })
cue = encore.observe(porcelainCrack)
assert(cue.open and cue.cracked[2] and cue.history[2] ~= cue.lane)
encore.step(porcelainCrack, dt, { lane = cue.history[2] })
cue = encore.observe(porcelainCrack)
assert(cue.feedback == "WRONG MARK / WATCH IT AGAIN" and cue.contacts == 2 and porcelainCrack.misses == 1,
    "Playing a cracked decoy must still rewind a live phrase.")
print("Porcelain Echo opening, early handoff, consecutive marks, four-second deadline, and cracked decoy passed.")

local motionStep = 1 / 50
local function movementAt(boss, age)
    local run, steer = encore.new(3, boss, 13131), visibleDriver(0, 50)
    for _ = 1, 12 / motionStep do
        local cue = encore.observe(run)
        local input = steer(cue, motionStep)
        input.lane = nil
        if cue.phase == "reply" and run.age >= age - motionStep / 2 then return run, cue, input end
        encore.step(run, motionStep, input)
    end
    error("The requested movement cue did not reach the test frame.")
end

local cabinet, cabinetCue, cabinetInput = movementAt(4, 1.00)
assert(cabinetCue.target.ready and not cabinetCue.open, "The Cabinet ring can be occupied before it is playable.")
cabinetInput.lane = cabinetCue.lane
encore.step(cabinet, motionStep, cabinetInput)
assert(cabinet.phase == "reply" and cabinet.score == 0 and cabinet.misses == 0,
    "A correct switch before the movement cue opens must not advance the mark.")

local movingCabinet, movingCue = movementAt(4, 1.22)
assert(movingCue.open, "The settled Cabinet ring must give an open cue.")
encore.step(movingCabinet, motionStep, { lane = movingCue.lane, x = 0.50 })
assert(movingCabinet.phase == "reply" and movingCabinet.target.ready and movingCabinet.score == 0,
    "A recent open cue must not bypass the Cabinet's centered-stick requirement.")

local choir, choirCue, choirInput = movementAt(6, 2.58)
assert(choirCue.target.ready and choirCue.open, "The Choir must be playable on the last frame before its pause.")
choirInput.lane = choirCue.lane
encore.step(choir, motionStep, choirInput)
assert(choir.phase == "rest" and choir.score == 100 and choir.misses == 0,
    "A matching switch just after the Choir starts its pause must count if the player stayed inside the ring.")

local silentChoir, silentCue, silentInput = movementAt(6, 2.62)
assert(silentCue.target.ready and not silentCue.open, "The Choir must stay visually closed during its pause.")
local choirLane = silentCue.lane
silentInput.lane = choirLane % 4 + 1
encore.step(silentChoir, motionStep, silentInput)
assert(silentChoir.phase == "reply" and silentChoir.score == 0 and silentChoir.misses == 0,
    "An incorrect switch during grace must neither advance nor rewind the mark.")
silentInput.lane = choirLane
encore.step(silentChoir, motionStep, silentInput)
assert(silentChoir.phase == "rest" and silentChoir.score == 100, "The correct switch must still count during grace.")

local lateChoir, lateCue, lateInput = movementAt(6, 2.76)
assert(lateCue.target.ready and not lateCue.open)
lateInput.lane = lateCue.lane
encore.step(lateChoir, motionStep, lateInput)
assert(lateChoir.phase == "reply" and lateChoir.score == 0,
    "A switch well after the Choir's cue closes must wait for the next cue.")

local cartographer, mapCue, mapInput = movementAt(1, 4.58)
assert(mapCue.target.ready and mapCue.open, "The Cartographer must still take a switch just before its deadline.")
mapInput.lane = mapCue.lane
encore.step(cartographer, 0.04, mapInput)
assert(cartographer.phase == "rest" and cartographer.score == 100 and cartographer.misses == 0,
    "A matching switch sampled just after the mark's deadline must get the same grace as the Choir.")
print("Chapter 3 early cues, centered-stick requirement, Choir pause, and deadline grace passed.")

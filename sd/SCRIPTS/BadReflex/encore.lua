local encore = {}
encore.bossCount = 9

local abs, floor, max, min, sin = math.abs, math.floor, math.max, math.min, math.sin
local left, right, top, bottom = 27, 453, 85, 228
local speed, sparkRadius = 178, 5
local laneX = { 91, 190, 290, 389 }
local noteLead, rehearsalWindow, scoredWindow = 0.35, 2.00, 1.75
local porcelainHandoff, porcelainReplyWindow = 0.60, 4.00
local movementClosingGrace = 0.12

local bosses = {
    [2] = {
        { title = "THE BELLMOUTH", motif = "rhythm", lengths = { 4, 3, 4 },
          teach = "Play when the note's center reaches the line." },
        { title = "THE WAX USHER", motif = "wax", lengths = { 2, 3, 5 },
          teach = "Answer the lamps. Leave silent beats untouched." },
        { title = "THE FOUR-TONGUED ORGAN", motif = "organ", lengths = { 2, 3, 5 },
          teach = "The organ calls. Answer when its other tongue lights." },
        { title = "THE MNEMONIC WIDOW", motif = "memory", lengths = { 2, 3, 5 },
          teach = "Watch the thread. Echo the marks in order." },
        { title = "THE PORCELAIN ECHO", motif = "porcelain", lengths = { 2, 3, 4 },
          teach = "Skip cracked marks. Answer the whole marks in order." },
        { title = "THE KNOCK BEHIND THE WALL", motif = "knock", lengths = { 2, 3, 3 },
          teach = "The first knock is hollow. Answer the solid knock." },
        { title = "THE CONDUCTOR OF EMPTY CHAIRS", motif = "chairs", lengths = { 2, 3, 4 },
          teach = "Three chairs are filled. Flip the one left empty." },
        { title = "THE MINUTE EATER", motif = "eater", lengths = { 2, 3, 5 },
          teach = "The pace changes. Keep watching the strike line." },
        { title = "THE CLOCK WITH NO HANDS", motif = "clock", lengths = { 2, 3, 5 },
          teach = "The sign tells you which way to read." },
    },
    [3] = {
        { title = "THE CARTOGRAPHER OF TEETH", motif = "map", lengths = { 1, 2, 4 },
          teach = "Steer through the gap. Flip from the blue ring." },
        { title = "THE STAIRWELL THAT BREATHES", motif = "stairs", lengths = { 1, 2, 4 },
          teach = "Move with the open floor before you answer." },
        { title = "THE LANTERN EEL", motif = "eel", lengths = { 1, 2, 3 },
          teach = "Wake the lantern. Follow its light to the answer." },
        { title = "THE CABINET OF HANDS", motif = "cabinet", lengths = { 1, 2, 4 },
          teach = "Park in the keyhole. Center your stick, then flip." },
        { title = "THE HAND THAT WOUND THE WORLD", motif = "winder", lengths = { 1, 3, 5 },
          teach = "Follow the moving ring. Hold it to wind." },
        { title = "THE CHOIR UNDER GLASS", motif = "glass", lengths = { 1, 2, 4 },
          teach = "Stay in the moving note. Answer while it sings." },
        { title = "THE DOOR THAT COUNTS", motif = "door", lengths = { 1, 2, 4 },
          teach = "Count across the door. Find the gap each time." },
        { title = "THE SEAMSTRESS OF GRAVITY", motif = "seam", lengths = { 1, 2, 3 },
          teach = "Thread the first eye, then carry it to the second." },
        { title = "THE LAST AUDIENCE", motif = "audience", lengths = { 2, 3, 4 },
          teach = "One hand steers. One hand answers." },
    },
}

local function clamp(value, low, high)
    return max(low, min(value, high))
end

local function advanceSeed(value)
    local remainder = value % 44488
    local quotient = floor((value - remainder) / 44488 + 0.5)
    local nextValue = remainder * 48271 - quotient * 3399
    return nextValue > 0 and nextValue or nextValue + 2147483647
end

local function roll(run, low, high)
    run.random = advanceSeed(run.random)
    return low + run.random % (high - low + 1)
end

local function occupied(x, y, target)
    return (x - target.x) ^ 2 + (y - target.y) ^ 2 <= target.r ^ 2
end

local function replyLane(run, offset)
    local current = run.phrases[run.phrase]
    local index = run.beat + (offset or 0)
    return current.lanes[current.reverse and #current.lanes + 1 - index or index]
end

local function phraseKind(motif, index)
    if motif == "memory" then return "echo" end
    if motif == "porcelain" then return "crack" end
    if motif == "clock" and index % 2 == 0 or motif == "audience" and index > 1 then return "echo" end
    return "score"
end

local function createPhrases(run)
    local pattern, previous = {}, 0
    for index, count in ipairs(run.definition.lengths) do
        local lanes, motif = {}, run.definition.motif
        for beat = 1, count do
            -- New phrases can start anywhere. Within a phrase any adjacent marks differ.
            local lane = motif == "rhythm" and index == 1 and beat or roll(run, 1, 4)
            if lane == previous then lane = (lane + roll(run, 1, 3) - 1) % 4 + 1 end
            lanes[beat], previous = motif == "wax" and beat > 1 and (beat + index) % 3 == 0 and 0 or lane, lane
        end
        local demo, cracks, whole = lanes, nil, nil
        if motif == "porcelain" then
            demo, cracks, whole = {}, {}, {}
            for i, lane in ipairs(lanes) do
                if i % 2 == 0 then
                    demo[#demo + 1], cracks[#demo + 1] = lane % 4 + 1, true
                end
                demo[#demo + 1] = lane
                whole[i] = #demo
            end
        end
        pattern[index] = {
            lanes = lanes, demo = demo, cracks = cracks, whole = whole, style = phraseKind(motif, index),
            reverse = motif == "clock" and index % 2 == 0 or motif == "audience" and index == #run.definition.lengths,
            teaching = motif == "rhythm" and index == 1,
            tempo = (index % 2 == 0 and 1.04 or 0.84) + (index == 1 and 0.15 or 0),
        }
    end
    return pattern
end

local function phase(run, key)
    run.phase, run.age = key, 0
end

local function studyTime(phrase)
    if phrase.teaching then return 0.72 * #phrase.demo + 1.35 end
    return phrase.style ~= "score" and 0.72 * #phrase.demo + 0.95 or 1.55
end

local function demoIndex(phrase, age)
    local first = phrase.teaching and 0.75 or 0.35
    return min(#phrase.demo, max(0, 1 + floor((age - first) / 0.72)))
end

local function startPhrase(run)
    local phrase = run.phrases[run.phrase]
    run.beat, run.hold = 1, 0
    run.holdThreshold, run.target = 0, nil
    run.openAt, run.answerAt, run.closeAt = 0, 0, 0
    run.demoMark, run.lastLane = 0, nil
    phase(run, "study")
    run.span, run.sound, run.feedback = studyTime(phrase), phrase.teaching and "lesson-watch" or "incoming", nil
    if run.moves then
        -- Opening an entrance below the board gives a predictable first step on rewinds.
        run.x, run.y = 240, 208
    end
end

local function hazard(run, index, x, y, w, h, active)
    local shape = run.hazardPool[index]
    if not shape then
        shape = {}
        run.hazardPool[index] = shape
    end
    shape.x, shape.y, shape.w, shape.h, shape.active = x, y, w, h, active
    run.hazards[index] = shape
end

local function removeExtra(items, count)
    for index = #items, count + 1, -1 do items[index] = nil end
end

local function horizontalGate(run, target, wall, gap, half, active)
    target.gapX, target.wallY = gap, wall
    hazard(run, 1, left, wall - 7, gap - half - left, 14, active)
    hazard(run, 2, gap + half, wall - 7, right - gap - half, 14, active)
end

local function verticalGate(run, target, wall, gap, half, active)
    target.gapY, target.wallX = gap, wall
    hazard(run, 1, wall - 8, top, 16, max(0, gap - half - top), active)
    hazard(run, 2, wall - 8, gap + half, 16, max(0, bottom - gap - half), active)
end

local function shadowBand(run, center, half, active)
    hazard(run, 1, left, top, right - left, max(0, center - half - top), active)
    hazard(run, 2, left, center + half, right - left, max(0, bottom - center - half), active)
end

local function echoGeometry(run, lane)
    local motif = run.definition.motif
    local t, measure = run.age, run.phrase
    local target = run.targetPoint
    local x = laneX[lane]
    local readyTime, count = 0, 0
    target.gapX, target.wallY, target.gapY, target.wallX = nil, nil, nil, nil
    if motif == "map" or (motif == "audience" and run.beat % 3 == 1) then
        local y = run.beat % 2 == 1 and 110 or 207
        local wallY, half = 157, run.practice and 52 or 44
        local active = t >= 1.18 and t <= run.closeAt
        target.x, target.y, target.r, target.kind = x, y, 24, "cross"
        horizontalGate(run, target, wallY, x, half, active)
        count = 2
    elseif motif == "stairs" then
        local center = 155 + 31 * sin(t * 1.16 + lane * 1.1)
        local half = 36 + 6 * sin(t * 1.7)
        target.x, target.y, target.r, target.kind = x, center, 28, "floor"
        shadowBand(run, center, half, t >= 1.50)
        count = 2
    elseif motif == "eel" or motif == "seam" then
        local firstX = motif == "eel" and (lane <= 2 and 311 or 169) or 240
        local firstY = lane % 2 == 0 and 123 or 194
        if not run.armed then
            target.x, target.y, target.r, target.kind = firstX, firstY, 26, "arm"
        else
            local carry = t - run.armedAt
            local curve = motif == "eel" and 25 * sin(carry * 1.3) or 0
            local closeY = 312 - firstY
            target.x, target.y, target.r, target.kind = x + curve, closeY + 17 * sin(carry * 1.2), 28, "carry"
        end
        local side = lane % 2 == 0 and -1 or 1
        local active = t >= (run.practice and 1.38 or 1.10)
        if motif == "eel" then
            local gap = 240 + 73 * side + 14 * sin(t * 1.9 + measure)
            horizontalGate(run, target, 157, gap, run.practice and 51 or 44, active)
        else
            local gap = 156 + 23 * side + 13 * sin(t * 1.8 + measure)
            verticalGate(run, target, (240 + x) * 0.5, gap, run.practice and 44 or 37, active)
        end
        count = 2
    elseif motif == "cabinet" then
        local y = run.beat % 2 == 0 and 120 or 197
        target.x, target.y, target.r, target.kind = x, y, 26, "still"
        readyTime = 0.38
        local inward = x < 240 and 1 or -1
        local gap = x + inward * 75 + 15 * sin(t * 1.85 + lane)
        horizontalGate(run, target, 157, gap, run.practice and 50 or 40, t >= (run.practice and 1.35 or 1.10))
        count = 2
    elseif motif == "glass" then
        local center = 153 + 27 * sin(t * 1.28 + lane * 0.58)
        target.x, target.y, target.r, target.kind = x + 18 * sin(t * 1.56), center, 26, "breathe"
        local active = t >= 1.48
        shadowBand(run, center, 34, active)
        count = 2
    elseif motif == "door" then
        local y = 120 + (lane - 1) * 25
        local wall, half = 240, 39
        target.x, target.y, target.r, target.kind = x, y, 26, "door"
        verticalGate(run, target, wall, y, half, t >= 1.42)
        count = 2
    elseif motif == "winder" or (motif == "audience" and run.beat % 3 == 2) then
        local winder = motif == "winder"
        local angleRate = winder and (run.practice and 1.56 or 1.87) or 1.31
        local angle = t * angleRate + (lane - 1) * 0.48 + (measure % 2) * 0.9
        local amplitude = (run.practice and 27 or 36) + (winder and 6 or 0)
        local vertical = winder and (run.practice and 33 or 38) or 31
        x = 124 + (lane - 1) * 76
        target.x, target.y = x + amplitude * sin(angle), 157 + vertical * sin(angle + 1.4)
        target.r, target.kind = (run.practice and 32 or 30) - (winder and 1 or 0), "hold"
        readyTime = (run.practice and 0.22 or 0.41) + (winder and 0.08 or 0)
        if winder then
            local liveAt = run.practice and 1.80 or 1.45
            local half = run.practice and 44 or 52 - 14 * clamp((t - liveAt) / 0.65, 0, 1)
            shadowBand(run, target.y, half, t >= liveAt)
        else
            local topY, bottomY = 99 + 10 * sin(t * 1.4), 210 + 7 * sin(t * 1.3 + 1)
            local reach = 30 + 13 * sin(t * 1.7 + lane)
            hazard(run, 1, left, topY - 6, reach, 12, t >= 1.18)
            hazard(run, 2, right - reach, bottomY - 6, reach, 12, t >= 1.18)
        end
        count = 2
    else
        -- The Audience's shutter leaves a shifting aisle between two active plates.
        local center = 152 + 34 * sin(t * 1.15 + lane)
        local half = run.practice and 37 or 33
        local active = t >= 1.28 and t <= run.closeAt
        target.x, target.y, target.r, target.kind = x, center, 27, "relay"
        local topHeight, bottomStart = center - half - top, center + half
        hazard(run, 1, max(left, x - 52), top, 104, max(0, topHeight), active)
        hazard(run, 2, max(left, x - 52), bottomStart, 104, max(0, bottom - bottomStart), active)
        count = 2
    end
    removeExtra(run.hazards, count)
    run.target, run.holdThreshold = target, readyTime
end

local function usesStrikeLine(run, phrase)
    local motif = run.definition.motif
    return not run.moves and phrase.style == "score" and motif ~= "organ" and motif ~= "knock" and motif ~= "chairs"
end

local function startBeat(run, announce)
    phase(run, "reply")
    run.feedback, run.hold = nil, 0
    run.queuedAnswer = false
    run.movementReadyAt = nil
    run.markAnnounced, run.callAnnounced, run.armed, run.armedAt = false, false, false, 0
    local current, motif = run.phrases[run.phrase], run.definition.motif
    local lead = 0
    if run.moves then
        run.openAt = motif == "map" and 1.2 or 1.12
        run.closeAt = motif == "map" and 4.22 or 4.10
        if motif == "eel" then run.closeAt = 7.30 end
        if motif == "seam" then run.closeAt = 6.35 end
        if motif == "glass" then run.openAt, run.closeAt = 1.35, 5.45 end
        if motif == "stairs" or motif == "door" then run.closeAt = 4.65 end
        if motif == "cabinet" then run.closeAt = 5.35 end
        if motif == "winder" then run.closeAt = 4.60 end
        if run.practice then run.closeAt = run.closeAt + 0.38 end
        echoGeometry(run, replyLane(run))
    elseif current.style == "crack" then
        run.openAt, run.closeAt = 0, porcelainReplyWindow
    elseif current.style ~= "score" then
        run.openAt = motif == "clock" and current.tempo * 0.7 or 0.24
        run.closeAt = motif == "clock" and run.openAt + 1.76 or 2.92
    else
        run.openAt = current.tempo + (motif == "clock" and run.beat % 2 == 0 and 0.18 or 0)
        if motif == "knock" then run.openAt = 1.27 + run.beat % 2 * 0.17 end
        if motif == "eater" then run.openAt = max(0.54, 1.2 - run.beat * 0.095 - run.phrase * 0.06) end
        if motif == "organ" then run.openAt = 1.12 end
        if motif == "chairs" then run.openAt = 1.05 end
        if replyLane(run) == 0 then
            run.closeAt = 1.33
        else
            run.closeAt = run.openAt + (run.practice and rehearsalWindow or scoredWindow)
            if usesStrikeLine(run, current) then lead = noteLead end
        end
    end
    run.answerAt = run.openAt - lead
    run.span = run.closeAt
    if announce then run.sound = current.teaching and "lesson-play" or "reply" end
end

local function finishPhrase(run)
    run.score = run.score + (run.practice and 100 or 200)
    if run.phrase == #run.phrases then
        run.screen, run.sound = "cleared", "clear"
        if run.contacts == run.maxContacts then run.score = run.score + 300 end
        run.feedback = "SCORE SEALED"
        phase(run, "result")
        return
    end
    phase(run, "rest")
    run.span, run.sound, run.feedback = 0.86, "phrase", "PASSAGE OPEN"
    run.rest = "nextPhrase"
end

local function rewind(run, feedback)
    run.misses = run.misses + 1
    if not run.practice then run.contacts = run.contacts - 1 end
    run.feedback, run.sound = feedback, run.practice and "rewind" or "hit"
    if run.contacts == 0 then
        run.screen = "dead"
        phase(run, "result")
    else
        phase(run, "rest")
        run.span, run.rest = 1.24, "rewind"
    end
end

local function advanceBeat(run)
    local current = run.phrases[run.phrase]
    if run.beat == #current.lanes then
        finishPhrase(run)
    elseif current.style == "crack" then
        run.beat = run.beat + 1
        startBeat(run, false)
        run.sound = "beat"
    else
        phase(run, "rest")
        run.span, run.rest, run.sound, run.feedback = 0.40, "nextBeat", "beat", "MARK ANSWERED"
    end
end

local function move(run, dt, input)
    local x, y = clamp(input.x or 0, -1, 1), clamp(input.y or 0, -1, 1)
    local scale = speed * dt / max(1, math.sqrt(x * x + y * y))
    run.x = clamp(run.x + scale * x, left, right)
    run.y = clamp(run.y + scale * y, top, bottom)
end

local function hitHazard(run)
    for _, shape in ipairs(run.hazards) do
        if shape.active and shape.w > 0 and shape.h > 0
            and run.x + sparkRadius > shape.x and run.x - sparkRadius < shape.x + shape.w
            and run.y + sparkRadius > shape.y and run.y - sparkRadius < shape.y + shape.h then
            return true
        end
    end
    return false
end

function encore.new(chapter, boss, seed)
    local definition = assert(bosses[chapter] and bosses[chapter][boss], "Unknown Bad Reflex encounter")
    local random = floor(tonumber(seed) or 1) % 2147483647
    local run = {
        screen = "playing", chapter = chapter, bossIndex = boss, definition = definition,
        random = max(1, (random + chapter * 1009 + boss * 223) % 2147483647),
        score = 0, contacts = 3, maxContacts = 3, misses = 0, elapsed = 0, phrase = 1,
        moves = chapter == 3, practice = true, x = 240, y = 208,
        hazards = {}, hazardPool = {}, targetPoint = {}, cue = { notes = {}, history = {}, cracked = {} },
    }
    run.phrases = createPhrases(run)
    startPhrase(run)
    run.pendingSound = run.sound
    return run
end

local function glassCanSing(run)
    return run.definition.motif ~= "glass" or (max(0, run.age - 1.35) % 2.05) <= 1.24
end

local function movementReady(run)
    return run.target.ready and run.target.kind ~= "arm" and run.hold >= run.holdThreshold and glassCanSing(run)
end

function encore.step(run, dt, input)
    run.sound, run.pendingSound = run.pendingSound, nil
    if run.screen ~= "playing" or dt <= 0 then return end
    local elapsed = min(0.10, dt)
    run.elapsed, run.age = run.elapsed + elapsed, run.age + elapsed
    local action = input or {}
    if run.moves then move(run, elapsed, action) end
    if run.phase == "study" then
        local current = run.phrases[run.phrase]
        -- Leave the full demo audible, then accept the first answer during its closing pause.
        if current.style == "crack" and action.lane == replyLane(run) and run.age >= run.span - porcelainHandoff then
            run.lastLane = action.lane
            advanceBeat(run)
        elseif run.age >= run.span then
            startBeat(run, true)
        else
            local index = (current.teaching or current.style ~= "score") and demoIndex(current, run.age) or 0
            if index > run.demoMark then
                run.demoMark, run.sound = index, "lane-" .. current.demo[index]
            end
        end
        return
    end
    if run.phase == "rest" then
        if run.age >= run.span then
            if run.rest == "nextBeat" then
                run.beat = run.beat + 1
                startBeat(run, false)
            else
                if run.rest == "nextPhrase" then run.phrase = run.phrase + 1 end
                run.practice = run.phrase == 1
                startPhrase(run)
            end
        end
        return
    end

    local ready, closingGrace = true, false
    if run.moves then
        echoGeometry(run, replyLane(run))
        run.target.ready = occupied(run.x, run.y, run.target)
        if run.target.kind == "arm" and run.target.ready then
            run.armed, run.armedAt = true, run.age
            echoGeometry(run, replyLane(run))
            run.target.ready = occupied(run.x, run.y, run.target)
            run.sound = "incoming"
        end
        local steady = run.target.kind ~= "still" or abs(action.x or 0) + abs(action.y or 0) <= 0.20
        run.hold = run.target.ready and steady and run.hold + elapsed or 0
        run.target.charge = run.target.ready and (run.holdThreshold > 0 and clamp(run.hold / run.holdThreshold, 0, 1) or 1) or 0
        if hitHazard(run) then
            rewind(run, "THE RED PLATE CAUGHT YOU")
            return
        end
        ready = run.age <= run.closeAt and movementReady(run)
        if not run.target.ready or not steady or run.target.kind == "arm" then
            run.movementReadyAt = nil
        elseif ready and run.age >= run.openAt then
            run.movementReadyAt = run.age
        elseif run.movementReadyAt then
            closingGrace = run.age - run.movementReadyAt <= movementClosingGrace
        end
    end
    local lane = replyLane(run)
    if lane == 0 then
        if action.lane then rewind(run, "LET THE SILENT BEAT PASS")
        elseif run.age >= run.closeAt then
            run.lastLane = nil
            advanceBeat(run)
        end
        return
    end
    if run.age > run.closeAt and not closingGrace then
        rewind(run, "TIME TO LISTEN AGAIN")
        return
    end
    local motif = run.definition.motif
    if (motif == "organ" or motif == "knock") and not run.callAnnounced and run.age >= 0.36 then
        run.callAnnounced, run.sound = true, "lane-" .. (((lane + 1) % 4) + 1)
    end
    if run.age < run.openAt then
        if action.lane == lane and run.age >= run.answerAt then
            run.queuedAnswer, run.feedback = true, nil
        elseif action.lane and not run.queuedAnswer then
            run.feedback = "WAIT FOR THE MARK"
        end
        return
    end
    if ready and (run.feedback == "WAIT FOR THE MARK" or run.feedback == "SETTLE INSIDE THE BLUE MARK") then
        run.feedback = nil
    end
    if not run.markAnnounced and ready and run.phrases[run.phrase].style == "score" then
        run.markAnnounced, run.sound = true, "lane-" .. lane
    end
    if run.queuedAnswer or (action.lane == lane and (ready or closingGrace)) then
        run.queuedAnswer, run.lastLane = false, lane
        advanceBeat(run)
    elseif action.lane and not closingGrace then
        if ready then rewind(run, "WRONG MARK / WATCH IT AGAIN")
        elseif motif ~= "glass" or not run.target.ready or glassCanSing(run) then
            run.feedback = "SETTLE INSIDE THE BLUE MARK"
        end
    end
end

local function showNotes(cue, phrase, run)
    local notes = cue.notes
    local used = 0
    if run.phase == "reply" and phrase.style == "score" and not cue.restBeat and cue.motif ~= "chairs" then
        for ahead = 0, min(2, #phrase.lanes - run.beat) do
            local lane = replyLane(run, ahead)
            if lane > 0 and (ahead > 0 or not cue.callLane or cue.open) then
                used = used + 1
                local note = notes[used] or {}
                note.lane = lane
                note.progress = ahead == 0 and clamp(run.age / run.openAt, 0, 1) or (0.42 - ahead * 0.18)
                note.open = ahead == 0 and cue.open
                notes[used] = note
            end
        end
    end
    removeExtra(notes, used)
end

local rhythmModes = { wax = "LAMP / SILENCE", organ = "CALL / ANSWER", porcelain = "SKIP CRACKS",
    knock = "SECOND KNOCK", chairs = "MISSING CHAIR", eater = "ACCELERATE" }

local function setWaypoint(cue, run, x, y)
    local waypoint = run.guide or { r = 12 }
    waypoint.x, waypoint.y = x, y
    cue.waypoint, run.guide = waypoint, waypoint
end

local function guideThroughGate(cue, run, target)
    local horizontal = target.wallY ~= nil
    local wall = target.wallY or target.wallX
    if not wall then return end
    local across, along = horizontal and run.y or run.x, horizontal and run.x or run.y
    local opening = target.gapX or target.gapY
    local goal = horizontal and target.y or target.x
    local flank = across - wall
    local side = goal < wall and -1 or 1
    local signed = flank * side
    local throat = horizontal and 18 or 20
    if signed >= throat then return end
    local landing = wall + side * (throat + 4)
    if signed < -throat and abs(along - opening) > 17 then landing = across end
    if horizontal then setWaypoint(cue, run, opening, landing)
    else setWaypoint(cue, run, landing, opening) end
end

local function showMovement(cue, run)
    local target = run.target
    cue.target, cue.hazards, cue.marker = target, run.hazards, target.kind
    cue.open = cue.open and movementReady(run)
    cue.instruction = cue.open and "HOLD THE RING / FLIP THE MARK" or "STEER TO THE BLUE RING"
    if target.kind == "cross" then
        local flank = run.y - target.wallY
        local opposite = flank * (target.y - target.wallY) < 0
        if abs(run.x - target.gapX) > 22 and (opposite or abs(flank) < 18) then
            local side = (flank < 0 or (flank == 0 and target.y < target.wallY)) and -1 or 1
            local x = abs(flank) < 18 and run.x or target.gapX
            setWaypoint(cue, run, x, target.wallY + side * max(abs(flank), 22))
        end
        cue.detail = "Cross through the gap, then hold the ring."
    elseif target.kind == "door" then
        local flank = run.x - target.wallX
        local opposite = flank * (target.x - target.wallX) < 0
        if abs(run.y - target.gapY) > 22 and (opposite or abs(flank) < 20) then
            local side = (flank < 0 or (flank == 0 and target.x < target.wallX)) and -1 or 1
            local y = abs(flank) < 20 and run.y or target.gapY
            setWaypoint(cue, run, target.wallX + side * max(abs(flank), 24), y)
        end
        cue.detail = "Line up with the door before crossing."
    elseif target.kind == "hold" then
        if run.definition.motif == "winder" and abs(run.y - target.y) > 24 then
            setWaypoint(cue, run, run.x + clamp(target.x - run.x, -20, 20), target.y)
        end
        cue.detail = "Stay with the moving ring to wind it."
    elseif target.kind == "arm" then
        cue.instruction = run.definition.motif == "eel" and "WAKE THE LANTERN" or "THREAD THE FIRST EYE"
        cue.detail = "Touch the first blue mark. Save the switch for the next one."
    elseif target.kind == "carry" then
        cue.instruction = cue.open and "ANSWER / FLIP THE MARK" or "CARRY IT TO THE SECOND MARK"
        cue.detail = "Follow the light, then flip from inside."
    elseif target.kind == "still" then
        cue.instruction = cue.open and "FLIP WITH THE STICK CENTERED" or "PARK ON THE MARK"
        cue.detail = "Center the steering stick to settle the latch."
    elseif target.kind == "floor" or target.kind == "breathe" then
        if abs(run.y - target.y) > 18 then setWaypoint(cue, run, run.x, target.y) end
        cue.detail = target.kind == "floor" and "Follow the open floor while it breathes." or "Hold in the blue strip. Answer while it sings."
        if target.kind == "breathe" and not glassCanSing(run) then cue.instruction = "INHALE / KEEP STEERING" end
    else
        if abs(run.x - target.x) > 55 and abs(run.y - target.y) > 14 then
            setWaypoint(cue, run, run.x, target.y)
        end
        cue.detail = "Glide in the blue aisle. The red shutters bite."
    end
    if not cue.open and target.kind ~= "cross" and target.kind ~= "door" and (target.wallY or target.wallX) then
        guideThroughGate(cue, run, target)
        if cue.waypoint then cue.detail = "Line up with the door before crossing." end
    end
end

function encore.observe(run)
    local cue, current = run.cue, run.phrases[run.phrase]
    local motif = run.definition.motif
    cue.screen, cue.chapter, cue.bossIndex, cue.title = run.screen, run.chapter, run.bossIndex, run.definition.title
    cue.bossCount = encore.bossCount
    cue.teachingBell = current.teaching
    cue.motif, cue.elapsed, cue.phase, cue.practice = motif, run.elapsed, run.phase, run.practice
    cue.phrase, cue.phrases, cue.beat, cue.beats = run.phrase, #run.phrases, run.beat, #current.lanes
    cue.contacts, cue.maxContacts, cue.score = run.contacts, run.maxContacts, run.score
    cue.x, cue.y, cue.moves, cue.feedback = run.x, run.y, run.moves, run.feedback
    cue.lane, cue.open, cue.target, cue.hazards = nil, false, nil, nil
    cue.strikeLine = usesStrikeLine(run, current)
    cue.mode = current.style == "echo" and (current.reverse and "REVERSE" or "FORWARD")
        or (motif == "clock" and "FORWARD" or "RHYTHM")
    cue.mode = rhythmModes[motif] or cue.mode
    cue.duration = run.span
    cue.remaining = max(0, run.span - run.age)
    cue.progress = run.span > 0 and clamp(run.age / run.span, 0, 1) or 0
    cue.historyIndex, cue.waypoint, cue.marker, cue.restBeat, cue.callLane = nil, nil, nil, nil, nil

    local shown = 0
    if run.phase == "study" then
        if current.teaching or current.style ~= "score" then
            shown = demoIndex(current, run.age)
            cue.historyIndex = shown > 0 and shown or nil
            cue.lane = current.demo[shown]
            cue.instruction = current.reverse and "WATCH / ANSWER FROM THE END" or "WATCH / REMEMBER THE ORDER"
            if current.cracks then cue.instruction = "WATCH / SKIP CRACKED MARKS" end
            cue.detail = run.practice and run.definition.teach or "You can read back the marks during your turn."
            if current.teaching then
                cue.instruction = "LISTEN FIRST / KEEP SWITCHES STILL"
                cue.detail = run.definition.teach
            end
        else
            cue.lane = replyLane(run)
            cue.instruction = run.practice and "PRACTICE / NO HITS LOST" or "READ THE FIRST MARK"
            cue.detail = motif == "clock" and "This phrase moves forward. Flip each solid mark." or run.definition.teach
        end
    elseif run.phase == "reply" then
        local lane = replyLane(run)
        if current.style ~= "score" then
            -- The full replay stays on-screen. A late active marker rewards waiting and
            -- lets a first-time player recover a forgotten step without spending a hit.
            shown = #current.demo
            cue.historyIndex = current.reverse and #current.lanes + 1 - run.beat or run.beat
            if current.whole then cue.historyIndex = current.whole[run.beat] end
            if current.style == "crack" or run.age >= run.openAt + 0.32 or run.moves then cue.lane = lane end
            cue.instruction = current.reverse and "ANSWER / LAST TO FIRST" or "ANSWER / FIRST TO LAST"
            if current.cracks then cue.instruction = "ANSWER / SKIP CRACKED MARKS" end
        else
            cue.lane = lane
            cue.instruction = "PLAY ON THE STRIKE LINE"
        end
        cue.open = run.age >= run.openAt and run.age <= run.closeAt
        cue.detail = cue.open and "One switch. Either direction." or "Wait for the solid mark."
        if cue.strikeLine then cue.detail = "Play when the note's center reaches the line." end
        if lane == 0 then
            cue.lane, cue.open, cue.restBeat = nil, false, true
            cue.instruction, cue.detail = "HOLD STILL / LET THE SILENCE PASS", "This beat needs no switch."
        elseif motif == "organ" or motif == "knock" then
            cue.callLane = (lane + 1) % 4 + 1
            cue.instruction = cue.open and "ANSWER THE SOLID MARK" or (motif == "organ" and "LISTEN TO THE CALL" or "IGNORE THE FIRST KNOCK")
            if not cue.open then cue.lane = nil end
        elseif motif == "chairs" then
            cue.instruction, cue.detail = "FLIP THE MISSING CHAIR", "Three are occupied. Answer the empty square."
            if not cue.open then cue.lane = nil end
        end
        if run.moves then showMovement(cue, run) end
    elseif run.phase == "rest" then
        if run.rest ~= "rewind" then cue.lane = run.lastLane end
        cue.instruction = run.rest == "rewind" and "REWIND / SAME PHRASE" or "BREATHE"
        cue.detail = run.rest == "rewind" and "The same marks return. Watch the first one." or "The next cue has its own warning."
    else
        cue.instruction = run.screen == "cleared" and "PASSAGE OPEN" or "THE LIGHT WENT OUT"
        cue.detail = ""
    end
    if motif == "chairs" and run.phase == "reply" then
        local missing = replyLane(run)
        for lane = 1, 4 do
            if lane ~= missing then shown = shown + 1; cue.history[shown] = lane end
        end
    else
        for index = 1, shown do
            cue.history[index] = current.demo[index]
            cue.cracked[index] = current.cracks and current.cracks[index] == true or false
        end
    end
    removeExtra(cue.history, shown)
    removeExtra(cue.cracked, current.cracks and shown or 0)
    showNotes(cue, current, run)
    return cue
end

function encore.newTuning()
    return { nextLane = 1, startUp = true }
end

function encore.tune(tuning, switches, now, delay)
    if tuning.startUp then
        for lane = 1, #switches.labels do
            if not switches:isUp(lane) then return end
        end
        switches:prime()
        tuning.startUp = false
        return
    end
    local lane = switches:poll()
    if tuning.raise and switches:isUp(tuning.raise) then
        tuning.raise, tuning.nextLane = nil, tuning.nextLane + 1
        if tuning.nextLane > #switches.labels then tuning.readyAt = now + delay end
    end
    if lane and not tuning.raise and tuning.nextLane <= #switches.labels then
        if lane == tuning.nextLane then tuning.raise, tuning.tip = lane, nil
        else tuning.tip = "Follow the numbered switch order." end
    end
    return lane
end

function encore.tuningPrompt(tuning)
    if tuning.startUp then return "Start with all four switches fully up." end
    if tuning.raise then return "Raise that switch all the way up." end
    if tuning.readyAt then return "UNDERTONE LOCK OPEN" end
    return "Lower the highlighted switch to play."
end

return encore

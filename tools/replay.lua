local max, min = math.max, math.min
local abs, cos, sin, sqrt = math.abs, math.cos, math.sin, math.sqrt
local speed = 200
local directions = {}
for heading = 0, 15 do
    local angle = heading * math.pi / 8
    directions[#directions + 1] = { x = cos(angle), y = sin(angle) }
end

local function squared(x, y)
    return x * x + y * y
end

local function splitGoal(run, room)
    local target, guard = run.target, run.guard
    local x, y = room.guardSafeX, room.guardSafeY
    local approach = sqrt(squared(x - run.x, y - run.y)) / speed
    if not guard or guard.hotIn > approach + 0.10 then return x, y end

    -- Go around the outside of a closed flank instead of steering into the plate.
    local axisX = guard.axis == "x"
    local axial = (axisX and run.x - target.x or run.y - target.y) * guard.side
    local perpendicular = axisX and abs(run.y - guard.y) or abs(run.x - guard.x)
    local outside = perpendicular > (axisX and guard.h or guard.w) / 2 + 11
    local detour = axial > 0 or (outside and axial > -12)
    if detour and axisX then
        local above, below = guard.y - guard.h / 2 - 14, guard.y + guard.h / 2 + 14
        local lane = (below > 266 or (above >= 72 and abs(run.y - above) < abs(run.y - below))) and above or below
        return outside and x or run.x, lane
    elseif detour then
        local left, right = guard.x - guard.w / 2 - 14, guard.x + guard.w / 2 + 14
        local lane = (right > 457 or (left >= 23 and abs(run.x - left) < abs(run.x - right))) and left or right
        return lane, outside and y or run.y
    end
    return x, y
end

local function destination(run, roam)
    local room, target = run.room, run.target
    if not roam and room.routeX and (room.kind == "doors" or room.kind == "eclipse") then
        -- The lane stays dangerous after exposure starts. Follow it until the wall retracts.
        if room.kind == "doors" and room.exposed then
            return room.routeX, room.routeY + (target.y - room.routeY) * 0.35, 0.94
        end
        if room.kind == "eclipse" and room.gateX and room.guardMode == "split" and room.exposed then
            return room.guardSafeX, room.routeY, 0.94
        end
        return room.routeX, room.routeY, 0.94
    end
    if room.routeX and not room.exposed and (room.kind == "coats" or room.kind == "conductor" or room.kind == "tide"
        or room.kind == "seam") then
        return room.routeX, room.routeY, 0.93
    end
    if not roam and target and (room.exposed or room.exposureIn <= 0.76) then
        if room.guardMode == "split" then
            local x, y = splitGoal(run, room)
            return x, y, 0.93
        end
        local guard = run.guard
        local leavingForSweep = room.attackIn and guard and guard.hotIn < 0.25 and guard.endsIn > 0.23
            or not room.attackIn and room.time >= 3.13 and room.time < 4.10
        if room.guardMode == "sweep" and leavingForSweep then
            local safeX, safeY = room.guardSafeX, room.guardSafeY
            if room.guardAxis == "x" and abs(run.y - target.y) >= 12 then
                safeY = max(72, min(266, target.y + (run.y < target.y and -59 or 59)))
            elseif room.guardAxis == "y" and abs(run.x - target.x) >= 12 then
                safeX = max(23, min(457, target.x + (run.x < target.x and -61 or 61)))
            end
            return safeX, safeY, 0.94
        end
        return target.x, target.y, 0.90
    end
    if room.routeX then return room.routeX, room.routeY, 0.88 end
    if room.kind == "hall" then
        return 240 + room.direction * 104 * sin(room.time * 1.05), room.gap + 12 * cos(room.time), 0.76
    end
    if room.kind == "orbit" then
        local angle = room.time * room.direction * 1.43 + 1.1
        return room.x + 120 * cos(angle), room.y + 77 * sin(angle), 0.91
    end
    if room.kind == "stamps" then
        return room.x + 37 * sin(room.time * 1.8), 186 + 22 * cos(room.time * 2.1), 0.74
    end
    if room.kind == "ladders" then
        return room.gap + 20 * sin(room.time * 2.3), 216 - room.time * 13, 0.81
    end
    if room.kind == "doors" then
        return room.x + 18 * sin(room.time * 2.6), 211 - room.time * 10, 0.77
    end
    return room.gap + 18 * sin(room.time * 2.4), 216 - room.time * 16, 0.89
end

local function hazards(list, x, y, near)
    for _, item in ipairs(list) do
        local nearX, nearY = item.x, item.y
        if item.w then
            nearX = max(item.x - item.w / 2, min(item.x + item.w / 2, x))
            nearY = max(item.y - item.h / 2, min(item.y + item.h / 2, y))
        elseif item.x1 then
            nearX, nearY = max(item.x1, min(item.x2, x)), max(item.y1, min(item.y2, y))
        end
        if item.hotIn < 0.29 and abs(nearX - x) < 133 and abs(nearY - y) < 133 then
            near[#near + 1] = item
        end
    end
end

local function bounds(offset, velocity, half)
    if abs(velocity) < 0.001 then
        if abs(offset) <= half then return -math.huge, math.huge end
        return math.huge, -math.huge
    end
    local a, b = (-half - offset) / velocity, (half - offset) / velocity
    return min(a, b), max(a, b)
end

local function panelRisk(run, item, vx, vy, horizon)
    local x, y, halfWidth, halfHeight, radius
    if item.w then
        x, y, halfWidth, halfHeight, radius = item.x, item.y, item.w / 2, item.h / 2, 0
    else
        x, y = (item.x1 + item.x2) / 2, (item.y1 + item.y2) / 2
        halfWidth, halfHeight, radius = abs(item.x2 - item.x1) / 2, abs(item.y2 - item.y1) / 2, item.r
    end
    local margin = run.r + radius + 6
    local xBefore, xAfter = bounds(run.x - x, vx - item.vx, halfWidth + margin)
    local yBefore, yAfter = bounds(run.y - y, vy - item.vy, halfHeight + margin)
    local entered, exited = max(item.hotIn, xBefore, yBefore), min(horizon, xAfter, yAfter)
    if entered >= exited then return 0 end
    return 750 + (0.29 - entered) * 1000 + (exited - entered) * 1700
end

local function clearance(run, near, sx, sy, horizon)
    local vx, vy = sx * speed, sy * speed
    local total = 0
    for _, item in ipairs(near) do
        local threatHorizon = horizon
        if item == run.guard then
            threatHorizon = min(horizon, item.endsIn)
        elseif not run.room.exposed and run.room.kind ~= "doors" and run.room.kind ~= "eclipse" then
            threatHorizon = min(horizon, run.room.exposureIn)
        end
        if item.x1 or item.w then
            total = total + panelRisk(run, item, vx, vy, threatHorizon)
        else
            local dx, dy = run.x - item.x, run.y - item.y
            local rx, ry = vx - item.vx, vy - item.vy
            local length = max(1, squared(rx, ry))
            local closest = max(item.hotIn, min(threatHorizon, -(dx * rx + dy * ry) / length))
            local nearX, nearY = dx + closest * rx, dy + closest * ry
            local distance, margin = squared(nearX, nearY), squared(item.r + run.r + 6, 0)
            if item.hotIn <= threatHorizon and distance < margin then
                total = total + (margin - distance) * (6 + (0.29 - closest) * 15)
            end
        end
    end
    return total
end

local function railY(run, targetX, y)
    if not run.railGap then return y end
    local minX, maxX = 999, -999
    for _, item in ipairs(run.rails) do
        minX, maxX = min(minX, item.x1), max(maxX, item.x1)
    end
    local nearSweep = run.x > minX - 37 and run.x < maxX + 37
    local crossing = max(run.x, targetX) > minX and min(run.x, targetX) < maxX
    local compact = maxX - minX < 170
    if nearSweep and (compact or crossing or run.phase == "storm") then
        return max(run.railGap - run.railHalf + 21, min(run.railGap + run.railHalf - 21, y))
    end
    return y
end

local function drive(run, dt, roam)
    local x, y, power = destination(run, roam)
    if power <= 0 then return 0, 0 end
    y = railY(run, x, y)
    local dx, dy = x - run.x, y - run.y
    local distance = sqrt(squared(dx, dy))
    local directX, directY = 0, 0
    if distance > 0.02 then
        local thrust = min(power, distance / (max(dt, 0.01) * speed)) / distance
        directX, directY = dx * thrust, dy * thrust
    end
    local near = {}
    hazards(run.shards, run.x, run.y, near)
    hazards(run.diamonds, run.x, run.y, near)
    hazards(run.darts, run.x, run.y, near)
    hazards(run.rails, run.x, run.y, near)
    local guard = run.guard
    if guard and guard.hotIn < 0.29 then near[#near + 1] = guard end
    local lowX, highX = 23, 457
    local function rating(sx, sy, direct)
        local horizon = direct and max(0.045, min(0.29, distance / max(1, speed * sqrt(squared(sx, sy))))) or 0.29
        local ahead = max(4, min(24, distance))
        local rawX, rawY = run.x + sx * ahead, run.y + sy * ahead
        local aheadX, aheadY = max(lowX, min(highX, rawX)), max(72, min(266, rawY))
        local progress = sqrt(squared(x - aheadX, y - aheadY)) - distance
        local boundary = abs(rawX - aheadX) + abs(rawY - aheadY)
        local danger = clearance(run, near, sx, sy, horizon)
        return progress * 20 + boundary * 120 + danger, danger
    end
    local bestX, bestY = directX, directY
    local best, danger = rating(bestX, bestY, true)
    if best < -6 and danger < 30 then return bestX, bestY end
    local rest = rating(0, 0)
    if rest < best then best, bestX, bestY = rest, 0, 0 end
    for _, direction in ipairs(directions) do
        local sx, sy = direction.x * 0.92, direction.y * 0.92
        local cost = rating(sx, sy)
        if cost < best then best, bestX, bestY = cost, sx, sy end
    end
    return bestX, bestY
end

local function visibleGoal(run)
    local room, target, guard = run.room, run.target, run.guard
    if not target then return "result", run.x, run.y end
    if room.gateX and room.gateY then
        if room.gateVertical then return "window", room.gateX, target.y end
        return "window", target.x, room.gateY
    end
    if target.exposed then
        if guard and guard.mode == "split" then return "fixed", guard.safeX, guard.safeY end
        if guard and guard.mode == "sweep" then return "sweep", guard.safeX, guard.safeY end
        return "charge", target.x, target.y
    end
    if room.hookX then return "hook" .. room.hookPass, room.hookX, target.y end
    if room.guideX or room.guideY then return "guide", room.guideX or target.x, room.guideY or target.y end
    return "wait", run.x, run.y
end

local function readableDriver(reaction)
    -- Track on-screen positions ten times per second, with a delay for each new cue.
    -- This uses the same controller for every encounter and has no hazard lookahead.
    reaction = reaction or 0.36
    local roomID, cue, cueAge, sampleLeft, aimX, aimY, heldX, heldY
    return function(run, dt)
        sampleLeft = (sampleLeft or 0) - dt
        local visibleCue, x, y = visibleGoal(run)
        if roomID ~= run.room.id or cue ~= visibleCue then
            roomID, cue, cueAge = run.room.id, visibleCue, 0
        end
        cueAge = cueAge + dt
        if sampleLeft <= 0 then
            sampleLeft = 0.10
            if cueAge >= reaction or not aimX and run.room.kind == "practice" then aimX, aimY = x, y end
            heldX, heldY = 0, 0
            if aimX then
                local dx, dy = aimX - run.x, aimY - run.y
                local distance = sqrt(squared(dx, dy))
                if distance > 2 then
                    local thrust = min(0.90, distance / (sampleLeft * speed)) / distance
                    heldX, heldY = dx * thrust, dy * thrust
                end
            end
        end
        return heldX or 0, heldY or 0
    end
end

-- Offscreen recordings load either policy without running the test suite.
if ... == "route" then return drive end
if ... == "readable" then return readableDriver end

local fight = dofile("sd/SCRIPTS/BadReflex/fight.lua")
lcd = { RGB = function(color) return color end }
local story = dofile("sd/SCRIPTS/BadReflex/story.lua")
local dt = 0.02

local bossNames = {
    "Black Glass Heron", "The Night Clerk", "The Bell Beneath", "The Coat Collector", "The Drowned Conductor",
    "The Aquarium Moon", "The Parliament of Moths", "The Unmaker", "The False Sun",
}
local patterns = {
    { "stairs", "hall", "orbit" }, { "stamps", "ladders", "doors" }, { "bell" }, { "coats" }, { "conductor" },
    { "tide" }, { "moths" }, { "seam" }, { "eclipse" },
}
local families = {
    stairs = { diamonds = true }, hall = { rails = true }, orbit = { shards = true },
    stamps = { darts = true }, ladders = { rails = true }, doors = { darts = true },
    bell = { shards = true }, coats = { darts = true }, conductor = { rails = true },
    tide = { darts = true, shards = true }, moths = { shards = true }, seam = { rails = true }, eclipse = { darts = true },
}

local function checkSeparation(run)
    local count = 0
    for _, name in ipairs({ "diamonds", "rails", "shards", "darts" }) do
        local list = run[name]
        assert(#list == 0 or families[run.room.kind] and families[run.room.kind][name],
            "A collider from another pattern remained after the cut.")
        for _, item in ipairs(list) do
            assert(item.roomSerial == run.roomSerial, "An outgoing collider survived a room or phase change.")
            assert(not run.room.warning or not item.active, "The preview must be harmless.")
            count = count + 1
        end
    end
    assert(not run.room.exposed or count == 0 or
        (run.room.lingering and (run.room.kind == "doors" or run.room.kind == "eclipse")),
        "An exposed circle cannot inherit an unannounced obstacle.")
    if run.guard then
        assert(run.guard.roomSerial == run.roomSerial and (not run.guard.active or run.room.exposed),
            "Only the current circle's guard may threaten an exposure.")
    end
    return count
end

local function fullReplay(seed, encounter, clean)
    local timestep = 1 / 60
    local run = fight.new(seed, encounter)
    local seen, cycles = {}, {}
    local charges = { 0, 0, 0 }
    local previousRoom, peak = run.roomSerial, 0
    local title = bossNames[encounter]
    assert(run.encounter == encounter and run.boss.name == title and #run.sockets == 3)
    for _ = 1, math.ceil(110 / timestep) do
        local x, y = drive(run, timestep)
        fight.step(run, timestep, x, y, false)
        peak = max(peak, checkSeparation(run))
        local room = run.room
        seen[room.kind] = true
        cycles[room.kind] = max(room.cycle, cycles[room.kind] or 0)
        if previousRoom ~= run.roomSerial then
            assert(room.warning and #room.callout >= 10 and not run.hit and run.sound == "pattern",
                "Each room change needs a safe preview and audible announcement.")
            previousRoom = run.roomSerial
        end
        local health = 0
        for index, circle in ipairs(run.sockets) do
            assert(circle.charge >= charges[index] and circle.charge <= circle.maxCharge,
                "Circle charge must stay banked and bounded.")
            charges[index] = circle.charge
            health = health + circle.hp
        end
        assert(health == run.boss.hp, "Boss health and damage across the three circles must agree.")
        if run.screen ~= "playing" then break end
    end
    assert(run.screen == "cleared" and (not clean or run.perfect and run.contacts == 3 and run.score == 1600),
        string.format("%s seed %d did not clear as expected: %s", title, seed, tostring(run.reason)))
    for _, kind in ipairs(patterns[encounter]) do
        local minimum = kind == "stairs" and 1 or 2
        assert(seen[kind] and cycles[kind] >= minimum, "Replay missed the expected attack at " .. kind)
    end
    for _, circle in ipairs(run.sockets) do assert(circle.done and circle.hp == 0) end
    assert(run.target == nil and run.exit == nil and run.boss.hp == 0, "Three drained circles must finish the boss.")
    assert(peak >= 2 and peak <= 24, "Attack size must stay bounded.")
    assert(run.time >= 34 and run.time <= 110, "The campaign needs a bounded deliberate route.")
    return run
end

for _, base in ipairs({ 13131, 8119, 17171 }) do
    for encounter = 1, story.count do
        local level = story.chapterFor(encounter)
        local seed = story.seed(base, encounter)
        assert(story.seed(base, 3 * level - 2) == seed, "Each boss must use its level's seed.")
        if level > 1 then
            assert(story.seed(base, 3 * level - 3) ~= seed, "Each level needs a distinct seed.")
        end
        fullReplay(seed, encounter, base == 13131)
    end
end
print("All nine bosses cleared across three campaign seeds at 60 Hz. Seed 13131 cleared intact.")

local function readableReplay(base, encounter, reaction, compact)
    local run = fight.new(story.seed(base, encounter), encounter, compact)
    local steer = readableDriver(reaction)
    local step = 1 / 60
    local sweepWarned, sweepCrossed = false, false
    for _ = 1, 120 * 60 do
        local x, y = steer(run, step)
        fight.step(run, step, x, y, false)
        local guard = run.guard
        if run.socketIndex == 2 and guard and guard.mode == "sweep" then
            if guard.warning then sweepWarned = true end
            if guard.active then sweepCrossed = true end
        end
        if run.screen ~= "playing" then break end
    end
    assert(run.screen == "cleared" and run.contacts >= 1,
        string.format("Visible cues did not suffice for %s, seed %d, delay %.2fs: %s",
            run.boss.name, base, reaction, run.reason or run.screen))
    if compact then
        assert(sweepWarned and sweepCrossed, "The short fight must retain an announced sweep on its middle circle.")
        for _, circle in ipairs(run.sockets) do
            assert(circle.done and circle.hp == 0, "Short fights still require all three circles.")
        end
    end
    return run.time
end

for _, base in ipairs({ 13131, 8119, 17171 }) do
    for encounter = 1, story.count do
        readableReplay(base, encounter, 0.36)
        readableReplay(base, encounter, 0.50)
    end
end
print("Visible cues alone clear all nine fights on three seeds with 360 and 500 ms reaction delays.")

local fastest, slowest = math.huge, 0
for _, base in ipairs({ 13131, 8119, 17171 }) do
    for _, reaction in ipairs({ 0.36, 0.50, 0.60 }) do
        local total = 0
        for encounter = 1, story.count do
            total = total + readableReplay(base, encounter, reaction, true)
        end
        fastest, slowest = min(fastest, total), max(slowest, total)
        assert(total >= 208 and total <= 226, "The nine shortened fights must fit the five-minute chapter with its story.")
    end
end
print(string.format("Compact Chapter 1: 81 cue-only clears, %.1f–%.1f seconds of combat per chapter.", fastest, slowest))

local shadowSides = {}
for _, seed in ipairs({ 13131, 8119, 17171 }) do
    local sun = fight.new(story.seed(seed, 9), 9, true)
    local shadowRooms, liveRooms = {}, {}
    for _ = 1, 60 * 60 do
        if sun.screen ~= "playing" then break end
        local room = sun.room
        if room.shadowIn and room.gateX then
            local dx, dy = room.shadowDX, room.shadowDY
            assert(abs(dx) + abs(dy) == 1, "The shadow's cue must show one cardinal direction.")
            shadowSides[dx + 2 * dy] = true
            local axisOrigin = dx ~= 0 and room.gateX or room.gateY
            if room.shadowIn > 0 then
                shadowRooms[room.id] = max(room.shadowIn, shadowRooms[room.id] or 0)
                local source = dx > 0 and axisOrigin < 18 or dx < 0 and axisOrigin > 462
                    or dy > 0 and axisOrigin < 67 or dy < 0 and axisOrigin > 271
                assert(source and not sun.darts[1].active and not sun.darts[2].active,
                    "The preview must indicate the actual entry edge before the gate moves or deals damage.")
            elseif not liveRooms[room.id] then
                assert(shadowRooms[room.id] >= 1.45 and sun.darts[1].active and sun.darts[2].active,
                    "The active shadow must be preceded by a visible warning with time to react.")
                liveRooms[room.id] = true
            end
        end
        local x, y = drive(sun, dt)
        fight.step(sun, dt, x, y, false)
    end
    assert(sun.screen == "cleared" and #liveRooms == 3, "Every False Sun circle needs a telegraphed shadow pass.")
end
assert(shadowSides[-2] and shadowSides[-1] and shadowSides[1] and shadowSides[2],
    "The checked False Sun seeds must cover all four incoming directions.")

for encounter, kind in ipairs({ "hall", "ladders" }) do
    local runner = fight.new(story.seed(13131, encounter), encounter, true)
    local lower, upper = -math.huge, math.huge
    for _ = 1, 60 * 40 do
        local room = runner.room
        if room.kind == kind and room.active and #runner.rails > 0 then
            local horizontal = kind == "hall"
            local gap = horizontal and room.guideY or room.guideX
            local a, b = runner.rails[1], runner.rails[2]
            local first, second = horizontal and a.y2 or a.x2, horizontal and b.y1 or b.x1
            assert(abs(first - (gap - room.guideHalf)) < 0.01 and abs(second - (gap + room.guideHalf)) < 0.01,
                "The moving guide must match the line gaps.")
            lower, upper = max(lower, first), min(upper, second)
        elseif lower > -math.huge and room.exposed then
            break
        end
        local x, y = drive(runner, dt)
        fight.step(runner, dt, x, y, false)
    end
    assert(lower > upper, "No single aisle position should remain inside the guide for the whole attack.")
end
print("False Sunrise previews all four entry directions. Hall and Ladder guide openings move with the hazards.")

local rack = fight.new(story.seed(13131, 4), 4)
local firstHook, seenSecond, heldWrongGap = rack.room.hookX, false, false
for _ = 1, 270 do
    local room = rack.room
    local x = max(-1, min(1, (firstHook - rack.x) / (speed * dt)))
    if room.hookPass == 2 and not seenSecond then
        seenSecond = true
        assert(room.hookIn >= 0.90 and room.hookDirection == -1 and #rack.darts == 0,
            "Show the second opening with a clear field and time to move.")
    end
    assert(#rack.darts == 0 or #rack.darts == 2, "Two incompatible rack openings cannot cross.")
    if #rack.darts == 2 then
        local leftFace = rack.darts[1].x + rack.darts[1].w * 0.5
        local rightFace = rack.darts[2].x - rack.darts[2].w * 0.5
        assert(abs(leftFace - (room.hookX - room.hookHalf)) < 0.01
            and abs(rightFace - (room.hookX + room.hookHalf)) < 0.01,
            "The marked hook opening must match the damaging rack exactly.")
    end
    fight.step(rack, dt, x, 0, false)
    if rack.hit then
        assert(seenSecond and rack.reason == "The moving rack caught you.")
        heldWrongGap = true
        break
    end
end
assert(seenSecond and heldWrongGap, "The second rack must punish staying in the previous opening.")
print("Coat racks never overlap, both markers match their gaps, and staying in the old gap costs a hit.")

local function atDoors(seed)
    local run = fight.new(seed, 2)
    for _ = 1, 2300 do
        if run.room.kind == "doors" and run.room.time >= 2.67 and run.room.lingering then return run end
        local x, y = drive(run, dt)
        fight.step(run, dt, x, y, false)
    end
    error("Could not reach Circle 3 during the first live Door Check.")
end

local doorSeed = story.seed(13131, 2)
local center, slit = atDoors(doorSeed), atDoors(doorSeed)
assert(center.room.gateX and center.room.gateHalf and center.socketIndex == 3 and center.target.active)
center.x, center.y = center.target.x, center.target.y
local centerCharge, centerContacts = center.target.charge, center.contacts
fight.step(center, dt, 0, 0, false)
assert(center.hit and center.contacts == centerContacts - 1 and center.beam.blocked and center.target.charge == centerCharge,
    "Standing in the center must collide with the active doors and stop charging.")
local slitCharge, slitContacts = slit.target.charge, slit.contacts
local x, y = drive(slit, dt)
fight.step(slit, dt, x, y, false)
assert(slit.room.lingering and slit.beam.charging and slit.contacts == slitContacts and slit.target.charge > slitCharge,
    "The marked slit must let a player safely charge Circle 3 before the doors retract.")
print("Door Check blocks charging at Circle 3's center while the marked slit permits safe charging.")

local practice = fight.new(4, 1)
assert(practice.phase == "practice" and practice.target.active and checkSeparation(practice) == 0)
fight.step(practice, dt, 0, 0, false)
assert(practice.sound == "practice" and practice.target.hits == 0 and practice.beam.charging
    and practice.target.charge > 0, "The first frame should demonstrate charge before any damage.")
for _ = 1, 158 do
    fight.step(practice, dt, 0, 0, false)
    assert(practice.phase == "practice" and practice.contacts == 3 and checkSeparation(practice) == 0)
end
fight.step(practice, dt, 0, 0, false)
assert(practice.room.kind == "stairs" and practice.target.hits == 1 and practice.boss.hp == practice.boss.maxHP - 1
    and practice.target.charge > 1.65, "Practice must demonstrate one pulse and bank all accumulated charge.")
print("Safe practice shows charging and one beam pulse without moving or pressing confirm.")

local touch = fight.new(20261, 2)
for _ = 1, 180 do
    local x, y = drive(touch, dt)
    fight.step(touch, dt, x, y, false)
    if touch.target.charge >= 0.20 then break end
end
local first = touch.target
assert(touch.beam.charging and first.hits == 0 and first.charge >= 0.20, "Touch alone must not drain a circle.")
local side, axis = touch.room.guardSide, touch.room.guardAxis
local awayX, awayY = axis == "x" and -side or 0, axis == "y" and -side or 0
for _ = 1, 11 do fight.step(touch, dt, awayX, awayY, false) end
assert(not touch.beam.charging)
local banked = first.charge
for _ = 1, 12 do fight.step(touch, dt, 0, 0, false) end
assert(first.charge == banked and first.hits == 0, "Leaving the circle must preserve partial charge.")
for _ = 1, 60 do
    local x, y = drive(touch, dt)
    fight.step(touch, dt, x, y, false)
    if first.hits > 0 then break end
end
assert(first.hits == 1 and touch.boss.hp == touch.boss.maxHP - 1 and first.charge >= 1.19,
    "A full segment of accumulated charge must fire after returning.")
print("Leaving the ring banks partial charge and returning completes a held beam segment.")

local function approachSweep()
    local run = fight.new(20261, 2)
    for _ = 1, 650 do
        if run.room.cycle == 2 and run.room.time >= 2.70 and run.beam.charging then return run end
        local x, y = 0, 0
        if run.room.cycle > 1 then x, y = drive(run, dt) end
        fight.step(run, dt, x, y, false)
    end
    error("Could not reach a charging position before the sweep.")
end

local stay, retreat = approachSweep(), approachSweep()
local startingCharge, blocked, leftRing, returned = retreat.target.charge, false, false, false
for _ = 1, 160 do
    local before = stay.target.charge
    fight.step(stay, dt, 0, 0, false)
    if stay.beam.blocked then
        blocked = true
        assert(stay.target.charge == before, "A collision cannot be used to charge through the guard.")
    end
    local x, y = drive(retreat, dt)
    fight.step(retreat, dt, x, y, false)
    if not retreat.beam.charging then leftRing = true
    elseif leftRing then returned = true end
    assert(retreat.target.charge >= startingCharge, "Retreating from a sweep cannot erase banked charge.")
end
assert(blocked and stay.contacts == 2 and retreat.contacts == 3 and leftRing and returned,
    "The sweep must punish remaining in its path while allowing a timed retreat and return.")
print("Staying in a sweep costs a contact. Timing a retreat preserves contact and charge.")

local patient = fight.new(4, 2)
local snapshots, guardModes, guardSides, openings = {}, {}, {}, 0
local previousExposure = false
for _ = 1, 1500 do
    fight.step(patient, dt, 0, 0, false)
    local room = patient.room
    assert(patient.screen == "playing" and room.kind == "stamps" and patient.contacts == 3)
    guardModes[room.cycle], guardSides[room.cycle] = room.guardMode, room.guardSide
    if room.exposed and not previousExposure then openings = openings + 1 end
    previousExposure = room.exposed
    if room.time >= 0.90 and room.time < 1.02 and not snapshots[room.cycle] then
        local stamp = patient.darts[1]
        assert(stamp and stamp.active)
        snapshots[room.cycle] = stamp.x .. "," .. stamp.y
    end
end
assert(openings >= 4 and patient.target.hits == 0, "There can be no deadline for learning a room.")
assert(snapshots[1] == snapshots[2] and snapshots[2] == snapshots[3],
    "The Clerk must repeat the exact mark placement before switching rooms.")
assert(guardModes[1] == "split" and guardModes[2] == "sweep" and guardModes[3] == "split"
    and guardSides[1] == -guardSides[3], "Vulnerable beats alternate and mirror while their cues stay deterministic.")
print("The base attack repeats without a deadline while the telegraphed guard alternates and mirrors.")

local strikes = {}
while patient.screen == "playing" and patient.time < 55 do
    for _, stamp in ipairs(patient.darts) do
        if stamp.active then
            patient.x, patient.y = stamp.x, stamp.y
            break
        end
    end
    fight.step(patient, dt, 0, 0, false)
    if patient.hit then strikes[#strikes + 1] = patient.time end
end
assert(patient.screen == "dead" and #strikes == 3 and patient.reason and patient.deathGhost)
for index = 2, #strikes do
    assert(strikes[index] - strikes[index - 1] >= 0.90, "A repeated overlap must respect contact grace.")
end
local stopped = patient.time
fight.step(patient, dt, 0.4, 0.2, true)
assert(patient.time == stopped, "A defeated run must freeze.")
local retry = fight.new(patient.seed, patient.encounter)
assert(retry.encounter == 2 and retry.boss.maxHP == retry.boss.hp and retry.contacts == 3
    and retry.target.x == patient.target.x, "Same-seed retry must recreate the same layout with full health.")
print("Damage grace, freeze on loss, and same-token same-encounter retry passed.")

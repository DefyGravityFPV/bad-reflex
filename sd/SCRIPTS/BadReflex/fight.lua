local fight = {}

local left, right, top, bottom = 18, 462, 67, 271
local playerRadius, playerSpeed = 5, 200
local practiceLength, cycleLength = 3.2, 7.70
local studyHold, attackAt, exposeAt, closeAt = 0.65, 0.65, 2.60, 6.25
local rackSpeed, rackHeight, rackGapHalf = 200, 39, 34
local rackClearance = rackHeight * 0.5 + playerRadius
local rackTravel = (bottom - top + 2 * rackClearance) / rackSpeed
local secondRackAt = attackAt + rackTravel + 0.95
local rackExtra = secondRackAt + rackTravel + 0.08 - exposeAt
local healthPerCircle, chargePerHit, clockSlop = 4, 1.20, 0.00001
local compactCloseAt, compactChargePerHit = 9.70, 0.78
local abs, min, max = math.abs, math.min, math.max
local floor, sin, cos = math.floor, math.sin, math.cos

local rooms = {
    { kind = "stairs", name = "STAIRWELL", callout = "FOLLOW THE OPEN STEPS", cue = "volley", axis = "x" },
    { kind = "hall", name = "SPLIT HALL", callout = "SLIP THROUGH THE GAP", cue = "rail", axis = "y" },
    { kind = "orbit", name = "GLASS ORBIT", callout = "HOLD THE MARKED CENTER", cue = "wing", axis = "x" },
    { kind = "stamps", name = "OVERDUE STAMPS", callout = "WAIT BETWEEN THE STAMPS", cue = "dart", axis = "y" },
    { kind = "ladders", name = "LADDER LEDGER", callout = "FOLLOW THE OPEN RUNGS", cue = "rail", axis = "x" },
    { kind = "doors", name = "DOOR CHECK", callout = "FOLLOW THE MOVING SLIT", cue = "wing", axis = "y", linger = 3.00 },
    { kind = "practice", name = "FIRST CIRCLE", callout = "HOLD INSIDE THE CIRCLE TO CHARGE" },
    { kind = "bell", name = "BELL ECHO", callout = "WAIT AT THE CHIME", cue = "wing", axis = "x" },
    { kind = "coats", name = "COAT RACK", callout = "FOLLOW THE EMPTY HOOK", cue = "dart", axis = "x" },
    { kind = "conductor", name = "DEAD SIGNAL", callout = "WAIT BETWEEN THE RAILS", cue = "rail", axis = "y" },
    { kind = "tide", name = "GRAVITY TIDE", callout = "TAKE THE GAP IN THE TIDE", cue = "volley", axis = "y" },
    { kind = "moths", name = "MOTION CARRIED", callout = "FIND THE DARK WEDGE", cue = "wing", axis = "x" },
    { kind = "seam", name = "CITY SEAM", callout = "FOLLOW THE MOVING WINDOW", cue = "rail", axis = "y", studyExtra = 0.45 },
    { kind = "eclipse", name = "FALSE SUNRISE", callout = "MOVE WITH THE SHADOW", cue = "wing", axis = "x", linger = 2.91 },
}

local bosses = {
    { "Black Glass Heron", 82, { { 0, 224 }, { -99, 162 }, { 98, 186 } } },
    { "The Night Clerk", 94, { { -113, 202 }, { 109, 218 }, { 0, 137 } } },
    { "The Bell Beneath", 96, { { -115, 177 }, { 107, 173 }, { 0, 226 } } },
    { "The Coat Collector", 93, { { 101, 212 }, { -107, 137 }, { 0, 202 } } },
    { "The Drowned Conductor", 96, { { -120, 204 }, { 1, 126 }, { 111, 208 } } },
    { "The Aquarium Moon", 96, { { -97, 146 }, { 123, 193 }, { -27, 222 } } },
    { "The Parliament of Moths", 98, { { 114, 132 }, { -116, 201 }, { 0, 213 } } },
    { "The Unmaker", 91, { { -125, 160 }, { 126, 177 }, { 0, 226 } } },
    { "The False Sun", 97, { { 107, 212 }, { -103, 153 }, { 0, 202 } } },
}

local function clamp(value, low, high)
    return max(low, min(value, high))
end

local function squared(x, y)
    return x * x + y * y
end

local function ease(value)
    local t = clamp(value, 0, 1)
    return t * t * (3 - 2 * t)
end

local function advanceSeed(value)
    -- Park-Miller split product behaves identically on 32-bit EdgeTX and desktop Lua.
    local remainder = value % 44488
    local quotient = floor((value - remainder) / 44488 + 0.5)
    local nextValue = remainder * 48271 - quotient * 3399
    return nextValue > 0 and nextValue or nextValue + 2147483647
end

local function random(run, low, high)
    run.random = advanceSeed(run.random)
    return low + run.random % (high - low + 1)
end

local function point(x, y, radius)
    return { x = x, y = y, r = radius }
end

local function trim(list, used)
    for index = #list, used + 1, -1 do list[index] = nil end
end

local function clearHazards(run)
    trim(run.diamonds, 0)
    trim(run.rails, 0)
    trim(run.shards, 0)
    trim(run.darts, 0)
end

local function cue(run, sound, replace)
    if not run.hit and (replace or not run.sound) then run.sound = sound end
end

local function shapeAt(run, family, index, hotIn)
    local list, pool = run[family], run.pool[family]
    local item = pool[index] or {}
    pool[index], list[index] = item, item
    item.active, item.warning, item.hotIn = hotIn <= 0, hotIn > 0, hotIn
    item.roomSerial, item.mode = run.roomSerial, run.patternIndex
    return item
end

local function place(run, family, index, x, y, radius, angle, hotIn, vx, vy)
    local item = shapeAt(run, family, index, hotIn)
    item.x, item.y, item.r, item.angle = x, y, radius, angle
    item.vx, item.vy = vx, vy
    return item
end

local function rail(run, index, x1, y1, x2, y2, hotIn, vx, vy)
    local item = shapeAt(run, "rails", index, hotIn)
    item.x1, item.y1, item.x2, item.y2, item.r = x1, y1, x2, y2, 4
    item.vx, item.vy = vx, vy
end

local function box(run, index, x, y, width, height, hotIn, vx, vy, style)
    local item = place(run, "darts", index, x, y, max(width, height) / 2, 0, hotIn, vx, vy)
    item.w, item.h, item.style = width, height, style
end

local function gapInVertical(run, index, x, width, gap, half, hotIn, vx, vy, style)
    local low, high = gap - half, gap + half
    box(run, index, x, (top + low) * 0.5, width, low - top, hotIn, vx, vy * 0.5, style)
    box(run, index + 1, x, (high + bottom) * 0.5, width, bottom - high, hotIn, vx, vy * 0.5, style)
end

local function gapInHorizontal(run, index, y, height, gap, half, hotIn, vx, vy, style)
    local low, high = gap - half, gap + half
    box(run, index, (left + low) * 0.5, y, low - left, height, hotIn, vx * 0.5, vy, style)
    box(run, index + 1, (high + right) * 0.5, y, right - high, height, hotIn, vx * 0.5, vy, style)
end

local function stairs(run, room, t)
    local used, nearest = 0, 1000
    local speed, spacing = 87, 32
    room.guideX, room.guideHalf = room.x, room.gapHalf - 44
    for row = 0, 1 do
        local age = t - row * 1.27
        local y = top - 20 + speed * age
        if age >= 0 and y <= bottom + 10 then
            local gap = room.x + room.direction * (row * 2 - 1) * 44
            local distance = abs(run.y - y)
            if distance < nearest then room.gap, nearest = gap, distance end
            for side = -1, 1, 2 do
                for column = 0, 10 do
                    local x = gap + side * (room.gapHalf + 9 + spacing * column)
                    if x < left - 9 or x > right + 9 then break end
                    used = used + 1
                    place(run, "diamonds", used, x, y, 9, math.pi / 4, max(0, attackAt - t, 0.32 - age), 0, speed)
                end
            end
        end
    end
    run.gap, run.gapHalf = room.gap, room.gapHalf
    trim(run.diamonds, used)
end

local function hall(run, room, t)
    local used, speed = 0, 154
    local drift = room.direction * 48
    local gap, half = 174 + (room.x - 240) * 0.7 + drift * sin(t * 2.2), 36
    local vy = drift * 2.2 * cos(t * 2.2)
    room.guideY, room.guideHalf = gap, half
    run.railGap, run.railHalf = gap, half
    room.gap, room.gapHalf = gap, half
    for wall = 0, 1 do
        local age = t - wall * 0.54
        local direction = wall < 1 and room.direction or -room.direction
        local x = (direction > 0 and left - 13 or right + 13) + direction * speed * age
        if age >= 0 and x >= left - 4 and x <= right + 4 then
            local hotIn = max(0, attackAt - t, 0.38 - age)
            rail(run, used + 1, x, top, x, gap - half, hotIn, direction * speed, vy)
            rail(run, used + 2, x, gap + half, x, bottom, hotIn, direction * speed, vy)
            used = used + 2
        end
    end
    trim(run.rails, used)
end

local function orbit(run, room, t)
    local hotIn = max(0, attackAt - t)
    local radius = 74 + 10 * sin(t * 1.6)
    local radial = 16 * cos(t * 1.6)
    local spin = room.direction * 0.96
    room.radius = radius
    room.guideX, room.guideY, room.guideHalf, room.guideKind = room.x, room.y, 15, "point"
    for shard = 1, 6 do
        local angle = spin * t + shard * 0.93 + run.bias
        local hx, hy = cos(angle), sin(angle)
        local x, y = room.x + hx * radius, room.y + hy * radius * 0.70
        local vx = hx * radial - hy * radius * spin
        local vy = (hy * radial + hx * radius * spin) * 0.70
        place(run, "shards", shard, x, y, 10.5, angle, hotIn, vx, vy)
    end
end

local function stamps(run, room, t)
    local used = 0
    room.guideX, room.guideHalf = room.x, 26
    -- The Clerk repeats the same two clearly marked columns in every cycle.
    for pass = 0, 1 do
        local age = t - pass * 1.48
        if age >= 0 and age < 1.35 then
            local direction = pass < 1 and room.direction or -room.direction
            local hotIn = max(0, 0.76 - age)
            for row = 0, 2 do
                local x = room.x + direction * (104 - row * 17)
                local y = 115 + row * 61
                used = used + 1
                box(run, used, x, y, 71, 39, hotIn, 0, 0, "stamp")
            end
        end
    end
    trim(run.darts, used)
end

local function ladders(run, room, t)
    local used, speed = 0, 91
    local drift = room.direction * 63
    local gap, half = room.x + room.direction * 46 + drift * sin(t * 1.95), 47
    local vx = drift * 1.95 * cos(t * 1.95)
    room.guideX, room.guideHalf = gap, half
    room.gap, room.gapHalf = gap, half
    run.gap, run.gapHalf = gap, half
    for set = 0, 1 do
        local age = t - set * 1.05
        local direction = set < 1 and 1 or -1
        for rung = 0, 1 do
            local y = (direction > 0 and top - 18 or bottom + 18) + direction * (speed * age - 23 * rung)
            if age >= 0 and y >= top - 4 and y <= bottom + 4 then
                local hotIn = max(0, attackAt - t, 0.42 - age)
                rail(run, used + 1, left, y, gap - half, y, hotIn, vx, direction * speed)
                rail(run, used + 2, gap + half, y, right, y, hotIn, vx, direction * speed)
                used = used + 2
            end
        end
    end
    trim(run.rails, used)
end

local function doors(run, room, t)
    local target, side = run.target, room.guardSide
    local half, spread = 23, 1.42
    local move = ease((t - 1.08) / spread)
    local last = ease((t - 1.10) / spread)
    local y = target.y + side * (35 - 57 * move)
    local vy = side * 57 * (last - move) * 50
    local width = 62 + 158 * ease((t - 0.35) / 1.27) - 67 * ease((t - 2.77) / 0.23)
    local x = target.x - side * 135 * (1 - ease((t - 0.05) / 1.55))
    local vx = side * 6750 * (ease((t - 0.05) / 1.55) - ease((t - 0.07) / 1.55))
    gapInVertical(run, 1, x, width, y, half, max(0, 0.76 - t), vx, vy, "door")
    room.gateX, room.gateY, room.gateHalf, room.gateWidth = x, y, half, width
    room.routeX, room.routeY = target.x, y
end

local function bell(run, room, t)
    local target, used = run.target, 0
    local x = target.x + room.direction * (52 - room.variant * 12)
    local y = target.y - 23
    local gap = room.direction * (room.variant * 0.72 + 0.4)
    room.guideX, room.guideY, room.guideHalf, room.guideKind = x, y, 10, "point"
    room.routeX, room.routeY = x, y
    for echo = 0, 1 do
        local age = t - echo * 0.88
        if age >= 0 and age < 1.74 then
            local radius = 26 + 92 * age
            for i = 1, 8 do
                local a = gap + echo * 1.7 + i * 0.55 + math.pi * 0.20
                local cx, cy = cos(a), sin(a) * 0.72
                used = used + 1
                place(run, "shards", used, x + cx * radius, y + cy * radius,
                    12, a, max(0, attackAt - t, 0.29 - age), cx * 92, cy * 92)
            end
        end
    end
    trim(run.shards, used)
end

local function coats(run, room, t)
    local target = run.target
    local first = t < attackAt + rackTravel
    local startsAt, direction = first and attackAt or secondRackAt, first and 1 or -1
    local age = t - startsAt
    local gap = target.x + room.direction * direction * (36 + room.variant * 8)
    local entry = direction > 0 and top - rackClearance or bottom + rackClearance
    local y = entry + direction * rackSpeed * max(0, age)
    room.hookX, room.hookHalf, room.hookDirection = gap, rackGapHalf, direction
    room.hookIn, room.hookY, room.hookPass = max(0, startsAt - t), y, first and 1 or 2
    room.routeX, room.routeY = gap, target.y
    if age >= 0 and age < rackTravel then
        gapInHorizontal(run, 1, y, rackHeight, gap, rackGapHalf, 0, 0, direction * rackSpeed, "coat")
        trim(run.darts, 2)
    else
        trim(run.darts, 0)
    end
end

local function conductor(run, room, t)
    local target, used = run.target, 0
    room.routeY = 89 + floor((target.y - 89) / 39) * 39 + 19.5
    room.routeX = target.x
    room.guideY, room.guideHalf = room.routeY, 9
    for note = 0, 4 do
        local order = room.direction > 0 and note or 4 - note
        local age = t - order * 0.32 - (room.variant - 1) * 0.04
        if age >= 0 and age < 1.27 then
            local y = 89 + note * 39
            local gap = target.x + (note % 2 * 2 - 1) * room.direction * (34 + room.variant * 8)
            local hotIn = max(0, attackAt - t, 0.48 - age)
            rail(run, used + 1, left, y, gap - 27, y, hotIn, 0, 0)
            rail(run, used + 2, gap + 27, y, right, y, hotIn, 0, 0)
            used = used + 2
        end
    end
    trim(run.rails, used)
end

local function tide(run, room, t)
    local target, direction = run.target, room.direction
    local speed = 192 + room.variant * 7
    local x = (direction > 0 and left - 19 or right + 19) + direction * speed * (t - 0.27)
    local y = clamp(target.y + direction * (18 + room.variant * 4) * sin((t - 0.2) * 2.4), top + 37, bottom - 37)
    local dy = direction * (18 + room.variant * 4) * 2.4 * cos((t - 0.2) * 2.4)
    gapInVertical(run, 1, x, 31, y, 31, max(0, attackAt - t), direction * speed, dy, "tide")
    room.gateX, room.gateY, room.gateHalf, room.gateWidth = x, y, 31, 31
    room.gateDirection = direction
    room.routeX, room.routeY = target.x, y
    for bubble = 1, 3 do
        local age = t - bubble * 0.27
        local bx = (direction > 0 and right + 20 or left - 20) - direction * 124 * age
        local bank = target.y > (top + bottom) * 0.5 and 99 or 239
        local by = bank + (bubble - 2) * 9 + 13 * sin(age * 4)
        place(run, "shards", bubble, bx, by, 11, age * 1.8, max(0, attackAt - t, 0.43 - age),
            -direction * 124, 52 * cos(age * 4))
    end
end

local function moths(run, room, t)
    local target = run.target
    local age = max(0, t - 0.15)
    local sweep = room.direction * (0.40 + room.variant * 0.27 + age * 0.69)
    local fold = ease((age - 0.08) / 1.33) - ease((age - 1.38) / 1.25)
    local previous = ease((age - 0.10) / 1.33) - ease((age - 1.40) / 1.25)
    local radius, speed = 146 - 112 * fold, (previous - fold) * 5600
    local x, y = target.x, clamp(target.y, top + 52, bottom - 52)
    room.routeX, room.routeY = x + cos(sweep) * 53, y + sin(sweep) * 37
    room.guideX, room.guideY = room.routeX, room.routeY
    room.guideHalf, room.guideKind = 10, "wedge"
    for i = 1, 13 do
        local a = sweep + 0.6 + i * 0.37
        local cx, cy, spin = cos(a), sin(a), room.direction * 0.69
        place(run, "shards", i, x + cx * radius, y + cy * radius * 0.66, 10, a + 2.8,
            max(0, attackAt - t), cx * speed - cy * radius * spin, (cy * speed + cx * radius * spin) * 0.66)
    end
end

local function seam(run, room, t)
    local target = run.target
    local age, direction = t - 0.34, room.direction
    local x = clamp(target.x + direction * (72 - 62 * age), left + 56, right - 56)
    local y = clamp(target.y - direction * (45 - 45 * age), top + 48, bottom - 48)
    local vx = x == left + 56 or x == right - 56
    local vy = y == top + 48 or y == bottom - 48
    local half = 36 - room.variant * 2
    local hotIn = max(0, attackAt - t)
    rail(run, 1, x, top, x, y - half, hotIn, vx and 0 or -direction * 62, 0)
    rail(run, 2, x, y + half, x, bottom, hotIn, vx and 0 or -direction * 62, 0)
    rail(run, 3, left, y, x - half, y, hotIn, 0, vy and 0 or direction * 45)
    rail(run, 4, x + half, y, right, y, hotIn, 0, vy and 0 or direction * 45)
    room.routeX, room.routeY = x, y
    room.guideX, room.guideY, room.guideHalf, room.guideKind = x, y, half - playerRadius - 4, "seam"
end

local function eclipse(run, room, t)
    local target, direction = run.target, room.direction
    local age = t - 0.86
    local initial = 88 - room.variant * 8
    local mix = ease(age / 1.47)
    local last = ease((age - 0.02) / 1.47)
    local slew = (mix - last) * 50
    local flank = room.guardMode == "split" and -room.guardSide * 15 or 0
    local half, hotIn = 29, max(0, -age)
    room.shadowIn = hotIn
    if room.variant == 2 then
        local start = direction > 0 and right + 38 or left - 38
        local travel = target.x - start
        local gap = clamp(target.y + direction * 47 * (1 - mix), top + 37, bottom - 37)
        local x = start + travel * mix
        gapInVertical(run, 1, x, 75, gap, half, hotIn, travel * slew, -direction * 47 * slew, "sun")
        room.gateX, room.gateY, room.gateHalf, room.gateWidth = x, gap, half, 75
        room.shadowDX, room.shadowDY = -direction, 0
        room.routeX, room.routeY = target.x + flank, gap
    else
        local start = direction > 0 and top - 34 or bottom + 34
        local travel = target.y - start
        local gap = clamp(target.x + direction * initial * (1 - mix) + flank * mix,
            left + half + 6, right - half - 6)
        local y = start + travel * mix
        gapInHorizontal(run, 1, y, 67, gap, half, hotIn, (flank - direction * initial) * slew,
            travel * slew, "sun")
        room.gateX, room.gateY, room.gateHalf, room.gateWidth, room.gateVertical = gap, y, half, 67, true
        room.shadowDX, room.shadowDY = 0, direction
        room.routeX, room.routeY = gap, target.y
    end
end

local attacks = { stairs, hall, orbit, stamps, ladders, doors, nil, bell, coats, conductor, tide, moths, seam, eclipse }

local function updateGuard(run, t, cycle)
    local room, target = run.room, run.target
    local axis = rooms[run.patternIndex].axis
    local side = room.direction * (floor(cycle / 2) % 2 < 1 and 1 or -1)
    local firstSweep = run.compact and run.socketIndex == 2 and 1 or 0
    local split = (cycle + firstSweep) % 2 < 1
    local safeX, safeY = target.x, target.y
    if split then
        if axis == "x" then safeX = safeX - side * target.r * 0.64
        else safeY = safeY - side * target.r * 0.64 end
    elseif axis == "x" then
        safeY = safeY + (safeY > 169 and -1 or 1) * 59
    else
        safeX = safeX + (safeX > 240 and -1 or 1) * 61
    end
    room.guardMode, room.guardAxis, room.guardSide = split and "split" or "sweep", axis, side
    room.guardSafeX, room.guardSafeY = safeX, safeY
    local hotAt, endsAt = split and 3.92 or 4.00, split and run.closeAt or 5.25
    room.guardIn, room.guardEndsIn = max(0, hotAt - t), max(0, endsAt - t)
    if t < 1.85 or t >= endsAt then
        run.guard = nil
        return
    end

    local previous = run.guard
    local guard = run.guardShape
    local wasActive = previous and previous.active
    local x, y, vx, vy = target.x, target.y, 0, 0
    local w, h
    if split then
        w, h = axis == "x" and 42 or 106, axis == "x" and 102 or 38
        if axis == "x" then x = x + side * (w * 0.5 + 1)
        else y = y + side * (h * 0.5 + 1) end
    else
        w, h = axis == "x" and 20 or 94, axis == "x" and 90 or 20
        local slide = clamp((t - hotAt) / (endsAt - hotAt), 0, 1)
        local offset = side * 61 * (1 - slide * 2)
        local velocity = t >= hotAt and -side * 122 / (endsAt - hotAt) or 0
        if axis == "x" then x, vx = x + offset, velocity
        else y, vy = y + offset, velocity end
    end
    guard.x, guard.y, guard.w, guard.h, guard.vx, guard.vy = x, y, w, h, vx, vy
    guard.active, guard.warning, guard.hotIn, guard.endsIn = t >= hotAt, t < hotAt, room.guardIn, room.guardEndsIn
    guard.mode, guard.axis, guard.side = room.guardMode, axis, side
    guard.safeX, guard.safeY, guard.roomSerial = safeX, safeY, run.roomSerial
    run.guard = guard
    if not previous or (guard.active and not wasActive) then cue(run, "rail") end
end

local function startRoom(run, index)
    clearHazards(run)
    run.guard = nil
    run.phaseTime, run.patternTime = 0, 0
    run.patternIndex, run.roomSerial = index, run.roomSerial + 1
    local descriptor = rooms[index]
    local practice = descriptor.kind == "practice"
    local rackTime = descriptor.kind == "coats" and rackExtra or 0
    local warningHold = studyHold + (descriptor.studyExtra or 0)
    local direction = (run.random % 2 + run.roomSerial) % 2 < 1 and -1 or 1
    local shift = (run.random % 31 + run.roomSerial * 23) % 31 - 15
    run.patternName, run.phase = descriptor.name, practice and "practice" or "sockets"
    local extraCharge = run.compact and compactCloseAt - closeAt or 0
    run.phaseLimit = practice and practiceLength or cycleLength + warningHold + rackTime + extraCharge
    run.room = {
        id = run.roomSerial, kind = descriptor.kind, name = descriptor.name, callout = descriptor.callout,
        variant = run.socketIndex,
        time = 0, cycleTime = 0, cycle = 1, cycleLength = run.phaseLimit, x = 240 + shift, y = 169,
        direction = direction, gap = 240 + shift, gapHalf = 66,
        beat = practice and "practice" or "study", warning = not practice, active = false, exposed = practice,
        warningHold = warningHold,
        nextIn = practice and practiceLength or attackAt + warningHold,
        exposureIn = practice and 0 or exposeAt + warningHold + rackTime,
    }
    run.railGap, run.railHalf, run.gap, run.gapHalf, run.gapSpeed = nil, nil, run.room.gap, run.room.gapHalf, 0
    local target = run.target
    if target then target.active, target.exposed, target.open = practice, practice, practice end
    cue(run, practice and "practice" or "pattern", true)
    if not practice then updateGuard(run, 0, 0) end
end

local function cycleRoom(run)
    local room, age = run.room, run.phaseTime
    if run.phase == "practice" then
        room.time, room.cycleTime, run.patternTime = age, age, age
        room.nextIn = max(0, practiceLength - age)
        return
    end
    local rackTime = room.kind == "coats" and rackExtra or 0
    local index = floor((age + clockSlop) / room.cycleLength)
    local elapsed = max(0, age - index * room.cycleLength)
    local waveTime = elapsed - room.warningHold
    local t = max(0, waveTime)
    local chargeTime = waveTime - rackTime
    local before, previousCycle = room.beat, room.cycle
    local beat, untilTime
    if waveTime < attackAt then beat, untilTime = "study", room.warningHold + attackAt
    elseif chargeTime < exposeAt then beat, untilTime = "attack", room.warningHold + exposeAt + rackTime
    elseif chargeTime < run.closeAt then beat, untilTime = "exposed", room.warningHold + run.closeAt + rackTime
    else beat, untilTime = "reset", room.cycleLength end
    room.time, room.cycleTime, room.cycle, run.patternTime = t, elapsed, index + 1, t
    room.nextIn = untilTime - elapsed
    room.attackIn = max(0, attackAt - waveTime)
    room.exposureIn = chargeTime < exposeAt and exposeAt - chargeTime
        or (chargeTime >= run.closeAt and room.cycleLength + exposeAt - chargeTime or 0)
    room.beat, room.warning, room.active, room.exposed = beat, beat == "study", beat == "attack", beat == "exposed"
    local target = run.target
    target.active, target.exposed, target.open = room.exposed, room.exposed, room.exposed
    if beat ~= before or room.cycle ~= previousCycle then
        if room.exposed then
            cue(run, "socket-ready", true)
        elseif room.active then
            cue(run, rooms[run.patternIndex].cue)
        end
    end
    local linger = rooms[run.patternIndex].linger
    room.lingering = room.exposed and linger and chargeTime < linger or false
    updateGuard(run, chargeTime, index)
    if (room.exposed and not room.lingering) or beat == "reset" then
        clearHazards(run)
        room.gateX, room.gateY, room.routeX, room.routeY = nil, nil, nil, nil
        room.guideX, room.guideY, room.hookX = nil, nil, nil
    else
        attacks[run.patternIndex](run, room, t)
    end
    if room.hookX then room.hookIn = room.hookIn + max(0, -waveTime) end
    if room.shadowIn and room.gateX then room.shadowIn = room.shadowIn + max(0, -waveTime) end
end

local function lose(run, reason)
    if run.invulnerable > 0 or run.screen ~= "playing" then return end
    run.contacts, run.mistakes = run.contacts - 1, run.mistakes + 1
    run.hit, run.reason, run.sound = true, reason, "impact"
    run.invulnerable, run.recovery = 0.94, 0.75
    if run.contacts < 1 then
        run.screen = "dead"
        run.beam.active, run.beam.charging = false, false
        run.deathGhost = point(run.x, run.y, playerRadius)
    end
end

local function inDiamond(x, y, item)
    local dx, dy, radius = abs(x - item.x), abs(y - item.y), item.r
    if dx + dy <= radius then return true end
    if dx - dy > radius then return squared(dx - radius, dy) <= playerRadius * playerRadius end
    if dy - dx > radius then return squared(dx, dy - radius) <= playerRadius * playerRadius end
    local excess = dx + dy - radius
    return excess * excess <= 2 * playerRadius * playerRadius
end

local boxHit = {
    stamp = "The Clerk stamped your position.", door = "The doors closed across the circle.",
    coat = "The moving rack caught you.", tide = "The gravity tide caught you.",
    sun = "The shadow passed without you.",
}

local function hitWorld(run)
    if not run.room.active and not run.room.lingering then return false end
    local x, y = run.x, run.y
    for _, item in ipairs(run.diamonds) do
        if item.active and inDiamond(x, y, item) then
            lose(run, "A descending step hit you.")
            return true
        end
    end
    for _, item in ipairs(run.rails) do
        local dx = x - clamp(x, item.x1, item.x2)
        local dy = y - clamp(y, item.y1, item.y2)
        if item.active and squared(dx, dy) <= (playerRadius + item.r) ^ 2 then
            lose(run, "A closed passage clipped you.")
            return true
        end
    end
    for _, item in ipairs(run.shards) do
        if item.active and squared(x - item.x, y - item.y) <= (playerRadius + item.r) ^ 2 then
            lose(run, "A turning shard hit you.")
            return true
        end
    end
    for _, item in ipairs(run.darts) do
        local dx = max(0, abs(x - item.x) - item.w / 2)
        local dy = max(0, abs(y - item.y) - item.h / 2)
        if item.active and squared(dx, dy) <= playerRadius * playerRadius then
            lose(run, boxHit[item.style] or "The pattern caught you.")
            return true
        end
    end
    return false
end

local function guardContact(run)
    local guard = run.guard
    if not guard or not guard.active then return false end
    local dx = max(0, abs(run.x - guard.x) - guard.w * 0.5)
    local dy = max(0, abs(run.y - guard.y) - guard.h * 0.5)
    if squared(dx, dy) > playerRadius * playerRadius then return false end
    lose(run, guard.mode == "sweep" and "The sweep crossed the circle." or "The marked flank closed on you.")
    return true
end

local function roomFor(run)
    if run.encounter <= 2 then return run.socketIndex + (run.encounter - 1) * 3 end
    return run.encounter + 5
end

local function attackBoss(run, dt, blocked)
    local circle, beam = run.target, run.beam
    beam.x1, beam.y1, beam.x2, beam.y2 = run.x, run.y, run.boss.x, run.boss.y
    local inside = circle.active and squared(run.x - circle.x, run.y - circle.y) <= circle.r * circle.r
    beam.active, beam.charging, beam.blocked = inside and not blocked, inside and not blocked, inside and blocked
    if not beam.charging then return end
    local rate = run.phase == "practice" and 0.55 or 1
    circle.charge = min(circle.maxCharge, circle.charge + dt * rate)
    circle.progress = circle.charge / circle.maxCharge
    local completeHits = min(circle.maxHP, floor((circle.charge + clockSlop) / run.chargePerHit))
    if completeHits <= circle.hits then return end
    local damage = completeHits - circle.hits
    circle.hits, circle.hp = completeHits, circle.maxHP - completeHits
    run.boss.hp, run.bossFlash, beam.pulse = run.boss.hp - damage, 0.20, 0.20
    cue(run, "beam")
    if circle.hp > 0 then return end
    circle.charge, circle.progress = circle.maxCharge, 1
    circle.done, circle.active, circle.exposed, circle.open = true, false, false, false
    run.socketIndex, run.score = run.socketIndex + 1, run.score + 250
    run.target = run.sockets[run.socketIndex]
    beam.active, beam.charging = false, false
    if not run.target then
        clearHazards(run)
        run.guard = nil
        run.screen, run.perfect = "cleared", run.mistakes < 1
        run.score = run.score + 650 + (run.perfect and 200 or 0)
        cue(run, "clear", true)
    else
        run.reached = run.socketIndex >= #run.sockets
        startRoom(run, roomFor(run))
    end
end

local function stepPart(run, dt, x, y, magnitude)
    run.time, run.phaseTime = run.time + dt, run.phaseTime + dt
    run.invulnerable, run.recovery = max(0, run.invulnerable - dt), max(0, run.recovery - dt)
    run.bossFlash, run.beam.pulse = max(0, run.bossFlash - dt), max(0, run.beam.pulse - dt)
    if run.recovery <= 0 then run.reason = nil end
    local speed = playerSpeed * dt / max(magnitude, 1)
    run.x = clamp(run.x + x * speed, left + playerRadius, right - playerRadius)
    run.y = clamp(run.y + y * speed, top + playerRadius, bottom - playerRadius)

    if run.phase == "practice" and run.phaseTime + clockSlop >= practiceLength then
        startRoom(run, roomFor(run))
    end
    cycleRoom(run)
    local blocked = hitWorld(run)
    if run.screen == "playing" then
        blocked = guardContact(run) or blocked
        attackBoss(run, dt, blocked)
    end
end

function fight.new(seed, encounter, compact)
    local chosen = floor(tonumber(seed) or 1) % 2147483647
    if chosen < 1 then chosen = 1 end
    local index = encounter == "clerk" and 2 or clamp(floor(tonumber(encounter) or 1), 1, #bosses)
    local seeded = chosen
    for _ = 2, index do seeded = advanceSeed(seeded) end
    local boss = bosses[index]
    local run = {
        seed = chosen, random = seeded, encounter = index,
        compact = compact, closeAt = compact and compactCloseAt or closeAt,
        chargePerHit = compact and compactChargePerHit or chargePerHit,
        chapter = floor((index - 1) / 3) + 1, bossInChapter = (index - 1) % 3 + 1,
        time = 0, screen = "playing", r = playerRadius, contacts = 3, maxContacts = 3,
        score = 0, mistakes = 0, reached = false, perfect = false, invulnerable = 0, recovery = 0,
        roomSerial = 0, bossFlash = 0, beam = { active = false, charging = false, blocked = false, pulse = 0 },
        guardShape = {},
        shards = {}, diamonds = {}, darts = {}, rails = {}, pool = { shards = {}, diamonds = {}, darts = {}, rails = {} },
    }
    run.bias = random(run, 0, 628) / 100
    local shift = random(run, -13, 13)
    local mirror = random(run, 0, 1) > 0 and 1 or -1
    run.boss = point(240, boss[2], index == 1 and 26 or 27)
    run.boss.name, run.sockets = boss[1], {}
    for socketIndex, position in ipairs(boss[3]) do
        local circle = point(240 + position[1] * mirror + shift, position[2], 22)
        circle.hp, circle.maxHP, circle.hits, circle.progress = healthPerCircle, healthPerCircle, 0, 0
        circle.charge, circle.maxCharge = 0, healthPerCircle * run.chargePerHit
        circle.active, circle.exposed, circle.open, circle.done = false, false, false, false
        run.sockets[socketIndex] = circle
    end
    run.x, run.y = 240, 237
    if index == 1 then run.x, run.y = run.sockets[1].x, run.sockets[1].y end
    run.boss.hp, run.boss.maxHP = #run.sockets * healthPerCircle, #run.sockets * healthPerCircle
    run.socketIndex, run.target = 1, run.sockets[1]
    startRoom(run, index == 1 and 7 or roomFor(run))
    cycleRoom(run)
    run.announce = index == 1 and "practice" or "pattern"
    return run
end

function fight.step(run, dt, x, y, confirm)
    run.sound, run.hit = nil, false
    if run.screen ~= "playing" or dt <= 0 then return end
    run.sound, run.announce = run.announce, nil
    x, y = clamp(x or 0, -1, 1), clamp(y or 0, -1, 1)
    local magnitude = math.sqrt(squared(x, y))
    dt = min(dt, 0.095)
    local parts = math.ceil(dt / 0.025)
    for _ = 1, parts do
        stepPart(run, dt / parts, x, y, magnitude)
        if run.screen ~= "playing" then break end
    end
end

return fight

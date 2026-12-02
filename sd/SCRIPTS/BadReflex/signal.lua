local signal = {}

local toggle, twoPos, threePos = 1, 2, 3
local rockers = { "SA", "SB", "SC", "SD", "SE", "SF", "SG", "SH", "SI", "SJ", "SK", "SL" }
local counts = { pair = 2, four = 4 }
local stickLabels = { "LEFT", "UP", "DOWN", "RIGHT" }
local compact = { SA = 3, SB = 3, SC = 3, SD = 3, SE = 2, SF = 1 }
local full = { SA = 3, SB = 3, SC = 3, SD = 3, SE = 3, SF = 2, SG = 3, SH = 1 }
local stockKinds = {
    TX15 = compact, ["T15 Pro"] = compact, ["T15-H7"] = compact,
    ["TX16S MK3"] = full, GX15 = full,
    GX10 = { SA = 1, SB = 3, SC = 3, SD = 1, SE = 3, SF = 3, SG = 1, SH = 1 },
    PA01 = { SA = 2, SB = 3, SC = 3, SD = 1, SE = 1, SF = 1 },
}
local compactSides = { SA = "LEFT", SB = "LEFT", SE = "LEFT", SC = "RIGHT", SD = "RIGHT", SF = "RIGHT" }
local fullSides = { SA = "LEFT", SB = "LEFT", SE = "LEFT", SF = "LEFT", SC = "RIGHT", SD = "RIGHT", SG = "RIGHT", SH = "RIGHT" }
local knownSides = { TX15 = compactSides, ["TX16S MK3"] = fullSides, GX15 = fullSides }

local function detent(value, kind)
    if type(value) ~= "number" or value ~= value then return end
    if value >= 640 then return 1 end
    if value <= -640 then return -1 end
    if kind == threePos and math.abs(value) <= 256 then return 0 end
end

local function switchKind(id, canonical, name, profile, version)
    local early = version and version < 21205
    if early and not canonical then return end
    if getSourceName then
        local ok, label = pcall(getSourceName, id)
        if not ok or type(label) ~= "string" or label == "" then return end
    end
    local info
    if getSwitchInfo then
        local ok, found = pcall(getSwitchInfo, id)
        if ok and type(found) == "table" then info = found end
    end
    if info then
        if info.isCustomisableSwitch then return end
        local kind = info.type
        if kind == twoPos and profile.spring == name and (profile.twoPosition or early and profile.earlyTwoPosition) then
            return toggle
        end
        if kind == toggle or kind == twoPos or kind == threePos then return kind end
        return
    end
    -- Early firmware can fail to identify a canonical switch. Known factory
    -- types let the learner offer it, and pair learning still verifies all stops.
    if canonical and (early or not getSwitchInfo) then
        local stock = stockKinds[profile.name]
        if stock then return stock[name] end
    end
end

function signal.catalog(radio, version, read, profile)
    profile = profile or radio.detect()
    local choices, seen = {}, {}
    if not profile or not read then return choices end
    local sides = knownSides[profile.name]
    for _, name in ipairs(rockers) do
        local id, canonical = radio.source(name)
        if id and not seen[id] then
            local kind = switchKind(id, canonical, name, profile, version)
            local value = kind and read(id)
            if type(value) == "number" and value == value then
                choices[#choices + 1] = { name = name, id = id, kind = kind,
                    value = detent(value, kind), hand = sides and sides[name] }
                seen[id] = true
            end
        end
    end
    return choices
end

function signal.forHand(catalog, hand)
    local choices = {}
    for _, control in ipairs(catalog) do
        if not control.hand or control.hand == hand or not hand then choices[#choices + 1] = control end
    end
    return choices
end

function signal.spareAxes(physical, modeReported, steerX, steerY)
    if modeReported then
        if steerX == physical[1] and steerY == physical[2] or steerX == physical[2] and steerY == physical[1] then
            return physical[3], physical[4], "LEFT"
        end
        if steerX == physical[3] and steerY == physical[4] or steerX == physical[4] and steerY == physical[3] then
            return physical[1], physical[2], "RIGHT"
        end
        return
    end
    -- The firmware does not report the stick mode on older targets. Once X/Y
    -- describe one physical stick, the remaining horizontal/vertical pair is spare.
    local horizontal, vertical = steerX, steerY
    if steerX == 2 or steerX == 4 then horizontal, vertical = steerY, steerX end
    local x = horizontal == 1 and 3 or horizontal == 3 and 1
    local y = vertical == 2 and 4 or vertical == 4 and 2
    if x and y then return x, y end
end

local function magnitude(value)
    if type(value) == "number" and value == value then return math.abs(value) end
end

local function primeSwitch(track, read, mode)
    local position = detent(read(track.control.id), track.control.kind)
    if mode == "pair" then track.centered = position == 0
    else track.position = position end
end

local function switchEdge(track, read, mode)
    local kind = track.control.kind
    local value = read(track.control.id)
    if type(value) ~= "number" or value ~= value then
        track.position, track.centered = nil, false
        return
    end
    local position = detent(value, kind)
    if mode == "pair" then
        if position == 0 then track.centered = true
        elseif position then
            local centered = track.centered
            track.centered = false
            if centered then return position end
        end
        return
    end
    -- A long throw through a 3-position lever's center is one strike.
    if position and position ~= 0 then
        local previous = track.position
        track.position = position
        if previous ~= nil and previous ~= position and (kind ~= toggle or position == 1) then return position end
    end
end

local State = {}
State.__index = State

function State:prime(auxX, auxY)
    local x, y = magnitude(auxX), magnitude(auxY)
    self.readyX, self.readyY = x and x <= 0.26, y and y <= 0.26
    self.centeredX, self.centeredY, self.held = self.readyX, self.readyY, nil
    for _, track in ipairs(self.tracks) do primeSwitch(track, self.read, self.mode) end
end

function State:uses(source)
    if source then
        for _, track in ipairs(self.tracks) do
            if track.control.id == source then return true end
        end
    end
    return false
end

local function pollStick(state, auxX, auxY)
    local x, y = magnitude(auxX), magnitude(auxY)
    local centeredX, centeredY = x and x <= 0.26, y and y <= 0.26
    if centeredX or not x then state.readyX, state.centeredX = centeredX, centeredX end
    if centeredY or not y then state.readyY, state.centeredY = centeredY, centeredY end
    if state.held == "x" and x and not centeredX or state.held == "y" and y and not centeredY then return end
    state.held = nil

    -- A parked throttle cannot arm its axis or hide horizontal movement.
    -- A gesture still sends only one note, and evenly diagonal moves send none.
    local activeX = state.readyX and x >= 0.65 and x or 0
    local activeY = state.readyY and y >= 0.65 and y or 0
    local lane, axis
    if activeX > activeY + 0.11 then
        lane, axis = auxX < 0 and 1 or 4, "x"
    elseif activeY > activeX + 0.11 then
        lane, axis = auxY < 0 and 2 or 3, "y"
    end
    if lane then
        state.held, state.readyX, state.readyY = axis, centeredX, centeredY
        return lane
    end
end

function State:poll(auxX, auxY)
    if self.mode == "stick" then return pollStick(self, auxX, auxY) end
    local lane, conflict
    for index, track in ipairs(self.tracks) do
        local edge = switchEdge(track, self.read, self.mode)
        if edge then
            if lane then conflict = true end
            lane = self.mode == "four" and index or (index - 1) * 2 + (edge < 0 and 1 or 2)
        end
    end
    if not conflict then return lane end
end

function signal.new(config, catalog, read)
    local mode = config and config.mode or "stick"
    local state = setmetatable({ mode = mode, tracks = {}, labels = {}, read = read }, State)
    if mode == "stick" then
        state.labels = stickLabels
        return state
    end
    local count, names = counts[mode], config.names
    if not count or not catalog or not read or not names or #names ~= count then return nil, "Choose a signal layout." end
    local used = {}
    for index, name in ipairs(names) do
        local chosen
        for _, control in ipairs(catalog) do
            if control.name == name then
                chosen = control
                break
            end
        end
        if not chosen or used[name] or mode == "pair" and chosen.kind ~= threePos then
            return nil, "A saved switch is unavailable. Rebind the signals."
        end
        used[name] = true
        state.tracks[index] = { control = chosen }
        if mode == "pair" then
            state.labels[index * 2 - 1], state.labels[index * 2] = name .. " UP", name .. " DN"
        else state.labels[index] = name end
    end
    state:prime()
    return state
end

local Learner = {}
Learner.__index = Learner

function Learner:uses(source)
    if source then
        for _, track in ipairs(self.tracks) do
            local control = track.control
            if control.id == source and self.bound[control.name] then return true end
        end
    end
    return false
end

function Learner:poll()
    if #self.names >= self.count then return end
    local found, side, conflict
    for _, track in ipairs(self.tracks) do
        local edge = switchEdge(track, self.read, self.mode)
        local name = track.control.name
        if edge and not self.bound[name] and (not self.pendingName or name == self.pendingName) then
            if found then conflict = true end
            found, side = name, edge
        end
    end
    if not found or conflict then return end
    if self.mode == "pair" then
        if not self.pendingName then
            self.pendingName, self.pendingEnd = found, side
            return nil, "opposite"
        end
        if side == self.pendingEnd then return end
        self.pendingName, self.pendingEnd = nil, nil
    end
    self.names[#self.names + 1], self.bound[found] = found, true
    return found
end

function signal.learn(mode, catalog, read)
    local count = counts[mode]
    if not count or not catalog or not read then return nil, "Choose a switch layout." end
    local learner = setmetatable({ mode = mode, tracks = {}, names = {}, bound = {}, read = read, count = count }, Learner)
    for _, control in ipairs(catalog) do
        if mode == "four" or control.kind == threePos then
            local track = { control = control }
            primeSwitch(track, read, mode)
            learner.tracks[#learner.tracks + 1] = track
        end
    end
    if #learner.tracks < count then return nil, "Too few switches here. Try two levers or the free stick." end
    return learner
end

return signal

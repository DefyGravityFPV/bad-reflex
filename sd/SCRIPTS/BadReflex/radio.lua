local radio = {}

-- EdgeTX 2.12.3 fixes the color bitmap Lua APIs. Later floors cover the
-- applicable production boards and additional targets.
local profiles = {
    tx15 = { name = "TX15", spring = "SF" },
    tx16smk3 = { name = "TX16S MK3", spring = "SH", twoPosition = true },
    gx15 = { name = "GX15", patch = 4, spring = "SH" },
    gx10 = { name = "GX10", patch = 6, spring = "SH" },
    t15pro = { name = "T15 Pro", spring = "SF", earlyTwoPosition = true },
    t15h7 = { name = "T15-H7", patch = 5, spring = "SF" },
    t18h7 = { name = "T18-H7", patch = 5, spring = "SH" },
    t22 = { name = "T22", spring = "SH" },
    pa01 = { name = "PA01", spring = "SF" },
    st16 = { name = "ST16", spring = "SH" },
    c14 = { name = "Commando 14", keysOnly = true },
    v12 = { name = "V12", spring = "SD" },
    v15 = { name = "V15", patch = 5, spring = "SF" },
    h17 = { name = "H17", patch = 5, spring = "SH" }
}

local aliases = {
    tx15max = "tx15", tx16smk3max = "tx16smk3", gx15max = "gx15", gx10max = "gx10",
    commando14 = "c14"
}

-- Right X, right Y, left X, and left Y, each as an AIL/ELE/RUD/THR slot.
local modeAxes = { { 1, 4, 3, 2 }, { 1, 2, 3, 4 }, { 3, 4, 1, 2 }, { 3, 2, 1, 4 } }
local switchOrder = { "SH", "SF", "SG", "SE", "SD", "SA", "SB", "SC", "SI", "SJ", "SK", "SL" }
local signalOrder = { "SA", "SB", "SC", "SD", "SE", "SF", "SG", "SH", "SI", "SJ", "SK", "SL" }
-- EdgeTX 2.12.0–2.12.4 can return nil for a real switch. Only use known
-- factory assignments for that fallback, and only with a physical source ID.
local compactSignals, fullSignals = "SA SB SC SD SE", "SA SB SC SD SE SF SG"
local factorySignalSwitches = { TX15 = compactSignals, ["TX16S MK3"] = fullSignals, GX15 = fullSignals,
    GX10 = "SB SC SE SF", ["T15 Pro"] = compactSignals, ["T15-H7"] = compactSignals,
    ["T18-H7"] = fullSignals, T22 = "SA SB SC SD SE SF", ST16 = "SA SB SC SD SE SF",
    ["Commando 14"] = "SA SB SC SD SE SF", PA01 = "SA SB SC", V12 = "SA SB SC",
    V15 = compactSignals, H17 = "SA SB SC SD SE SF SI SJ" }

function radio.detect()
    local unknownVersion = "Cannot verify EdgeTX 2.12.3 or newer."
    if type(getVersion) ~= "function" then return nil, unknownVersion end
    local ok, version, reportedTarget, _, _, _, system = pcall(getVersion)
    if not ok or type(reportedTarget) ~= "string" or reportedTarget == "" then
        return nil, unknownVersion
    end
    local target = string.gsub(string.lower(reportedTarget), "%-simu$", "")
    target = string.gsub(string.gsub(target, "^edgetx%-", ""), "[%s_%-]", "")
    local profile = profiles[aliases[target] or target]
    if not profile then return nil, "This radio target is not supported." end
    local minimum = profile.patch or 3
    local requirement = "EdgeTX 2.12." .. minimum .. " or newer."
    local major, minor, patch = string.match(type(version) == "string" and version or "", "^(%d%d?)%.(%d%d?)%.(%d%d?)$")
    if not major or system ~= "EdgeTX" then return nil, "Cannot verify " .. requirement end
    local versionNumber = tonumber(major) * 10000 + tonumber(minor) * 100 + tonumber(patch)
    if versionNumber < 21200 + minimum then return nil, "Update to " .. requirement, version end
    return profile, nil, versionNumber, reportedTarget
end

function radio.sticks()
    if type(getStickMode) == "function" then
        local ok, mode = pcall(getStickMode)
        if ok and modeAxes[mode] then return modeAxes[mode], true end
    end
    -- EdgeTX 2.12 has no getStickMode. Input Setup can remap and save
    -- the two steering axes explicitly when Mode 2 is not the right fit.
    return modeAxes[2], false
end

function radio.source(name)
    local constant = _ENV["MIXSRC_" .. string.upper(name)]
    if type(constant) == "number" and constant > 0 then return constant, true end
    if type(getSourceIndex) == "function" then
        local ok, id = pcall(getSourceIndex, name)
        if ok and type(id) == "number" and id > 0 then return id end
    end
    if type(getFieldInfo) == "function" then
        local ok, info = pcall(getFieldInfo, name)
        if ok and type(info) == "table" and type(info.id) == "number" and info.id > 0 then return info.id end
    end
end

local function momentary(profile, name, version, read)
    local id, canonical = radio.source(name)
    if not id then return end
    if getSourceName then
        local ok, label = pcall(getSourceName, id)
        if not ok or type(label) ~= "string" or label == "" then return end
    end
    local value = read(id)
    if type(value) ~= "number" then return end
    local stock = name == profile.spring
    local early = version < 21205
    local info
    if getSwitchInfo and (canonical or not early) then
        local ok, found = pcall(getSwitchInfo, id)
        if ok and type(found) == "table" then info = found end
    end
    if info and info.isCustomisableSwitch then return end
    if not info then
        if stock and (not getSwitchInfo or (early and canonical)) then return id, value end
        return
    end
    if info.type == 1 or (stock and info.type == 2 and (profile.twoPosition or (early and profile.earlyTwoPosition))) then
        return id, value
    end
end

function radio.action(profile, version, read)
    if profile.keysOnly then return end
    if profile.spring then
        local id, value = momentary(profile, profile.spring, version, read)
        if id then return id, profile.spring, value end
    end
    for _, name in ipairs(switchOrder) do
        if name ~= profile.spring then
            local id, value = momentary(profile, name, version, read)
            if id then return id, name, value end
        end
    end
end

local function maintainedSwitch(id, canonical, name, profile, version)
    local early = version < 21205
    if early and not canonical then return false end
    if getSourceName then
        local ok, label = pcall(getSourceName, id)
        if not ok or type(label) ~= "string" or label == "" then return false end
    end
    if getSwitchInfo then
        local ok, info = pcall(getSwitchInfo, id)
        if ok and type(info) == "table" then
            return not info.isCustomisableSwitch and (info.type == 2 or info.type == 3)
        end
    end
    local factory = factorySignalSwitches[profile.name]
    return (early or not getSwitchInfo) and factory and string.find(factory, name, 1, true) ~= nil
end

local function readPosition(read, id)
    local value = read(id)
    if type(value) ~= "number" or value ~= value then return end
    if value <= -640 then return -1 end
    if value >= 640 then return 1 end
    return 0
end

local SignalBank = {}
SignalBank.__index = SignalBank

function SignalBank:prime()
    for lane, id in ipairs(self.ids) do self.armed[lane] = readPosition(self.read, id) == -1 end
end

function SignalBank:isUp(lane)
    return readPosition(self.read, self.ids[lane]) == -1
end

function SignalBank:poll()
    local note, conflict
    for lane, id in ipairs(self.ids) do
        local position = readPosition(self.read, id)
        if position == -1 then
            self.armed[lane] = true
        elseif position == 1 then
            if self.armed[lane] then
                conflict, note = note ~= nil, lane
            end
            self.armed[lane] = false
        elseif position == nil then
            self.armed[lane] = false
        end
    end
    if not conflict then return note end
end

function radio.signalBank(profile, version, read, actionSource)
    if not read then return end
    local bank = setmetatable({ ids = {}, labels = { downOnly = true }, armed = {}, read = read }, SignalBank)
    local seen = {}
    for _, name in ipairs(signalOrder) do
        local id, canonical = radio.source(name)
        if id and id ~= actionSource and not seen[id] and maintainedSwitch(id, canonical, name, profile, version)
            and readPosition(read, id) ~= nil then
            local lane = #bank.ids + 1
            bank.ids[lane], bank.labels[lane], seen[id] = id, name, true
            if lane == 4 then return bank end
        end
    end
end

return radio

assert(_VERSION == "Lua 5.3", "Use the Lua 5.3 host version.")
local base = assert(arg[1], "Set the private cabinet candidate directory.")
local digest = assert(arg[2], "Supply the verified source digest.")
local spec = assert(loadfile(base .. "/test/pilot.lua", "t"))()
assert(spec.api == 1 and spec.id == "bad-reflex" and spec.source_sha256 == digest,
    "Pilot and cabinet export do not match.")
assert(spec.sample_hz == 20 or spec.sample_hz == 30 or spec.sample_hz == 60, "Invalid pilot sample rate.")
local frameTime = 1 / 60
local stepsPerSample = 60 / spec.sample_hz
local sampleTime = 1 / spec.sample_hz

local function noop() end
local function measure(text) return #text * 6 end
local host = {
    fill = noop, line = noop, tri = noop, text = noop, measure = measure,
    bitmap = function() return false end, play = noop,
}

-- Match desktop staging, which prepends a restricted local _ENV to the producer source.
local file = assert(io.open(base .. "/arcade.lua", "rb"))
local source = file:read("*a")
file:close()
local prefix = "local _ENV = ..."
if string.sub(source, 1, #prefix) ~= prefix then source = prefix .. "\n" .. source end
local environment = {
    assert = assert, error = error, ipairs = ipairs, pairs = pairs, next = next,
    pcall = pcall, select = select, tonumber = tonumber, tostring = tostring, type = type,
    math = math, string = string, table = table, setmetatable = setmetatable,
}
local cabinet = assert(load(source, "@" .. base .. "/arcade.lua", "t"))(environment)
assert(cabinet.id == spec.id and cabinet.api == spec.api)

local function inRange(value, low, high)
    return type(value) == "number" and value >= low and value <= high
end

local function trySeed(seed)
    assert(seed >= 1 and seed <= 2147483647 and seed == math.floor(seed), "Invalid cabinet seed.")
    local run = cabinet.new(host, seed)
    local choose = spec.new(run, seed)
    local tick = 0
    while tick < spec.max_seconds * 60 do
        local input = choose(sampleTime)
        assert(type(input) == "table" and inRange(input.x, -1, 1) and inRange(input.y, -1, 1)
            and inRange(input.throttle, 0, 1) and type(input.action) == "boolean", "Pilot returned invalid controls.")
        local held = { x = input.x, y = input.y, throttle = input.throttle, action = false }
        for step = 1, stepsPerSample do
            tick = tick + 1
            local level, score, done = run:step(frameTime, step == 1 and input or held)
            if tick % 60 == 0 then run:draw() end
            if level >= 1 then
                print(string.format("%s v%s seed %d @ %d Hz: first encounter clear in %.3fs, %d points",
                    spec.id, cabinet.version, seed, spec.sample_hz, tick * frameTime, score))
                return
            end
            assert(not done, "Cabinet finished before clearing the first encounter for seed " .. seed)
        end
    end
    error("Timed out before the first clear for seed " .. seed)
end

if not arg[3] then trySeed(spec.seed) end
for i = 3, #arg do trySeed(assert(tonumber(arg[i]), "Invalid seed: " .. arg[i])) end

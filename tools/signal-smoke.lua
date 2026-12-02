local signal = dofile("sd/SCRIPTS/BadReflex/signal.lua")
local radio = dofile("sd/SCRIPTS/BadReflex/radio.lua")
local left, right, up, down = { -0.92, 0 }, { 0.92, 0 }, { 0, -0.92 }, { 0, 0.92 }

local function checkAxes(mode, x, y, expectedX, expectedY, hand)
    getStickMode = function() return mode end
    local physical, reported = radio.sticks()
    local a, b, c = signal.spareAxes(physical, reported, x, y)
    assert(a == expectedX and b == expectedY and c == hand)
end

checkAxes(1, 1, 4, 3, 2, "LEFT")
checkAxes(2, 1, 2, 3, 4, "LEFT")
checkAxes(3, 3, 4, 1, 2, "LEFT")
checkAxes(4, 3, 2, 1, 4, "LEFT")
checkAxes(2, 3, 4, 1, 2, "RIGHT")
checkAxes(2, 4, 3, 1, 2, "RIGHT")
checkAxes(2, 1, 4, nil, nil, nil)
getStickMode = nil
local physical, reported = radio.sticks()
local x, y, hand = signal.spareAxes(physical, reported, 3, 2)
assert(x == 1 and y == 4 and hand == nil)
x, y = signal.spareAxes(physical, reported, 2, 3)
assert(x == 1 and y == 4, "The firmware fallback still finds the other stick if steering axes are reversed.")
assert(not signal.spareAxes(physical, reported, 1, 3))

local stick = assert(signal.new({ mode = "stick" }))
assert(table.concat(stick.labels, " ") == "LEFT UP DOWN RIGHT")
stick:prime(table.unpack(left))
assert(not stick:poll(table.unpack(left)))
assert(not stick:poll(0.15, 0.10))
assert(not stick:poll(0.88, 0.84), "An ambiguous diagonal must give no switch event.")
for lane, values in ipairs({ left, up, down, right }) do
    assert(stick:poll(table.unpack(values)) == lane)
    assert(not stick:poll(table.unpack(values)), "Holding a direction must not repeat.")
    assert(not stick:poll(0, 0))
end

stick:prime(0, 1)
assert(stick.centeredX and not stick.centeredY)
assert(not stick:poll(0, 1), "The parked throttle must not send a note at launch.")
assert(stick:poll(-0.92, 1) == 1)
assert(not stick:poll(0.92, 1), "Center the active axis to release the previous gesture.")
assert(not stick:poll(0, 1))
assert(stick:poll(0.92, 1) == 4)
assert(not stick:poll(0, 0))
assert(stick.centeredY and stick:poll(0, -0.92) == 2)
assert(not stick:poll(0, 0))
assert(stick:poll(0, 0.92) == 3)
assert(not stick:poll(0, false) and not stick.centeredY, "A missing axis must give no phantom cue.")
assert(not stick:poll(0, 1), "An axis returning at an endpoint must be centered again.")

local ids = { SA = 21, SB = 22, SC = 23, SD = 24, SE = 25, SF = 26, SG = 27, SH = 28, SI = 29, SJ = 30 }
for name, id in pairs(ids) do _ENV["MIXSRC_" .. name] = id end
MIXSRC_SI = nil
getSourceIndex = function(name) return ids[name] end
getSourceName = function(id) return id == 30 and "" or "Switch" end
local values, kinds = {}, {}
local function read(id) return values[id] end
local function level(name, value) values[assert(ids[name])] = value end
local function setup(target, firmware, config)
    values, kinds = {}, {}
    getVersion = function() return firmware, target, 2, 12, 5, "EdgeTX" end
    getSwitchInfo = function(id)
        if id == ids.SI and firmware ~= "2.12.6" then
            error("Early metadata cannot inspect alias-only switches")
        end
        local kind = kinds[id]
        return kind and { type = kind, isCustomisableSwitch = id == ids.SI }
    end
    for name, kind in pairs(config) do
        kinds[ids[name]] = kind
        level(name, kind == 3 and 0 or -1024)
    end
    local profile, problem, version = radio.detect()
    assert(profile, problem)
    return signal.catalog(radio, version, read, profile)
end
local function options(list)
    local output = {}
    for _, control in ipairs(list) do output[#output + 1] = control.name .. control.kind end
    return table.concat(output, " ")
end

local tx = setup("tx15-max", "2.12.3", { SA = 3, SB = 3, SC = 3, SD = 3, SE = 2, SF = 1, SI = 3, SJ = 2 })
assert(options(tx) == "SA3 SB3 SC3 SD3 SE2 SF1")
assert(options(signal.forHand(tx, "LEFT")) == "SA3 SB3 SE2")
assert(options(signal.forHand(tx, "RIGHT")) == "SC3 SD3 SF1")
assert(not signal.learn("four", signal.forHand(tx, "LEFT"), read), "Three reachable levers cannot make a four-lever bank.")
local pair = assert(signal.learn("pair", signal.forHand(tx, "LEFT"), read))
level("SE", 1024)
assert(not pair:poll(), "A verified 2-pos switch cannot be learned as a two-lane lever.")
for _, name in ipairs({ "SA", "SB" }) do
    level(name, -1024)
    local bound, detail = pair:poll()
    assert(not bound and detail == "opposite" and pair.pendingName == name)
    assert(not pair:poll())
    level(name, 1024)
    assert(not pair:poll(), "Unseen center must not falsely verify the lever.")
    level(name, 0)
    assert(not pair:poll())
    level(name, -1024)
    assert(not pair:poll(), "The same outer stop does not prove three positions.")
    level(name, 0)
    assert(not pair:poll())
    level(name, 1024)
    assert(pair:poll() == name and not pair.pendingName)
end
assert(not pair:poll() and #pair.names == pair.count)

local state = assert(signal.new({ mode = "pair", names = pair.names }, tx, read))
assert(table.concat(state.labels, " / ") == "SA UP / SA DN / SB UP / SB DN")
assert(state:uses(ids.SA) and not state:uses(ids.SF) and not state:uses(nil))
assert(not state:poll())
level("SA", -1024)
assert(not state:poll())
local strikes = { { "SA", -1024, 1 }, { "SA", 1024, 2 }, { "SB", -1024, 3 }, { "SB", 1024, 4 } }
for _, test in ipairs(strikes) do
    level(test[1], 0)
    assert(not state:poll())
    level(test[1], test[2])
    assert(state:poll() == test[3])
    assert(not state:poll())
end
level("SA", 0)
assert(not state:poll())
level("SA", nil)
assert(not state:poll())
level("SA", -1024)
assert(not state:poll(), "A missing source must not reappear as a signal.")
assert(not signal.new({ mode = "pair", names = { "SA", "SA" } }, tx, read))
assert(not signal.new({ mode = "pair", names = { "SA", "SE" } }, tx, read))

local mk3 = setup("tx16smk3-max", "2.12.3", { SA = 3, SB = 3, SC = 3, SD = 3, SE = 3, SF = 2, SG = 3, SH = 2 })
assert(options(signal.forHand(mk3, "LEFT")) == "SA3 SB3 SE3 SF2")
assert(options(signal.forHand(mk3, "RIGHT")) == "SC3 SD3 SG3 SH1", "The stock spring's old 2POS flag is special.")
local gx15 = setup("gx15-max", "2.12.6", { SA = 3, SB = 3, SC = 3, SD = 3, SE = 3, SF = 2, SG = 3, SH = 1, SI = 3 })
assert(options(signal.forHand(gx15, "LEFT")) == "SA3 SB3 SE3 SF2")
assert(options(signal.forHand(gx15, "RIGHT")) == "SC3 SD3 SG3 SH1")
local physicalFour = signal.forHand(gx15, "RIGHT")
local fourLearn = assert(signal.learn("four", physicalFour, read))
for _, name in ipairs({ "SC", "SD", "SG", "SH" }) do
    level(name, 1024)
    assert(fourLearn:poll() == name)
    assert(not fourLearn:poll())
end
local four = assert(signal.new({ mode = "four", names = fourLearn.names }, physicalFour, read))
assert(table.concat(four.labels, " ") == "SC SD SG SH")
assert(fourLearn:uses(ids.SH) and not fourLearn:uses(ids.SA))
assert(four:uses(ids.SH) and not four:uses(ids.SF))
level("SC", 0)
assert(not four:poll(), "Passing center must not double-press a three-position lever.")
level("SC", -1024)
assert(four:poll() == 1)
level("SH", -1024)
assert(not four:poll(), "A spring release must not produce a cue.")
level("SH", 1024)
assert(four:poll() == 4 and not four:poll())
level("SD", -1024)
level("SG", -1024)
assert(not four:poll(), "Two simultaneous throws must not guess a lane.")
level("SD", 1024)
assert(four:poll() == 2)
level("SG", 1024)
four:prime()
assert(not four:poll())

local pa01 = setup("pa01", "2.12.3", { SA = 2, SB = 3, SC = 3, SD = 1, SE = 1, SF = 1 })
assert(options(pa01) == "SA2 SB3 SC3 SD1 SE1 SF1")
local maintained = assert(signal.new({ mode = "four", names = { "SA", "SB", "SD", "SF" } }, pa01, read))
level("SA", 1024)
assert(maintained:poll() == 1)
level("SA", -1024)
assert(maintained:poll() == 1)
print("Signal smoke passed: reported stick modes and safe fallback, parked throttle and stick rearming, verified two-lever learning, mixed four-switch banks, spring ownership, and resume priming.")

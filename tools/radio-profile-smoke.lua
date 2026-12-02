-- Exercise the standalone Tools entry with modeled hardware and isolated SD saves.
local events = { enter = 1, back = 2, next = 3, previous = 4, page = 5, longBack = 6, enterBreak = 7 }
local axisNames = { 'AIL', 'ELE', 'RUD', 'THR' }
local switchIds = { SF = 5, SH = 6, SD = 7, SE = 8 }
local directory = '/SCRIPTS/BadReflex/'
local function noDrawing() end

local function radio(options)
    local ticks = 100
    local raw = { 0, 0, 0, 0, -1024, -1024, -1024, -1024 }
    local saves = options.saves or {}
    local rf = options.rf or { { Type = 0 }, { Type = 0 } }
    local screen, state, launcher
    local messages, modules, actions = {}, {}, {}
    local access = { storage = 0, bitmap = 0, artProbe = 0, audio = 0, rf = 0 }
    local system = options.system
    if system == nil then system = 'EdgeTX' end
    local env = setmetatable({
        LCD_W = options.width, LCD_H = options.height,
        SMLSIZE = 1, MIDSIZE = 2, DBLSIZE = 4, BOLD = 8,
        EVT_VIRTUAL_ENTER = events.enter, EVT_ENTER_BREAK = events.enterBreak,
        EVT_VIRTUAL_EXIT = events.back, EVT_EXIT_LONG = events.longBack,
        EVT_VIRTUAL_NEXT = events.next, EVT_VIRTUAL_PREV = events.previous,
        EVT_VIRTUAL_NEXT_PAGE = events.page,
        lcd = {
            clear = noDrawing,
            RGB = function() return 0 end,
            sizeText = function(value) return #value * 7, 12 end,
            drawText = function(x, y, value)
                if options.width >= 320 then
                    assert(x >= 0 and x + #value * 7 <= options.width and y >= 0 and y + 12 <= options.height,
                        'Safety copy exceeds the target screen: ' .. value)
                end
                messages[#messages + 1] = value
            end,
            drawFilledRectangle = noDrawing, drawRectangle = noDrawing, drawLine = noDrawing,
            drawFilledTriangle = noDrawing, drawCircle = noDrawing, drawFilledCircle = noDrawing,
            drawBitmap = noDrawing,
        },
        Bitmap = {
            open = function()
                access.bitmap = access.bitmap + 1
                return true
            end,
            getSize = function() return 0, 0 end,
        },
        playTone = function() access.audio = access.audio + 1 end,
        playFile = function() access.audio = access.audio + 1 end,
        model = { getModule = function(slot)
            access.rf = access.rf + 1
            local module = rf[slot + 1]
            if type(module) == 'function' then return module() end
            return module
        end },
        getTime = function() return ticks end,
        getVersion = function()
            if options.versionError then error('Unavailable version metadata') end
            return options.version, options.target, nil, nil, nil, system or nil
        end,
        getSourceValue = function(id) return raw[id] end,
        io = {
            open = function(path, mode)
                if string.find(path, directory .. 'bands/', 1, true) == 1 then
                    access.artProbe = access.artProbe + 1
                    return
                end
                access.storage = access.storage + 1
                if mode == 'w' or saves[path] then return path end
            end,
            read = function(path, size) return string.sub(saves[path], 1, size) end,
            write = function(path, value) saves[path] = value end,
            close = function() end
        }
    }, { __index = _G })
    if options.noVersionApi then env.getVersion = false end
    if options.noRfApi then env.model = false end
    for id, name in ipairs(axisNames) do env['MIXSRC_' .. name] = id end
    for name, id in pairs(switchIds) do env['MIXSRC_' .. name] = id end
    if options.held then raw[switchIds[options.held]] = 1024 end
    if options.mode then env.getStickMode = function() return options.mode end end
    if options.switchTypes then
        env.getSwitchInfo = function(id)
            local metadata = options.switchTypes[id]
            if type(metadata) == 'number' then return { type = metadata } end
            return metadata
        end
    end
    env.loadScript = function(path)
        local name = assert(string.match(path, '/([^/]+)%.lua$'))
        modules[#modules + 1] = name
        if name == 'view' then
            return function()
                return { draw = function(current) screen, state = current.screen, current end }
            end
        elseif name == 'safety' then
            local loadSafety = assert(loadfile('sd' .. path, 't', env))
            return function(...)
                local safety = loadSafety(...)
                return { draw = function(reason)
                    screen, state = 'rf', { rfReason = reason }
                    safety.draw(reason)
                end }
            end
        elseif name == 'story' then
            return function()
                return {
                    new = function(_, _, now) return { time = now } end,
                    draw = function() screen = 'story' end,
                    step = function(scene, now) return now >= scene.time + 140 end,
                    seed = function(seed) return seed end,
                    chapterFor = function() return 1 end,
                    rangeFor = function() return 1, 2 end,
                    count = 9
                }
            end
        elseif name == 'fight' then
            return function()
                return {
                    new = function(seed, encounter) return { seed = seed, encounter = encounter, screen = 'playing' } end,
                    step = function(run, _, x, y, action)
                        if action then actions[#actions + 1] = { x, y } end
                        if run.lose then run.screen = 'dead' end
                    end
                }
            end
        end
        return assert(loadfile('sd' .. path, 't', env))
    end
    local result = { raw = raw, messages = messages, modules = modules, actions = actions,
        saves = saves, rf = rf, access = access }
    function result.boot()
        launcher = assert(loadfile('sd/SCRIPTS/TOOLS/Bad Reflex.lua', 't', env))()
        launcher.init()
    end
    function result.input(event, elapsed)
        ticks = ticks + (elapsed or 4)
        return launcher.run(event or 0)
    end
    function result.current(expected)
        assert(screen == expected, ('Expected %s on %s, got %s.'):format(expected, options.target, tostring(screen)))
        return state
    end
    result.boot()
    return result
end

local function draws(port, value)
    for _, message in ipairs(port.messages) do
        if message == value then return true end
    end
end

local function saysRfBlocked(port, reason)
    assert(port.current('rf').rfReason == reason)
    for _, copy in ipairs({ 'THE QUIET WARDEN', reason, 'I heard one of your lamps.',
        'Use an RF-off game model.', 'Model Setup', 'Internal RF: Off', 'External RF: Off', 'RTN - Exit' }) do
        assert(draws(port, copy), 'RF blocker omitted: ' .. copy)
    end
end

local function checkRefused(options, reason, detected)
    local refused = radio(options)
    assert(refused.input() == 0)
    assert(#refused.modules == 1 and refused.modules[1] == 'radio', options.target)
    assert(draws(refused, 'THE GATE IS SEALED') and draws(refused, reason), options.target)
    assert(draws(refused, detected and ('Detected EdgeTX ' .. detected) or 'Firmware could not be verified.'), options.target)
    assert(draws(refused, 'Update using EdgeTX Companion.') and draws(refused, 'RTN - Exit'), options.target)
    assert(refused.input(events.enter) == 0 and #refused.modules == 1, 'OK must not bypass the firmware screen.')
    assert(refused.input(events.enterBreak) == 0 and #refused.modules == 1)
    assert(refused.access.storage == 0 and refused.access.bitmap == 0 and refused.access.artProbe == 0 and refused.access.audio == 0
        and refused.access.rf == 0, 'Firmware refusal must precede storage, artwork, audio and RF access.')
    assert(refused.input(events.back) == 1)
end

-- Defaults below model the stock sources in the tagged EdgeTX profiles.
local profiles = {
    { 'tx15', 480, 320, 3, 'SF' }, { 'tx15-max-simu', 480, 320, 3, 'SF' },
    { 'tx16smk3', 800, 480, 3, 'SH', 2 }, { 'tx16smk3max', 800, 480, 3, 'SH', 2 },
    { 'gx15', 480, 320, 4, 'SH' }, { 'gx15-max', 480, 320, 4, 'SH' },
    { 'gx10', 320, 240, 6, 'SH' }, { 'gx10-max', 320, 240, 6, 'SH' },
    { 't15pro', 480, 320, 3, 'SF', 2 }, { 't15h7', 480, 320, 5, 'SF' },
    { 't18h7', 480, 272, 5, 'SH' }, { 't22', 480, 320, 3, 'SH' },
    { 'pa01', 320, 240, 3, 'SF' }, { 'st16', 480, 320, 3, 'SH' },
    { 'commando-14', 480, 272, 3 }, { 'v12', 320, 240, 3, 'SD' },
    { 'v15', 480, 272, 5, 'SF' }, { 'h17', 480, 272, 5, 'SH' }
}
for _, profile in ipairs(profiles) do
    local target, width, height, patch, spring, kind = table.unpack(profile)
    local metadata = { [switchIds.SF] = 3, [switchIds.SH] = 2, [switchIds.SD] = 3, [switchIds.SE] = 2 }
    if spring then metadata[switchIds[spring]] = kind or 1 end
    if target == 'commando-14' then metadata[switchIds.SF] = 1 end
    local options = { target = target, width = width, height = height, version = '2.12.' .. patch, switchTypes = metadata }
    local port = radio(options)
    port.input()
    local current = port.current('title')
    assert(current.confirmLabel == (spring and 'ENTER / ' .. spring or 'ENTER'), target)
    assert(current.steeringPadLabel == 'AIL / ELE' and current.leftPadLabel == 'RUD / THR', target)
    port.input(events.enter)
    port.current('story')
    port.input(nil, 160)
    port.current('playing')
    port.boot()
    port.input(events.next)
    port.input(events.enterBreak)
    port.current('controls')

    options.version = '2.12.' .. (patch - 1)
    checkRefused(options, 'Update to EdgeTX 2.12.' .. patch .. ' or newer.', options.version)
end

for _, version in ipairs({ '', '2.12', '2.12.6-rc1', '2.12.6garbage', '2.11.999', 21206 }) do
    checkRefused({ target = 'gx10', width = 320, height = 240, version = version },
        'Cannot verify EdgeTX 2.12.6 or newer.')
end
checkRefused({ target = 'gx10', width = 320, height = 240 }, 'Cannot verify EdgeTX 2.12.6 or newer.')
for _, system in ipairs({ false, 'OpenTX' }) do
    checkRefused({ target = 'gx15', width = 480, height = 320, version = '2.12.4', system = system },
        'Cannot verify EdgeTX 2.12.4 or newer.')
end
checkRefused({ target = 'tx15', width = 480, height = 320, versionError = true },
    'Cannot verify EdgeTX 2.12.3 or newer.')
checkRefused({ target = 'tx15', width = 480, height = 320, noVersionApi = true },
    'Cannot verify EdgeTX 2.12.3 or newer.')

local unknown = radio({ target = 'tx16smk2', width = 480, height = 320, version = '3.0.0' })
unknown.input()
assert(draws(unknown, 'This radio target is not supported.'))
local unexpectedDisplay = radio({ target = 'tx15', width = 128, height = 64, version = '3.0.0' })
unexpectedDisplay.input()
assert(draws(unexpectedDisplay, 'This display is not supported.'))
assert(unexpectedDisplay.input(events.back) == 1)

for mode = 1, 4 do
    local mappings = { { 1, 4, 3, 2 }, { 1, 2, 3, 4 }, { 3, 4, 1, 2 }, { 3, 2, 1, 4 } }
    local expected = mappings[mode]
    local port = radio({ target = 'gx15', width = 480, height = 320, version = '3.0.0', mode = mode })
    port.input(events.next)
    port.input(events.enter)
    local current = port.current('controls')
    assert(current.steeringPadLabel == 'RIGHT' and current.leftPadLabel == 'LEFT')
    assert(current.controlRows[4].value == axisNames[expected[1]] and current.controlRows[5].value == axisNames[expected[2]])
    port.raw[expected[1]], port.raw[expected[2]] = 256, 512
    port.raw[expected[3]], port.raw[expected[4]] = -384, -768
    port.input()
    assert(current.inputX > 0 and current.inputY < 0 and current.leftX < 0 and current.leftY > 0)
end

local options = { target = 'v15', width = 480, height = 272, version = '2.12.5',
    switchTypes = { [switchIds.SF] = 3, [switchIds.SD] = 1 }, held = 'SD' }
local port = radio(options)
port.input(events.next)
assert(port.current('title').confirmLabel == 'ENTER / SD')
port.input()
port.current('title')
port.raw[switchIds.SD] = 0
port.input()
port.raw[switchIds.SD] = 1024
port.input()
local current = port.current('controls')
port.input()
assert(current.controlRows[1].value == 'Normal', 'A held spring must not repeat.')
port.raw[switchIds.SD] = 0
port.input(events.next)
port.input(events.next)
port.input(events.next)
port.input(events.page)
port.input(events.next)
port.input(events.page)
assert(current.controlRows[4].value == 'RUD' and current.controlRows[5].value == 'THR')
assert(current.steeringPadLabel == 'RUD / THR' and current.leftPadLabel == 'AIL / ELE')
port.input(events.previous)
port.input(events.previous)
port.raw[3], port.raw[4] = 30, -65
port.input(events.enter)
port.input()
assert(current.inputX == 0 and current.inputY == 0 and current.controlsStatus == 'Center captured.')
port.boot()
port.input()
current = port.current('title')
assert(current.steeringPadLabel == 'RUD / THR')
assert(current.inputX == 0 and current.inputY == 0, 'Calibrated centers must survive reboot.')

port.input(events.enter)
port.current('story')
port.input(nil, 160)
current = port.current('playing')
local seed = current.run.seed
port.raw[switchIds.SD] = 1024
port.input()
port.input()
assert(#port.actions == 1)
port.raw[switchIds.SD] = nil
port.input()
port.raw[switchIds.SD] = 1024
port.input()
assert(#port.actions == 1, 'A missing then high switch must not trigger an action.')
port.raw[switchIds.SD] = -1024
port.input()
port.raw[switchIds.SD] = 1024
port.input()
assert(#port.actions == 2)
port.input(events.back)
port.current('paused')
port.input(events.enterBreak)
port.current('playing')
for _ = 1, 18 do port.input() end
current.run.lose = true
port.input()
port.current('dead')
port.input(events.enter)
assert(port.current('playing').run.seed == seed)
port.rf[2].Type = 1
port.input(nil, 26)
saysRfBlocked(port, 'External RF is on.')
assert(port.input(events.longBack) == 1)

local on, off = { Type = 1 }, { Type = 0 }
local unreadable = 'RF state could not be verified.'
for _, trial in ipairs({
    { rf = { on, off }, reason = 'Internal RF is on.' },
    { rf = { off, on }, reason = 'External RF is on.' },
    { rf = { off }, reason = unreadable },
    { rf = { {}, off }, reason = unreadable },
    { rf = { off, { Type = '0' } }, reason = unreadable },
    { rf = { off, function() error('Unreadable RF') end }, reason = unreadable },
    { noRfApi = true, reason = unreadable },
}) do
    trial.target, trial.width, trial.height, trial.version = 'gx10', 320, 240, '2.12.6'
    local refused = radio(trial)
    assert(refused.input(events.enter) == 0 and refused.input(events.enterBreak) == 0)
    saysRfBlocked(refused, trial.reason)
    for _, module in ipairs(refused.modules) do
        assert(module ~= 'fight' and module ~= 'view' and module ~= 'story'
            and module ~= 'saved-progress' and module ~= 'save-auth', 'RF refusal must preempt save inspection and play loading.')
    end
    assert(refused.access.storage == 0 and refused.access.audio == 0)
    assert(refused.input(events.back) == 1)
end

local paused = radio({ target = 'tx15', width = 480, height = 320, version = '2.12.3' })
paused.input(events.enter)
paused.input(nil, 160)
paused.input(events.back)
paused.current('paused')
paused.rf[1] = {}
assert(paused.input(events.enter, 1) == 0)
saysRfBlocked(paused, unreadable)
assert(#paused.actions == 0 and paused.input(events.back) == 1, 'An unreadable module must prevent resume.')

print('Radio profile smoke passed: 14 targets plus aliases, exact firmware floors, version refusal and RTN, four stick modes, saved controls, RF and switch/key edges.')

do
    local env = setmetatable({}, { __index = _G })
    local names = { 'SA', 'SB', 'SC', 'SD', 'SE', 'SF', 'SG', 'SH', 'SI', 'SJ', 'SK', 'SL' }
    local values, info = {}, {}
    for index, name in ipairs(names) do
        env['MIXSRC_' .. name], values[index] = index, -1024
    end
    local reader = assert(loadfile('sd/SCRIPTS/BadReflex/radio.lua', 't', env))()
    local function getValue(id) return values[id] end
    local function bank(target, version, action)
        env.getVersion = function() return version, target, nil, nil, nil, 'EdgeTX' end
        local profile, _, firmware = reader.detect()
        return reader.signalBank(assert(profile), firmware, getValue, action)
    end
    local function labels(layout) return layout and table.concat(layout.labels, ' ') end
    assert(labels(bank('tx15', '2.12.3', 6)) == 'SA SB SC SD')
    assert(labels(bank('tx16smk3', '2.12.3', 8)) == 'SA SB SC SD')
    assert(labels(bank('gx15', '2.12.4', 8)) == 'SA SB SC SD')
    assert(labels(bank('t15pro', '2.12.3', 6)) == 'SA SB SC SD')
    assert(labels(bank('t15h7', '2.12.5', 6)) == 'SA SB SC SD')
    assert(labels(bank('t18h7', '2.12.5', 8)) == 'SA SB SC SD')
    assert(labels(bank('t22', '2.12.3', 8)) == 'SA SB SC SD')
    assert(labels(bank('st16', '2.12.3', 8)) == 'SA SB SC SD')
    assert(labels(bank('c14', '2.12.3')) == 'SA SB SC SD')
    assert(labels(bank('v15', '2.12.5', 6)) == 'SA SB SC SD')
    assert(labels(bank('h17', '2.12.5', 8)) == 'SA SB SC SD')
    assert(not bank('v12', '2.12.3', 4) and not bank('pa01', '2.12.3', 6))
    env.getSwitchInfo = function(id) return { type = info[id] or 0 } end
    info = { 1, 3, 3, 1, 3, 3, 1, 1 }
    local gx10 = assert(bank('gx10', '2.12.6', 8))
    assert(labels(gx10) == 'SB SC SE SF')
    gx10:prime()
    values[2] = 0 / 0
    assert(not gx10:poll())
    values[2] = 1024
    assert(not gx10:poll(), 'Unreadable positions must disarm the note.')
    values[2] = -1024
    assert(gx10:isUp(1) and not gx10:poll())
    values[2], values[3] = 1024, 1024
    assert(not gx10:poll() and not gx10:poll(), 'Simultaneous throws cannot guess the current note.')
    print('Physical signal profiles passed: factory fallback, GX10 alternate bank, fewer than four switches, unreadable inputs, and simultaneous throws.')
end

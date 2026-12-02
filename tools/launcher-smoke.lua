-- Use the stock Lua source API and truncated SD reads without opening a radio.
local expectedTelegraph = arg[1]
local saves, raw = {}, { 0, 0, 0, -1024, -1024 }
local tones, volume, ticks, screen, latest = 0, nil, 100, nil, nil
local openFile, callouts, sceneCues = io.open, {}, {}
local effectsPlayed, fileRequests, omitModernAudio = {}, {}, false
local storyCard, storyCards, decoded, warmed = nil, {}, {}, {}
local fightArt, viewText = {}, {}
local radioLanguage, masks, localeReads = "EN", 0, 0
local encoreCue, encoreOpeningAt, encoreRun, encoreSeed
local omitBands = false
local internal, external = 0, 0
local artPath = '/SCRIPTS/BadReflex/'
local titlePath = artPath .. 'title.bmp'
local wardenPath = artPath .. 'quiet-warden.bmp'
local bitmapOpens, zeroSizeBitmaps, bitmapDraws = {}, {}, {}
local availableMemory = 1024 * 1024
local radioTarget = 'tx15'
local encoreFallback = false
local wardenDrawn, wardenFallback
local saveProblem, saveResetArmed, saveResetFailed
local voicePractice = '/SCRIPTS/BadReflex/voice-practice.wav'
local legacyPractice = '/SCRIPTS/BadReflex/call-practice.wav'
local patternEffect = '/SCRIPTS/BadReflex/effect-pattern.wav'
local chargeEffect = '/SCRIPTS/BadReflex/effect-charge.wav'
local function installed(path)
    local file = openFile('sd' .. path, 'rb')
    if not file then return false end
    file:close()
    return true
end
local function bandPath(panel, top)
    return artPath .. 'bands/' .. panel .. '_' .. top .. '.bmp'
end
local function assertArtwork(panel, lastTop, x, y)
    if not omitBands and installed(bandPath(panel, 0)) then
        local previous
        for top = 0, lastTop or 200, 20 do
            local path = bandPath(panel, top)
            local painted = assert(decoded[path], 'Missing artwork stripe: ' .. panel .. ' / ' .. top)
            local position = assert(bitmapDraws[path], 'Undrawn artwork stripe: ' .. panel .. ' / ' .. top)
            assert(position[1] == (x or 0) and position[2] == (y or 0) + top, 'Misplaced artwork stripe: ' .. path)
            assert(not previous or painted > previous, 'Only one stripe should decode on a frame.')
            previous = painted
        end
    else
        assert(decoded[artPath .. panel .. '.bmp'], 'Missing full story art: ' .. panel)
    end
end
local practiceClipPath = installed(voicePractice) and voicePractice or installed(legacyPractice) and legacyPractice
local hasPatternEffect, hasChargeEffect = installed(patternEffect), installed(chargeEffect)
Bitmap = { getSize = function(image) return image.width, image.height end, open = function(path)
    bitmapOpens[path] = (bitmapOpens[path] or 0) + 1
    if zeroSizeBitmaps[path] then return { path = path, width = 0, height = 0 } end
    local image = assert(openFile('sd' .. path, 'rb'))
    local header = assert(image:read(26))
    assert(string.sub(header, 1, 2) == 'BM')
    local width, height = string.unpack('<i4i4', header, 19)
    image:close()
    decoded[path] = ticks
    return { path = path, width = width, height = height }
end }
LCD_W, LCD_H = 480, 320
SMLSIZE, MIDSIZE, DBLSIZE, BOLD, SOLID = 1, 2, 4, 8, 0
EVT_VIRTUAL_ENTER, EVT_VIRTUAL_EXIT, EVT_VIRTUAL_NEXT, EVT_VIRTUAL_PREV = 1, 2, 3, 4
MIXSRC_AIL, MIXSRC_ELE, MIXSRC_RUD, MIXSRC_THR, MIXSRC_SF = 1, 2, 3, 4, 5
MIXSRC_SA, MIXSRC_SB, MIXSRC_SC, MIXSRC_SD = 10, 11, 12, 13
local function sizeText(value, style)
    style = style or 0
    if style & DBLSIZE ~= 0 then return #value * 18, 30 end
    if style & MIDSIZE ~= 0 then return #value * 11, 21 end
    if style & SMLSIZE ~= 0 then return #value * 6, 12 end
    return #value * 8, 15
end
lcd = setmetatable({
    RGB = function(r, g, b) return (g and r * 65536 + g * 256 + b or r) << 8 end,
    drawText = function(x, y, value, style)
        assert(not string.find(value, '[\r\n]'), 'A text draw requested a wrapped line.')
        local width, height = sizeText(value, style)
        viewText[value] = x + width
        if style & (DBLSIZE | MIDSIZE) ~= 0 then
            assert(x >= 0 and x + width <= LCD_W and y >= 0 and y + height <= LCD_H,
                'Display type overflows the frame: ' .. value)
        end
    end,
    drawBitmap = function(image, x, y)
        assert(image.width > 0 and image.height > 0, 'EdgeTX returned a zero-size bitmap: ' .. image.path)
        bitmapDraws[image.path] = { x, y }
        if screen == 'playing' then fightArt[#fightArt + 1] = { image.path, x, y } end
        if screen == 'rf' and image.path == wardenPath then
            assert(image.width == 128 and image.height == 160 and x == 26 and y == 83)
            wardenDrawn = true
        end
    end,
    drawBitmapPattern = function(mask, x, y)
        local w, h = string.unpack("<I2I2", mask)
        assert(#mask == 4 + w * h and x >= 0 and y >= 0 and x + w <= LCD_W and y + h <= LCD_H)
        masks = masks + 1
    end,
    drawFilledTriangle = function()
        if screen == 'rf' then wardenFallback = true end
    end,
    drawCircle = function(x, y, radius)
        if screen == 'encore' and x == 240 and y == 109 and radius == 20 then encoreFallback = true end
    end,
    sizeText = sizeText
}, { __index = function() return function() end end })
model = { getModule = function(slot)
    return { Type = slot == 0 and internal or external }
end }
getTime = function() return ticks end
local function memoryTelemetry() return availableMemory end
getAvailableMemory = memoryTelemetry
getVersion = function() return '3.0.0', radioTarget, 3, 0, 0, 'EdgeTX' end
getGeneralSettings = function() return { language = radioLanguage, voice = 'en' } end
getStickMode = function() return 2 end
getSourceValue = function(id)
    if raw[id] == nil and id >= MIXSRC_SA and id <= MIXSRC_SD then return -1024 end
    return raw[id]
end
playTone = function(_, _, _, _, _, level) tones, volume = tones + 1, level end
playFile = function(path, level)
    local clip = assert(openFile('sd' .. path, 'rb'))
    assert(clip:read(4) == 'RIFF')
    clip:close()
    local scene = string.match(path, '/(scene%-%a+)%.wav$')
    fileRequests[#fileRequests + 1] = path
    if path == '/SCRIPTS/BadReflex/encore-bellmouth.wav' then encoreOpeningAt = ticks end
    if string.match(path, '/effect%-%a+%.wav$') then
        assert(level == 3)
        effectsPlayed[#effectsPlayed + 1] = { path = path, level = level }
    else
        assert(level == 3)
        if scene then sceneCues[#sceneCues + 1] = scene
        else callouts[#callouts + 1] = path end
    end
end
io = {
    open = function(path, mode)
        if mode == 'w' or saves[path] then return path end
        if string.find(path, '/locales/', 1, true) then
            localeReads = localeReads + 1
            return openFile('sd' .. path, 'rb')
        end
        if string.find(path, '/bands/', 1, true) then
            if not omitBands and installed(path) then return path end
            return
        end
        local family = string.match(path, '/(%a+)%-%a+%.wav$')
        local modern = family == 'voice' or family == 'effect'
        if (family == 'call' or modern and not omitModernAudio or string.find(path, '/encore-', 1, true))
            and installed(path) then return path end
    end,
    read = function(path, limit)
        if type(path) == 'userdata' then return path:read(limit) end
        return string.sub(saves[path], 1, limit)
    end,
    write = function(path, value) saves[path] = value end,
    close = function(path) if type(path) == 'userdata' then path:close() end end
}
loadScript = function(path, mode, ...)
    assert(mode == 'tx')
    local loaded = assert(loadfile('sd' .. path, 't', ...))
    if string.match(path, '/view%.lua$') then
        return function(...)
            local v = loaded(...)
            return {
                draw = function(ui, now)
                    screen, latest = ui.screen, ui
                    fightArt, viewText = {}, {}
                    v.draw(ui, now)
                end,
                releaseArt = v.releaseArt,
                preloadFightArt = function(encounter)
                    warmed[encounter] = ticks
                    if v.preloadFightArt then return v.preloadFightArt(encounter) end
                end
            }
        end
    end
    if string.match(path, '/encore%-mode%.lua$') then
        return function(...)
            local mode = loaded(...)
            local draw = mode.draw
            mode.draw = function(now)
                screen, viewText = 'encore', {}
                draw(now)
            end
            return mode
        end
    end
    if string.match(path, '/encore%.lua$') then
        return function(...)
            local engine = loaded(...)
            local new = engine.new
            engine.new = function(chapter, boss, seed)
                encoreSeed = seed
                encoreRun = new(chapter, boss, seed)
                return encoreRun
            end
            return engine
        end
    end
    if string.match(path, '/safety%.lua$') then
        return function(...)
            local safety = loaded(...)
            local draw, drawSave = safety.draw, safety.drawSave
            safety.draw = function(reason)
                screen, viewText = 'rf', {}
                wardenDrawn, wardenFallback = false, false
                draw(reason)
            end
            safety.drawSave = function(progress, armed, failed, confirmLabel)
                screen, viewText, latest = 'save-block', {}, nil
                saveProblem, saveResetArmed, saveResetFailed = progress, armed, failed
                drawSave(progress, armed, failed, confirmLabel)
            end
            return safety
        end
    end
    if string.match(path, '/encore%-view%.lua$') then
        return function(...)
            local stage = loaded(...)
            local draw = stage.drawBattle
            stage.drawBattle = function(cue, ...)
                encoreCue = cue
                draw(cue, ...)
            end
            return stage
        end
    end
    if string.match(path, 'story%.lua$') then
        return function(...)
            local story = loaded(...)
            local draw = story.draw
            story.draw = function(scene, now)
                screen = 'story'
                if storyCard ~= scene.index then
                    storyCards[#storyCards + 1] = { scene.index, ticks }
                    storyCard = scene.index
                end
                draw(scene, now)
            end
            return story
        end
    end
    return loaded
end

-- EdgeTX omits method lookup on strings even when the string library is present.
debug.setmetatable('', nil)

local function boot()
    local launcher = assert(loadfile('sd/SCRIPTS/TOOLS/Bad Reflex.lua'))()
    launcher.init()
    return launcher
end
local game = boot()
local function input(event, elapsed)
    ticks = ticks + (elapsed or 4)
    return game.run(event or 0)
end
local function frames(count)
    for _ = 1, count do assert(input() == 0) end
end
local function assertRfBlock(reason)
    assert(screen == 'rf')
    for _, copy in ipairs({ 'THE QUIET WARDEN', reason, 'I heard one of your lamps.',
        'Use an RF-off game model.', 'Model Setup', 'Internal RF: Off', 'External RF: Off', 'RTN - Exit' }) do
        assert(viewText[copy], 'RF blocker omitted: ' .. copy)
    end
end
local function assertSaveBlock(reason, canReset)
    assert(screen == 'save-block' and saveProblem.status == 'blocked')
    if reason then assert(saveProblem.reason == reason, 'Unexpected save block reason: ' .. tostring(saveProblem.reason)) end
    if canReset ~= nil then assert(saveProblem.canReset == canReset) end
    assert(viewText['Progress could not be verified.'] and viewText["I can't read this seal."])
    assert(viewText['RTN - Exit'] and not viewText['Start Chapter 1'], 'Progress refusal must keep the RF-safe exit available.')
end
local function copySaves(original)
    local copy = {}
    for name, bytes in pairs(original) do copy[name] = bytes end
    return copy
end
local storyFrames = 150
local introFrames = 125

input()
assert(screen == 'title' and tones == 0)
if installed(bandPath('title', 0)) then frames(11) end
assertArtwork('title', 180)
assert(not viewText['BAD REFLEX'], 'The packaged title raster should draw without fallback text.')
assert(viewText['Start Chapter 1'] and viewText['Input Setup'] and viewText['Credits']
    and viewText['Chapters 2 + 3'] and viewText['Exit to EdgeTX'])
input(EVT_VIRTUAL_PREV)
assert(latest.titleIndex == 5 and input(EVT_VIRTUAL_ENTER) == 1)
game = boot()
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_NEXT)
assert(latest.titleIndex == 3 and input(EVT_VIRTUAL_ENTER) == 0)
assert(screen == 'credits' and viewText['CREDITS'])
assert(viewText['Based on Bad Reflex,'] and viewText['created by DefyGravityFPV / Variable Gravity.'])
assert(input(EVT_VIRTUAL_EXIT) == 0 and screen == 'title')
assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'credits')
assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'title')
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_NEXT)
input(0, 160)
assert(screen == 'title')
if hasPatternEffect then assert(tones == 0 and effectsPlayed[1].path == patternEffect and effectsPlayed[1].level == 3)
else assert(tones == 1 and volume == 3) end
input(EVT_VIRTUAL_ENTER)
assert(screen == 'story' and storyCard == 1)
assert(#sceneCues == 1 and sceneCues[1] == 'scene-city')
frames(40)
assert(screen == 'story' and storyCard == 1)
assertArtwork('story-city')
assert(not warmed[1], 'The fight header must wait for the last card.')
if installed(bandPath('story-theft', 0)) then
    assert(not decoded[bandPath('story-theft', 0)] and not decoded[artPath .. 'story-theft.bmp'],
        'A striped story must leave the next card unloaded.')
else
    assert(decoded[artPath .. 'story-theft.bmp'] < ticks, 'Legacy story art should preload the next full bitmap.')
end
frames(introFrames - 41)
assert(screen == 'story' and storyCard == 1)
frames(1)
assert(screen == 'story' and storyCard == 2)
assert(storyCards[2][2] - storyCards[1][2] == 500)
assert(#sceneCues == 2 and sceneCues[2] == 'scene-theft')
input(EVT_VIRTUAL_ENTER)
assert(screen == 'story' and storyCard == 2)
frames(40)
assert(screen == 'story' and storyCard == 2 and warmed[1] < ticks)
assertArtwork('story-theft')
frames(storyFrames - 41)
assert(screen == 'playing' and latest.effects == nil and latest.soundLabel == nil)
assert(#sceneCues == 2 and decoded['/SCRIPTS/BadReflex/header-heron.bmp'] and decoded['/SCRIPTS/BadReflex/arena-heron.bmp'])
assert(latest.run.encounter == 1 and latest.run.phase == 'practice')
local x, y = latest.run.x, latest.run.y
local beforePractice, beforeRequests = tones, #fileRequests
raw[1], raw[2] = -760, 760
input()
assert(latest.run.x < x and latest.run.y < y)
assert(#callouts == (practiceClipPath and 1 or 0))
if practiceClipPath then assert(callouts[1] == practiceClipPath and fileRequests[beforeRequests + 1] == practiceClipPath) end
if practiceClipPath == voicePractice or hasPatternEffect then
    assert(tones == beforePractice and #fileRequests == beforeRequests + 1,
        'A new speech or effect cue must make a single audio request.')
    assert(fileRequests[#fileRequests] == (practiceClipPath or patternEffect))
else
    assert(tones > beforePractice, 'An old SD package must keep the practice tone.')
end
assert(latest.run.beam.charging and latest.run.target.charge > 0)
assert(latest.run.boss.hp == latest.run.boss.maxHP)
raw[1], raw[2] = 0, 0
frames(55)
assert(latest.run.phase == 'practice' and latest.run.boss.hp < latest.run.boss.maxHP)
if hasChargeEffect then assert(effectsPlayed[#effectsPlayed].path == chargeEffect) end
local time = latest.run.time
input(EVT_VIRTUAL_EXIT)
assert(screen == 'paused')
frames(30)
assert(latest.run.time == time)
raw[1], raw[2] = 0, 0
input(EVT_VIRTUAL_ENTER)
assert(screen == 'playing' and latest.reentry > 0)
frames(8)
assert(latest.run.time == time)
frames(10)
assert(latest.run.time > time)
if expectedTelegraph then
    for _ = 1, 90 do
        if latest.run.phase ~= 'practice' then break end
        frames(1)
    end
    assert(latest.run.room.kind == 'stairs' and viewText[expectedTelegraph],
        'The installed launcher did not draw the expected Heron telegraph.')
    print('Installed launcher drew the expected Heron telegraph.')
end
external = 6
frames(7)
assertRfBlock('External RF is on.')
local wardenBand = bandPath('quiet-warden', 0)
if installed(wardenBand) then
    frames(9)
    assertRfBlock('External RF is on.')
    assertArtwork('quiet-warden', 140, 26, 83)
    assert(not bitmapOpens[wardenPath] and not wardenFallback)
else
    assert(wardenDrawn == installed(wardenPath) and wardenFallback ~= wardenDrawn,
        'RF refusal must draw the packaged portrait or the procedural Warden.')
end
assert(input(EVT_VIRTUAL_ENTER) == 0)
assert(input(EVT_VIRTUAL_EXIT) == 1)

external = 0
game = boot()
input()
assert(screen == 'title')
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_ENTER)
assert(screen == 'controls')
raw[4] = -512
input()
assert(latest.leftY == 0.5)
input(EVT_VIRTUAL_ENTER)
input()
assert(latest.leftY == -0.5)
local keyPath = artPath .. 'br-save-key.dat'
local currentA, currentB = artPath .. 'br-save-a.dat', artPath .. 'br-save-b.dat'
local oldA, oldB = artPath .. 'exam-a.dat', artPath .. 'exam-b.dat'
local firstA, firstB = saves[currentA], saves[currentB]
assert(saves[keyPath] and (firstA or firstB), 'A new profile must write a key and a signed slot.')
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_NEXT)
raw[1], raw[2] = 42, -37
input(EVT_VIRTUAL_ENTER)
input()
assert(latest.inputX == 0 and latest.inputY == 0 and latest.controlsStatus == 'Center captured.')
assert(saves[currentA] and saves[currentB], 'Successive writes must keep both signed slots available.')
game = boot()
input()
assert(screen == 'title' and latest.controlRows[1].value == 'Inverted'
    and latest.inputX == 0 and latest.inputY == 0, 'A signed reload must restore settings and calibration.')
local newer = saves[currentA] ~= firstA and currentA or currentB
assert(saves[currentA] ~= firstA or saves[currentB] ~= firstB)
local pristine = copySaves(saves)
saves[newer] = 'interrupted write'
game = boot()
input()
assertSaveBlock('integrity', true)
assert(saveProblem.hasBackup and saves[artPath .. 'br-save-recovery.dat'],
    'The first integrity check must refuse play and prepare the authenticated alternate.')
assert(viewText['Exit and reopen Bad Reflex.'] and viewText['Verified backup available.']
    and viewText['ENTER / SF - Review reset'])
assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'save-block' and saveResetArmed)
assert(input(EVT_VIRTUAL_EXIT) == 1)
game = boot()
input()
assert(screen == 'title' and latest.controlRows[1].value == 'Inverted'
    and viewText['Recovered the last verified progress.'], 'An authenticated alternate must recover on next launch.')
input(EVT_VIRTUAL_ENTER)
assert(screen == 'story')
frames(introFrames + storyFrames)
assert(screen == 'playing')
assert(input(EVT_VIRTUAL_EXIT) == 0 and screen == 'paused')
assert(input(EVT_VIRTUAL_EXIT) == 1)

internal = 5
game = boot()
input()
assertRfBlock('Internal RF is on.')
assert(input(EVT_VIRTUAL_EXIT) == 1)

if installed(wardenPath) then
    availableMemory, bitmapOpens = 256 * 1024, {}
    game = boot()
    assert(input(EVT_VIRTUAL_ENTER) == 0)
    assertRfBlock('Internal RF is on.')
    if installed(wardenBand) then
        frames(9)
        assertArtwork('quiet-warden', 140, 26, 83)
        assert(bitmapOpens[bandPath('quiet-warden', 140)] == 1 and not wardenFallback)
    else
        assert(wardenFallback)
    end
    assert(not bitmapOpens[wardenPath], 'A low-heap RF screen must avoid decoding the full Warden portrait.')
    assert(input(EVT_VIRTUAL_EXIT) == 1)

    omitBands, bitmapOpens = true, {}
    game = boot()
    assert(input(EVT_VIRTUAL_ENTER) == 0)
    assertRfBlock('Internal RF is on.')
    assert(wardenFallback and not bitmapOpens[wardenPath] and not bitmapOpens[wardenBand],
        'A missing stripe must leave the live RF instructions and the procedural Warden available.')
    assert(input(EVT_VIRTUAL_EXIT) == 1)
    omitBands = false

    availableMemory, bitmapOpens = 170 * 1024, {}
    game = boot()
    assert(input(EVT_VIRTUAL_ENTER) == 0)
    assertRfBlock('Internal RF is on.')
    assert(wardenFallback and not bitmapOpens[wardenPath] and not bitmapOpens[wardenBand],
        'A very low-heap RF screen must still draw the procedural Warden and the live instructions.')
    assert(input(EVT_VIRTUAL_EXIT) == 1)

    availableMemory, zeroSizeBitmaps[wardenPath] = 1024 * 1024, true
    zeroSizeBitmaps[wardenBand] = true
    game = boot()
    assert(input(EVT_VIRTUAL_ENTER) == 0)
    assertRfBlock('Internal RF is on.')
    frames(12)
    assert(wardenFallback and bitmapOpens[wardenPath] == 1
        and bitmapOpens[wardenBand] == (installed(wardenBand) and 1 or nil),
        'A failed Warden portrait must fall back without reopening on each frame.')
    assert(input(EVT_VIRTUAL_EXIT) == 1)
    zeroSizeBitmaps[wardenPath], zeroSizeBitmaps[wardenBand] = nil, nil
end

internal = 0
local verifiedSaves = saves
local shortCampaignRecord = 'BR4 11 1 3 1 2 12 -14 0 0 3200 1 1\n'
local legacyRecords = {
    { oldA, 'BR1 9 1 0 0 1 0 3 1 2 0 0 0 0 1200 1 1\n' },
    { oldB, 'BR2 10 1 0 0 0 1 3 1 2 12 -14 0 0 1600 1 1\n' },
    { oldB, shortCampaignRecord },
    { artPath .. 'campaign-a.dat', 'BR5 12 1 3 1 2 12 -14 0 0 3200 1 1\n' },
    { artPath .. 'encore-checkpoint-2-a.dat', 'ENCORE1 2 1957 4 4800 OK\n' },
}
for _, record in ipairs(legacyRecords) do
    local name, content = record[1], record[2]
    saves = { [name] = content }
    game = boot()
    assert(input() == 0)
    assertSaveBlock('legacy', true)
    assert(not saveResetArmed and not saveResetFailed and saves[name] == content,
        'The legacy record must stay blocked before the player chooses to review.')
    assert(input(EVT_VIRTUAL_ENTER) == 0 and saveResetArmed and saves[name] == content)
    assert(viewText['Chapter 1 score and checkpoint'] and viewText['Chapter 1 controls and calibration']
        and viewText['Chapters 2 and 3 checkpoints'] and viewText['ENTER - Start fresh'])
    assert(input(EVT_VIRTUAL_PREV) == 0 and not saveResetArmed)
    assert(input(EVT_VIRTUAL_EXIT) == 1 and saves[name] == content)
end

saves = { [oldB] = shortCampaignRecord }
game = boot()
input()
assertSaveBlock('legacy', true)
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_ENTER)
assert(screen == 'title' and latest.best == 0 and not latest.reached and not latest.perfect,
    'The explicit fresh start must leave legacy scores behind.')
assert(latest.controlRows[1].value == 'Normal' and latest.controlRows[2].value == '8%')
assert(saves[oldB] == shortCampaignRecord, 'A fresh start must preserve the rejected legacy record.')
game = boot()
input()
assert(screen == 'title' and latest.best == 0, 'The fresh signed profile must reopen.')

local storeModule = loadScript(artPath .. 'saved-progress.lua', 'tx')()
do
    local originalSaves, originalRaw = saves, raw
    saves, raw = {}, {0, 0, 0, -1024, -1024}
    local known = storeModule.open()
    assert(known:commit('campaign', {0, 2, 1, 2, 0, 0, 0, 0, 14400, 1, 1},
        {seed = 13131, boss = 10, score = 14400, perfect = 1}))
    assert(known:commit(2, {seed = 15742, boss = 3, score = 200}))
    local editedSlot = known.active.slot == 1 and currentA or currentB
    local rejected, keyBefore = 'rejected high score', saves[keyPath]
    saves[editedSlot] = rejected

    game = boot()
    input()
    assertSaveBlock('integrity', true)
    assert(viewText['Verified backup available.'] and viewText['ENTER / SF - Review reset'])
    raw[5] = 1024
    input()
    assert(screen == 'save-block' and saveResetArmed and viewText['ENTER - Start fresh'])
    frames(5)
    raw[5] = -1024
    input()
    raw[5] = 1024
    input()
    assert(screen == 'save-block' and saves[editedSlot] == rejected and saves[keyPath] == keyBefore)
    raw[5] = -1024
    input()
    input(EVT_VIRTUAL_ENTER)
    assert(screen == 'title' and latest.best == 0 and saves[keyPath] ~= keyBefore)
    local fresh = storeModule.open()
    assert(not next(fresh.data) and not fresh:chapterUnlocked(2) and not fresh:chapterUnlocked(3))
    local archiveFound
    for path, data in pairs(saves) do
        if string.find(path, '/br-archive-', 1, true) and data == rejected then archiveFound = true end
    end
    assert(archiveFound, 'The rejected save must be kept in a local archive.')
    saves, raw = originalSaves, originalRaw
end
saves = {}
local independent = storeModule.open({ entropy = function() return string.rep('a', 64) end })
assert(independent:commit('campaign', { 0, 2, 1, 2, 0, 0, 0, 0, 0, 0, 0 }))
local wrongKey = assert(saves[keyPath])
assert(wrongKey ~= pristine[keyPath], 'The fixture must actually substitute a different key.')
for _, trial in ipairs({ 'missing', 'wrong', 'no backup' }) do
    saves = copySaves(pristine)
    if trial == 'missing' then
        saves[keyPath] = nil
    elseif trial == 'wrong' then
        saves[keyPath] = wrongKey
    else
        saves[currentA], saves[currentB] = nil, nil
        saves[newer] = 'interrupted write'
    end
    game = boot()
    assert(input() == 0)
    assertSaveBlock()
    assert(not saveProblem.hasBackup and not saves[artPath .. 'br-save-recovery.dat'])
    assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'save-block' and saveResetArmed)
    assert(input(EVT_VIRTUAL_EXIT) == 1)
end

saves = copySaves(pristine)
game = boot()
input(EVT_VIRTUAL_NEXT)
input(EVT_VIRTUAL_ENTER)
assert(screen == 'controls')
saves[newer] = 'progress changed during play'
assert(input(EVT_VIRTUAL_ENTER) == 0)
assertSaveBlock('integrity', true)
assert(saveProblem.hasBackup and saves[newer] == 'progress changed during play')
assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'save-block' and saveResetArmed)
assert(input(EVT_VIRTUAL_EXIT) == 1)

external = 6
game = boot()
input()
assertRfBlock('External RF is on.')
assert(input(EVT_VIRTUAL_EXIT) == 1)
external = 0
game = boot()
input()
assert(screen == 'title' and viewText['Recovered the last verified progress.'],
    'After RF is off, reopening must restore the verified alternate without applying the failed control change.')
assert(latest.controlRows[1].value == 'Inverted')

saves = verifiedSaves
game = boot()
input()
assert(screen == 'title' and latest.controlRows[1].value == 'Inverted')
tones, volume = 0, nil
input(0, 160)
if hasPatternEffect then
    assert(tones == 0 and effectsPlayed[#effectsPlayed].level == 3, 'Old settings must not change the fixed mix.')
else
    assert(tones == 1 and volume == 3, 'Old settings must not change the fixed mix.')
end
sceneCues = {}
input(EVT_VIRTUAL_ENTER)
frames(introFrames + storyFrames)
assert(screen == 'playing' and latest.run.encounter == 1)
local campaign = loadScript('/SCRIPTS/BadReflex/story.lua', 'tx')()
local seed, chapterSeeds = latest.seed, {}
local bossArt = { 'heron', 'clerk', 'bell', 'coat', 'conductor', 'moon', 'moth', 'unmaker', 'sun' }
for encounter = 1, 9 do
    local chapter, numberInChapter = campaign.chapterFor(encounter), (encounter - 1) % 3
    assert(screen == 'playing' and latest.run.encounter == encounter and latest.run.contacts == 3)
    local image = bossArt[encounter] .. '.bmp'
    local header, arena = fightArt[1], fightArt[2]
    assert(header and header[1] == '/SCRIPTS/BadReflex/header-' .. image and header[2] == 241 and header[3] == 1)
    assert(arena and arena[1] == '/SCRIPTS/BadReflex/arena-' .. image and arena[2] == 18 and arena[3] == 67)
    assert(latest.seed == seed and latest.chapter == chapter and warmed[encounter])
    assert(latest.run.seed == campaign.seed(seed, encounter) and latest.chapterSeed == latest.run.seed)
    if numberInChapter == 0 then chapterSeeds[chapter] = latest.run.seed end
    assert(latest.run.seed == chapterSeeds[chapter])
    if encounter == 2 or encounter == 7 then
        latest.run.screen, latest.run.contacts, latest.run.score = 'dead', 0, 275
        latest.run.target.charge = 0.55
        latest.run.reason = 'A gate caught the spark.'
        input()
        assert(screen == 'dead')
        assert(viewText['OUT OF HITS'] and viewText['0 / 3'] and viewText[latest.run.reason])
        assert(viewText['Retry restores 3 hits. Unlimited tries.'] and viewText['Earlier bosses stay cleared.'])
        local banked, lost = viewText['BANKED  ' .. (encounter - 1) * 1600], viewText['ATTEMPT  275  /  LOST']
        assert(banked and banked <= 314 and lost and lost <= 314, 'Loss score labels overlap the portrait.')
        input(EVT_VIRTUAL_ENTER)
        assert(screen == 'playing' and latest.run.encounter == encounter and latest.campaignScore == (encounter - 1) * 1600)
        assert(latest.run.seed == chapterSeeds[chapter] and latest.run.contacts == 3)
        assert(latest.run.score == 0 and latest.run.target.charge == 0)
        assert(viewText['FIGHT SCORE  0'])
    end
    latest.run.screen, latest.run.score, latest.run.perfect = 'cleared', 1600, true
    input()
    local first, last
    if encounter == 9 then first, last = campaign.finishFirst, campaign.finishLast
    else first, last = campaign.rangeFor(encounter + 1) end
    for panel = first, last do
        assert(screen == 'story' and storyCard == panel and latest.campaignScore == encounter * 1600)
        frames(storyFrames)
    end
end
assert(chapterSeeds[1] ~= chapterSeeds[2] and chapterSeeds[1] ~= chapterSeeds[3] and chapterSeeds[2] ~= chapterSeeds[3])
assert(screen == 'cleared' and latest.campaignScore == 14400 and latest.best == 14400)
assert(viewText['THE SUN IS HOME'] and viewText['You returned the last fuse.'] and viewText['Chapter 2'])
assert(fileRequests[#fileRequests] == '/SCRIPTS/BadReflex/encore-finish-1.wav')
assert(not latest.campaignPerfect, 'A fight retry counts as a campaign mistake.')
assert(table.concat(sceneCues, ' ') == 'scene-city scene-theft scene-clerk scene-bell scene-flood scene-coat '
    .. 'scene-conductor scene-moon scene-dawn scene-moths scene-unmaker scene-sun scene-window',
    'Each story card must play its own cue once, even across fight retries.')
assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'encore' and viewText['CHAPTER SELECT'])
assert(input(EVT_VIRTUAL_EXIT) == 0 and screen == 'title')
game = boot()
input()
assert(screen == 'title' and latest.best == 14400 and latest.controlRows[2].value == '8%')
omitBands, zeroSizeBitmaps[titlePath] = true, true
local cityPath = artPath .. 'story-city.bmp'
zeroSizeBitmaps[cityPath] = true
local cityBand = bandPath('story-city', 0)
zeroSizeBitmaps[cityBand] = true
game = boot()
input()
assert(screen == 'title' and viewText['BAD REFLEX'], 'A zero-size bitmap must fall back to the live title.')
input(EVT_VIRTUAL_ENTER)
assert(screen == 'story' and storyCard == 1 and viewText['ONE SIGN STILL SHINES'])
local cityOpens, cityBandOpens = bitmapOpens[cityPath], bitmapOpens[cityBand]
frames(12)
assert(bitmapOpens[cityPath] == cityOpens and bitmapOpens[cityBand] == cityBandOpens,
    'A zero-size story bitmap must not reopen on each frame.')
zeroSizeBitmaps = {}
omitModernAudio, getAvailableMemory = true, nil
bitmapOpens = {}
game = boot()
tones, volume, callouts = 0, nil, {}
input(0, 160)
assert(tones == 1 and volume == 3)
input(EVT_VIRTUAL_ENTER)
frames(introFrames + storyFrames + 1)
assert(tones == 2 and latest.run.phase == 'practice')
assert(callouts[1] == (installed(legacyPractice) and legacyPractice or nil),
    'A legacy package may play its local speech alongside the original tone.')
assert(bitmapOpens[titlePath] == 1 and bitmapOpens[artPath .. 'arena-heron.bmp'] == 1,
    'The packaged artwork must stay available on firmware without the heap API.')
omitBands = false
print('Launcher smoke passed: five-second opening, six-second story cards, narrative ending, chapter handoff, retry and RF.')
print('Verified progress passed: key creation, signed reload, authenticated recovery, legacy refusal and explicit fresh start.')
print('Original speech and fight effects take single audio slots. Legacy WAV and tone fallbacks also passed.')

if installed('/SCRIPTS/BadReflex/encore-bellmouth.bmp') then
    raw[1], raw[2], raw[3], raw[4] = 0, 0, 0, 0
    game = boot()
    for _ = 1, 3 do input(EVT_VIRTUAL_NEXT) end
    input(EVT_VIRTUAL_ENTER)
    assert(screen == 'encore' and viewText['CHAPTER SELECT'])
    input(EVT_VIRTUAL_ENTER)
    assert(viewText['CHECK THE SIGNALS'])
    frames(20)
    if installed(bandPath('backdrop-undertone-lock', 0)) then assertArtwork('backdrop-undertone-lock', 300) end
    assert(viewText['UNDERTONE LOCK'] and viewText['Lower the highlighted switch to play.'])
    local before = #fileRequests
    raw[1] = -1024
    input()
    raw[1] = 0
    input()
    assert(#fileRequests == before and viewText['Lower the highlighted switch to play.'],
        'Chapter 2 must ignore steering during switch tuning.')
    for source = MIXSRC_SA, MIXSRC_SD do
        raw[source] = 1024
        input()
        raw[source] = -1024
        input()
    end
    assert(#fileRequests == before + 4 and viewText['UNDERTONE LOCK OPEN'])
    frames(12)
    assert(fileRequests[#fileRequests] == '/SCRIPTS/BadReflex/encore-bellmouth.wav')
    input(EVT_VIRTUAL_ENTER)
    assert(not encoreCue, 'A story frame should advance by its own clock.')
    while ticks + 4 < encoreOpeningAt + 500 do frames(1) end
    assert(not encoreCue, 'The opening still must remain until five seconds have elapsed.')
    assertArtwork('encore-bellmouth')
    frames(1)
    assert(encoreCue and encoreCue.chapter == 2 and encoreCue.bossIndex == 1)
    assert(decoded[artPath .. 'encore-head-bellmouth.bmp'] and decoded[artPath .. 'encore-arena-bellmouth.bmp'])
    input(EVT_VIRTUAL_EXIT)
    local held = encoreCue.elapsed
    frames(10)
    assert(held == encoreCue.elapsed and viewText['The pattern is held on this beat.'])
    input(EVT_VIRTUAL_ENTER)
    frames(4)
    assert(encoreCue.elapsed > held)
    input(EVT_VIRTUAL_EXIT)
    input(EVT_VIRTUAL_EXIT)
    assert(viewText['CHAPTER SELECT'])
    input(EVT_VIRTUAL_EXIT)
    assert(screen == 'title')
    print('Standalone Undertone Lock, four maintained switch lanes, chapter audio, pause, resume, and title return passed.')
end

getAvailableMemory, availableMemory = memoryTelemetry, 384 * 1024
bitmapOpens = {}
game = boot()
input()
assert(screen == 'title' and viewText['Resume Chapter 1'] and not bitmapOpens[titlePath])
local titleBand = bandPath('title', 0)
if installed(titleBand) then
    frames(11)
    assertArtwork('title', 180)
    assert(bitmapOpens[bandPath('title', 180)] == 1)
else
    assert(viewText['BAD REFLEX'])
end
input(EVT_VIRTUAL_ENTER)
assert(screen == 'story' and viewText['ONE SIGN STILL SHINES'])
frames(introFrames + storyFrames)
assert(screen == 'playing' and latest.run.phase == 'practice')
assert(not bitmapOpens[cityPath] and not bitmapOpens[artPath .. 'story-theft.bmp']
    and not bitmapOpens[artPath .. 'arena-heron.bmp'], 'The large art decoder needs memory headroom.')
if installed(cityBand) then
    assert(bitmapOpens[bandPath('story-city', 200)] == 1 and bitmapOpens[bandPath('story-theft', 200)] == 1,
        'Both story scenes must still finish painting in stripes under memory pressure.')
end
assert(bitmapOpens[artPath .. 'header-heron.bmp'] == 1,
    'The small portrait should still load once under pressure.')

availableMemory, bitmapOpens, omitBands = 1024 * 1024, {}, true
game = boot()
input()
input(EVT_VIRTUAL_ENTER)
local theftPath = artPath .. 'story-theft.bmp'
availableMemory = 700 * 1024
frames(introFrames - 1)
assert(storyCard == 1 and not bitmapOpens[theftPath], 'The second story card must respect heap headroom.')
availableMemory = 1024 * 1024
frames(1)
assert(storyCard == 2 and bitmapOpens[theftPath] == 1,
    'Retry the next card when it becomes active and the preceding card can be released.')
omitBands = false

availableMemory, bitmapOpens = 170 * 1024, {}
game = boot()
input()
assert(screen == 'title' and viewText['BAD REFLEX'] and viewText['Resume Chapter 1'])
assert(not bitmapOpens[titlePath] and not bitmapOpens[titleBand])
assert(input(EVT_VIRTUAL_EXIT) == 1, 'The title remains escapable below the minimum artwork budget.')

if installed(titleBand) then
    availableMemory, bitmapOpens = 1024 * 1024, {}
    zeroSizeBitmaps[titleBand], zeroSizeBitmaps[titlePath] = true, true
    game = boot()
    input()
    frames(12)
    assert(screen == 'title' and viewText['BAD REFLEX'] and viewText['Resume Chapter 1'])
    assert(bitmapOpens[titleBand] == 1 and bitmapOpens[titlePath] == 1)
    assert(input(EVT_VIRTUAL_EXIT) == 1, 'A corrupt title stripe must keep the procedural title escapable.')
    zeroSizeBitmaps[titleBand], zeroSizeBitmaps[titlePath] = nil, nil
end

radioTarget, availableMemory, bitmapOpens = 'tx15-simu', 1000, {}
game = boot()
input()
assert(screen == 'title' and bitmapOpens[installed(titleBand) and titleBand or titlePath] == 1,
    'Companion returns a fixed placeholder for free memory and must keep artwork enabled.')

local bellmouthPath = artPath .. 'encore-bellmouth.bmp'
if installed(bellmouthPath) then
    radioTarget, availableMemory, bitmapOpens = 'tx15', 1024 * 1024, {}
    local bellmouthHead = artPath .. 'encore-head-bellmouth.bmp'
    local bellmouthArena = artPath .. 'encore-arena-bellmouth.bmp'
    zeroSizeBitmaps[bellmouthPath] = true
    local bellmouthBand = bandPath('encore-bellmouth', 0)
    zeroSizeBitmaps[bellmouthBand] = true
    zeroSizeBitmaps[bellmouthHead], zeroSizeBitmaps[bellmouthArena] = true, true
    encoreCue, encoreFallback = nil, false
    game = boot()
    for _ = 1, 3 do input(EVT_VIRTUAL_NEXT) end
    input(EVT_VIRTUAL_ENTER)
    input(EVT_VIRTUAL_ENTER)
    assert(viewText['CHECK THE SIGNALS'])
    input(EVT_VIRTUAL_ENTER)
    frames(12)
    assert(encoreFallback and not encoreCue and bitmapOpens[bellmouthPath] == 1
        and bitmapOpens[bellmouthBand] == (installed(bellmouthBand) and 1 or nil),
        'A zero-size encore story should draw its procedural fallback and open the art once.')
    frames(introFrames - 12 + 5)
    assert(encoreCue and encoreCue.chapter == 2 and encoreCue.bossIndex == 1)
    assert(bitmapOpens[bellmouthHead] == 1 and bitmapOpens[bellmouthArena] == 1,
        'A zero-size encore portrait and arena must each open once per encounter.')
end
print('Modeled radio memory checks passed: full art, low-memory gameplay, zero-size fallbacks, and no repeated decode.')

if installed(bellmouthPath) then
    local function chaptersFromTitle()
        for _ = 1, 3 do input(EVT_VIRTUAL_NEXT) end
        input(EVT_VIRTUAL_ENTER)
        assert(screen == 'encore' and viewText['CHAPTER SELECT'])
    end
    local function openSelectedChapter(storyLength)
        input(EVT_VIRTUAL_ENTER)
        assert(viewText['CHECK THE SIGNALS'])
        input(EVT_VIRTUAL_ENTER)
        frames(storyLength)
    end

    saves, raw, zeroSizeBitmaps = {}, { 0, 0, 0, 0, -1024, -1024 }, {}
    game = boot()
    chaptersFromTitle()
    assert(viewText['LOCKED'] and viewText['Finish Chapter 1 to unlock.'])
    input(EVT_VIRTUAL_ENTER)
    assert(viewText['CHAPTER SELECT'] and not next(saves))
    input(EVT_VIRTUAL_NEXT)
    input(EVT_VIRTUAL_ENTER)
    assert(viewText['CHAPTER SELECT'] and viewText['Finish Chapter 2 to unlock.'] and not next(saves))
    input(EVT_VIRTUAL_NEXT)
    input(EVT_VIRTUAL_ENTER)
    assert(viewText['SIGNAL CONTROLS'] and viewText['UNDERTONE LOCK'],
        'Players can practice the physical switches before unlocking Chapter 2.')
    input()
    assert(viewText['Lower the highlighted switch to play.'] and viewText['SA'],
        'Signal Controls must be ready for switches on a fresh save.')
    for source = MIXSRC_SA, MIXSRC_SD do
        raw[source] = 1024
        input()
        raw[source] = -1024
        input()
    end
    assert(viewText['UNDERTONE LOCK OPEN'] and not next(saves),
        'Switch practice must finish without steering or saving progress.')

    game = boot()
    input(EVT_VIRTUAL_ENTER)
    frames(introFrames + storyFrames)
    local firstSeed = latest.seed
    latest.run.screen, latest.run.score, latest.run.perfect = 'cleared', 1600, true
    input()
    assert(input(EVT_VIRTUAL_EXIT) == 0 and viewText['Resume Chapter 1'])
    assert(input(EVT_VIRTUAL_EXIT) == 1)
    game = boot()
    input()
    assert(viewText['Resume Chapter 1'])
    input(EVT_VIRTUAL_ENTER)
    frames(storyFrames)
    assert(latest.run.encounter == 2 and latest.seed == firstSeed and latest.campaignScore == 1600)
    assert(not storeModule.open():chapterUnlocked(2), 'Banking one fight must not unlock Chapter 2.')
    for boss = 2, campaign.count do
        assert(latest.run.encounter == boss)
        latest.run.screen, latest.run.score, latest.run.perfect = 'cleared', 1600, true
        input()
        local first, last = campaign.finishFirst, campaign.finishLast
        if boss < campaign.count then first, last = campaign.rangeFor(boss + 1) end
        frames((last - first + 1) * storyFrames)
    end
    assert(viewText['Chapter 2'] and storeModule.open():chapterUnlocked(2))
    input(EVT_VIRTUAL_ENTER)
    input(EVT_VIRTUAL_NEXT)
    input(EVT_VIRTUAL_ENTER)
    assert(viewText['Finish Chapter 2 to unlock.'] and not storeModule.open():chapterUnlocked(3))
    input(EVT_VIRTUAL_PREV)
    openSelectedChapter(introFrames)
    local secondSeed = encoreSeed
    assert(encoreRun.chapter == 2 and encoreRun.bossIndex == 1)
    encoreRun.screen, encoreRun.score = 'cleared', 100
    input()
    input(EVT_VIRTUAL_EXIT)
    assert(viewText['RESUME BOSS 02 OF 09'])
    input(EVT_VIRTUAL_EXIT)
    assert(input(EVT_VIRTUAL_EXIT) == 1)

    game = boot()
    chaptersFromTitle()
    assert(viewText['RESUME BOSS 02 OF 09'])
    openSelectedChapter(storyFrames)
    assert(encoreRun.chapter == 2 and encoreRun.bossIndex == 2 and encoreSeed == secondSeed)
    for boss = 2, 9 do
        assert(encoreRun.bossIndex == boss)
        encoreRun.screen, encoreRun.score = 'cleared', 100
        input()
        frames(storyFrames)
    end
    local earned = storeModule.open()
    assert(earned.data[2].score == 900 and earned:chapterUnlocked(3) and viewText['Chapter 3'])
    input(EVT_VIRTUAL_ENTER)
    openSelectedChapter(introFrames)
    local thirdSeed = encoreSeed
    assert(encoreRun.chapter == 3 and encoreRun.bossIndex == 1)
    encoreRun.screen, encoreRun.score = 'cleared', 200
    input()
    input(EVT_VIRTUAL_EXIT)
    input(EVT_VIRTUAL_EXIT)
    assert(input(EVT_VIRTUAL_EXIT) == 1)

    game = boot()
    chaptersFromTitle()
    input(EVT_VIRTUAL_NEXT)
    assert(viewText['RESUME BOSS 02 OF 09'])
    openSelectedChapter(storyFrames)
    local resumed = storeModule.open()
    assert(encoreRun.chapter == 3 and encoreRun.bossIndex == 2 and encoreSeed == thirdSeed and resumed.data[3].score == 200)
    print('Chapter progression passed: locked entry, ordered clears, and signed quit/reopen checkpoints in all three chapters.')
end

do
    local version, stickMode = getVersion, getStickMode
    local function nudgeDown()
        raw[2] = -1024
        input()
        raw[2] = 0
        input()
    end
    local function spring()
        raw[5] = 1024
        input()
        raw[5] = -1024
        input()
    end
    local function startAtChapterSelect()
        game = boot()
        input()
        for _ = 1, 3 do nudgeDown() end
        assert(latest.titleIndex == 4)
        spring()
        assert(screen == 'encore' and viewText['CHAPTER SELECT'])
    end
    local function sampleSwitch(source, value, lane)
        local heard = #fileRequests
        raw[source] = value
        input()
        assert(#fileRequests == heard + (lane and 1 or 0), 'Unexpected audio from physical switch sample.')
        if lane then assert(fileRequests[#fileRequests] == artPath .. 'encore-lane-' .. lane .. '.wav') end
    end
    getVersion = function() return '2.12.3', 'tx15', 2, 12, 3, 'EdgeTX' end
    getStickMode = nil
    saves, raw, internal, external = {}, {0, 0, 0, -1024, -1024}, 0, 0
    local savedX, savedY = 128, -32
    assert(storeModule.open():commit("campaign", {0, 2, 1, 2, savedX, savedY, 0, 0, 14400, 1, 1},
        {seed = 13131, boss = 10, score = 14400, perfect = 1}))
    assert(storeModule.open():commit(2, {seed = 14141, boss = 10, score = 900}))
    game = boot()
    input()
    raw[2] = -1024
    input()
    frames(5)
    assert(latest.titleIndex == 2, 'A held steering stick should move the selection once.')
    raw[2] = 0
    input()
    raw[5] = 1024
    input()
    assert(screen == 'controls')
    frames(5)
    assert(latest.controlRows[1].value == 'Normal', 'Holding SF must not confirm twice after a screen change.')
    raw[5] = -1024
    input()
    input(EVT_VIRTUAL_EXIT)
    startAtChapterSelect()
    nudgeDown()
    nudgeDown()
    spring()
    assert(viewText['SIGNAL CONTROLS'], 'Steering stick and SF reach free switch practice.')
    assert(viewText['SA'] and viewText['SB'] and viewText['SC'] and viewText['SD'])
    sampleSwitch(MIXSRC_SB, 1024, 2)
    assert(viewText['Follow the numbered switch order.'])
    sampleSwitch(MIXSRC_SB, -1024)
    sampleSwitch(MIXSRC_SA, 1024, 1)
    sampleSwitch(MIXSRC_SA, 1024)
    sampleSwitch(MIXSRC_SA, 0)
    assert(viewText['Raise that switch all the way up.'])
    sampleSwitch(MIXSRC_SA, 1024)
    sampleSwitch(MIXSRC_SA, -1024)
    sampleSwitch(MIXSRC_SA, 0)
    sampleSwitch(MIXSRC_SA, 1024, 1)
    input(EVT_VIRTUAL_EXIT)
    assert(viewText['CHAPTER SELECT'])
    local legacy = 'SIGNALS1 four SF SA SB SC OK\n'
    saves[artPath .. 'signals.dat'] = legacy
    for chapter = 2, 3 do
        startAtChapterSelect()
        if chapter == 3 then nudgeDown() end
        raw[MIXSRC_SA] = 1024
        raw[MIXSRC_AIL] = 512
        spring()
        assert(viewText['CHECK THE SIGNALS'] and viewText['UNDERTONE LOCK'])
        assert(viewText['Start with all four switches fully up.'] and viewText['SA'] and viewText['SB']
            and viewText['SC'] and viewText['SD'], 'Both chapters must start with the switch check.')
        sampleSwitch(MIXSRC_SA, 1024)
        for source = MIXSRC_SA, MIXSRC_SD do sampleSwitch(source, -1024) end
        for axis = 1, 4 do
            sampleSwitch(axis, -1024)
            sampleSwitch(axis, 1024)
            sampleSwitch(axis, 0)
        end
        sampleSwitch(MIXSRC_AIL, 512)
        for lane = 1, 4 do
            local source = MIXSRC_SA + lane - 1
            sampleSwitch(source, -1024)
            sampleSwitch(source, 0)
            sampleSwitch(source, 1024, lane)
            sampleSwitch(source, 1024)
            sampleSwitch(source, -1024)
        end
        assert(viewText['UNDERTONE LOCK OPEN'])
        local config = storeModule.open().data.campaign
        assert(config[5] == savedX and config[6] == savedY, 'The switch check must keep saved steering centers.')
        raw[MIXSRC_AIL], raw[MIXSRC_ELE] = savedX, savedY
        spring()
        frames(introFrames)
        assert(encoreRun.chapter == chapter and encoreRun.bossIndex == 1)
        if chapter == 3 then
            local x = encoreCue.x
            frames(2)
            assert(encoreCue.x == x, 'Chapter 3 must use the saved steering center.')
            raw[MIXSRC_AIL] = 512
            frames(2)
            assert(encoreCue.x > x, 'Chapter 3 must still steer after the switch check.')
            raw[MIXSRC_AIL], raw[MIXSRC_ELE] = 0, 0
        end
        -- A down held into battle stays silent until a full up and a fresh down.
        input(EVT_VIRTUAL_EXIT)
        raw[MIXSRC_SA] = 1024
        spring()
        frames(2)
        sampleSwitch(MIXSRC_SA, 0)
        sampleSwitch(MIXSRC_SA, 1024)
        sampleSwitch(MIXSRC_SA, -1024)
        sampleSwitch(MIXSRC_SA, 1024, 1)
        assert(saves[artPath .. 'signals.dat'] == legacy, 'Legacy bindings must stay inert and untouched.')
    end
    if installed(bandPath('backdrop-undertone-lock', 0)) then
        for _, missing in ipairs({false, true}) do
            availableMemory, omitBands, bitmapOpens = missing and 1024 * 1024 or 179 * 1024, missing, {}
            startAtChapterSelect()
            spring()
            frames(20)
            assert(viewText['UNDERTONE LOCK'] and viewText['Start with all four switches fully up.'],
                'The full tuning instructions must survive missing bands and a constrained heap.')
            assert(not bitmapOpens[bandPath('backdrop-undertone-lock', 0)] or not missing)
            assert(input(EVT_VIRTUAL_EXIT) == 0 and viewText['CHAPTER SELECT'])
        end
        availableMemory, omitBands = 1024 * 1024, false
    end
    getVersion, getStickMode = version, stickMode
    print('TX15 2.12.3 signal controls passed: switch-only entry in both chapters, saved steering in Chapter 3, full-up rearm, and SF menus.')
end

do
    if installed(artPath .. 'locales/cn.bin') and installed(artPath .. 'locales/tw.bin') then
        saves, raw, zeroSizeBitmaps = {}, {0, 0, 0, 0, -1024, -1024}, {}
        radioTarget, getAvailableMemory = 'tx15', memoryTelemetry
        for _, language in ipairs({'CN', 'TW'}) do
            radioLanguage, availableMemory, internal = language, 384 * 1024, 1
            local readStart, drawStart = localeReads, masks
            game = boot()
            input()
            assert(screen == 'rf' and masks > drawStart and localeReads == readStart + 2)
            assert(input(EVT_VIRTUAL_ENTER) == 0 and screen == 'rf')
            assert(input(EVT_VIRTUAL_EXIT) == 1)

            internal, bitmapOpens = 0, {}
            game = boot()
            frames(20)
            assert(screen == 'title' and masks > drawStart and localeReads == readStart + 4)
            if installed(bandPath('title', 0)) then
                assertArtwork('title', 180)
            end
            input(EVT_VIRTUAL_ENTER)
            frames(275)
            assert(screen == 'playing' and masks > drawStart + 50)
            assert(input(EVT_VIRTUAL_EXIT) == 0 and screen == 'paused')
            assert(input(EVT_VIRTUAL_EXIT) == 1 and localeReads == readStart + 4)
        end
        availableMemory, bitmapOpens = 179 * 1024, {}
        local readStart, drawStart = localeReads, masks
        game = boot()
        input()
        assert(screen == 'title' and viewText['Resume Chapter 1'] and not bitmapOpens[bandPath('title', 0)])
        assert(localeReads == readStart and masks == drawStart)
        assert(input(EVT_VIRTUAL_EXIT) == 1)
        print('Localized launcher passed: CN and TW RF block, story, battle and exit, plus 179 KiB fallback.')
    end
end

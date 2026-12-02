local directory = "/SCRIPTS/BadReflex/"
local axes = { "ail", "ele", "rud", "thr" }
local axisNames = { "AIL", "ELE", "RUD", "THR" }
local deadbands = { 4, 8, 12, 16, 20 }
local soundVolume = 3
local attackCallouts = { stairs = "stairs", hall = "hall", orbit = "orbit", stamps = "stamps",
    ladders = "ladders", doors = "doors", bell = "bell", coats = "coats", conductor = "conductor",
    tide = "tide", moths = "moths", seam = "seam", eclipse = "eclipse" }
local effects = {
    click = "pattern", practice = "pattern", pattern = "pattern",
    wing = "guard", volley = "guard", dart = "guard", rail = "guard",
    ["socket-ready"] = "charge", beam = "charge", socket = "charge",
    impact = "hit", clear = "clear",
}
local audioPaths = {}
local readSource = getSourceValue or getValue
local min, max = math.min, math.max

local ui = { screen = "title", titleIndex = 1, best = 0, reached = false }
local config = {
    invert = false, deadband = 2, x = 1, y = 2, centers = { 0, 0, 0, 0 }, perfect = false
}
local fight, view, story, lastClock, nextRfCheck, nextDraw
local encore, encoreLcd, radioProfile, radioVersion, radioInfo, ending
local preparedRun
local physical, modeReported, previewX, previewY, sourceIds, actionSource, actionDown
local progress, newSeed = nil, 0
local controlReturn, menuDown, menuSide, titleClick
local artwork, menus
local safety, safetyTried
local localizedLcd

local function liveRfProblem()
    if not model or not model.getModule then return "RF state could not be verified." end
    local unknown = false
    for slot = 0, 1 do
        local ok, module = pcall(model.getModule, slot)
        if not ok or type(module) ~= "table" or type(module.Type) ~= "number" then
            unknown = true
        elseif module.Type ~= 0 then
            return slot == 0 and "Internal RF is on." or "External RF is on."
        end
    end
    if unknown then return "RF state could not be verified." end
end

local function loadModule(name, ...)
    local chunk = loadScript(directory .. name .. ".lua", "tx")
    if type(chunk) ~= "function" then return end
    local ok, result = pcall(chunk, ...)
    if ok and type(result) == "table" then return result end
end

local function flag(value)
    return value and 1 or 0
end

local function loadState()
    config.invert, config.deadband, config.centers, config.perfect = false, 2, { 0, 0, 0, 0 }, false
    ui.best, ui.reached, ui.status = 0, false, nil
    local fields = progress.data.campaign
    if fields then
        config.invert, config.deadband, config.x, config.y = fields[1] == 1, fields[2], fields[3], fields[4]
        config.centers = { fields[5], fields[6], fields[7], fields[8] }
        ui.best, ui.reached, config.perfect = fields[9], fields[10] == 1, fields[11] == 1
    end
    if progress.status == "recovered" then ui.status = "Recovered the last verified progress." end
end

local function saveState(checkpoint)
    local center = config.centers
    if progress:commit("campaign", { flag(config.invert), config.deadband, config.x, config.y,
        center[1], center[2], center[3], center[4], ui.best, flag(ui.reached), flag(config.perfect) }, checkpoint) then
        ui.status = nil
    else
        ui.status = checkpoint and "SD checkpoint could not be saved." or "SD save failed. Settings still apply this session."
    end
end

local function raw(axis)
    local id = sourceIds[axis]
    local value = id and readSource(id)
    if type(value) == "number" then return value end
end

local function captureStickCenter()
    local x, y = raw(config.x), raw(config.y)
    if x and y and math.abs(x) <= 256 and math.abs(y) <= 256 then return x, y end
end

local function centered(axis, isVertical)
    local value = raw(axis)
    if value == nil then return 0 end
    local delta = value - config.centers[axis]
    local edge = 1024 - (delta >= 0 and config.centers[axis] or -config.centers[axis])
    local fraction = min(1, math.abs(delta) / edge)
    local deadband = deadbands[config.deadband] / 100
    local output = max(0, (fraction - deadband) / (1 - deadband))
    if (delta < 0) ~= isVertical then return -output end
    return output
end

local function sampleControls()
    ui.inputX, ui.inputY = centered(config.x, false), centered(config.y, true)
    ui.leftX = centered(previewX, false)
    ui.leftY = centered(previewY, true)
    if previewY == 4 then ui.leftY = -max(-1, min(1, (raw(previewY) or 0) / 1024)) end
    if config.invert then ui.leftY = -ui.leftY end
end

local function reflectControls()
    previewX, previewY = physical[3], physical[4]
    if not modeReported then
        local spare = {}
        for axis = 1, #axes do
            if axis ~= config.x and axis ~= config.y then spare[#spare + 1] = axis end
        end
        previewX, previewY = spare[1], spare[2]
    end
    local steering = axisNames[config.x] .. " / " .. axisNames[config.y]
    local rightStick = modeReported and config.x == physical[1] and config.y == physical[2]
    ui.leftPadLabel = modeReported and "LEFT" or (axisNames[previewX] .. " / " .. axisNames[previewY])
    ui.steeringPadLabel = rightStick and "RIGHT" or steering
    ui.controlsNote = modeReported and "Center both steering axes to calibrate."
        or "Stick mode unavailable. Set Steer X/Y, then calibrate."
    ui.perfect = config.perfect
    ui.controlRows = {
        { label = previewY == 4 and "Throttle preview" or "Preview Y", value = config.invert and "Inverted" or "Normal" },
        { label = "Deadband", value = deadbands[config.deadband] .. "%" },
        { label = "Calibrate center", value = "Center axes" },
        { label = "Steer X", value = axisNames[config.x] },
        { label = "Steer Y", value = axisNames[config.y] },
        { label = "Back", value = "" }
    }
end

local function audioPath(name)
    local cached = audioPaths[name]
    if cached ~= nil then return cached end
    local path = directory .. name .. ".wav"
    local ok, file = pcall(io.open, path, "r")
    if ok and file then
        io.close(file)
        audioPaths[name] = path
        return path
    end
    audioPaths[name] = false
end

local function playLegacyTone(sound, volume)
    if not playTone then return end
    if sound == "wing" or sound == "click" then
        playTone(470, 38, 0, 0, -11, volume)
    elseif sound == "volley" then
        playTone(780, 22, 0, 0, -15, volume)
    elseif sound == "dart" then
        playTone(1040, 24, 0, 0, -16, volume)
    elseif sound == "rail" then
        playTone(370, 48, 0, 0, 14, volume)
    elseif sound == "pattern" then
        playTone(625, 45, 0, 0, 16, volume)
    elseif sound == "practice" then
        playTone(440, 60, 0, 0, 6, volume)
    elseif sound == "story" then
        playTone(304, 66, 20, 0, 0, volume)
        playTone(455, 91, 0, 0, -1, volume)
    elseif sound == "impact" then
        playTone(260, 85, 0, PLAY_NOW or 0, -2, volume)
    elseif sound == "socket-ready" then
        playTone(880, 24, 0, 0, 2, volume)
    elseif sound == "beam" then
        playTone(520, 38, 0, 0, 12, volume)
    elseif sound == "socket" then
        playTone(720, 28, 8, 0, 2, volume)
        playTone(1100, 40, 0, 0, 5, volume)
    elseif sound == "clear" then
        playTone(520, 40, 6, 0, 0, volume)
        playTone(790, 45, 6, 0, 0, volume)
        playTone(1040, 90, 0, 0, -1, volume)
    end
end

local function cue(sound, room)
    if not sound then return end
    local volume = soundVolume
    local phrase = sound == "practice" and "practice" or sound == "pattern" and room and attackCallouts[room.kind]
    local voice = phrase and playFile and audioPath("voice-" .. phrase)
    local legacy = not voice and phrase and playFile and audioPath("call-" .. phrase)
    local effect = not voice and effects[sound] and playFile and audioPath("effect-" .. effects[sound])
    if voice or effect then
        -- A spoken warning occupies the queue by itself, leaving the next cue on time.
        playFile(voice or legacy or effect, volume)
        return
    end
    playLegacyTone(sound, volume)
    if legacy then playFile(legacy, volume) end
end

local function show(screen, now)
    ui.screen = screen
    nextDraw = nil
    if screen ~= "encore" and menus then menus.releaseChapter() end
    if screen ~= "story" and ui.story then
        ui.story = nil
        if artwork then artwork.reset() end
    end
    if screen == "title" or screen == "rf" or screen == "error" then preparedRun = nil end
    if screen == "title" then
        ui.titleClock, titleClick = now, false
        local saved = progress and progress.data[1]
        ui.resumeChapterOne = saved and saved.boss <= story.count
    end
end

local function playEncore(key)
    if not key or not playFile then return end
    local file = audioPath(key)
    if file then playFile(file, soundVolume) end
end

local function endingView()
    if not ending then ending = loadModule("chapter-end", encoreLcd, artwork) end
    return ending
end

local chapterOneActions = { "Chapter 2", "Replay Seed", "New Seed", "Title" }

local function drawChapterOneEnd(state)
    ending.draw(1, state.campaignScore, chapterOneActions, state.resultIndex)
end

local function openEncore(now, chapter)
    view.releaseArt()
    if artwork then artwork.reset() end
    if not encore then
        local engine = loadModule("encore")
        local stage = loadModule("encore-view", encoreLcd, artwork)
        if engine and stage then
            local switches = radioInfo.signalBank(radioProfile, radioVersion, readSource, actionSource)
            encore = loadModule("encore-mode", encoreLcd, engine, stage, switches, playEncore, endingView(), progress, menus)
        end
    end
    if not encore then
        ui.status, nextDraw = "Reinstall the chapter files to open Chapters 2 and 3.", nil
        return
    end
    encore.enter(chapter)
    show("encore", now)
end

local function block(screen, message, now)
    ui.rfReason = message
    show(screen, now)
    if screen == "rf" or screen == "save-block" then
        if view and view.releaseArt then view.releaseArt() end
        ui.run, encore = nil, nil
        if artwork then artwork.reset() end
    end
end

local function blockProgress(now)
    ui.saveConfirm, ui.saveResetFailed = false, false
    menuDown, menuSide = true, true
    block("save-block", nil, now)
end

local function checkRf(now)
    local message = liveRfProblem()
    nextRfCheck = now + 25
    if message then
        block("rf", message, now)
        return false
    end
    return true
end

local function startFight(now, seed, encounter)
    if not checkRf(now) then return end
    if raw(config.x) == nil or raw(config.y) == nil then
        block("error", "Steering input is unavailable.", now)
        return
    end
    local chapterSeed = story.seed(seed, encounter)
    if not preparedRun or preparedRun.seed ~= chapterSeed or preparedRun.encounter ~= encounter then
        preparedRun = fight.new(chapterSeed, encounter, true)
    end
    -- A header deferred for lack of space can be loaded once the last story image is dropped.
    if ui.story and not ui.story.fightArtReady and view.releaseArt then view.releaseArt() end
    ui.run, ui.seed, ui.encounter, ui.reentry = preparedRun, seed, encounter, nil
    ui.chapter, ui.chapterSeed = story.chapterFor(encounter), chapterSeed
    preparedRun = nil
    show("playing", now)
end

local function cueStory()
    local clip = story.clip and story.clip(ui.story)
    if clip and playFile then
        playFile(directory .. clip .. ".wav", soundVolume)
    else
        cue("story")
    end
end

local function startStory(now, first, last, seed, encounter)
    if view.releaseArt then view.releaseArt() end
    if encounter then ui.run = nil end
    preparedRun = nil
    ui.story = story.new(first, last, now, first == 1)
    if artwork then artwork.reset() end
    ui.storyStart, ui.storySeed, ui.storyEncounter = now, seed, encounter
    show("story", now)
    cueStory()
end

local function startEncounterStory(now, seed, encounter)
    local first, last = story.rangeFor(encounter)
    startStory(now, first, last, seed, encounter)
end

local function chapterOneCheckpoint(seed, boss)
    return { seed = seed, boss = boss, score = ui.campaignScore, perfect = flag(ui.campaignPerfect) }
end

local function newStory(now, seed)
    if not seed then
        newSeed = (newSeed + now % 10000 + 7919) % 1000000000
        seed = max(1, newSeed)
    end
    ui.campaignScore, ui.campaignPerfect, ui.drawEnding = 0, true, nil
    if not progress:commit(1, chapterOneCheckpoint(seed, 1)) then
        ui.status, nextDraw = "SD checkpoint could not be saved.", nil
        return
    end
    startEncounterStory(now, seed, 1)
end

local function openChapterOne(now)
    local saved = progress.data[1]
    if not saved or saved.boss > story.count then return newStory(now) end
    ui.campaignScore, ui.campaignPerfect, ui.drawEnding = saved.score, saved.perfect == 1, nil
    startEncounterStory(now, saved.seed, saved.boss)
end

local function stepStory(now)
    local done, changed = story.step(ui.story, now)
    local encounter = ui.storyEncounter
    if done then
        if encounter then startFight(now, ui.storySeed, encounter)
        else
            ui.resultSince = now / 100
            if endingView() then ui.drawEnding = drawChapterOneEnd end
            show("cleared", now)
            playEncore("encore-finish-1")
        end
        return
    end
    if changed then
        -- A prefetch can fail while the first panel still occupies memory. Retry on its own frame.
        if not ui.story.image then ui.story.tried = false end
        nextDraw = nil
        cueStory()
    elseif encounter then
        if not preparedRun and now - ui.storyStart >= 120 then
            preparedRun = fight.new(story.seed(ui.storySeed, encounter), encounter, true)
        end
        local scene = ui.story
        if view.preloadFightArt and scene.index == scene.last and scene.tried
            and not scene.fightArtTried and now - scene.started >= 120 then
            scene.fightArtTried = true
            local fightArt = view.preloadFightArt(encounter)
            scene.fightArtReady = fightArt and (fightArt.header ~= nil or fightArt.portrait ~= nil)
        end
    end
end

local function init()
    if type(LCD_W) ~= "number" or type(LCD_H) ~= "number" or not lcd or not lcd.RGB
        or not getTime or not loadScript or not readSource then
        block("error", "A supported color EdgeTX radio is required.", 0)
        return
    end
    local now = getTime()
    lastClock = now
    local radio = loadModule("radio")
    if not radio then
        block("error", "Reinstall the Bad Reflex SD files.", now)
        return
    end
    local profile, reason, version, target = radio.detect()
    if not profile then
        ui.firmwareBlocked, ui.detectedFirmware = true, version
        block("error", reason, now)
        return
    end
    artwork = loadModule("art", target)
    local language = loadModule("locale")
    local freeMemory = not string.match(target, "%-simu$") and getAvailableMemory
    localizedLcd = language and language.display(lcd, getGeneralSettings, loadModule, freeMemory) or lcd
    local displayLcd = localizedLcd
    if LCD_W ~= 480 or LCD_H ~= 320 then
        local display = loadModule("display")
        if not display then
            block("error", "Reinstall the Bad Reflex SD files.", now)
            return
        end
        displayLcd = display.new(displayLcd, LCD_W, LCD_H)
        if not displayLcd then
            block("error", "This display is not supported.", now)
            return
        end
    end
    encoreLcd, radioProfile, radioVersion, radioInfo = displayLcd, profile, version, radio
    if not checkRf(now) then return end
    physical, modeReported = radio.sticks()
    config.x, config.y = physical[1], physical[2]
    sourceIds = {}
    for index, axis in ipairs(axes) do sourceIds[index] = radio.source(axis) end
    local switch, value
    actionSource, switch, value = radio.action(profile, version, readSource)
    actionDown = value and value > 512
    ui.confirmLabel = switch and "ENTER / " .. switch or "ENTER"
    ui.menuHint = "STICK / WHEEL   " .. ui.confirmLabel .. " - OK   RTN - BACK"
    ui.pauseHint = "STICK / WHEEL   " .. ui.confirmLabel .. " - OK   RTN - EXIT"
    menuDown, menuSide = true, true

    local saveModule = loadModule("saved-progress")
    if not saveModule then
        block("error", "Reinstall the Bad Reflex SD files.", now)
        return
    end
    progress = saveModule.open()
    if not progress or progress.status == "blocked" then
        blockProgress(now)
        return
    end
    menus = loadModule("menu-design", displayLcd, artwork)
    view = loadModule("view", displayLcd, artwork)
    if not view then
        block("error", "Reinstall the Bad Reflex SD files.", now)
        return
    end
    fight = loadModule("fight")
    story = loadModule("story", displayLcd, artwork)
    if not fight or not story then
        block("error", "Reinstall the Bad Reflex SD files.", now)
        return
    end
    ui.moreChapters = true
    loadState()
    reflectControls()
    show("title", now)
end

local function wrap(value, count)
    return (value - 1) % count + 1
end

local function eventIs(event, code)
    return code ~= nil and event == code
end

local function menuStep(value, held)
    if math.abs(value) < 0.3 then return false, 0 end
    if math.abs(value) > 0.7 and not held then
        return true, value > 0 and 1 or -1
    end
    return held, 0
end

local function menuDirections(event)
    local direction, side
    menuDown, direction = menuStep(ui.inputY, menuDown)
    menuSide, side = menuStep(ui.inputX, menuSide)
    if eventIs(event, EVT_VIRTUAL_NEXT) or eventIs(event, EVT_VIRTUAL_NEXT_REPT) then direction = 1 end
    if eventIs(event, EVT_VIRTUAL_PREV) or eventIs(event, EVT_VIRTUAL_PREV_REPT) then direction = -1 end
    if eventIs(event, EVT_VIRTUAL_NEXT_PAGE) then side = 1 end
    if eventIs(event, EVT_VIRTUAL_PREV_PAGE) then side = -1 end
    return direction, direction == 0 and side or 0
end

local function pressed(event)
    local key = eventIs(event, EVT_VIRTUAL_ENTER) or eventIs(event, EVT_ENTER_BREAK)
    local spring = false
    if actionSource then
        local value = readSource(actionSource)
        if type(value) ~= "number" then
            actionDown = nil
        elseif value <= 256 then
            actionDown = false
        elseif value > 512 then
            spring = actionDown == false
            actionDown = true
        end
    end
    return key, spring
end

local function openControls(from, now)
    ui.controlsIndex, ui.controlsStatus, controlReturn = 1, nil, from
    show("controls", now)
end

local function controlsAction(direction, now)
    local row = ui.controlsIndex
    if row == 1 then
        config.invert = not config.invert
    elseif row == 2 then
        config.deadband = wrap(config.deadband + direction, #deadbands)
    elseif row == 3 then
        local x, y = captureStickCenter()
        if not x then
            ui.controlsStatus = "Center both steering axes, then press Confirm."
            return
        end
        config.centers[config.x], config.centers[config.y] = x, y
        ui.controlsStatus = "Center captured."
    elseif row == 4 or row == 5 then
        local chosen, other = "x", "y"
        if row == 5 then chosen, other = other, chosen end
        local axis = config[chosen]
        for _ = 1, #axes - 1 do
            axis = wrap(axis + direction, #axes)
            if axis ~= config[other] and sourceIds[axis] then
                config[chosen] = axis
                break
            end
        end
        ui.controlsStatus = "Steer with the displayed sources."
    elseif row == 6 then
        show(controlReturn, now)
        return
    end
    reflectControls()
    saveState()
end

local function playStep(now, elapsed, confirm)
    if ui.reentry then
        ui.reentry = ui.reentry - elapsed
        if ui.reentry > 0 then return end
        ui.reentry = nil
        return
    end
    local attempt = ui.run
    fight.step(attempt, elapsed, ui.inputX, ui.inputY, confirm)
    cue(attempt.sound, attempt.room)
    if attempt.hit and playHaptic then playHaptic(30, 0) end
    if attempt.screen == "playing" then return end
    if attempt.screen == "cleared" then
        ui.campaignScore = ui.campaignScore + attempt.score
        ui.campaignPerfect = ui.campaignPerfect and attempt.perfect == true
        ui.reached = true
        if ui.encounter < story.count then
            saveState(chapterOneCheckpoint(ui.seed, ui.encounter + 1))
            if progress.status == "blocked" then return end
            startEncounterStory(now, ui.seed, ui.encounter + 1)
            return
        end
        ui.best, config.perfect = max(ui.best, ui.campaignScore), config.perfect or ui.campaignPerfect
        reflectControls()
        saveState(chapterOneCheckpoint(ui.seed, ui.encounter + 1))
        if progress.status == "blocked" then return end
        if story.finishFirst then
            ui.resultIndex = 1
            startStory(now, story.finishFirst, story.finishLast, ui.seed)
            return
        end
    elseif ui.campaignPerfect then
        ui.campaignPerfect = false
        saveState(chapterOneCheckpoint(ui.seed, ui.encounter))
    end
    ui.resultIndex, ui.resultSince = 1, now / 100
    show(attempt.screen, now)
end

local function drawBlocked()
    if not lcd or not lcd.drawText then return end
    -- The preflight path has no localized display or file dependencies.
    local render = (localizedLcd or lcd).drawText
    local width, height = LCD_W or 480, LCD_H or 320
    local compact = width <= 320 or height <= 240
    local margin = compact and 16 or 24
    local small, heading = SMLSIZE or 0, MIDSIZE or 0
    local color = lcd.RGB
    local ink, ice, coral = color and color(0x080B15) or 0,
        color and color(0x8FDFE8) or 0, color and color(0xFF8C9C) or 0
    if lcd.clear then lcd.clear() end
    if color and lcd.drawFilledRectangle then
        lcd.drawFilledRectangle(0, 0, width, height, ink)
        lcd.drawFilledRectangle(margin, 52, width - 2 * margin, 1, ice)
    end
    if color and lcd.drawCircle and lcd.drawLine then
        local x = width - margin - 23
        lcd.drawCircle(x - 10, 36, 6, ice)
        lcd.drawCircle(x + 10, 36, 6, ice)
        lcd.drawLine(x - 4, 45, x + 4, 45, SOLID or 0, coral)
    end
    render(margin, 12, "BAD REFLEX", ice + small)
    render(margin, 29, "THE GATE IS SEALED", ice + heading)
    render(margin, 68, ui.rfReason or "Unavailable", coral + small)
    if ui.firmwareBlocked then
        local version = ui.detectedFirmware
        render(margin, 91, version and ("Detected EdgeTX " .. version) or "Firmware could not be verified.", ice + small)
        render(margin, 114, "Update using EdgeTX Companion.", ice + small)
    elseif ui.screen == "rf" then
        render(margin, 91, "Use an RF-off game model.", ice + small)
        render(margin, 114, "Model Setup", ice + small)
        render(margin, 137, "Internal RF: Off", ice + small)
        render(margin, 160, "External RF: Off", ice + small)
    end
    render(margin, height - 34, "RTN - Exit", ice + small)
end

local function draw(now)
    if ui.screen == "story" then
        story.draw(ui.story, now)
    elseif ui.screen == "encore" then
        encore.draw(now)
    elseif ui.screen == "rf" then
        if not safetyTried then
            safetyTried = true
            safety = loadModule("safety", encoreLcd, artwork)
        end
        if safety then safety.draw(ui.rfReason) else drawBlocked() end
    elseif ui.screen == "save-block" then
        if not safetyTried then
            safetyTried = true
            safety = loadModule("safety", encoreLcd, artwork)
        end
        if safety and safety.drawSave then
            safety.drawSave(progress, ui.saveConfirm, ui.saveResetFailed, ui.confirmLabel)
        else
            ui.rfReason = "Progress could not be verified."
            drawBlocked()
        end
    elseif view and ui.screen ~= "error" then
        view.draw(ui, now / 100)
        if menus then menus.decorateMain(ui) end
    else
        drawBlocked()
    end
    nextDraw = now + 3
end

local function run(event)
    local now = getTime and getTime() or 0
    local back = eventIs(event, EVT_VIRTUAL_EXIT) or eventIs(event, EVT_EXIT_BREAK)
    local screen = ui.screen
    if eventIs(event, EVT_EXIT_LONG) then return 1 end
    if screen == "rf" or screen == "error" then
        if back then return 1 end
        if not nextDraw or (now >= nextDraw and screen == "rf" and artwork and artwork.pending()) then draw(now) end
        return 0
    end
    if screen == "save-block" then
        if back then return 1 end
        if progress and progress.canReset then
            ui.inputX, ui.inputY = centered(config.x, false), centered(config.y, true)
            local direction = menuDirections(event)
            local keyConfirm, springConfirm = pressed(event)
            if direction ~= 0 then
                ui.saveConfirm, ui.saveResetFailed, nextDraw = not ui.saveConfirm, false, nil
            elseif not ui.saveConfirm and (keyConfirm or springConfirm) then
                ui.saveConfirm, ui.saveResetFailed, nextDraw = true, false, nil
            elseif ui.saveConfirm and keyConfirm then
                if not checkRf(now) then draw(now); return 0 end
                if progress:reset() then
                    ui.saveConfirm, ui.saveResetFailed = false, false
                    ui.titleIndex = 1
                    safety, safetyTried = nil, nil
                    if artwork then artwork.reset() end
                    init()
                else
                    ui.saveConfirm, ui.saveResetFailed = false, true
                end
                nextDraw = nil
            end
        end
        if not nextDraw or (now >= nextDraw and artwork and artwork.pending()) then draw(now) end
        return 0
    end

    local elapsed = max(0, min(8, now - lastClock)) / 100
    lastClock = now
    sampleControls()
    local direction, side = menuDirections(event)
    local keyConfirm, springConfirm = pressed(event)
    local confirm = keyConfirm or springConfirm
    if (confirm or now >= nextRfCheck) and not checkRf(now) then
        draw(now)
        return 0
    end

    if screen == "encore" then
        if encore.run({ now = now, dt = elapsed, back = back, confirm = confirm,
            direction = direction, confirmLabel = ui.confirmLabel, x = ui.inputX, y = ui.inputY,
            seed = now % 10000 + 7919 }) then show("title", now) end
    elseif back then
        if screen == "playing" then
            ui.pauseIndex = 1
            menuDown, menuSide = true, true
            show("paused", now)
        elseif screen == "controls" then show(controlReturn, now)
        elseif screen == "credits" or screen == "story" or screen == "dead" or screen == "cleared" then show("title", now)
        else return 1 end
    elseif screen == "playing" then
        playStep(now, elapsed, confirm)
    elseif screen == "story" then
        stepStory(now)
    else
        if screen == "title" then
            ui.titleIndex = wrap(ui.titleIndex + direction, 5)
            if not titleClick and now >= ui.titleClock + 155 then
                cue("click")
                titleClick = true
            end
            if confirm then
                if ui.titleIndex == 1 then
                    openChapterOne(now)
                elseif ui.titleIndex == 2 then openControls("title", now)
                elseif ui.titleIndex == 3 then show("credits", now)
                elseif ui.titleIndex == 4 then openEncore(now)
                else return 1 end
            end
        elseif screen == "credits" then
            if confirm then show("title", now) end
        elseif screen == "controls" then
            ui.controlsIndex = wrap(ui.controlsIndex + direction, 6)
            if confirm or (side ~= 0 and ui.controlsIndex ~= 3 and ui.controlsIndex ~= 6) then
                controlsAction(side ~= 0 and side or 1, now)
            end
        elseif screen == "paused" then
            ui.pauseIndex = wrap(ui.pauseIndex + direction, 4)
            if confirm then
                if ui.pauseIndex == 1 then
                    if checkRf(now) then
                        ui.reentry = 0.6
                        show("playing", now)
                    end
                elseif ui.pauseIndex == 2 then openControls("paused", now)
                elseif ui.pauseIndex == 3 then show("title", now)
                else return 1 end
            end
        elseif screen == "cleared" and ui.drawEnding then
            ui.resultIndex = wrap(ui.resultIndex + direction + side, #chapterOneActions)
            if confirm then
                if ui.resultIndex == 1 then openEncore(now, 2)
                elseif ui.resultIndex == 4 then show("title", now)
                else newStory(now, ui.resultIndex == 2 and ui.seed or nil) end
            end
        elseif screen == "dead" or screen == "cleared" then
            ui.resultIndex = wrap(ui.resultIndex + direction + side, 3)
            if confirm then
                if ui.resultIndex == 3 then show("title", now)
                elseif screen == "dead" and ui.resultIndex == 1 then startFight(now, ui.seed, ui.encounter)
                else newStory(now, ui.resultIndex == 1 and ui.seed or nil) end
            end
        end
    end

    if progress.status == "blocked" and ui.screen ~= "rf" then blockProgress(now) end
    if not nextDraw or now >= nextDraw then draw(now) end
    return 0
end

return { init = init, run = run }

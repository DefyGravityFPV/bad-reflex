local lcd, game, stage, switches, play, endings, progress, menus = ...
if not progress then return end

local mode = {}
local bossCount = game.bossCount
local chapterNames = { [2] = "The Hour That Wouldn't End", [3] = "The City Inside the Fuse" }
local selectRows = { chapterNames[2], chapterNames[3], "Signal Controls", "Back to Title" }
local selectPrefixes = { "02", "03", "", "" }
local chapterTwoActions, returnActions = { "Chapter 3", "Chapter Select" }, { "Chapter Select" }
local small, medium, bold = SMLSIZE or 0, MIDSIZE or 0, BOLD or 0
local ink, panel = lcd.RGB(0x090C16), lcd.RGB(0x141B2B)
local muted, cream, ice, amber = lcd.RGB(0xA8BACF), lcd.RGB(0xF5EBDB), lcd.RGB(0x7EEADF), lcd.RGB(0xECCD89)
local state = { screen = "select", selected = 1 }
local bank, run, card, prepared
local chapter, boss, seed, openedAt, cardHold

local function storeCheckpoint()
    local previous = progress.data[chapter]
    if previous and previous.seed == seed and previous.boss == boss and previous.score == bank then
        state.saveWarning = nil
        return
    end
    if progress:commit(chapter, { seed = seed, boss = boss, score = bank }) then
        state.saveWarning = nil
    else
        state.saveWarning = "SD checkpoint unavailable. Progress stays in this session."
    end
end

local function go(screen)
    state.screen, state.selected, state.message = screen, 1, nil
end

local function wrapping(direction, size)
    state.selected = (state.selected + direction - 1) % size + 1
end

local function completionActions()
    if endings and chapter == 2 and progress:chapterUnlocked(3) then return chapterTwoActions end
    return returnActions
end

local function openCard(now, index)
    stage.releaseArt()
    card, openedAt = stage.scene(chapter, index), now
    cardHold = index == 1 and 500 or 600
    prepared = nil
    go("story")
    play(card.sound)
end

local function openFight()
    stage.releaseArt()
    run = prepared or game.new(chapter, boss, seed)
    prepared = nil
    switches:prime()
    go("battle")
end

local function openCheck(input, practice)
    if not switches then state.message = "Four maintained switches required."; return end
    if not practice then
        local selected = state.selected + 1
        if not progress:chapterUnlocked(selected) then return end
        chapter, boss, bank, seed = selected, 1, 0, input.seed
        local saved = progress.data[chapter]
        if saved and saved.boss <= bossCount then boss, bank, seed = saved.boss, saved.score, saved.seed end
    end
    state.practice = practice
    state.tuning = game.newTuning()
    go("check")
end

function mode.enter(startingChapter)
    go("select")
    if chapterNames[startingChapter] and progress:chapterUnlocked(startingChapter) then
        state.selected = startingChapter - 1
    end
end

function mode.run(input)
    local screen = state.screen
    local now = input.now
    state.confirmLabel = input.confirmLabel
    if input.back then
        if screen == "select" then stage.releaseArt(); return true end
        if screen == "battle" then go("pause"); return end
        stage.releaseArt()
        go("select")
        if screen == "check" and state.practice then state.selected = 3
        elseif chapter then state.selected = chapter - 1 end
        return
    end
    if screen == "select" then
        wrapping(input.direction, #selectRows)
        if input.direction ~= 0 then state.message = nil end
        if input.confirm then
            if state.selected == 4 then return true end
            openCheck(input, state.selected == 3)
        end
    elseif screen == "check" then
        local tuning = state.tuning
        local lane = game.tune(tuning, switches, now, 45)
        if lane then play("encore-lane-" .. lane) end
        if not state.practice and (input.confirm or tuning.readyAt and now >= tuning.readyAt) then
            storeCheckpoint()
            openCard(now, boss)
        end
    elseif screen == "story" then
        if now - openedAt >= cardHold then
            if boss <= bossCount then openFight()
            else
                go("complete")
                play("encore-finish-" .. chapter)
            end
        elseif boss <= bossCount and not prepared and now - openedAt >= 85 then
            prepared = game.new(chapter, boss, seed)
        end
    elseif screen == "battle" then
        local lane = switches:poll()
        game.step(run, input.dt, { x = input.x, y = input.y, lane = lane })
        if lane then play("encore-lane-" .. lane)
        elseif run.sound and run.sound ~= "beat" then play("encore-" .. run.sound) end
        if run.screen == "cleared" then
            bank = bank + run.score
            boss = boss + 1
            storeCheckpoint()
            openCard(now, boss)
        elseif run.screen == "dead" then go("loss") end
    elseif screen == "pause" then
        if input.confirm then
            switches:prime()
            go("battle")
        end
    elseif screen == "loss" then
        if input.confirm then openFight() end
    elseif screen == "complete" then
        local actions = completionActions()
        wrapping(input.direction, #actions)
        if input.confirm then
            stage.releaseArt()
            local nextChapter = actions[state.selected] == "Chapter 3"
            go("select")
            state.selected = nextChapter and 2 or chapter - 1
        end
    end
end

local function text(x, y, message, color, font, width)
    local style = font or small
    if lcd.sizeText and lcd.sizeText(message, style) > (width or 425) then style = small end
    lcd.drawText(x, y, message, color + style)
end

local function frame(tag, heading)
    if menus then return menus.panel(tag, heading) end
    lcd.drawFilledRectangle(0, 0, 480, 320, ink)
    lcd.drawFilledRectangle(15, 15, 450, 290, panel)
    lcd.drawRectangle(15, 15, 450, 290, ice)
    lcd.drawFilledRectangle(15, 15, 62, 3, ice)
    text(32, 30, tag, ice, small)
    text(31, 52, heading, cream, medium)
end

local function rows(items, prefixes)
    if prefixes and menus then
        menus.chapterArt()
        for index, name in ipairs(items) do
            local locked = index <= 2 and not progress:chapterUnlocked(index + 1)
            menus.chapterRow(index, name, prefixes[index], index == state.selected, locked)
        end
        return
    end
    for index, name in ipairs(items) do
        local y = 101 + (index - 1) * 33
        local focused = index == state.selected
        if menus then
            menus.option(29, y - 4, 422, name, focused)
        elseif focused then
            lcd.drawFilledRectangle(29, y - 4, 422, 28, ink)
            lcd.drawFilledRectangle(29, y - 4, 3, 28, amber)
        end
        if not menus then
            if prefixes and prefixes[index] then text(40, y, prefixes[index], ice, bold, 42) end
            local locked = prefixes and index <= 2 and not progress:chapterUnlocked(index + 1)
            text(prefixes and 77 or 43, y, name, focused and cream or muted, bold, locked and 290 or 353)
            if locked then text(382, y + 2, "LOCKED", amber, small, 61) end
        end
    end
end

local function footer(default)
    local message = state.message or state.saveWarning
    if message then text(33, 252, message, amber) end
    text(33, 279, default, ice)
end

local function drawTuning(confirm)
    local tuning = state.tuning
    if not stage.tuningBackdrop or not stage.tuningBackdrop() then
        lcd.drawFilledRectangle(0, 0, 480, 320, panel)
        lcd.drawRectangle(17, 18, 446, 279, ice)
    end
    lcd.drawFilledRectangle(18, 19, 286, 94, ink)
    lcd.drawFilledRectangle(18, 19, 3, 94, ice)
    text(32, 28, state.practice and "SIGNAL CONTROLS" or "CHECK THE SIGNALS", ice, small, 258)
    text(31, 49, "UNDERTONE LOCK", cream, medium, 258)
    text(32, 77, "A hand wakes the lock.", cream, small, 258)
    text(32, 94, "A song opens it.", muted, small, 258)
    local nextLane = tuning.nextLane
    for lane, label in ipairs(switches.labels) do
        local x = 34 + (lane - 1) * 103
        local ready = lane < nextLane or lane == tuning.raise
        if menus then
            menus.lane(x, lane, label, ready)
        else
            lcd.drawFilledRectangle(x, 130, 93, 64, ink)
            lcd.drawRectangle(x, 130, 93, 64, ready and ice or muted)
            text(x + 11, 138, tostring(lane), ready and ice or amber, medium, 70)
            text(x + 11, 170, label, cream, small, 75)
        end
        if lane == nextLane then lcd.drawRectangle(x - 2, 128, 97, 70, amber) end
    end
    local prompt, tip = game.tuningPrompt(tuning), tuning.tip
    lcd.drawFilledRectangle(21, 211, 438, 83, ink)
    lcd.drawFilledRectangle(21, 211, 3, 83, ice)
    text(33, 222, prompt, cream, medium)
    if tip then text(33, 253, tip, amber) end
    local back = "RTN / CHAPTER SELECT"
    if not state.practice then
        local skip = "SKIP TUNING"
        if lcd.translate then
            skip = lcd.translate(skip) or skip
            back = lcd.translate(back) or back
        end
        back = confirm .. " / " .. skip .. "     " .. back
    end
    text(33, 274, back, ice, small)
end

function mode.draw(now)
    local screen = state.screen
    local confirm = state.confirmLabel or "ENTER"
    local menuHint = "STICK / WHEEL   " .. confirm .. " - OK   RTN - BACK"
    if menus and screen ~= "select" then menus.releaseChapter() end
    if screen == "battle" then
        stage.drawBattle(game.observe(run), switches.labels)
    elseif screen == "story" then
        stage.drawScene(card, (now - openedAt) / 100, cardHold / 100)
    elseif screen == "select" then
        frame("BAD REFLEX", "CHAPTER SELECT")
        rows(selectRows, selectPrefixes)
        local selected = state.selected + 1
        local locked = chapterNames[selected] and not progress:chapterUnlocked(selected)
        local detail = switches and "DOWN TO PLAY / UP TO REARM" or "Four maintained switches required."
        if locked then
            detail = "Finish Chapter " .. (selected - 1) .. " to unlock."
        elseif chapterNames[selected] then
            local saved = progress.data[selected]
            if saved then
                detail = saved.boss <= bossCount and string.format("RESUME BOSS %02d OF %02d", saved.boss, bossCount)
                    or "CLEARED  /  ENTER TO REPLAY"
            end
        end
        if menus then
            menus.line(34, 237, detail, locked and amber or muted, small, 275)
        else
            text(34, 239, detail, locked and amber or muted)
        end
        footer(locked and "STICK / WHEEL   RTN - BACK" or menuHint)
    elseif screen == "check" then
        drawTuning(confirm)
    elseif screen == "pause" then
        frame("BAD REFLEX / PAUSE", chapterNames[chapter])
        text(33, 117, "The pattern is held on this beat.", cream, bold)
        text(33, 154, "Raise the switches fully before resuming.", muted)
        footer(confirm .. " / RESUME     RTN / CHAPTER SELECT")
    elseif screen == "loss" then
        frame("BAD REFLEX / THE PATTERN REMEMBERS", "OUT OF HITS")
        text(33, 115, "Retry this boss with the same sequence.", cream, bold)
        text(33, 155, "EARLIER BOSSES BANKED  /  " .. bank, ice)
        footer(confirm .. " / RETRY BOSS     RTN / CHAPTER SELECT")
    elseif endings then
        endings.draw(chapter, bank, completionActions(), state.selected)
    else
        frame("BAD REFLEX / CHAPTER " .. chapter, "CHAPTER COMPLETE")
        text(33, 113, chapterNames[chapter], cream, medium)
        text(33, 155, bossCount .. " BOSSES CLEARED  /  " .. bank .. " POINTS", ice, bold)
        footer("ENTER / CHAPTER SELECT     RTN / CHAPTER SELECT")
    end
end

return mode

return function(game, makeStage, signal, makeEndings, makeRenderer, version)
    local lanes = { "I", "II", "III", "IV" }
    local laneColors = { 0xFED27E, 0x83F2E0, 0xFAA3DC, 0xC9BDFF }
    local laneShade = { 0x2E2125, 0x172C35, 0x2E2139, 0x232743 }
    local continuation = { [2] = { "THE CITY INSIDE THE FUSE" }, [3] = { "BAD REFLEX COMPLETE" } }

    local function new(host, seed, checkpoint)
        local chapter = checkpoint and checkpoint.chapter == 3 and 3 or 2
        local boss = math.max(1, math.min(game.bossCount, math.tointeger(checkpoint and checkpoint.boss) or 1))
        local bank = math.max(0, math.min(1000000, math.tointeger(checkpoint and checkpoint.score) or 0))
        local completed, score = (chapter - 1) * game.bossCount + boss - 1, bank
        local phase, ticks, run, card, lastLane = "check", 0
        local checked, checkedCount, readyAt = {}, 0
        local layout = signal.new({ mode = "stick" })
        local authoredLabels
        local tuning = game.newTuning()
        local switches = {
            isUp = function(self, lane)
                local value = self.labels.positions[lane]
                return type(value) == "number" and value <= -0.55
            end,
            prime = function() end,
            poll = function(self) return self.lane end,
        }

        local environment = makeRenderer(host)
        local lcd = environment.lcd
        local rgb, text = lcd.RGB, lcd.drawText
        local fill, rect = lcd.drawFilledRectangle, lcd.drawRectangle
        local circle, disk = lcd.drawCircle, lcd.drawFilledCircle
        local small, medium, bold = environment.SMLSIZE, environment.MIDSIZE, environment.BOLD
        local dark, panel, lilac = rgb(0x08091A), rgb(0x191E31), rgb(0xC9BDFF)
        local paper, mist = rgb(0xFFF1E0), rgb(0xD0CCDC)
        local metal, seam = rgb(0x20263C), rgb(0x455270)
        local highlight = rgb(chapter == 2 and 0xFED27E or 0x83F2E0)
        local function line(x, y, x2, y2, color)
            lcd.drawLine(x, y, x2, y2, environment.SOLID, color)
        end

        environment.ipairs = ipairs
        lcd.encorePicture = host.bitmap or function() return false end
        lcd.encoreBackdrop = host.backdrop
        environment.Bitmap = { open = function(path)
            if host.bitmap then return string.match(path, "/(encore%-head%-[a-z0-9-]+)%.bmp$") end
        end }
        function lcd.drawBitmap(key, x, y)
            if host.bitmap(key, x, y) then return end
            -- Only one actual bitmap is requested per frame. Keep the header useful if the host declines it.
            rect(x + 5, y + 3, 158, 47, lilac)
            lcd.drawCircle(x + 84, y + 26, 15, lilac)
            lcd.drawFilledTriangle(x + 70, y + 32, x + 84, y + 12, x + 98, y + 32, lilac)
            lcd.drawFilledCircle(x + 84, y + 26, 3, dark)
        end
        function lcd.drawText(x, y, value, flags)
            if value == "ENTER / CONFIRM     RTN / BACK" then
                value = "BACK TO LEAVE"
            elseif value == "Keep the switches still. Your turn comes next." then
                value = "Keep the controls still. Your turn comes next."
            elseif value == "REST BEAT / LEAVE THE SWITCHES STILL" then
                value = "REST BEAT / LEAVE THE CONTROLS STILL"
            elseif value == "This beat needs no switch." then
                value = "This beat needs no signal."
            elseif value == "Steer through the gap. Flip from the blue ring." then
                value = "Steer through the gap. Signal from the blue ring."
            elseif value == "One switch. Either direction." then
                value = "Send the marked signal once."
            elseif value == "Park in the keyhole. Center your stick, then flip." then
                value = "Park in the keyhole. Release steering, then signal."
            elseif value == "Touch the first blue mark. Save the switch for the next one." then
                value = "Touch the first blue mark. Save the signal for the next one."
            elseif authoredLabels then
                if string.sub(value, 1, 5) == "FLIP " then
                    value = "PRESS " .. string.sub(value, 6)
                elseif value == "Move the switch once, then wait." then
                    value = "Press once, then wait."
                elseif value == "Return the lever to center after the note." then
                    value = "Return the lever to center to rearm it."
                end
            end
            text(x, y, value, flags)
        end

        local stage, endings = makeStage(environment), makeEndings(environment)

        local function play(key)
            if key and host.play then host.play(key) end
        end

        local function beginStory()
            stage.releaseArt()
            phase, ticks, run = "story", 0, nil
            card, lastLane = stage.scene(chapter, boss), nil
        end

        if boss > 1 then beginStory() end

        local function step(_, dt, input)
            if phase == "dead" or phase == "cleared" then return completed, score, true end
            if dt <= 0 then return completed, score, false end
            authoredLabels = host.signalLabels and host.signalLabels() or nil
            local radio = authoredLabels and authoredLabels.downOnly
            local spareLane = not radio and layout:poll(input.auxX, input.auxY)
            local explicitLane = math.tointeger(input.lane) or 0
            local lane = explicitLane >= 1 and explicitLane <= 4 and explicitLane or spareLane
            ticks = ticks + 1

            if phase == "check" then
                if radio and authoredLabels.positions then
                    switches.labels, switches.lane = authoredLabels, lane
                    local note = game.tune(tuning, switches, ticks, 27)
                    if note then play("encore-lane-" .. note) end
                    if input.action or tuning.readyAt and ticks >= tuning.readyAt then beginStory() end
                elseif not radio and lane and not checked[lane] then
                    checked[lane] = true
                    checkedCount = checkedCount + 1
                    play("encore-lane-" .. lane)
                    if checkedCount == 4 then readyAt = ticks + 27 end
                end
                if not radio and (input.action or readyAt and ticks >= readyAt) then beginStory() end
            elseif phase == "story" then
                if ticks == 1 then play(card.sound) end
                if ticks >= (boss == 1 and 300 or 360) then
                    stage.releaseArt()
                    if boss <= game.bossCount then
                        phase, ticks = "battle", 0
                        run = game.new(chapter, boss, seed)
                        layout:prime(input.auxX, input.auxY)
                    else
                        phase, ticks = "ending", 0
                        play("encore-finish-" .. chapter)
                    end
                end
            elseif phase == "ending" then
                if ticks >= 120 then phase = "cleared" end
            else
                if lane then lastLane = lane end
                game.step(run, dt, { x = input.x, y = input.y, lane = lane })
                if radio and lane then play("encore-lane-" .. lane)
                elseif run.sound == "beat" then
                    if not radio then play("encore-lane-" .. (run.lastLane or lastLane or 1)) end
                elseif run.sound then play("encore-" .. run.sound) end
                score = bank + run.score
                if run.screen == "cleared" then
                    bank, boss = score, boss + 1
                    completed = completed + 1
                    beginStory()
                elseif run.screen == "dead" then
                    score, phase = bank, "dead"
                end
            end
            return completed, score, phase == "cleared" or phase == "dead"
        end

        local function drawCheck(labels)
            local radio = authoredLabels and authoredLabels.downOnly
            if not (host.backdrop and host.backdrop(radio and "undertone-lock" or "signal-hall")) then
                fill(0, 0, 480, 320, dark)
                fill(0, 0, 480, 134, panel)
                for i = 0, 5 do
                    local x = i * 83
                    local ridge = 93 + i % 3 * 8
                    line(x, ridge, x + 64, ridge, seam)
                    fill(x + 43, ridge, 2, 131 - ridge, seam)
                end
                fill(303, 32, 156, 85, metal)
                local key = chapter == 2 and "encore-bellmouth" or "encore-teeth"
                if not lcd.encorePicture(key, 303, 38) then
                    stage.signalMark(chapter == 2 and 3 or 2, 381, 73, 22, highlight)
                    circle(381, 73, 31, seam)
                end
                fill(303, 113, 156, 4, highlight)
            end
            fill(0, 0, 480, 27, dark)
            fill(0, 26, 480, 1, seam)
            fill(17, 6, 3, 12, highlight)
            text(27, 7, string.format("CHAPTER %02d / %s", chapter, stage.title(chapter)), mist + small)
            fill(17, 43, 268, 73, dark)
            fill(17, 43, 4, 73, highlight)
            text(29, 51, radio and "UNDERTONE LOCK" or "CHECK THE SIGNALS", paper + medium)
            text(30, 82, radio and "A hand wakes the lock." or "Try each of the four signals.", mist + small)
            text(30, 98, radio and "A song opens it." or "They light up when heard.", mist + small)

            fill(13, 131, 454, 105, metal)
            fill(15, 134, 450, 98, dark)
            local nextLane = radio and tuning.nextLane
            for lane = 1, 4 do
                local x, color = 20 + (lane - 1) * 112, rgb(laneColors[lane])
                local heard = nextLane and (lane < nextLane or lane == tuning.raise) or checked[lane]
                fill(x, 138, 104, 90, rgb(laneShade[lane]))
                fill(x, 138, 104, (heard or lane == nextLane) and 4 or 2, (heard or lane == nextLane) and color or seam)
                text(x + 8, 147, lanes[lane], color + small)
                stage.signalMark(lane, x + 84, 157, 9, color)
                text(x + 8, 175, labels[lane], paper + bold)
                fill(x + 7, 196, 90, 1, seam)
                disk(x + 13, 213, 4, heard and color or seam)
                text(x + 25, 207, heard and "HEARD" or "WAITING", heard and paper + small or mist + small)
            end
            local tip = authoredLabels and "Release each control after its signal."
                or "Nudge the spare stick. Center it between signals."
            if radio then
                tip = not authoredLabels.positions and "Four maintained switches required."
                    or game.tuningPrompt(tuning)
            elseif authoredLabels and string.match(labels[1], "^S%u %u+$") then
                tip = "Return each switch to center after its signal."
            elseif not authoredLabels and layout.centeredY == false then
                tip = "Center the spare stick vertically to arm its notes."
            end
            fill(0, 244, 480, 76, dark)
            fill(18, 246, 444, 43, panel)
            fill(18, 246, 3, 43, highlight)
            text(28, 251, not radio and checkedCount == 4 and "ALL SIGNALS HEARD" or tip, highlight + small)
            local tip2 = radio and (tuning.tip or "") or chapter == 2 and "Wait for the marked cue before playing a signal."
                or "Use your movement controls to steer while you answer."
            text(28, 268, tip2, mist + small)
            fill(18, 293, 444, 1, seam)
            text(28, 298, radio and (authoredLabels.positions and "ACTION TO SKIP TUNING" or "") or "ACTION TO START", paper + small)
            text(352, 298, "BACK TO LEAVE", mist + small)
        end

        local function draw()
            authoredLabels = host.signalLabels and host.signalLabels() or nil
            local labels = authoredLabels or layout.labels
            if phase == "check" then
                drawCheck(labels)
            elseif phase == "story" then
                stage.drawScene(card, ticks / 60, boss == 1 and 5 or 6)
            elseif phase == "ending" or phase == "cleared" then
                endings.draw(chapter, score, continuation[chapter], 1)
            else
                stage.drawBattle(game.observe(run), labels)
                if phase == "dead" then
                    local rose = rgb(0xFF839F)
                    fill(51, 90, 378, 133, dark)
                    fill(51, 90, 378, 4, rose)
                    fill(51, 219, 378, 4, seam)
                    fill(61, 100, 358, 28, panel)
                    text(71, 108, "CHECKPOINT HELD", rose + small)
                    text(71, 137, "THE SIGNAL WENT DARK", paper + medium)
                    text(71, 181, "The arcade keeps your last cleared encounter.", mist + small)
                    for lane = 1, 4 do stage.signalMark(lane, 342 + lane * 13, 113, 4, seam) end
                end
            end
        end

        local function observe()
            if phase == "battle" then return game.observe(run), phase end
            return nil, phase
        end

        return { step = step, draw = draw, observe = observe }
    end

    return { api = 1, id = "bad-reflex", version = version, chapters = { 2, 3 }, new = new }
end

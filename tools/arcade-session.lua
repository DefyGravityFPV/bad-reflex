local cues = {
    wing = "pattern",
    volley = "pattern",
    dart = "pattern",
    rail = "guard",
    ["socket-ready"] = "beam",
    beam = "beam",
    socket = "beam",
    impact = "hit",
    clear = "clear",
}

return function(fight, createRenderer, version)
    local function new(host, seed, checkpoint)
        local view, story = createRenderer(host)
        local campaign = checkpoint and checkpoint.chapter == 1
        local encounter = campaign and math.max(1, math.min(story.count, math.tointeger(checkpoint.boss) or 1)) or 1
        local bankedScore = encounter > 1 and math.max(0, math.min(1000000, math.tointeger(checkpoint.score) or 0)) or 0
        local state = {
            arcade = true, campaignPerfect = true, campaignScore = bankedScore,
            best = host.bestScore or 0, steerLabel = "STICK / KEYS"
        }
        local frames, now, completed = 0, 0, encounter - 1
        local score, finished = bankedScore, false
        local scene, ending

        local function play(key)
            if key and host.play then host.play(key) end
        end

        local function beginStory(first, last, final, shortOpening)
            if not final then state.run = nil end
            if view.releaseArt then view.releaseArt() end
            scene, ending = story.new(first, last, now, shortOpening), final
            state.screen = "story"
            if frames > 0 then play(story.clip(scene)) end
        end

        local function beginEncounterStory()
            local first, last = story.rangeFor(encounter)
            beginStory(first, last, false, campaign and encounter == 1)
        end

        beginEncounterStory()

        local function finish(screen)
            finished = true
            state.screen, state.resultSince = screen, now / 100
            state.best, state.campaignScore = math.max(state.best, score), score
            if screen == "dead" then state.campaignPerfect = false end
        end

        local function step(_, dt, input)
            if finished then return completed, score, true end
            frames = frames + 1
            -- The host delivers 60 steps per second. Production stories use centiseconds.
            now = math.floor(frames * 5 / 3)
            if scene then
                if frames == 1 then play(story.clip(scene)) end
                local done, changed = story.step(scene, now)
                if done then
                    scene = nil
                    if ending then finish("cleared")
                    else
                        state.screen, state.encounter = "playing", encounter
                        state.chapter = story.chapterFor(encounter)
                        state.chapterSeed = story.seed(seed, encounter)
                        state.run = fight.new(state.chapterSeed, encounter, campaign)
                    end
                elseif changed then
                    play(story.clip(scene))
                end
                return completed, score, finished
            end

            local run = state.run
            fight.step(run, dt, input.x, input.y, input.action)
            if run.sound == "pattern" or run.sound == "practice" then
                play("voice-" .. run.room.kind)
            else
                play(cues[run.sound])
            end
            score = bankedScore + run.score
            if run.screen == "cleared" then
                completed = encounter
                bankedScore, state.campaignScore = score, score
                state.campaignPerfect = state.campaignPerfect and run.perfect
                if encounter < story.count then
                    encounter = encounter + 1
                    beginEncounterStory()
                elseif story.finishFirst then
                    beginStory(story.finishFirst, story.finishLast, true)
                else finish("cleared") end
            elseif run.screen == "dead" then
                finish("dead")
            end
            return completed, score, finished
        end

        local function draw()
            if scene then story.draw(scene, now)
            else view.draw(state, now / 100) end
        end

        return { step = step, draw = draw }
    end

    return {
        api = 1, id = "bad-reflex", version = version, new = new,
        credits = { title = "Bad Reflex", creator = "DefyGravityFPV / Variable Gravity",
            text = "Based on Bad Reflex, created by DefyGravityFPV / Variable Gravity." },
    }
end

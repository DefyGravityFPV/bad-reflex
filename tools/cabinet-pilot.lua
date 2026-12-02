-- The developer host supplies the same route used by the replay tests.
local drive, sourceHash, seed, sampleHz, maxSeconds = ...

local function observeSession(run)
    assert(type(run) == "table" and type(run.step) == "function", "Expected a Bad Reflex cabinet session.")
    local reader = debug and debug.getupvalue
    assert(type(reader) == "function", "Bad Reflex pilot requires the desktop developer Lua debug library.")
    local index = 1
    while true do
        local name, value = reader(run.step, index)
        if not name then break end
        if name == "state" and type(value) == "table" and value.arcade == true then return value end
        index = index + 1
    end
    error("The live cabinet session does not match this Bad Reflex pilot.")
end

return {
    api = 1,
    id = "bad-reflex",
    source_sha256 = sourceHash,
    seed = seed,
    sample_hz = sampleHz,
    max_seconds = maxSeconds,
    new = function(run, _)
        local state = observeSession(run)
        return function(dt)
            local fight = state.run
            local x, y = 0, 0
            if fight and state.screen == "playing" then
                x, y = drive(fight, dt)
            end
            return { x = x, y = y, throttle = 0.5, action = false }
        end
    end,
}

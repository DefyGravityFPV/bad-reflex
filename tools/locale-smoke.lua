-- Keep the selected catalog and font path usable on the EdgeTX Lua surface.
local disk = io
local root = "sd/SCRIPTS/BadReflex/"
local locale = dofile(root .. "locale.lua")
local catalog = dofile(root .. "locale-catalog.lua")
local display = dofile(root .. "display.lua")
local variants = {
    de = "de-DE", es = "es-MX", fr = "FR", it = "it-IT", jp = "ja-JP", ko = "KO",
    pl = "PL", pt = "pt-BR", ru = "RU", uk = "uk-UA", cn = "zh-Hans-SG", tw = "zh-Hant-HK",
}
local cases = {
    ["Finish Chapter 1 to unlock."] = { "Finish Chapter {1} to unlock.", "1" },
    ["RESUME BOSS 02 OF 09"] = { "RESUME BOSS %02d OF %02d", "02", "09" },
    ["CHAPTER 2 / THE BELLMOUTH"] = { "CHAPTER %d / %s", "2", "THE BELLMOUTH" },
    ["UP 1/2 IN 1.0s / Line up with the marked gap."] =
        { "{1} {2}/2 IN {3} / Line up with the marked gap.", "UP", "1", "1.0s" },
    ["SLIT WILL MOVE / Line up with the opening."] =
        { "{1} WILL MOVE / Line up with the opening.", "SLIT" },
    ["18 BOSSES CLEARED  /  1600 POINTS"] = { "{1} BOSSES CLEARED  /  {2} POINTS", "18", "1600" },
    ["HOLD THE MARKED CENTER / ATTACK IN 0.4s"] =
        { "{1} / ATTACK IN {2}", "HOLD THE MARKED CENTER", "0.4s" },
    ["WHEEL - CHOOSE   ENTER / SF - CONFIRM"] = { "WHEEL - CHOOSE   {1} - CONFIRM", "ENTER / SF" },
    ["MOVE SH DOWN NOW"] = { "MOVE {1} {2} NOW", "SH", "DOWN" },
    ["STICK / WHEEL   ENTER / SF - OK   RTN - BACK"] =
        { "STICK / WHEEL   {1} - OK   RTN - BACK", "ENTER / SF" },
    ["ENTER / SF - Review reset"] = { "{1} - Review reset", "ENTER / SF" },
}
local required = {
    "Start Chapter 1", "Resume Chapter 1", "LOCKED", "Progress could not be verified.",
    "RF state could not be verified.", "RTN - Exit", "Enter the lit circle and stay to charge.",
    "HOLD STILL / LET THE SILENCE PASS", "STEER TO THE BLUE RING", "THE LIGHT STAYS ON",
    "Center the other stick vertically.", "Verified backup available.",
}
local width, height, retained, fileRead = 480, 320, nil, 0
local lastText
local chip = setmetatable({
    drawText = function(_, _, value) lastText = value end,
    drawBitmapPattern = function(mask, x, y)
        local w, h = string.unpack("<I2I2", mask)
        assert(#mask == 4 + w * h and string.find(mask, "\255", 5, true))
        assert(x >= 0 and y >= 0 and x + w <= width and y + h <= height)
        retained = mask
    end,
    sizeText = function(value, flags)
        local h = (flags or 0) & 2 ~= 0 and 20 or 12
        return #value * (h // 2), h
    end,
}, { __index = function() return function() end end })
SMLSIZE, MIDSIZE, BOLD = 1, 2, 4

local function loadModule(name) return dofile(root .. name .. ".lua") end
local function readSettings(language, voice)
    return function() return { language = language, voice = voice } end
end
local function enough() return 384 * 1024 end
local brokenFile
io = {
    open = function(path)
        fileRead = fileRead + 1
        if brokenFile == "catalog" and string.match(path, "%.brl$") then
            return disk.open(root .. "locales/cn.bin", "rb")
        end
        if brokenFile == "missing font" and string.match(path, "%.bin$") then return end
        return disk.open("sd" .. path, "rb")
    end,
    read = function(handle, count) return handle:read(count) end,
    close = function(handle) handle:close() end,
}

assert(locale.detect(nil) == "en")
assert(locale.detect(function() error("unavailable") end) == "en")
assert(locale.detect(readSettings("EN", "CN")) == "en", "Voice pack must not select written copy.")
assert(locale.detect(readSettings("unknown", "JP")) == "en")
assert(locale.detect(readSettings("  CN ")) == "cn" and locale.detect(readSettings("TW")) == "tw")
assert(locale.detect(readSettings("ua")) == "uk" and locale.detect(readSettings(" UA-ua ")) == "uk")
assert(locale.detect(readSettings("en", "ua")) == "en", "Voice pack must not select Ukrainian text.")
local tested = 0
for code, alias in pairs(variants) do
    tested = tested + 1
    assert(locale.detect(readSettings(alias)) == code)
    local path = "locales/" .. code
    local phrases = assert(catalog.open("/SCRIPTS/BadReflex/" .. path .. ".brl"))
    local authored = loadfile(root .. path .. ".lua")
    if authored then
        local file = assert(disk.open(root .. path .. ".bin", "rb"))
        local font = file:read("*a")
        file:close()
        assert(string.sub(font, 1, 4) == "BRF1")
        local count = string.unpack("<I2", font, 5)
        assert(#font == 6 + count * 45)
        local glyphs = {}
        for position = 7, #font, 45 do glyphs[string.unpack("<I4", font, position)] = true end
        for key, text in pairs(authored()) do
            assert(phrases[key] == text and utf8.len(text), code .. " / stale or damaged key: " .. key)
            for _, codepoint in utf8.codes(text) do
                assert(glyphs[codepoint], code .. " / missing glyph for: " .. key)
            end
        end
    end
    for _, key in ipairs(required) do
        assert(phrases[key] and phrases[key] ~= key, code .. " / " .. key)
    end
    local translate = locale.translator(phrases)
    for value, case in pairs(cases) do
        local expected = string.gsub(assert(phrases[case[1]], code .. " / " .. case[1]), "{(%d)}", function(i)
            local word = assert(case[tonumber(i) + 1])
            return phrases[word] or word
        end)
        assert(translate(value) == expected, code .. " / " .. value)
    end
    local localized = locale.display(chip, readSettings(alias), loadModule, enough)
    assert(localized ~= chip, code .. " / selected catalog and font")
    local selected = localized.translate("Start Chapter 1")
    assert(selected == phrases["Start Chapter 1"])
end
local noLoad = function() error("Low memory or English should skip catalog I/O.") end
assert(locale.display(chip, readSettings("TW"), noLoad, function() return 180 * 1024 end) == chip)
assert(locale.display(chip, readSettings("en", "TW"), noLoad, enough) == chip)
assert(locale.display(chip, readSettings("TW"), function() end, enough) == chip)
for _, invalid in ipairs({ "catalog", "missing font" }) do
    brokenFile = invalid
    assert(locale.display(chip, readSettings("TW"), loadModule, enough) == chip)
end
brokenFile = nil
local samples = {}
for _, code in ipairs({ "CN", "TW" }) do
    local selected = locale.display(chip, readSettings(code), loadModule, enough)
    selected.drawText(8, 42, "Start Chapter 1", MIDSIZE)
    samples[code] = assert(retained)
    assert(string.find(selected.translate("RTN - Exit"), "RTN", 1, true))
end
assert(samples.CN ~= samples.TW, "The two Chinese scripts must produce different framebuffer masks.")

width, height = 320, 240
local ukrainian = display.new(locale.display(chip, readSettings("ua"), loadModule, enough), width, height)
assert(ukrainian.translate("Start Chapter 1") == "Почати розділ 1")
assert(ukrainian.translate("RHYTHM / THE FOUNDRY") == "РИТМ / ЛИВАРНЯ")
retained = nil
ukrainian.drawText(25, 214, "Start Chapter 1", MIDSIZE)
assert(retained, "Ukrainian text must use the localized framebuffer glyphs.")
local chinese = display.new(locale.display(chip, readSettings("CN"), loadModule, enough), width, height)
chinese.drawText(25, 228, "Start Chapter 1", MIDSIZE)
collectgarbage("collect")
local before, opened = collectgarbage("count"), fileRead
for pass = 1, 5 do
    for score = 1, 110 do
        chinese.drawText(24, 221, "FIGHT SCORE  " .. score + pass * 110, SMLSIZE)
        chinese.drawText(18, 277, "HOLD THE MARKED CENTER / ATTACK IN 0." .. score .. "s", SMLSIZE)
    end
end
collectgarbage("collect")
local growth = collectgarbage("count") - before
assert(growth < 72, ("Localized text cache grew by %.1f KiB after repeated frames"):format(growth))
assert(fileRead == opened, "Cached text must never reopen the font while painting.")
assert(not lastText or lastText ~= "Start Chapter 1")
print(("Radio locale smoke passed: all %d locale/font pairs, Chinese and Ukrainian glyphs, fallback, cache growth %.1f KiB.")
    :format(tested, growth))

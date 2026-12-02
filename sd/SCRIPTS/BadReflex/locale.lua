local locale = {}
local root = "/SCRIPTS/BadReflex/"
local codes = {
    cn = "cn", de = "de", es = "es", fr = "fr", it = "it", ja = "jp", jp = "jp", ko = "ko", kr = "ko",
    pl = "pl", pt = "pt", ru = "ru", tw = "tw", ua = "uk", uk = "uk", zh = "cn",
    zh_cn = "cn", zh_sg = "cn", zh_hans = "cn", zh_hans_cn = "cn", zh_hans_sg = "cn",
    zh_tw = "tw", zh_hk = "tw", zh_mo = "tw", zh_hant = "tw", zh_hant_tw = "tw",
    zh_hant_hk = "tw", zh_hant_mo = "tw",
}

function locale.detect(readSettings)
    if type(readSettings) ~= "function" then return "en" end
    local ok, settings = pcall(readSettings)
    if not ok or type(settings) ~= "table" or type(settings.language) ~= "string" then return "en" end
    local code = string.gsub(string.lower(settings.language), "^%s*(.-)%s*$", "%1")
    code = string.gsub(code, "-", "_")
    return codes[code] or codes[string.match(code, "^[a-z]+")] or "en"
end

-- The display adapter keeps English copy in the shared chapter and leaves
-- numeric values, stock keys and learned switches outside the catalogs.
local templates = {
    "{1} - BACK   RTN - BACK",
    "{1} - Review reset",
    "STICK / WHEEL   {1} - OK   RTN - BACK",
    "STICK / WHEEL   {1} - OK   RTN - EXIT",
    "{1} / SKIP CHECK     RTN / CHAPTER SELECT",
    "{1} / RESUME     RTN / CHAPTER SELECT",
    "{1} / RETRY BOSS     RTN / CHAPTER SELECT",
    "{1} / SAVE     RTN / CANCEL",
    "WHEEL - CHOOSE   {1} - CONFIRM",
    "WHEEL - CHOOSE   {1} - SELECT   RTN - BACK",
    "WHEEL - CHOOSE   {1} - CONFIRM   RTN - EXIT",
    "{1} - CONFIRM   RTN - TITLE",
    "{1} - MOVE",
    "BEST  {1}",
    "BANKED  {1}",
    "SCORE  {1}",
    "ATTEMPT  {1}  /  LOST",
    "FIGHT SCORE  {1}",
    "Retry restores {1} hits. Unlimited tries.",
    "L{1} / {2} OF 3  {3}",
    "{1} MOVING / Charge inside the opening.",
    "{1} SETTLED / Charge inside the opening.",
    "{1} MOVING / Follow the opening.",
    "{1} WILL MOVE / Line up with the opening.",
    "{1} SETTLED / Stay in the opening.",
    "{1} {2}/2 IN {3} / Line up with the marked gap.",
    "{1} {2}/2 / Stay in the gap.",
    "FIXED - USE MARKED SIDE / {1}",
    "SWEEP {1} - STEP OUT / {2}",
    "SWEEP {1} - STEP OUT",
    "Charge is saved. {1} next.",
    "{1} / ATTACK IN {2}",
    "{1} / RING IN {2}",
    "READY   {1}",
    "HIT LOST / {1}",
    "Finish Chapter {1} to unlock.",
    "SIGNALS  /  {1}",
    "Move switch {1} of {2}",
    "Center {1}, then use its other end.",
    "LEARNED  /  {1}",
    "BAD REFLEX / CHAPTER {1}",
    "EARLIER BOSSES BANKED  /  {1}",
    "{1} BOSSES CLEARED  /  {2} POINTS",
    "ANSWER {1}",
    "PLAY LANE {1} NOW",
    "NUDGE {1} NOW",
    "MOVE {1} {2} NOW",
    "FLIP {1} NOW",
    "FLIP NOW / LANE {1}",
    { "CHAPTER %d / %s", "CHAPTER {1} / {2}" },
    { "%02d / %d OF %d", "{1} / {2} OF {3}" },
    { "PHRASE %d/%d", "PHRASE {1}/{2}" },
    { "RESUME BOSS %02d OF %02d", "RESUME BOSS {1} OF {2}" },
    "Detected EdgeTX {1}",
    "Update to EdgeTX {1} or newer.",
    "Cannot verify EdgeTX {1} or newer.",
}

function locale.translator(phrases)
    local rules, tail = {}, {}
    for _, entry in ipairs(templates) do
        local key, template = entry, entry
        if type(entry) == "table" then key, template = entry[1], entry[2] end
        local translated = phrases[key]
        if translated then
            local pattern = string.gsub(template, "([^%w{} ])", "%%%1")
            pattern = string.gsub(pattern, "{%d}", "(.+)")
            local first = string.sub(template, 1, 1)
            if first ~= "{" and not rules[first] then rules[first] = {} end
            local group = first == "{" and tail or rules[first]
            group[#group + 1] = { "^" .. pattern .. "$", translated }
        end
    end

    local function words(value)
        return phrases[value] or value
    end

    local function interpolate(group, value)
        for _, rule in ipairs(group) do
            local a, b, c = string.match(value, rule[1])
            if a then
                return (string.gsub(rule[2], "{(%d)}", { ["1"] = words(a), ["2"] = words(b), ["3"] = words(c) }))
            end
        end
    end

    local function dynamic(value)
        local head = rules[string.sub(value, 1, 1)]
        local result = head and interpolate(head, value)
        if result then return result end
        if string.find(value, " ", 1, true) then
            if string.find(value, " / ", 1, true) or string.find(value, " - ", 1, true) then
                result = interpolate(tail, value)
                if result then return result end
            end
            local prefix, label = string.match(value, "^([> ]+)(.+)$")
            if prefix and phrases[label] then return prefix .. phrases[label] end
            local tag = string.gsub(value, " / ", " · ")
            if tag ~= value then return phrases[tag] or value end
        end
        return value
    end

    local recent, keys, index = {}, {}, 0
    return function(value)
        local exact = phrases[value]
        if exact then return exact end
        if type(value) ~= "string" or #value < 5 then return value end
        local translated = recent[value]
        if translated then return translated end
        translated = dynamic(value)
        index = index % 48 + 1
        if keys[index] then recent[keys[index]] = nil end
        keys[index], recent[value] = value, translated
        return translated
    end
end

function locale.display(native, readSettings, load, availableMemory)
    local code = locale.detect(readSettings)
    if code == "en" then return native end
    local free = availableMemory and availableMemory()
    if type(native.drawBitmapPattern) ~= "function"
        or type(free) == "number" and free < 240 * 1024 then return native end
    local path = root .. "locales/" .. code
    local catalog = load("locale-catalog")
    local font = load("locale-font")
    if not catalog or not font then return native end
    local ok, phrases = pcall(catalog.open, path .. ".brl")
    if not ok or not phrases then return native end
    collectgarbage("collect")
    free = availableMemory and availableMemory()
    local fontOk, glyphs = pcall(font.open, native, path .. ".bin", type(free) == "number" and free or nil)
    if not fontOk or not glyphs then return native end
    local translate = locale.translator(phrases)
    local function nonAscii(value)
        return type(value) == "string" and string.find(value, "[\128-\255]") ~= nil
    end
    local translated = { translate = translate }
    function translated.sizeText(value, flags)
        value = translate(value)
        if glyphs and nonAscii(value) then return glyphs.measure(value, flags) end
        return native.sizeText(value, flags)
    end
    function translated.drawText(x, y, value, flags)
        value = translate(value)
        if glyphs and nonAscii(value) and glyphs.draw(x, y, value, flags) then return end
        native.drawText(x, y, value, flags)
    end
    return setmetatable(translated, { __index = native })
end

return locale

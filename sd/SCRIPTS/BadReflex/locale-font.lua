local font = {}
local rowCount, recordSize = 20, 45
local characters = "[%z\1-\127\194-\244][\128-\191]*"
local dark, light = string.char(0), string.char(255)
local floor, max, min = math.floor, math.max, math.min
local byte, pack, unpack, concat = string.byte, string.pack, string.unpack, table.concat

local function boundedCache(limit)
    local values, order, sizes, used = {}, {}, {}, 0
    local function insert(key, value, size)
        if size > limit then return end
        while used + size > limit do
            local first = table.remove(order, 1)
            used, values[first], sizes[first] = used - sizes[first], nil, nil
        end
        order[#order + 1], values[key], sizes[key], used = key, value, size, used + size
    end
    return values, insert
end

-- One packed glyph array, plus bounded caches for repeated labels.
function font.open(native, path, free)
    local file = io.open(path, "r")
    if not file then return end
    local header = io.read(file, 6)
    local count = type(header) == "string" and #header == 6
        and string.sub(header, 1, 4) == "BRF1" and unpack("<I2", header, 5)
    local length = count and count * recordSize
    local data
    if length and count >= 95 and count <= 1024 and (not free or free >= 197 * 1024 + length) then
        data = io.read(file, length)
    end
    io.close(file)
    if type(data) ~= "string" or #data ~= length then return end

    local previous = 0
    for offset = 1, length, recordSize do
        local code, width = unpack("<I4I1", data, offset)
        if code <= previous or code > 0x10FFFF or width < 1 or width > 16 then return end
        previous = code
    end

    local heights, metrics, metricCount = {}, {}, 0
    local masks, keepMask = boundedCache(23 * 1024)
    local activeRows, keepRows = boundedCache(12 * 1024)
    local pastCollection = 0
    local fontFlags = (TINSIZE or 0) | (SMLSIZE or 0) | (MIDSIZE or 0)
        | (DBLSIZE or 0) | (XLSIZE or 0) | (XXLSIZE or 0) | (BOLD or 0)

    local function glyph(code)
        local low, high = 0, count - 1
        while low <= high do
            local middle = (low + high) // 2
            local offset = middle * recordSize + 1
            local number = unpack("<I4", data, offset)
            if code == number then return offset + 4 end
            if number < code then low = middle + 1 else high = middle - 1 end
        end
    end
    local unknown = glyph(63)
    if not unknown then return end

    local function position(char)
        local first, second, third, fourth = byte(char, 1, 4)
        local code = first
        if fourth then code = ((first & 7) << 18) | ((second & 63) << 12) | ((third & 63) << 6) | (fourth & 63)
        elseif third then code = ((first & 15) << 12) | ((second & 63) << 6) | (third & 63)
        elseif second then code = ((first & 31) << 6) | (second & 63) end
        return glyph(code) or unknown
    end

    local function dimensions(flags)
        local style = (flags or 0) & fontFlags
        if not heights[style] then
            local _, h = native.sizeText("Mg", style)
            heights[style] = max(10, min(25, h))
        end
        return heights[style]
    end

    local function scaledWidth(offset, h)
        return max(1, floor(byte(data, offset) * h / rowCount + 0.5))
    end

    local function measure(value, flags)
        local h = dimensions(flags)
        local key = h .. ":" .. value
        local w = metrics[key]
        if not w then
            w = 0
            for char in string.gmatch(value, characters) do
                w = w + scaledWidth(position(char), h)
            end
            if metricCount >= 48 then metrics, metricCount = {}, 0 end
            metrics[key], metricCount = w, metricCount + 1
        end
        return w, h, key
    end

    local function rows(offset, h)
        local key = offset * 32 + h
        local cached = activeRows[key]
        if cached then return cached end
        local w = scaledWidth(offset, h)
        local sourceWidth = byte(data, offset)
        local result, pixels, columns, bits = {}, {}, {}, {}
        for x = 0, w - 1 do
            local sourceX = floor(x * sourceWidth / w)
            columns[x + 1], bits[x + 1] = sourceX // 8 + 1, 128 >> (sourceX % 8)
        end
        for y = 0, h - 1 do
            local start = offset + 2 * floor(y * rowCount / h)
            for x = 1, w do
                pixels[x] = byte(data, start + columns[x]) & bits[x] ~= 0 and light or dark
            end
            result[y + 1] = concat(pixels)
        end
        keepRows(key, result, (w + 32) * h)
        return result
    end

    local function draw(x, y, value, flags)
        local width, h, key = measure(value, flags)
        if width < 1 or width > 800 then return false end
        local mask = masks[key]
        if not mask then
            local glyphRows, lines, row = {}, {}, {}
            for char in string.gmatch(value, characters) do
                glyphRows[#glyphRows + 1] = rows(position(char), h)
            end
            for y = 1, h do
                for index, glyph in ipairs(glyphRows) do row[index] = glyph[y] end
                lines[y] = concat(row)
            end
            mask = pack("<I2I2", width, h) .. concat(lines)
            keepMask(key, mask, #mask + #key + 64)
            pastCollection = pastCollection + #mask
            if pastCollection >= 16 * 1024 then
                pastCollection = 0
                collectgarbage("step", 32)
            end
        end
        native.drawBitmapPattern(mask, x, y, flags)
        return true
    end

    return { measure = measure, draw = draw }
end

return font

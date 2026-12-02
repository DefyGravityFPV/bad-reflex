local catalog = {}
local byte, sub, unpack = string.byte, string.sub, string.unpack

-- BRL1 holds byte-sorted UTF-8 keys and their values in one string.
-- The offset table has a final sentinel at the end of the payload.
function catalog.open(path)
    local file = io.open(path, "r")
    if not file then return end
    local header = io.read(file, 8)
    local count, length
    if type(header) == "string" and #header == 8 and sub(header, 1, 4) == "BRL1" then
        count, length = unpack("<I2I2", header, 5)
    end
    local indexLength = count and (count + 1) * 2
    local data
    if count and count >= 1 and count <= 1024 and length >= count * 3 then
        data = io.read(file, indexLength + length + 1)
    end
    io.close(file)
    if type(data) ~= "string" or #data ~= indexLength + length then return end
    if unpack("<I2", data) ~= 0 or unpack("<I2", data, indexLength - 1) ~= length then return end

    local payload = indexLength + 1
    local offset = 0
    for item = 1, count do
        local nextOffset = unpack("<I2", data, item * 2 + 1)
        local keyLength = byte(data, payload + offset)
        if not keyLength or keyLength == 0 or offset + keyLength + 1 >= nextOffset
            or nextOffset > length then return end
        offset = nextOffset
    end

    local function find(key)
        local low, high = 1, count
        while low <= high do
            local middle = (low + high) // 2
            local start, last = unpack("<I2I2", data, middle * 2 - 1)
            local keyStart = payload + start
            local keyEnd = keyStart + byte(data, keyStart)
            local storedKey = sub(data, keyStart + 1, keyEnd)
            if key == storedKey then return sub(data, keyEnd + 1, payload + last - 1) end
            if key < storedKey then high = middle - 1 else low = middle + 1 end
        end
    end

    local recent, order, cursor = {}, {}, 0
    return setmetatable({}, {
        __index = function(_, key)
            if type(key) ~= "string" then return end
            local result = recent[key]
            if result == nil then
                result = find(key) or false
                cursor = cursor % 48 + 1
                if order[cursor] then recent[order[cursor]] = nil end
                order[cursor], recent[key] = key, result
            end
            return result or nil
        end,
    })
end

return catalog

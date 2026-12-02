local target = ...
local native = Bitmap
if not native or not native.open or not native.getSize then return end

local assets = { getSize = native.getSize }
local folder = "/SCRIPTS/BadReflex/"
local bandStride, storyWidth, storyHeight = 20, 480, 220
local reserve = 160 * 1024
local pixels = {
    title = 480 * 185, story = storyWidth * storyHeight, header = 220 * 55, arena = 445 * 205,
    encore = storyWidth * storyHeight, ["encore-head"] = 172 * 54, ["encore-arena"] = 448 * 158,
    quiet = 128 * 160, chapter = 136 * 176,
}
-- Companion reports a fixed free-memory placeholder. Its bitmap allocations are still real.
local freeMemory = not string.match(target or "", "%-simu$") and getAvailableMemory
local bandFiles = {}
local painting, nextTop, paintHeight

local function collect()
    if collectgarbage then collectgarbage("collect") end
end

local function decode(path, count)
    if freeMemory then
        local available = freeMemory()
        -- Account for the decoded buffer, input pixels, and room for the game and firmware.
        if type(available) == "number" and available < reserve + 6 * count then return end
    end
    local ok, image = pcall(native.open, path)
    if not ok or not image then return end
    local width, height = native.getSize(image)
    if width > 0 and height > 0 then return image, width, height end
end

function assets.open(path)
    local file = string.sub(path, #folder + 1)
    local family = string.match(file, "^(encore%-head)%-") or string.match(file, "^(encore%-arena)%-")
        or string.match(file, "^([^-]+)%-") or "title"
    collect()
    return decode(path, pixels[family] or 124 * 55)
end

local function bandPath(path, top)
    return folder .. "bands/" .. string.sub(path, #folder + 1, -5) .. "_" .. top .. ".bmp"
end

function assets.hasBands(path)
    if painting == path and nextTop == false then return false end
    if bandFiles[path] == nil then
        local file = io.open(bandPath(path, 0), "r")
        bandFiles[path] = file ~= nil
        if file then io.close(file) end
    end
    return bandFiles[path]
end

function assets.paint(lcd, path, background, x, y)
    if not lcd.drawBitmap or not assets.hasBands(path) then return false end
    local width, height = storyWidth, storyHeight
    if path == folder .. "title.bmp" then width, height = 480, 185
    elseif string.sub(path, #folder + 1, #folder + 9) == "backdrop-" then width, height = 480, 320
    elseif path == folder .. "quiet-warden.bmp" then width, height = 128, 160 end
    if painting ~= path then
        painting, nextTop, paintHeight = path, 0, height
        collect()
    end
    local top = nextTop
    if top >= height then return true end
    local bandHeight = math.min(bandStride + 2, height - top)
    local image, columns, rows = decode(bandPath(path, top), width * bandHeight)
    if columns ~= width or rows ~= bandHeight then
        nextTop = false
        image = nil
        collect()
        return false
    end
    if top == 0 then lcd.drawFilledRectangle(0, 0, 480, 320, background) end
    lcd.drawBitmap(image, x or 0, (y or 0) + top)
    -- The Tools LCD keeps the painted rows. Release each strip before the next frame.
    image = nil
    collect()
    nextTop = top + bandStride
    return true
end

function assets.pending()
    return type(nextTop) == "number" and nextTop < paintHeight
end

function assets.reset()
    painting, nextTop, paintHeight = nil, nil, nil
    collect()
end

return assets

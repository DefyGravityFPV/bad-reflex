-- Keep the native game geometry and artwork aligned on differently sized LCDs.
local display = {}
local floor, min, max = math.floor, math.min, math.max
local logicalWidth, logicalHeight = 480, 320

local function round(value)
    return floor(value + 0.5)
end

local function fontsFor(native, scale)
    local small, bold = SMLSIZE or 0, BOLD or 0
    local regular = { TINSIZE or small, small, 0, MIDSIZE or 0, DBLSIZE or 0 }
    if XLSIZE then regular[#regular + 1] = XLSIZE end
    if XXLSIZE then regular[#regular + 1] = XXLSIZE end
    local candidates = { bold, small | bold }
    for _, style in ipairs(regular) do candidates[#candidates + 1] = style end
    local heights, mapped, mask = {}, {}, 0
    for _, style in ipairs(candidates) do
        local _, height = native.sizeText("Mg", style)
        heights[style] = height
        mask = mask | style
    end
    for _, style in ipairs(candidates) do
        local target = heights[style] * scale
        local best, bestDistance = style, math.huge
        for _, candidate in ipairs(candidates) do
            local distance = math.abs(heights[candidate] - target)
            -- Prefer a genuinely smaller font on compact layouts when distances tie.
            if distance < bestDistance or distance == bestDistance and heights[candidate] < heights[best] then
                best, bestDistance = candidate, distance
            end
        end
        mapped[style] = best
    end
    return mapped, mask
end

function display.new(native, width, height)
    if width == logicalWidth and height == logicalHeight then return native end
    local supported = width == 320 and (height == 240 or height == 480)
        or width == 480 and height == 272 or width == 800 and height == 480
    if not supported or not native.sizeText then return end

    -- The bitmap API accepts integer percentages. Use the same scale for shapes.
    local percent = floor(100 * min(width / logicalWidth, height / logicalHeight))
    local scale = percent / 100
    local viewWidth, viewHeight = round(logicalWidth * scale), round(logicalHeight * scale)
    local left, top = floor((width - viewWidth) / 2), floor((height - viewHeight) / 2)
    local right, bottom = left + viewWidth - 1, top + viewHeight - 1
    local fonts, fontFlags = fontsFor(native, scale)
    local lcd = { RGB = native.RGB, projected = true, translate = native.translate }

    local function sx(x) return left + round(x * scale) end
    local function sy(y) return top + round(y * scale) end
    local function pointX(x) return max(left, min(right, sx(x))) end
    local function pointY(y) return max(top, min(bottom, sy(y))) end
    local function styleFor(flags)
        flags = flags or 0
        local style = flags & fontFlags
        -- RGB also uses a bit in the low sixteen flags. Change only the font bits.
        return (flags & ~fontFlags) | (fonts[style] or style)
    end

    local function box(x, y, w, h)
        local firstX, firstY = max(0, x), max(0, y)
        local lastX, lastY = min(logicalWidth, x + w), min(logicalHeight, y + h)
        if lastX <= firstX or lastY <= firstY then return end
        local px, py = pointX(firstX), pointY(firstY)
        return px, py, max(1, sx(lastX) - px), max(1, sy(lastY) - py)
    end

    function lcd.sizeText(value, flags)
        local w, h = native.sizeText(value, styleFor(flags))
        return w / scale, h / scale
    end

    function lcd.drawText(x, y, value, flags)
        local px, py = sx(x), sy(y)
        if px < left or py < top or px > right or py > bottom then return end
        flags = styleFor(flags)
        local w, h = native.sizeText(value, flags)
        if px + w <= right + 1 and py + h <= bottom + 1 then
            native.drawText(px, py, value, flags)
        end
    end

    function lcd.drawFilledRectangle(x, y, w, h, flags)
        if x == 0 and y == 0 and w == logicalWidth and h == logicalHeight then
            native.drawFilledRectangle(0, 0, width, height, flags)
            return
        end
        local px, py, pw, ph = box(x, y, w, h)
        if px then native.drawFilledRectangle(px, py, pw, ph, flags) end
    end

    function lcd.drawRectangle(x, y, w, h, flags)
        local px, py, pw, ph = box(x, y, w, h)
        if px then native.drawRectangle(px, py, pw, ph, flags) end
    end

    function lcd.drawLine(x, y, x2, y2, pattern, flags)
        native.drawLine(pointX(x), pointY(y), pointX(x2), pointY(y2), pattern, flags)
    end

    function lcd.drawFilledTriangle(x, y, x2, y2, x3, y3, flags)
        native.drawFilledTriangle(pointX(x), pointY(y), pointX(x2), pointY(y2), pointX(x3), pointY(y3), flags)
    end

    function lcd.drawCircle(x, y, radius, flags)
        native.drawCircle(pointX(x), pointY(y), max(1, round(radius * scale)), flags)
    end

    function lcd.drawFilledCircle(x, y, radius, flags)
        native.drawFilledCircle(pointX(x), pointY(y), max(1, round(radius * scale)), flags)
    end

    if native.drawBitmap then
        function lcd.drawBitmap(image, x, y)
            native.drawBitmap(image, sx(x), sy(y), percent)
        end
    end

    return lcd
end

return display

-- Map the shared EdgeTX renderer to the cabinet's 480 x 320 drawing API.
local floor, ceil, min, max, abs = math.floor, math.ceil, math.min, math.max, math.abs
local width, height = 480, 320
local small, middle, bold, double, solid, dotted = 1, 2, 4, 8, 255, 85
local heights = { small = 12, normal = 15, heading = 21 }
local portraits = {
    ["heron-fight"] = { 0x182640, 0x64DDFF, 0xFED565 },
    ["clerk-fight"] = { 0x2F2634, 0xD3A258, 0xFFE38A },
    ["bell-fight"] = { 0x2E2339, 0xD1804F, 0xFFCB85 },
    ["coat-fight"] = { 0x132D38, 0x79BEAC, 0xE2E983 },
    ["conductor-fight"] = { 0x192C3B, 0x61C1BB, 0xF6B65C },
    ["moon-fight"] = { 0x272641, 0xA9A1F6, 0xFFF2D1 },
    ["moth-fight"] = { 0x352137, 0xDE8ABA, 0xEFDDA4 },
    ["unmaker-fight"] = { 0x352438, 0xD98685, 0xFFD399 },
    ["sun-fight"] = { 0x39233A, 0xEE966B, 0xFFE685 },
}
local storyCards = {
    ["story-city"] = { 0x11162D, 0x222746, 0x475472, 0x99CBE6 },
    ["story-theft"] = { 0x16102A, 0x26224D, 0x454980, 0xFFC267 },
    ["story-clerk"] = { 0x1B172D, 0x302A3D, 0x544456, 0xEDBD76 },
    ["story-bell"] = { 0x201828, 0x483041, 0x754658, 0xFFBA6B, "bell" },
    ["story-flood"] = { 0x10272E, 0x1B4148, 0x30666C, 0x89F0B9, "flood" },
    ["story-coat"] = { 0x142734, 0x27434A, 0x466E69, 0xB5EAC0, "flood" },
    ["story-conductor"] = { 0x111F30, 0x253747, 0x4B655F, 0xEAC08D, "flood" },
    ["story-moon"] = { 0x1D2039, 0x343858, 0x5D67A3, 0xD2B6FF, "flood" },
    ["story-dawn"] = { 0x2B1B31, 0x4B2D42, 0x784960, 0xFFBA82, "stage" },
    ["story-moths"] = { 0x2D1833, 0x4C2544, 0x895979, 0xFFAACD, "stage" },
    ["story-unmaker"] = { 0x2C1D32, 0x503340, 0x87525C, 0xFFAD86, "stage" },
    ["story-sun"] = { 0x301B30, 0x59353E, 0x9B5254, 0xFFD577, "stage" },
    ["story-window"] = { 0x282B4B, 0x51415B, 0x7F7286, 0xFFE2AB, "window" },
}
local radial = {
    { 1000, 0 }, { 866, 500 }, { 500, 866 }, { 0, 1000 }, { -500, 866 }, { -866, 500 },
    { -1000, 0 }, { -866, -500 }, { -500, -866 }, { 0, -1000 }, { 500, -866 }, { 866, -500 },
}

local function round(n) return floor(n + 0.5) end

local function font(flags)
    if flags & (middle | double) ~= 0 then return "heading" end
    if flags & bold ~= 0 then return "normal" end
    return flags & small ~= 0 and "small" or "normal"
end

local function outcode(x, y)
    local code = x < 0 and 1 or x > width - 1 and 2 or 0
    return code | (y < 0 and 4 or y > height - 1 and 8 or 0)
end

local function clipLine(x, y, u, v)
    local a, b = outcode(x, y), outcode(u, v)
    while a | b ~= 0 do
        if a & b ~= 0 then return end
        local code = a ~= 0 and a or b
        local px, py
        if code & 4 ~= 0 then px, py = x + (u - x) * (0 - y) / (v - y), 0
        elseif code & 8 ~= 0 then px, py = x + (u - x) * (height - 1 - y) / (v - y), height - 1
        elseif code & 1 ~= 0 then px, py = 0, y + (v - y) * (0 - x) / (u - x)
        else px, py = width - 1, y + (v - y) * (width - 1 - x) / (u - x) end
        if a ~= 0 then x, y, a = px, py, outcode(px, py)
        else u, v, b = px, py, outcode(px, py) end
    end
    return round(x), round(y), round(u), round(v)
end

local function clipPolygon(points, axis, edge, sign)
    local clipped = {}
    local previous = points[#points]
    for i = 1, #points do
        local current = points[i]
        local a, b = (previous[axis] - edge) * sign, (current[axis] - edge) * sign
        if (a >= 0) ~= (b >= 0) then
            local part = a / (a - b)
            clipped[#clipped + 1] = { previous[1] + (current[1] - previous[1]) * part,
                previous[2] + (current[2] - previous[2]) * part }
        end
        if b >= 0 then clipped[#clipped + 1] = current end
        previous = current
    end
    return clipped
end

local function storyBackdrop(host, key)
    local palette = storyCards[key]
    local sky, stone, edge, light, motif = palette[1], palette[2], palette[3], palette[4], palette[5]
    local fill, line, tri = host.fill, host.line, host.tri
    fill(0, 0, 480, 220, sky)
    for x = 6, 455, 44 do
        local top = 115 + x * 37 % 54
        fill(x, top, min(37, width - x), 220 - top, stone)
        fill(x + 6, top + 8, 24, 2, edge)
        fill(x + 12, top + 18, 6, 8, edge)
    end
    if key == "story-city" then
        for i = 0, 5 do
            local x, y = 29 + i * 33, 176 - i * 14
            fill(x, y, 39, 18, edge)
            fill(x + 3, y + 4, 34, 12, stone)
        end
        line(218, 117, 218, 72, edge)
        fill(206, 69, 25, 6, light)
        fill(212, 76, 12, 3, edge)
    elseif key == "story-theft" then
        tri(38, 64, 111, 164, 160, 105, stone)
        tri(160, 105, 221, 158, 275, 57, edge)
        tri(132, 88, 179, 73, 203, 150, edge)
        tri(76, 123, 132, 88, 156, 99, edge)
        line(38, 64, 160, 105, edge)
        line(160, 105, 275, 57, 0xA64A92)
        fill(143, 92, 9, 7, light)
        fill(82, 126, 30, 5, light)
    elseif motif == "flood" then
        fill(16, 117, 234, 86, stone)
        for i = 0, 5 do
            local x, y = 18 + i * 32, 128 + (i % 3) * 17
            fill(x, y, 53, 2, edge)
            fill(x + 22, y + 8, 54, 1, light)
        end
        tri(114, 85, 130, 106, 87, 106, edge)
        line(89, 109, 152, 109, light)
        line(131, 107, 131, 71, light)
    elseif motif == "stage" then
        tri(36, 33, 137, 180, 211, 180, edge)
        tri(238, 33, 147, 180, 82, 180, stone)
        for i = 0, 3 do
            local x = 58 + i * 54
            fill(x, 36, 3, 136, edge)
            fill(x - 4, 43, 10, 3, light)
        end
        fill(38, 178, 211, 4, light)
        fill(31, 182, 222, 15, stone)
    elseif motif == "window" then
        fill(67, 39, 142, 137, edge)
        fill(76, 48, 124, 119, sky)
        tri(79, 164, 135, 77, 197, 164, light)
        fill(135, 47, 6, 123, edge)
        fill(76, 100, 124, 5, edge)
        fill(60, 173, 156, 9, stone)
    elseif motif == "bell" then
        tri(134, 65, 173, 142, 95, 142, edge)
        fill(114, 120, 41, 27, edge)
        fill(82, 145, 106, 7, light)
        fill(125, 153, 18, 12, light)
        line(134, 42, 134, 71, light)
    else
        fill(40, 49, 221, 141, stone)
        fill(57, 63, 186, 127, sky)
        fill(68, 66, 7, 124, edge)
        fill(229, 66, 7, 124, edge)
        tri(85, 175, 147, 81, 218, 175, stone)
        fill(135, 88, 24, 5, light)
        fill(129, 93, 36, 39, light)
        fill(135, 132, 24, 5, light)
        fill(144, 94, 6, 4, sky)
        fill(135, 111, 8, 5, sky)
        fill(152, 111, 8, 5, sky)
        fill(87, 170, 136, 17, edge)
    end
    if host.bitmap and host.bitmap(key, 289, 74) then
        line(284, 69, 453, 69, light)
        line(284, 151, 453, 151, edge)
        line(284, 69, 284, 151, edge)
        line(453, 69, 453, 151, edge)
    end
    fill(0, 215, 480, 5, 0x080B14)
end

local function headerPortrait(key)
    local boss = string.match(key, "^header%-([a-z]+)$")
    if boss then return boss .. "-fight" end
end

local function portraitFallback(host, key, x, y)
    local header = headerPortrait(key)
    local palette = portraits[header or key]
    local sky, face, eye = palette[1], palette[2], palette[3]
    if header then
        host.fill(x, y, 218, 55, sky)
        x = x + 47
    end
    host.fill(x, y, 124, 55, sky)
    host.tri(x + 18, y + 43, x + 45, y + 6, x + 104, y + 43, face)
    host.tri(x + 46, y + 8, x + 76, y + 49, x + 100, y + 16, sky)
    host.fill(x + 53, y + 20, 14, 6, eye)
    host.fill(x + 76, y + 20, 7, 6, eye)
end

return function(host, makeView, makeStory)
    local lcd, bitmap = {}, {}
    local circles = {}
    local resultScreen

    local function fill(x, y, w, h, color)
        local left, top = max(0, round(x)), max(0, round(y))
        local right, bottom = min(width, round(x + w)), min(height, round(y + h))
        if right > left and bottom > top then host.fill(left, top, right - left, bottom - top, color) end
    end

    local function line(x, y, u, v, color)
        if outcode(x, y) | outcode(u, v) ~= 0 then x, y, u, v = clipLine(x, y, u, v) end
        if x then host.line(round(x), round(y), round(u), round(v), color) end
    end

    local function tri(x, y, u, v, a, b, color)
        if outcode(x, y) | outcode(u, v) | outcode(a, b) == 0 then
            host.tri(round(x), round(y), round(u), round(v), round(a), round(b), color)
            return
        end
        local points = clipPolygon({ { x, y }, { u, v }, { a, b } }, 1, 0, 1)
        points = clipPolygon(points, 1, width - 1, -1)
        points = clipPolygon(points, 2, 0, 1)
        points = clipPolygon(points, 2, height - 1, -1)
        local first = points[1]
        for i = 2, #points - 1 do
            local p, q = points[i], points[i + 1]
            host.tri(round(first[1]), round(first[2]), round(p[1]), round(p[2]), round(q[1]), round(q[2]), color)
        end
    end

    local function rim(radius)
        local points = circles[radius]
        if points then return points end
        points = {}
        for i = 1, #radial do
            local direction = radial[i]
            points[i] = { round(direction[1] * radius / 1000), round(direction[2] * radius / 1000) }
        end
        circles[radius] = points
        return points
    end

    function lcd.RGB(color) return color << 4 end
    function lcd.sizeText(value, flags)
        local size = font(flags or 0)
        return host.measure(value, size), heights[size]
    end
    function lcd.drawFilledRectangle(x, y, w, h, flags)
        if not resultScreen or y < 229 then fill(x, y, w, h, flags >> 4) end
    end
    function lcd.drawRectangle(x, y, w, h, flags)
        local color = flags >> 4
        fill(x, y, w, 1, color)
        fill(x, y + h - 1, w, 1, color)
        fill(x, y + 1, 1, h - 2, color)
        fill(x + w - 1, y + 1, 1, h - 2, color)
    end
    function lcd.drawLine(x, y, u, v, pattern, flags)
        local color = flags >> 4
        if pattern ~= dotted then line(x, y, u, v, color); return end
        local dx, dy = u - x, v - y
        local dashes = min(8, max(1, ceil(max(abs(dx), abs(dy)) / 13)))
        for i = 0, dashes - 1 do
            local start, finish = i / dashes, min(1, (i + 0.60) / dashes)
            line(x + dx * start, y + dy * start, x + dx * finish, y + dy * finish, color)
        end
    end
    function lcd.drawFilledTriangle(x, y, u, v, a, b, flags)
        tri(x, y, u, v, a, b, flags >> 4)
    end
    function lcd.drawCircle(x, y, r, flags)
        local points, color = rim(r), flags >> 4
        local previous = points[#points]
        for i = 1, #points do
            local point = points[i]
            line(x + previous[1], y + previous[2], x + point[1], y + point[2], color)
            previous = point
        end
    end
    function lcd.drawFilledCircle(x, y, r, flags)
        local color = flags >> 4
        if r <= 6 then
            for dy = -r, r do
                local half = floor(math.sqrt(r * r - dy * dy))
                fill(x - half, y + dy, 2 * half + 1, 1, color)
            end
        else
            local points = rim(r)
            local first = points[1]
            for i = 2, #points - 1 do
                local a, b = points[i], points[i + 1]
                tri(x + first[1], y + first[2], x + a[1], y + a[2], x + b[1], y + b[2], color)
            end
        end
    end
    function lcd.drawText(x, y, value, flags)
        y = round(y)
        if value == "RTN - PAUSE" or (resultScreen and y >= 229) or y < 0 or y >= height or x > width - 1 then return end
        local size = font(flags)
        x = max(0, round(x))
        if x + host.measure(value, size) > width then
            local low, high = 0, #value
            while low < high do
                local middle = (low + high + 1) // 2
                if x + host.measure(string.sub(value, 1, middle), size) <= width then low = middle
                else high = middle - 1 end
            end
            value = string.sub(value, 1, low)
        end
        if value ~= "" then host.text(x, y, value, flags >> 4, size) end
    end

    function bitmap.open(path)
        local key = string.match(path, "/([a-z0-9_-]+)%.bmp$")
        if key and (portraits[key] or storyCards[key] or portraits[headerPortrait(key)]) then return key end
    end
    function lcd.drawBitmap(key, x, y)
        if storyCards[key] then storyBackdrop(host, key); return true end
        if not host.bitmap or not host.bitmap(key, x, y) then portraitFallback(host, key, x, y) end
        return true
    end
    if host.backdrop then
        function lcd.sceneBackdrop(name)
            return host.backdrop(string.sub(name, 1, -5))
        end
    end

    local environment = {
        lcd = lcd, Bitmap = bitmap, SOLID = solid, DOTTED = dotted,
        SMLSIZE = small, MIDSIZE = middle, DBLSIZE = double, BOLD = bold,
        math = math, string = string, pcall = pcall, tostring = tostring,
    }
    if not makeView then return environment end
    local view, story = makeView(environment), makeStory(environment)
    local paint = view.draw
    function view.draw(state, now)
        local screen = state.screen or (state.run and state.run.screen)
        resultScreen = screen == "dead" or screen == "cleared"
        paint(state, now)
        resultScreen = false
    end
    return view, story
end

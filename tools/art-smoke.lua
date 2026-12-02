-- Exercise the standalone artwork loader with modeled firmware bitmap allocations.
local folder = '/SCRIPTS/BadReflex/'
local city = folder .. 'story-city.bmp'
local bell = folder .. 'encore-bellmouth.bmp'
local title = folder .. 'title.bmp'
local warden = folder .. 'quiet-warden.bmp'
local chapterMenu = folder .. 'chapter-menu.bmp'
local background = 0x102030
local capacity = 256 * 1024
local width, stride, rows = 480, 20, 220
local bandBudget = 160 * 1024 + 6 * width * (stride + 2)

local function band(name, top)
    return folder .. 'bands/' .. name .. '_' .. top .. '.bmp'
end

local function fixture(memory)
    local board = {
        available = memory, files = {}, failures = {}, opens = {}, probes = {}, draws = {}, clears = 0,
        live = 0, peak = 0, decodedBytes = 0, peakBytes = 0
    }
    local release = { __gc = function(image)
        board.live = board.live - 1
        board.decodedBytes = board.decodedBytes - image.bytes
    end }
    local env = setmetatable({
        getAvailableMemory = function() return board.available - board.decodedBytes end,
        Bitmap = {
            open = function(path)
                board.opens[path] = (board.opens[path] or 0) + 1
                if board.failures[path] then error('Firmware could not allocate a bitmap.') end
                local size = board.files[path]
                if not size then return end
                local bytes = 2 * size[1] * size[2]
                board.live, board.decodedBytes = board.live + 1, board.decodedBytes + bytes
                board.peak = math.max(board.peak, board.live)
                board.peakBytes = math.max(board.peakBytes, board.decodedBytes)
                return setmetatable({ path = path, width = size[1], height = size[2], bytes = bytes }, release)
            end,
            getSize = function(image) return image.width, image.height end
        },
        io = {
            open = function(path, mode)
                assert(mode == 'r')
                board.probes[path] = (board.probes[path] or 0) + 1
                if board.files[path] then return path end
            end,
            close = function(path) assert(board.files[path]) end
        }
    }, { __index = _G })
    board.lcd = {
        drawFilledRectangle = function(x, y, w, h, color)
            assert(x == 0 and y == 0 and w == width and h == 320 and color == background)
            board.clears = board.clears + 1
        end,
        drawBitmap = function(image, x, y)
            assert(image.width > 0 and image.height > 0)
            board.draws[#board.draws + 1] = { path = image.path, left = x, top = y,
                width = image.width, height = image.height }
        end
    }
    local load = assert(loadfile('sd/SCRIPTS/BadReflex/art.lua', 't', env))
    return assert(load('tx15')), board
end

local function addBands(board, name, columns, count)
    columns, count = columns or width, count or rows
    for top = 0, count - 1, stride do
        board.files[band(name, top)] = { columns, math.min(stride + 2, count - top) }
    end
end

local art, radio = fixture(capacity)
addBands(radio, 'story-city')
addBands(radio, 'encore-bellmouth')
assert(art.hasBands(city) and art.hasBands(city))
for index = 0, 10 do
    assert(art.paint(radio.lcd, city, background))
    local draw = assert(radio.draws[index + 1])
    local top = index * stride
    assert(draw.left == 0 and draw.width == width and draw.top == top and draw.path == band('story-city', top))
    assert(draw.height == (index < 10 and 22 or 20))
    assert(radio.opens[draw.path] == 1 and radio.live == 0 and radio.decodedBytes == 0,
        'Release each decoded stripe before the following frame.')
end
assert(radio.peak == 1 and radio.peakBytes == 2 * width * 22)
assert(radio.clears == 1 and radio.probes[band('story-city', 0)] == 1)
for _ = 1, 3 do assert(art.paint(radio.lcd, city, background)) end
assert(#radio.draws == 11 and radio.clears == 1, 'An idle full scene must keep the painted LCD.')
assert(art.paint(radio.lcd, bell, background))
assert(radio.draws[12].path == band('encore-bellmouth', 0) and radio.clears == 2)
art.reset()
assert(art.paint(radio.lcd, bell, background))
assert(radio.draws[13].path == band('encore-bellmouth', 0) and radio.clears == 3,
    'Reset must repaint the current scene from the top.')

art, radio = fixture(bandBudget - 1)
addBands(radio, 'story-city')
addBands(radio, 'encore-bellmouth')
assert(not art.paint(radio.lcd, city, background) and not art.hasBands(city))
assert(not art.paint(radio.lcd, city, background) and not next(radio.opens) and #radio.draws == 0,
    'A low-memory stripe must skip the decoder and leave the scene to the fallback.')
art.reset()
radio.available = bandBudget
assert(art.paint(radio.lcd, bell, background) and radio.live == 0,
    'After reset a new scene should load at the exact threshold.')

art, radio = fixture(capacity)
addBands(radio, 'story-city')
addBands(radio, 'encore-bellmouth')
local failed, zero = band('story-city', 20), band('encore-bellmouth', 0)
radio.failures[failed], radio.files[zero] = true, { 0, 0 }
assert(art.paint(radio.lcd, city, background))
assert(not art.paint(radio.lcd, city, background) and not art.paint(radio.lcd, city, background))
assert(radio.opens[failed] == 1 and #radio.draws == 1, 'A failed stripe must not keep retrying.')
art.reset()
assert(not art.paint(radio.lcd, bell, background) and not art.paint(radio.lcd, bell, background))
assert(radio.opens[zero] == 1 and radio.live == 0 and #radio.draws == 1,
    'Reject, reclaim, and never draw a zero-size firmware bitmap.')

art, radio = fixture(1024 * 1024)
radio.files[city] = { width, rows }
assert(not art.hasBands(city) and not art.paint(radio.lcd, city, background))
assert(radio.probes[band('story-city', 0)] == 1 and not next(radio.opens),
    'An older package without stripes must use the existing full-art path.')
local image, w, h = art.open(city)
assert(image and w == width and h == rows and radio.opens[city] == 1)
image = nil
art.reset()
assert(radio.live == 0)

for _, surface in ipairs({
    { path = title, name = 'title', width = 480, height = 185, x = 0, y = 0 },
    { path = warden, name = 'quiet-warden', width = 128, height = 160, x = 26, y = 83 },
}) do
    art, radio = fixture(capacity)
    addBands(radio, surface.name, surface.width, surface.height)
    assert(not art.pending())
    local index = 0
    for top = 0, surface.height - 1, stride do
        assert(art.paint(radio.lcd, surface.path, background, surface.x, surface.y))
        index = index + 1
        local draw = radio.draws[index]
        assert(draw.path == band(surface.name, top) and draw.width == surface.width)
        assert(draw.left == surface.x and draw.top == surface.y + top)
        assert(draw.height == math.min(stride + 2, surface.height - top))
        assert(radio.live == 0 and art.pending() == (top + stride < surface.height))
    end
    assert(art.paint(radio.lcd, surface.path, background, surface.x, surface.y))
    assert(#radio.draws == index and radio.peak == 1 and radio.peakBytes == 2 * surface.width * 22)
    art.reset()
    assert(not art.pending() and radio.live == 0)
end

local chapterBudget = 160 * 1024 + 6 * 136 * 176
art, radio = fixture(chapterBudget - 1)
radio.files[chapterMenu] = { 136, 176 }
assert(not art.open(chapterMenu) and not next(radio.opens), 'The chapter portrait needs its full decode budget.')
radio.available = chapterBudget
image, w, h = art.open(chapterMenu)
assert(image and w == 136 and h == 176 and radio.live == 1 and radio.opens[chapterMenu] == 1)
image = nil
art.reset()
assert(radio.live == 0 and radio.decodedBytes == 0)

print('Artwork smoke passed: placed title, story and Warden stripes, chapter portrait budget, reset, and safe decoder fallback.')

local display, artwork = ...
local lcd = display or lcd
local fill, rect, line = lcd.drawFilledRectangle, lcd.drawRectangle, lcd.drawLine
local text, facet, spark = lcd.drawText, lcd.drawFilledTriangle, lcd.drawFilledCircle
local rgb = lcd.RGB
local tiny, small, bold, medium = TINSIZE or SMLSIZE or 0, SMLSIZE or 0, BOLD or 0, MIDSIZE or 0
local solid = SOLID or 0
local ink, chamber, recess = rgb(0x07101A), rgb(0x10222D), rgb(0x0B1822)
local outline, glass, metal = rgb(0x2D5864), rgb(0x153541), rgb(0x326370)
local mist, light, cyan, warning = rgb(0x99BBC4), rgb(0xF1F9F7), rgb(0x82F2EC), rgb(0xFFD68B)
local portraitPath = "/SCRIPTS/BadReflex/quiet-warden.bmp"
local portrait, portraitTried
local saveDetails = {
    legacy = "This save is from an earlier version.",
    integrity = "The save seal doesn't match.",
    storage = "The SD save could not be read.",
    key = "The save key is missing or invalid.",
    write = "The new save could not be verified."
}

local function fitText(x, y, width, value, style, color)
    if lcd.sizeText and lcd.sizeText(value, style) > width then
        style = small
        if lcd.sizeText(value, style) > width then style = tiny end
    end
    text(x, y, value, color + style)
end

local function loadPortrait()
    local bitmap = artwork or Bitmap
    if not bitmap or not bitmap.open or not lcd.drawBitmap then return end
    local ok, image, width, height = pcall(bitmap.open, portraitPath)
    if not ok or not image then return end
    if width == nil or height == nil then
        local getSize = bitmap.getSize or Bitmap and Bitmap.getSize
        if not getSize then return end
        ok, width, height = pcall(getSize, image)
    end
    if ok and width == 128 and height == 160 then return image end
end

local function arch(left, right, shoulder, crown, color)
    line(left, 226, left, shoulder, solid, color)
    line(left, shoulder, 90, crown, solid, color)
    line(90, crown, right, shoulder, solid, color)
    line(right, shoulder, right, 226, solid, color)
end

local function drawWarden()
    fill(26, 83, 128, 160, recess)
    arch(36, 144, 136, 91, outline)
    arch(43, 137, 141, 102, glass)
    line(40, 231, 140, 231, solid, glass)
    line(51, 236, 129, 236, solid, outline)
    facet(41, 230, 90, 151, 139, 230, chamber)
    facet(52, 230, 90, 167, 127, 230, glass)
    facet(59, 148, 90, 117, 121, 148, metal)
    fill(59, 148, 62, 25, metal)
    facet(59, 173, 121, 173, 90, 198, metal)
    facet(61, 147, 90, 123, 90, 186, glass)
    facet(62, 174, 90, 188, 117, 174, glass)
    fill(69, 143, 42, 23, recess)
    fill(75, 149, 7, 12, ink)
    fill(98, 149, 7, 12, ink)
    fill(77, 151, 3, 8, cyan)
    fill(100, 151, 3, 8, cyan)
    spark(90, 174, 2, light)
    line(84, 183, 96, 183, solid, cyan)
    line(88, 201, 88, 226, solid, outline)
    line(92, 201, 92, 226, solid, metal)
end

local function toggleRow(y, value)
    fill(181, y, 271, 22, recess)
    rect(181, y, 271, 22, outline)
    fitText(191, y + 4, 212, value, small, light)
    rect(421, y + 6, 20, 10, metal)
    fill(424, y + 8, 5, 6, cyan)
end

local function frame(label, reason)
    local striped = artwork and artwork.paint and artwork.paint(lcd, portraitPath, ink, 26, 83)
    if striped then
        -- Clear the changing controls without erasing the portrait's already painted rows.
        fill(0, 0, 480, 83, ink)
        fill(0, 83, 26, 160, ink)
        fill(154, 83, 326, 160, ink)
        fill(0, 243, 480, 77, ink)
    else
        fill(0, 0, 480, 320, ink)
    end
    fill(21, 17, 7, 12, cyan)
    fitText(33, 15, 79, label, small, cyan)
    line(112, 23, 451, 23, solid, outline)
    fitText(24, 34, 426, "THE QUIET WARDEN", medium, light)
    fitText(25, 62, 427, reason, bold, warning)

    rect(21, 78, 138, 170, outline)
    line(21, 78, 38, 78, solid, cyan)
    line(21, 78, 21, 92, solid, cyan)
    line(141, 247, 158, 247, solid, cyan)
    line(158, 234, 158, 247, solid, cyan)
    if not striped then
        if not portraitTried then
            portraitTried = true
            portrait = loadPortrait()
        end
        if portrait then lcd.drawBitmap(portrait, 26, 83) else drawWarden() end
    end
end

local function tell(message)
    fill(180, 86, 2, 24, cyan)
    fitText(190, 89, 251, message, bold, light)
end

local function footer(action)
    line(22, 272, 455, 272, solid, outline)
    fill(22, 280, 127, 24, chamber)
    rect(22, 280, 127, 24, outline)
    fitText(31, 285, 108, "RTN - Exit", small, cyan)
    if action then
        fill(181, 280, 271, 24, chamber)
        rect(181, 280, 271, 24, outline)
        fitText(191, 285, 250, action, bold, cyan)
    end
end

local function draw(reason)
    frame("RF SAFETY", reason or "RF status is unavailable.")
    tell("I heard one of your lamps.")
    fitText(181, 126, 271, "Use an RF-off game model.", small, mist)
    line(181, 153, 451, 153, solid, outline)
    fitText(181, 166, 271, "Model Setup", bold, cyan)
    toggleRow(190, "Internal RF: Off")
    toggleRow(219, "External RF: Off")
    footer()
end

local function drawSave(progress, confirmFresh, resetFailed, reviewConfirmLabel)
    frame("SAVE CHECK", "Progress could not be verified.")
    tell("I can't read this seal.")
    local detail = resetFailed and "The fresh start was not saved." or progress and saveDetails[progress.reason]
    if detail then fitText(181, 124, 271, detail, small, warning) end
    line(181, 153, 451, 153, solid, outline)

    local action
    if progress and progress.canReset == true then
        if confirmFresh then
            fitText(181, 163, 271, "Starting fresh clears:", bold, cyan)
            fitText(181, 184, 271, "Chapter 1 score and checkpoint", small, light)
            fitText(181, 203, 271, "Chapter 1 controls and calibration", small, light)
            fitText(181, 222, 271, "Chapters 2 and 3 checkpoints", small, light)
            action = "ENTER - Start fresh"
        else
            fitText(181, 163, 271, "Review what a fresh start clears.", bold, light)
            if progress.hasBackup then
                fitText(181, 187, 271, "Verified backup available.", small, mist)
                fitText(181, 210, 271, "Exit and reopen Bad Reflex.", small, light)
            end
            action = (reviewConfirmLabel or "ENTER") .. " - Review reset"
        end
    else
        fitText(181, 163, 271, "Exit and reopen Bad Reflex.", bold, light)
        fitText(181, 187, 271, "Keep your current save files.", small, mist)
    end
    if resetFailed then fitText(181, 248, 271, "Your prior files were kept.", small, mist) end
    footer(action)
end

return { draw = draw, drawSave = drawSave }

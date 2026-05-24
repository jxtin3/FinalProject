-----------------------------------------------------------------------------------------
-- layout.lua
-- Responsive layout helpers: safe areas, font scaling, shared UI palette.
-- Fix: font objects are cached by (name+size) key to prevent leaking allocations.
-----------------------------------------------------------------------------------------

local widget = require("widget")

local M = {}

-- Design reference width (matches config.lua content width)
M.DESIGN_WIDTH = 360

-- Color palette (premium slate + wood accents)
M.colors = {
	background  = { 0.17, 0.20, 0.22 },      -- #2C3338
	panel       = { 0.24, 0.31, 0.37 },       -- #3D4F5F
	panelStroke = { 0.35, 0.42, 0.48 },       -- #5A6B7A
	accentWood  = { 0.55, 0.44, 0.28 },       -- #8B6F47
	accentGold  = { 0.77, 0.65, 0.45 },       -- #C4A574
	textPrimary = { 0.96, 0.96, 0.94 },       -- #F5F5F0
	textSecondary = { 0.72, 0.77, 0.82 },     -- #B8C5D0
	blockNeutral  = { 0.43, 0.50, 0.55 },     -- #6E7F8D
	blockPlayer   = { 0.75, 0.22, 0.17 },     -- #C0392B
	exitGap       = { 0.32, 0.38, 0.42 },
	overlayDim    = { 0, 0, 0, 0.65 },
}

--- Scale factor relative to design width
function M.getScale()
	return display.actualContentWidth / M.DESIGN_WIDTH
end

--- Scale a font size for current screen
function M.scaleFont(baseSize)
	return math.floor(baseSize * M.getScale() + 0.5)
end

--- Safe area metrics for notched devices
function M.getSafeInsets()
	local ox = display.safeScreenOriginX or 0
	local oy = display.safeScreenOriginY or 0
	local w  = display.safeActualContentWidth  or display.actualContentWidth
	local h  = display.safeActualContentHeight or display.actualContentHeight
	return ox, oy, w, h
end

--- Center of safe content area
function M.getSafeCenter()
	local ox, oy, w, h = M.getSafeInsets()
	return ox + w * 0.5, oy + h * 0.5
end

--- Position group at safe-area center
function M.centerGroup(group, x, y)
	group.anchorX = 0.5
	group.anchorY = 0.5
	local cx, cy = M.getSafeCenter()
	group.x = x or cx
	group.y = y or cy
end

--- Full-screen background rect in safe area
function M.createBackground(parent)
	local ox, oy, w, h = M.getSafeInsets()
	local bg = display.newRect(parent, ox + w * 0.5, oy + h * 0.5, w, h)
	bg:setFillColor(unpack(M.colors.background))
	return bg
end

--- Rounded panel for menus/overlays
function M.createPanel(parent, width, height, x, y)
	local panel = display.newRoundedRect(parent, x, y, width, height, 12)
	panel:setFillColor(unpack(M.colors.panel))
	panel.strokeWidth = 2
	panel:setStrokeColor(unpack(M.colors.panelStroke))
	return panel
end

--- Font cache: avoids re-allocating native font objects on every text/button call.
local fontCache = {}
local function getCachedFont(name, scaledSize)
	local key = name .. "_" .. tostring(scaledSize)
	if fontCache[key] then return fontCache[key] end
	local font = native.newFont(name, scaledSize)
	if not font then font = native.systemFont end
	fontCache[key] = font
	return font
end

--- Try native font with system fallback (cached)
function M.getFont(size, bold)
	local name      = bold and "HelveticaNeue-Bold" or "HelveticaNeue"
	local scaledSz  = M.scaleFont(size)
	local font      = getCachedFont(name, scaledSz)
	return font, scaledSz
end

--- Styled widget button
function M.makeButton(options)
	local label     = options.label    or "Button"
	local onRelease = options.onRelease or function() end
	local width     = options.width    or math.floor(200 * M.getScale())
	local height    = options.height   or math.floor(44  * M.getScale())

	local btn = widget.newButton({
		label          = label,
		width          = width,
		height         = height,
		shape          = "roundedRect",
		cornerRadius   = 8,
		fillColor      = {
			default = {
				M.colors.accentWood[1],
				M.colors.accentWood[2],
				M.colors.accentWood[3],
			},
			over = {
				M.colors.accentGold[1],
				M.colors.accentGold[2],
				M.colors.accentGold[3],
			},
		},
		labelColor = {
			default = { M.colors.textPrimary[1], M.colors.textPrimary[2], M.colors.textPrimary[3] },
		},
		font      = M.getFont(16, true),
		onRelease = onRelease,
	})
	return btn
end

--- Display text with theme colors
function M.newText(parent, str, x, y, size, bold, colorKey)
	local font, fontSize = M.getFont(size or 18, bold)
	local c   = M.colors[colorKey or "textPrimary"]
	local txt = display.newText({
		parent   = parent,
		text     = str,
		x        = x,
		y        = y,
		font     = font,
		fontSize = fontSize,
	})
	txt:setFillColor(c[1], c[2], c[3])
	return txt
end

return M

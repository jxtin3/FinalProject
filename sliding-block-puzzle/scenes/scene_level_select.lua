-----------------------------------------------------------------------------------------
-- scene_level_select.lua
-- Grid of 6 levels; locked until previous completed. Shows saved stars.
-- Fix: added missing "hide" event listener for complete Composer lifecycle.
-----------------------------------------------------------------------------------------

local composer    = require("composer")
local layout      = require("lib.layout")
local saveManager = require("lib.saveManager")
local levelsData  = require("data.levels")

local scene        = composer.newScene()
local uiGroup
local levelButtons = {}

local function starsString(count)
	local s = ""
	for i = 1, 3 do
		s = s .. (i <= count and "★" or "☆")
	end
	return s
end

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)
end

function scene:show(event)
	if event.phase ~= "will" then return end

	-- Rebuild grid each show (responsive + reflects latest save data)
	for _, btn in ipairs(levelButtons) do
		if btn.group then display.remove(btn.group) end
	end
	levelButtons = {}

	for i = uiGroup.numChildren, 1, -1 do
		display.remove(uiGroup[i])
	end

	layout.createBackground(uiGroup)

	local mode = composer.getVariable("selectedMode") or "basic"
	local cx   = layout.getSafeCenter()
	local _, oy, sw, sh = layout.getSafeInsets()
	local scale = layout.getScale()

	layout.newText(uiGroup, string.upper(mode) .. " Levels", cx, oy + 40 * scale, 22, true).align = "center"

	local cols   = 3
	local btnSize = 72 * scale
	local gap     = 16 * scale
	local gridW   = cols * btnSize + (cols - 1) * gap
	local startX  = cx - gridW * 0.5 + btnSize * 0.5
	local startY  = oy + sh * 0.35

	for levelNum = 1, levelsData.getLevelCount(mode) do
		local col = (levelNum - 1) % cols
		local row = math.floor((levelNum - 1) / cols)
		local x   = startX + col * (btnSize + gap)
		local y   = startY + row * (btnSize + gap)

		local unlocked = saveManager.isLevelUnlocked(mode, levelNum)
		local stars    = saveManager.getStars(mode, levelNum)

		local g = display.newGroup()
		uiGroup:insert(g)

		local tile = display.newRoundedRect(g, x, y, btnSize, btnSize, 10)
		if unlocked then
			tile:setFillColor(unpack(layout.colors.panel))
		else
			tile:setFillColor(0.2, 0.22, 0.24)
		end
		tile.strokeWidth = 2
		tile:setStrokeColor(unpack(layout.colors.panelStroke))

		local numText = layout.newText(g, tostring(levelNum), x, y - 8 * scale, 20, true)
		numText.align = "center"

		if not unlocked then
			layout.newText(g, "LOCK", x, y + 14 * scale, 11, false, "textSecondary").align = "center"
		elseif stars > 0 then
			local starTxt = layout.newText(g, starsString(stars), x, y + 14 * scale, 12, false, "accentGold")
			starTxt.align = "center"
		end

		if unlocked then
			local function goPlay()
				composer.setVariable("selectedLevel", levelNum)
				composer.gotoScene("scenes.scene_game", { effect = "fade", time = 250 })
			end
			tile:addEventListener("tap", goPlay)
			numText:addEventListener("tap", goPlay)
		end

		levelButtons[#levelButtons + 1] = { group = g }
	end

	local backBtn = layout.makeButton({
		label = "Back",
		width = 120 * scale,
		onRelease = function()
			composer.gotoScene("scenes.scene_mode_select", { effect = "slideRight", time = 300 })
		end,
	})
	backBtn.x = cx
	backBtn.y = oy + sh - 50 * scale
	uiGroup:insert(backBtn)
end

function scene:hide(event)
	-- Nothing critical; listener added for complete lifecycle compliance.
end

function scene:destroy()
	levelButtons = {}
	if uiGroup then
		display.remove(uiGroup)
		uiGroup = nil
	end
end

scene:addEventListener("create",  scene)
scene:addEventListener("show",    scene)
scene:addEventListener("hide",    scene)   -- ← was missing
scene:addEventListener("destroy", scene)

return scene

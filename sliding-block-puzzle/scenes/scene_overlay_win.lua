-----------------------------------------------------------------------------------------
-- scene_overlay_win.lua
-- Victory overlay: stars, fact of level, continue / exit.
-- Fix: added missing "hide" event listener.
-----------------------------------------------------------------------------------------

local composer     = require("composer")
local layout       = require("lib.layout")
local scoring      = require("lib.scoring")
local saveManager  = require("lib.saveManager")
local levelFacts   = require("data.levelFacts")
local levelsData   = require("data.levels")
local audioManager = require("lib.audioManager")

local scene   = composer.newScene()
local uiGroup

local function starsDisplay(n)
	local s = ""
	for i = 1, 3 do
		s = s .. (i <= n and "★" or "☆")
	end
	return s
end

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)
end

function scene:show(event)
	if event.phase ~= "will" then return end

	local params     = event.params or {}
	local mode       = params.mode       or "basic"
	local level      = params.level      or 1
	local moveCount  = params.moveCount  or 0
	local elapsedSec = params.elapsedSec or 0
	local parMoves   = params.parMoves   or 10
	local parTimeSec = params.parTimeSec or 90
	local quizAttempts = params.quizAttempts or composer.getVariable("quizAttempts") or 1
	local factKey    = params.factKey or (mode .. "_1")

	local stars = scoring.calculateStars(moveCount, parMoves, elapsedSec, parTimeSec, quizAttempts)
	saveManager.completeLevel(mode, level, stars)
	audioManager.playVictory()

	for i = uiGroup.numChildren, 1, -1 do
		display.remove(uiGroup[i])
	end

	local ox, oy, sw, sh = layout.getSafeInsets()
	local dim = display.newRect(uiGroup, ox + sw * 0.5, oy + sh * 0.5, sw, sh)
	dim:setFillColor(0, 0, 0, 0.6)

	local cx, cy = layout.getSafeCenter()
	local scale  = layout.getScale()

	layout.createPanel(uiGroup, 300 * scale, 400 * scale, cx, cy)

	layout.newText(uiGroup, "Level Complete!", cx, cy - 160 * scale, 24, true).align = "center"

	local starTxt = layout.newText(uiGroup, starsDisplay(stars), cx, cy - 110 * scale, 36, true, "accentGold")
	starTxt.align = "center"

	layout.newText(
		uiGroup,
		string.format("Moves: %d  |  Time: %ds", moveCount, elapsedSec),
		cx, cy - 65 * scale, 13, false, "textSecondary"
	).align = "center"

	layout.newText(uiGroup, "Fact of the Level", cx, cy - 30 * scale, 14, true, "accentGold").align = "center"

	local fact    = levelFacts[factKey] or "Physics is all around us — keep exploring!"
	local factTxt = layout.newText(uiGroup, fact, cx, cy + 20 * scale, 14, false)
	factTxt.width = 260 * scale
	factTxt.align = "center"

	local nextLevel = level + 1
	local hasNext   = levelsData.getLevel(mode, nextLevel) ~= nil

	local continueBtn = layout.makeButton({
		label = hasNext and "Continue" or "Level Select",
		width = 220 * scale,
		onRelease = function()
			composer.hideOverlay()
			if hasNext then
				composer.setVariable("selectedLevel", nextLevel)
				composer.gotoScene("scenes.scene_game", { effect = "fade", time = 250 })
			else
				composer.gotoScene("scenes.scene_level_select", { effect = "slideLeft", time = 300 })
			end
		end,
	})
	continueBtn.x = cx
	continueBtn.y = cy + 100 * scale
	uiGroup:insert(continueBtn)

	local exitBtn = layout.makeButton({
		label = "Exit",
		width = 220 * scale,
		onRelease = function()
			composer.hideOverlay()
			composer.gotoScene("scenes.scene_menu", { effect = "fade", time = 300 })
		end,
	})
	exitBtn.x = cx
	exitBtn.y = cy + 155 * scale
	uiGroup:insert(exitBtn)
end

function scene:hide(event)
	-- Nothing critical to do here, but listener is required for clean lifecycle.
end

function scene:destroy()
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

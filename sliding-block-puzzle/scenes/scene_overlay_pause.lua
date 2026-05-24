-----------------------------------------------------------------------------------------
-- scene_overlay_pause.lua
-- Transparent pause overlay: resume, exit, audio toggles.
-- Fixes:
--   • Sets/clears composer variable "gamePaused" so scene_game timer can check it.
--   • composer.hideOverlay now uses the documented table form.
-----------------------------------------------------------------------------------------

local composer      = require("composer")
local layout        = require("lib.layout")
local audioManager  = require("lib.audioManager")

local scene   = composer.newScene()
local uiGroup

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)

	local ox, oy, sw, sh = layout.getSafeInsets()
	local dim = display.newRect(uiGroup, ox + sw * 0.5, oy + sh * 0.5, sw, sh)
	dim:setFillColor(0, 0, 0, 0.65)

	local cx, cy = layout.getSafeCenter()
	local scale  = layout.getScale()

	layout.createPanel(uiGroup, 280 * scale, 320 * scale, cx, cy)

	layout.newText(uiGroup, "Paused", cx, cy - 110 * scale, 26, true).align = "center"

	local resumeBtn = layout.makeButton({
		label = "Resume",
		width = 200 * scale,
		onRelease = function()
			-- clear pause flag BEFORE hiding so the timer can restart cleanly
			composer.setVariable("gamePaused", false)
			composer.hideOverlay({ effect = "fade", time = 200 })
		end,
	})
	resumeBtn.x = cx
	resumeBtn.y = cy - 40 * scale
	uiGroup:insert(resumeBtn)

	local musicBtn
	musicBtn = layout.makeButton({
		label  = audioManager.musicLabel(),
		width  = 200 * scale,
		height = 40 * scale,
		onRelease = function()
			audioManager.toggleMusic()
			musicBtn:setLabel(audioManager.musicLabel())
		end,
	})
	musicBtn.x = cx
	musicBtn.y = cy + 20 * scale
	uiGroup:insert(musicBtn)

	local sfxBtn
	sfxBtn = layout.makeButton({
		label  = audioManager.sfxLabel(),
		width  = 200 * scale,
		height = 40 * scale,
		onRelease = function()
			audioManager.toggleSfx()
			sfxBtn:setLabel(audioManager.sfxLabel())
		end,
	})
	sfxBtn.x = cx
	sfxBtn.y = cy + 70 * scale
	uiGroup:insert(sfxBtn)

	local exitBtn = layout.makeButton({
		label = "Exit to Menu",
		width = 200 * scale,
		onRelease = function()
			composer.setVariable("gamePaused", false)
			composer.hideOverlay()
			composer.gotoScene("scenes.scene_menu", { effect = "fade", time = 300 })
		end,
	})
	exitBtn.x = cx
	exitBtn.y = cy + 120 * scale
	uiGroup:insert(exitBtn)
end

function scene:show(event)
	if event.phase == "will" then
		-- Signal scene_game to freeze its timer tick
		composer.setVariable("gamePaused", true)
	end
end

function scene:hide(event)
	if event.phase == "did" then
		-- Ensure flag is cleared if overlay is hidden by any means
		composer.setVariable("gamePaused", false)
	end
end

function scene:destroy()
	if uiGroup then
		display.remove(uiGroup)
		uiGroup = nil
	end
end

scene:addEventListener("create",  scene)
scene:addEventListener("show",    scene)
scene:addEventListener("hide",    scene)
scene:addEventListener("destroy", scene)

return scene

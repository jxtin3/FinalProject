-----------------------------------------------------------------------------------------
-- scene_mode_select.lua
-- Difficulty selection: Basic, Normal, Hard.
-----------------------------------------------------------------------------------------

local composer = require("composer")
local layout = require("lib.layout")

local scene = composer.newScene()
local uiGroup

local modes = {
	{ key = "basic", label = "Basic", desc = "Gentle puzzles for beginners" },
	{ key = "normal", label = "Normal", desc = "Balanced challenge" },
	{ key = "hard", label = "Hard", desc = "Dense blocks, tight par" },
}

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)
	layout.createBackground(uiGroup)

	local cx, cy = layout.getSafeCenter()
	local scale = layout.getScale()

	layout.newText(uiGroup, "Select Difficulty", cx, 60 * scale, 24, true).align = "center"

	local startY = cy - 60 * scale
	local spacing = 95 * scale

	for i, mode in ipairs(modes) do
		local btn = layout.makeButton({
			label = mode.label,
			width = 260 * scale,
			height = 50 * scale,
			onRelease = function()
				composer.setVariable("selectedMode", mode.key)
				composer.gotoScene("scenes.scene_level_select", { effect = "slideLeft", time = 300 })
			end,
		})
		btn.x = cx
		btn.y = startY + (i - 1) * spacing
		uiGroup:insert(btn)

		local desc = layout.newText(uiGroup, mode.desc, cx, btn.y + 28 * scale, 12, false, "textSecondary")
		desc.align = "center"
	end

	local backBtn = layout.makeButton({
		label = "Back",
		width = 120 * scale,
		onRelease = function()
			composer.gotoScene("scenes.scene_menu", { effect = "slideRight", time = 300 })
		end,
	})
	local _, oy, _, sh = layout.getSafeInsets()
	backBtn.x = cx
	backBtn.y = oy + sh - 50 * scale
	uiGroup:insert(backBtn)
end

function scene:destroy()
	if uiGroup then
		display.remove(uiGroup)
		uiGroup = nil
	end
end

scene:addEventListener("create", scene)
scene:addEventListener("destroy", scene)

return scene

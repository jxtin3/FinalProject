-----------------------------------------------------------------------------------------
-- scene_menu.lua
-- Main menu: title, Play, Settings (audio toggles).
-----------------------------------------------------------------------------------------

local composer = require("composer")
local layout = require("lib.layout")
local audioManager = require("lib.audioManager")

local scene = composer.newScene()

local uiGroup
local settingsVisible = false
local settingsGroup

local function destroySettings()
	if settingsGroup then
		display.remove(settingsGroup)
		settingsGroup = nil
	end
	settingsVisible = false
end

local function buildSettings()
	destroySettings()
	local cx, cy = layout.getSafeCenter()
	local scale = layout.getScale()
	settingsGroup = display.newGroup()
	uiGroup:insert(settingsGroup)

	local panelW = 280 * scale
	local panelH = 220 * scale
	layout.createPanel(settingsGroup, panelW, panelH, cx, cy + 40 * scale)

	layout.newText(settingsGroup, "Settings", cx, cy - 20 * scale, 20, true).align = "center"

	local musicBtn
	musicBtn = layout.makeButton({
		label = audioManager.musicLabel(),
		width = 220 * scale,
		onRelease = function()
			audioManager.toggleMusic()
			if musicBtn and musicBtn.setLabel then
				musicBtn:setLabel(audioManager.musicLabel())
			end
		end,
	})
	musicBtn.x = cx
	musicBtn.y = cy + 15 * scale
	settingsGroup:insert(musicBtn)

	local sfxBtn
	sfxBtn = layout.makeButton({
		label = audioManager.sfxLabel(),
		width = 220 * scale,
		onRelease = function()
			audioManager.toggleSfx()
			if sfxBtn and sfxBtn.setLabel then
				sfxBtn:setLabel(audioManager.sfxLabel())
			end
		end,
	})
	sfxBtn.x = cx
	sfxBtn.y = cy + 65 * scale
	settingsGroup:insert(sfxBtn)

	local backBtn = layout.makeButton({
		label = "Back",
		width = 220 * scale,
		onRelease = function()
			destroySettings()
		end,
	})
	backBtn.x = cx
	backBtn.y = cy + 115 * scale
	settingsGroup:insert(backBtn)

	settingsVisible = true
end

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)

	layout.createBackground(uiGroup)

	local cx, cy = layout.getSafeCenter()
	local title = layout.newText(uiGroup, "Sliding Block\nPuzzle", cx, cy - 120 * layout.getScale(), 28, true)
	title.align = "center"

	local playBtn = layout.makeButton({
		label = "Play",
		width = 220 * layout.getScale(),
		onRelease = function()
			composer.gotoScene("scenes.scene_mode_select", { effect = "slideLeft", time = 300 })
		end,
	})
	playBtn.x = cx
	playBtn.y = cy - 20 * layout.getScale()
	uiGroup:insert(playBtn)

	local settingsBtn = layout.makeButton({
		label = "Settings",
		width = 220 * layout.getScale(),
		onRelease = function()
			if settingsVisible then
				destroySettings()
			else
				buildSettings()
			end
		end,
	})
	settingsBtn.x = cx
	settingsBtn.y = cy + 50 * layout.getScale()
	uiGroup:insert(settingsBtn)

	layout.newText(uiGroup, "Learn physics while you play", cx, cy + 130 * layout.getScale(), 14, false, "textSecondary").align = "center"
end

function scene:show(event)
	if event.phase == "did" then
		audioManager.playMusic()
	end
end

function scene:hide(event)
	if event.phase == "will" then
		destroySettings()
	end
end

function scene:destroy()
	destroySettings()
	if uiGroup then
		display.remove(uiGroup)
		uiGroup = nil
	end
end

scene:addEventListener("create", scene)
scene:addEventListener("show", scene)
scene:addEventListener("hide", scene)
scene:addEventListener("destroy", scene)

return scene

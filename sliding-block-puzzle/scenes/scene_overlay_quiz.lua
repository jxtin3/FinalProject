-----------------------------------------------------------------------------------------
-- scene_overlay_quiz.lua
-- Educational trivia after solving puzzle. Wrong = hint + retry; correct -> win.
-- Fixes:
--   • Added "hide" event listener (was missing — caused nil crash on mid-shake dismiss).
--   • shakePanel cancels any running transition on hide.
--   • Shake uses absolute target X instead of cumulative offset.
-----------------------------------------------------------------------------------------

local composer  = require("composer")
local layout    = require("lib.layout")
local quizData  = require("data.quizQuestions")

local scene           = composer.newScene()
local uiGroup
local params
local currentQuestion
local hintText
local panelGroup
local quizAttempts    = 0
local shakeTransition = nil   -- track in-flight shake so we can cancel it on hide

local function cancelShake()
	if shakeTransition then
		transition.cancel(shakeTransition)
		shakeTransition = nil
	end
end

local function shakePanel()
	if not panelGroup then return end
	cancelShake()  -- cancel any previous shake before starting a new one

	-- Use a fixed origin X so the animation is not cumulative
	local originX = panelGroup.x
	shakeTransition = transition.to(panelGroup, {
		time = 50,
		x    = originX + 8,
		onComplete = function()
			if not panelGroup then return end
			shakeTransition = transition.to(panelGroup, {
				time = 50,
				x    = originX - 8,
				onComplete = function()
					if not panelGroup then return end
					shakeTransition = transition.to(panelGroup, {
						time = 50,
						x    = originX,
						onComplete = function()
							shakeTransition = nil
						end,
					})
				end,
			})
		end,
	})
end

local function showWinOverlay()
	composer.hideOverlay()
	composer.showOverlay("scenes.scene_overlay_win", {
		isModal = true,
		params = {
			mode          = params.mode,
			level         = params.level,
			moveCount     = params.moveCount,
			elapsedSec    = params.elapsedSec,
			parMoves      = params.parMoves,
			parTimeSec    = params.parTimeSec,
			factKey       = params.factKey,
			quizAttempts  = quizAttempts,
		},
	})
end

local function onAnswer(selectedIndex)
	if not currentQuestion then return end
	if selectedIndex == currentQuestion.correctIndex then
		composer.setVariable("quizAttempts", quizAttempts)
		showWinOverlay()
	else
		quizAttempts = quizAttempts + 1
		composer.setVariable("quizAttempts", quizAttempts)
		if hintText then
			hintText.text      = "Hint: " .. currentQuestion.hint
			hintText.isVisible = true
		end
		shakePanel()
	end
end

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)
end

function scene:show(event)
	if event.phase ~= "will" then return end

	params       = event.params or {}
	quizAttempts = composer.getVariable("quizAttempts") or 0

	for i = uiGroup.numChildren, 1, -1 do
		display.remove(uiGroup[i])
	end

	local ox, oy, sw, sh = layout.getSafeInsets()
	local dim = display.newRect(uiGroup, ox + sw * 0.5, oy + sh * 0.5, sw, sh)
	dim:setFillColor(0, 0, 0, 0.55)

	local cx, cy = layout.getSafeCenter()
	local scale  = layout.getScale()

	panelGroup = display.newGroup()
	uiGroup:insert(panelGroup)

	layout.createPanel(panelGroup, 300 * scale, 380 * scale, cx, cy)

	layout.newText(panelGroup, "Quick Quiz", cx, cy - 150 * scale, 22, true).align = "center"

	currentQuestion = quizData.getQuestionForLevel(params.mode, params.level)

	local qWrap = layout.newText(panelGroup, currentQuestion.question, cx, cy - 90 * scale, 15, false)
	qWrap.width = 260 * scale
	qWrap.align = "center"

	hintText = layout.newText(panelGroup, "", cx, cy + 130 * scale, 13, false, "textSecondary")
	hintText.width     = 260 * scale
	hintText.align     = "center"
	hintText.isVisible = false

	local startY = cy - 20 * scale
	for i, choice in ipairs(currentQuestion.choices) do
		local btn = layout.makeButton({
			label  = choice,
			width  = 260 * scale,
			height = 40 * scale,
			onRelease = function()
				onAnswer(i)
			end,
		})
		btn.x = cx
		btn.y = startY + (i - 1) * 48 * scale
		panelGroup:insert(btn)
	end
end

function scene:hide(event)
	if event.phase == "will" then
		-- Cancel any running shake before the overlay is torn down
		cancelShake()
	end
end

function scene:destroy()
	cancelShake()
	panelGroup = nil
	hintText   = nil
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

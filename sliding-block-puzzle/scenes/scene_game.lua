-----------------------------------------------------------------------------------------
-- scene_game.lua
-- Core gameplay: 6x6 board, touch drag, timer, moves, pause, win -> quiz overlay.
--
-- Fixes applied:
--   • Removed unused constants MOVE_COMMIT_FRACTION and HIT_PAD_CELLS.
--   • isOverlayShowing() replaced by composer variable "gamePaused" (reliable API).
--   • EXIT marker repositioned outside the board boundary (right edge + arrow).
--   • scene:destroy no longer double-removes boardGroup (it is already in uiGroup).
--   • dragStartState guarded in "ended" when block is nil.
-----------------------------------------------------------------------------------------

local composer     = require("composer")
local layout       = require("lib.layout")
local puzzleEngine = require("lib.puzzleEngine")
local levelsData   = require("data.levels")
local audioManager = require("lib.audioManager")

local scene = composer.newScene()

local GRID = puzzleEngine.GRID_SIZE
local MIN_CELL = 8

local uiGroup
local boardGroup
local engine
local levelDef
local cellSize    = MIN_CELL
local boardOriginX = 0
local boardOriginY = 0

local blockViews  = {}
local moveCount   = 0
local elapsedSec  = 0
local timerId
local boardFrozen = false

-- Drag state
local dragBlockId
local dragStartRow
local dragStartCol
local dragStartW
local dragStartH
local dragStartState
local dragAxis
local previewOffset = 0
local touchStartX
local touchStartY

local hudTimeText
local hudMoveText

-----------------------------------------------------------------------------------------
-- Helpers
-----------------------------------------------------------------------------------------

local function safeFill(obj, color)
	if obj and color then
		obj:setFillColor(color[1], color[2], color[3])
	end
end

local function modeLabel(mode)
	mode = tostring(mode or "basic")
	return mode:sub(1, 1):upper() .. mode:sub(2)
end

--- Pixel center and size for a block on the board (content coordinates)
local function gridToPixel(row, col, bw, bh)
	local cs = math.max(cellSize, MIN_CELL)
	local pw = math.max(MIN_CELL, (bw or 1) * cs - 4)
	local ph = math.max(MIN_CELL, (bh or 1) * cs - 4)
	local ox = (boardOriginX or 0) + (col or 0) * cs
	local oy = (boardOriginY or 0) + (row or 0) * cs
	return ox + pw * 0.5, oy + ph * 0.5, pw, ph
end

local function resetDragState()
	dragBlockId   = nil
	dragStartState = nil
	previewOffset  = 0
	touchStartX    = nil
	touchStartY    = nil
end

local function stopTimer()
	if timerId then
		timer.cancel(timerId)
		timerId = nil
	end
end

--- Use the composer variable set by scene_overlay_pause instead of the undocumented
--- composer.getSceneName("overlay") API which is not guaranteed across Solar2D builds.
local function isGamePaused()
	return composer.getVariable("gamePaused") == true
end

local function startTimer()
	stopTimer()
	timerId = timer.performWithDelay(1000, function()
		if boardFrozen or not hudTimeText then return end
		if isGamePaused() then return end
		elapsedSec = elapsedSec + 1
		hudTimeText.text = string.format("Time: %ds", elapsedSec)
	end, -1)
end

local function updateHud()
	if hudMoveText and levelDef then
		hudMoveText.text = string.format("Moves: %d / Par %d", moveCount, levelDef.parMoves or 0)
	end
end

local function syncBlockView(block)
	if not block or not block.id then return end
	local view = blockViews[block.id]
	if not view or not view.group or not view.rect then return end

	local ok, err = pcall(function()
		local x, y, w, h = gridToPixel(block.row, block.col, block.w, block.h)
		view.group.x = x
		view.group.y = y
		if view.baseW and view.baseW > 0 and view.baseH and view.baseH > 0 then
			view.rect.xScale = w / view.baseW
			view.rect.yScale = h / view.baseH
		end
	end)
	if not ok then
		print("syncBlockView error:", err)
	end
end

local function freezeBoard()
	boardFrozen = true
	stopTimer()
	resetDragState()
end

local function onWin()
	if boardFrozen or not levelDef then return end
	freezeBoard()
	composer.setVariable("quizAttempts", 0)
	composer.showOverlay("scenes.scene_overlay_quiz", {
		isModal = true,
		params = {
			mode       = composer.getVariable("selectedMode"),
			level      = composer.getVariable("selectedLevel"),
			moveCount  = moveCount,
			elapsedSec = elapsedSec,
			parMoves   = levelDef.parMoves,
			parTimeSec = levelDef.parTimeSec,
			factKey    = levelDef.factKey,
		},
	})
end

-----------------------------------------------------------------------------------------
-- Drag direction from finger delta
-----------------------------------------------------------------------------------------

local function getDragDirection(block, dx, dy)
	if not block then return 0, 0 end
	if block.axis == "h" then
		if math.abs(dx) >= math.abs(dy) then
			return 0, dx >= 0 and 1 or -1
		end
	else
		if math.abs(dy) >= math.abs(dx) then
			return dy >= 0 and 1 or -1, 0
		end
	end
	return 0, 0
end

-----------------------------------------------------------------------------------------
-- Touch handler (attached per block group)
-----------------------------------------------------------------------------------------

local function onBlockTouch(event)
	if boardFrozen or not engine then
		return false
	end

	local phase  = event.phase
	local target = event.target
	if not target or not target._blockId then
		return false
	end

	local blockId = target._blockId
	local view    = blockViews[blockId]

	if phase == "began" then
		local block = puzzleEngine.getBlock(engine, blockId)
		if not block then return false end

		dragBlockId   = blockId
		dragStartRow  = block.row
		dragStartCol  = block.col
		dragStartW    = block.w
		dragStartH    = block.h
		dragAxis      = block.axis
		previewOffset = 0
		touchStartX   = event.x
		touchStartY   = event.y

		local st = puzzleEngine.getState(engine)
		if st then
			dragStartState = puzzleEngine.cloneState(st)
		end
		return true

	elseif phase == "moved" and dragBlockId == blockId then
		local block = puzzleEngine.getBlock(engine, blockId)
		if not block or not dragStartState then return true end

		local startX = event.xStart or touchStartX or event.x
		local startY = event.yStart or touchStartY or event.y
		local dx = (event.x or 0) - startX
		local dy = (event.y or 0) - startY
		local dRow, dCol = getDragDirection(block, dx, dy)
		if dRow == 0 and dCol == 0 then return true end

		puzzleEngine.setState(engine, dragStartState)
		local maxSteps = puzzleEngine.maxSlideSteps(engine, blockId, dRow, dCol)
		puzzleEngine.setState(engine, dragStartState)

		local cs = math.max(cellSize, MIN_CELL)
		local pixelDelta
		if dCol ~= 0 then
			pixelDelta = dx / cs
		else
			pixelDelta = dy / cs
		end
		previewOffset = math.max(-maxSteps, math.min(maxSteps, pixelDelta))

		if view and view.group then
			local bx, by = gridToPixel(dragStartRow, dragStartCol, dragStartW, dragStartH)
			if dragAxis == "h" then
				view.group.x = bx + previewOffset * cs
				view.group.y = by
			else
				view.group.x = bx
				view.group.y = by + previewOffset * cs
			end
		end
		return true

	elseif (phase == "ended" or phase == "cancelled") and dragBlockId == blockId then
		local block = puzzleEngine.getBlock(engine, blockId)
		if block and dragStartState then
			puzzleEngine.setState(engine, dragStartState)
			block = puzzleEngine.getBlock(engine, blockId)

			local steps = 0
			if math.abs(previewOffset) >= 0.35 then
				local dRow, dCol = 0, 0
				if dragAxis == "h" then
					dCol = previewOffset > 0 and 1 or -1
				else
					dRow = previewOffset > 0 and 1 or -1
				end
				local numSteps = math.floor(math.abs(previewOffset) + 0.5)
				steps = puzzleEngine.moveSteps(engine, blockId, dRow, dCol, numSteps)
			end

			if block then syncBlockView(block) end

			if steps > 0 then
				moveCount = moveCount + 1
				updateHud()
				pcall(function() audioManager.playSlide() end)
				if puzzleEngine.isWin(engine) then
					onWin()
				end
			end
		elseif block then
			syncBlockView(block)
		end

		resetDragState()
		return true
	end

	return false
end

-----------------------------------------------------------------------------------------
-- Build / draw board
-----------------------------------------------------------------------------------------

local function buildBoard()
	if boardGroup then
		display.remove(boardGroup)
		boardGroup = nil
	end
	blockViews = {}
	resetDragState()

	if not uiGroup or not engine or not levelDef then return end

	boardGroup = display.newGroup()
	uiGroup:insert(boardGroup)

	local ox, oy, sw, sh = layout.getSafeInsets()
	local avail    = math.max(math.min(sw, sh) * 0.72, GRID * MIN_CELL)
	cellSize       = avail / GRID
	local boardSize = cellSize * GRID
	boardOriginX   = ox + (sw - boardSize) * 0.5
	boardOriginY   = oy + sh * 0.22

	local boardCx = boardOriginX + boardSize * 0.5
	local boardCy = boardOriginY + boardSize * 0.5

	-- Board background
	local boardBg = display.newRoundedRect(boardGroup, boardCx, boardCy, boardSize + 8, boardSize + 8, 6)
	safeFill(boardBg, layout.colors.panel)
	boardBg.strokeWidth = 2
	if layout.colors.panelStroke then
		boardBg:setStrokeColor(
			layout.colors.panelStroke[1],
			layout.colors.panelStroke[2],
			layout.colors.panelStroke[3]
		)
	end

	-- Cell grid
	for r = 0, GRID - 1 do
		for c = 0, GRID - 1 do
			local cx, cy = gridToPixel(r, c, 1, 1)
			local cell = display.newRect(boardGroup, cx, cy, math.max(4, cellSize - 2), math.max(4, cellSize - 2))
			if engine.walls and engine.walls[r] and engine.walls[r][c] then
				cell:setFillColor(0.15, 0.17, 0.19)
			else
				cell:setFillColor(0.28, 0.32, 0.36)
			end
			cell.alpha = 0.5
		end
	end

	-- EXIT marker: positioned OUTSIDE the board, right of the right wall
	-- This makes it clearly visible and not hidden behind a wall tile.
	local exitRow    = levelDef.exitRow or 2
	local cs         = math.max(cellSize, MIN_CELL)
	local exitMarkerX = boardOriginX + boardSize + cs * 0.45   -- just right of board edge
	local exitMarkerY = boardOriginY + (exitRow + 0.5) * cs    -- vertically centred on exit row

	-- Arrow/indicator drawn as a small notch + label outside the board
	local arrowSize = math.max(10, cs * 0.4)
	local arrow = display.newText({
		parent   = boardGroup,
		text     = "►",
		x        = exitMarkerX,
		y        = exitMarkerY,
		font     = native.systemFont,
		fontSize = layout.scaleFont(arrowSize),
	})
	safeFill(arrow, layout.colors.accentGold)

	local exitLabel = display.newText({
		parent   = boardGroup,
		text     = "EXIT",
		x        = exitMarkerX + arrowSize * layout.getScale(),
		y        = exitMarkerY,
		font     = native.systemFont,
		fontSize = layout.scaleFont(9),
	})
	safeFill(exitLabel, layout.colors.accentGold)

	-- Blocks
	local blocks = puzzleEngine.getBlocks(engine)
	if not blocks then return end

	for i = 1, #blocks do
		local block = blocks[i]
		if block and block.id then
			local g = display.newGroup()
			boardGroup:insert(g)

			local x, y, w, h = gridToPixel(block.row, block.col, block.w, block.h)
			g.x = x
			g.y = y

			local rect = display.newRoundedRect(g, 0, 0, w, h, 6)
			if block.isPlayer then
				safeFill(rect, layout.colors.blockPlayer)
			else
				safeFill(rect, layout.colors.blockNeutral)
			end
			rect.strokeWidth = 1
			rect:setStrokeColor(0.9, 0.9, 0.85)

			rect._blockId = block.id
			g._blockId    = block.id
			rect.isHitTestable = true
			g.isHitTestable    = true

			rect:addEventListener("touch", onBlockTouch)
			g:addEventListener("touch", onBlockTouch)

			blockViews[block.id] = {
				group  = g,
				rect   = rect,
				baseW  = w,
				baseH  = h,
			}
		end
	end
end

-----------------------------------------------------------------------------------------
-- Scene lifecycle
-----------------------------------------------------------------------------------------

function scene:create()
	uiGroup = display.newGroup()
	self.view:insert(uiGroup)
end

function scene:show(event)
	if event.phase == "did" then
		startTimer()
		return
	end
	if event.phase ~= "will" then return end

	stopTimer()
	resetDragState()

	if not uiGroup then return end

	for i = uiGroup.numChildren, 1, -1 do
		local child = uiGroup[i]
		if child then display.remove(child) end
	end

	layout.createBackground(uiGroup)

	local mode     = composer.getVariable("selectedMode") or "basic"
	local levelNum = tonumber(composer.getVariable("selectedLevel")) or 1
	levelDef = levelsData.getLevel(mode, levelNum)

	if not levelDef then
		composer.gotoScene("scenes.scene_level_select", { effect = "fade", time = 200 })
		return
	end

	engine = puzzleEngine.new(levelDef)
	if not engine then
		composer.gotoScene("scenes.scene_level_select", { effect = "fade", time = 200 })
		return
	end
	moveCount   = 0
	elapsedSec  = 0
	boardFrozen = false
	-- Ensure pause flag is cleared when entering the game scene fresh
	composer.setVariable("gamePaused", false)

	local ox, oy, sw, sh = layout.getSafeInsets()
	local cx = ox + sw * 0.5

	layout.newText(
		uiGroup,
		string.format("%s — Level %d", modeLabel(mode), levelNum),
		cx,
		oy + 28 * layout.getScale(),
		18,
		true
	)

	hudTimeText = layout.newText(uiGroup, "Time: 0s",    cx - 70 * layout.getScale(), oy + 55 * layout.getScale(), 14, false, "textSecondary")
	hudMoveText = layout.newText(
		uiGroup,
		string.format("Moves: 0 / Par %d", levelDef.parMoves or 0),
		cx + 50 * layout.getScale(),
		oy + 55 * layout.getScale(),
		14,
		false,
		"textSecondary"
	)

	buildBoard()

	local pauseBtn = layout.makeButton({
		label  = "Pause",
		width  = 90 * layout.getScale(),
		height = 36 * layout.getScale(),
		onRelease = function()
			if not boardFrozen then
				composer.showOverlay("scenes.scene_overlay_pause", { isModal = true })
			end
		end,
	})
	pauseBtn.x = cx
	pauseBtn.y = oy + sh - 40 * layout.getScale()
	uiGroup:insert(pauseBtn)

	local hint = layout.newText(uiGroup, "Drag blocks — guide red to EXIT ►", cx, oy + sh - 75 * layout.getScale(), 12, false, "textSecondary")
	if hint then hint.align = "center" end
end

function scene:hide(event)
	if event.phase == "will" then
		stopTimer()
		resetDragState()
	end
end

function scene:destroy()
	stopTimer()
	resetDragState()
	blockViews = {}
	engine     = nil
	levelDef   = nil
	-- boardGroup is a child of uiGroup; removing uiGroup below is sufficient.
	-- Do NOT call display.remove(boardGroup) separately to avoid double-remove.
	boardGroup = nil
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

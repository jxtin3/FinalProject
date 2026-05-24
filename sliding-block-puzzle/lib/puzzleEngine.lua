-----------------------------------------------------------------------------------------
-- puzzleEngine.lua
-- Pure 6x6 sliding-block logic: axis-locked moves, collision, win detection.
-- Fix: maxSlideSteps now guards against a zero-direction vector (infinite loop).
-----------------------------------------------------------------------------------------

local M = {}

M.GRID_SIZE = 6

local function copyBlock(b)
	return {
		id       = b.id,
		row      = b.row,
		col      = b.col,
		w        = b.w,
		h        = b.h,
		axis     = b.axis,
		isPlayer = b.isPlayer,
	}
end

--- Build wall grid from level definition (border + optional custom walls)
local function buildWalls(levelDef)
	local n     = M.GRID_SIZE
	local walls = {}
	for r = 0, n - 1 do
		walls[r] = {}
		for c = 0, n - 1 do
			walls[r][c] = false
		end
	end

	-- Border walls
	for c = 0, n - 1 do
		walls[0][c]     = true
		walls[n - 1][c] = true
	end
	for r = 0, n - 1 do
		walls[r][0] = true
	end
	-- Right border has an exit gap (one row — player block is 1 cell tall)
	local exitRow = levelDef.exitRow or 2
	walls[exitRow][n - 1] = false

	-- Custom wall strings (6 rows of 6 chars, '#' = wall)
	if levelDef.walls then
		for r = 1, #levelDef.walls do
			local line = levelDef.walls[r]
			for c = 1, #line do
				local ch = line:sub(c, c)
				if ch == "#" then
					walls[r - 1][c - 1] = true
				elseif ch == "." then
					walls[r - 1][c - 1] = false
				end
			end
		end
	end

	return walls
end

--- Check if block cells are free (excluding optional ignoreId)
local function canPlace(engine, block, row, col, ignoreId)
	if not engine or not block then return false end
	local n = M.GRID_SIZE
	if row < 0 or col < 0 or row + block.h > n or col + block.w > n then
		return false
	end
	for r = row, row + block.h - 1 do
		for c = col, col + block.w - 1 do
			if engine.walls and engine.walls[r] and engine.walls[r][c] then
				return false
			end
			local occ = engine.occupancy and engine.occupancy[r] and engine.occupancy[r][c]
			if occ and occ ~= ignoreId then
				return false
			end
		end
	end
	return true
end

local function rebuildOccupancy(engine)
	local n = M.GRID_SIZE
	engine.occupancy = {}
	for r = 0, n - 1 do
		engine.occupancy[r] = {}
		for c = 0, n - 1 do
			engine.occupancy[r][c] = nil
		end
	end
	for _, block in ipairs(engine.blocks) do
		for r = block.row, block.row + block.h - 1 do
			for c = block.col, block.col + block.w - 1 do
				engine.occupancy[r][c] = block.id
			end
		end
	end
end

--- Auto-correct axis from block shape if missing/wrong
local function normalizeBlock(block)
	if block.w > block.h then
		block.axis = "h"
	elseif block.h > block.w then
		block.axis = "v"
	elseif not block.axis then
		block.axis = "h"
	end
end

--- Returns true if level layout is valid (no overlaps, inside grid, not on walls)
function M.validateLevel(levelDef)
	if not levelDef or not levelDef.blocks then
		return false, "no blocks"
	end

	local n    = M.GRID_SIZE
	local grid = {}
	for r = 0, n - 1 do
		grid[r] = {}
		for c = 0, n - 1 do
			grid[r][c] = false
		end
	end

	local walls = buildWalls(levelDef)

	for _, block in ipairs(levelDef.blocks) do
		normalizeBlock(block)
		if block.row < 0 or block.col < 0 or block.row + block.h > n or block.col + block.w > n then
			return false, "block " .. tostring(block.id) .. " out of bounds"
		end
		for r = block.row, block.row + block.h - 1 do
			for c = block.col, block.col + block.w - 1 do
				if walls[r][c] then
					return false, "block " .. tostring(block.id) .. " on wall"
				end
				if grid[r][c] then
					return false, "block " .. tostring(block.id) .. " overlaps another"
				end
				grid[r][c] = true
			end
		end
	end
	return true
end

function M.new(levelDef)
	if not levelDef or not levelDef.blocks then
		return nil
	end

	local ok, err = M.validateLevel(levelDef)
	if not ok then
		print("puzzleEngine: invalid level -", err)
		return nil
	end

	local engine = {
		levelDef   = levelDef,
		walls      = buildWalls(levelDef),
		blocks     = {},
		occupancy  = {},
	}

	for _, b in ipairs(levelDef.blocks) do
		local block = copyBlock(b)
		normalizeBlock(block)
		engine.blocks[#engine.blocks + 1] = block
	end
	rebuildOccupancy(engine)
	return engine
end

function M.getBlocks(engine)
	return engine.blocks
end

function M.getBlock(engine, id)
	for _, b in ipairs(engine.blocks) do
		if b.id == id then return b end
	end
	return nil
end

--- Hit-test grid cell (0-based row, col)
function M.getBlockAt(engine, row, col)
	if not engine or row == nil or col == nil then return nil end
	local id = engine.occupancy and engine.occupancy[row] and engine.occupancy[row][col]
	if id then
		return M.getBlock(engine, id)
	end
	return nil
end

function M.canMove(engine, id, dRow, dCol)
	local block = M.getBlock(engine, id)
	if not block then return false end
	if block.axis == "h" and dRow ~= 0 then return false end
	if block.axis == "v" and dCol ~= 0 then return false end
	if dRow == 0 and dCol == 0 then return false end

	local nr, nc = block.row + dRow, block.col + dCol
	return canPlace(engine, block, nr, nc, id)
end

--- Move block one step; returns true if moved
function M.moveStep(engine, id, dRow, dCol)
	if not M.canMove(engine, id, dRow, dCol) then
		return false
	end
	local block = M.getBlock(engine, id)
	block.row = block.row + dRow
	block.col = block.col + dCol
	rebuildOccupancy(engine)
	return true
end

--- Slide as far as possible in direction; returns number of cells moved
function M.slide(engine, id, dRow, dCol)
	local steps = 0
	while M.moveStep(engine, id, dRow, dCol) do
		steps = steps + 1
	end
	return steps
end

--- Move up to maxSteps cells in one direction; returns cells actually moved
function M.moveSteps(engine, id, dRow, dCol, maxSteps)
	local steps = 0
	local n     = math.max(0, math.floor(maxSteps or 0))
	for _ = 1, n do
		if not M.moveStep(engine, id, dRow, dCol) then
			break
		end
		steps = steps + 1
	end
	return steps
end

--- Max steps available in direction (+1 or -1 along axis).
-- FIX: guard against zero-direction vector to prevent infinite loop.
function M.maxSlideSteps(engine, id, dRow, dCol)
	local block = M.getBlock(engine, id)
	if not block then return 0 end

	local dr, dc = dRow, dCol
	if block.axis == "h" then
		dr = 0
	elseif block.axis == "v" then
		dc = 0
	end

	-- Guard: if effective direction is zero, nothing to slide
	if dr == 0 and dc == 0 then return 0 end

	local steps = 0
	while M.canMove(engine, id, dr, dc) do
		local b = M.getBlock(engine, id)
		b.row = b.row + dr
		b.col = b.col + dc
		rebuildOccupancy(engine)
		steps = steps + 1
	end

	-- Revert
	local b = M.getBlock(engine, id)
	b.row = b.row - dr * steps
	b.col = b.col - dc * steps
	rebuildOccupancy(engine)
	return steps
end

--- Apply slide and commit position (returns cells moved)
function M.slideAndCommit(engine, id, dRow, dCol)
	return M.slide(engine, id, dRow, dCol)
end

--- Player block reached exit on the right
function M.isWin(engine)
	local exitRow      = engine.levelDef.exitRow      or 2
	local exitColStart = engine.levelDef.exitColStart or 4
	for _, block in ipairs(engine.blocks) do
		if block.isPlayer then
			return block.row == exitRow and block.col >= exitColStart
		end
	end
	return false
end

function M.getState(engine)
	local state = { blocks = {} }
	for _, b in ipairs(engine.blocks) do
		state.blocks[#state.blocks + 1] = copyBlock(b)
	end
	return state
end

--- Deep snapshot safe to restore after preview calculations
function M.cloneState(state)
	if not state or not state.blocks then
		return { blocks = {} }
	end
	local cloned = { blocks = {} }
	for _, b in ipairs(state.blocks) do
		cloned.blocks[#cloned.blocks + 1] = copyBlock(b)
	end
	return cloned
end

function M.setState(engine, state)
	if not engine or not state or not state.blocks then return end
	for _, sb in ipairs(state.blocks) do
		local b = M.getBlock(engine, sb.id)
		if b then
			b.row = sb.row
			b.col = sb.col
		end
	end
	rebuildOccupancy(engine)
end

return M

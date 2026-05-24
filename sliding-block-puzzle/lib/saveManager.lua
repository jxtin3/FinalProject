-----------------------------------------------------------------------------------------
-- saveManager.lua
-- JSON persistence for settings and level progress (Documents directory).
-----------------------------------------------------------------------------------------

local json       = require("json")
local globalData = require("lib.globalData")   -- use module return, not bare global

local M = {}

local FILE_NAME = "progress.json"

local function defaultData()
	return {
		settings = { music = true, sfx = true },
		progress = {
			basic  = { completed = 0, levels = {} },
			normal = { completed = 0, levels = {} },
			hard   = { completed = 0, levels = {} },
		},
	}
end

local saveData = defaultData()

function M.load()
	local path = system.pathForFile(FILE_NAME, system.DocumentsDirectory)
	if not path then
		saveData = defaultData()
		return saveData
	end

	local file = io.open(path, "r")
	if not file then
		saveData = defaultData()
		return saveData
	end

	local contents = file:read("*a")
	file:close()

	local ok, decoded = pcall(json.decode, contents)
	if ok and type(decoded) == "table" then
		saveData = decoded
		if not saveData.settings then saveData.settings = defaultData().settings end
		if not saveData.progress then saveData.progress = defaultData().progress end
	else
		saveData = defaultData()
	end

	return saveData
end

function M.save()
	local path = system.pathForFile(FILE_NAME, system.DocumentsDirectory)
	local file = io.open(path, "w")
	if file then
		file:write(json.encode(saveData))
		file:close()
	end
end

function M.applySettingsToGlobal()
	saveData = saveData or M.load()
	globalData.isMusicOn = saveData.settings.music ~= false
	globalData.isSfxOn   = saveData.settings.sfx   ~= false
end

function M.saveSettings()
	saveData = saveData or M.load()
	saveData.settings.music = globalData.isMusicOn
	saveData.settings.sfx   = globalData.isSfxOn
	M.save()
end

function M.isLevelUnlocked(mode, levelNum)
	if levelNum <= 1 then return true end
	saveData = saveData or M.load()
	local prog = saveData.progress[mode]
	if not prog then return false end
	return (prog.completed or 0) >= (levelNum - 1)
end

function M.getStars(mode, levelNum)
	saveData = saveData or M.load()
	local prog = saveData.progress[mode]
	if not prog or not prog.levels then return 0 end
	local entry = prog.levels[tostring(levelNum)]
	return entry and entry.stars or 0
end

function M.completeLevel(mode, levelNum, stars)
	saveData = saveData or M.load()
	if not saveData.progress[mode] then
		saveData.progress[mode] = { completed = 0, levels = {} }
	end
	local prog = saveData.progress[mode]
	local key  = tostring(levelNum)
	local prev = prog.levels[key]
	if not prev or (stars > (prev.stars or 0)) then
		prog.levels[key] = { stars = stars }
	end
	if levelNum > (prog.completed or 0) then
		prog.completed = levelNum
	end
	M.save()
end

function M.getCompletedCount(mode)
	saveData = saveData or M.load()
	local prog = saveData.progress[mode]
	return prog and prog.completed or 0
end

-- Load on require
M.load()
M.applySettingsToGlobal()

return M

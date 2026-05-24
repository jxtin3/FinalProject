-----------------------------------------------------------------------------------------
-- globalData.lua
-- Global application state shared across scenes (audio toggles, session flags).
-- IMPORTANT: Always access via  local gd = require("lib.globalData")
--            Do NOT reference the bare global `globalData`.
-----------------------------------------------------------------------------------------

local globalData = {
	isMusicOn = true,
	isSfxOn   = true,
}

return globalData

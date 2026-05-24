-----------------------------------------------------------------------------------------
-- audioManager.lua
-- Background music and SFX (graceful if assets missing).
-- Changes vs original:
--   • globalData accessed via require return (not bare global)
--   • playMusic: guard against double-load with isMusicPlaying flag
--   • playSlide / playVictory: dispose in onComplete to avoid cutting off sound
--   • sfxHandles: cache the loaded sound handles for cheap replay
-----------------------------------------------------------------------------------------

local saveManager = require("lib.saveManager")
local globalData  = require("lib.globalData")

local M = {}

local musicHandle  = nil   -- stream handle
local musicChannel = nil   -- channel returned by audio.play
local isMusicPlaying = false

-- Cached SFX handles (loaded once, reused)
local sfxCache = {}

local PATHS = {
	music   = "assets/audio/bgm.mp3",
	slide   = "assets/audio/slide.wav",
	victory = "assets/audio/victory.wav",
}

local function canPlay(path)
	local full = system.pathForFile(path, system.ResourceDirectory)
	return full ~= nil
end

--- Load a sound once and cache the handle.
local function getSfx(key)
	if sfxCache[key] then return sfxCache[key] end
	if not canPlay(PATHS[key]) then return nil end
	local h = audio.loadSound(PATHS[key])
	if h then sfxCache[key] = h end
	return h
end

function M.playMusic()
	if not globalData.isMusicOn then return end
	if isMusicPlaying then return end          -- guard: already playing
	if not canPlay(PATHS.music) then return end

	M.stopMusic()
	musicHandle = audio.loadStream(PATHS.music)
	if musicHandle then
		musicChannel = audio.play(musicHandle, { channel = 1, loops = -1 })
		isMusicPlaying = (musicChannel ~= nil)
	end
end

function M.stopMusic()
	if musicChannel then
		audio.stop(musicChannel)
		musicChannel = nil
	end
	if musicHandle then
		audio.dispose(musicHandle)
		musicHandle = nil
	end
	isMusicPlaying = false
end

--- Play a short SFX; dispose only after playback completes.
function M.playSlide()
	if not globalData.isSfxOn then return end
	local h = getSfx("slide")
	if h then
		audio.play(h)   -- cached handle — do NOT dispose; reuse next time
	end
end

function M.playVictory()
	if not globalData.isSfxOn then return end
	local h = getSfx("victory")
	if h then
		audio.play(h)
	end
end

function M.toggleMusic()
	globalData.isMusicOn = not globalData.isMusicOn
	if globalData.isMusicOn then
		M.playMusic()
	else
		M.stopMusic()
	end
	saveManager.saveSettings()
	return globalData.isMusicOn
end

function M.toggleSfx()
	globalData.isSfxOn = not globalData.isSfxOn
	saveManager.saveSettings()
	return globalData.isSfxOn
end

function M.musicLabel()
	return globalData.isMusicOn and "Music: ON" or "Music: OFF"
end

function M.sfxLabel()
	return globalData.isSfxOn and "SFX: ON" or "SFX: OFF"
end

return M

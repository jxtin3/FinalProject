-----------------------------------------------------------------------------------------
-- main.lua
-- Application entry: Composer scene management bootstrap.
-----------------------------------------------------------------------------------------

display.setStatusBar(display.HiddenStatusBar)

-- Seed RNG once at startup so quiz questions vary each session
math.randomseed(os.time())
math.random() -- Discard first value (known bias on some runtimes)

local composer = require("composer")

-- Load persistence and hydrate global audio flags
require("lib.saveManager")

composer.removeHidden(true)

composer.gotoScene("scenes.scene_menu", { effect = "fade", time = 300 })

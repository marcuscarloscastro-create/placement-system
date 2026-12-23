--!strict

local Module = {}

-- The tag every drawn kitten model carries, so the system finds it without
-- the systems that draw kittens knowing about it.
Module.KITTEN_TAG = "KittenModel"
-- Set to true on a kitten model while it sits still, so it may purr.
Module.IDLE_ATTRIBUTE = "KittenIdle"

-- Short kitten meows, picked at random for each one.
Module.MeowIds = {
	"rbxassetid://88215950791988",
	"rbxassetid://83454004588488",
	"rbxassetid://134699420140804",
	"rbxassetid://136138461897866",
}
-- A seamless purr loop.
Module.PurrId = "rbxassetid://89976106971280"

Module.MEOW_VOLUME = 0.25
Module.PURR_VOLUME = 0.2
-- Studs from the camera within which a kitten blinks or meows.
Module.BLINK_RANGE = 60
Module.MEOW_RANGE = 40
-- Studs from the player's character within which an idle kitten purrs.
Module.PURR_RANGE = 8

return Module

--!strict

local Module = {}

-- Calm instrumentals from the Roblox music library, played in a loop.
Module.Tracks = {
	"rbxassetid://9047104411",
	"rbxassetid://9046862941",
	"rbxassetid://9046864509",
	"rbxassetid://9046863235",
	"rbxassetid://9046865270",
}

-- Quiet enough to sit under kitten sounds.
Module.VOLUME = 0.22
-- Volume change a second when music fades in or out.
Module.FADE_RATE = 0.25

return Module

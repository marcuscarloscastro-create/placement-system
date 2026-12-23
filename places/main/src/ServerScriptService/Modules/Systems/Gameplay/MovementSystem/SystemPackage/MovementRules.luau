--!strict

local Module = {}

-- Roblox's default walk speed, in studs per second.
Module.WALK_SPEED = 16
Module.SPRINT_SPEED = 26

function Module.getSpeed(isSprinting: boolean): number
	return if isSprinting then Module.SPRINT_SPEED else Module.WALK_SPEED
end

return Module

--!strict

local Module = {}

Module.BLINK_SECONDS = 0.18
-- At most one meow this often, from any kitten, so a busy cafe stays calm.
Module.MEOW_COOLDOWN = 4
-- How far a blink squashes the head, as a share of its size.
const BLINK_SQUASH = 0.12
const BLINK_WIDEN = 0.05
-- How far a blink flattens the eyes, as a share of their height.
const EYE_SQUASH = 0.9

-- Seconds until the next blink. The roll is a random number from 0 up to 1.
function Module.getBlinkDelay(roll: number): number
	return 2.5 + roll * 4.5
end

--[[
	How much to scale each painted eye part by at this point of a blink. The
	eyes flatten to a thin line and open again; only their height changes.
]]
function Module.getEyeScale(progress: number): Vector3
	const closed = math.sin(math.clamp(progress, 0, 1) * math.pi)
	return Vector3.new(1, 1 - EYE_SQUASH * closed, 1)
end

-- Seconds until a kitten's next try to meow.
function Module.getMeowDelay(roll: number): number
	return 8 + roll * 14
end

--[[
	How much to scale the head by at this point of a blink, from 0 (just
	started) to 1 (done). The head dips smoothly and comes back to its size.
]]
function Module.getBlinkScale(progress: number): Vector3
	const closed = math.sin(math.clamp(progress, 0, 1) * math.pi)
	return Vector3.new(
		1 + BLINK_WIDEN * closed,
		1 - BLINK_SQUASH * closed,
		1 + BLINK_WIDEN * closed
	)
end

function Module.canMeow(now: number, lastMeowAt: number, distance: number, range: number): boolean
	return distance <= range and now - lastMeowAt >= Module.MEOW_COOLDOWN
end

return Module

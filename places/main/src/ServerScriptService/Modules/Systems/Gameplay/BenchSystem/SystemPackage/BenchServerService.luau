--!strict

const BenchRules = require("./BenchRules")

-- The attributes a seat carries so every client can seat a follower beside its owner.
const SEAT_ATTRIBUTE = "BenchSeat"
const MATE_SPOT_ATTRIBUTE = "BenchMateSpot"

local Module = {}

-- A seat the player may sit on, with a prompt that shows while it is free.
local function addPrompt(seat: Seat)
	const prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Sit"
	prompt.ObjectText = "Bench"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat

	prompt.Triggered:Connect(function(player)
		const character = player.Character
		const humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 and humanoid.SeatPart == nil and not seat.Occupant then
			seat:Sit(humanoid)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		prompt.Enabled = seat.Occupant == nil
	end)
end

--[[
	Puts two seats on a bench, built from the block that makes up its seat.
	Does nothing when the block is the wrong shape, so a bench of any other
	design is left alone. Returns whether seats were added.
]]
function Module:AddSeats(block: BasePart, parent: Instance): boolean
	if block.Size.X < 3 then
		return false
	end
	const frames = BenchRules.getSeatFrames(block.CFrame)
	for index, frame in frames do
		const seat = Instance.new("Seat")
		seat.Name = "BenchSeat"
		seat.Size = BenchRules.SEAT_SIZE
		seat.CFrame = frame
		seat.Anchored = true
		seat.CanCollide = false
		-- No touching or querying: a walk past mustn't sit anyone down, and
		-- followers' ground probes should land on the bench itself.
		seat.CanTouch = false
		seat.CanQuery = false
		seat.Transparency = 1
		seat:SetAttribute(SEAT_ATTRIBUTE, true)
		seat:SetAttribute(MATE_SPOT_ATTRIBUTE, BenchRules.getMateSpot(frames, index))
		seat.Parent = parent
		addPrompt(seat)
	end
	return true
end

return Module

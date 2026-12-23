--!strict

--[[
	Where the seats on a bench go. A bench is one solid block to sit on, so the
	seats are worked out from that block: two seats side by side along its
	length, facing the way the bench faces (-Z, with the backrest at +Z).
]]

local Module = {}

-- Studs from the middle of the bench to the middle of each seat.
Module.SEAT_OFFSET = 1.25
Module.SEAT_SIZE = Vector3.new(2.2, 0.2, 1.4)
-- Studs from the middle of the block to the middle of a seat.
Module.SEAT_LIFT = 0.7

--[[
	The two seat frames for a bench block, left then right as the bench is
	faced. Each keeps the block's orientation.
]]
function Module.getSeatFrames(block: CFrame): { CFrame }
	return {
		block * CFrame.new(-Module.SEAT_OFFSET, Module.SEAT_LIFT, 0),
		block * CFrame.new(Module.SEAT_OFFSET, Module.SEAT_LIFT, 0),
	}
end

--[[
	Where a follower sits when its owner takes this seat: the other seat's
	spot, which is mirrored across the middle of the bench.
]]
function Module.getMateSpot(seatFrames: { CFrame }, seatIndex: number): Vector3
	const mate = seatFrames[if seatIndex == 1 then 2 else 1]
	return mate.Position
end

return Module

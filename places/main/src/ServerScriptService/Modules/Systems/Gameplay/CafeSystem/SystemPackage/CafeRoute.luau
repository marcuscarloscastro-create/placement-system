--!strict

const CafeTypes = require("./CafeTypes")

type Geometry = CafeTypes.Geometry

local Module = {}

--[[
	The points a customer walks through from the door to a seat. The server
	times the walk by this route's length and clients draw it, so the two
	agree on where a customer is.
]]
function Module.toSeat(geometry: Geometry, seat: Vector3): { Vector3 }
	if geometry.Entrance then
		return { geometry.Door, geometry.Entrance, seat }
	end
	return { geometry.Door, seat }
end

function Module.getLength(points: { Vector3 }): number
	local length = 0
	for index = 2, #points do
		length += (points[index] - points[index - 1]).Magnitude
	end
	return length
end

-- The point a fraction (0 to 1) of the route's length along it.
function Module.getPointAt(points: { Vector3 }, alpha: number): Vector3
	local remaining = Module.getLength(points) * math.clamp(alpha, 0, 1)
	for index = 2, #points do
		const from = points[index - 1]
		const to = points[index]
		const segment = (to - from).Magnitude
		if remaining <= segment and segment > 0 then
			return from:Lerp(to, remaining / segment)
		end
		remaining -= segment
	end
	return points[#points]
end

-- The point the walker heads toward at that fraction of the route.
function Module.getHeadingAt(points: { Vector3 }, alpha: number): Vector3
	local remaining = Module.getLength(points) * math.clamp(alpha, 0, 1)
	for index = 2, #points do
		const segment = (points[index] - points[index - 1]).Magnitude
		if remaining < segment then
			return points[index]
		end
		remaining -= segment
	end
	return points[#points]
end

return Module

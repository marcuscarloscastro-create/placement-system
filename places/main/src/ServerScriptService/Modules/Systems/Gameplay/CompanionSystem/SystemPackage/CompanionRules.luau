--!strict

--[[
	Where a following kitten walks and how fast, and how its cosmetics travel
	as one string on the player. Pure, so the renderer only draws the result.
]]

local Module = {}

-- Studs behind the owner, and to the owner's right, the kitten trots to.
Module.FOLLOW_BEHIND = 3.5
Module.FOLLOW_SIDE = 1.5
-- Within this many studs of its spot, the kitten sits still.
Module.IDLE_DISTANCE = 0.8
-- Past this far from its spot, the kitten appears there instead of running.
Module.TELEPORT_DISTANCE = 60
Module.MIN_SPEED = 8
Module.MAX_SPEED = 28
Module.SPEED_PER_STUD = 4

--[[
	The spot a follower stands at: behind the owner and a little to the right.
	The owner's look direction is flattened; with no direction, it is -Z.
]]
function Module.getTarget(ownerPosition: Vector3, ownerLook: Vector3): Vector3
	local look = Vector3.new(ownerLook.X, 0, ownerLook.Z)
	look = if look.Magnitude < 0.01 then Vector3.new(0, 0, -1) else look.Unit
	const right = look:Cross(Vector3.yAxis)
	return ownerPosition - look * Module.FOLLOW_BEHIND + right * Module.FOLLOW_SIDE
end

--[[
	Moves a kitten toward its spot for one frame. Returns the new position and
	whether the kitten moved. It runs faster the farther behind it is, never
	passes its spot, and always stands at the spot's height.
]]
function Module.step(position: Vector3, target: Vector3, deltaTime: number): (Vector3, boolean)
	const flat = Vector3.new(target.X - position.X, 0, target.Z - position.Z)
	const distance = flat.Magnitude
	if distance > Module.TELEPORT_DISTANCE then
		return target, false
	elseif distance < Module.IDLE_DISTANCE then
		return Vector3.new(position.X, target.Y, position.Z), false
	end
	const speed = math.clamp(distance * Module.SPEED_PER_STUD, Module.MIN_SPEED, Module.MAX_SPEED)
	const traveled = math.min(speed * deltaTime, distance)
	const next = position + flat.Unit * traveled
	return Vector3.new(next.X, target.Y, next.Z), true
end

-- A kitten's cosmetics as "Hat=Beanie,Neck=RedBow", in slot order.
function Module.encodeLook(worn: { [string]: string }?): string
	const parts = {}
	if worn then
		for slot, itemId in worn do
			table.insert(parts, `{slot}={itemId}`)
		end
	end
	table.sort(parts)
	return table.concat(parts, ",")
end

-- The cosmetics an encoded look holds; anything malformed is left out.
function Module.decodeLook(encoded: unknown): { [string]: string }
	const worn = {}
	if typeof(encoded) ~= "string" then
		return worn
	end
	for part in string.gmatch(encoded, "[^,]+") do
		const slot, itemId = string.match(part, "^(%w+)=(%w+)$")
		if slot and itemId then
			worn[slot] = itemId
		end
	end
	return worn
end

return Module

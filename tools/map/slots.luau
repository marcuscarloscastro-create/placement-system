--!strict

--[[
	Gives a plot room for 12 seats, 12 kitten spots and 12 cat houses, the most
	its upgrades can buy. Positions are relative to the plot: x and z from the
	lawn's center, y from the ground. Parts are cloned from the plot's own, so
	they keep its rotation and look, and running it again changes nothing.
]]

local kit = require("./kit")

local SLOT_COUNT = 12
local TABLE_ROWS = { -22.5, -15.5, -8.5 }
-- Each table sits this far from the aisle, with a stool on either side.
local TABLE_X = 8
local STOOL_OFFSET = 3.4
-- Seat markers sit this far past the stool they belong to.
local SEAT_REACH = 1.53
local CUSHION_X = 14.5
local CUSHION_FIRST_Z = -22.8
local CUSHION_STEP = 3.56
local HOUSE_COLUMNS = { -27, -9, 9, 27 }
local HOUSE_ROWS = { 10.5, 20, 29.5 }
local CUSHION_PALETTE_SIZE = 4

local Module = {}

Module.TABLE_ROWS = TABLE_ROWS
Module.TABLE_X = TABLE_X

local function childrenNamed(parent: any, name: string): { any }
	local found = {}
	for _, child in parent:GetChildren() do
		if child.Name == name then
			table.insert(found, child)
		end
	end
	return found
end

-- Clones the last of `parts` until there are `count`.
local function fill(parts: { any }, count: number)
	while #parts < count do
		local clone = parts[#parts]:Clone()
		clone.Parent = parts[1].Parent
		table.insert(parts, clone)
	end
end

local function place(part: any, frame: any, x: number, y: number, z: number)
	local position = (frame * kit.cframe(x, y, z)).Position
	part.CFrame = kit.cframe(position.X, position.Y, position.Z) * part.CFrame.Rotation
end

local function numbered(folder: any, count: number): { any }
	local parts = {}
	for number = 1, count do
		local part = folder:FindFirstChild(tostring(number))
		if not part then
			part = folder:FindFirstChild(tostring(number - 1)):Clone()
			part.Name = tostring(number)
			part.Parent = folder
		end
		parts[number] = part
	end
	return parts
end

local function seatPositions(): { { number } }
	-- Seats 1-4 and 5-8 are the outer and inner stools of the first two rows.
	-- Seats 9-12 are the third row.
	local seats = {}
	local function row(rowIndex: number, isInner: boolean)
		for _, side in { -1, 1 } do
			local stool = side * (TABLE_X + if isInner then -STOOL_OFFSET else STOOL_OFFSET)
			local reach = side * SEAT_REACH * (if isInner then -1 else 1)
			table.insert(seats, { stool + reach, TABLE_ROWS[rowIndex] })
		end
	end
	for _, isInner in { false, true } do
		for rowIndex = 1, 2 do
			row(rowIndex, isInner)
		end
	end
	for _, isInner in { false, true } do
		row(3, isInner)
	end
	return seats
end

local function layTables(plot: any, frame: any)
	local decor = plot:FindFirstChild("Decor")
	local tops = childrenNamed(decor, "TableTop")
	local legs = childrenNamed(decor, "TableLeg")
	local stools = childrenNamed(decor, "Stool")
	local tableCount = SLOT_COUNT // 2
	-- A table's two stools are cloned together so each keeps its partner.
	while #tops < tableCount do
		table.insert(tops, tops[#tops]:Clone())
		table.insert(legs, legs[#legs]:Clone())
		tops[#tops].Parent = decor
		legs[#legs].Parent = decor
		for _ = 1, 2 do
			local stool = stools[#stools]:Clone()
			stool.Parent = decor
			table.insert(stools, stool)
		end
	end

	for index = 1, tableCount do
		local x = (if index % 2 == 1 then -1 else 1) * TABLE_X
		local z = TABLE_ROWS[(index + 1) // 2]
		place(tops[index], frame, x, 0, z)
		place(legs[index], frame, x, 0, z)
		place(stools[index * 2 - 1], frame, x - STOOL_OFFSET, 0, z)
		place(stools[index * 2], frame, x + STOOL_OFFSET, 0, z)
	end
end

local function layCushions(plot: any, frame: any)
	local decor = plot:FindFirstChild("Decor")
	local cushions = childrenNamed(decor, "Cushion")
	local palette = {}
	for index = 1, CUSHION_PALETTE_SIZE do
		palette[index] = cushions[index].Color
	end
	fill(cushions, SLOT_COUNT)

	local perSide = SLOT_COUNT // 2
	for index, cushion in cushions do
		local side = if index <= perSide then -1 else 1
		local step = (index - 1) % perSide
		place(cushion, frame, side * CUSHION_X, 0.7, CUSHION_FIRST_Z + step * CUSHION_STEP)
		cushion.Color = palette[step % CUSHION_PALETTE_SIZE + 1]
	end
end

function Module.apply(plot: any)
	local lawn = plot:FindFirstChild("Lawn").CFrame
	-- The lawn's center and facing, at ground height.
	local frame = lawn * kit.cframe(0, -lawn.Position.Y, 0)

	layTables(plot, frame)
	layCushions(plot, frame)

	local seats = numbered(plot:FindFirstChild("Seats"), SLOT_COUNT)
	for index, position in seatPositions() do
		place(seats[index], frame, position[1], 0.5, position[2])
	end

	local spots = numbered(plot:FindFirstChild("KittenSpots"), SLOT_COUNT)
	local perSide = SLOT_COUNT // 2
	for index, spot in spots do
		local side = if index <= perSide then -1 else 1
		local step = (index - 1) % perSide
		place(spot, frame, side * CUSHION_X, 0.9, CUSHION_FIRST_Z + step * CUSHION_STEP)
	end

	local houses = numbered(plot:FindFirstChild("Houses"), SLOT_COUNT)
	for index, house in houses do
		local column = HOUSE_COLUMNS[(index - 1) % #HOUSE_COLUMNS + 1]
		local row = HOUSE_ROWS[(index - 1) // #HOUSE_COLUMNS + 1]
		place(house, frame, column, 0.4, row)
	end
end

return Module

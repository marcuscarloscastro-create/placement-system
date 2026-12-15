--!strict

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const CafeTypes = require("./CafeTypes")

type CafeState = CafeTypes.CafeState

-- Must cover every plot in the map.
const MAX_CAFES = 8

local Module = {}
Module.__index = Module

Module.MAX_CAFES = MAX_CAFES

const getters: { [number]: Charm.Getter<CafeState?> } = {}
const setters: { [number]: Charm.Setter<CafeState?> } = {}
for plotNumber = 1, MAX_CAFES do
	getters[plotNumber], setters[plotNumber] = Charm.signal(nil :: CafeState?)
end

--[[
	What everyone sees of the cafe on a plot, or nil while the plot is free.
	Replicated under the key "Cafe-<plotNumber>".
]]
function Module.getCafe(plotNumber: number): CafeState?
	const getter = getters[plotNumber]
	return if getter then getter() else nil
end

function Module._getGetter(plotNumber: number): Charm.Getter<CafeState?>
	return getters[plotNumber]
end

function Module._getSetter(plotNumber: number): Charm.Setter<CafeState?>
	return setters[plotNumber]
end

function Module.getSyncKey(plotNumber: number): string
	return `Cafe-{plotNumber}`
end

-- Positions of the parts in a folder named 1, 2, 3..., in that order.
local function readNumberedPositions(folder: Instance?): { Vector3 }
	const positions = {}
	if not folder then
		return positions
	end
	local index = 1
	while true do
		const part = folder:FindFirstChild(tostring(index))
		if not part or not part:IsA("BasePart") then
			break
		end
		table.insert(positions, part.Position)
		index += 1
	end
	return positions
end

--[[
	Reads a cafe's geometry from a plot: parts named CafeDoor and Counter, and
	folders Seats and KittenSpots holding parts named 1, 2, 3... An optional
	part named CafeEntrance adds a point inside the door to customers' route.
	Returns nil when the door or counter is missing.
]]
function Module.readGeometry(plot: Instance): CafeTypes.Geometry?
	const door = plot:FindFirstChild("CafeDoor", true)
	const counter = plot:FindFirstChild("Counter", true)
	if not door or not door:IsA("BasePart") or not counter or not counter:IsA("BasePart") then
		return nil
	end
	const entrance = plot:FindFirstChild("CafeEntrance", true)
	return {
		Door = door.Position,
		Entrance = if entrance and entrance:IsA("BasePart") then entrance.Position else nil,
		Counter = counter.Position,
		Seats = readNumberedPositions(plot:FindFirstChild("Seats", true)),
		KittenSpots = readNumberedPositions(plot:FindFirstChild("KittenSpots", true)),
	}
end

return Module

--!strict

const CollectionService = game:GetService("CollectionService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const PLOT_TAG = "CafePlot"

export type PlotOwner = {
	UserId: number,
	Name: string,
}

local Module = {}
Module.__index = Module

Module.PLOT_TAG = PLOT_TAG

-- Plot number (as a string) to its owner. The server writes it; clients
-- receive it under the "Plots" key.
const getOwners, setOwners = Charm.signal({} :: { [string]: PlotOwner? })

Module.getOwners = getOwners
Module._setOwners = setOwners

--[[
	The plot models in the map, by their PlotNumber attribute.
]]
function Module:GetPlotModels(): { [number]: Model }
	const models = {}
	for _, instance in CollectionService:GetTagged(PLOT_TAG) do
		const plotNumber = instance:GetAttribute("PlotNumber")
		if instance:IsA("Model") and typeof(plotNumber) == "number" then
			models[plotNumber] = instance
		end
	end
	return models
end

function Module:GetPlotModel(plotNumber: number): Model?
	return Module:GetPlotModels()[plotNumber]
end

function Module:GetPlotNumberOf(userId: number): number?
	for key, owner in getOwners() do
		if owner and owner.UserId == userId then
			return tonumber(key)
		end
	end
	return nil
end

return Module

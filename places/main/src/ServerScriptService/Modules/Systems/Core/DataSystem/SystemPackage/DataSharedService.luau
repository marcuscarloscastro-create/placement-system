--!strict

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

type PlayerData = PlayerData.PlayerData

local Module = {}
Module.__index = Module

-- Every loaded player's data by UserId. Tables in it are never changed in
-- place: Charm only notices a new table.
const getAllData, setAllData = Charm.signal({} :: { [number]: PlayerData? })

Module.getAllData = getAllData

function Module:GetData(userId: number): PlayerData?
	return getAllData()[userId]
end

--[[
	Stores a player's data, or forgets it when data is nil. The server calls
	this when a profile loads and when the player leaves.
]]
function Module:SetData(userId: number, data: PlayerData?)
	setAllData(function(all)
		const nextAll = table.clone(all)
		nextAll[userId] = data
		return nextAll
	end)
end

--[[
	Replaces a loaded player's data with what the updater returns. The updater
	gets the current data and must return a new table rather than change it.
	Returns false, changing nothing, when the player's data isn't loaded.
]]
function Module:UpdateData(userId: number, updater: (PlayerData) -> PlayerData): boolean
	const current = getAllData()[userId]
	if not current then
		return false
	end
	Module:SetData(userId, updater(current))
	return true
end

--[[
	Takes the next id for a new egg or kitten, unique within this player's
	data. Returns nil when the player's data isn't loaded.
]]
function Module:TakeNextId(userId: number): string?
	const current = getAllData()[userId]
	if not current then
		return nil
	end
	const id = tostring(current.NextId)
	Module:UpdateData(userId, function(data)
		const nextData = table.clone(data)
		nextData.NextId = data.NextId + 1
		return nextData
	end)
	return id
end

return Module

--!strict

const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

type PlayerData = PlayerData.PlayerData

export type UpgradeInfo = {
	Id: string,
	DisplayName: string,
	-- One line on what the next level gives.
	Description: string,
	StartLevel: number,
	-- Capped by what a plot's map has room for.
	MaxLevel: number,
	BaseCost: number,
	-- Each level costs this many times the one before it.
	CostGrowth: number,
	GetLevel: (PlayerData) -> number,
	SetLevel: (PlayerData, number) -> (),
}

local Module = {}

-- Share of income and customer arrivals each Decor level adds.
Module.DECOR_BONUS_PER_LEVEL = 0.1
-- Share each Menu level adds to what an order costs.
Module.MENU_BONUS_PER_LEVEL = 0.2

Module.Order = { "Houses", "Spots", "Seats", "Decor", "Menu" }

Module.Upgrades = {
	Houses = {
		Id = "Houses",
		DisplayName = "Cat Houses",
		Description = "One more house to hatch eggs in",
		StartLevel = 1,
		MaxLevel = 12,
		BaseCost = 400,
		CostGrowth = 2.4,
		GetLevel = function(data)
			return data.HouseCount
		end,
		SetLevel = function(data, level)
			data.HouseCount = level
		end,
	},
	Spots = {
		Id = "Spots",
		DisplayName = "Kitten Spots",
		Description = "One more kitten can work in your cafe",
		StartLevel = 3,
		MaxLevel = 12,
		BaseCost = 300,
		CostGrowth = 2.2,
		GetLevel = function(data)
			return data.CafeSpotCount
		end,
		SetLevel = function(data, level)
			data.CafeSpotCount = level
		end,
	},
	Seats = {
		Id = "Seats",
		DisplayName = "Seats",
		Description = "One more customer can sit at once",
		StartLevel = 4,
		MaxLevel = 12,
		BaseCost = 250,
		CostGrowth = 2,
		GetLevel = function(data)
			return data.SeatCount
		end,
		SetLevel = function(data, level)
			data.SeatCount = level
		end,
	},
	Decor = {
		Id = "Decor",
		DisplayName = "Decor",
		Description = "+10% coins a second and faster customers",
		StartLevel = 1,
		MaxLevel = 10,
		BaseCost = 500,
		CostGrowth = 1.9,
		GetLevel = function(data)
			return data.DecorLevel
		end,
		SetLevel = function(data, level)
			data.DecorLevel = level
		end,
	},
	Menu = {
		Id = "Menu",
		DisplayName = "Menu",
		Description = "Orders cost 20% more",
		StartLevel = 1,
		MaxLevel = 8,
		BaseCost = 400,
		CostGrowth = 2.1,
		GetLevel = function(data)
			return data.MenuLevel
		end,
		SetLevel = function(data, level)
			data.MenuLevel = level
		end,
	},
} :: { [string]: UpgradeInfo }

function Module.getUpgrade(id: string): UpgradeInfo?
	return Module.Upgrades[id]
end

--[[
	Coins to go from `level` to the next level, rounded to a multiple of 5.
	Returns nil at the top level.
]]
function Module.getCost(info: UpgradeInfo, level: number): number?
	if level >= info.MaxLevel then
		return nil
	end
	const raw = info.BaseCost * info.CostGrowth ^ (level - info.StartLevel)
	return math.floor(raw / 5 + 0.5) * 5
end

-- Multiplier on income and customer arrivals at this Decor level.
function Module.getDecorMultiplier(decorLevel: number): number
	return 1 + Module.DECOR_BONUS_PER_LEVEL * (decorLevel - 1)
end

-- Multiplier on order prices at this Menu level.
function Module.getMenuMultiplier(menuLevel: number): number
	return 1 + Module.MENU_BONUS_PER_LEVEL * (menuLevel - 1)
end

return Module

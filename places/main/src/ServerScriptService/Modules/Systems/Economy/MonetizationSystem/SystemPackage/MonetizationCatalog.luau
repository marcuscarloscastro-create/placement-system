--!strict

--[[
	Every Robux product the game sells. An id of 0 means the product isn't
	created yet in the running experience: only the game's owner can create
	developer products and gamepasses in the Creator Dashboard, and each
	experience has its own ids. Add each id under its experience, for example
	`{ production = 123456 }`, and its buttons start working there. Robux is
	what the product is meant to cost, shown to players; the Dashboard sets the
	real price.
]]

const ExperienceIds = require("@game/ServerScriptService/Modules/Data/ExperienceIds")

export type Product = {
	ProductId: number,
	Robux: number,
}

export type GamePass = {
	GamePassId: number,
	Robux: number,
}

local Module = {}

-- The most cat houses a plot has room for.
Module.MAX_HOUSES = 12
-- Coins given in place of a purchase that no longer applies, so Robux are
-- never lost: an extra house with every house already built.
Module.EXTRA_HOUSE_FALLBACK_COINS = 5000
Module.BIGGER_NURSERY_HOUSES = 3

local function product(robux: number, ids: ExperienceIds.Ids): Product
	return { ProductId = ExperienceIds.pick(ids), Robux = robux }
end

-- Hatches the egg in a cat house at once, one product per egg tier.
Module.InstantHatch = {
	Common = product(25, {}),
	Uncommon = product(49, {}),
	Rare = product(79, {}),
	Epic = product(119, {}),
	Legendary = product(159, {}),
	UltraLegendary = product(199, {}),
	-- The limited Snow Day egg.
	Snowflake = product(99, {}),
} :: { [string]: Product }

Module.ExtraHouse = product(99, {})

-- Three extra cat houses, once.
Module.BiggerNursery = {
	GamePassId = ExperienceIds.pick({}),
	Robux = 399,
} :: GamePass

function Module.isConfigured(id: number): boolean
	return id > 0
end

return Module

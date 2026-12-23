--!strict

--[[
	Every Robux product the game sells. An id of 0 means the product isn't
	created yet: only the game's owner can create developer products and
	gamepasses in the Creator Dashboard. Paste each id in here, and its
	buttons start working. Robux is what the product is meant to cost, shown
	to players; the Dashboard sets the real price.
]]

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

-- Hatches the egg in a cat house at once, one product per egg tier.
Module.InstantHatch = {
	Common = { ProductId = 0, Robux = 25 },
	Uncommon = { ProductId = 0, Robux = 49 },
	Rare = { ProductId = 0, Robux = 79 },
	Epic = { ProductId = 0, Robux = 119 },
	Legendary = { ProductId = 0, Robux = 159 },
	UltraLegendary = { ProductId = 0, Robux = 199 },
} :: { [string]: Product }

Module.ExtraHouse = { ProductId = 0, Robux = 99 } :: Product

-- Three extra cat houses, once.
Module.BiggerNursery = { GamePassId = 0, Robux = 399 } :: GamePass

function Module.isConfigured(id: number): boolean
	return id > 0
end

return Module

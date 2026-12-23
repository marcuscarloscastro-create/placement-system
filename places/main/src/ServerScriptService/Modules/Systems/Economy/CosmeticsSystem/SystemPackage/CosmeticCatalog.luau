--!strict

--[[
	Every cosmetic. They only change how things look, so Robux never buys
	income. An item sells for coins, Robux, or both; an item with a Robux
	price and a ProductId of 0 isn't for sale with Robux until its developer
	product is created in the Creator Dashboard and its id added to
	PRODUCT_IDS under the experience that owns it.
]]

const ExperienceIds = require("@game/ServerScriptService/Modules/Data/ExperienceIds")

export type Kind = "Kitten" | "Cafe"

export type Cosmetic = {
	Id: string,
	DisplayName: string,
	Kind: Kind,
	-- Where it goes: a kitten slot (Hat, Neck, Body, Back) or a cafe slot
	-- (Wallpaper, Floor, Lighting, Sign).
	Slot: string,
	-- How it is drawn; see KittenAccessories and the cafe look renderer.
	Style: string,
	Color: Color3,
	Accent: Color3?,
	CoinPrice: number?,
	Robux: number?,
	ProductId: number,
}

-- Developer product ids of the items sold for Robux, per experience, for
-- example `RoyalCrown = { production = 123456 }`.
const PRODUCT_IDS: { [string]: ExperienceIds.Ids } = {
	RoyalCrown = {},
	AngelWings = {},
	MidnightWalls = {},
	Moonlight = {},
}

local Module = {}

Module.KittenSlots = { "Hat", "Neck", "Body", "Back" }
Module.CafeSlots = { "Wallpaper", "Floor", "Lighting", "Sign" }

local function kitten(
	id: string,
	name: string,
	slot: string,
	style: string,
	color: Color3,
	accent: Color3?,
	coins: number?,
	robux: number?
): Cosmetic
	return {
		Id = id,
		DisplayName = name,
		Kind = "Kitten",
		Slot = slot,
		Style = style,
		Color = color,
		Accent = accent,
		CoinPrice = coins,
		Robux = robux,
		ProductId = ExperienceIds.pick(PRODUCT_IDS[id] or {}),
	}
end

local function cafe(
	id: string,
	name: string,
	slot: string,
	style: string,
	color: Color3,
	coins: number?,
	robux: number?
): Cosmetic
	return {
		Id = id,
		DisplayName = name,
		Kind = "Cafe",
		Slot = slot,
		Style = style,
		Color = color,
		CoinPrice = coins,
		Robux = robux,
		ProductId = ExperienceIds.pick(PRODUCT_IDS[id] or {}),
	}
end

const pink = Color3.fromRGB(255, 150, 190)
const gold = Color3.fromRGB(255, 205, 64)
const white = Color3.fromRGB(255, 250, 245)

Module.Items = {
	-- Hats
	kitten("PartyHat", "Party Hat", "Hat", "PartyHat", pink, gold, 150, nil),
	kitten("Beanie", "Cozy Beanie", "Hat", "Beanie", Color3.fromRGB(96, 196, 190), white, 250, nil),
	kitten("BaristaCap", "Barista Cap", "Hat", "Cap", Color3.fromRGB(120, 84, 66), white, 200, nil),
	kitten("RoyalCrown", "Royal Crown", "Hat", "Crown", gold, Color3.fromRGB(230, 70, 90), nil, 99),
	-- Neck
	kitten("RedBow", "Red Bow", "Neck", "Bow", Color3.fromRGB(230, 70, 90), nil, 100, nil),
	kitten(
		"BellCollar",
		"Bell Collar",
		"Neck",
		"Bell",
		Color3.fromRGB(80, 160, 230),
		gold,
		150,
		nil
	),
	kitten("Scarf", "Cozy Scarf", "Neck", "Scarf", Color3.fromRGB(255, 120, 90), white, 200, nil),
	-- Body
	kitten("PinkSweater", "Pink Sweater", "Body", "Sweater", pink, white, 300, nil),
	kitten(
		"MintSweater",
		"Mint Sweater",
		"Body",
		"Sweater",
		Color3.fromRGB(140, 215, 180),
		white,
		300,
		nil
	),
	kitten(
		"SkySweater",
		"Sky Sweater",
		"Body",
		"Sweater",
		Color3.fromRGB(130, 190, 240),
		white,
		300,
		nil
	),
	-- Back
	kitten(
		"ButterflyWings",
		"Butterfly Wings",
		"Back",
		"Wings",
		Color3.fromRGB(190, 140, 240),
		pink,
		600,
		nil
	),
	kitten("AngelWings", "Angel Wings", "Back", "Wings", white, gold, nil, 149),
	-- Cafe wallpaper
	cafe(
		"SakuraWalls",
		"Sakura Pink",
		"Wallpaper",
		"Paint",
		Color3.fromRGB(250, 214, 224),
		300,
		nil
	),
	cafe("MintWalls", "Mint Cream", "Wallpaper", "Paint", Color3.fromRGB(212, 240, 224), 300, nil),
	cafe("SkyWalls", "Sky Blue", "Wallpaper", "Paint", Color3.fromRGB(208, 228, 248), 300, nil),
	cafe("MidnightWalls", "Midnight", "Wallpaper", "Paint", Color3.fromRGB(60, 62, 110), nil, 79),
	-- Cafe floor
	cafe("LightOakFloor", "Light Oak", "Floor", "Wood", Color3.fromRGB(226, 190, 140), 200, nil),
	cafe("CherryFloor", "Cherry Wood", "Floor", "Wood", Color3.fromRGB(150, 70, 60), 400, nil),
	cafe("PinkTileFloor", "Pink Tile", "Floor", "Tile", Color3.fromRGB(246, 196, 212), 300, nil),
	-- Cafe lighting
	cafe("WarmGlow", "Warm Glow", "Lighting", "Light", Color3.fromRGB(255, 190, 110), 250, nil),
	cafe("SakuraGlow", "Sakura Glow", "Lighting", "Light", Color3.fromRGB(255, 150, 200), 400, nil),
	cafe("Moonlight", "Moonlight", "Lighting", "Light", Color3.fromRGB(170, 200, 255), nil, 49),
	-- Cafe sign
	cafe("MintSign", "Mint Sign", "Sign", "Paint", Color3.fromRGB(120, 200, 170), 250, nil),
	cafe("GoldSign", "Golden Sign", "Sign", "Gold", Color3.fromRGB(255, 196, 40), 3000, nil),
} :: { Cosmetic }

const byId: { [string]: Cosmetic } = {}
for _, item in Module.Items do
	byId[item.Id] = item
end

function Module.getItem(id: string): Cosmetic?
	return byId[id]
end

function Module.getItemsOfKind(kind: Kind): { Cosmetic }
	const items = {}
	for _, item in Module.Items do
		if item.Kind == kind then
			table.insert(items, item)
		end
	end
	return items
end

-- Whether a slot name belongs to a kind of cosmetic.
function Module.isSlotOf(kind: Kind, slot: string): boolean
	return table.find(if kind == "Kitten" then Module.KittenSlots else Module.CafeSlots, slot)
		~= nil
end

return Module

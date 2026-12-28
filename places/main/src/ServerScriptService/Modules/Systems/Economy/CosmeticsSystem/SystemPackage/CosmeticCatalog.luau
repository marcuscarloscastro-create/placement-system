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
	-- Where it goes: a kitten slot (Hat, Neck, Face, Back) or a cafe slot
	-- (Wallpaper, Floor, Lighting, Sign).
	Slot: string,
	-- How it is drawn; see KittenAccessories and the cafe look renderer.
	Style: string,
	Color: Color3,
	Accent: Color3?,
	CoinPrice: number?,
	Robux: number?,
	ProductId: number,
	-- The event that sells it, or nil for an item that is always on sale. Once
	-- the event ends the item can't be bought, but players who own it keep it.
	EventId: string?,
	-- The event whose goal gives it. Such an item is never sold.
	RewardOfEvent: string?,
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

Module.KittenSlots = { "Hat", "Neck", "Face", "Back" }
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

-- Marks an item as sold during the Snow Day event only.
local function snowDay(item: Cosmetic): Cosmetic
	item.EventId = "SnowDay"
	return item
end

-- Marks an item as the reward of the Snow Day goal, never sold.
local function snowDayReward(item: Cosmetic): Cosmetic
	item.RewardOfEvent = "SnowDay"
	return item
end

const pink = Color3.fromRGB(255, 150, 190)
const gold = Color3.fromRGB(255, 205, 64)
const white = Color3.fromRGB(255, 250, 245)
const ICE_BLUE = Color3.fromRGB(150, 210, 245)
const PALE_ICE = Color3.fromRGB(205, 232, 250)
const FROST_WHITE = Color3.fromRGB(236, 244, 252)
const santaRed = Color3.fromRGB(206, 54, 62)
const rose = Color3.fromRGB(255, 120, 150)
const sky = Color3.fromRGB(120, 190, 240)
const dark = Color3.fromRGB(46, 48, 62)

Module.Items = {
	-- Hats
	kitten("PartyHat", "Party Hat", "Hat", "PartyHat", pink, gold, 150, nil),
	kitten("Beanie", "Cozy Beanie", "Hat", "Beanie", Color3.fromRGB(96, 196, 190), white, 250, nil),
	kitten("BaristaCap", "Barista Cap", "Hat", "Cap", Color3.fromRGB(120, 84, 66), white, 200, nil),
	kitten("RoyalCrown", "Royal Crown", "Hat", "Crown", gold, Color3.fromRGB(230, 70, 90), nil, 99),
	kitten("ChefHat", "Chef Hat", "Hat", "ChefHat", white, Color3.fromRGB(230, 226, 220), 200, nil),
	kitten(
		"FlowerCrown",
		"Flower Crown",
		"Hat",
		"FlowerCrown",
		Color3.fromRGB(120, 190, 110),
		pink,
		300,
		nil
	),
	kitten(
		"WizardHat",
		"Wizard Hat",
		"Hat",
		"WizardHat",
		Color3.fromRGB(96, 80, 190),
		gold,
		350,
		nil
	),
	kitten(
		"SunHat",
		"Straw Sun Hat",
		"Hat",
		"SunHat",
		Color3.fromRGB(238, 205, 140),
		Color3.fromRGB(240, 110, 120),
		250,
		nil
	),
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
	-- Face
	kitten("RoundShades", "Round Shades", "Face", "RoundShades", dark, sky, 150, nil),
	kitten("HeartShades", "Heart Shades", "Face", "HeartShades", pink, rose, 200, nil),
	kitten(
		"StarShades",
		"Star Shades",
		"Face",
		"StarShades",
		gold,
		Color3.fromRGB(40, 40, 70),
		250,
		nil
	),
	-- Back
	kitten(
		"ButterflyWings",
		"Butterfly Wings",
		"Back",
		"ButterflyWings",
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
	-- Snow Day
	snowDay(kitten("FrostBeanie", "Frost Beanie", "Hat", "Beanie", ICE_BLUE, white, 250, nil)),
	snowDay(kitten("FrostyScarf", "Frosty Scarf", "Neck", "Scarf", PALE_ICE, white, 200, nil)),
	snowDay(kitten("SantaHat", "Santa Hat", "Hat", "SantaHat", santaRed, white, 250, nil)),
	snowDay(
		kitten(
			"JingleCollar",
			"Jingle Collar",
			"Neck",
			"Bell",
			Color3.fromRGB(214, 60, 70),
			gold,
			150,
			nil
		)
	),
	snowDay(kitten("SnowWings", "Snow Wings", "Back", "Wings", PALE_ICE, ICE_BLUE, 600, nil)),
	snowDay(cafe("SnowyWalls", "Snowy Walls", "Wallpaper", "Paint", FROST_WHITE, 300, nil)),
	snowDay(
		cafe(
			"FrostedTile",
			"Frosted Tile",
			"Floor",
			"Tile",
			Color3.fromRGB(200, 226, 244),
			300,
			nil
		)
	),
	snowDay(
		cafe(
			"FairyLights",
			"Fairy Lights",
			"Lighting",
			"Light",
			Color3.fromRGB(255, 236, 180),
			400,
			nil
		)
	),
	snowDay(cafe("IceSign", "Ice Sign", "Sign", "Paint", Color3.fromRGB(150, 205, 240), 250, nil)),
	snowDayReward(
		kitten("SnowCrown", "Snow Crown", "Hat", "Crown", ICE_BLUE, FROST_WHITE, nil, nil)
	),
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

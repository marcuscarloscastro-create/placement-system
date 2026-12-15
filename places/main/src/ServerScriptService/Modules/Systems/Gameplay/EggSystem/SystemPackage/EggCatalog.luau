--!strict

const EggTypes = require("./EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

type EggInfo = EggTypes.EggInfo
type Rarity = KittenTypes.Rarity

local Module = {}

Module.STARTER_HATCH_SECONDS = 10
Module.MAX_EGGS = 50
-- Each care task cuts this share of the egg's total time.
Module.CARE_CUT_SHARE = 0.1
-- Care can never cut more than this share of the egg's total time.
Module.MAX_CARE_CUT_SHARE = 0.5
Module.SECONDS_BETWEEN_NEEDS = 20

Module.Eggs = {
	Common = {
		DisplayName = "Common Egg",
		Price = 100,
		HatchSeconds = 30,
		Odds = {
			{ Rarity = "Common", Chance = 0.85 },
			{ Rarity = "Uncommon", Chance = 0.15 },
		},
	},
	Uncommon = {
		DisplayName = "Uncommon Egg",
		Price = 400,
		HatchSeconds = 60,
		Odds = {
			{ Rarity = "Uncommon", Chance = 0.85 },
			{ Rarity = "Rare", Chance = 0.15 },
		},
	},
	Rare = {
		DisplayName = "Rare Egg",
		Price = 1500,
		HatchSeconds = 120,
		Odds = {
			{ Rarity = "Rare", Chance = 0.85 },
			{ Rarity = "Epic", Chance = 0.15 },
		},
	},
	Epic = {
		DisplayName = "Epic Egg",
		Price = 6000,
		HatchSeconds = 240,
		Odds = {
			{ Rarity = "Epic", Chance = 0.88 },
			{ Rarity = "Legendary", Chance = 0.12 },
		},
	},
	Legendary = {
		DisplayName = "Legendary Egg",
		Price = 25000,
		HatchSeconds = 420,
		Odds = {
			{ Rarity = "Legendary", Chance = 0.93 },
			{ Rarity = "UltraLegendary", Chance = 0.07 },
		},
	},
	UltraLegendary = {
		DisplayName = "Ultra Legendary Egg",
		Price = 100000,
		HatchSeconds = 600,
		Odds = {
			{ Rarity = "UltraLegendary", Chance = 1 },
		},
	},
} :: { [Rarity]: EggInfo }

function Module.getEgg(tier: Rarity): EggInfo
	return Module.Eggs[tier]
end

return Module

--!strict

const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

type Rarity = KittenTypes.Rarity

-- Most eggs are named for the rarity they mostly hatch. Limited eggs, sold
-- only during an event, have a name of their own.
export type EggTier = Rarity | "Snowflake"

export type CareNeed = "Warm" | "Pet" | "Play" | "Clean"

-- An egg in the player's inventory, not yet in a cat house.
export type Egg = {
	Id: string,
	Tier: EggTier,
	IsStarter: boolean?,
}

-- An egg in a cat house. Times are Unix seconds, as os.time() returns them.
export type PlacedEgg = {
	Id: string,
	Tier: EggTier,
	IsStarter: boolean?,
	PlacedAt: number,
	HatchSeconds: number,
	CareCutSeconds: number,
	Need: CareNeed?,
	NextNeedAt: number,
}

export type EggInfo = {
	DisplayName: string,
	Price: number,
	HatchSeconds: number,
	-- Lowest rarity first; the chances add up to 1.
	Odds: { { Rarity: Rarity, Chance: number } },
	-- The rarity the egg is drawn, colored, and sorted as; its own tier when nil.
	Look: Rarity?,
	-- The event that sells it, when it is a limited egg; nil when always on sale.
	EventId: string?,
	-- Recolors the Look egg's shell, so a limited egg is told apart from it.
	Tint: Color3?,
	-- What its tile in the bag and in trades says; the Look rarity's name when nil.
	TileName: string?,
}

local Module = {}

-- One model per egg tier, named by tier, with its pivot at its base.
Module.Eggs = script.Eggs :: Folder
Module.CatHouse = script.CatHouse :: Model

return Module

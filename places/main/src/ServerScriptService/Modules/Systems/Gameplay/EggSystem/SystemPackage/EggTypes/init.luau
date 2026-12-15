--!strict

const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

type Rarity = KittenTypes.Rarity

export type CareNeed = "Warm" | "Pet" | "Play" | "Clean"

-- An egg in the player's inventory, not yet in a cat house.
export type Egg = {
	Id: string,
	Tier: Rarity,
	IsStarter: boolean?,
}

-- An egg in a cat house. Times are Unix seconds, as os.time() returns them.
export type PlacedEgg = {
	Id: string,
	Tier: Rarity,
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
}

local Module = {}

-- One model per egg tier, named by tier, with its pivot at its base.
Module.Eggs = script.Eggs :: Folder
Module.CatHouse = script.CatHouse :: Model

return Module

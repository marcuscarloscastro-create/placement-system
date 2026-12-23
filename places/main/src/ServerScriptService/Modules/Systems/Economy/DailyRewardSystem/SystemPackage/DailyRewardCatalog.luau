--!strict

const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

type Rarity = KittenTypes.Rarity

export type Reward = { Kind: "Coins", Amount: number } | { Kind: "Egg", Tier: Rarity }

local Module = {}

-- One reward per claim, in order. The cycle starts over after the last one.
Module.Rewards = {
	{ Kind = "Coins", Amount = 100 },
	{ Kind = "Coins", Amount = 150 },
	{ Kind = "Coins", Amount = 200 },
	{ Kind = "Coins", Amount = 300 },
	{ Kind = "Coins", Amount = 400 },
	{ Kind = "Coins", Amount = 600 },
	{ Kind = "Egg", Tier = "Rare" },
} :: { Reward }

Module.CYCLE_LENGTH = #Module.Rewards

-- The reward for the step (1 to CYCLE_LENGTH) of the cycle.
function Module.getReward(step: number): Reward
	return Module.Rewards[step]
end

return Module

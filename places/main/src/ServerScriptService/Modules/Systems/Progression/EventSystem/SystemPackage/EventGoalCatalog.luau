--!strict

const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

export type Reward =
	{ Kind: "Coins", Amount: number }
	| { Kind: "Egg", Tier: KittenTypes.Rarity }
	| { Kind: "Cosmetic", ItemId: string }

export type Milestone = {
	-- Customers served while the event is on, in all, to reach it.
	Customers: number,
	Reward: Reward,
}

local Module = {}

-- Each event's milestones, in the order they are reached.
Module.Goals = {
	SnowDay = {
		{ Customers = 50, Reward = { Kind = "Coins", Amount = 200 } },
		{ Customers = 150, Reward = { Kind = "Coins", Amount = 400 } },
		{ Customers = 400, Reward = { Kind = "Egg", Tier = "Rare" } },
		{ Customers = 800, Reward = { Kind = "Coins", Amount = 800 } },
		{ Customers = 1500, Reward = { Kind = "Cosmetic", ItemId = "SnowCrown" } },
	},
} :: { [string]: { Milestone } }

-- An event with no goal has no milestones.
function Module.getMilestones(eventId: string): { Milestone }
	return Module.Goals[eventId] or {}
end

return Module

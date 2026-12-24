--!strict

const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

export type EventGoal = {
	Served: number,
	Claimed: { [string]: boolean },
}

-- Maps are keyed by strings, never by numbers, because a DataStore saves a
-- table with gaps in its numeric keys wrongly.
export type PlayerData = {
	Coins: number,
	HouseCount: number,
	-- Cat house number as a string, "1" to HouseCount.
	Houses: { [string]: EggTypes.PlacedEgg? },
	Eggs: { [string]: EggTypes.Egg? },
	Kittens: { [string]: KittenTypes.Kitten? },
	CafeSpotCount: number,
	-- Cafe upgrade levels: seats customers can use, how well the decor draws
	-- customers and pays, and how much an order costs.
	SeatCount: number,
	DecorLevel: number,
	MenuLevel: number,
	NextId: number,
	-- Robux purchases already granted, by receipt purchase id, so a receipt
	-- Roblox sends twice pays once. Values are Unix seconds.
	PurchaseIds: { [string]: number },
	-- Whether the Bigger Nursery gamepass bonus has been given.
	HasBiggerNursery: boolean,
	-- Cosmetic ids the player owns.
	OwnedCosmetics: { [string]: boolean },
	-- The cafe cosmetic worn in each cafe slot, by slot name.
	CafeLook: { [string]: string },
	-- The UTC day number of the last daily reward claim (0 before the first),
	-- and how many daily rewards were claimed in all.
	LastDailyClaimDay: number,
	DailyClaims: number,
	-- Each event's goal, by event id: customers served while it was on, and
	-- which milestones were claimed (by milestone number as a string).
	EventGoals: { [string]: EventGoal? },
	-- Unix seconds when the player last left, or 0 before their first visit.
	LastOnline: number,
	-- The egg and kitten ids pinned to the hotbar, in slot order. Absent until
	-- the player first pins something; then the hotbar shows their eggs.
	Hotbar: { string }?,
	-- Whether the player turned the music off.
	MusicMuted: boolean,
	-- Hearts other players left on this player's cafe, in all.
	Hearts: number,
	-- The UTC day number a Heart was last given to each cafe, by the owner's
	-- UserId as a string. Only today's entries are kept.
	HeartsGiven: { [string]: number },
	HasStarted: boolean,
	TutorialStep: number,
	-- The furthest step of the new-player funnel logged for this player.
	FunnelStep: number,
}

local Module = {}

Module.STARTING_COINS = 250

function Module.new(): PlayerData
	return {
		Coins = Module.STARTING_COINS,
		HouseCount = 1,
		Houses = {},
		Eggs = {},
		Kittens = {},
		CafeSpotCount = 3,
		SeatCount = 4,
		DecorLevel = 1,
		MenuLevel = 1,
		NextId = 1,
		PurchaseIds = {},
		HasBiggerNursery = false,
		OwnedCosmetics = {},
		CafeLook = {},
		LastDailyClaimDay = 0,
		DailyClaims = 0,
		EventGoals = {},
		LastOnline = 0,
		MusicMuted = false,
		Hearts = 0,
		HeartsGiven = {},
		HasStarted = false,
		TutorialStep = 0,
		FunnelStep = 0,
	}
end

return Module

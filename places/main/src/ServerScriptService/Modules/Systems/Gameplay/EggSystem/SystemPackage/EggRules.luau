--!strict

const EggCatalog = require("./EggCatalog")
const EggTypes = require("./EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

type Egg = EggTypes.Egg
type PlacedEgg = EggTypes.PlacedEgg
type EggTier = EggTypes.EggTier
type Rarity = KittenTypes.Rarity

local Module = {}

function Module.getHatchSeconds(egg: Egg): number
	if egg.IsStarter then
		return EggCatalog.STARTER_HATCH_SECONDS
	end
	return EggCatalog.getEgg(egg.Tier).HatchSeconds
end

--[[
	The egg as it sits in a cat house from `now` (Unix seconds), with its first
	care need due after the usual wait.
]]
function Module.placeEgg(egg: Egg, now: number): PlacedEgg
	return {
		Id = egg.Id,
		Tier = egg.Tier,
		IsStarter = egg.IsStarter,
		PlacedAt = now,
		HatchSeconds = Module.getHatchSeconds(egg),
		CareCutSeconds = 0,
		NextNeedAt = now + EggCatalog.SECONDS_BETWEEN_NEEDS,
	}
end

function Module.getRemainingSeconds(placed: PlacedEgg, now: number): number
	const hatchAt = placed.PlacedAt + placed.HatchSeconds - placed.CareCutSeconds
	return math.max(hatchAt - now, 0)
end

function Module.isReady(placed: PlacedEgg, now: number): boolean
	return Module.getRemainingSeconds(placed, now) <= 0
end

--[[
	Cuts a share of the egg's total time, up to the care cap, and clears its
	current need.
]]
function Module.applyCare(placed: PlacedEgg): PlacedEgg
	const maxCut = placed.HatchSeconds * EggCatalog.MAX_CARE_CUT_SHARE
	const cut = placed.HatchSeconds * EggCatalog.CARE_CUT_SHARE
	const nextPlaced = table.clone(placed)
	nextPlaced.CareCutSeconds = math.min(placed.CareCutSeconds + cut, maxCut)
	nextPlaced.Need = nil
	return nextPlaced
end

--[[
	Whether an egg is on sale: a limited egg only while its own event is on,
	given the id of the event that is on now, or nil when none is.
]]
function Module.isForSale(tier: EggTier, activeEventId: string?): boolean
	const eventId = EggCatalog.getEgg(tier).EventId
	return eventId == nil or eventId == activeEventId
end

--[[
	Maps a roll in [0, 1) to the rarity an egg hatches, walking its odds from
	the lowest rarity up.
]]
function Module.rollRarity(eggTier: EggTier, roll: number): Rarity
	const odds = EggCatalog.getEgg(eggTier).Odds
	local total = 0
	for _, entry in odds do
		total += entry.Chance
		if roll < total then
			return entry.Rarity
		end
	end
	-- Float error can leave the chances a hair under 1.
	return odds[#odds].Rarity
end

return Module

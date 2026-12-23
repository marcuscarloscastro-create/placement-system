--!strict

--[[
	The rules of a trade that need no players: what a client may offer, which
	items can be given away, and whether each side has room for what it gets.
]]

const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

type Kitten = KittenTypes.Kitten
type Egg = EggTypes.Egg

export type Offer = {
	Kittens: { string },
	Eggs: { string },
}

-- The part of a player's data a trade reads.
export type Holdings = {
	Kittens: { [string]: Kitten? },
	Eggs: { [string]: Egg? },
}

export type Limits = {
	MaxKittens: number,
	MaxEggs: number,
}

local Module = {}

-- Most items one side can put in a trade.
Module.MAX_ITEMS_PER_SIDE = 8
-- Seconds both players must keep their acceptance before items change hands.
Module.COUNTDOWN_SECONDS = 5
-- Seconds a trade request waits for an answer.
Module.REQUEST_SECONDS = 15

-- Longer than any id the game makes.
const MAX_ID_LENGTH = 24

-- The strings in an array a client sent, or nil for anything else.
local function toIdList(value: unknown): { string }?
	if typeof(value) ~= "table" then
		return nil
	end
	const list = value :: { [unknown]: unknown }
	local count = 0
	for _ in list do
		count += 1
	end
	if count > Module.MAX_ITEMS_PER_SIDE then
		return nil
	end
	const ids = {}
	const seen: { [string]: boolean } = {}
	for index = 1, count do
		const id = list[index]
		if typeof(id) ~= "string" or #id == 0 or #id > MAX_ID_LENGTH or seen[id] then
			return nil
		end
		seen[id] = true
		table.insert(ids, id)
	end
	return ids
end

--[[
	An offer from the two lists a client sent, or nil when either isn't a
	short array of different strings or the two together are too many.
]]
function Module.toOffer(kittenIds: unknown, eggIds: unknown): Offer?
	const kittens = toIdList(kittenIds)
	const eggs = toIdList(eggIds)
	if not kittens or not eggs or #kittens + #eggs > Module.MAX_ITEMS_PER_SIDE then
		return nil
	end
	return { Kittens = kittens, Eggs = eggs }
end

function Module.isEmpty(offer: Offer): boolean
	return #offer.Kittens == 0 and #offer.Eggs == 0
end

--[[
	Why a side can't give this offer, or nil when it can. Only resting kittens
	and eggs still in the bag can be given: a working or following kitten is
	in use, and an egg in a cat house is hatching.
]]
function Module.findProblem(holdings: Holdings, offer: Offer): string?
	for _, id in offer.Kittens do
		const kitten = holdings.Kittens[id]
		if not kitten then
			return "a kitten is no longer there"
		elseif kitten.Job ~= "Resting" then
			return "a kitten is busy"
		end
	end
	for _, id in offer.Eggs do
		if not holdings.Eggs[id] then
			return "an egg is no longer there"
		end
	end
	return nil
end

local function count(items: { [string]: unknown }): number
	local total = 0
	for _ in items do
		total += 1
	end
	return total
end

-- Whether a side still fits its kittens and eggs after giving and getting.
function Module.hasRoom(holdings: Holdings, giving: Offer, getting: Offer, limits: Limits): boolean
	const kittens = count(holdings.Kittens) - #giving.Kittens + #getting.Kittens
	const eggs = count(holdings.Eggs) - #giving.Eggs + #getting.Eggs
	return kittens <= limits.MaxKittens and eggs <= limits.MaxEggs
end

return Module

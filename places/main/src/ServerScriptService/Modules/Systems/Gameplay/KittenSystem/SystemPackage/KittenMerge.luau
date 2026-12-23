--!strict

--[[
	The rule for merging kittens: three of the same breed, all resting and none
	Fluffier already, become one Fluffier kitten. The player picks the kitten to
	keep; the other two are chosen here, preferring ones with nothing worn so
	the fewest cosmetics and fur styles are lost.
]]

const KittenTypes = require("./KittenTypes")

type Kitten = KittenTypes.Kitten

local Module = {}

-- How many kittens a merge uses up, counting the one that is kept.
Module.MERGE_COUNT = 3

local function isMergeable(kitten: Kitten): boolean
	return kitten.Job == "Resting" and not kitten.IsFluffier
end

-- How much a kitten would lose by being merged away.
local function loss(kitten: Kitten): number
	local count = if kitten.Fur then 1 else 0
	if kitten.Cosmetics then
		for _ in kitten.Cosmetics do
			count += 1
		end
	end
	return count
end

--[[
	The other kittens a merge into this one could use up, least valuable
	first. Empty when the kitten itself can't be merged.
]]
function Module.getDonors(kittens: { [string]: Kitten? }, keptId: string): { Kitten }
	const kept = kittens[keptId]
	const donors = {}
	if not kept or not isMergeable(kept) then
		return donors
	end
	for id, kitten in kittens do
		if kitten and id ~= keptId and kitten.BreedId == kept.BreedId and isMergeable(kitten) then
			table.insert(donors, kitten)
		end
	end
	table.sort(donors, function(a, b)
		const lossA, lossB = loss(a), loss(b)
		return if lossA ~= lossB then lossA < lossB else a.Id < b.Id
	end)
	return donors
end

--[[
	The ids of the kittens a merge into this one uses up, or nil when there
	aren't enough of them.
]]
function Module.pickDonors(kittens: { [string]: Kitten? }, keptId: string): { string }?
	const donors = Module.getDonors(kittens, keptId)
	const needed = Module.MERGE_COUNT - 1
	if #donors < needed then
		return nil
	end
	const ids = {}
	for index = 1, needed do
		table.insert(ids, donors[index].Id)
	end
	return ids
end

return Module

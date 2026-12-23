--!strict

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenCatalog = require("./KittenCatalog")
const KittenMerge = require("./KittenMerge")
const KittenNetwork = require("./KittenNetwork")
const KittenTypes = require("./KittenTypes")

type Kitten = KittenTypes.Kitten

local Module = {}

Module.MAX_KITTENS = 300

function Module:CountKittens(player: Player): number
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return 0
	end
	local count = 0
	for _ in data.Kittens do
		count += 1
	end
	return count
end

function Module:HasRoom(player: Player): boolean
	return Module:CountKittens(player) < Module.MAX_KITTENS
end

--[[
	Gives the player a new resting kitten of this breed. Returns nil when the
	breed is unknown, the collection is full, or the data isn't loaded.
]]
function Module:AddKitten(player: Player, breedId: string): Kitten?
	if not KittenCatalog.getBreed(breedId) or not Module:HasRoom(player) then
		return nil
	end
	const id = DataSharedService:TakeNextId(player.UserId)
	if not id then
		return nil
	end
	const kitten: Kitten = { Id = id, BreedId = breedId, Job = "Resting" }
	DataSharedService:UpdateData(player.UserId, function(data)
		const nextData = table.clone(data)
		nextData.Kittens = table.clone(data.Kittens)
		nextData.Kittens[id] = kitten
		return nextData
	end)
	return kitten
end

--[[
	Merges three of the same resting kitten into this one, which becomes
	Fluffier; the two others are used up. Returns false, changing nothing, for
	a kitten the player doesn't have, one that isn't resting or is Fluffier
	already, or when there aren't two matching ones to use.
]]
function Module:MergeKittens(player: Player, kittenId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" then
		return false
	end
	const donorIds = KittenMerge.pickDonors(data.Kittens, kittenId)
	if not donorIds then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		for _, donorId in donorIds do
			nextData.Kittens[donorId] = nil
		end
		const kept = table.clone(current.Kittens[kittenId] :: Kitten)
		kept.IsFluffier = true
		nextData.Kittens[kittenId] = kept
		return nextData
	end)
end

function Module:Init()
	KittenNetwork.MergeKittens.OnServerInvoke = function(player, kittenId)
		return Module:MergeKittens(player, kittenId)
	end
end

return Module

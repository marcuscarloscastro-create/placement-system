--!strict

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenCatalog = require("./KittenCatalog")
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

return Module

--!strict

const Players = game:GetService("Players")
const TextService = game:GetService("TextService")

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenCatalog = require("./KittenCatalog")
const KittenMerge = require("./KittenMerge")
const KittenNameRules = require("./KittenNameRules")
const KittenNetwork = require("./KittenNetwork")
const KittenTypes = require("./KittenTypes")

type Kitten = KittenTypes.Kitten

-- Returns the text as Roblox would show it to everyone, or nil when it can't
-- be checked.
export type NameFilter = (player: Player, text: string) -> string?

local Module = {}

Module.MAX_KITTENS = 300
-- Seconds a player waits between names sent to Roblox's filter.
Module.RENAME_COOLDOWN_SECONDS = 2

-- When each player last asked for a name to be checked, by os.clock().
const lastRenameAt: { [number]: number? } = {}

local function filterWithTextService(player: Player, text: string): string?
	-- FilterStringAsync throws when Roblox's filter service is unreachable.
	const ok, result = pcall(function()
		const filtered =
			TextService:FilterStringAsync(text, player.UserId, Enum.TextFilterContext.PublicChat)
		return filtered:GetNonChatStringForBroadcastAsync()
	end)
	return if ok then result else nil
end

local nameFilter: NameFilter = filterWithTextService

-- Swaps the filter, for specs that can't reach Roblox's filter service.
function Module:SetNameFilter(filter: NameFilter?)
	nameFilter = filter or filterWithTextService
end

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

--[[
	Gives a kitten a nickname, or clears it with an empty name. A name Roblox's
	filter would change is refused instead of saved with # marks in it. Names
	reach the filter at most once per RENAME_COOLDOWN_SECONDS for each player,
	so a client can't use up the server's filter requests. Returns whether it
	was saved and then the saved name, or why it wasn't. `clock` is a reading
	of os.clock().
]]
function Module:RenameKitten(
	player: Player,
	kittenId: unknown,
	name: unknown,
	clock: number?
): (boolean, string)
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" or not data.Kittens[kittenId] then
		return false, "That kitten isn't in your bag."
	end
	const cleaned, problem = KittenNameRules.check(name)
	if not cleaned then
		return false, problem or "That name can't be used."
	end
	if cleaned ~= "" then
		const now = clock or os.clock()
		const last = lastRenameAt[player.UserId]
		if last and now - last < Module.RENAME_COOLDOWN_SECONDS then
			return false, "Wait a moment before renaming again."
		end
		-- Stamped before the filter yields, so requests sent together can't all pass.
		lastRenameAt[player.UserId] = now
		const filtered = nameFilter(player, cleaned)
		if not filtered then
			return false, "Couldn't check that name. Try again."
		elseif filtered ~= cleaned then
			return false, "That name isn't allowed."
		end
	end
	const saved = DataSharedService:UpdateData(player.UserId, function(current)
		const kitten = current.Kittens[kittenId]
		if not kitten then
			return current
		end
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		const renamed = table.clone(kitten)
		renamed.Nickname = if cleaned == "" then nil else cleaned
		nextData.Kittens[kittenId] = renamed
		return nextData
	end)
	if not saved then
		return false, "Couldn't save that name. Try again."
	end
	return true, cleaned
end

function Module:Init()
	KittenNetwork.MergeKittens.OnServerInvoke = function(player, kittenId)
		return Module:MergeKittens(player, kittenId)
	end
	KittenNetwork.RenameKitten.OnServerInvoke = function(player, kittenId, name)
		return Module:RenameKitten(player, kittenId, name)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastRenameAt[player.UserId] = nil
	end)
end

return Module

--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CompanionNetwork = require("./CompanionNetwork")
const CompanionRules = require("./CompanionRules")
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

-- Seconds between copying each player's follower onto the player.
const SYNC_INTERVAL = 0.5

-- The attributes a player carries so every client can draw their follower.
const BREED_ATTRIBUTE = "FollowBreedId"
const FUR_ATTRIBUTE = "FollowFur"
const FLUFFIER_ATTRIBUTE = "FollowFluffier"
const LOOK_ATTRIBUTE = "FollowLook"

type PlayerData = PlayerData.PlayerData
type Kitten = KittenTypes.Kitten

export type Companion = {
	KittenId: string,
	BreedId: string,
	Fur: string?,
	IsFluffier: boolean,
	-- The kitten's cosmetics, encoded by CompanionRules.
	Look: string,
}

local Module = {}

--[[
	The kitten following the player, or nil. A player has at most one; if data
	ever holds two, the one with the lowest id is picked, so it is stable.
]]
function Module.getCompanion(data: PlayerData): Companion?
	local best: Kitten? = nil
	for _, kitten in data.Kittens do
		if kitten and kitten.Job == "Following" and (not best or kitten.Id < best.Id) then
			best = kitten
		end
	end
	if not best then
		return nil
	end
	return {
		KittenId = best.Id,
		BreedId = best.BreedId,
		Fur = best.Fur,
		IsFluffier = best.IsFluffier == true,
		Look = CompanionRules.encodeLook(best.Cosmetics),
	}
end

--[[
	Makes a resting kitten follow the player, and sends any other follower
	back to rest. Returns false for a kitten the player doesn't have or one
	that is working or already following.
]]
function Module:FollowKitten(player: Player, kittenId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" then
		return false
	end
	const kitten = data.Kittens[kittenId]
	if not kitten or kitten.Job ~= "Resting" then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		for id, other in current.Kittens do
			if other and other.Job == "Following" then
				const resting = table.clone(other)
				resting.Job = "Resting"
				nextData.Kittens[id] = resting
			end
		end
		const following = table.clone(current.Kittens[kittenId] :: Kitten)
		following.Job = "Following"
		nextData.Kittens[kittenId] = following
		return nextData
	end)
end

-- Sends a following kitten back to rest. Returns false if it isn't following.
function Module:UnfollowKitten(player: Player, kittenId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" then
		return false
	end
	const kitten = data.Kittens[kittenId]
	if not kitten or kitten.Job ~= "Following" then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		const resting = table.clone(current.Kittens[kittenId] :: Kitten)
		resting.Job = "Resting"
		nextData.Kittens[kittenId] = resting
		return nextData
	end)
end

local function syncPlayer(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	const companion = if data then Module.getCompanion(data) else nil
	player:SetAttribute(BREED_ATTRIBUTE, if companion then companion.BreedId else nil)
	player:SetAttribute(FUR_ATTRIBUTE, if companion then companion.Fur else nil)
	player:SetAttribute(
		FLUFFIER_ATTRIBUTE,
		if companion and companion.IsFluffier then true else nil
	)
	player:SetAttribute(LOOK_ATTRIBUTE, if companion then companion.Look else nil)
end

function Module:Init()
	CompanionNetwork.FollowKitten.OnServerInvoke = function(player, kittenId)
		return Module:FollowKitten(player, kittenId)
	end
	CompanionNetwork.UnfollowKitten.OnServerInvoke = function(player, kittenId)
		return Module:UnfollowKitten(player, kittenId)
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			task.wait(SYNC_INTERVAL)
			for _, player in Players:GetPlayers() do
				syncPlayer(player)
			end
		end
	end)
end

return Module

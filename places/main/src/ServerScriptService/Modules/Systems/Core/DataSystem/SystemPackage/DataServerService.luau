--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")
const ProfileStore = require("@game/ServerScriptService/ServerPackages/ProfileStore")

const DataSharedService = require("./DataSharedService")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const ReplicationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationServerService"
)

-- Bump the version only for a save format that old profiles can't reconcile
-- into: a new store starts every player from scratch.
const STORE_NAME = "PlayerData_v1"

type PlayerData = PlayerData.PlayerData
-- ProfileStore's own types fail strict checking, so profiles go untyped.
type Profile = any

local Module = setmetatable({}, DataSharedService)

const profiles: { [Player]: Profile? } = {}
const loadedCallbacks: { (Player) -> () } = {}

--[[
	Runs the callback for every player whose data has loaded, including those
	already loaded when it is registered. It runs in its own thread, so it may
	yield.
]]
function Module:OnDataLoaded(callback: (player: Player) -> ())
	table.insert(loadedCallbacks, callback)
	for player in profiles do
		task.spawn(callback, player)
	end
end

function Module:IsLoaded(player: Player): boolean
	return profiles[player] ~= nil
end

--[[
	Saves the player's data right away instead of at the next autosave. Use it
	after a change that must not be lost or half-done if the server crashes,
	such as items changing hands. Does nothing for a player whose data isn't
	loaded.
]]
function Module:SaveNow(player: Player)
	const profile = profiles[player]
	const data = Module:GetData(player.UserId)
	if not profile or not data then
		return
	end
	-- Charm's subscription points profile.Data at the newest table, but the
	-- save must not depend on it having run yet.
	(profile :: Profile).Data = data;
	(profile :: Profile):Save()
end

local function endSession(player: Player)
	const profile = profiles[player]
	if not profile then
		return
	end
	profiles[player] = nil
	const data = Module:GetData(player.UserId)
	if data then
		const finalData = table.clone(data)
		finalData.LastOnline = os.time()
		profile.Data = finalData
	end
	Module:SetData(player.UserId, nil)
	profile:EndSession()
end

local function loadAsync(store: any, player: Player)
	const profile: Profile? = store:StartSessionAsync(`Player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if not profile then
		player:Kick("Your cafe couldn't load. Please rejoin!")
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		if profiles[player] == profile then
			profiles[player] = nil
			Module:SetData(player.UserId, nil)
			player:Kick("Your cafe was opened on another server. Please rejoin!")
		end
	end)
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	profiles[player] = profile
	const userId = player.UserId
	Module:SetData(userId, table.clone(profile.Data))
	ReplicationServerService:ShareWithPlayer(player, {
		[`Data-{userId}`] = Charm.computed(function()
			return Module.getAllData()[userId]
		end),
	})
	for _, callback in loadedCallbacks do
		task.spawn(callback, player)
	end
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	const store: any = ProfileStore.New(STORE_NAME, PlayerData.new())

	-- Profiles save whatever table profile.Data points at, so each change to
	-- the signal points it at the new table.
	Charm.subscribe(Module.getAllData, function(all)
		for player, profile in profiles do
			const data = all[player.UserId]
			if data and (profile :: Profile).Data ~= data then
				(profile :: Profile).Data = data
			end
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		loadAsync(store, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(loadAsync, store, player)
	end
	Players.PlayerRemoving:Connect(endSession)
end

return Module

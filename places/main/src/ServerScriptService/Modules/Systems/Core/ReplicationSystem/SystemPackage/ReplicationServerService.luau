--!strict

const Players = game:GetService("Players")

const CharmSync = require("@game/ReplicatedStorage/Packages/CharmSync")

const ReplicationNetwork = require("./ReplicationNetwork")

type Getters = { [string]: () -> any }

local Module = {}

const sharedGetters: Getters = {}
const pendingByPlayer: { [Player]: Getters? } = {}
const readyPlayers: { [Player]: true? } = {}

local function addPending(player: Player, getters: Getters)
	const pending = pendingByPlayer[player] or {}
	for key, getter in getters do
		pending[key] = getter
	end
	pendingByPlayer[player] = pending
end

--[[
	Sends these signals to every player, now and as players join. Each key
	names one signal for everyone.
]]
function Module:ShareWithEveryone(getters: Getters)
	for key, getter in getters do
		sharedGetters[key] = getter
	end
	for player in readyPlayers do
		CharmSync.server.addSignalsToClient(player, getters)
	end
end

--[[
	Sends these signals to one player. Signals given before the player's
	client is ready are sent once it is. Keys must be unique to the player,
	for example by including their UserId.
]]
function Module:ShareWithPlayer(player: Player, getters: Getters)
	if readyPlayers[player] then
		CharmSync.server.addSignalsToClient(player, getters)
	else
		addPending(player, getters)
	end
end

local function onReady(player: Player)
	if readyPlayers[player] then
		return
	end
	readyPlayers[player] = true
	CharmSync.server.addSignalsToClient(player, sharedGetters)
	const pending = pendingByPlayer[player]
	pendingByPlayer[player] = nil
	if pending then
		CharmSync.server.addSignalsToClient(player, pending)
	end
end

local function onPlayerRemoving(player: Player)
	readyPlayers[player] = nil
	pendingByPlayer[player] = nil
	CharmSync.server.removeClient(player)
end

function Module:Init()
	CharmSync.server.connect(function(player, payloads)
		ReplicationNetwork.Sync:FireClient(player, payloads)
	end)
	ReplicationNetwork.Ready.OnServerEvent:Connect(onReady)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return Module

--!strict

const CharmSync = require("@game/ReplicatedStorage/Packages/CharmSync")

const ReplicationNetwork = require("./ReplicationNetwork")

local Module = {}

--[[
	Fills these setters with the server's signals of the same keys. Call it in
	Init: the first payload arrives right after every client Start has run.
]]
function Module:Receive(setters: { [string]: (any) -> any })
	CharmSync.client.addSignals(setters)
end

function Module:Start()
	ReplicationNetwork.Sync.OnClientEvent:Connect(function(payloads)
		CharmSync.client.patch(payloads)
	end)
	ReplicationNetwork.Ready:FireServer()
end

return Module

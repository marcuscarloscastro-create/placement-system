--!strict

const Players = game:GetService("Players")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const DataSharedService = require("./DataSharedService")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const ReplicationClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationClientService"
)

type PlayerData = PlayerData.PlayerData

local Module = setmetatable({}, DataSharedService)

-- The local player's data as the server last sent it, or nil until it loads.
const getMyData, setMyData = Charm.signal(nil :: PlayerData?)

Module.getMyData = getMyData

function Module:Init()
	ReplicationClientService:Receive({
		[`Data-{Players.LocalPlayer.UserId}`] = setMyData,
	})
end

return Module

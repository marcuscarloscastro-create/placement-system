--!strict

const Players = game:GetService("Players")

const PlotSharedService = require("./PlotSharedService")
const ReplicationClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationClientService"
)

local Module = setmetatable({}, PlotSharedService)

function Module:GetMyPlotNumber(): number?
	return Module:GetPlotNumberOf(Players.LocalPlayer.UserId)
end

function Module:Init()
	ReplicationClientService:Receive({ Plots = Module._setOwners })
end

return Module

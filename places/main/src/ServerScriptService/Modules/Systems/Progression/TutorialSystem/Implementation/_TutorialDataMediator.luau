--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const TutorialRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialRules"
)
const TutorialServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialServerService"
)

local Module = {}

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	DataServerService:OnDataLoaded(function(player)
		TutorialServerService:Begin(player)
	end)
	-- Progress comes from the player's data, wherever in the game it changes.
	Charm.subscribe(DataSharedService.getAllData, function(all)
		for _, player in Players:GetPlayers() do
			const data = all[player.UserId]
			if data and data.TutorialStep >= 1 and data.TutorialStep < TutorialRules.STEP_DONE then
				-- Saving a step changes the data, so it waits for this change to finish.
				task.defer(TutorialServerService.Refresh, TutorialServerService, player)
			end
		end
	end)
end

return Module

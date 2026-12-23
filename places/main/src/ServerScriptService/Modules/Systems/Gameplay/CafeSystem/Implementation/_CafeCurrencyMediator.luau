--!strict

const CafeRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeRules")
const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)

local Module = {}

function Module:Init()
	CurrencyServerService:SetIncomeProvider(function(data)
		return CafeRules.getIncomePerSecond(
			CafeServerService.getWorkingCuteness(data),
			CafeServerService.getUpgrades(data).DecorMultiplier
		)
	end)
end

return Module

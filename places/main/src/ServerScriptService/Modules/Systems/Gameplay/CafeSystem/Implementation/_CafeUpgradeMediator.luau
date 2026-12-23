--!strict

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)

local Module = {}

function Module:Init()
	CafeServerService:SetUpgradeProvider(function(data)
		return {
			Seats = data.SeatCount,
			PriceMultiplier = UpgradeCatalog.getMenuMultiplier(data.MenuLevel),
			DecorMultiplier = UpgradeCatalog.getDecorMultiplier(data.DecorLevel),
		}
	end)
end

return Module

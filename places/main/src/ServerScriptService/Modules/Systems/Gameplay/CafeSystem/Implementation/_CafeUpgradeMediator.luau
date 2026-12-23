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
			-- Menu raises coins a second, so the HUD figure matches what it
			-- earns; orders only carry the income boost.
			PriceMultiplier = UpgradeCatalog.INCOME_BOOST,
			DecorMultiplier = UpgradeCatalog.getDecorMultiplier(data.DecorLevel),
		}
	end)
end

return Module

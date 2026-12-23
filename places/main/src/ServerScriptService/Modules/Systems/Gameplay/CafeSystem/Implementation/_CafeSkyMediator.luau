--!strict

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const SkyRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/SkySystem/SystemPackage/SkyRules"
)

local Module = {}

-- Cozy weather brings more customers to every cafe.
function Module:Init()
	CafeServerService:SetCustomerBoostProvider(function()
		return SkyRules.getCustomerMultiplier(workspace:GetServerTimeNow())
	end)
end

return Module

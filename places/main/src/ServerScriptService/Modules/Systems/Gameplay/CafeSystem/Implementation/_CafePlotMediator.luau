--!strict

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
)

local Module = {}

function Module:Init()
	PlotServerService:OnPlotClaimed(function(player, plotNumber)
		const plot = PlotServerService:GetPlotModel(plotNumber)
		if not plot then
			return
		end
		const geometry = CafeServerService.readGeometry(plot)
		if geometry then
			CafeServerService:OpenCafe(player, plotNumber, geometry)
		else
			warn(`Plot {plot:GetFullName()} has no CafeDoor or Counter part`)
		end
	end)
	PlotServerService:OnPlotReleased(function(_player, plotNumber)
		CafeServerService:CloseCafe(plotNumber)
	end)
end

return Module

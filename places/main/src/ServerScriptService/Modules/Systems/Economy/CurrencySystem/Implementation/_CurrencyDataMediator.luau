--!strict

const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)

local Module = {}

function Module:Init()
	DataServerService:OnDataLoaded(function(player)
		CurrencyServerService:PayOfflineEarnings(player)
	end)
end

return Module

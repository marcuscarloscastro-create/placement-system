--!strict

const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const UpgradeCatalog = require("./UpgradeCatalog")
const UpgradeNetwork = require("./UpgradeNetwork")

local Module = {}

--[[
	Buys the next level of an upgrade with coins. Returns false, changing
	nothing, for an unknown upgrade, one already at its top level, or too few
	coins.
]]
function Module:BuyUpgrade(player: Player, upgradeId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(upgradeId) ~= "string" then
		return false
	end
	const info = UpgradeCatalog.getUpgrade(upgradeId)
	if not info then
		return false
	end
	const level = info.GetLevel(data)
	const cost = UpgradeCatalog.getCost(info, level)
	if
		not cost
		or not CurrencyServerService:TrySpend(
			player,
			cost,
			{ Reason = "Upgrade", Item = upgradeId }
		)
	then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		info.SetLevel(nextData, info.GetLevel(current) + 1)
		return nextData
	end)
end

function Module:Init()
	UpgradeNetwork.BuyUpgrade.OnServerInvoke = function(player, upgradeId)
		return Module:BuyUpgrade(player, upgradeId)
	end
end

return Module

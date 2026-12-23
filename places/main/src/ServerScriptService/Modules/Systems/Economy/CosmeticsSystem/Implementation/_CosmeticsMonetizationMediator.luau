--!strict

const CosmeticsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticsServerService"
)
const MonetizationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationServerService"
)

local Module = {}

function Module:Init()
	CosmeticsServerService:SetRobuxPrompter(function(player, productId)
		MonetizationServerService:PromptProduct(player, productId)
	end)
	MonetizationServerService:RegisterProductGrant({
		Matches = function(productId)
			return CosmeticsServerService:FindByProductId(productId) ~= nil
		end,
		Grant = function(player, productId)
			const item = CosmeticsServerService:FindByProductId(productId)
			if item then
				CosmeticsServerService:GrantCosmetic(player, item.Id)
			end
		end,
	})
end

return Module

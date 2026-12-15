--!strict

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const EggServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggServerService"
)

local Module = {}

function Module:Init()
	-- A new kitten goes straight to work when a cafe spot is free, so a new
	-- player's first hatch starts earning without a trip to the backpack.
	EggServerService:OnKittenHatched(function(player, kitten)
		CafeServerService:AssignKitten(player, kitten.Id)
	end)
end

return Module

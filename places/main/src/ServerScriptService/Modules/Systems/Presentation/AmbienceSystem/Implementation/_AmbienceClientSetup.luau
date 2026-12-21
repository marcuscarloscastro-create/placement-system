--!strict

const AmbienceClientService = require("../SystemPackage/AmbienceClientService")
const CafeTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeTypes")

local Module = {}

-- Townspeople look like the cafe's customers.
function Module:Init()
	AmbienceClientService:RegisterWalkerTemplates(CafeTypes.CustomerLooks)
end

return Module

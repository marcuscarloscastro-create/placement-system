--!strict

const CafeSharedService = require("./CafeSharedService")
const ReplicationClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationClientService"
)

local Module = setmetatable({}, CafeSharedService)

function Module:Init()
	const setters = {}
	for plotNumber = 1, Module.MAX_CAFES do
		setters[Module.getSyncKey(plotNumber)] = Module._getSetter(plotNumber)
	end
	ReplicationClientService:Receive(setters)
end

return Module

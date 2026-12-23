--!strict

const RunService = game:GetService("RunService")

const BenchServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BenchSystem/SystemPackage/BenchServerService"
)

-- The map builder names every bench model this.
const BENCH_NAME = "Bench"

local Module = {}

-- The solid block a bench is built around: the only part that collides.
local function findSeatBlock(bench: Model): BasePart?
	for _, child in bench:GetChildren() do
		if child:IsA("BasePart") and child.CanCollide then
			return child
		end
	end
	return nil
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	for _, descendant in workspace:GetDescendants() do
		if descendant:IsA("Model") and descendant.Name == BENCH_NAME then
			const block = findSeatBlock(descendant)
			if block then
				BenchServerService:AddSeats(block, descendant)
			end
		end
	end
end

return Module

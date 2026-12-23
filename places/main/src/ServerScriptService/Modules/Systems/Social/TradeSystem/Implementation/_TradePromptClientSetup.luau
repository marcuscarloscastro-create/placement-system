--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const TradeClientService = require(
	"@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeClientService"
)

const PROMPT_NAME = "TradePrompt"

local Module = {}

-- Puts a "Trade" prompt on another player's character.
local function addPrompt(other: Player, character: Model)
	const root = character:WaitForChild("HumanoidRootPart", 10)
	if not root or not character:IsDescendantOf(workspace) then
		return
	end
	const prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = "Trade"
	prompt.ObjectText = other.DisplayName
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		TradeClientService:RequestTrade(other.UserId)
	end)
	prompt.Parent = root
end

local function watchPlayer(other: Player)
	if other == Players.LocalPlayer then
		return
	end
	if other.Character then
		task.spawn(addPrompt, other, other.Character)
	end
	other.CharacterAdded:Connect(function(character)
		addPrompt(other, character)
	end)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	for _, other in Players:GetPlayers() do
		watchPlayer(other)
	end
	Players.PlayerAdded:Connect(watchPlayer)
end

return Module

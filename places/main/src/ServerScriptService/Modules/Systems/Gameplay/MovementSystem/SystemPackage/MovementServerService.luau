--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const MovementNetwork = require("./MovementNetwork")
const MovementRules = require("./MovementRules")

local Module = {}

const sprinting: { [Player]: boolean? } = {}

local function applySpeed(player: Player)
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = MovementRules.getSpeed(sprinting[player] == true)
	end
end

--[[
	Sets whether the player sprints, and their walk speed to match. The server
	sets the speed, so the client only ever asks. Returns false for anything
	but a boolean.
]]
function Module:SetSprinting(player: Player, isSprinting: unknown): boolean
	if typeof(isSprinting) ~= "boolean" then
		return false
	end
	sprinting[player] = if isSprinting then true else nil
	applySpeed(player)
	return true
end

local function watchPlayer(player: Player)
	-- A new character starts at walking speed, so a held key must be pressed again.
	player.CharacterAdded:Connect(function()
		sprinting[player] = nil
	end)
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	MovementNetwork.SetSprinting.OnServerEvent:Connect(function(player, isSprinting)
		Module:SetSprinting(player, isSprinting)
	end)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function(player)
		sprinting[player] = nil
	end)
end

return Module

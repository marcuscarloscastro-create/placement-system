--!strict

const ContextActionService = game:GetService("ContextActionService")
const RunService = game:GetService("RunService")

const MovementNetwork = require("./MovementNetwork")

const SPRINT_ACTION = "Sprint"

local Module = {}

local function onSprint(
	_action: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		MovementNetwork.SetSprinting:FireServer(true)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		MovementNetwork.SetSprinting:FireServer(false)
	end
	-- Sunk, so Shift doesn't also toggle the camera's shift lock.
	return Enum.ContextActionResult.Sink
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	-- Touch players get a button; the keyboard and the left stick button hold it.
	ContextActionService:BindActionAtPriority(
		SPRINT_ACTION,
		onSprint,
		true,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.LeftShift,
		Enum.KeyCode.ButtonL3
	)
	ContextActionService:SetTitle(SPRINT_ACTION, "Sprint")
end

return Module

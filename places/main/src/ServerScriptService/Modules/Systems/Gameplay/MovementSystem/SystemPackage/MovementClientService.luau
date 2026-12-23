--!strict

const ContextActionService = game:GetService("ContextActionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const MovementNetwork = require("./MovementNetwork")

const SPRINT_ACTION = "Sprint"

-- Space between the Sprint and Jump buttons, in pixels.
const BUTTON_GAP = 8

local Module = {}

--[[
	Roblox puts a custom button where the Jump button is on a small phone, so
	Sprint is moved to sit just left of Jump at the same height, and follows
	it when the screen turns or resizes.
]]
local function keepClearOfJump()
	const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	const touchGui = playerGui:WaitForChild("TouchGui", 10)
	const controls = touchGui and touchGui:WaitForChild("TouchControlFrame", 10)
	const jump = controls and controls:WaitForChild("JumpButton", 10)
	const sprint = ContextActionService:GetButton(SPRINT_ACTION)
	const frame = sprint and sprint.Parent
	if not jump or not sprint or not (frame and frame:IsA("GuiObject")) then
		return
	end
	local function place()
		const offset = jump.AbsolutePosition - frame.AbsolutePosition
		const size = sprint.AbsoluteSize
		ContextActionService:SetPosition(
			SPRINT_ACTION,
			UDim2.fromOffset(
				offset.X - size.X - BUTTON_GAP,
				offset.Y + (jump.AbsoluteSize.Y - size.Y) / 2
			)
		)
	end
	place()
	jump:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
end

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
	if UserInputService.TouchEnabled then
		task.spawn(keepClearOfJump)
	end
end

return Module

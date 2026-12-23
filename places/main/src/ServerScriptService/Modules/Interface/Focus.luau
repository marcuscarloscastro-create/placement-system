--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FocusRules = require("./FocusRules")

const cleanup = Vide.cleanup

local Module = {}

-- Frames to let the layout settle, so buttons report where they sit.
const SETTLE_FRAMES = 2

local function settle()
	for _ = 1, SETTLE_FRAMES do
		RunService.RenderStepped:Wait()
	end
end

local function isShown(button: GuiObject, root: GuiObject): boolean
	local current: Instance? = button
	while current and current ~= root.Parent do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		current = current.Parent
	end
	return button.AbsoluteSize.X > 0 and button.AbsoluteSize.Y > 0
end

--[[
	For a player on a controller, selects the first button in scanRoot when a
	window opens (or fallback, when it has none), and lets go of the selection
	when the window goes away. Keyboard, mouse, and touch players see nothing.
	Call it from a Vide scope.
]]
function Module.onOpen(window: GuiObject, scanRoot: GuiObject, fallback: GuiObject?)
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
		return
	end

	task.spawn(function()
		settle()
		if not window:IsDescendantOf(game) then
			return
		end
		const buttons: { GuiButton } = {}
		const candidates: { FocusRules.Candidate } = {}
		for _, descendant in scanRoot:GetDescendants() do
			if descendant:IsA("GuiButton") then
				table.insert(buttons, descendant)
				table.insert(candidates, {
					Position = descendant.AbsolutePosition,
					IsVisible = isShown(descendant, scanRoot),
					IsSelectable = descendant.Selectable,
				})
			end
		end
		const index = FocusRules.pickDefault(candidates)
		const target: GuiObject? = if index then buttons[index] else fallback
		if target then
			GuiService.SelectedObject = target
		end
	end)

	cleanup(function()
		-- A row a list already removed is no longer under the window, but the
		-- selection would still point at it.
		const selected = GuiService.SelectedObject
		if selected and (selected:IsDescendantOf(window) or not selected:IsDescendantOf(game)) then
			GuiService.SelectedObject = nil
		end
	end)
end

--[[
	For a player on a controller, selects one button once the layout settles:
	for a button that only appears after its window opens.
]]
function Module.select(button: GuiObject)
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
		return
	end
	task.spawn(function()
		settle()
		if button:IsDescendantOf(game) then
			GuiService.SelectedObject = button
		end
	end)
end

return Module

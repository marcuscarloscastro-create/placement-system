--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Screen = require("./Screen")
const Selection = require("./Selection")

const cleanup = Vide.cleanup
const effect = Vide.effect

local Module = {}

const CAP_NAME = "TextSizeCap"

local function isText(instance: Instance): boolean
	return instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox")
end

local function capText(label: TextLabel | TextButton | TextBox)
	if label.TextScaled or label:FindFirstChild(CAP_NAME) then
		return
	end
	const cap = Instance.new("UITextSizeConstraint")
	cap.Name = CAP_NAME
	cap.MaxTextSize = label.TextSize
	cap.Parent = label
	-- A bound TextSize can change after the cap is made.
	label:GetPropertyChangedSignal("TextSize"):Connect(function()
		const current = label:FindFirstChild(CAP_NAME)
		if current and current:IsA("UITextSizeConstraint") then
			current.MaxTextSize = label.TextSize
		end
	end)
end

local function uncapText(label: Instance)
	const cap = label:FindFirstChild(CAP_NAME)
	if cap then
		cap:Destroy()
	end
end

--[[
	Applies two settings to every button and label under root, now and as more
	appear: the controller highlight on buttons, and, while the player's text
	size is above the default, a cap that holds each label at its authored size.
	Roblox would otherwise grow the text inside boxes that don't grow with it;
	panels that make room for larger text scale themselves instead.
	Call it from a Vide scope; it stops when the scope does.
]]
function Module.watch(root: Instance)
	local isCapping = false

	local function setUp(instance: Instance)
		if instance:IsA("GuiButton") then
			instance.SelectionImageObject = Selection.highlight()
		end
		if isCapping and isText(instance) then
			capText(instance :: any)
		end
	end

	for _, descendant in root:GetDescendants() do
		setUp(descendant)
	end
	cleanup(root.DescendantAdded:Connect(setUp))

	effect(function()
		isCapping = Screen.textScale() > 1
		for _, descendant in root:GetDescendants() do
			if not isText(descendant) then
				continue
			end
			if isCapping then
				capText(descendant :: any)
			else
				uncapText(descendant)
			end
		end
	end)
end

return Module

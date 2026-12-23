--!strict

const Theme = require("./Theme")

local Module = {}

local highlight: Frame? = nil

--[[
	The frame a controller draws around the selected button: a white ring edged
	in dark, so it reads on pink, paper, and the world behind a panel. Every
	button shares the one instance.
]]
function Module.highlight(): Frame
	if highlight then
		return highlight
	end
	const outer = Instance.new("Frame")
	outer.Name = "SelectionHighlight"
	outer.BackgroundTransparency = 1
	outer.Size = UDim2.new(1, 12, 1, 12)
	outer.Position = UDim2.fromOffset(-6, -6)

	const outerCorner = Instance.new("UICorner")
	outerCorner.CornerRadius = UDim.new(0, 18)
	outerCorner.Parent = outer
	const outerStroke = Instance.new("UIStroke")
	outerStroke.Color = Theme.Ink
	outerStroke.Thickness = 3
	outerStroke.Parent = outer

	const inner = Instance.new("Frame")
	inner.Name = "Ring"
	inner.BackgroundTransparency = 1
	inner.Size = UDim2.new(1, -6, 1, -6)
	inner.Position = UDim2.fromOffset(3, 3)
	const innerCorner = Instance.new("UICorner")
	innerCorner.CornerRadius = UDim.new(0, 15)
	innerCorner.Parent = inner
	const innerStroke = Instance.new("UIStroke")
	innerStroke.Color = Color3.new(1, 1, 1)
	innerStroke.Thickness = 4
	innerStroke.Parent = inner
	inner.Parent = outer

	highlight = outer
	return outer
end

return Module

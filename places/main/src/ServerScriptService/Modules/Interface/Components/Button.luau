--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Theme = require("../Theme")

const create = Vide.create
const read = Vide.read
const source = Vide.source
const spring = Vide.spring

export type Props = {
	Text: string | () -> string,
	OnActivate: () -> (),
	Color: (Color3 | () -> Color3)?,
	-- A disabled button still takes presses, so its parent can show why.
	IsDisabled: (() -> boolean)?,
	Size: (UDim2 | () -> UDim2)?,
	Position: (UDim2 | () -> UDim2)?,
	AnchorPoint: (Vector2 | () -> Vector2)?,
	LayoutOrder: number?,
	TextSize: (number | () -> number)?,
	Name: string?,
}

local function isDisabled(props: Props): boolean
	return if props.IsDisabled then props.IsDisabled() else false
end

return function(props: Props): TextButton
	const isPressed = source(false)
	const scale = spring(function()
		return if isPressed() then 0.92 else 1
	end, 0.1)

	return create("TextButton")({
		Name = props.Name or "Button",
		Size = props.Size or UDim2.fromOffset(160, Theme.PrimaryTarget),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		BackgroundColor3 = function()
			if isDisabled(props) then
				return Theme.Disabled
			end
			return if props.Color then read(props.Color) else Theme.Pink
		end,
		FontFace = Theme.Font,
		Text = props.Text,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = props.TextSize or 24,
		Selectable = true,

		Activated = function()
			props.OnActivate()
		end,
		MouseButton1Down = function()
			isPressed(true)
		end,
		MouseButton1Up = function()
			isPressed(false)
		end,
		MouseLeave = function()
			isPressed(false)
		end,

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		create("UIScale")({ Scale = scale }),
		create("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Color = Color3.new(0, 0, 0),
			Transparency = 0.6,
			Thickness = 1.5,
		}),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})
end

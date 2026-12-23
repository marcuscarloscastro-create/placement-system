--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Theme = require("../Theme")

const create = Vide.create
const show = Vide.show

export type Props = {
	-- The selected item's name, or nil when nothing is selected.
	Title: () -> string?,
	-- A one-line tip under the title.
	Hint: () -> string?,
	-- The button's text, or nil for an item with no action.
	ActionText: () -> string?,
	-- Why the action can't run now, or nil when it can.
	DisabledReason: () -> string?,
	OnAction: () -> (),
	-- A second button beside the first, or nil for none. It is never disabled.
	SecondaryText: (() -> string?)?,
	OnSecondary: (() -> ())?,
	Position: (UDim2 | () -> UDim2)?,
	AnchorPoint: Vector2?,
}

const BUTTON_WIDTH = 150
const BUTTON_GAP = 8
const BASE_WIDTH = 420

return function(props: Props): Frame
	local function hasSecondary(): boolean
		const secondaryText = props.SecondaryText
		return secondaryText ~= nil and secondaryText() ~= nil
	end

	-- The text takes the button's room when there is no button.
	local function textInset(): number
		local inset = if props.ActionText() then -170 else -8
		if hasSecondary() then
			inset -= BUTTON_WIDTH + BUTTON_GAP
		end
		return inset
	end

	return create("Frame")({
		Name = "ItemActionBar",
		Size = function()
			return UDim2.fromOffset(
				BASE_WIDTH + if hasSecondary() then BUTTON_WIDTH + BUTTON_GAP else 0,
				64
			)
		end,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Theme.Paper,
		BackgroundTransparency = 0.05,
		Visible = function()
			return props.Title() ~= nil
		end,

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		create("UIStroke")({ Color = Theme.PinkDark, Thickness = 2 }),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 8),
		}),
		create("TextLabel")({
			Name = "Title",
			Size = function()
				return UDim2.new(1, textInset(), 0, 30)
			end,
			Position = UDim2.fromOffset(0, 6),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 24,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return props.Title() or ""
			end,
		}),
		create("TextLabel")({
			Name = "Hint",
			Size = function()
				return UDim2.new(1, textInset(), 0, 20)
			end,
			Position = UDim2.fromOffset(0, 36),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 15,
			TextColor3 = function()
				return if props.DisabledReason() then Theme.PinkDark else Theme.Ink
			end,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return props.DisabledReason() or props.Hint() or ""
			end,
		}),
		show(function()
			return props.ActionText() ~= nil
		end, function()
			return Button({
				Name = "Action",
				Text = function()
					return props.ActionText() or ""
				end,
				Size = UDim2.fromOffset(150, 48),
				Position = UDim2.fromScale(1, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				TextSize = 22,
				IsDisabled = function()
					return props.DisabledReason() ~= nil
				end,
				OnActivate = props.OnAction,
			})
		end),
		show(hasSecondary, function()
			return Button({
				Name = "Secondary",
				Text = function()
					const secondaryText = props.SecondaryText
					return if secondaryText then secondaryText() or "" else ""
				end,
				Size = UDim2.fromOffset(BUTTON_WIDTH, 48),
				Position = UDim2.new(1, -(BUTTON_WIDTH + BUTTON_GAP), 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				TextSize = 22,
				Color = Theme.Green,
				OnActivate = function()
					if props.OnSecondary then
						props.OnSecondary()
					end
				end,
			})
		end),
	})
end

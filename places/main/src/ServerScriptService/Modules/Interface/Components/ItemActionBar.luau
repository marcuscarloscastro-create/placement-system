--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Theme = require("../Theme")

const create = Vide.create
const indexes = Vide.indexes

export type Action = {
	Text: string,
	OnActivate: () -> (),
	Color: Color3?,
	-- Why the action can't run now, or nil when it can.
	DisabledReason: string?,
}

export type Props = {
	-- The selected item's name, or nil when nothing is selected.
	Title: () -> string?,
	-- A one-line tip under the title.
	Hint: () -> string?,
	-- The buttons, left to right; the last is the main one. An item with no
	-- action has none.
	Actions: () -> { Action },
	-- Shows a small Rename button by the title while it returns true.
	CanRename: (() -> boolean)?,
	OnRename: (() -> ())?,
	-- Stacks the buttons under the title and makes the bar narrower, for a small
	-- phone screen.
	Compact: (() -> boolean)?,
	Position: (UDim2 | () -> UDim2)?,
	AnchorPoint: (Vector2 | () -> Vector2)?,
}

const TEXT_WIDTH = 260
const RENAME_WIDTH = 72
const BUTTON_WIDTH = 132
const BUTTON_GAP = 8
const BAR_PADDING = 22
const COMPACT_BUTTON_WIDTH = 100
const COMPACT_BUTTON_HEIGHT = 40
const COMPACT_BAR_HEIGHT = 108

return function(props: Props): Frame
	local function isCompact(): boolean
		return props.Compact ~= nil and props.Compact()
	end

	local function buttonWidth(): number
		return if isCompact() then COMPACT_BUTTON_WIDTH else BUTTON_WIDTH
	end

	local function buttonHeight(): number
		return if isCompact() then COMPACT_BUTTON_HEIGHT else 48
	end

	local function buttonsWidth(): number
		const count = #props.Actions()
		return if count == 0 then 0 else count * (buttonWidth() + BUTTON_GAP) - BUTTON_GAP
	end

	-- The width the title and hint have: the whole bar when compact.
	local function textWidth(): number
		return if isCompact() then math.max(TEXT_WIDTH, buttonsWidth()) else TEXT_WIDTH
	end

	local function canRename(): boolean
		return props.OnRename ~= nil and (props.CanRename == nil or props.CanRename())
	end

	-- The first action that can't run says why on the hint line.
	local function disabledReason(): string?
		for _, action in props.Actions() do
			if action.DisabledReason then
				return action.DisabledReason
			end
		end
		return nil
	end

	return create("Frame")({
		Name = "ItemActionBar",
		Size = function()
			const width = buttonsWidth()
			if isCompact() then
				return UDim2.fromOffset(
					textWidth() + BAR_PADDING,
					if width > 0 then COMPACT_BAR_HEIGHT else 64
				)
			end
			return UDim2.fromOffset(
				TEXT_WIDTH + BAR_PADDING + width + if width > 0 then 12 else 0,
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
				return UDim2.fromOffset(
					textWidth() - 14 - if canRename() then RENAME_WIDTH + 6 else 0,
					30
				)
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
		create("TextButton")({
			Name = "Rename",
			Size = UDim2.fromOffset(RENAME_WIDTH, 28),
			Position = function()
				return UDim2.fromOffset(textWidth() - 14 - RENAME_WIDTH, 6)
			end,
			BackgroundColor3 = Theme.PaperShade,
			FontFace = Theme.BodyFont,
			TextSize = 14,
			TextColor3 = Theme.Ink,
			Text = "Rename",
			Selectable = true,
			Visible = canRename,

			Activated = function()
				if props.OnRename then
					props.OnRename()
				end
			end,

			create("UICorner")({ CornerRadius = UDim.new(0, 10) }),
			create("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Theme.PinkDark,
				Thickness = 1.5,
			}),
		}),
		create("TextLabel")({
			Name = "Hint",
			Size = function()
				return UDim2.fromOffset(textWidth() - 14, 20)
			end,
			Position = UDim2.fromOffset(0, 36),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 14,
			TextColor3 = function()
				return if disabledReason() then Theme.PinkDark else Theme.Ink
			end,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return disabledReason() or props.Hint() or ""
			end,
		}),
		create("Frame")({
			Name = "Actions",
			Size = function()
				return UDim2.fromOffset(0, buttonHeight())
			end,
			AutomaticSize = Enum.AutomaticSize.X,
			Position = function()
				return if isCompact() then UDim2.new(0, 0, 1, -8) else UDim2.fromScale(1, 0.5)
			end,
			AnchorPoint = function()
				return if isCompact() then Vector2.new(0, 1) else Vector2.new(1, 0.5)
			end,
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, BUTTON_GAP),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			indexes(props.Actions, function(action, index)
				return Button({
					Name = "Action",
					LayoutOrder = index,
					Text = function()
						return action().Text
					end,
					Color = function()
						return action().Color or Theme.Pink
					end,
					Size = function()
						return UDim2.fromOffset(buttonWidth(), buttonHeight())
					end,
					TextSize = function()
						return if isCompact() then 16 else 18
					end,
					IsDisabled = function()
						return action().DisabledReason ~= nil
					end,
					OnActivate = function()
						const current = action()
						if not current.DisabledReason then
							current.OnActivate()
						end
					end,
				})
			end),
		}),
	})
end

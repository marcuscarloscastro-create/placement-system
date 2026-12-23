--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create
const indexes = Vide.indexes

export type DayState = "Claimed" | "Ready" | "Next" | "Later"

export type Day = {
	-- Which day of the cycle this is, from 1.
	Step: number,
	-- What the day gives, such as "100 coins" or "Rare Egg".
	Reward: string,
	State: DayState,
	-- The last day gives the big prize, so it is drawn to stand out.
	IsFinal: boolean,
}

export type Props = {
	Days: () -> { Day },
	-- Why nothing can be claimed now, such as when the next reward comes;
	-- nil when today's reward is ready.
	Reason: () -> string?,
	OnClaim: () -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const CELL_SIZE = Vector2.new(128, 108)
const FOOTER_HEIGHT = 112
-- Below this height the seven days sit in one row and the footer is one line.
const SHORT_WINDOW = 460
const SHORT_CELL_SIZE = Vector2.new(72, 104)
const SHORT_FOOTER_HEIGHT = 60
const SHORT_CLAIM_WIDTH = 200

-- A second cue besides color, for players who can't tell the colors apart.
const STATE_TAGS: { [DayState]: string } = {
	Claimed = "Claimed",
	Ready = "Ready!",
	Next = "Up next",
	Later = "",
}

local function stateColor(state: DayState): Color3
	if state == "Ready" then
		return Theme.Coin
	elseif state == "Claimed" then
		return Theme.Green
	end
	return Theme.PaperShade
end

local function cell(value: () -> Day, order: number, isShort: () -> boolean): Frame
	return create("Frame")({
		Name = "Day",
		LayoutOrder = order,
		BackgroundColor3 = function()
			return stateColor(value().State)
		end,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("UIStroke")({
			Thickness = 3,
			Color = function()
				const current = value()
				if current.IsFinal then
					return Theme.CoinDark
				end
				return if current.State == "Next" then Theme.PinkDark else Theme.PaperShade
			end,
		}),
		create("TextLabel")({
			Name = "DayNumber",
			Size = UDim2.new(1, -16, 0, 22),
			Position = UDim2.fromOffset(8, 6),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = function()
				return if isShort() then 16 else 18
			end,
			TextColor3 = Theme.Ink,
			Text = function()
				return `Day {value().Step}`
			end,
		}),
		create("TextLabel")({
			Name = "Reward",
			Size = UDim2.new(1, -16, 0, 44),
			Position = UDim2.fromOffset(8, 30),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = function()
				return if isShort() then 18 else 22
			end,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			Text = function()
				return value().Reward
			end,
		}),
		create("TextLabel")({
			Name = "Tag",
			Size = UDim2.new(1, -16, 0, 20),
			Position = UDim2.new(0, 8, 1, -8),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = function()
				return if isShort() then 13 else 14
			end,
			TextColor3 = Theme.Ink,
			Text = function()
				return STATE_TAGS[value().State]
			end,
		}),
	})
end

return function(props: Props): Frame
	local function isShort(): boolean
		return props.Viewport().Y < SHORT_WINDOW
	end

	local function footerHeight(): number
		return if isShort() then SHORT_FOOTER_HEIGHT else FOOTER_HEIGHT
	end

	return Panel({
		Title = "Daily Reward",
		PreferredSize = Vector2.new(600, 520),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "DailyReward",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("ScrollingFrame")({
				Name = "Days",
				Size = function()
					return UDim2.new(1, 0, 1, -footerHeight())
				end,
				BackgroundTransparency = 1,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 8,
				ScrollBarImageColor3 = Theme.PinkDark,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,

				create("UIPadding")({
					PaddingTop = UDim.new(0, 6),
					PaddingBottom = UDim.new(0, 6),
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 14),
				}),
				create("UIGridLayout")({
					CellSize = function()
						const size = if isShort() then SHORT_CELL_SIZE else CELL_SIZE
						return UDim2.fromOffset(size.X, size.Y)
					end,
					CellPadding = function()
						return if isShort()
							then UDim2.fromOffset(6, 6)
							else UDim2.fromOffset(10, 10)
					end,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				indexes(props.Days, function(value, key)
					return cell(value, key, isShort)
				end),
			}),
			create("TextLabel")({
				Name = "Reason",
				Size = function()
					return if isShort()
						then UDim2.new(1, -(SHORT_CLAIM_WIDTH + 24), 0, SHORT_FOOTER_HEIGHT - 8)
						else UDim2.new(1, -16, 0, 24)
				end,
				Position = function()
					return if isShort() then UDim2.new(0, 8, 1, -4) else UDim2.new(0.5, 0, 1, -98)
				end,
				AnchorPoint = function()
					return if isShort() then Vector2.new(0, 1) else Vector2.new(0.5, 0)
				end,
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 18,
				TextWrapped = true,
				TextXAlignment = function()
					return if isShort()
						then Enum.TextXAlignment.Left
						else Enum.TextXAlignment.Center
				end,
				TextColor3 = Theme.Ink,
				Text = function()
					return props.Reason() or "Today's reward is ready!"
				end,
			}),
			Button({
				Name = "Claim",
				Text = "Claim",
				Color = Theme.Green,
				Size = function()
					return UDim2.fromOffset(
						if isShort() then SHORT_CLAIM_WIDTH else 220,
						Theme.PrimaryTarget
					)
				end,
				Position = function()
					return if isShort() then UDim2.new(1, -8, 1, -4) else UDim2.new(0.5, 0, 1, -8)
				end,
				AnchorPoint = function()
					return if isShort() then Vector2.new(1, 1) else Vector2.new(0.5, 1)
				end,
				IsDisabled = function()
					return props.Reason() ~= nil
				end,
				OnActivate = function()
					if not props.Reason() then
						props.OnClaim()
					end
				end,
			}),
		}),
	})
end

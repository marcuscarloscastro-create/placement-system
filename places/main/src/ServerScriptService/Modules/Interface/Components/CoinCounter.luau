--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Format = require("../Format")
const Theme = require("../Theme")

const create = Vide.create
const spring = Vide.spring

export type Props = {
	Coins: () -> number,
	IncomePerSecond: () -> number,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	-- Shows each new balance at once instead of rolling up to it.
	ReducedMotion: boolean?,
}

return function(props: Props): Frame
	-- The balance rolls up to each new value, so every payment shows.
	const shownCoins = if props.ReducedMotion then props.Coins else spring(props.Coins, 0.35)

	return create("Frame")({
		Name = "CoinCounter",
		Size = UDim2.fromOffset(250, 56),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Theme.Paper,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = Theme.CoinDark, Thickness = 2.5 }),
		create("Frame")({
			Name = "Coin",
			Size = UDim2.fromOffset(40, 40),
			Position = UDim2.new(0, 8, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Theme.Coin,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("UIStroke")({ Color = Theme.CoinDark, Thickness = 3 }),
			create("TextLabel")({
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				FontFace = Theme.Font,
				TextSize = 24,
				TextColor3 = Theme.CoinDark,
				Text = "C",
			}),
		}),
		create("TextLabel")({
			Name = "Amount",
			Size = UDim2.new(1, -60, 0, 30),
			Position = UDim2.fromOffset(56, 4),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 28,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				return Format.number(math.round(shownCoins()))
			end,
		}),
		create("TextLabel")({
			Name = "Income",
			Size = UDim2.new(1, -60, 0, 18),
			Position = UDim2.fromOffset(56, 33),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 15,
			TextColor3 = Theme.Green,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				return `+{Format.number(props.IncomePerSecond())} a second`
			end,
		}),
	})
end

--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Focus = require("../Focus")
const Format = require("../Format")
const Theme = require("../Theme")

const create = Vide.create
const read = Vide.read

export type Props = {
	Coins: number | () -> number,
	SecondsAway: number | () -> number,
	OnClose: () -> (),
}

return function(props: Props): Frame
	const popup = create("Frame")({
		Name = "OfflinePayPopup",
		ZIndex = 20,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Overlay,
		BackgroundTransparency = 0.5,
		Active = true,

		create("Frame")({
			Name = "Window",
			Size = UDim2.fromOffset(420, 250),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Theme.Paper,

			create("UICorner")({ CornerRadius = UDim.new(0, 20) }),
			create("UIStroke")({ Color = Theme.CoinDark, Thickness = 3 }),
			create("TextLabel")({
				Name = "Title",
				Size = UDim2.new(1, -32, 0, 44),
				Position = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				FontFace = Theme.Font,
				TextSize = 30,
				TextColor3 = Theme.Ink,
				Text = "Welcome back!",
			}),
			create("TextLabel")({
				Name = "Message",
				Size = UDim2.new(1, -40, 0, 70),
				Position = UDim2.fromOffset(20, 64),
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 20,
				TextWrapped = true,
				TextColor3 = Theme.Ink,
				Text = function()
					const coins = Format.number(read(props.Coins))
					const away = Format.duration(read(props.SecondsAway))
					return `Your kittens earned {coins} coins in {away} while you were away.`
				end,
			}),
			Button({
				Name = "Collect",
				Text = "Collect",
				Color = Theme.Green,
				Size = UDim2.fromOffset(200, Theme.PrimaryTarget),
				Position = UDim2.new(0.5, 0, 1, -20),
				AnchorPoint = Vector2.new(0.5, 1),
				OnActivate = props.OnClose,
			}),
		}),
	})
	Focus.onOpen(popup, popup)
	return popup
end

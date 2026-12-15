--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Format = require("../Format")
const ModelViewport = require("./ModelViewport")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create

export type EggCard = {
	Tier: string,
	Name: string,
	Price: number,
	HatchSeconds: number,
	Color: Color3,
	-- The egg as it looks in the world; without one, a flat oval shows.
	Model: Model?,
	-- One line, such as "85% Rare, 15% Epic".
	Odds: string,
}

export type Props = {
	Eggs: { EggCard },
	Coins: () -> number,
	IsBagFull: () -> boolean,
	OnBuy: (tier: string) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const CARD_SIZE = Vector2.new(220, 256)

local function card(props: Props, egg: EggCard, order: number): Frame
	local function disabledReason(): string?
		if props.IsBagFull() then
			return "Egg bag full"
		end
		const missing = egg.Price - props.Coins()
		return if missing > 0 then `Need {Format.number(missing)} more` else nil
	end

	return create("Frame")({
		Name = egg.Tier,
		LayoutOrder = order,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		ModelViewport({
			Model = egg.Model,
			FallbackColor = egg.Color,
			GlowColor = egg.Color,
			Size = UDim2.fromOffset(124, 92),
			Position = UDim2.new(0.5, 0, 0, 4),
			AnchorPoint = Vector2.new(0.5, 0),
		}),
		create("TextLabel")({
			Name = "EggName",
			Size = UDim2.new(1, -12, 0, 26),
			Position = UDim2.new(0.5, 0, 0, 96),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = egg.Name,
		}),
		create("TextLabel")({
			Name = "Details",
			Size = UDim2.new(1, -16, 0, 40),
			Position = UDim2.new(0.5, 0, 0, 122),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 14,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			Text = `Hatches in {Format.duration(egg.HatchSeconds)}\n{egg.Odds}`,
		}),
		Button({
			Name = "Buy",
			Text = Format.number(egg.Price),
			Color = Theme.Green,
			Size = UDim2.new(1, -24, 0, 48),
			Position = UDim2.new(0.5, 0, 1, -32),
			AnchorPoint = Vector2.new(0.5, 1),
			IsDisabled = function()
				return disabledReason() ~= nil
			end,
			OnActivate = function()
				if not disabledReason() then
					props.OnBuy(egg.Tier)
				end
			end,
		}),
		create("TextLabel")({
			Name = "Reason",
			Size = UDim2.new(1, -12, 0, 18),
			Position = UDim2.new(0.5, 0, 1, -8),
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 13,
			TextColor3 = Theme.PinkDark,
			Text = function()
				return disabledReason() or ""
			end,
		}),
	})
end

return function(props: Props): Frame
	const cards = {}
	for order, egg in props.Eggs do
		table.insert(cards, card(props, egg, order))
	end

	return Panel({
		Title = "Egg Shop",
		PreferredSize = Vector2.new(740, 600),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("ScrollingFrame")({
			Name = "Eggs",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarThickness = 8,
			ScrollBarImageColor3 = Theme.PinkDark,
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,

			create("UIPadding")({
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
			}),
			create("UIGridLayout")({
				CellSize = UDim2.fromOffset(CARD_SIZE.X, CARD_SIZE.Y),
				CellPadding = UDim2.fromOffset(12, 12),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			cards,
		}),
	})
end

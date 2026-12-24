--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Format = require("../Format")
const ModelViewport = require("./ModelViewport")
const Panel = require("./Panel")
const TextOutline = require("./TextOutline")
const Theme = require("../Theme")

const create = Vide.create
const indexes = Vide.indexes

export type UpgradeRow = {
	Id: string,
	Name: string,
	Description: string,
	Level: number,
	MaxLevel: number,
	-- Coins for the next level, or nil at the top level.
	Cost: number?,
	-- What the next level changes, such as "6.3 to 7.9 coins/s"; nil at the top.
	Change: string?,
}

export type RobuxRow = {
	Id: string,
	Name: string,
	Description: string,
	Price: number,
	-- Why it can't be bought right now, such as "Owned"; nil when it can.
	Reason: string?,
	-- Shown as the picture; without one, a flat tile shows.
	Model: Model?,
	-- A small tag on the picture, such as "+6".
	Badge: string?,
}

export type Props = {
	Rows: () -> { UpgradeRow },
	Coins: () -> number,
	OnBuy: (upgradeId: string) -> (),
	RobuxRows: () -> { RobuxRow },
	OnBuyRobux: (productId: string) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const ROW_HEIGHT = 104
const PICTURE_SIZE = 76
-- Left edge of a Robux row's text, past its picture.
const PICTURE_TEXT_X = 100
-- Robux rows sort after every coin upgrade.
const ROBUX_ORDER = 100

local function row(props: Props, value: () -> UpgradeRow, order: number): Frame
	local function disabledReason(): string?
		const current = value()
		if not current.Cost then
			return "Top level"
		end
		const missing = current.Cost - props.Coins()
		return if missing > 0 then `Need {Format.number(missing)} more` else nil
	end

	return create("Frame")({
		Name = "Row",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("TextLabel")({
			Name = "UpgradeName",
			Size = UDim2.new(1, -200, 0, 28),
			Position = UDim2.fromOffset(16, 6),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 24,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				const current = value()
				return `{current.Name}  Lv {current.Level}/{current.MaxLevel}`
			end,
		}),
		create("TextLabel")({
			Name = "Description",
			Size = UDim2.new(1, -200, 0, 40),
			Position = UDim2.fromOffset(16, 34),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = function()
				return value().Description
			end,
		}),
		create("TextLabel")({
			Name = "Change",
			Size = UDim2.new(1, -200, 0, 22),
			Position = UDim2.fromOffset(16, 76),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 17,
			TextColor3 = Theme.GreenText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				const change = value().Change
				return if change then `Next: {change}` else ""
			end,
		}),
		Button({
			Name = "Buy",
			Text = function()
				const cost = value().Cost
				return if cost then Format.number(cost) else "MAX"
			end,
			Color = Theme.Green,
			Size = UDim2.fromOffset(160, Theme.PrimaryTarget),
			Position = UDim2.new(1, -12, 0, 8),
			AnchorPoint = Vector2.new(1, 0),
			IsDisabled = function()
				return disabledReason() ~= nil
			end,
			OnActivate = function()
				if not disabledReason() then
					props.OnBuy(value().Id)
				end
			end,
		}),
		create("TextLabel")({
			Name = "Reason",
			Size = UDim2.fromOffset(170, 20),
			Position = UDim2.new(1, -12, 1, -8),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			Text = function()
				return disabledReason() or ""
			end,
		}),
	})
end

-- The product's picture on a Robux row, with its tag.
local function picture(value: () -> RobuxRow): Frame
	const product = value()
	return create("Frame")({
		Name = "Picture",
		Size = UDim2.fromOffset(PICTURE_SIZE, PICTURE_SIZE),
		Position = UDim2.fromOffset(12, (ROW_HEIGHT - PICTURE_SIZE) / 2),
		BackgroundColor3 = Color3.fromRGB(226, 238, 252),

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		ModelViewport({
			Model = product.Model,
			FallbackColor = Theme.Robux,
			GlowColor = Theme.Robux,
			Size = UDim2.fromScale(1, 1),
		}),
		product.Badge and create("TextLabel")({
			Name = "Badge",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 24),
			Position = UDim2.new(1, -2, 1, -2),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundColor3 = Theme.Robux,
			FontFace = Theme.Font,
			TextSize = 16,
			TextColor3 = Color3.new(1, 1, 1),
			Text = product.Badge,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			TextOutline(),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
			}),
		}),
	})
end

local function robuxRow(props: Props, value: () -> RobuxRow, order: number): Frame
	return create("Frame")({
		Name = "RobuxRow",
		LayoutOrder = ROBUX_ORDER + order,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("UIStroke")({ Color = Theme.Robux, Thickness = 2 }),
		create("TextLabel")({
			Name = "ProductName",
			Size = UDim2.new(1, -(PICTURE_TEXT_X + 184), 0, 30),
			Position = UDim2.fromOffset(PICTURE_TEXT_X, 8),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 24,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return value().Name
			end,
		}),
		create("TextLabel")({
			Name = "Description",
			Size = UDim2.new(1, -(PICTURE_TEXT_X + 184), 0, 58),
			Position = UDim2.fromOffset(PICTURE_TEXT_X, 40),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = function()
				return value().Description
			end,
		}),
		picture(value),
		Button({
			Name = "BuyRobux",
			Text = function()
				return Format.robux(value().Price)
			end,
			Color = Theme.Robux,
			Size = UDim2.fromOffset(160, Theme.PrimaryTarget),
			Position = UDim2.new(1, -12, 0, 8),
			AnchorPoint = Vector2.new(1, 0),
			IsDisabled = function()
				return value().Reason ~= nil
			end,
			OnActivate = function()
				if not value().Reason then
					props.OnBuyRobux(value().Id)
				end
			end,
		}),
		create("TextLabel")({
			Name = "Reason",
			Size = UDim2.fromOffset(170, 20),
			Position = UDim2.new(1, -12, 1, -8),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			Text = function()
				return value().Reason or ""
			end,
		}),
	})
end

return function(props: Props): Frame
	return Panel({
		Title = "Cafe Upgrades",
		PreferredSize = Vector2.new(640, 560),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("ScrollingFrame")({
			Name = "Upgrades",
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
				PaddingRight = UDim.new(0, 12),
			}),
			create("UIListLayout")({
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			indexes(props.Rows, function(value, key)
				return row(props, value, key)
			end),
			indexes(props.RobuxRows, function(value, key)
				return robuxRow(props, value, key)
			end),
		}),
	})
end

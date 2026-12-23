--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Format = require("../Format")
const Panel = require("./Panel")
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
}

export type RobuxRow = {
	Id: string,
	Name: string,
	Description: string,
	Price: number,
	-- Why it can't be bought right now, such as "Owned"; nil when it can.
	Reason: string?,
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

const ROW_HEIGHT = 92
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
			Size = UDim2.new(1, -200, 0, 30),
			Position = UDim2.fromOffset(16, 8),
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
			Position = UDim2.fromOffset(16, 42),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 15,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = function()
				return value().Description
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
			Size = UDim2.fromOffset(170, 18),
			Position = UDim2.new(1, -12, 1, -8),
			AnchorPoint = Vector2.new(1, 1),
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
			Size = UDim2.new(1, -200, 0, 30),
			Position = UDim2.fromOffset(16, 8),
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
			Size = UDim2.new(1, -200, 0, 40),
			Position = UDim2.fromOffset(16, 42),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 15,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = function()
				return value().Description
			end,
		}),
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
			Size = UDim2.fromOffset(170, 18),
			Position = UDim2.new(1, -12, 1, -8),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 13,
			TextColor3 = Theme.PinkDark,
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

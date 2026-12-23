--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)

const Button = require("./Button")
const Format = require("../Format")
const FurEditor = require("./FurEditor")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes
const source = Vide.source

export type Kind = "Kitten" | "Cafe"

type Tab = "Kitten" | "Cafe" | "Fur"

export type FurKitten = {
	Id: string,
	Name: string,
}

export type Row = {
	Id: string,
	Name: string,
	Kind: Kind,
	Slot: string,
	Swatch: Color3,
	-- Locked: not bought yet. Owned: bought, not on. Worn: on the kitten or cafe.
	State: "Locked" | "Owned" | "Worn",
	CoinPrice: number?,
	Robux: number?,
	-- Why a Robux item can't be bought right now, such as "Coming soon".
	RobuxReason: string?,
}

export type Props = {
	Rows: () -> { Row },
	Coins: () -> number,
	-- The kitten being dressed, or nil when none is picked in the Bag.
	KittenName: () -> string?,
	OnBuy: (itemId: string) -> (),
	OnBuyRobux: (itemId: string) -> (),
	OnWear: (itemId: string) -> (),
	OnTakeOff: (itemId: string) -> (),
	-- The picked kitten when it is Ultra Legendary and so has its own fur
	-- colors, else nil.
	FurKitten: () -> FurKitten?,
	-- The fur style a kitten has now; read when the editor opens.
	FurStyleOf: (kittenId: string) -> FurStyle.FurStyle,
	OnApplyFur: (kittenId: string, colors: { string }, speed: FurStyle.Speed) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const ROW_HEIGHT = 76
const TAB_HEIGHT = 48
const NOTE_HEIGHT = 24

local function actionReason(props: Props, row: Row): string?
	if row.State == "Locked" then
		if row.CoinPrice then
			const missing = row.CoinPrice - props.Coins()
			return if missing > 0 then `Need {Format.number(missing)} more` else nil
		end
		return row.RobuxReason
	end
	if row.Kind == "Kitten" and not props.KittenName() then
		return "Pick a kitten in your Bag"
	end
	return nil
end

local function actionText(row: Row): string
	if row.State == "Locked" then
		return if row.CoinPrice then Format.number(row.CoinPrice) else Format.robux(row.Robux or 0)
	end
	return if row.State == "Worn" then "Take off" else "Wear"
end

local function actionColor(row: Row): Color3
	if row.State == "Locked" then
		return if row.CoinPrice then Theme.Green else Theme.Robux
	end
	return if row.State == "Worn" then Theme.PinkDark else Theme.Pink
end

local function row(props: Props, value: () -> Row, order: number): Frame
	return create("Frame")({
		Name = "Row",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("Frame")({
			Name = "Swatch",
			Size = UDim2.fromOffset(44, 44),
			Position = UDim2.new(0, 14, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = function()
				return value().Swatch
			end,

			create("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			create("UIStroke")({ Color = Theme.Ink, Transparency = 0.7, Thickness = 2 }),
		}),
		create("TextLabel")({
			Name = "ItemName",
			Size = UDim2.new(1, -240, 0, 28),
			Position = UDim2.fromOffset(72, 12),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return value().Name
			end,
		}),
		create("TextLabel")({
			Name = "Slot",
			Size = UDim2.new(1, -240, 0, 20),
			Position = UDim2.fromOffset(72, 40),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 14,
			TextColor3 = Theme.PinkDark,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				const current = value()
				return if current.State == "Worn" then `{current.Slot} · On` else current.Slot
			end,
		}),
		Button({
			Name = "Action",
			Text = function()
				return actionText(value())
			end,
			Color = function()
				return actionColor(value())
			end,
			Size = UDim2.fromOffset(140, Theme.PrimaryTarget - 8),
			Position = UDim2.new(1, -12, 0, 8),
			AnchorPoint = Vector2.new(1, 0),
			IsDisabled = function()
				return actionReason(props, value()) ~= nil
			end,
			OnActivate = function()
				const current = value()
				if actionReason(props, current) then
					return
				end
				if current.State == "Locked" then
					if current.CoinPrice then
						props.OnBuy(current.Id)
					else
						props.OnBuyRobux(current.Id)
					end
				elseif current.State == "Worn" then
					props.OnTakeOff(current.Id)
				else
					props.OnWear(current.Id)
				end
			end,
		}),
		create("TextLabel")({
			Name = "Reason",
			Size = UDim2.fromOffset(150, 16),
			Position = UDim2.new(1, -12, 1, -6),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 12,
			TextColor3 = Theme.PinkDark,
			Text = function()
				return actionReason(props, value()) or ""
			end,
		}),
	})
end

local function tab(text: string, isSelected: () -> boolean, onActivate: () -> ()): TextButton
	return Button({
		Name = text,
		Text = text,
		Size = UDim2.new(1 / 3, -7, 0, TAB_HEIGHT),
		Color = function()
			return if isSelected() then Theme.Pink else Theme.Disabled
		end,
		OnActivate = onActivate,
	})
end

return function(props: Props): Frame
	const currentTab = source("Kitten" :: Tab)

	const visibleRows = derive(function()
		const wanted = currentTab()
		const rows = {}
		for _, item in props.Rows() do
			if item.Kind == wanted then
				table.insert(rows, item)
			end
		end
		return rows
	end)

	-- Keyed by kitten, so picking another kitten starts a fresh editor.
	const furEditors = derive(function(): { [string]: string }
		const kitten = props.FurKitten()
		return if currentTab() == "Fur" and kitten then { [kitten.Id] = kitten.Name } else {}
	end)

	return Panel({
		Title = "Wardrobe",
		PreferredSize = Vector2.new(640, 640),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Wardrobe",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			create("Frame")({
				Name = "Tabs",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, TAB_HEIGHT),
				BackgroundTransparency = 1,

				create("UIListLayout")({
					Padding = UDim.new(0, 10),
					FillDirection = Enum.FillDirection.Horizontal,
				}),
				tab("Kitten", function()
					return currentTab() == "Kitten"
				end, function()
					currentTab("Kitten")
				end),
				tab("Cafe", function()
					return currentTab() == "Cafe"
				end, function()
					currentTab("Cafe")
				end),
				tab("Fur", function()
					return currentTab() == "Fur"
				end, function()
					currentTab("Fur")
				end),
			}),
			create("TextLabel")({
				Name = "Note",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, NOTE_HEIGHT),
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 16,
				TextColor3 = Theme.Ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = function()
					if currentTab() == "Cafe" then
						return "Changes how your cafe looks."
					elseif currentTab() == "Fur" then
						const kitten = props.FurKitten()
						return if kitten
							then `Fur colors: {kitten.Name}`
							else "Pick an Ultra Legendary kitten in your Bag."
					end
					const name = props.KittenName()
					return if name
						then `Dressing: {name}`
						else "Pick a kitten in your Bag to dress it."
				end,
			}),
			create("ScrollingFrame")({
				Name = "Items",
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 1, -(TAB_HEIGHT + NOTE_HEIGHT + 16)),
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
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				indexes(visibleRows, function(value, key)
					return row(props, value, key)
				end),
				indexes(furEditors, function(name, kittenId)
					return FurEditor({
						KittenName = name(),
						Initial = props.FurStyleOf(kittenId),
						OnApply = function(colors, speed)
							props.OnApplyFur(kittenId, colors, speed)
						end,
					})
				end),
			}),
		}),
	})
end

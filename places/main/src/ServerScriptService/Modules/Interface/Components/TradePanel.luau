--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const ItemTile = require("./ItemTile")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create
const show = Vide.show
const values = Vide.values

export type Props = {
	PartnerName: () -> string,
	-- What each side offers, at most eight items.
	Mine: () -> { ItemTile.TileItem },
	Theirs: () -> { ItemTile.TileItem },
	-- The player's items that can still be offered.
	Bag: () -> { ItemTile.TileItem },
	MineAccepted: () -> boolean,
	TheirsAccepted: () -> boolean,
	-- What the trade is waiting for, or the countdown.
	Status: () -> string,
	-- Taps on an item in the bag, and on one already offered.
	OnOffer: (itemId: string) -> (),
	OnTakeBack: (itemId: string) -> (),
	OnToggleAccept: () -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const TILE_SIZE = 72
const OFFER_HEIGHT = 196
const FOOTER_HEIGHT = 60

-- A grid of tiles; tapping one runs `onTap` with its id, when there is one.
local function tileGrid(items: () -> { ItemTile.TileItem }, onTap: ((itemId: string) -> ())?): Frame
	return create("Frame")({
		Name = "Grid",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		create("UIGridLayout")({
			CellSize = UDim2.fromOffset(TILE_SIZE, TILE_SIZE),
			CellPadding = UDim2.fromOffset(8, 8),
		}),
		values(items, function(item, index)
			return ItemTile({
				Item = function()
					return item
				end,
				IsSelected = function()
					return false
				end,
				OnActivate = function()
					if onTap then
						onTap(item.Id)
					end
				end,
				LayoutOrder = index,
			})
		end),
	})
end

-- One side of the trade: whose it is, whether they said yes, and their items.
local function offerBox(
	title: () -> string,
	isAccepted: () -> boolean,
	items: () -> { ItemTile.TileItem },
	onTap: ((itemId: string) -> ())?,
	isRight: boolean
)
	return create("Frame")({
		Name = "Offer",
		Size = UDim2.new(0.5, -6, 0, OFFER_HEIGHT),
		Position = UDim2.fromScale(if isRight then 1 else 0, 0),
		AnchorPoint = Vector2.new(if isRight then 1 else 0, 0),
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		create("UIStroke")({
			Thickness = 3,
			Color = function()
				return if isAccepted() then Theme.Green else Theme.PinkDark
			end,
		}),
		create("TextLabel")({
			Name = "Title",
			Size = UDim2.new(1, -16, 0, 26),
			Position = UDim2.fromOffset(10, 6),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 20,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				return if isAccepted() then `{title()}  (Accepted)` else title()
			end,
		}),
		create("Frame")({
			Name = "Items",
			Size = UDim2.new(1, -20, 1, -44),
			Position = UDim2.fromOffset(10, 36),
			BackgroundTransparency = 1,

			tileGrid(items, onTap),
		}),
	})
end

return function(props: Props): Frame
	return Panel({
		Title = "Trade",
		PreferredSize = Vector2.new(760, 580),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Trade",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			offerBox(function()
				return "You offer"
			end, props.MineAccepted, props.Mine, props.OnTakeBack, false),
			offerBox(function()
				return `{props.PartnerName()} offers`
			end, props.TheirsAccepted, props.Theirs, nil, true),
			create("TextLabel")({
				Name = "Status",
				Size = UDim2.new(1, 0, 0, 30),
				Position = UDim2.fromOffset(0, OFFER_HEIGHT + 6),
				BackgroundTransparency = 1,
				FontFace = Theme.Font,
				TextSize = 22,
				TextColor3 = Theme.Ink,
				Text = props.Status,
			}),
			create("TextLabel")({
				Name = "BagTitle",
				Size = UDim2.new(1, 0, 0, 22),
				Position = UDim2.fromOffset(4, OFFER_HEIGHT + 40),
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 16,
				TextColor3 = Theme.Ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = "Your bag. Tap to offer. Working and following kittens stay home.",
			}),
			create("ScrollingFrame")({
				Name = "Bag",
				Size = UDim2.new(1, 0, 1, -(OFFER_HEIGHT + 66 + FOOTER_HEIGHT)),
				Position = UDim2.fromOffset(0, OFFER_HEIGHT + 64),
				BackgroundTransparency = 1,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 8,
				ScrollBarImageColor3 = Theme.PinkDark,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,

				create("UIPadding")({
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 12),
				}),
				create("UIGridLayout")({
					CellSize = UDim2.fromOffset(TILE_SIZE, TILE_SIZE),
					CellPadding = UDim2.fromOffset(8, 8),
				}),
				values(props.Bag, function(item, index)
					return ItemTile({
						Item = function()
							return item
						end,
						IsSelected = function()
							return false
						end,
						OnActivate = function()
							props.OnOffer(item.Id)
						end,
						LayoutOrder = index,
					})
				end),
			}),
			show(function()
				return #props.Bag() == 0
			end, function()
				return create("TextLabel")({
					Name = "Empty",
					Size = UDim2.new(1, 0, 0, 30),
					Position = UDim2.fromOffset(0, OFFER_HEIGHT + 90),
					BackgroundTransparency = 1,
					FontFace = Theme.BodyFont,
					TextSize = 18,
					TextColor3 = Theme.Ink,
					Text = "Nothing left to offer.",
				})
			end),
			Button({
				Name = "Accept",
				Text = function()
					return if props.MineAccepted() then "Undo accept" else "Accept"
				end,
				Color = function()
					return if props.MineAccepted() then Theme.CoinDark else Theme.Green
				end,
				Size = UDim2.fromOffset(240, Theme.PrimaryTarget),
				Position = UDim2.new(0.5, 0, 1, -4),
				AnchorPoint = Vector2.new(0.5, 1),
				OnActivate = props.OnToggleAccept,
			}),
		}),
	})
end

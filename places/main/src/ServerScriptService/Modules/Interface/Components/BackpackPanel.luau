--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ItemTile = require("./ItemTile")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create
const show = Vide.show
const values = Vide.values

export type Props = {
	Items: () -> { ItemTile.TileItem },
	SelectedId: () -> string?,
	OnSelect: (itemId: string) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const TILE_SIZE = 84

return function(props: Props): Frame
	return Panel({
		Title = "Backpack",
		PreferredSize = Vector2.new(640, 520),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Content",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			show(function()
				return #props.Items() == 0
			end, function()
				return create("TextLabel")({
					Name = "Empty",
					Size = UDim2.new(1, -40, 0, 60),
					Position = UDim2.fromScale(0.5, 0.4),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Theme.Font,
					TextSize = 22,
					TextWrapped = true,
					TextColor3 = Theme.Ink,
					Text = "No eggs or kittens yet. Buy an egg at the Egg Shop!",
				})
			end),
			create("ScrollingFrame")({
				Name = "Items",
				Size = UDim2.fromScale(1, 1),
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
					PaddingRight = UDim.new(0, 6),
				}),
				create("UIGridLayout")({
					CellSize = UDim2.fromOffset(TILE_SIZE, TILE_SIZE),
					CellPadding = UDim2.fromOffset(8, 8),
				}),
				values(props.Items, function(item, index)
					return ItemTile({
						Item = function()
							return item
						end,
						IsSelected = function()
							return props.SelectedId() == item.Id
						end,
						OnActivate = function()
							props.OnSelect(item.Id)
						end,
						LayoutOrder = index,
					})
				end),
			}),
		}),
	})
end

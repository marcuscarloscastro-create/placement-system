--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const BackpackSections = require("@game/ServerScriptService/Modules/Interface/BackpackSections")
const Button = require("./Button")
const ItemTile = require("./ItemTile")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes
const show = Vide.show

export type PinState = "NoneSelected" | "Free" | "Pinned" | "Full"

export type Props = {
	Sections: () -> { BackpackSections.Section },
	SelectedId: () -> string?,
	OnSelect: (itemId: string) -> (),
	-- The hotbar slot number of each pinned item, by id.
	PinnedSlots: () -> { [string]: number },
	-- The name of the selected item, or nil when nothing is selected.
	SelectedName: () -> string?,
	PinState: () -> PinState,
	OnTogglePin: () -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const TILE_SIZE = 84
const FOOTER_HEIGHT = 64
const HEADER_HEIGHT = 30
-- A viewport shorter than this gets smaller tiles and a slimmer footer, so a
-- phone held sideways shows more of the list.
const SHORT_VIEWPORT = 500
const SHORT_TILE_SIZE = 72
const SHORT_FOOTER_HEIGHT = 52
const SHORT_HEADER_HEIGHT = 26

local function sectionHeader(section: () -> BackpackSections.Section, isShort: () -> boolean): Frame
	return create("Frame")({
		Name = "Header",
		Size = function()
			return UDim2.new(1, 0, 0, if isShort() then SHORT_HEADER_HEIGHT else HEADER_HEIGHT)
		end,
		BackgroundColor3 = function()
			return section().Color
		end,
		BackgroundTransparency = 0.35,

		create("UICorner")({ CornerRadius = UDim.new(0, 10) }),
		create("TextLabel")({
			Name = "Title",
			Size = UDim2.new(1, -20, 1, 0),
			Position = UDim2.fromOffset(10, 0),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = function()
				return if isShort() then 18 else 20
			end,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				const current = section()
				return `{current.Title}  ({#current.Items})`
			end,
		}),
	})
end

local function section(
	props: Props,
	isShort: () -> boolean,
	value: () -> BackpackSections.Section,
	order: number
): Frame
	return create("Frame")({
		Name = "Section",
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,

		create("UIListLayout")({
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		sectionHeader(value, isShort),
		create("Frame")({
			Name = "Tiles",
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,

			create("UIGridLayout")({
				CellSize = function()
					const size = if isShort() then SHORT_TILE_SIZE else TILE_SIZE
					return UDim2.fromOffset(size, size)
				end,
				CellPadding = function()
					const gap = if isShort() then 6 else 8
					return UDim2.fromOffset(gap, gap)
				end,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			indexes(function()
				return value().Items
			end, function(item, index)
				return ItemTile({
					Item = item,
					IsSelected = function()
						return props.SelectedId() == item().Id
					end,
					OnActivate = function()
						props.OnSelect(item().Id)
					end,
					-- A pinned item shows its hotbar slot number.
					KeyHint = function()
						const slot = props.PinnedSlots()[item().Id]
						return if slot then tostring(slot) else nil
					end,
					LayoutOrder = index,
					Compact = isShort,
				})
			end),
		}),
	})
end

local function footerText(props: Props): string
	const state = props.PinState()
	const name = props.SelectedName()
	if state == "NoneSelected" or not name then
		return "Pick an egg or kitten to pin it to your hotbar."
	elseif state == "Pinned" then
		return `{name} is on your hotbar.`
	elseif state == "Full" then
		return "Your hotbar is full. Unpin something first."
	end
	return name
end

return function(props: Props): Frame
	const isShort = derive(function(): boolean
		return props.Viewport().Y < SHORT_VIEWPORT
	end)
	const footerHeight = derive(function(): number
		return if isShort() then SHORT_FOOTER_HEIGHT else FOOTER_HEIGHT
	end)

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
				return #props.Sections() == 0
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
				Size = function()
					return UDim2.new(1, 0, 1, -footerHeight() - 8)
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
					PaddingRight = UDim.new(0, 6),
				}),
				create("UIListLayout")({
					Padding = UDim.new(0, 12),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				indexes(props.Sections, function(value, index)
					return section(props, isShort, value, index)
				end),
			}),
			create("Frame")({
				Name = "Footer",
				Size = function()
					return UDim2.new(1, 0, 0, footerHeight())
				end,
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Theme.PaperShade,

				create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
				create("UIPadding")({
					PaddingLeft = UDim.new(0, 14),
					PaddingRight = UDim.new(0, 8),
				}),
				create("TextLabel")({
					Name = "Status",
					Size = UDim2.new(1, -176, 1, 0),
					BackgroundTransparency = 1,
					FontFace = Theme.BodyFont,
					TextSize = 16,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = function()
						return if props.PinState() == "Full" then Theme.PinkText else Theme.Ink
					end,
					Text = function()
						return footerText(props)
					end,
				}),
				Button({
					Name = "Pin",
					Text = function()
						return if props.PinState() == "Pinned" then "Unpin" else "Pin to hotbar"
					end,
					Color = function()
						return if props.PinState() == "Pinned" then Theme.PinkDark else Theme.Green
					end,
					Size = UDim2.fromOffset(160, 48),
					Position = UDim2.fromScale(1, 0.5),
					AnchorPoint = Vector2.new(1, 0.5),
					TextSize = 18,
					IsDisabled = function()
						const state = props.PinState()
						return state == "NoneSelected" or state == "Full"
					end,
					OnActivate = function()
						const state = props.PinState()
						if state == "Free" or state == "Pinned" then
							props.OnTogglePin()
						end
					end,
				}),
			}),
		}),
	})
end

--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ItemTile = require("./ItemTile")
const Theme = require("../Theme")

const create = Vide.create

const SLOT_COUNT = 9
const GAP = 4

export type Props = {
	-- The first nine fill the slots, in order.
	Items: () -> { ItemTile.TileItem },
	SelectedId: () -> string?,
	OnSelect: (itemId: string) -> (),
	ShowKeys: () -> boolean,
	SlotSize: () -> number,
	Position: (UDim2 | () -> UDim2)?,
	AnchorPoint: Vector2?,
}

local Module = {}

Module.SLOT_COUNT = SLOT_COUNT

function Module.component(props: Props): Frame
	const slots = {}
	for index = 1, SLOT_COUNT do
		local function item(): ItemTile.TileItem?
			return props.Items()[index]
		end
		table.insert(
			slots,
			ItemTile({
				Item = item,
				IsSelected = function()
					const current = item()
					return current ~= nil and current.Id == props.SelectedId()
				end,
				OnActivate = function()
					const current = item()
					if current then
						props.OnSelect(current.Id)
					end
				end,
				KeyHint = function()
					return if props.ShowKeys() then tostring(index) else nil
				end,
				LayoutOrder = index,
			})
		)
	end

	return create("Frame")({
		Name = "Hotbar",
		Size = function()
			const slot = props.SlotSize()
			return UDim2.fromOffset(SLOT_COUNT * slot + (SLOT_COUNT - 1) * GAP + 12, slot + 12)
		end,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Theme.SlotDark,
		BackgroundTransparency = 0.35,

		create("UICorner")({ CornerRadius = UDim.new(0, 6) }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
		create("UIGridLayout")({
			CellSize = function()
				const slot = props.SlotSize()
				return UDim2.fromOffset(slot, slot)
			end,
			CellPadding = UDim2.fromOffset(GAP, 0),
			FillDirection = Enum.FillDirection.Horizontal,
		}),
		slots,
	})
end

return Module

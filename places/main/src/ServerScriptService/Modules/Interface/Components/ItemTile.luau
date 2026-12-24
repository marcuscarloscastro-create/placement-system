--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const ModelViewport = require("./ModelViewport")
const Theme = require("../Theme")

const create = Vide.create
const show = Vide.show
const values = Vide.values

export type TileItem = {
	Id: string,
	Kind: "Egg" | "Kitten",
	Name: string,
	Color: Color3,
	-- Shown in place of the drawn icon.
	Model: Model?,
	-- A short state word under the name, such as "Working".
	Badge: string?,
	-- A kitten's rarity, which sorts it into a section of the backpack.
	Rarity: KittenTypes.Rarity?,
}

export type Props = {
	Item: () -> TileItem?,
	IsSelected: () -> boolean,
	OnActivate: () -> (),
	-- Shown in the corner on keyboard layouts, such as "1".
	KeyHint: (() -> string?)?,
	LayoutOrder: (number | () -> number)?,
	-- Gives the name more of a small tile's height, so it stays readable.
	Compact: (boolean | () -> boolean)?,
}

-- A name with a space wraps to two lines and shrinks to fit the tile; a single
-- word stays on one line, since wrapping would break it mid-word. The smallest
-- size is for a phone's 43-unit hotbar slot, which holds "Uncommon" at 8 or 9.
-- The full name is on the action bar once the tile is selected.
const NAME_MIN_TEXT_SIZE = 8
const NAME_MAX_TEXT_SIZE = 18

local function kittenIcon(color: () -> Color3): Frame
	local function ear(x: number, rotation: number): Frame
		return create("Frame")({
			Size = UDim2.fromScale(0.3, 0.3),
			Position = UDim2.fromScale(x, 0.12),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = rotation,
			BackgroundColor3 = color,
			ZIndex = 1,
		})
	end
	return create("Frame")({
		Name = "KittenIcon",
		Size = UDim2.fromScale(0.44, 0.44),
		Position = UDim2.fromScale(0.5, 0.29),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,

		ear(0.22, 45),
		ear(0.78, 45),
		create("Frame")({
			Name = "Head",
			Size = UDim2.fromScale(0.9, 0.8),
			Position = UDim2.fromScale(0.5, 0.58),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			ZIndex = 2,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("UIStroke")({ Color = Color3.new(1, 1, 1), Thickness = 1.5 }),
		}),
	})
end

local function eggIcon(color: () -> Color3): Frame
	return create("Frame")({
		Name = "EggIcon",
		Size = UDim2.fromScale(0.34, 0.44),
		Position = UDim2.fromScale(0.5, 0.29),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = Color3.new(1, 1, 1), Thickness = 1.5 }),
		create("UIGradient")({
			Rotation = 90,
			Transparency = NumberSequence.new(0, 0.25),
		}),
	})
end

return function(props: Props): TextButton
	local function itemColor(): Color3
		const item = props.Item()
		return if item then item.Color else Theme.SlotFill
	end
	-- A kind's drawn icon stands in only while the item has no model.
	local function needsIcon(kind: string): () -> boolean
		return function()
			const item = props.Item()
			return item ~= nil and item.Kind == kind and item.Model == nil
		end
	end
	local function nameText(): string
		const item = props.Item()
		if not item then
			return ""
		end
		return if item.Badge then item.Badge else item.Name
	end
	local function wrapsName(): boolean
		return string.find(nameText(), " ", 1, true) ~= nil
	end
	local function models(): { Model }
		const item = props.Item()
		return if item and item.Model then { item.Model } else {}
	end

	return create("TextButton")({
		Name = "ItemTile",
		Size = UDim2.fromScale(1, 1),
		LayoutOrder = props.LayoutOrder,
		BackgroundColor3 = Theme.SlotFill,
		Text = "",
		Selectable = true,

		Activated = function()
			props.OnActivate()
		end,

		create("UIAspectRatioConstraint")({}),
		-- The bevel: a light top-left edge and a dark bottom-right edge.
		create("Frame")({
			Name = "BevelLight",
			Size = UDim2.new(1, 0, 0, 3),
			BackgroundColor3 = Theme.SlotLight,
		}),
		create("Frame")({
			Name = "BevelDark",
			Size = UDim2.new(1, 0, 0, 3),
			Position = UDim2.fromScale(0, 1),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Theme.SlotDark,
		}),
		create("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = function()
				return if props.IsSelected() then Theme.SlotSelected else Theme.SlotDark
			end,
			Thickness = function()
				return if props.IsSelected() then 4 else 2
			end,
		}),

		show(needsIcon("Kitten"), function()
			return kittenIcon(itemColor)
		end),
		show(needsIcon("Egg"), function()
			return eggIcon(itemColor)
		end),
		-- Keyed by model, so a data change rebuilds the viewport only when the
		-- tile's model changes.
		values(models, function(model)
			return ModelViewport({
				Model = model,
				FallbackColor = itemColor(),
				GlowColor = itemColor(),
				Size = UDim2.fromScale(0.92, 0.52),
				Position = UDim2.fromScale(0.5, 0.29),
				AnchorPoint = Vector2.new(0.5, 0.5),
			})
		end),

		create("TextLabel")({
			Name = "ItemName",
			ZIndex = 3,
			-- Room for two lines only when the name has a space to break at: a
			-- single word in a one-line label shrinks instead of breaking mid-word.
			Size = function()
				const compact = Vide.read(props.Compact) == true
				if wrapsName() then
					return UDim2.new(1, -2, if compact then 0.5 else 0.48, 0)
				end
				return UDim2.new(1, -2, if compact then 0.28 else 0.26, 0)
			end,
			Position = UDim2.new(0.5, 0, 1, -3),
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextScaled = true,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			-- A one-line name sits at the bottom, where it was.
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.3,
			Text = nameText,

			create("UITextSizeConstraint")({
				MinTextSize = NAME_MIN_TEXT_SIZE,
				MaxTextSize = NAME_MAX_TEXT_SIZE,
			}),
		}),
		create("TextLabel")({
			Name = "KeyHint",
			ZIndex = 3,
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.fromOffset(4, 4),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 16,
			TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.3,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = function()
				return if props.KeyHint then props.KeyHint() or "" else ""
			end,
		}),
	})
end

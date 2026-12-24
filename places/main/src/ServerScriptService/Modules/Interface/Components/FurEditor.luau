--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)

const Button = require("./Button")
const Theme = require("../Theme")

const create = Vide.create
const indexes = Vide.indexes
const source = Vide.source

export type Props = {
	KittenName: string,
	-- The style to start from; the editor keeps its own draft after that.
	Initial: FurStyle.FurStyle,
	-- Called with six-digit hex colors, without a "#", and the flow speed.
	OnApply: (colors: { string }, speed: FurStyle.Speed) -> (),
	LayoutOrder: number?,
}

const SLOT_SIZE = 44
const SWATCH_SIZE = 40
const GAP = 8
const SAVED_SECONDS = 1.5

-- Placed on the editor's list, in order.
const ORDER_PRESETS_LABEL = 1
const ORDER_PRESETS = 2
const ORDER_SLOTS_LABEL = 3
const ORDER_SLOTS = 4
const ORDER_SWATCHES = 5
const ORDER_SPEED_LABEL = 6
const ORDER_SPEED = 7
const ORDER_PREVIEW = 8
const ORDER_APPLY = 9

local function label(text: string, order: number): TextLabel
	return create("TextLabel")({
		Name = "Label",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		FontFace = Theme.BodyFont,
		TextSize = 16,
		TextColor3 = Theme.Ink,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	})
end

local function row(order: number, height: number, children: { any }): Frame
	return create("Frame")({
		Name = "Row",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,

		create("UIListLayout")({
			Padding = UDim.new(0, GAP),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		children,
	})
end

-- The colors as a loop: the first color comes back at the end so the bar wraps.
local function loopGradient(colors: { Color3 }): ColorSequence
	const keypoints = {}
	for index, color in colors do
		table.insert(keypoints, ColorSequenceKeypoint.new((index - 1) / #colors, color))
	end
	table.insert(keypoints, ColorSequenceKeypoint.new(1, colors[1]))
	return ColorSequence.new(keypoints)
end

return function(props: Props): Frame
	const colors = source(table.clone(props.Initial.Colors))
	const speed = source(props.Initial.Speed)
	const slot = source(1)
	const isSaved = source(false)

	local function setColor(index: number, color: Color3)
		const nextColors = table.clone(colors())
		nextColors[index] = color
		colors(nextColors)
	end

	local function setColors(nextColors: { Color3 })
		colors(nextColors)
		slot(math.clamp(slot(), 1, #nextColors))
	end

	const presetButtons = {}
	for index, preset in FurStyle.Presets do
		table.insert(
			presetButtons,
			Button({
				Name = preset.Id,
				Text = preset.DisplayName,
				LayoutOrder = index,
				TextSize = 16,
				Size = UDim2.new(0.2, -GAP, 0, 40),
				OnActivate = function()
					setColors(table.clone(preset.Colors))
				end,
			})
		)
	end

	const swatchButtons = {}
	for index, swatch in FurStyle.Swatches do
		table.insert(
			swatchButtons,
			create("TextButton")({
				Name = "Swatch",
				LayoutOrder = index,
				BackgroundColor3 = swatch,
				Text = "",
				Activated = function()
					setColor(slot(), swatch)
				end,

				create("UICorner")({ CornerRadius = UDim.new(0, 10) }),
				create("UIStroke")({ Color = Theme.Ink, Transparency = 0.7, Thickness = 1.5 }),
			})
		)
	end

	const speedButtons = {}
	for index, name in FurStyle.SpeedOrder do
		table.insert(
			speedButtons,
			Button({
				Name = name,
				Text = name,
				LayoutOrder = index,
				TextSize = 18,
				Size = UDim2.new(1 / 3, -GAP, 0, 40),
				Color = function()
					return if speed() == name then Theme.Pink else Theme.Disabled
				end,
				OnActivate = function()
					speed(name)
				end,
			})
		)
	end

	return create("Frame")({
		Name = "FurEditor",
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,

		create("UIListLayout")({
			Padding = UDim.new(0, GAP),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		label("Presets", ORDER_PRESETS_LABEL),
		row(ORDER_PRESETS, 40, presetButtons),

		label("Your colors: tap one, then pick below", ORDER_SLOTS_LABEL),
		row(ORDER_SLOTS, SLOT_SIZE + 8, {
			indexes(colors, function(color, index)
				return create("TextButton")({
					Name = "Slot",
					LayoutOrder = index,
					Size = UDim2.fromOffset(SLOT_SIZE, SLOT_SIZE),
					BackgroundColor3 = color,
					Text = "",
					Activated = function()
						slot(index)
					end,

					create("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					create("UIStroke")({
						Color = Theme.Ink,
						Thickness = function()
							return if slot() == index then 4 else 1.5
						end,
						Transparency = function()
							return if slot() == index then 0 else 0.7
						end,
					}),
				})
			end),
			Button({
				Name = "Add",
				Text = "+",
				LayoutOrder = 100,
				Size = UDim2.fromOffset(SLOT_SIZE, SLOT_SIZE),
				IsDisabled = function()
					return #colors() >= FurStyle.MAX_COLORS
				end,
				OnActivate = function()
					if #colors() >= FurStyle.MAX_COLORS then
						return
					end
					const nextColors = table.clone(colors())
					table.insert(nextColors, FurStyle.Swatches[#nextColors + 1])
					setColors(nextColors)
					slot(#nextColors)
				end,
			}),
			Button({
				Name = "Remove",
				Text = "-",
				LayoutOrder = 101,
				Size = UDim2.fromOffset(SLOT_SIZE, SLOT_SIZE),
				IsDisabled = function()
					return #colors() <= FurStyle.MIN_COLORS
				end,
				OnActivate = function()
					if #colors() <= FurStyle.MIN_COLORS then
						return
					end
					const nextColors = table.clone(colors())
					table.remove(nextColors, slot())
					setColors(nextColors)
				end,
			}),
		}),

		create("Frame")({
			Name = "Swatches",
			LayoutOrder = ORDER_SWATCHES,
			Size = UDim2.new(1, 0, 0, 2 * SWATCH_SIZE + GAP),
			BackgroundTransparency = 1,

			create("UIGridLayout")({
				CellSize = UDim2.fromOffset(SWATCH_SIZE, SWATCH_SIZE),
				CellPadding = UDim2.fromOffset(GAP, GAP),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			swatchButtons,
		}),

		label("How fast the colors flow", ORDER_SPEED_LABEL),
		row(ORDER_SPEED, 40, speedButtons),

		create("Frame")({
			Name = "Preview",
			LayoutOrder = ORDER_PREVIEW,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = Color3.new(1, 1, 1),

			create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
			create("UIGradient")({
				Color = function()
					return loopGradient(colors())
				end,
			}),
		}),

		Button({
			Name = "Apply",
			Text = function()
				return if isSaved() then "Saved!" else `Apply to {props.KittenName}`
			end,
			LayoutOrder = ORDER_APPLY,
			Color = Theme.Green,
			Size = UDim2.new(1, 0, 0, Theme.PrimaryTarget),
			OnActivate = function()
				const hexes = {}
				for _, color in colors() do
					table.insert(hexes, color:ToHex())
				end
				props.OnApply(hexes, speed())
				isSaved(true)
				task.delay(SAVED_SECONDS, function()
					isSaved(false)
				end)
			end,
		}),
	})
end

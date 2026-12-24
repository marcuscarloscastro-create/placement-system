--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const TextOutline = require("./TextOutline")
const Theme = require("../Theme")

const create = Vide.create
const read = Vide.read

export type Props = {
	-- The step shown, 1 to StepCount; a step past StepCount shows "Done".
	Step: number | () -> number,
	StepCount: number,
	Text: string | () -> string,
	-- Whether the Skip button shows; the finishing message hides it.
	CanSkip: (boolean | () -> boolean)?,
	OnSkip: () -> (),
	-- The banner's width in UI units.
	Width: number | () -> number,
	-- A narrow phone: smaller type, a short step label, a smaller Skip button.
	IsCompact: (boolean | () -> boolean)?,
	Position: (UDim2 | () -> UDim2)?,
	AnchorPoint: (Vector2 | () -> Vector2)?,
}

const CHIP_WIDTH = 78
const COMPACT_CHIP_WIDTH = 48
const SKIP_WIDTH = 76
const COMPACT_SKIP_WIDTH = 64
const GAP = 10
const PADDING = 12

local function isCompact(props: Props): boolean
	return if props.IsCompact then read(props.IsCompact) else false
end

local function canSkip(props: Props): boolean
	return if props.CanSkip == nil then true else read(props.CanSkip)
end

return function(props: Props): Frame
	return create("Frame")({
		Name = "TutorialBanner",
		Size = function()
			return UDim2.fromOffset(read(props.Width), 0)
		end,
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Theme.Paper,
		BackgroundTransparency = 0.05,

		create("UICorner")({ CornerRadius = UDim.new(0, 18) }),
		create("UIStroke")({ Color = Theme.PinkDark, Thickness = 2 }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, PADDING),
			PaddingRight = UDim.new(0, PADDING),
		}),
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, GAP),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		create("TextLabel")({
			Name = "Step",
			LayoutOrder = 1,
			Size = function()
				return UDim2.fromOffset(
					if isCompact(props) then COMPACT_CHIP_WIDTH else CHIP_WIDTH,
					30
				)
			end,
			BackgroundColor3 = Theme.Pink,
			FontFace = Theme.Font,
			TextSize = 18,
			TextColor3 = Color3.new(1, 1, 1),
			Text = function()
				const step = read(props.Step)
				if step > props.StepCount then
					return "Done!"
				end
				return if isCompact(props)
					then `{step}/{props.StepCount}`
					else `{step} of {props.StepCount}`
			end,

			create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			TextOutline(),
		}),
		create("TextLabel")({
			Name = "Message",
			LayoutOrder = 2,
			Size = function()
				const compact = isCompact(props)
				const skip = if compact then COMPACT_SKIP_WIDTH else SKIP_WIDTH
				const used = (if compact then COMPACT_CHIP_WIDTH else CHIP_WIDTH)
					+ GAP * 2
					+ PADDING * 2
					+ (if canSkip(props) then skip + GAP else 0)
				return UDim2.fromOffset(math.max((read(props.Width) :: number) - used, 60), 0)
			end,
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = function()
				return if isCompact(props) then 16 else 19
			end,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Theme.Ink,
			Text = props.Text,
		}),
		create("Frame")({
			Name = "SkipSlot",
			LayoutOrder = 3,
			Size = function()
				return UDim2.fromOffset(
					if isCompact(props) then COMPACT_SKIP_WIDTH else SKIP_WIDTH,
					Theme.MinimumTarget
				)
			end,
			BackgroundTransparency = 1,
			Visible = function()
				return canSkip(props)
			end,

			Button({
				Name = "Skip",
				Text = "Skip",
				Size = UDim2.fromScale(1, 1),
				Color = Theme.Disabled,
				TextSize = 18,
				OnActivate = props.OnSkip,
			}),
		}),
	})
end

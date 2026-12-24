--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Focus = require("../Focus")
const Screen = require("../Screen")
const Theme = require("../Theme")

const TextOutline = require("./TextOutline")

const create = Vide.create

export type Props = {
	Title: string,
	-- The largest size the panel may take; it shrinks to fit the screen.
	PreferredSize: Vector2,
	-- The space the panel's layout has, in UI units. With larger text this is
	-- the screen's space divided by the text scale.
	Viewport: () -> Vector2,
	OnClose: () -> (),
	Content: Instance,
	-- Something to put in the title row beside the title, such as tabs on a
	-- short screen: an instance or a Vide source of one. It places itself.
	HeaderContent: any?,
}

-- Room kept between a panel and the edges of the HUD, which already sits inside
-- Roblox's safe area.
const MARGIN = 8
const HEADER_HEIGHT = 60

--[[
	A centered modal with a title and a close button, over a dimmed backdrop
	that also closes it when tapped. With larger text the window and everything
	in it grow by the text scale, so the layout keeps the room it was drawn for.
	A controller starts on the content's first button and can't move focus out
	of the window.
]]
return function(props: Props): Frame
	const body = create("Frame")({
		Name = "Body",
		Size = UDim2.new(1, -24, 1, -HEADER_HEIGHT - 12),
		Position = UDim2.fromOffset(12, HEADER_HEIGHT),
		BackgroundTransparency = 1,

		props.Content,
	})
	const close = create("TextButton")({
		Name = "Close",
		Size = UDim2.fromOffset(Theme.MinimumTarget, Theme.MinimumTarget),
		Position = UDim2.new(1, -10, 0, 8),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Theme.Pink,
		FontFace = Theme.Font,
		TextSize = 26,
		TextColor3 = Color3.new(1, 1, 1),
		Text = "X",
		Activated = function()
			props.OnClose()
		end,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		TextOutline(),
	})
	const window = create("Frame")({
		Name = "Window",
		Size = function()
			const view = props.Viewport()
			const scale = Screen.textScale()
			return UDim2.fromOffset(
				math.min(props.PreferredSize.X, view.X - MARGIN * 2 / scale) * scale,
				math.min(props.PreferredSize.Y, view.Y - MARGIN * 2 / scale) * scale
			)
		end,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme.Paper,
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,

		create("UICorner")({ CornerRadius = UDim.new(0, 20) }),
		create("UIStroke")({ Color = Theme.PinkDark, Thickness = 3 }),
		create("Frame")({
			Name = "Scaled",
			Size = function()
				const scale = Screen.textScale()
				return UDim2.fromScale(1 / scale, 1 / scale)
			end,
			BackgroundTransparency = 1,

			create("UIScale")({ Scale = Screen.textScale }),
			create("TextLabel")({
				Name = "Title",
				Size = UDim2.new(1, -140, 0, HEADER_HEIGHT),
				Position = UDim2.fromOffset(24, 0),
				BackgroundTransparency = 1,
				FontFace = Theme.Font,
				TextSize = 32,
				TextColor3 = Theme.Ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = props.Title,
			}),
			props.HeaderContent,
			close,
			body,
		}),
	})

	Focus.onOpen(window, body, close)

	return create("Frame")({
		Name = `{props.Title}Panel`,
		ZIndex = 10,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		create("TextButton")({
			Name = "Backdrop",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Theme.Overlay,
			BackgroundTransparency = 0.5,
			Text = "",
			Selectable = false,
			Activated = function()
				props.OnClose()
			end,
		}),
		window,
	})
end

--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Theme = require("../Theme")

const create = Vide.create

export type Props = {
	Title: string,
	-- The largest size the panel may take; it shrinks to fit the screen.
	PreferredSize: Vector2,
	-- The space the panel has, in UI units.
	Viewport: () -> Vector2,
	OnClose: () -> (),
	Content: Instance,
}

-- Room kept between a panel and the edges of the HUD, which already sits inside
-- Roblox's safe area.
const MARGIN = 8
const HEADER_HEIGHT = 60

--[[
	A centered modal with a title and a close button, over a dimmed backdrop
	that also closes it when tapped.
]]
return function(props: Props): Frame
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
		create("Frame")({
			Name = "Window",
			Size = function()
				const view = props.Viewport()
				return UDim2.fromOffset(
					math.min(props.PreferredSize.X, view.X - MARGIN * 2),
					math.min(props.PreferredSize.Y, view.Y - MARGIN * 2)
				)
			end,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Theme.Paper,

			create("UICorner")({ CornerRadius = UDim.new(0, 20) }),
			create("UIStroke")({ Color = Theme.PinkDark, Thickness = 3 }),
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
			create("TextButton")({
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
			}),
			create("Frame")({
				Name = "Body",
				Size = UDim2.new(1, -24, 1, -HEADER_HEIGHT - 12),
				Position = UDim2.fromOffset(12, HEADER_HEIGHT),
				BackgroundTransparency = 1,

				props.Content,
			}),
		}),
	})
end

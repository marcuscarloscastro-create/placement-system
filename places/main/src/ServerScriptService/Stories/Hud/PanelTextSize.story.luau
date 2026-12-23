--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("@game/ServerScriptService/Modules/Interface/Components/Button")
const Panel = require("@game/ServerScriptService/Modules/Interface/Components/Panel")
const Screen = require("@game/ServerScriptService/Modules/Interface/Screen")
const Selection = require("@game/ServerScriptService/Modules/Interface/Selection")
const Theme = require("@game/ServerScriptService/Modules/Interface/Theme")

const cleanup = Vide.cleanup
const create = Vide.create
const effect = Vide.effect

const ROW_HEIGHT = 34
const ROWS = { "Common Egg", "Uncommon Egg", "Rare Egg", "Epic Egg" }

const CONTROLS = {
	Text = UILabs.Ordered(
		UILabs.ControlGroup({
			-- How much taller than authored the player's text size setting draws
			-- text. 1 is Medium; the game caps it at 2.
			TextScale = UILabs.Ordered(UILabs.Slider(1, 1, 2, 0.05), 1),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1280, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(720, 360, 1080, 10), 2),
			-- Draws the ring a controller shows on the first button.
			ShowSelection = UILabs.Ordered(false, 3),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Text: {
			TextScale: () -> number,
		},
		Preview: {
			Width: () -> number,
			Height: () -> number,
			ShowSelection: () -> boolean,
		},
	},
	target: Frame,
}

local function row(name: string, order: number): Frame
	return create("Frame")({
		Name = name,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundTransparency = 1,

		create("TextLabel")({
			Name = "EggName",
			Size = UDim2.fromScale(0.6, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = name,
		}),
		create("TextLabel")({
			Name = "Hatch",
			Size = UDim2.fromScale(0.4, 1),
			Position = UDim2.fromScale(0.6, 0),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 14,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "Hatches in 2m",
		}),
	})
end

local function story(props: StoryProps)
	const controls = props.controls

	-- The panel reads the screen module, so the control drives that. The effect
	-- writes it because the control is one writer and the module the other.
	effect(function()
		Screen:Simulate({
			Size = Vector2.new(controls.Preview.Width(), controls.Preview.Height()),
			TextScale = controls.Text.TextScale(),
		})
	end)
	cleanup(function()
		Screen:Simulate(nil)
	end)

	const rows = {}
	for index, name in ROWS do
		table.insert(rows, row(name, index))
	end

	const buy = Button({
		Name = "Buy",
		Text = "Buy",
		Color = Theme.Green,
		Size = UDim2.fromOffset(160, Theme.PrimaryTarget),
		LayoutOrder = #ROWS + 1,
		OnActivate = function()
			print("Buy")
		end,
	})
	effect(function()
		if controls.Preview.ShowSelection() then
			buy.SelectionImageObject = Selection.highlight()
		else
			-- The property is typed as never empty, but nil is how it clears.
			(buy :: any).SelectionImageObject = nil
		end
	end)

	return Panel({
		Title = "Text size",
		PreferredSize = Vector2.new(460, 360),
		-- As the HUD hands panels the room: the screen divided by the text scale.
		Viewport = function()
			return Vector2.new(controls.Preview.Width(), controls.Preview.Height())
				/ controls.Text.TextScale()
		end,
		OnClose = function()
			print("Close")
		end,
		Content = create("Frame")({
			Name = "Content",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("UIListLayout")({ SortOrder = Enum.SortOrder.LayoutOrder }),
			rows,
			buy,
		}),
	})
end

return {
	summary = "A panel at each text size: the window and everything in it grow together.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

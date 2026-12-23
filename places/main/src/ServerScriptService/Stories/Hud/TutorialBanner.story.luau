--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const TutorialBanner =
	require("@game/ServerScriptService/Modules/Interface/Components/TutorialBanner")

const create = Vide.create

const CONTROLS = {
	Banner = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Past 3 shows "Done!" and the finishing message.
			Step = UILabs.Ordered(UILabs.Slider(1, 1, 4, 1), 1),
			Text = UILabs.Ordered("Your egg is warming up in cat house 1.", 2),
			CanSkip = UILabs.Ordered(true, 3),
		}),
		1
	),
	Layout = UILabs.Ordered(
		UILabs.ControlGroup({
			Width = UILabs.Ordered(UILabs.Slider(560, 260, 700, 10), 1),
			IsCompact = UILabs.Ordered(false, 2),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Banner: {
			Step: () -> number,
			Text: () -> string,
			CanSkip: () -> boolean,
		},
		Layout: {
			Width: () -> number,
			IsCompact: () -> boolean,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const banner = props.controls.Banner
	const layout = props.controls.Layout
	return create("Frame")({
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		TutorialBanner({
			Step = banner.Step,
			StepCount = 3,
			Text = banner.Text,
			CanSkip = banner.CanSkip,
			OnSkip = function()
				print("Skip")
			end,
			Width = layout.Width,
			IsCompact = layout.IsCompact,
			Position = UDim2.fromScale(0.5, 0.15),
			AnchorPoint = Vector2.new(0.5, 0),
		}),
	})
end

return {
	summary = "The tutorial banner under the coin counter, step by step.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

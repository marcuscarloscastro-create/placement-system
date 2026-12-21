--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const BackpackPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/BackpackPanel")
const StoryData = require("@game/ServerScriptService/Stories/StoryData")

const source = Vide.source

const CONTROLS = {
	Bag = UILabs.Ordered(
		UILabs.ControlGroup({
			-- 0 shows the empty state.
			ItemCount = UILabs.Ordered(UILabs.Slider(14, 0, 24, 1), 1),
			WorkingCount = UILabs.Ordered(UILabs.Slider(3, 0, 18, 1), 2),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Bag: {
			ItemCount: () -> number,
			WorkingCount: () -> number,
		},
		Preview: {
			Width: () -> number,
			Height: () -> number,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	const selectedId = source(nil :: string?)

	return BackpackPanel({
		Items = function()
			return StoryData.items(controls.Bag.ItemCount(), controls.Bag.WorkingCount())
		end,
		SelectedId = selectedId,
		OnSelect = function(itemId)
			selectedId(itemId)
		end,
		OnClose = function()
			print("Close")
		end,
		Viewport = function()
			return Vector2.new(controls.Preview.Width(), controls.Preview.Height())
		end,
	})
end

return {
	summary = "Every egg and kitten the player owns. Click one to select it.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

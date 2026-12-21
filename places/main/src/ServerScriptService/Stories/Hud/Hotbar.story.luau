--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Hotbar = require("@game/ServerScriptService/Modules/Interface/Components/Hotbar")
const StoryData = require("@game/ServerScriptService/Stories/StoryData")

const source = Vide.source

const CONTROLS = {
	Bag = UILabs.Ordered(
		UILabs.ControlGroup({
			-- 0 shows an empty hotbar; past 9 the rest stay in the backpack.
			ItemCount = UILabs.Ordered(UILabs.Slider(7, 0, 24, 1), 1),
			WorkingCount = UILabs.Ordered(UILabs.Slider(2, 0, 18, 1), 2),
		}),
		1
	),
	Layout = UILabs.Ordered(
		UILabs.ControlGroup({
			IsTouch = UILabs.Ordered(false, 1),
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
		Layout: {
			IsTouch: () -> boolean,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	const selectedId = source(nil :: string?)

	return Hotbar.component({
		Items = function()
			return StoryData.items(controls.Bag.ItemCount(), controls.Bag.WorkingCount())
		end,
		SelectedId = selectedId,
		OnSelect = function(itemId)
			selectedId(itemId)
		end,
		ShowKeys = function()
			return not controls.Layout.IsTouch()
		end,
		SlotSize = function()
			return if controls.Layout.IsTouch() then 50 else 60
		end,
		Position = UDim2.new(0.5, 0, 1, -10),
		AnchorPoint = Vector2.new(0.5, 1),
	})
end

return {
	summary = "The nine-slot hotbar of eggs and kittens. Click a slot to select it.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

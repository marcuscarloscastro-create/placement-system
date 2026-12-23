--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const BackpackPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/BackpackPanel")
const BackpackSections = require("@game/ServerScriptService/Modules/Interface/BackpackSections")
const HotbarRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HotbarRules"
)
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
	const pins = source({} :: { string })

	const items = Vide.derive(function()
		return StoryData.items(controls.Bag.ItemCount(), controls.Bag.WorkingCount())
	end)

	return BackpackPanel({
		Sections = function()
			return BackpackSections.build(items())
		end,
		SelectedId = selectedId,
		OnSelect = function(itemId)
			selectedId(itemId)
		end,
		PinnedSlots = function()
			const slots = {}
			for slot, id in pins() do
				slots[id] = slot
			end
			return slots
		end,
		SelectedName = function()
			for _, item in items() do
				if item.Id == selectedId() then
					return item.Name
				end
			end
			return nil
		end,
		PinState = function()
			const id = selectedId()
			if not id then
				return "NoneSelected"
			elseif table.find(pins(), id) then
				return "Pinned"
			end
			return if #pins() >= HotbarRules.SLOT_COUNT then "Full" else "Free"
		end,
		OnTogglePin = function()
			const id = selectedId()
			if id then
				pins((HotbarRules.toggle(pins(), id)))
			end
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
	summary = "The bag in sections by rarity. Select one, then pin it to the hotbar.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

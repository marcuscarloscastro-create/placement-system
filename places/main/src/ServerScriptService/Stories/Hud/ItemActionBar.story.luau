--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ItemActionBar =
	require("@game/ServerScriptService/Modules/Interface/Components/ItemActionBar")

const CONTROLS = {
	Item = UILabs.Ordered(
		UILabs.Choose({ "Resting kitten", "Working kitten", "Following kitten", "Egg", "Nothing" }),
		1
	),
	-- A full cafe disables "Put to work" and shows why.
	IsCafeFull = UILabs.Ordered(false, 2),
	LongName = UILabs.Ordered(false, 3),
}

type StoryProps = {
	controls: {
		Item: () -> string,
		IsCafeFull: () -> boolean,
		LongName: () -> boolean,
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls

	return ItemActionBar({
		Title = function()
			const item = controls.Item()
			if item == "Nothing" then
				return nil
			elseif item == "Egg" then
				return "Legendary Egg"
			end
			return if controls.LongName()
				then "Celestial Ragamuffin (Ultra Legendary)"
				else "Ragdoll (Rare)"
		end,
		Hint = function()
			const item = controls.Item()
			if item == "Egg" then
				return "Walk to an empty cat house and press E."
			end
			if item == "Working kitten" then
				return "Working in your cafe."
			end
			return if item == "Following kitten"
				then "Following you around."
				else "Resting at home."
		end,
		ActionText = function()
			const item = controls.Item()
			if item == "Resting kitten" then
				return "Put to work"
			end
			if item == "Following kitten" then
				return "Stop following"
			end
			return if item == "Working kitten" then "Rest" else nil
		end,
		SecondaryText = function()
			return if controls.Item() == "Resting kitten" then "Follow me" else nil
		end,
		OnSecondary = function()
			print("Follow pressed")
		end,
		DisabledReason = function()
			return if controls.Item() == "Resting kitten" and controls.IsCafeFull()
				then "Cafe is full (3/3)"
				else nil
		end,
		OnAction = function()
			print("Action pressed")
		end,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})
end

return {
	summary = "The bar above the hotbar for the selected egg or kitten.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

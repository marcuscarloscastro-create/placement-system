--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ItemActionBar =
	require("@game/ServerScriptService/Modules/Interface/Components/ItemActionBar")
const Theme = require("@game/ServerScriptService/Modules/Interface/Theme")

const CONTROLS = {
	Item = UILabs.Ordered(
		UILabs.Choose({ "Resting kitten", "Working kitten", "Following kitten", "Egg", "Nothing" }),
		1
	),
	-- A full cafe disables "Put to work" and shows why.
	IsCafeFull = UILabs.Ordered(false, 2),
	-- Fewer than 3 matching kittens disables Merge and shows why.
	CanMerge = UILabs.Ordered(true, 3),
	LongName = UILabs.Ordered(false, 4),
	-- Shows the Rename button by the title of a kitten.
	CanRename = UILabs.Ordered(true, 5),
	-- The narrow two-row layout used on a small phone.
	Compact = UILabs.Ordered(false, 6),
}

type StoryProps = {
	controls: {
		Item: () -> string,
		IsCafeFull: () -> boolean,
		CanMerge: () -> boolean,
		LongName: () -> boolean,
		CanRename: () -> boolean,
		Compact: () -> boolean,
	},
	target: Frame,
}

local function onPress()
	print("Action pressed")
end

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
		Actions = function()
			const item = controls.Item()
			if item == "Working kitten" then
				return { { Text = "Rest", OnActivate = onPress } }
			elseif item == "Following kitten" then
				return { { Text = "Unfollow", OnActivate = onPress } }
			elseif item ~= "Resting kitten" then
				return {}
			end
			return {
				{
					Text = if controls.CanMerge() then "Merge 3/3" else "Merge 1/3",
					Color = Theme.CoinDark,
					DisabledReason = if controls.CanMerge()
						then nil
						else "Merging needs 3 of the same kitten, resting",
					OnActivate = onPress,
				},
				{ Text = "Follow me", Color = Theme.Green, OnActivate = onPress },
				{
					Text = "Put to work",
					DisabledReason = if controls.IsCafeFull() then "Cafe is full (3/3)" else nil,
					OnActivate = onPress,
				},
			}
		end,
		CanRename = function()
			return controls.CanRename() and controls.Item() ~= "Egg"
		end,
		OnRename = function()
			print("Rename pressed")
		end,
		Compact = controls.Compact,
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

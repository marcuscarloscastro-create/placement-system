--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EventGoalCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalCatalog"
)
const EventGoalStrip =
	require("@game/ServerScriptService/Modules/Interface/Components/EventGoalStrip")

const REWARD_TEXT = { "200 coins", "400 coins", "Rare egg", "800 coins", "Snow Crown" }

const CONTROLS = {
	Goal = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Customers served; the milestones are 50, 150, 400, 800, 1500.
			Served = UILabs.Ordered(UILabs.Slider(120, 0, 1600, 10), 1),
			-- Milestones already claimed, from the first.
			Claimed = UILabs.Ordered(UILabs.Slider(1, 0, 5, 1), 2),
			-- Full means an egg reward can't be claimed.
			IsBagFull = UILabs.Ordered(false, 3),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The shorter strip a short screen gets.
			Compact = UILabs.Ordered(false, 1),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Goal: {
			Served: () -> number,
			Claimed: () -> number,
			IsBagFull: () -> boolean,
		},
		Preview: {
			Compact: () -> boolean,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	return EventGoalStrip({
		Compact = controls.Preview.Compact,
		Goal = function()
			const served = controls.Goal.Served()
			const claimed = controls.Goal.Claimed()
			const chips: { EventGoalStrip.Chip } = {}
			local block: string? = nil
			for index, milestone in EventGoalCatalog.getMilestones("SnowDay") do
				const state: EventGoalStrip.ChipState = if index <= claimed
					then "Claimed"
					elseif served >= milestone.Customers then "Ready"
					else "Locked"
				table.insert(chips, {
					Customers = milestone.Customers,
					Reward = REWARD_TEXT[index],
					State = state,
				})
				if
					state == "Ready"
					and milestone.Reward.Kind == "Egg"
					and controls.Goal.IsBagFull()
				then
					block = "Your bag is full of eggs"
				end
			end
			return { Name = "Snow Day", Served = served, Chips = chips, Block = block }
		end,
		OnClaim = function(milestone)
			print(`Claim milestone {milestone}`)
		end,
	})
end

return {
	summary = "The Snow Day goal: progress, five milestones, and a Claim button.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

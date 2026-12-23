--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const DailyRewardCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardCatalog"
)
const DailyRewardPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/DailyRewardPanel")

type DayState = DailyRewardPanel.DayState

const CONTROLS = {
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Which day the next claim gives.
			Step = UILabs.Ordered(UILabs.Slider(3, 1, DailyRewardCatalog.CYCLE_LENGTH, 1), 1),
			-- Already claimed today, so the button is disabled and shows when to come back.
			ClaimedToday = UILabs.Ordered(false, 2),
			-- On the egg day, a full bag blocks the claim.
			BagFull = UILabs.Ordered(false, 3),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Player: {
			Step: () -> number,
			ClaimedToday: () -> boolean,
			BagFull: () -> boolean,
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
	return DailyRewardPanel({
		Days = function()
			const days: { DailyRewardPanel.Day } = {}
			for step, reward in DailyRewardCatalog.Rewards do
				const current = controls.Player.Step()
				const state: DayState = if step < current
					then "Claimed"
					elseif step > current then "Later"
					elseif controls.Player.ClaimedToday() or controls.Player.BagFull() then "Next"
					else "Ready"
				table.insert(days, {
					Step = step,
					Reward = if reward.Kind == "Coins" then `{reward.Amount} coins` else "Rare Egg",
					State = state,
					IsFinal = step == DailyRewardCatalog.CYCLE_LENGTH,
				})
			end
			return days
		end,
		Reason = function()
			if controls.Player.ClaimedToday() then
				return "Next reward in 5h 12m"
			end
			return if controls.Player.BagFull() and controls.Player.Step() == 7
				then "Your bag is full of eggs"
				else nil
		end,
		OnClaim = function()
			print("Claim")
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
	summary = "The seven-day reward panel with its claim button.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

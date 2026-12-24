--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EventGoalRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalRules"
)

const Button = require("./Button")
const Format = require("../Format")
const Theme = require("../Theme")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes

export type ChipState = "Locked" | "Ready" | "Claimed"

export type Chip = {
	-- Customers to serve to reach it.
	Customers: number,
	-- What it gives, in words.
	Reward: string,
	-- Locked: not reached. Ready: reached, not claimed. Claimed: given.
	State: ChipState,
}

export type Goal = {
	Name: string,
	-- Customers served while the event was on.
	Served: number,
	Chips: { Chip },
	-- Why a ready reward can't be claimed now, such as a full egg bag.
	Block: string?,
}

export type Props = {
	Goal: () -> Goal,
	OnClaim: (milestone: number) -> (),
	LayoutOrder: number?,
}

const HEIGHT = 176
const PADDING = 12
const CHIP_GAP = 6
const CLAIM_WIDTH = 140
const BAR_HEIGHT = 16

-- How far along the bar is, from 0 to 1. Each milestone gets an equal share of
-- the bar, so it lines up with the chips under it.
local function progress(goal: Goal): number
	const count = #goal.Chips
	const thresholds = {}
	for _, chip in goal.Chips do
		table.insert(thresholds, chip.Customers)
	end
	const reached = EventGoalRules.reachedCount(thresholds, goal.Served)
	if count == 0 then
		return 0
	elseif reached >= count then
		return 1
	end
	const before = if reached > 0 then goal.Chips[reached].Customers else 0
	const after = goal.Chips[reached + 1].Customers
	return (reached + (goal.Served - before) / (after - before)) / count
end

local function readyMilestone(goal: Goal): number?
	for index, chip in goal.Chips do
		if chip.State == "Ready" then
			return index
		end
	end
	return nil
end

local function summary(goal: Goal): string
	if readyMilestone(goal) then
		return goal.Block or "A reward is ready!"
	end
	for _, chip in goal.Chips do
		if chip.State == "Locked" then
			return `{Format.number(chip.Customers - goal.Served)} more customers for the next reward`
		end
	end
	return "Every reward claimed. Thanks for playing!"
end

local function chipView(value: () -> Chip, count: number, order: number): Frame
	return create("Frame")({
		Name = "Chip",
		LayoutOrder = order,
		Size = UDim2.new(1 / count, -CHIP_GAP * (count - 1) / count, 1, 0),
		BackgroundColor3 = function()
			const chip = value()
			if chip.State == "Ready" then
				return Theme.Coin
			end
			return if chip.State == "Claimed" then Theme.Green else Theme.Paper
		end,

		create("UICorner")({ CornerRadius = UDim.new(0, 12) }),
		create("UIStroke")({
			Color = function()
				return if value().State == "Ready" then Theme.CoinDark else Theme.PaperShade
			end,
			Thickness = 2,
		}),
		create("UIListLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		create("TextLabel")({
			Name = "Customers",
			LayoutOrder = 1,
			Size = UDim2.new(1, -8, 0, 24),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 20,
			TextColor3 = Theme.Ink,
			Text = function()
				return Format.number(value().Customers)
			end,
		}),
		create("TextLabel")({
			Name = "Reward",
			LayoutOrder = 2,
			Size = UDim2.new(1, -8, 0, 40),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.Ink,
			TextWrapped = true,
			Text = function()
				const chip = value()
				return if chip.State == "Claimed" then "Claimed" else chip.Reward
			end,
		}),
	})
end

return function(props: Props): Frame
	const goal = derive(props.Goal)
	const ready = derive(function(): number?
		return readyMilestone(goal())
	end)
	const canClaim = derive(function(): boolean
		return ready() ~= nil and goal().Block == nil
	end)

	return create("Frame")({
		Name = "EventGoal",
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, HEIGHT),
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("TextLabel")({
			Name = "Title",
			Position = UDim2.fromOffset(PADDING, 10),
			Size = UDim2.new(1, -(PADDING * 2 + CLAIM_WIDTH + 8), 0, 26),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				const current = goal()
				return `{current.Name} goal: {Format.number(current.Served)} served`
			end,
		}),
		create("TextLabel")({
			Name = "Summary",
			Position = UDim2.fromOffset(PADDING, 36),
			Size = UDim2.new(1, -(PADDING * 2 + CLAIM_WIDTH + 8), 0, 24),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return summary(goal())
			end,
		}),
		Button({
			Name = "Claim",
			Text = "Claim",
			Color = Theme.Green,
			Size = UDim2.fromOffset(CLAIM_WIDTH, Theme.MinimumTarget),
			Position = UDim2.new(1, -PADDING, 0, 10),
			AnchorPoint = Vector2.new(1, 0),
			IsDisabled = function()
				return not canClaim()
			end,
			OnActivate = function()
				const milestone = ready()
				if milestone and canClaim() then
					props.OnClaim(milestone)
				end
			end,
		}),
		create("Frame")({
			Name = "Bar",
			Position = UDim2.fromOffset(PADDING, 70),
			Size = UDim2.new(1, -PADDING * 2, 0, BAR_HEIGHT),
			BackgroundColor3 = Theme.Paper,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(progress(goal()), 1)
				end,
				BackgroundColor3 = Theme.Green,

				create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			}),
		}),
		create("Frame")({
			Name = "Chips",
			Position = UDim2.fromOffset(PADDING, 96),
			Size = UDim2.new(1, -PADDING * 2, 0, 70),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, CHIP_GAP),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			indexes(function()
				return goal().Chips
			end, function(value, index)
				return chipView(value, #goal().Chips, index)
			end),
		}),
	})
end

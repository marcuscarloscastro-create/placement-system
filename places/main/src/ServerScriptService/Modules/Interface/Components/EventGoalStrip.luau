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
	-- A shorter strip for a short screen.
	Compact: (() -> boolean)?,
}

type Metrics = {
	Height: number,
	TitleY: number,
	TitleHeight: number,
	TitleSize: number,
	SummaryY: number,
	SummaryHeight: number,
	ClaimY: number,
	BarY: number,
	BarHeight: number,
	ChipsY: number,
	ChipsHeight: number,
	CustomersSize: number,
	CustomersHeight: number,
	RewardHeight: number,
}

const PADDING = 12
const CHIP_GAP = 6
const CLAIM_WIDTH = 140

const FULL: Metrics = {
	Height = 176,
	TitleY = 10,
	TitleHeight = 26,
	TitleSize = 22,
	SummaryY = 36,
	SummaryHeight = 24,
	ClaimY = 10,
	BarY = 70,
	BarHeight = 16,
	ChipsY = 96,
	ChipsHeight = 70,
	CustomersSize = 20,
	CustomersHeight = 24,
	RewardHeight = 40,
}

-- Room for a chip's reward on two lines, since "Snow Crown" wraps.
const COMPACT: Metrics = {
	Height = 124,
	TitleY = 6,
	TitleHeight = 24,
	TitleSize = 20,
	SummaryY = 30,
	SummaryHeight = 20,
	ClaimY = 6,
	BarY = 54,
	BarHeight = 6,
	ChipsY = 64,
	ChipsHeight = 54,
	CustomersSize = 18,
	CustomersHeight = 22,
	RewardHeight = 32,
}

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

local function chipView(
	value: () -> Chip,
	metrics: () -> Metrics,
	count: number,
	order: number
): Frame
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
			Size = function()
				return UDim2.new(1, -8, 0, metrics().CustomersHeight)
			end,
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = function()
				return metrics().CustomersSize
			end,
			TextColor3 = Theme.Ink,
			Text = function()
				return Format.number(value().Customers)
			end,
		}),
		create("TextLabel")({
			Name = "Reward",
			LayoutOrder = 2,
			Size = function()
				return UDim2.new(1, -8, 0, metrics().RewardHeight)
			end,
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
	const metrics = derive(function(): Metrics
		return if props.Compact and props.Compact() then COMPACT else FULL
	end)

	return create("Frame")({
		Name = "EventGoal",
		LayoutOrder = props.LayoutOrder,
		Size = function()
			return UDim2.new(1, 0, 0, metrics().Height)
		end,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("TextLabel")({
			Name = "Title",
			Position = function()
				return UDim2.fromOffset(PADDING, metrics().TitleY)
			end,
			Size = function()
				return UDim2.new(1, -(PADDING * 2 + CLAIM_WIDTH + 8), 0, metrics().TitleHeight)
			end,
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = function()
				return metrics().TitleSize
			end,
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
			Position = function()
				return UDim2.fromOffset(PADDING, metrics().SummaryY)
			end,
			Size = function()
				return UDim2.new(1, -(PADDING * 2 + CLAIM_WIDTH + 8), 0, metrics().SummaryHeight)
			end,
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
			Position = function()
				return UDim2.new(1, -PADDING, 0, metrics().ClaimY)
			end,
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
			Position = function()
				return UDim2.fromOffset(PADDING, metrics().BarY)
			end,
			Size = function()
				return UDim2.new(1, -PADDING * 2, 0, metrics().BarHeight)
			end,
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
			Position = function()
				return UDim2.fromOffset(PADDING, metrics().ChipsY)
			end,
			Size = function()
				return UDim2.new(1, -PADDING * 2, 0, metrics().ChipsHeight)
			end,
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, CHIP_GAP),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			indexes(function()
				return goal().Chips
			end, function(value, index)
				return chipView(value, metrics, #goal().Chips, index)
			end),
		}),
	})
end

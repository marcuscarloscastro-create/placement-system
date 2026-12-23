--!strict

const AnalyticsRules = require(
	"@game/ServerScriptService/Modules/Systems/Core/AnalyticsSystem/SystemPackage/AnalyticsRules"
)
const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

type PlayerData = PlayerData.PlayerData

export type HintKind = "Warming" | "NeedsCare" | "Ready" | "PutToWork" | "BuyEgg"

export type Hint = {
	Step: number,
	Kind: HintKind,
	Text: string,
	-- What in the world to point at, or nil when the step is in the menus.
	Target: ("House" | "Shop")?,
}

local Module = {}

-- Steps: 1 hatch the egg, 2 put the kitten to work, 3 buy an egg. Past them
-- the tutorial is done, whether finished or skipped.
Module.STEP_COUNT = 3
Module.STEP_DONE = 4
-- The egg that finishing gives.
Module.REWARD_TIER = "Common"

--[[
	The furthest step the player's saved data shows they have reached. The
	tutorial never goes back: the saved step only moves up to this.
]]
function Module.getStepProvedBy(data: PlayerData): number
	local step = 1
	for _, kitten in data.Kittens do
		step = math.max(step, 2)
		if kitten and kitten.Job == "Working" then
			step = 3
			break
		end
	end
	if step == 3 and data.FunnelStep >= AnalyticsRules.SPENT_COINS_STEP then
		return Module.STEP_DONE
	end
	return step
end

-- Where a player with no saved step starts: players who already have a
-- kitten know the game and skip it.
function Module.getStartStep(data: PlayerData): number
	return if next(data.Kittens) == nil then 1 else Module.STEP_DONE
end

--[[
	What to tell the player to do now, from their data at `now` (Unix
	seconds). Nil once the tutorial is over.
]]
function Module.getHint(data: PlayerData, now: number): Hint?
	const step = math.max(Module.getStepProvedBy(data), data.TutorialStep)
	if step == 1 then
		const placed = data.Houses["1"]
		if placed and placed.Need then
			return {
				Step = 1,
				Kind = "NeedsCare",
				Text = "Your egg needs care! Visit cat house 1.",
				Target = "House",
			}
		elseif placed and EggRules.isReady(placed, now) then
			return {
				Step = 1,
				Kind = "Ready",
				Text = "Your egg is ready! Hatch it at cat house 1.",
				Target = "House",
			}
		end
		return {
			Step = 1,
			Kind = "Warming",
			Text = "Your egg is warming up in cat house 1.",
			Target = "House",
		}
	elseif step == 2 then
		return {
			Step = 2,
			Kind = "PutToWork",
			Text = "Pick your kitten, then tap Put to work.",
			Target = nil,
		}
	elseif step == 3 then
		return {
			Step = 3,
			Kind = "BuyEgg",
			Text = "Buy your next egg at the Egg Shop!",
			Target = "Shop",
		}
	end
	return nil
end

return Module

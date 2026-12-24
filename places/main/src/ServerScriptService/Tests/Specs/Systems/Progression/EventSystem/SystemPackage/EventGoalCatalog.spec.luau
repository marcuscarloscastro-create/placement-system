--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const EventCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventCatalog"
)
const EventGoalCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalCatalog"
)

describe("EventGoalCatalog", function()
	it(
		"gives every goal a real event, rising milestones, and rewards that exist and aren't sold",
		function()
			local problems = {}
			for eventId, milestones in EventGoalCatalog.Goals do
				if not EventCatalog.getEvent(eventId) then
					table.insert(problems, `{eventId} is not an event`)
				end
				local previous = 0
				for index, milestone in milestones do
					if milestone.Customers <= previous then
						table.insert(problems, `{eventId} milestone {index} doesn't rise`)
					end
					previous = milestone.Customers
					if milestone.Reward.Kind ~= "Cosmetic" then
						continue
					end
					const item = CosmeticCatalog.getItem(milestone.Reward.ItemId)
					if not item then
						table.insert(
							problems,
							`{eventId} gives the missing item {milestone.Reward.ItemId}`
						)
					elseif item.CoinPrice or item.Robux or item.RewardOfEvent ~= eventId then
						table.insert(problems, `{item.Id} is sold or isn't a reward of {eventId}`)
					end
				end
			end

			expect(problems).toEqual({})
		end
	)
end)

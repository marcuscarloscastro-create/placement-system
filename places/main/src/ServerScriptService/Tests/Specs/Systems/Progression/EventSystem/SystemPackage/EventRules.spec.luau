--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EventCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventCatalog"
)
const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)

const DAY = 86400
const EVENT: EventCatalog.Event = {
	Id = "Test",
	DisplayName = "Test",
	StartsAt = 1000 * DAY,
	EndsAt = 1014 * DAY,
}

describe("EventRules", function()
	it.each({
		{ Case = "before it starts", Now = 1000 * DAY - 1, IsActive = false },
		{ Case = "the moment it starts", Now = 1000 * DAY, IsActive = true },
		{ Case = "the last second before it ends", Now = 1014 * DAY - 1, IsActive = true },
		{ Case = "the moment it ends", Now = 1014 * DAY, IsActive = false },
	})("is $IsActive $Case", function(row)
		expect(EventRules.isActive(EVENT, row.Now)).toBe(row.IsActive)
	end)

	it.each({
		{ Case = "a part of a day", Now = 1000 * DAY + DAY / 2, Days = 14 },
		{ Case = "exactly one day", Now = 1013 * DAY, Days = 1 },
	})("counts $Days days left with $Case to go", function(row)
		expect(EventRules.daysLeft(EVENT, row.Now)).toBe(row.Days)
	end)

	it.each({
		{ Case = "before it starts", Now = 1000 * DAY - 1, CanClaim = false },
		{ Case = "the last second of the grace week", Now = 1021 * DAY - 1, CanClaim = true },
		{ Case = "the moment the grace week ends", Now = 1021 * DAY, CanClaim = false },
	})("lets rewards be claimed: $CanClaim $Case", function(row)
		expect(EventRules.canClaim(EVENT, row.Now)).toBe(row.CanClaim)
	end)
end)

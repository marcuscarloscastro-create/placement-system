--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const OfflineRules = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/OfflineRules"
)

describe("OfflineRules", function()
	it.each({
		{ Case = "a negative time away", Seconds = -50, Pay = 0 },
		{ Case = "no time away", Seconds = 0, Pay = 0 },
		{ Case = "one hour away", Seconds = 3600, Pay = 9000 },
		{ Case = "exactly the 2 hour cap", Seconds = 7200, Pay = 18000 },
		{ Case = "a day away", Seconds = 86400, Pay = 18000 },
	})("pays $Pay coins at 10 coins a second for $Case", function(row)
		local pay = OfflineRules.getOfflinePay(10, row.Seconds)

		expect(pay).toBe(row.Pay)
	end)
end)

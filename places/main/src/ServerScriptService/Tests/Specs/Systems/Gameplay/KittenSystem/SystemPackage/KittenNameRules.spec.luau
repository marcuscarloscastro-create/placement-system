--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const KittenNameRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenNameRules"
)

describe("KittenNameRules", function()
	it.each({
		{ Input = "Mochi" :: any, Expected = "Mochi" },
		{ Input = "  Mochi  " :: any, Expected = "Mochi" },
		{ Input = "   " :: any, Expected = "" },
		{ Input = string.rep("a", 16) :: any, Expected = string.rep("a", 16) },
		{ Input = "Mi\u{E9}mi" :: any, Expected = "Mi\u{E9}mi" },
	})("accepts $Input as $Expected", function(row)
		const name = KittenNameRules.check(row.Input)

		expect(name).toBe(row.Expected)
	end)

	it.each({
		{ Case = "a name over the limit", Input = string.rep("a", 17) :: any },
		{ Case = "a name with a line break", Input = "Mo\nchi" :: any },
		{ Case = "text that isn't valid", Input = "\255\255" :: any },
		{ Case = "something that isn't text", Input = nil :: any },
	})("refuses $Case with a reason", function(row)
		const name, problem = KittenNameRules.check(row.Input)

		expect(name).toBeNil()
		expect(typeof(problem)).toBe("string")
	end)

	it("counts a letter outside ASCII as one letter", function()
		const name = KittenNameRules.check(string.rep("\u{E9}", 16))

		expect(name).toBe(string.rep("\u{E9}", 16))
	end)
end)

--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HotbarRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HotbarRules"
)

local function everything(): boolean
	return true
end

describe("HotbarRules", function()
	it.each({
		{
			Case = "shows the eggs before anything is pinned",
			Pins = nil :: any,
			Expected = { "e1", "e2" },
		},
		{
			Case = "shows only the pins once there are some",
			Pins = { "k2", "e2" } :: any,
			Expected = { "k2", "e2" },
		},
		{ Case = "leaves it empty when everything was unpinned", Pins = {} :: any, Expected = {} },
		{
			Case = "drops a pin that no longer exists",
			Pins = { "gone", "k1" } :: any,
			Expected = { "k1" },
		},
	})("$Case", function(row)
		const shown = HotbarRules.resolve(row.Pins, { "e1", "e2" }, function(id)
			return id ~= "gone"
		end)

		expect(shown).toEqual(row.Expected)
	end)

	it("shows no more than nine", function()
		const eggs = {}
		for index = 1, 12 do
			table.insert(eggs, `e{index}`)
		end

		const shown = HotbarRules.resolve(nil, eggs, everything)

		expect(#shown).toBe(HotbarRules.SLOT_COUNT)
	end)

	it("pins to the end and unpins from the middle", function()
		const pinned, didPin = HotbarRules.toggle({ "a", "b" }, "c")
		const unpinned, didUnpin = HotbarRules.toggle({ "a", "b", "c" }, "b")

		expect(pinned).toEqual({ "a", "b", "c" })
		expect(didPin).toBe(true)
		expect(unpinned).toEqual({ "a", "c" })
		expect(didUnpin).toBe(true)
	end)

	it("refuses a pin when the hotbar is full", function()
		const full = {}
		for index = 1, HotbarRules.SLOT_COUNT do
			table.insert(full, `i{index}`)
		end

		const shown, changed = HotbarRules.toggle(full, "extra")

		expect(changed).toBe(false)
		expect(#shown).toBe(HotbarRules.SLOT_COUNT)
	end)
end)

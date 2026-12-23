--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const VisitRules =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitRules")
const VisitTypes =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitTypes")

type BoardRow = VisitTypes.BoardRow

local function row(userId: number, name: string, hearts: number, income: number): BoardRow
	return {
		UserId = userId,
		Name = name,
		PlotNumber = 1,
		Level = 1,
		Hearts = hearts,
		IncomePerSecond = income,
	}
end

local function names(rows: { BoardRow }): { string }
	const list = {}
	for _, entry in rows do
		table.insert(list, entry.Name)
	end
	return list
end

describe("VisitRules", function()
	it("starts a new cafe at level 1 and adds a level for each upgrade bought", function()
		const data = PlayerData.new()
		expect(VisitRules.getCafeLevel(data)).toBe(1)

		data.HouseCount += 2
		data.DecorLevel += 1

		expect(VisitRules.getCafeLevel(data)).toBe(4)
	end)

	it.each({
		{ Case = "never left one", Given = {}, Day = 100, Allowed = true },
		{ Case = "left one yesterday", Given = { ["7"] = 99 }, Day = 100, Allowed = true },
		{ Case = "left one today", Given = { ["7"] = 100 }, Day = 100, Allowed = false },
		{
			Case = "left one on another cafe today",
			Given = { ["8"] = 100 },
			Day = 100,
			Allowed = true,
		},
	})("allows a Heart on a cafe when the visitor has $Case", function(entry)
		expect(VisitRules.canGiveHeart(entry.Given, 7, entry.Day)).toBe(entry.Allowed)
	end)

	it("records a Heart for today and forgets older days", function()
		const record = VisitRules.recordHeart({ ["7"] = 99, ["8"] = 100 }, 9, 100)

		expect(record).toEqual({ ["8"] = 100, ["9"] = 100 })
	end)

	it("sorts by Hearts or by income, best first, with ties by name", function()
		const rows = {
			row(1, "Cleo", 5, 10),
			row(2, "Ann", 5, 30),
			row(3, "Bo", 9, 20),
		}

		expect(names(VisitRules.sortRows(rows, "Hearts"))).toEqual({ "Bo", "Ann", "Cleo" })
		expect(names(VisitRules.sortRows(rows, "Income"))).toEqual({ "Ann", "Bo", "Cleo" })
		expect(names(rows)).toEqual({ "Cleo", "Ann", "Bo" })
	end)

	it(
		"puts the owner, level and Hearts on a taken plot's sign, and says open otherwise",
		function()
			const taken = VisitRules.getSignText("Ann", 12, 34)
			const open = VisitRules.getSignText(nil, 1, 0)

			expect(taken).toContain("Ann")
			expect(taken).toContain("12")
			expect(taken).toContain("34 Hearts")
			expect(open).toContain("Open")
			expect(VisitRules.getSignText("Ann", 1, 1)).toContain("1 Heart")
			expect(VisitRules.getSignText("Ann", 1, 1)).never.toContain("1 Hearts")
		end
	)
end)

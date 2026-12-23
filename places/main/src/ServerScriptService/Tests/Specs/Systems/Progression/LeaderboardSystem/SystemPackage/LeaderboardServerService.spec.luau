--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LeaderboardServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/LeaderboardSystem/SystemPackage/LeaderboardServerService"
)

local folder: Folder
local entries: { { Name: string, Value: string } }

local function textOf(model: Model, name: string): string
	const label = model:FindFirstChild(name, true)
	return if label and label:IsA("TextLabel") then label.Text else "(missing)"
end

describe("LeaderboardServerService", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		entries = { { Name = "Ann", Value = "9 Hearts" } }
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it("stands a board up showing its title and the ranked entries", function()
		const board = LeaderboardServerService:AddBoard({
			Title = "Most Hearts",
			Position = Vector3.zero,
			GetEntries = function()
				return entries
			end,
		}, folder)

		expect(board.Parent).toBe(folder)
		expect(textOf(board, "Title")).toBe("Most Hearts")
		expect(textOf(board, "Name1")).toBe("1. Ann")
		expect(textOf(board, "Value1")).toBe("9 Hearts")
		expect(textOf(board, "Name2")).toBe("2. -")
	end)

	it("redraws the board when the entries change", function()
		const board = LeaderboardServerService:AddBoard({
			Title = "Top Income",
			Position = Vector3.zero,
			GetEntries = function()
				return entries
			end,
		}, folder)

		entries = { { Name = "Bo", Value = "30 coins/s" }, { Name = "Ann", Value = "5 coins/s" } }
		LeaderboardServerService:Refresh()

		expect(textOf(board, "Name1")).toBe("1. Bo")
		expect(textOf(board, "Name2")).toBe("2. Ann")
		expect(textOf(board, "Value2")).toBe("5 coins/s")
	end)
end)

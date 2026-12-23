--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const AnalyticsRules = require(
	"@game/ServerScriptService/Modules/Systems/Core/AnalyticsSystem/SystemPackage/AnalyticsRules"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local function newData(edit: ((PlayerData.PlayerData) -> ())?): PlayerData.PlayerData
	const data = PlayerData.new()
	if edit then
		edit(data)
	end
	return data
end

describe("AnalyticsRules", function()
	it.each({
		{
			Case = "a new player has joined",
			Expected = 1,
			Edit = function(_data: PlayerData.PlayerData) end,
		},
		{
			Case = "a player with a kitten has a first kitten",
			Expected = 2,
			Edit = function(data: PlayerData.PlayerData)
				data.Kittens["1"] = { Id = "1", BreedId = "Siamese", Job = "Resting" } :: any
			end,
		},
		{
			Case = "a player with a kitten at work has put one to work",
			Expected = 3,
			Edit = function(data: PlayerData.PlayerData)
				data.Kittens["1"] = { Id = "1", BreedId = "Siamese", Job = "Resting" } :: any
				data.Kittens["2"] = { Id = "2", BreedId = "Siamese", Job = "Working" } :: any
			end,
		},
	})("the step data proves: $Case", function(row)
		const data = newData(row.Edit)

		const step = AnalyticsRules.getStepProvedBy(data)

		expect(step).toBe(row.Expected)
	end)
end)

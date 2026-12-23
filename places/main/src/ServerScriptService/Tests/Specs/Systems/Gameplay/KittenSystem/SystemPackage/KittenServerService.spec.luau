--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenServerService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 90000

-- A fresh loaded player whose kittens are given as { id, breed, job, fluffier? } rows.
local function newPlayer(rows: { { string } }): any
	nextUserId += 1
	const data = PlayerData.new()
	for _, row in rows do
		data.Kittens[row[1]] = {
			Id = row[1],
			BreedId = row[2],
			Job = row[3] :: any,
			IsFluffier = row[4] == "Fluffier",
		}
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function kittensOf(player: any): { [string]: any }
	return (DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData).Kittens
end

local function ids(kittens: { [string]: any }): { string }
	const found = {}
	for id in kittens do
		table.insert(found, id)
	end
	table.sort(found)
	return found
end

describe("KittenServerService", function()
	it("merges three of a breed into one Fluffier kitten", function()
		const player = newPlayer({
			{ "a", "Siamese", "Resting" },
			{ "b", "Siamese", "Resting" },
			{ "c", "Siamese", "Resting" },
			{ "z", "Persian", "Resting" },
		})

		const merged = KittenServerService:MergeKittens(player, "b")

		expect(merged).toBe(true)
		expect(ids(kittensOf(player))).toEqual({ "b", "z" })
		expect(kittensOf(player).b.IsFluffier).toBe(true)
		expect(kittensOf(player).z.IsFluffier).toBe(false)
	end)

	it.each({
		{
			Case = "a different breed among the three",
			Rows = {
				{ "a", "Siamese", "Resting" },
				{ "b", "Siamese", "Resting" },
				{ "c", "Persian", "Resting" },
			},
			Kept = "a",
		},
		{
			Case = "a working kitten among the three",
			Rows = {
				{ "a", "Siamese", "Resting" },
				{ "b", "Siamese", "Resting" },
				{ "c", "Siamese", "Working" },
			},
			Kept = "a",
		},
		{
			Case = "a kitten that is already Fluffier",
			Rows = {
				{ "a", "Siamese", "Resting", "Fluffier" },
				{ "b", "Siamese", "Resting" },
				{ "c", "Siamese", "Resting" },
			},
			Kept = "a",
		},
		{
			Case = "a kitten they don't have",
			Rows = {
				{ "a", "Siamese", "Resting" },
				{ "b", "Siamese", "Resting" },
				{ "c", "Siamese", "Resting" },
			},
			Kept = "zz",
		},
		{
			Case = "something that isn't an id",
			Rows = {
				{ "a", "Siamese", "Resting" },
				{ "b", "Siamese", "Resting" },
				{ "c", "Siamese", "Resting" },
			},
			Kept = 5 :: any,
		},
	})("refuses to merge with $Case", function(row)
		const player = newPlayer(row.Rows)

		const merged = KittenServerService:MergeKittens(player, row.Kept)

		expect(merged).toBe(false)
		expect(ids(kittensOf(player))).toEqual({ "a", "b", "c" })
	end)
end)

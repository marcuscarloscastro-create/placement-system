--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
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

	describe("renaming", function()
		-- Roblox's filter can't run here: this one hides the word "heck".
		local function installFilter(filter: KittenServerService.NameFilter?)
			KittenServerService:SetNameFilter(filter or function(_player, text)
				return (string.gsub(text, "heck", "####"))
			end)
		end

		afterEach(function()
			KittenServerService:SetNameFilter(nil)
		end)

		it("gives the kitten the trimmed name and clears it with an empty one", function()
			installFilter()
			const player = newPlayer({ { "a", "Siamese", "Resting" } })

			const named, saved = KittenServerService:RenameKitten(player, "a", "  Mochi ")
			const nickname = kittensOf(player).a.Nickname
			KittenServerService:RenameKitten(player, "a", "")

			expect(named).toBe(true)
			expect(saved).toBe("Mochi")
			expect(nickname).toBe("Mochi")
			expect(kittensOf(player).a.Nickname).toBeNil()
		end)

		it.each({
			{ Case = "a name the filter would change", Name = "oh heck" :: any },
			{ Case = "a name that is too long", Name = string.rep("a", 17) :: any },
			{ Case = "something that isn't text", Name = 5 :: any },
		})("refuses $Case", function(row)
			installFilter()
			const player = newPlayer({ { "a", "Siamese", "Resting" } })

			const named = KittenServerService:RenameKitten(player, "a", row.Name)

			expect(named).toBe(false)
			expect(kittensOf(player).a.Nickname).toBeNil()
		end)

		it("refuses a name it could not check", function()
			installFilter(function()
				return nil
			end)
			const player = newPlayer({ { "a", "Siamese", "Resting" } })

			const named = KittenServerService:RenameKitten(player, "a", "Mochi")

			expect(named).toBe(false)
			expect(kittensOf(player).a.Nickname).toBeNil()
		end)

		it("sends a player's names to the filter at most once per cooldown", function()
			local checked = 0
			installFilter(function(_player, text)
				checked += 1
				return text
			end)
			const player = newPlayer({ { "a", "Siamese", "Resting" } })

			KittenServerService:RenameKitten(player, "a", "Mochi", 100)
			const tooSoon = KittenServerService:RenameKitten(player, "a", "Biscuit", 100.5)
			const later = KittenServerService:RenameKitten(
				player,
				"a",
				"Biscuit",
				100 + KittenServerService.RENAME_COOLDOWN_SECONDS
			)

			expect(tooSoon).toBe(false)
			expect(later).toBe(true)
			expect(checked).toBe(2)
			expect(kittensOf(player).a.Nickname).toBe("Biscuit")
		end)

		it("lets another player rename inside someone else's cooldown", function()
			installFilter()
			const first = newPlayer({ { "a", "Siamese", "Resting" } })
			const second = newPlayer({ { "a", "Siamese", "Resting" } })

			KittenServerService:RenameKitten(first, "a", "Mochi", 100)
			const named = KittenServerService:RenameKitten(second, "a", "Mochi", 100.1)

			expect(named).toBe(true)
		end)

		it("refuses a kitten the player doesn't have", function()
			installFilter()
			const player = newPlayer({ { "a", "Siamese", "Resting" } })

			const named = KittenServerService:RenameKitten(player, "zz", "Mochi")

			expect(named).toBe(false)
		end)
	end)
end)

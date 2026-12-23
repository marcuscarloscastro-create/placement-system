--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
)
const VisitServerService = require(
	"@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitServerService"
)
const VisitSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitSharedService"
)

const DAY = 86400
local nextUserId = 96000

type Calls = {
	Moves: { { UserId: number, PlotNumber: number } },
	Signs: { [number]: string },
	Petted: { { OwnerUserId: number, KittenId: string } },
	Notices: { { UserId: number, Text: string } },
}

local calls: Calls = { Moves = {}, Signs = {}, Petted = {}, Notices = {} }
const claimed: { any } = {}

-- A fresh loaded player who owns a cafe plot.
local function newOwner(name: string): any
	nextUserId += 1
	const player = { UserId = nextUserId, DisplayName = name }
	DataSharedService:SetData(player.UserId, PlayerData.new())
	PlotServerService:ClaimPlot(player :: any)
	table.insert(claimed, player)
	return player
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

describe("VisitServerService", function()
	beforeEach(function()
		calls = { Moves = {}, Signs = {}, Petted = {}, Notices = {} }
		VisitServerService:SetEnvironment({
			MoveToPlot = function(player, plotNumber)
				table.insert(calls.Moves, { UserId = player.UserId, PlotNumber = plotNumber })
				return true
			end,
			SetSign = function(plotNumber, text)
				calls.Signs[plotNumber] = text
			end,
			Petted = function(ownerUserId, kittenId)
				table.insert(calls.Petted, { OwnerUserId = ownerUserId, KittenId = kittenId })
			end,
			Notify = function(userId, text)
				table.insert(calls.Notices, { UserId = userId, Text = text })
			end,
		})
	end)

	afterEach(function()
		for _, player in claimed do
			PlotServerService:ReleasePlot(player)
		end
		table.clear(claimed)
	end)

	describe("GiveHeartAt", function()
		it("adds a Heart to the owner and records it for the visitor", function()
			const owner = newOwner("Ann")
			const visitor = newOwner("Ben")

			const result = VisitServerService:GiveHeartAt(visitor, owner.UserId, 20000 * DAY)

			expect(result).toBe("Given")
			expect(dataOf(owner).Hearts).toBe(1)
			expect(dataOf(visitor).HeartsGiven[tostring(owner.UserId)]).toBe(20000)
			expect(calls.Notices[1].UserId).toBe(owner.UserId)
		end)

		it("allows one Heart per cafe per day, and another the next day", function()
			const owner = newOwner("Ann")
			const visitor = newOwner("Ben")

			const first = VisitServerService:GiveHeartAt(visitor, owner.UserId, 20000 * DAY + 10)
			const second = VisitServerService:GiveHeartAt(visitor, owner.UserId, 20000 * DAY + 5000)
			const nextDay = VisitServerService:GiveHeartAt(visitor, owner.UserId, 20001 * DAY)

			expect(first).toBe("Given")
			expect(second).toBe("AlreadyGave")
			expect(nextDay).toBe("Given")
			expect(dataOf(owner).Hearts).toBe(2)
		end)

		it("refuses a Heart on the visitor's own cafe", function()
			const owner = newOwner("Ann")

			const result = VisitServerService:GiveHeartAt(owner, owner.UserId, 20000 * DAY)

			expect(result).toBe("OwnCafe")
			expect(dataOf(owner).Hearts).toBe(0)
		end)

		it("refuses a Heart on a cafe that isn't open, or an id that isn't a number", function()
			const visitor = newOwner("Ben")

			const missing = VisitServerService:GiveHeartAt(visitor, 123456789, 20000 * DAY)
			const bad = VisitServerService:GiveHeartAt(visitor, "Ann", 20000 * DAY)

			expect(missing).toBe("Unavailable")
			expect(bad).toBe("Unavailable")
			expect(next(dataOf(visitor).HeartsGiven)).toBe(nil)
		end)
	end)

	describe("VisitAt", function()
		it("moves the visitor to the owner's plot", function()
			const owner = newOwner("Ann")
			const visitor = newOwner("Ben")

			const visited = VisitServerService:VisitAt(visitor, owner.UserId, 10)

			expect(visited).toBe(true)
			expect(calls.Moves[1].UserId).toBe(visitor.UserId)
			expect(calls.Moves[1].PlotNumber).toBe(PlotServerService:GetPlotNumberOf(owner.UserId))
		end)

		it("refuses a player with no plot, and a second visit a moment later", function()
			const owner = newOwner("Ann")
			const visitor = newOwner("Ben")

			const nobody = VisitServerService:VisitAt(visitor, 123456789, 10)
			const first = VisitServerService:VisitAt(visitor, owner.UserId, 20)
			const tooSoon = VisitServerService:VisitAt(visitor, owner.UserId, 21)
			const later = VisitServerService:VisitAt(visitor, owner.UserId, 40)

			expect(nobody).toBe(false)
			expect(first).toBe(true)
			expect(tooSoon).toBe(false)
			expect(later).toBe(true)
			expect(#calls.Moves).toBe(2)
		end)
	end)

	describe("PetKittenAt", function()
		local function addKitten(owner: any, job: "Working" | "Resting")
			DataSharedService:UpdateData(owner.UserId, function(current)
				const nextData = table.clone(current)
				nextData.Kittens = table.clone(current.Kittens)
				nextData.Kittens["k1"] = { Id = "k1", BreedId = "Tabby", Job = job } :: any
				return nextData
			end)
		end

		it("tells everyone a visitor petted a working kitten", function()
			const owner = newOwner("Ann")
			const visitor = newOwner("Ben")
			addKitten(owner, "Working")

			const petted = VisitServerService:PetKittenAt(visitor, owner.UserId, "k1", 10)

			expect(petted).toBe(true)
			expect(calls.Petted[1]).toEqual({ OwnerUserId = owner.UserId, KittenId = "k1" })
		end)

		it(
			"refuses a resting kitten, a missing kitten, the owner's own pet and a rapid second pet",
			function()
				const owner = newOwner("Ann")
				const visitor = newOwner("Ben")
				addKitten(owner, "Resting")

				const resting = VisitServerService:PetKittenAt(visitor, owner.UserId, "k1", 10)
				const missing = VisitServerService:PetKittenAt(visitor, owner.UserId, "nope", 10)
				addKitten(owner, "Working")
				const own = VisitServerService:PetKittenAt(owner, owner.UserId, "k1", 10)
				const first = VisitServerService:PetKittenAt(visitor, owner.UserId, "k1", 20)
				const tooSoon = VisitServerService:PetKittenAt(visitor, owner.UserId, "k1", 20.5)

				expect(resting).toBe(false)
				expect(missing).toBe(false)
				expect(own).toBe(false)
				expect(first).toBe(true)
				expect(tooSoon).toBe(false)
				expect(#calls.Petted).toBe(1)
			end
		)
	end)

	describe("Refresh", function()
		it(
			"lists each cafe owner with level and Hearts, and writes their plot's sign with coins a second",
			function()
				const owner = newOwner("Ann")
				const visitor = newOwner("Ben")
				VisitServerService:GiveHeartAt(visitor, owner.UserId, 20000 * DAY)

				VisitServerService:Refresh()

				const board = VisitSharedService.getBoard()
				const row = board[tostring(owner.UserId)]
				expect(row ~= nil).toBe(true)
				expect((row :: any).Name).toBe("Ann")
				expect((row :: any).Hearts).toBe(1)
				expect((row :: any).Level).toBe(1)
				expect((row :: any).IncomePerSecond).toBeGreaterThan(0)
				const plotNumber = PlotServerService:GetPlotNumberOf(owner.UserId) :: number
				expect(calls.Signs[plotNumber]).toContain("Ann")
				expect(calls.Signs[plotNumber]).toContain("coins/s")
			end
		)

		it("takes a player's cafe off the board and resets the sign when they leave", function()
			const owner = newOwner("Ann")
			VisitServerService:Refresh()
			const plotNumber = PlotServerService:GetPlotNumberOf(owner.UserId) :: number

			PlotServerService:ReleasePlot(owner)
			VisitServerService:Refresh()

			expect(VisitSharedService.getBoard()[tostring(owner.UserId)]).toBe(nil)
			expect(calls.Signs[plotNumber]).toContain("Open")
		end)
	end)
end)

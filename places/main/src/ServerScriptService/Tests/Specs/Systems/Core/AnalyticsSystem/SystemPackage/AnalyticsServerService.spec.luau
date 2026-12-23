--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const AnalyticsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/AnalyticsSystem/SystemPackage/AnalyticsServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

type Step = { Step: number, Name: string }
type Economy = {
	Flow: "Source" | "Sink",
	Amount: number,
	Balance: number,
	TransactionType: string,
	ItemSku: string,
}

local nextUserId = 60000
local steps: { Step } = {}
local economy: { Economy } = {}

local function newPlayer(): any
	nextUserId += 1
	DataSharedService:SetData(nextUserId, PlayerData.new())
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

describe("AnalyticsServerService", function()
	beforeEach(function()
		steps = {}
		economy = {}
		AnalyticsServerService:SetEnvironment({
			logOnboardingStep = function(_player, step, name)
				table.insert(steps, { Step = step, Name = name })
			end,
			logEconomy = function(_player, flow, amount, balance, transactionType, itemSku)
				table.insert(economy, {
					Flow = flow,
					Amount = amount,
					Balance = balance,
					TransactionType = transactionType,
					ItemSku = itemSku,
				})
			end,
		})
	end)

	describe("funnel steps", function()
		it("logs a step once and remembers it", function()
			const player = newPlayer()

			AnalyticsServerService:ReachStep(player, 2)
			AnalyticsServerService:ReachStep(player, 2)

			expect(#steps).toBe(1)
			expect(steps[1].Step).toBe(2)
			expect(dataOf(player).FunnelStep).toBe(2)
		end)

		it("ignores a step below one already reached, and logs a skipped step as itself", function()
			const player = newPlayer()

			AnalyticsServerService:ReachStep(player, 3)
			AnalyticsServerService:ReachStep(player, 1)
			AnalyticsServerService:ReachStep(player, 4)

			expect(#steps).toBe(2)
			expect(steps[1].Step).toBe(3)
			expect(steps[2].Step).toBe(4)
		end)
	end)

	describe("coin moves", function()
		it("logs a one-off move with the balance after it", function()
			const player = newPlayer()

			AnalyticsServerService:LogCoinMove(player, {
				Flow = "Sink",
				Amount = 50,
				Balance = 150,
				TransactionType = "Shop",
				ItemSku = "Egg_Common",
				Batch = false,
			})

			expect(#economy).toBe(1)
			expect(economy[1].Flow).toBe("Sink")
			expect(economy[1].Amount).toBe(50)
			expect(economy[1].Balance).toBe(150)
			expect(economy[1].ItemSku).toBe("Egg_Common")
		end)

		it("sums batched moves of one kind into a single event when flushed", function()
			const player = newPlayer()
			local function income(amount: number, balance: number)
				AnalyticsServerService:LogCoinMove(player, {
					Flow = "Source",
					Amount = amount,
					Balance = balance,
					TransactionType = "Gameplay",
					ItemSku = "CafeIncome",
					Batch = true,
				})
			end

			income(10, 110)
			income(15, 125)
			const beforeFlush = #economy
			AnalyticsServerService:FlushBatches(player)
			AnalyticsServerService:FlushBatches(player)

			expect(beforeFlush).toBe(0)
			expect(#economy).toBe(1)
			expect(economy[1].Amount).toBe(25)
			expect(economy[1].Balance).toBe(125)
		end)
	end)
end)

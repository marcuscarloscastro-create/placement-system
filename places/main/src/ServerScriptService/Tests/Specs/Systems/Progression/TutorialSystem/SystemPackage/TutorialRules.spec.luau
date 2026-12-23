--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const TutorialRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialRules"
)

const START = 1000

local function newData(edit: ((PlayerData.PlayerData) -> ())?): PlayerData.PlayerData
	const data = PlayerData.new()
	if edit then
		edit(data)
	end
	return data
end

local function addKitten(data: PlayerData.PlayerData, job: string)
	data.Kittens["k"] = { Id = "k", BreedId = "Siamese", Job = job } :: any
end

local function placeEgg(data: PlayerData.PlayerData, edit: ((any) -> ())?)
	const placed = EggRules.placeEgg({ Id = "e", Tier = "Rare", IsStarter = true }, START)
	if edit then
		edit(placed)
	end
	data.Houses["1"] = placed
end

describe("TutorialRules", function()
	it.each({
		{
			Case = "a new player is hatching their egg",
			Expected = 1,
			Edit = function(_data: PlayerData.PlayerData) end,
		},
		{
			Case = "a player with a kitten has hatched",
			Expected = 2,
			Edit = function(data: PlayerData.PlayerData)
				addKitten(data, "Resting")
			end,
		},
		{
			Case = "a player with a working kitten has put one to work",
			Expected = 3,
			Edit = function(data: PlayerData.PlayerData)
				addKitten(data, "Working")
			end,
		},
		{
			Case = "a player who also spent coins has finished",
			Expected = TutorialRules.STEP_DONE,
			Edit = function(data: PlayerData.PlayerData)
				addKitten(data, "Working")
				data.FunnelStep = 4
			end,
		},
	})("the step data proves: $Case", function(row)
		const step = TutorialRules.getStepProvedBy(newData(row.Edit))

		expect(step).toBe(row.Expected)
	end)

	it("starts a new player at step 1 and lets a player who already has a kitten skip", function()
		const newPlayer = TutorialRules.getStartStep(newData())
		const veteran = TutorialRules.getStartStep(newData(function(data)
			addKitten(data, "Resting")
		end))

		expect(newPlayer).toBe(1)
		expect(veteran).toBe(TutorialRules.STEP_DONE)
	end)

	it.each({
		{
			Case = "an egg still warming up",
			Expected = "Warming",
			Target = "House" :: string?,
			Edit = function(data: PlayerData.PlayerData)
				placeEgg(data, nil)
			end,
			Now = START + 1,
		},
		{
			Case = "an egg that needs care",
			Expected = "NeedsCare",
			Target = "House" :: string?,
			Edit = function(data: PlayerData.PlayerData)
				placeEgg(data, function(placed)
					placed.Need = "Hungry"
				end)
			end,
			Now = START + 1,
		},
		{
			Case = "an egg that is ready",
			Expected = "Ready",
			Target = "House" :: string?,
			Edit = function(data: PlayerData.PlayerData)
				placeEgg(data, nil)
			end,
			Now = START + 1000,
		},
		{
			Case = "a kitten waiting for a job",
			Expected = "PutToWork",
			Target = nil :: string?,
			Edit = function(data: PlayerData.PlayerData)
				addKitten(data, "Resting")
			end,
			Now = START,
		},
		{
			Case = "a working kitten and no purchase yet",
			Expected = "BuyEgg",
			Target = "Shop" :: string?,
			Edit = function(data: PlayerData.PlayerData)
				addKitten(data, "Working")
			end,
			Now = START,
		},
	})("hints at what to do next: $Case", function(row)
		const data = newData(row.Edit)

		const hint = TutorialRules.getHint(data, row.Now)

		expect(hint).never.toBeNil()
		expect((hint :: any).Kind).toBe(row.Expected)
		expect((hint :: any).Target).toBe(row.Target)
	end)
end)

--!strict

const RunService = game:GetService("RunService")

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const TutorialNetwork = require("./TutorialNetwork")
const TutorialRules = require("./TutorialRules")

--[[
	What the service does outside its own data, so a spec can stand in for it.
]]
export type Environment = {
	-- Tells the player's client the tutorial is over.
	sendFinished: (player: Player, rewarded: boolean) -> (),
}

local Module = {}

local environment: Environment = {
	sendFinished = function(player, rewarded)
		TutorialNetwork.Finished:FireClient(player, rewarded)
	end,
}

-- Swaps in another environment. Only a spec does this.
function Module:SetEnvironment(replacement: Environment)
	environment = replacement
end

local function countEggs(eggs: { [string]: EggTypes.Egg? }): number
	local count = 0
	for _ in eggs do
		count += 1
	end
	return count
end

local function setStep(player: Player, step: number)
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.TutorialStep = step
		return nextData
	end)
end

-- Gives the finishing egg, unless the bag is full.
local function giveReward(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data or countEggs(data.Eggs) >= EggCatalog.MAX_EGGS then
		return
	end
	const id = DataSharedService:TakeNextId(player.UserId) :: string
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Eggs = table.clone(current.Eggs)
		nextData.Eggs[id] = { Id = id, Tier = TutorialRules.REWARD_TIER :: any } :: EggTypes.Egg
		return nextData
	end)
end

local function isInTutorial(data: { TutorialStep: number }): boolean
	return data.TutorialStep >= 1 and data.TutorialStep < TutorialRules.STEP_DONE
end

--[[
	Gives a player with no saved step their starting one. Does nothing for a
	player who already has one, so rejoining never restarts the tutorial.
]]
function Module:Begin(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data or data.TutorialStep ~= 0 then
		return
	end
	setStep(player, TutorialRules.getStartStep(data))
end

--[[
	Moves the player's saved step up to what their data shows. Reaching the
	end gives one free egg and tells their client.
]]
function Module:Refresh(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data or not isInTutorial(data) then
		return
	end
	const proved = TutorialRules.getStepProvedBy(data)
	if proved <= data.TutorialStep then
		return
	end
	setStep(player, proved)
	if proved == TutorialRules.STEP_DONE then
		giveReward(player)
		environment.sendFinished(player, true)
	end
end

-- Ends the tutorial early, with no reward.
function Module:Skip(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data or not isInTutorial(data) then
		return
	end
	setStep(player, TutorialRules.STEP_DONE)
	environment.sendFinished(player, false)
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	TutorialNetwork.Skip.OnServerEvent:Connect(function(player)
		Module:Skip(player)
	end)
end

return Module

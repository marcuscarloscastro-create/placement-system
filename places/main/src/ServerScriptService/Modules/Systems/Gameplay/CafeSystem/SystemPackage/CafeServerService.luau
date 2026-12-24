--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CafeNetwork = require("./CafeNetwork")
const CafeRules = require("./CafeRules")
const CafeSharedService = require("./CafeSharedService")
const CafeSimulation = require("./CafeSimulation")
const CafeTypes = require("./CafeTypes")
const ReplicationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationServerService"
)
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

const STEP_INTERVAL = 0.25
-- Seats a cafe opens with, before its owner's upgrades are read.
const STARTING_SEATS = 4

export type Upgrades = {
	Seats: number,
	PriceMultiplier: number,
	-- Both multiply the cafe's income and how fast customers arrive.
	DecorMultiplier: number,
}

type CafeState = CafeTypes.CafeState
type KittenJob = KittenTypes.KittenJob
type PlayerData = PlayerData.PlayerData

type OpenCafe = {
	Owner: Player,
	Simulation: CafeSimulation.Simulation,
	-- The owner's Houses table the views were last built from.
	HousesSource: { [string]: any }?,
	HouseViews: { [string]: CafeTypes.HouseView? },
	-- The owner's Kittens table the kitten looks were last built from.
	KittensSource: { [string]: any }?,
	KittenLooks: { [string]: { [string]: string }? },
	KittenFurs: { [string]: string? },
	KittenFluffy: { [string]: boolean? },
}

local Module = setmetatable({}, CafeSharedService)

const openCafes: { [number]: OpenCafe? } = {}

local upgradeProvider: (PlayerData) -> Upgrades = function(_data)
	return { Seats = STARTING_SEATS, PriceMultiplier = 1, DecorMultiplier = 1 }
end

--[[
	Sets how a player's data turns into cafe upgrades. The game's upgrade
	mediator provides it, so the cafe needn't know where upgrades live.
]]
function Module:SetUpgradeProvider(provider: (PlayerData) -> Upgrades)
	upgradeProvider = provider
end

local customerBoostProvider: () -> number = function()
	return 1
end

--[[
	Sets how much more (or less) often customers come right now, from outside
	the player's own upgrades, such as the weather. 1 means no change.
]]
function Module:SetCustomerBoostProvider(provider: () -> number)
	customerBoostProvider = provider
end

local orderServedListener: (owner: Player) -> () = function(_owner) end

--[[
	Sets what happens each time a customer is served and pays in a player's
	cafe. The game's mediators provide it, so the cafe needn't know what
	counts served customers.
]]
function Module:SetOrderServedListener(listener: (owner: Player) -> ())
	orderServedListener = listener
end

function Module.getUpgrades(data: PlayerData): Upgrades
	return upgradeProvider(data)
end

function Module.countWorking(data: PlayerData): number
	local count = 0
	for _, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" then
			count += 1
		end
	end
	return count
end

--[[
	The cuteness of each working kitten, which decides the cafe's income and
	how often customers come.
]]
function Module.getWorkingCuteness(data: PlayerData): { number }
	const cuteness = {}
	for _, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" then
			table.insert(cuteness, KittenCatalog.getCuteness(kitten.BreedId, kitten.IsFluffier))
		end
	end
	return cuteness
end

local function setJob(player: Player, kittenId: string, job: KittenJob): boolean
	return DataSharedService:UpdateData(player.UserId, function(data)
		const nextData = table.clone(data)
		nextData.Kittens = table.clone(data.Kittens)
		const kitten = table.clone(data.Kittens[kittenId] :: KittenTypes.Kitten)
		kitten.Job = job
		nextData.Kittens[kittenId] = kitten
		return nextData
	end)
end

function Module:AssignKitten(player: Player, kittenId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" then
		return false
	end
	const kitten = data.Kittens[kittenId]
	if not kitten or kitten.Job ~= "Resting" or Module.countWorking(data) >= data.CafeSpotCount then
		return false
	end
	return setJob(player, kittenId, "Working")
end

function Module:UnassignKitten(player: Player, kittenId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" then
		return false
	end
	const kitten = data.Kittens[kittenId]
	if not kitten or kitten.Job ~= "Working" then
		return false
	end
	return setJob(player, kittenId, "Resting")
end

--[[
	Pays the cafe owner for an order a kitten delivered: the price plus a tip
	that grows with the kitten's cuteness. Returns the coins paid.
]]
function Module:DeliverOrder(player: Player, kittenId: string, orderPrice: number): number
	const data = DataSharedService:GetData(player.UserId)
	const kitten = data and data.Kittens[kittenId]
	if not kitten then
		return 0
	end
	const total = orderPrice
		+ CafeRules.getTip(orderPrice, KittenCatalog.getCuteness(kitten.BreedId, kitten.IsFluffier))
	if not CurrencyServerService:AddCoins(player, total, { Reason = "Income" }) then
		return 0
	end
	return total
end

--[[
	Starts serving customers in the owner's cafe on this plot. The geometry
	gives the world positions the simulation walks between.
]]
function Module:OpenCafe(owner: Player, plotNumber: number, geometry: CafeTypes.Geometry)
	openCafes[plotNumber] = {
		Owner = owner,
		Simulation = CafeSimulation.new(geometry, STARTING_SEATS, workspace:GetServerTimeNow()),
		HouseViews = {},
		KittenLooks = {},
		KittenFurs = {},
		KittenFluffy = {},
	}
end

function Module:CloseCafe(plotNumber: number)
	openCafes[plotNumber] = nil
	Module._getSetter(plotNumber)(nil)
end

local function buildHouseViews(houses: { [string]: any }): { [string]: CafeTypes.HouseView? }
	const views = {}
	for key, placed in houses do
		views[key] = {
			Tier = placed.Tier,
			HatchAt = placed.PlacedAt + placed.HatchSeconds - placed.CareCutSeconds,
			Need = placed.Need,
		}
	end
	return views
end

local function buildKittenLooks(data: PlayerData): { [string]: { [string]: string }? }
	const looks = {}
	for id, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" and kitten.Cosmetics and next(kitten.Cosmetics) then
			looks[id] = kitten.Cosmetics
		end
	end
	return looks
end

local function buildKittenFurs(data: PlayerData): { [string]: string? }
	const furs = {}
	for id, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" and kitten.Fur then
			furs[id] = kitten.Fur
		end
	end
	return furs
end

local function buildKittenFluffy(data: PlayerData): { [string]: boolean? }
	const fluffy = {}
	for id, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" and kitten.IsFluffier then
			fluffy[id] = true
		end
	end
	return fluffy
end

local function getWorkers(data: PlayerData): { CafeSimulation.Worker }
	const workers = {}
	for _, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" then
			table.insert(workers, { Id = kitten.Id, BreedId = kitten.BreedId })
		end
	end
	return workers
end

local function stepCafe(plotNumber: number, cafe: OpenCafe, now: number)
	const data = DataSharedService:GetData(cafe.Owner.UserId)
	if not data then
		return
	end
	local totalCuteness = 0
	for _, cuteness in Module.getWorkingCuteness(data) do
		totalCuteness += cuteness
	end
	const upgrades = upgradeProvider(data)
	cafe.Simulation:SetUpgrades(
		upgrades.Seats,
		upgrades.PriceMultiplier,
		upgrades.DecorMultiplier * customerBoostProvider()
	)
	const deliveries = cafe.Simulation:Step(now, getWorkers(data), totalCuteness)
	for _, delivery in deliveries do
		const paid = Module:DeliverOrder(cafe.Owner, delivery.KittenId, delivery.OrderPrice)
		if paid > 0 then
			CafeNetwork.OrderServed:FireAllClients(plotNumber, delivery.Seat, paid)
			orderServedListener(cafe.Owner)
		end
	end

	if cafe.HousesSource ~= data.Houses then
		cafe.HousesSource = data.Houses
		cafe.HouseViews = buildHouseViews(data.Houses)
	end
	if cafe.KittensSource ~= data.Kittens then
		cafe.KittensSource = data.Kittens
		cafe.KittenLooks = buildKittenLooks(data)
		cafe.KittenFurs = buildKittenFurs(data)
		cafe.KittenFluffy = buildKittenFluffy(data)
	end
	const state: CafeState = {
		OwnerUserId = cafe.Owner.UserId,
		HouseCount = data.HouseCount,
		Houses = cafe.HouseViews,
		Customers = cafe.Simulation:GetCustomers(),
		Kittens = cafe.Simulation:GetKittens(),
		KittenLooks = cafe.KittenLooks,
		KittenFurs = cafe.KittenFurs,
		KittenFluffy = cafe.KittenFluffy,
		Look = data.CafeLook,
	}
	Module._getSetter(plotNumber)(state)
end

function Module:Init()
	CafeNetwork.AssignKitten.OnServerInvoke = function(player, kittenId)
		return Module:AssignKitten(player, kittenId)
	end
	CafeNetwork.UnassignKitten.OnServerInvoke = function(player, kittenId)
		return Module:UnassignKitten(player, kittenId)
	end
	const getters = {}
	for plotNumber = 1, Module.MAX_CAFES do
		getters[Module.getSyncKey(plotNumber)] = Module._getGetter(plotNumber)
	end
	ReplicationServerService:ShareWithEveryone(getters)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		for plotNumber, cafe in openCafes do
			if cafe and cafe.Owner.UserId == player.UserId then
				Module:CloseCafe(plotNumber)
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(STEP_INTERVAL)
			const now = workspace:GetServerTimeNow()
			for plotNumber, cafe in openCafes do
				if cafe then
					stepCafe(plotNumber, cafe, now)
				end
			end
		end
	end)
end

return Module

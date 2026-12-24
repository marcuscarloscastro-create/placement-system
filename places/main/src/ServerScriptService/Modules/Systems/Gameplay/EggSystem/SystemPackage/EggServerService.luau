--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog = require("./EggCatalog")
const EggNetwork = require("./EggNetwork")
const EggRules = require("./EggRules")
const EggTypes = require("./EggTypes")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenServerService"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

const CARE_NEEDS: { EggTypes.CareNeed } = { "Warm", "Pet", "Play", "Clean" }
const NEED_CHECK_INTERVAL = 1

type Kitten = KittenTypes.Kitten
type EggTier = EggTypes.EggTier
type Rarity = KittenTypes.Rarity

local Module = {}

const random = Random.new()
const hatchedCallbacks: { (Player, Kitten) -> () } = {}
local activeEventProvider: () -> string? = function()
	return nil
end

-- Runs after every hatch, with the new kitten.
function Module:OnKittenHatched(callback: (player: Player, kitten: Kitten) -> ())
	table.insert(hatchedCallbacks, callback)
end

--[[
	Tells the egg shop which event is on, as its id, or nil when none is.
	Limited eggs are sold only while their event is.
]]
function Module:SetEventProvider(provider: () -> string?)
	activeEventProvider = provider
end

-- The egg tier a client named, or nil when it names none.
local function toEggTier(value: unknown): EggTier?
	if typeof(value) ~= "string" or EggCatalog.Eggs[value :: any] == nil then
		return nil
	end
	return value :: any
end

-- A house number the player owns, or nil for anything else a client sends.
local function toHouseKey(player: Player, houseNumber: unknown): string?
	const data = DataSharedService:GetData(player.UserId)
	if
		not data
		or typeof(houseNumber) ~= "number"
		or houseNumber ~= math.floor(houseNumber)
		or houseNumber < 1
		or houseNumber > data.HouseCount
	then
		return nil
	end
	return tostring(houseNumber)
end

local function countEggs(eggs: { [string]: EggTypes.Egg? }): number
	local count = 0
	for _ in eggs do
		count += 1
	end
	return count
end

function Module:BuyEgg(player: Player, tier: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	const eggTier = toEggTier(tier)
	if
		not data
		or not eggTier
		or not EggRules.isForSale(eggTier :: EggTier, activeEventProvider())
		or countEggs(data.Eggs) >= EggCatalog.MAX_EGGS
	then
		return false
	end
	if
		not CurrencyServerService:TrySpend(
			player,
			EggCatalog.getEgg(eggTier :: EggTier).Price,
			{ Reason = "Egg", Item = eggTier }
		)
	then
		return false
	end
	const id = DataSharedService:TakeNextId(player.UserId) :: string
	const egg: EggTypes.Egg = { Id = id, Tier = eggTier :: EggTier }
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Eggs = table.clone(current.Eggs)
		nextData.Eggs[id] = egg
		return nextData
	end)
	return true
end

function Module:PlaceEgg(player: Player, eggId: unknown, houseNumber: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	const houseKey = toHouseKey(player, houseNumber)
	if not data or not houseKey or typeof(eggId) ~= "string" then
		return false
	end
	const egg = data.Eggs[eggId]
	if not egg or data.Houses[houseKey] then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Eggs = table.clone(current.Eggs)
		nextData.Eggs[eggId] = nil
		nextData.Houses = table.clone(current.Houses)
		nextData.Houses[houseKey] = EggRules.placeEgg(egg, os.time())
		return nextData
	end)
end

function Module:CareForEgg(player: Player, houseNumber: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	const houseKey = toHouseKey(player, houseNumber)
	if not data or not houseKey then
		return false
	end
	const placed = data.Houses[houseKey]
	if not placed or not placed.Need then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Houses = table.clone(current.Houses)
		const cared = EggRules.applyCare(placed)
		cared.NextNeedAt = os.time() + EggCatalog.SECONDS_BETWEEN_NEEDS
		nextData.Houses[houseKey] = cared
		return nextData
	end)
end

--[[
	Hatches the egg in a house once its time is up, rolling its rarity and
	breed here on the server. Returns the new kitten, or nil when the egg
	isn't ready or the player's collection is full.
]]
function Module:HatchEgg(player: Player, houseNumber: unknown): Kitten?
	const data = DataSharedService:GetData(player.UserId)
	const houseKey = toHouseKey(player, houseNumber)
	if not data or not houseKey then
		return nil
	end
	const placed = data.Houses[houseKey]
	if not placed or not EggRules.isReady(placed, os.time()) then
		return nil
	end
	if not KittenServerService:HasRoom(player) then
		return nil
	end

	const rarity = EggRules.rollRarity(placed.Tier, random:NextNumber())
	const breeds = KittenCatalog.getBreedsOfRarity(rarity :: Rarity)
	const breed = breeds[random:NextInteger(1, #breeds)]
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Houses = table.clone(current.Houses)
		nextData.Houses[houseKey] = nil
		return nextData
	end)
	const kitten = KittenServerService:AddKitten(player, breed.Id)
	if kitten then
		for _, callback in hatchedCallbacks do
			task.spawn(callback, player, kitten)
		end
	end
	return kitten
end

--[[
	Puts the first egg into house 1, once per player: later calls do nothing.
]]
function Module:GrantStarterEgg(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data or data.HasStarted then
		return
	end
	const id = DataSharedService:TakeNextId(player.UserId) :: string
	const starterEgg: EggTypes.Egg = { Id = id, Tier = "Rare", IsStarter = true }
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.HasStarted = true
		nextData.Houses = table.clone(current.Houses)
		nextData.Houses["1"] = EggRules.placeEgg(starterEgg, os.time())
		return nextData
	end)
end

-- Gives each egg whose wait is over a random care need.
local function refreshNeeds(player: Player, now: number)
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return
	end
	local isDue = false
	for _, placed in data.Houses do
		if
			placed
			and not placed.Need
			and now >= placed.NextNeedAt
			and not EggRules.isReady(placed, now)
		then
			isDue = true
		end
	end
	if not isDue then
		return
	end
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Houses = table.clone(current.Houses)
		for key, placed in current.Houses do
			if
				placed
				and not placed.Need
				and now >= placed.NextNeedAt
				and not EggRules.isReady(placed, now)
			then
				const withNeed = table.clone(placed)
				withNeed.Need = CARE_NEEDS[random:NextInteger(1, #CARE_NEEDS)]
				nextData.Houses[key] = withNeed
			end
		end
		return nextData
	end)
end

function Module:Init()
	EggNetwork.BuyEgg.OnServerInvoke = function(player, tier)
		return Module:BuyEgg(player, tier)
	end
	EggNetwork.PlaceEgg.OnServerInvoke = function(player, eggId, houseNumber)
		return Module:PlaceEgg(player, eggId, houseNumber)
	end
	EggNetwork.CareForEgg.OnServerInvoke = function(player, houseNumber)
		return Module:CareForEgg(player, houseNumber)
	end
	EggNetwork.HatchEgg.OnServerInvoke = function(player, houseNumber)
		const kitten = Module:HatchEgg(player, houseNumber)
		if kitten then
			EggNetwork.EggHatched:FireClient(player, houseNumber, kitten.BreedId, kitten.Id)
		end
		return kitten ~= nil
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			task.wait(NEED_CHECK_INTERVAL)
			const now = os.time()
			for _, player in Players:GetPlayers() do
				refreshNeeds(player, now)
			end
		end
	end)
end

return Module

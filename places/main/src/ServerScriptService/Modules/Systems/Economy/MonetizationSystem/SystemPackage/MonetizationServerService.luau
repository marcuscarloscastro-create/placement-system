--!strict

const MarketplaceService = game:GetService("MarketplaceService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const MonetizationCatalog = require("./MonetizationCatalog")
const MonetizationNetwork = require("./MonetizationNetwork")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

-- Receipts remembered per player. Roblox resends a receipt only until it is
-- granted, so a short memory is enough.
const MAX_REMEMBERED_PURCHASES = 200

type PlayerData = PlayerData.PlayerData

export type ProductGrant = {
	-- Whether this grant handles the developer product.
	Matches: (productId: number) -> boolean,
	Grant: (player: Player, productId: number) -> (),
}

--[[
	What the service does outside its own data, so a spec can stand in for it.
]]
export type Environment = {
	-- Writes the player's data to the store at once.
	saveNow: (player: Player) -> (),
}

local Module = {}

local environment: Environment = {
	saveNow = function(player)
		DataServerService:SaveNow(player)
	end,
}

-- Swaps in another environment. Only a spec does this.
function Module:SetEnvironment(replacement: Environment)
	environment = replacement
end

const productGrants: { ProductGrant } = {}

--[[
	Lets another system sell developer products it owns, such as cosmetics.
	Its grant runs once per receipt, like the built-in products.
]]
function Module:RegisterProductGrant(grant: ProductGrant)
	table.insert(productGrants, grant)
end

-- Seconds a player waits between purchase prompts.
Module.PROMPT_COOLDOWN_SECONDS = 2

-- When each player was last allowed a prompt, by os.clock().
const lastPromptAt: { [number]: number? } = {}

--[[
	Whether the player may be shown a purchase prompt now, counting it if so.
	A client can ask for a prompt as often as it likes, and each one opens a
	Roblox window over the game. `clock` is a reading of os.clock().
]]
function Module:AllowPrompt(player: Player, clock: number): boolean
	const last = lastPromptAt[player.UserId]
	if last and clock - last < Module.PROMPT_COOLDOWN_SECONDS then
		return false
	end
	lastPromptAt[player.UserId] = clock
	return true
end

-- The house each player last asked to hatch, until their purchase finishes.
-- A developer product carries no payload, so this is how a receipt finds it.
const pendingHatches: { [number]: string? } = {}

-- Adds the receipt to a copy of the data, forgetting the oldest past the cap.
local function withPurchase(data: PlayerData, purchaseId: string, now: number): PlayerData
	const nextData = table.clone(data)
	nextData.PurchaseIds = table.clone(data.PurchaseIds)
	nextData.PurchaseIds[purchaseId] = now
	local count = 0
	local oldestKey: string? = nil
	local oldestTime = math.huge
	for key, time in nextData.PurchaseIds do
		count += 1
		if time < oldestTime then
			oldestTime = time
			oldestKey = key
		end
	end
	if count > MAX_REMEMBERED_PURCHASES and oldestKey then
		nextData.PurchaseIds[oldestKey] = nil
	end
	return nextData
end

local function toHouseKey(data: PlayerData, houseNumber: unknown): string?
	if
		typeof(houseNumber) ~= "number"
		or houseNumber ~= math.floor(houseNumber)
		or houseNumber < 1
		or houseNumber > data.HouseCount
	then
		return nil
	end
	return tostring(houseNumber)
end

local function findHatchTier(productId: number): string?
	for tier, product in MonetizationCatalog.InstantHatch do
		if
			MonetizationCatalog.isConfigured(product.ProductId)
			and product.ProductId == productId
		then
			return tier
		end
	end
	return nil
end

--[[
	The developer product that would hatch the egg in a house now, or nil when
	the house has no waiting egg or the product isn't created yet.
]]
function Module:GetInstantHatchProduct(player: Player, houseNumber: unknown): number?
	const data = DataSharedService:GetData(player.UserId)
	const houseKey = data and toHouseKey(data, houseNumber)
	const placed = data and houseKey and data.Houses[houseKey]
	if not placed or EggRules.isReady(placed, os.time()) then
		return nil
	end
	const product = MonetizationCatalog.InstantHatch[placed.Tier]
	return if product and MonetizationCatalog.isConfigured(product.ProductId)
		then product.ProductId
		else nil
end

--[[
	Starts an instant hatch: remembers the house so the receipt can find it,
	and returns the product to prompt, or nil when there is nothing to buy.
]]
function Module:BeginInstantHatch(player: Player, houseNumber: unknown): number?
	const productId = Module:GetInstantHatchProduct(player, houseNumber)
	if productId then
		pendingHatches[player.UserId] = tostring(houseNumber)
	end
	return productId
end

-- The extra-house product, or nil when every house is built or it isn't created.
function Module:GetExtraHouseProduct(player: Player): number?
	const data = DataSharedService:GetData(player.UserId)
	if
		not data
		or data.HouseCount >= MonetizationCatalog.MAX_HOUSES
		or not MonetizationCatalog.isConfigured(MonetizationCatalog.ExtraHouse.ProductId)
	then
		return nil
	end
	return MonetizationCatalog.ExtraHouse.ProductId
end

-- The Bigger Nursery gamepass, or nil when owned already or not created.
function Module:GetBiggerNurseryPass(player: Player): number?
	const data = DataSharedService:GetData(player.UserId)
	if
		not data
		or data.HasBiggerNursery
		or not MonetizationCatalog.isConfigured(MonetizationCatalog.BiggerNursery.GamePassId)
	then
		return nil
	end
	return MonetizationCatalog.BiggerNursery.GamePassId
end

-- Makes the egg in a house ready, or gives a bag egg of its tier when the
-- house no longer holds one that is still waiting.
local function grantHatch(player: Player, tier: string, now: number)
	const data = DataSharedService:GetData(player.UserId) :: PlayerData
	const houseKey = pendingHatches[player.UserId]
	pendingHatches[player.UserId] = nil
	const placed = if houseKey then data.Houses[houseKey] else nil
	if houseKey and placed and placed.Tier == tier and not EggRules.isReady(placed, now) then
		DataSharedService:UpdateData(player.UserId, function(current)
			const nextData = table.clone(current)
			nextData.Houses = table.clone(current.Houses)
			const ready = table.clone(placed)
			ready.PlacedAt = now - placed.HatchSeconds
			ready.Need = nil
			nextData.Houses[houseKey] = ready
			return nextData
		end)
		return
	end
	const id = DataSharedService:TakeNextId(player.UserId) :: string
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Eggs = table.clone(current.Eggs)
		nextData.Eggs[id] = { Id = id, Tier = tier :: any } :: EggTypes.Egg
		return nextData
	end)
end

local function grantExtraHouse(player: Player)
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		if current.HouseCount < MonetizationCatalog.MAX_HOUSES then
			nextData.HouseCount = current.HouseCount + 1
		else
			nextData.Coins = current.Coins + MonetizationCatalog.EXTRA_HOUSE_FALLBACK_COINS
		end
		return nextData
	end)
end

--[[
	Grants a bought developer product once per receipt. Returns true when it
	is granted, or was granted before, and false when the player should be
	asked again later: their data isn't loaded, or the product is unknown.
]]
function Module:GrantProduct(player: Player, productId: number, purchaseId: string): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return false
	end
	if data.PurchaseIds[purchaseId] then
		return true
	end

	const hatchTier = findHatchTier(productId)
	const isExtraHouse = MonetizationCatalog.isConfigured(productId)
		and productId == MonetizationCatalog.ExtraHouse.ProductId
	local registered: ProductGrant? = nil
	if not hatchTier and not isExtraHouse then
		for _, grant in productGrants do
			if grant.Matches(productId) then
				registered = grant
				break
			end
		end
		if not registered then
			return false
		end
	end

	const now = os.time()
	-- Recorded first, so a grant that errors can't be repeated by a resend.
	DataSharedService:UpdateData(player.UserId, function(current)
		return withPurchase(current, purchaseId, now)
	end)
	if registered then
		registered.Grant(player, productId)
	elseif hatchTier then
		grantHatch(player, hatchTier, now)
	else
		grantExtraHouse(player)
	end
	return true
end

--[[
	Gives the Bigger Nursery houses once, to a player who owns the gamepass.
	Safe to call again: the bonus is recorded in their data.
]]
function Module:ApplyGamePasses(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	const passId = MonetizationCatalog.BiggerNursery.GamePassId
	if not data or data.HasBiggerNursery or not MonetizationCatalog.isConfigured(passId) then
		return
	end
	const ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)
	if not ok or not owns then
		return
	end
	DataSharedService:UpdateData(player.UserId, function(current)
		if current.HasBiggerNursery then
			return current
		end
		const nextData = table.clone(current)
		nextData.HasBiggerNursery = true
		nextData.HouseCount = math.min(
			MonetizationCatalog.MAX_HOUSES,
			current.HouseCount + MonetizationCatalog.BIGGER_NURSERY_HOUSES
		)
		return nextData
	end)
end

--[[
	Grants a bought product, then saves the player's data before telling
	Roblox it is done: once PurchaseGranted is returned the receipt is never
	sent again, so a crash before the save would lose what was paid for.
]]
function Module:ConfirmPurchase(
	player: Player,
	productId: number,
	purchaseId: string
): Enum.ProductPurchaseDecision
	if not Module:GrantProduct(player, productId, purchaseId) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	environment.saveNow(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function processReceipt(info: { [string]: any }): Enum.ProductPurchaseDecision
	const player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		-- They left before it finished; Roblox sends it again when they return.
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Module:ConfirmPurchase(player, info.ProductId, tostring(info.PurchaseId))
end

--[[
	Opens the Robux purchase prompt for a developer product. The purchase is
	granted when its receipt arrives, not here.
]]
function Module:PromptProduct(player: Player, productId: number)
	pcall(function()
		MarketplaceService:PromptProductPurchase(player, productId)
	end)
end

local function prompt(player: Player, productId: number)
	Module:PromptProduct(player, productId)
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	MonetizationNetwork.RequestInstantHatch.OnServerInvoke = function(player, houseNumber)
		if not Module:AllowPrompt(player, os.clock()) then
			return false
		end
		const productId = Module:BeginInstantHatch(player, houseNumber)
		if not productId then
			return false
		end
		prompt(player, productId)
		return true
	end
	MonetizationNetwork.RequestExtraHouse.OnServerInvoke = function(player)
		if not Module:AllowPrompt(player, os.clock()) then
			return false
		end
		const productId = Module:GetExtraHouseProduct(player)
		if not productId then
			return false
		end
		prompt(player, productId)
		return true
	end
	MonetizationNetwork.RequestBiggerNursery.OnServerInvoke = function(player)
		if not Module:AllowPrompt(player, os.clock()) then
			return false
		end
		const passId = Module:GetBiggerNurseryPass(player)
		if not passId then
			return false
		end
		pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, passId)
		end)
		return true
	end
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
		if wasPurchased and passId == MonetizationCatalog.BiggerNursery.GamePassId then
			Module:ApplyGamePasses(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		pendingHatches[player.UserId] = nil
		lastPromptAt[player.UserId] = nil
	end)
end

return Module

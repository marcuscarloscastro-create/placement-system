--!strict

const CosmeticCatalog = require("./CosmeticCatalog")
const CosmeticsNetwork = require("./CosmeticsNetwork")
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

local Module = {}

local robuxPrompter: (Player, productId: number) -> () = function(_player, _productId) end

--[[
	Sets how a Robux purchase is prompted. The game's monetization mediator
	provides it, so cosmetics needn't know how Robux are taken.
]]
function Module:SetRobuxPrompter(prompter: (Player, productId: number) -> ())
	robuxPrompter = prompter
end

-- Whether an item can be bought right now. Until the game says otherwise an
-- event item can't: it is for sale only while its event is on.
local saleGate: (item: CosmeticCatalog.Cosmetic) -> boolean = function(item)
	return item.EventId == nil
end

--[[
	Sets which items can be bought now. The game's event mediator provides it,
	so cosmetics needn't know when events run.
]]
function Module:SetSaleGate(gate: (item: CosmeticCatalog.Cosmetic) -> boolean)
	saleGate = gate
end

-- The cosmetic a developer product unlocks, or nil.
function Module:FindByProductId(productId: number): CosmeticCatalog.Cosmetic?
	if productId <= 0 then
		return nil
	end
	for _, item in CosmeticCatalog.Items do
		if item.ProductId == productId then
			return item
		end
	end
	return nil
end

--[[
	Gives the player a cosmetic. Returns false when the id is unknown or the
	player's data isn't loaded; owning it twice is fine.
]]
function Module:GrantCosmetic(player: Player, itemId: string): boolean
	if not CosmeticCatalog.getItem(itemId) then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.OwnedCosmetics = table.clone(current.OwnedCosmetics)
		nextData.OwnedCosmetics[itemId] = true
		return nextData
	end)
end

--[[
	Buys a cosmetic with coins. Returns false, changing nothing, for an
	unknown item, one that isn't sold for coins, one that isn't on sale now,
	one already owned, or too few coins.
]]
function Module:BuyCosmetic(player: Player, itemId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(itemId) ~= "string" then
		return false
	end
	const item = CosmeticCatalog.getItem(itemId)
	if not item or not item.CoinPrice or data.OwnedCosmetics[itemId] or not saleGate(item) then
		return false
	end
	if
		not CurrencyServerService:TrySpend(
			player,
			item.CoinPrice,
			{ Reason = "Cosmetic", Item = itemId }
		)
	then
		return false
	end
	return Module:GrantCosmetic(player, itemId)
end

--[[
	Opens the Robux prompt for a cosmetic. Returns false when the item isn't
	sold for Robux, is owned already, or its product isn't created yet.
]]
function Module:RequestRobuxPurchase(player: Player, itemId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(itemId) ~= "string" then
		return false
	end
	const item = CosmeticCatalog.getItem(itemId)
	if
		not item
		or not item.Robux
		or item.ProductId <= 0
		or data.OwnedCosmetics[itemId]
		or not saleGate(item)
	then
		return false
	end
	robuxPrompter(player, item.ProductId)
	return true
end

-- The item to wear in a slot: nil takes it off, a bad value is rejected.
local function toItemId(value: unknown): (boolean, string?)
	if value == nil then
		return true, nil
	end
	return typeof(value) == "string", if typeof(value) == "string" then value else nil
end

--[[
	Wears an owned kitten cosmetic in its slot, or takes the slot's item off
	when itemId is nil. Returns false for anything the player can't do.
]]
function Module:EquipKittenCosmetic(
	player: Player,
	kittenId: unknown,
	slot: unknown,
	itemId: unknown
): boolean
	const data = DataSharedService:GetData(player.UserId)
	const isValidItem, wanted = toItemId(itemId)
	if
		not data
		or typeof(kittenId) ~= "string"
		or typeof(slot) ~= "string"
		or not isValidItem
		or not data.Kittens[kittenId]
		or not CosmeticCatalog.isSlotOf("Kitten", slot)
	then
		return false
	end
	if wanted then
		const item = CosmeticCatalog.getItem(wanted)
		if
			not item
			or item.Kind ~= "Kitten"
			or item.Slot ~= slot
			or not data.OwnedCosmetics[wanted]
		then
			return false
		end
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		const kitten = table.clone(current.Kittens[kittenId] :: KittenTypes.Kitten)
		const worn: { [string]: string? } = table.clone(kitten.Cosmetics or {})
		worn[slot] = wanted
		kitten.Cosmetics = worn :: any
		nextData.Kittens[kittenId] = kitten
		return nextData
	end)
end

--[[
	Wears an owned cafe cosmetic in its slot, or takes the slot's item off
	when itemId is nil. Returns false for anything the player can't do.
]]
function Module:EquipCafeCosmetic(player: Player, slot: unknown, itemId: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	const isValidItem, wanted = toItemId(itemId)
	if
		not data
		or typeof(slot) ~= "string"
		or not isValidItem
		or not CosmeticCatalog.isSlotOf("Cafe", slot)
	then
		return false
	end
	if wanted then
		const item = CosmeticCatalog.getItem(wanted)
		if
			not item
			or item.Kind ~= "Cafe"
			or item.Slot ~= slot
			or not data.OwnedCosmetics[wanted]
		then
			return false
		end
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.CafeLook = table.clone(current.CafeLook);
		(nextData.CafeLook :: { [string]: string? })[slot] = wanted
		return nextData
	end)
end

-- The colors of a request as FurStyle colors, or nil unless every one is valid.
local function toColors(value: unknown): { Color3 }?
	if typeof(value) ~= "table" then
		return nil
	end
	const list = value :: { [unknown]: unknown }
	const count = #list
	if count < FurStyle.MIN_COLORS or count > FurStyle.MAX_COLORS then
		return nil
	end
	local keys = 0
	for _ in list do
		keys += 1
	end
	if keys ~= count then
		return nil
	end
	const colors = {}
	for index = 1, count do
		const color = FurStyle.parseColor(list[index])
		if not color then
			return nil
		end
		table.insert(colors, color)
	end
	return colors
end

--[[
	Sets the fur colors and flow speed of an Ultra Legendary kitten. Returns
	false, changing nothing, for a kitten the player doesn't have, one whose
	breed isn't Ultra Legendary, fewer than two or more than six colors, a color
	that isn't six hex digits, or an unknown speed.
]]
function Module:SetFurStyle(
	player: Player,
	kittenId: unknown,
	colors: unknown,
	speed: unknown
): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or typeof(kittenId) ~= "string" or not FurStyle.isSpeed(speed) then
		return false
	end
	const kitten = data.Kittens[kittenId]
	const breed = kitten and KittenCatalog.getBreed(kitten.BreedId)
	const parsed = toColors(colors)
	if not kitten or not breed or not parsed then
		return false
	end
	if not KittenCatalog.getRarityInfo(breed.Rarity).IsRainbow then
		return false
	end
	const encoded = FurStyle.encode({ Colors = parsed, Speed = speed :: FurStyle.Speed })
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		const updated = table.clone(current.Kittens[kittenId] :: KittenTypes.Kitten)
		updated.Fur = encoded
		nextData.Kittens[kittenId] = updated
		return nextData
	end)
end

function Module:Init()
	CosmeticsNetwork.SetFurStyle.OnServerInvoke = function(player, kittenId, colors, speed)
		return Module:SetFurStyle(player, kittenId, colors, speed)
	end
	CosmeticsNetwork.BuyCosmetic.OnServerInvoke = function(player, itemId)
		return Module:BuyCosmetic(player, itemId)
	end
	CosmeticsNetwork.BuyCosmeticWithRobux.OnServerInvoke = function(player, itemId)
		return Module:RequestRobuxPurchase(player, itemId)
	end
	CosmeticsNetwork.EquipKittenCosmetic.OnServerInvoke = function(player, kittenId, slot, itemId)
		return Module:EquipKittenCosmetic(player, kittenId, slot, itemId)
	end
	CosmeticsNetwork.EquipCafeCosmetic.OnServerInvoke = function(player, slot, itemId)
		return Module:EquipCafeCosmetic(player, slot, itemId)
	end
end

return Module

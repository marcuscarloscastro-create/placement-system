--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const CosmeticsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticsServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 70000

-- A fresh loaded player for each test, so no test sees another's data.
local function newPlayer(edit: ((PlayerData.PlayerData) -> ())?): any
	nextUserId += 1
	const data = PlayerData.new()
	data.Kittens["k1"] = { Id = "k1", BreedId = "PeachShorthair", Job = "Resting" }
	data.Coins = 1000
	if edit then
		edit(data)
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

describe("CosmeticsServerService", function()
	it("buying with coins takes the price and unlocks the item", function()
		local player = newPlayer()

		local bought = CosmeticsServerService:BuyCosmetic(player, "PartyHat")

		expect(bought).toBe(true)
		expect(dataOf(player).OwnedCosmetics["PartyHat"]).toBe(true)
		expect(dataOf(player).Coins).toBe(850)
	end)

	it.each({
		{ Case = "can't afford it", Item = "PartyHat", Coins = 10, Owned = false },
		{ Case = "owns it already", Item = "PartyHat", Coins = 1000, Owned = true },
		{ Case = "wants a Robux-only item", Item = "RoyalCrown", Coins = 1000, Owned = false },
		{ Case = "names an item that doesn't exist", Item = "Wings9", Coins = 1000, Owned = false },
		{
			Case = "wants an event item outside its event",
			Item = "FrostBeanie",
			Coins = 1000,
			Owned = false,
		},
	})("a player who $Case keeps their coins", function(row)
		local player = newPlayer(function(data)
			data.Coins = row.Coins
			if row.Owned then
				data.OwnedCosmetics[row.Item] = true
			end
		end)

		local bought = CosmeticsServerService:BuyCosmetic(player, row.Item)

		expect(bought).toBe(false)
		expect(dataOf(player).Coins).toBe(row.Coins)
	end)

	it("wears an owned item in its slot and takes it off again", function()
		local player = newPlayer(function(data)
			data.OwnedCosmetics["PartyHat"] = true
		end)

		local worn = CosmeticsServerService:EquipKittenCosmetic(player, "k1", "Hat", "PartyHat")
		local wornHat = (dataOf(player).Kittens["k1"] :: any).Cosmetics.Hat
		local removed = CosmeticsServerService:EquipKittenCosmetic(player, "k1", "Hat", nil)

		expect(worn).toBe(true)
		expect(wornHat).toBe("PartyHat")
		expect(removed).toBe(true)
		expect((dataOf(player).Kittens["k1"] :: any).Cosmetics.Hat).toBeNil()
	end)

	it.each({
		{ Case = "an item they don't own", Kitten = "k1", Slot = "Hat", Item = "Beanie" },
		{ Case = "an item in the wrong slot", Kitten = "k1", Slot = "Neck", Item = "PartyHat" },
		{ Case = "a cafe item on a kitten", Kitten = "k1", Slot = "Hat", Item = "SakuraWalls" },
		{ Case = "a kitten they don't have", Kitten = "k9", Slot = "Hat", Item = "PartyHat" },
	})("refuses $Case", function(row)
		local player = newPlayer(function(data)
			data.OwnedCosmetics["PartyHat"] = true
			data.OwnedCosmetics["SakuraWalls"] = true
		end)

		local worn =
			CosmeticsServerService:EquipKittenCosmetic(player, row.Kitten, row.Slot, row.Item)

		expect(worn).toBe(false)
		expect((dataOf(player).Kittens["k1"] :: any).Cosmetics).toBeNil()
	end)

	it("wears an owned cafe item and refuses one in the wrong slot", function()
		local player = newPlayer(function(data)
			data.OwnedCosmetics["SakuraWalls"] = true
		end)

		local worn = CosmeticsServerService:EquipCafeCosmetic(player, "Wallpaper", "SakuraWalls")
		local wrongSlot = CosmeticsServerService:EquipCafeCosmetic(player, "Floor", "SakuraWalls")

		expect(worn).toBe(true)
		expect(wrongSlot).toBe(false)
		expect(dataOf(player).CafeLook.Wallpaper).toBe("SakuraWalls")
		expect(dataOf(player).CafeLook.Floor).toBeNil()
	end)

	it("sets an Ultra Legendary kitten's fur colors and speed", function()
		local player = newPlayer(function(data)
			data.Kittens["u1"] = { Id = "u1", BreedId = "AuroraAngora", Job = "Resting" }
		end)

		local set = CosmeticsServerService:SetFurStyle(player, "u1", { "ff5a5a", "4dabf7" }, "Slow")

		expect(set).toBe(true)
		expect((dataOf(player).Kittens["u1"] :: any).Fur).toBe("Slow|ff5a5a,4dabf7")
	end)

	it.each({
		{
			Case = "a kitten that isn't Ultra Legendary",
			Kitten = "k1",
			Colors = { "ff5a5a", "4dabf7" },
			Speed = "Slow",
		},
		{
			Case = "a kitten they don't have",
			Kitten = "u9",
			Colors = { "ff5a5a", "4dabf7" },
			Speed = "Slow",
		},
		{ Case = "one color", Kitten = "u1", Colors = { "ff5a5a" }, Speed = "Slow" },
		{
			Case = "a color that isn't hex",
			Kitten = "u1",
			Colors = { "ff5a5a", "red" },
			Speed = "Slow",
		},
		{
			Case = "an unknown speed",
			Kitten = "u1",
			Colors = { "ff5a5a", "4dabf7" },
			Speed = "Warp",
		},
		{
			Case = "colors that aren't a list",
			Kitten = "u1",
			Colors = { A = "ff5a5a", B = "4dabf7" },
			Speed = "Slow",
		},
	})("refuses a fur style for $Case", function(row)
		local player = newPlayer(function(data)
			data.Kittens["u1"] = { Id = "u1", BreedId = "AuroraAngora", Job = "Resting" }
		end)

		local set = CosmeticsServerService:SetFurStyle(player, row.Kitten, row.Colors, row.Speed)

		expect(set).toBe(false)
		expect((dataOf(player).Kittens["u1"] :: any).Fur).toBeNil()
		expect((dataOf(player).Kittens["k1"] :: any).Fur).toBeNil()
	end)

	it("sells an event item while its event is on", function()
		local player = newPlayer()
		CosmeticsServerService:SetSaleGate(function()
			return true
		end)

		local bought = CosmeticsServerService:BuyCosmetic(player, "FrostBeanie")
		-- Back to the default, where event items aren't for sale.
		CosmeticsServerService:SetSaleGate(function(item)
			return item.EventId == nil
		end)

		expect(bought).toBe(true)
		expect(dataOf(player).OwnedCosmetics["FrostBeanie"]).toBe(true)
		expect(dataOf(player).Coins).toBe(750)
	end)

	it("lets a player wear an event item they own after the event", function()
		local player = newPlayer(function(data)
			data.OwnedCosmetics["FrostBeanie"] = true
		end)

		local worn = CosmeticsServerService:EquipKittenCosmetic(player, "k1", "Hat", "FrostBeanie")

		expect(worn).toBe(true)
		expect((dataOf(player).Kittens["k1"] :: any).Cosmetics.Hat).toBe("FrostBeanie")
	end)

	it("opens a Robux prompt only once an item's product exists", function()
		local player = newPlayer()
		local prompted: { number } = {}
		CosmeticsServerService:SetRobuxPrompter(function(_player, productId)
			table.insert(prompted, productId)
		end)
		local crown = CosmeticCatalog.getItem("RoyalCrown") :: CosmeticCatalog.Cosmetic

		local originalProductId = crown.ProductId

		local notCreated = CosmeticsServerService:RequestRobuxPurchase(player, "RoyalCrown")
		crown.ProductId = 4242
		local created = CosmeticsServerService:RequestRobuxPurchase(player, "RoyalCrown")
		local found = CosmeticsServerService:FindByProductId(4242)
		-- The catalog is shared by the rest of this file's tests.
		crown.ProductId = originalProductId

		expect(notCreated).toBe(false)
		expect(created).toBe(true)
		expect(prompted).toEqual({ 4242 })
		expect(found).toBe(crown)
	end)
end)

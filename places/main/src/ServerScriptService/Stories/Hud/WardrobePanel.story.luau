--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const EventGoalCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalCatalog"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)
const EventGoalStrip =
	require("@game/ServerScriptService/Modules/Interface/Components/EventGoalStrip")
const WardrobePanel =
	require("@game/ServerScriptService/Modules/Interface/Components/WardrobePanel")

-- The first kitten of each rarity, so a renamed breed can't empty the choice.
const REWARD_TEXT = { "200 coins", "400 coins", "Rare egg", "800 coins", "Snow Crown" }

const BREEDS = {}
for index = 1, #KittenCatalog.Rarities do
	const breeds = KittenCatalog.getBreedsOfRarity(KittenCatalog.Rarities[index])
	if breeds[1] then
		table.insert(BREEDS, breeds[1].Id)
	end
end

const CONTROLS = {
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Below an item's price, its button shows how much is missing.
			Coins = UILabs.Ordered(UILabs.Slider(400, 0, 5000, 50), 1),
			-- Empty means no kitten is picked, so kitten items can't be worn.
			KittenName = UILabs.Ordered("Siamese", 2),
			-- The breed the preview turns; the name above is only the note.
			Breed = UILabs.Ordered(UILabs.Choose(BREEDS), 6),
			-- Every other item is shown as bought, and every third one as worn.
			OwnsItems = UILabs.Ordered(true, 3),
			-- Before the products are created in the Dashboard, they read "Coming soon".
			HasRobuxProducts = UILabs.Ordered(false, 4),
			-- On the Fur tab, an Ultra Legendary kitten shows the color editor.
			HasUltraKitten = UILabs.Ordered(true, 5),
		}),
		1
	),
	Event = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Adds the Snow Day tab, which lists the event items.
			IsActive = UILabs.Ordered(true, 1),
			-- Off shows the week after it ends: no shop, only the goal rewards.
			IsOn = UILabs.Ordered(true, 2),
			-- The tab's note counts these down.
			DaysLeft = UILabs.Ordered(UILabs.Slider(14, 1, 14, 1), 3),
			-- Customers served; the goal's milestones are 50, 150, 400, 800, 1500.
			Served = UILabs.Ordered(UILabs.Slider(120, 0, 1600, 10), 4),
			-- Milestones already claimed, from the first.
			Claimed = UILabs.Ordered(UILabs.Slider(1, 0, 5, 1), 5),
			-- Full means an egg reward can't be claimed.
			IsBagFull = UILabs.Ordered(false, 6),
		}),
		2
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		3
	),
}

type StoryProps = {
	controls: {
		Player: {
			Coins: () -> number,
			KittenName: () -> string,
			OwnsItems: () -> boolean,
			HasRobuxProducts: () -> boolean,
			HasUltraKitten: () -> boolean,
			Breed: () -> string,
		},
		Event: {
			IsActive: () -> boolean,
			IsOn: () -> boolean,
			DaysLeft: () -> number,
			Served: () -> number,
			Claimed: () -> number,
			IsBagFull: () -> boolean,
		},
		Preview: {
			Width: () -> number,
			Height: () -> number,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	return WardrobePanel({
		Rows = function()
			const rows: { WardrobePanel.Row } = {}
			for index, item in CosmeticCatalog.Items do
				const owns = controls.Player.OwnsItems() and index % 2 == 0
				if item.RewardOfEvent and not owns then
					continue
				end
				table.insert(rows, {
					Id = item.Id,
					Name = item.DisplayName,
					Kind = item.Kind,
					Slot = item.Slot,
					Swatch = item.Color,
					State = if owns and index % 3 == 0
						then "Worn"
						elseif owns then "Owned"
						else "Locked",
					CoinPrice = item.CoinPrice,
					Robux = item.Robux,
					RobuxReason = if item.Robux and not controls.Player.HasRobuxProducts()
						then "Coming soon"
						else nil,
				})
			end
			return rows
		end,
		Event = function()
			if not controls.Event.IsActive() then
				return nil
			end
			return {
				Id = "SnowDay",
				Name = "Snow Day",
				IsOn = controls.Event.IsOn(),
				DaysLeft = controls.Event.DaysLeft(),
			}
		end,
		Goal = function()
			const served = controls.Event.Served()
			const claimed = controls.Event.Claimed()
			const chips: { EventGoalStrip.Chip } = {}
			local block: string? = nil
			for index, milestone in EventGoalCatalog.getMilestones("SnowDay") do
				const state: EventGoalStrip.ChipState = if index <= claimed
					then "Claimed"
					elseif served >= milestone.Customers then "Ready"
					else "Locked"
				table.insert(chips, {
					Customers = milestone.Customers,
					Reward = REWARD_TEXT[index],
					State = state,
				})
				if
					state == "Ready"
					and milestone.Reward.Kind == "Egg"
					and controls.Event.IsBagFull()
				then
					block = "Your bag is full of eggs"
				end
			end
			return { Name = "Snow Day", Served = served, Chips = chips, Block = block }
		end,
		OnClaim = function(milestone)
			print(`Claim milestone {milestone}`)
		end,
		OnEventTabOpened = function(eventId)
			print(`Opened the {eventId} tab`)
		end,
		Coins = controls.Player.Coins,
		KittenName = function()
			const name = controls.Player.KittenName()
			return if name == "" then nil else name
		end,
		Kitten = function()
			const name = controls.Player.KittenName()
			if name == "" then
				return nil
			end
			const breedId = controls.Player.Breed()
			return { Key = breedId, Model = KittenModels.get(breedId), Name = name }
		end,
		-- Two items worn, so the previews open dressed.
		KittenWorn = function()
			return { Hat = "PartyHat", Neck = "RedBow" }
		end,
		CafeLook = function()
			return { Wallpaper = "SakuraWalls", Sign = "GoldSign" }
		end,
		CafeName = function()
			return "Ann's Cafe"
		end,
		OnBuy = function(itemId)
			print(`Buy {itemId}`)
		end,
		OnBuyRobux = function(itemId)
			print(`Buy {itemId} with Robux`)
		end,
		OnWear = function(itemId)
			print(`Wear {itemId}`)
		end,
		OnTakeOff = function(itemId)
			print(`Take off {itemId}`)
		end,
		FurKitten = function()
			return if controls.Player.HasUltraKitten()
				then { Id = "u1", Name = "Aurora Angora" }
				else nil
		end,
		FurStyleOf = function()
			return FurStyle.getDefault()
		end,
		OnApplyFur = function(kittenId, colors, speed)
			print(`Fur of {kittenId}: {table.concat(colors, ",")} at {speed}`)
		end,
		OnClose = function()
			print("Close")
		end,
		Viewport = function()
			return Vector2.new(controls.Preview.Width(), controls.Preview.Height())
		end,
	})
end

return {
	summary = "The wardrobe: kitten and cafe cosmetics to buy, wear, and take off.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

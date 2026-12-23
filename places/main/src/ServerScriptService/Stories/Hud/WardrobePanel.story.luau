--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)
const WardrobePanel =
	require("@game/ServerScriptService/Modules/Interface/Components/WardrobePanel")

const CONTROLS = {
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Below an item's price, its button shows how much is missing.
			Coins = UILabs.Ordered(UILabs.Slider(400, 0, 5000, 50), 1),
			-- Empty means no kitten is picked, so kitten items can't be worn.
			KittenName = UILabs.Ordered("Siamese", 2),
			-- Every other item is shown as bought, and every third one as worn.
			OwnsItems = UILabs.Ordered(true, 3),
			-- Before the products are created in the Dashboard, they read "Coming soon".
			HasRobuxProducts = UILabs.Ordered(false, 4),
			-- On the Fur tab, an Ultra Legendary kitten shows the color editor.
			HasUltraKitten = UILabs.Ordered(true, 5),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		2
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
		Coins = controls.Player.Coins,
		KittenName = function()
			const name = controls.Player.KittenName()
			return if name == "" then nil else name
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

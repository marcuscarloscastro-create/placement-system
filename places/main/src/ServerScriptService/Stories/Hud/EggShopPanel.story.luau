--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggShopPanel = require("@game/ServerScriptService/Modules/Interface/Components/EggShopPanel")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)

const CONTROLS = {
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Below an egg's price, its Buy button shows how much is missing.
			Coins = UILabs.Ordered(UILabs.Slider(2000, 0, 120000, 100), 1),
			IsBagFull = UILabs.Ordered(false, 2),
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
	const eggs = {}
	for index = 1, #KittenCatalog.Rarities do
		const tier: KittenTypes.Rarity = KittenCatalog.Rarities[index]
		const egg = EggCatalog.getEgg(tier)
		table.insert(eggs, {
			Tier = tier :: string,
			Name = egg.DisplayName,
			Price = egg.Price,
			HatchSeconds = egg.HatchSeconds,
			Color = KittenCatalog.getRarityInfo(tier).Color,
			Model = EggTypes.Eggs:FindFirstChild(tier) :: Model?,
			Odds = "85% Rare, 15% Epic",
		})
	end

	return EggShopPanel({
		Eggs = eggs,
		Coins = controls.Player.Coins,
		IsBagFull = controls.Player.IsBagFull,
		OnBuy = function(tier)
			print(`Buy {tier}`)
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
	summary = "The egg shop, with each egg's price, hatch time, and odds.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

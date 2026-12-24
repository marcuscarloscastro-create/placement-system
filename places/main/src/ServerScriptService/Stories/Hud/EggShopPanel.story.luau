--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggShopPanel = require("@game/ServerScriptService/Modules/Interface/Components/EggShopPanel")
const EggModels =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggModels")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)

const CONTROLS = {
	Shop = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Changing either starts the story over.
			ShowLimitedEgg = UILabs.Ordered(true, 1),
			DaysLeft = UILabs.Ordered(UILabs.Slider(5, 1, 14, 1), 2),
		}),
		1
	),
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Below an egg's price, its Buy button shows how much is missing.
			Coins = UILabs.Ordered(UILabs.Slider(2000, 0, 120000, 100), 1),
			IsBagFull = UILabs.Ordered(false, 2),
		}),
		2
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
			ReducedMotion = UILabs.Ordered(false, 3),
		}),
		3
	),
}

type StoryProps = {
	controls: {
		Shop: {
			ShowLimitedEgg: () -> boolean,
			DaysLeft: () -> number,
		},
		Player: {
			Coins: () -> number,
			IsBagFull: () -> boolean,
		},
		Preview: {
			Width: () -> number,
			Height: () -> number,
			ReducedMotion: () -> boolean,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	local function card(tier: EggTypes.EggTier, limited: string?): EggShopPanel.EggCard
		const egg = EggCatalog.getEgg(tier)
		const groups = {}
		for _, entry in egg.Odds do
			const info = KittenCatalog.getRarityInfo(entry.Rarity)
			const kittens = {}
			for _, breed in KittenCatalog.getBreedsOfRarity(entry.Rarity) do
				table.insert(kittens, {
					Id = breed.Id,
					Name = breed.DisplayName,
					Model = KittenModels.get(breed.Id),
				})
			end
			table.insert(groups, {
				RarityName = info.DisplayName,
				Color = info.Color,
				Percent = math.round(entry.Chance * 100),
				Kittens = kittens,
			})
		end
		return {
			Tier = tier :: string,
			Name = egg.DisplayName,
			Price = egg.Price,
			HatchSeconds = egg.HatchSeconds,
			Color = KittenCatalog.getRarityInfo(EggCatalog.getLook(tier)).Color,
			Model = EggModels.get(tier),
			Groups = groups,
			Limited = limited,
		}
	end

	const eggs: { EggShopPanel.EggCard } = {}
	if controls.Shop.ShowLimitedEgg() then
		const days = controls.Shop.DaysLeft()
		table.insert(
			eggs,
			card("Snowflake", `Limited\n{days} {if days == 1 then "day" else "days"} left`)
		)
	end
	for index = 1, #KittenCatalog.Rarities do
		const tier: KittenTypes.Rarity = KittenCatalog.Rarities[index]
		table.insert(eggs, card(tier, nil))
	end

	return EggShopPanel({
		Eggs = eggs,
		ReducedMotion = controls.Preview.ReducedMotion(),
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
	summary = "The egg shop: each egg's price and odds, and a page with every kitten it can hatch.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

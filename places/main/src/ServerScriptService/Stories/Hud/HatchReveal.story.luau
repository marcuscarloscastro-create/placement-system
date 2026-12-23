--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const HatchReveal = require("@game/ServerScriptService/Modules/Interface/Components/HatchReveal")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

const indexes = Vide.indexes
const source = Vide.source

const CONTROLS = {
	-- Changing either control replays the hatch.
	Rarity = UILabs.Ordered(UILabs.Choose(KittenCatalog.Rarities), 1),
	ReducedMotion = UILabs.Ordered(false, 2),
}

type StoryProps = {
	controls: {
		Rarity: () -> KittenTypes.Rarity,
		ReducedMotion: () -> boolean,
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	-- Bumped by "Yay!" so the reveal plays again.
	const replays = source(0)

	-- A new key each time builds a fresh reveal, so its timeline starts over.
	return indexes(function()
		return { [`{controls.Rarity()}|{controls.ReducedMotion()}|{replays()}`] = true }
	end, function()
		const rarity: KittenTypes.Rarity = controls.Rarity()
		const info = KittenCatalog.getRarityInfo(rarity)
		const breed = KittenCatalog.getBreedsOfRarity(rarity)[1]
		return HatchReveal({
			Reveal = {
				BreedName = if breed then breed.DisplayName else "Kitten",
				RarityName = info.DisplayName,
				Tier = table.find(KittenCatalog.Rarities, rarity) or 1,
				Color = info.Color,
				KittenModel = if breed then KittenModels.get(breed.Id) else nil,
				EggModel = EggTypes.Eggs:FindFirstChild(rarity) :: Model?,
				Cuteness = info.Cuteness,
				WorkSpeed = info.WorkSpeed,
			},
			ReducedMotion = controls.ReducedMotion(),
			OnClose = function()
				replays(replays() + 1)
			end,
		})
	end)
end

return {
	summary = "The hatch moment, bigger for rarer kittens. Press Yay! to replay.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

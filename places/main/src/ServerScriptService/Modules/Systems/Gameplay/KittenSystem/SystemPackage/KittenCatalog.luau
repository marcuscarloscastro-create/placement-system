--!strict

const KittenTypes = require("./KittenTypes")

type Breed = KittenTypes.Breed
type Rarity = KittenTypes.Rarity
type RarityInfo = KittenTypes.RarityInfo

const RARITY_INFO: { [Rarity]: RarityInfo } = {
	Common = {
		DisplayName = "Common",
		Cuteness = 1,
		WorkSpeed = 1,
		Color = Color3.fromRGB(196, 196, 196),
		IsRainbow = false,
	},
	Uncommon = {
		DisplayName = "Uncommon",
		Cuteness = 2,
		WorkSpeed = 1.15,
		Color = Color3.fromRGB(110, 220, 120),
		IsRainbow = false,
	},
	Rare = {
		DisplayName = "Rare",
		Cuteness = 4,
		WorkSpeed = 1.3,
		Color = Color3.fromRGB(90, 170, 255),
		IsRainbow = false,
	},
	Epic = {
		DisplayName = "Epic",
		Cuteness = 8,
		WorkSpeed = 1.5,
		Color = Color3.fromRGB(185, 110, 255),
		IsRainbow = false,
	},
	Legendary = {
		DisplayName = "Legendary",
		Cuteness = 16,
		WorkSpeed = 1.75,
		Color = Color3.fromRGB(255, 200, 60),
		IsRainbow = false,
	},
	UltraLegendary = {
		DisplayName = "Ultra Legendary",
		Cuteness = 32,
		WorkSpeed = 2,
		Color = Color3.fromRGB(255, 120, 200),
		IsRainbow = true,
	},
}

local Module = {}

-- Lowest to highest: eggs and odds step through rarities in this order.
Module.Rarities = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"UltraLegendary",
} :: { Rarity }

Module.Breeds = {
	{ Id = "DomesticLonghair", DisplayName = "Domestic Longhair", Rarity = "Common" },
	{ Id = "AmericanShorthair", DisplayName = "American Shorthair", Rarity = "Common" },
	{ Id = "ExoticShorthair", DisplayName = "Exotic Shorthair", Rarity = "Common" },
	{ Id = "Persian", DisplayName = "Persian", Rarity = "Uncommon" },
	{ Id = "ScottishFold", DisplayName = "Scottish Fold", Rarity = "Uncommon" },
	{ Id = "Munchkin", DisplayName = "Munchkin", Rarity = "Uncommon" },
	{ Id = "Siamese", DisplayName = "Siamese", Rarity = "Rare" },
	{ Id = "Ragdoll", DisplayName = "Ragdoll", Rarity = "Rare" },
	{ Id = "Birman", DisplayName = "Birman", Rarity = "Rare" },
	{ Id = "MaineCoon", DisplayName = "Maine Coon", Rarity = "Epic" },
	{ Id = "NorwegianForest", DisplayName = "Norwegian Forest Cat", Rarity = "Epic" },
	{ Id = "Siberian", DisplayName = "Siberian", Rarity = "Epic" },
	{ Id = "Pebble", DisplayName = "Pebble", Rarity = "Legendary" },
	{ Id = "Pumpkin", DisplayName = "Pumpkin", Rarity = "Legendary" },
	{ Id = "Stardust", DisplayName = "Stardust", Rarity = "Legendary" },
	{ Id = "Biscuit", DisplayName = "Biscuit", Rarity = "Legendary" },
	{ Id = "AuroraAngora", DisplayName = "Aurora Angora", Rarity = "UltraLegendary" },
	{
		Id = "CelestialRagamuffin",
		DisplayName = "Celestial Ragamuffin",
		Rarity = "UltraLegendary",
	},
	{ Id = "PeachShorthair", DisplayName = "Peach Shorthair", Rarity = "Common" },
	{ Id = "MintLonghair", DisplayName = "Mint Longhair", Rarity = "Common" },
	{ Id = "LilacExotic", DisplayName = "Lilac Exotic", Rarity = "Common" },
	{ Id = "RosePersian", DisplayName = "Rose Persian", Rarity = "Uncommon" },
	{ Id = "SageFold", DisplayName = "Sage Fold", Rarity = "Uncommon" },
	{ Id = "LemonMunchkin", DisplayName = "Lemon Munchkin", Rarity = "Uncommon" },
	{ Id = "LavenderRagdoll", DisplayName = "Lavender Ragdoll", Rarity = "Rare" },
	{ Id = "CoralBirman", DisplayName = "Coral Birman", Rarity = "Rare" },
	{ Id = "TealSiamese", DisplayName = "Teal Siamese", Rarity = "Rare" },
	{ Id = "VioletMaineCoon", DisplayName = "Violet Maine Coon", Rarity = "Epic" },
	{ Id = "TealNorwegian", DisplayName = "Teal Norwegian Forest", Rarity = "Epic" },
	{ Id = "RubySiberian", DisplayName = "Ruby Siberian", Rarity = "Epic" },
	{ Id = "BlueberryPumpkin", DisplayName = "Blueberry Pumpkin", Rarity = "Legendary" },
	{ Id = "CometStardust", DisplayName = "Comet Stardust", Rarity = "Legendary" },
	{ Id = "BerryBiscuit", DisplayName = "Berry Biscuit", Rarity = "Legendary" },
	{ Id = "PrismMaineCoon", DisplayName = "Prism Maine Coon", Rarity = "UltraLegendary" },
	{ Id = "OpalPersian", DisplayName = "Opal Persian", Rarity = "UltraLegendary" },
	{ Id = "SpectrumFold", DisplayName = "Spectrum Fold", Rarity = "UltraLegendary" },
} :: { Breed }

const breedsById: { [string]: Breed? } = {}
const breedsByRarity: { [Rarity]: { Breed }? } = {}
for _, breed in Module.Breeds do
	breedsById[breed.Id] = breed
	const list = breedsByRarity[breed.Rarity] or {}
	table.insert(list, breed)
	breedsByRarity[breed.Rarity] = list
end

function Module.getRarityInfo(rarity: Rarity): RarityInfo
	return RARITY_INFO[rarity]
end

function Module.getBreed(breedId: string): Breed?
	return breedsById[breedId]
end

function Module.getBreedsOfRarity(rarity: Rarity): { Breed }
	return breedsByRarity[rarity] or {}
end

-- What merging three of a kitten makes its cuteness count as.
Module.FLUFFIER_CUTENESS_MULTIPLIER = 1.5

--[[
	The cuteness a kitten of this breed adds to a cafe; a Fluffier one adds
	half as much again. An unknown breed (one renamed or removed since a save
	was written) counts as 0.
]]
function Module.getCuteness(breedId: string, isFluffier: boolean?): number
	const breed = breedsById[breedId]
	if not breed then
		return 0
	end
	const cuteness = RARITY_INFO[breed.Rarity].Cuteness
	return if isFluffier then cuteness * Module.FLUFFIER_CUTENESS_MULTIPLIER else cuteness
end

function Module.getWorkSpeed(breedId: string): number
	const breed = breedsById[breedId]
	if not breed then
		return 1
	end
	return RARITY_INFO[breed.Rarity].WorkSpeed
end

return Module

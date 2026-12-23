--!strict

export type Rarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "UltraLegendary"

export type KittenJob = "Resting" | "Working" | "Following"

export type Breed = {
	Id: string,
	DisplayName: string,
	Rarity: Rarity,
}

export type RarityInfo = {
	DisplayName: string,
	Cuteness: number,
	-- Multiplier on walking and order-grabbing speed in the cafe.
	WorkSpeed: number,
	Color: Color3,
	-- Kittens of this rarity glow with flowing rainbow colors.
	IsRainbow: boolean,
}

export type Variant = {
	-- The breed whose meshes this one reuses.
	BaseId: string,
	-- Image asset ids by MeshPart name.
	Textures: { [string]: number },
}

export type Kitten = {
	Id: string,
	BreedId: string,
	Job: KittenJob,
	-- The cosmetic worn in each kitten slot, by slot name.
	Cosmetics: { [string]: string }?,
	-- An Ultra Legendary kitten's fur style, encoded by FurStyle; nil is the
	-- default rainbow.
	Fur: string?,
	-- Made by merging three of the same kitten: bigger, and cuter.
	IsFluffier: boolean?,
	-- The name the player gave it, already filtered; nil shows the breed's name.
	Nickname: string?,
}

local Module = {}

-- One model per breed, named by breed id, 2.2 studs tall with its pivot at
-- its feet and its face toward -Z.
Module.Models = script.Models :: Folder

return Module

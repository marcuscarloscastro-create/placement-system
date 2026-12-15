--!strict

export type Rarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "UltraLegendary"

export type KittenJob = "Resting" | "Working"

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
}

export type Kitten = {
	Id: string,
	BreedId: string,
	Job: KittenJob,
}

local Module = {}

-- One model per breed, named by breed id, 2.2 studs tall with its pivot at
-- its feet and its face toward -Z.
Module.Models = script.Models :: Folder

return Module

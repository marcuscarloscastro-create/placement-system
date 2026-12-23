--!strict

const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

-- World positions a cafe runs on, read from its plot's parts.
export type Geometry = {
	Door: Vector3,
	-- Just inside the door, so customers walk through the doorway.
	Entrance: Vector3?,
	Counter: Vector3,
	Seats: { Vector3 },
	KittenSpots: { Vector3 },
}

export type CustomerState = "Arriving" | "Waiting" | "Eating" | "Leaving"

-- Times are server seconds from workspace:GetServerTimeNow(). A state ends
-- at Until; StartedAt and Until let clients place a walker between its two
-- end points.
export type Customer = {
	Look: number,
	Seat: number,
	State: CustomerState,
	StartedAt: number,
	Until: number,
	OrderPrice: number,
}

export type KittenTaskState = "Idle" | "ToCounter" | "Preparing" | "ToCustomer" | "Returning"

export type KittenTask = {
	BreedId: string,
	Spot: number,
	State: KittenTaskState,
	StartedAt: number,
	Until: number,
	-- The customer being served, as a key of CafeState.Customers.
	CustomerId: string?,
}

export type HouseView = {
	Tier: KittenTypes.Rarity,
	-- Unix seconds when the egg can hatch.
	HatchAt: number,
	Need: EggTypes.CareNeed?,
}

-- What every player sees of one cafe plot.
export type CafeState = {
	OwnerUserId: number,
	HouseCount: number,
	Houses: { [string]: HouseView? },
	Customers: { [string]: Customer? },
	Kittens: { [string]: KittenTask? },
	-- The cosmetic each working kitten wears in each slot, by kitten id.
	KittenLooks: { [string]: { [string]: string }? },
	-- The encoded fur style of each working kitten that has its own, by kitten id.
	KittenFurs: { [string]: string? },
	-- Which working kittens are Fluffier, by kitten id.
	KittenFluffy: { [string]: boolean? },
	-- The cafe cosmetic worn in each cafe slot.
	Look: { [string]: string },
}

local Module = {}

Module.OrderTray = script.OrderTray :: Model

-- Indexed by Customer.Look. Pivots sit at the feet, faces toward -Z.
Module.CustomerLooks = {
	script.Customers.Beanie :: Model,
	script.Customers.Overalls :: Model,
	script.Customers.Cardigan :: Model,
}

return Module

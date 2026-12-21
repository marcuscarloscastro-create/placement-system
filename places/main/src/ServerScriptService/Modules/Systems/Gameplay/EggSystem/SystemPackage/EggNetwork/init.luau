--!strict

local Module = {}

Module.BuyEgg = script.BuyEgg :: RemoteFunction
Module.PlaceEgg = script.PlaceEgg :: RemoteFunction
Module.CareForEgg = script.CareForEgg :: RemoteFunction
Module.HatchEgg = script.HatchEgg :: RemoteFunction
-- Server to the hatching player: (houseNumber, breedId), for the reveal.
Module.EggHatched = script.EggHatched :: RemoteEvent

return Module

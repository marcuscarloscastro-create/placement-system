--!strict

local Module = {}

-- Client to server, each returning whether a purchase prompt opened.
-- (houseNumber) asks to hatch the egg in that house now.
Module.RequestInstantHatch = script.RequestInstantHatch :: RemoteFunction
Module.RequestExtraHouse = script.RequestExtraHouse :: RemoteFunction
Module.RequestBiggerNursery = script.RequestBiggerNursery :: RemoteFunction

return Module

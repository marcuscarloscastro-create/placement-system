--!strict

local Module = {}

-- Client to server: (ownerUserId). Teleports the player to that cafe's plot.
-- Returns whether it did.
Module.VisitPlayer = script.VisitPlayer :: RemoteFunction
-- Client to server: (ownerUserId). Leaves a Heart on that cafe. Returns a
-- HeartResult.
Module.GiveHeart = script.GiveHeart :: RemoteFunction
-- Client to server: (ownerUserId, kittenId). Pets a working kitten in that
-- cafe. Returns whether it did.
Module.PetKitten = script.PetKitten :: RemoteFunction

-- Server to everyone: (ownerUserId, kittenId). A visitor petted this kitten.
Module.Petted = script.Petted :: RemoteEvent
-- Server to a player: (text). Something to tell them, such as a new Heart.
Module.Notice = script.Notice :: RemoteEvent

return Module

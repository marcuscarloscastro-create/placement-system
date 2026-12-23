--!strict

local Module = {}

-- Client to server; returns whether it worked.
-- (kittenId): merges two matching resting kittens into this one, making it
-- Fluffier.
Module.MergeKittens = script.MergeKittens :: RemoteFunction

-- Client to server; returns (accepted, text): the saved name ("" for none) when
-- accepted, or why it was refused.
-- (kittenId, name): gives the kitten a nickname; an empty name clears it.
Module.RenameKitten = script.RenameKitten :: RemoteFunction

return Module

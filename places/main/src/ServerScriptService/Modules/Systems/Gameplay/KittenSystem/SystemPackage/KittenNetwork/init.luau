--!strict

local Module = {}

-- Client to server; returns whether it worked.
-- (kittenId): merges two matching resting kittens into this one, making it
-- Fluffier.
Module.MergeKittens = script.MergeKittens :: RemoteFunction

return Module

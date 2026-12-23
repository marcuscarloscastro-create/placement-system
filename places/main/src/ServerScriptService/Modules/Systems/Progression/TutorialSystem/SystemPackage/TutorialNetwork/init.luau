--!strict

local Module = {}

-- Client to server: the player skips the tutorial.
Module.Skip = script.Skip :: RemoteEvent
-- Server to client: (rewarded) the tutorial ended, with a free egg or not.
Module.Finished = script.Finished :: RemoteEvent

return Module

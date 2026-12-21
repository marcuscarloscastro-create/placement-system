--!strict

local Module = {}

-- Server to client: CharmSync payloads.
Module.Sync = script.Sync :: RemoteEvent
-- Client to server: the client's signals are registered and it can take its
-- first payload.
Module.Ready = script.Ready :: RemoteEvent

return Module

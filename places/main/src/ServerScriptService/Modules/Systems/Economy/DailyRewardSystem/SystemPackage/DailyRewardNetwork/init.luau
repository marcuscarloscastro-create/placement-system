--!strict

local Module = {}

-- Client to server: (). Returns whether today's reward was claimed.
Module.Claim = script.Claim :: RemoteFunction

return Module

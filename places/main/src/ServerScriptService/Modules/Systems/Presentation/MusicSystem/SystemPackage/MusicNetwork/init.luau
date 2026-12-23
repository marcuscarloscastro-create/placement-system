--!strict

local Module = {}

-- Client to server: (muted). Returns whether the setting was saved.
Module.SetMuted = script.SetMuted :: RemoteFunction

return Module

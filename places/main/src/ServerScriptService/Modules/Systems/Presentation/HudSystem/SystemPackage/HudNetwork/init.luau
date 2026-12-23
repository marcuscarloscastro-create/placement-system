--!strict

local Module = {}

-- Client to server: (itemIds). The egg and kitten ids pinned to the hotbar,
-- in slot order. Returns whether they were saved.
Module.SetHotbar = script.SetHotbar :: RemoteFunction

return Module

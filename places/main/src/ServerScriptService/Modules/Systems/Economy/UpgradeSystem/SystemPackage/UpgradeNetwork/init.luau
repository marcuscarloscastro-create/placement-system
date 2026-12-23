--!strict

local Module = {}

-- Client to server: (upgradeId). Returns whether the upgrade was bought.
Module.BuyUpgrade = script.BuyUpgrade :: RemoteFunction

return Module

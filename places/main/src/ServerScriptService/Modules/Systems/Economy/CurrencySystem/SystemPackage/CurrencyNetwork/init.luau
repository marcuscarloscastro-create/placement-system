--!strict

local Module = {}

-- Server to client: (coins, secondsAway) paid for time offline.
Module.OfflinePay = script.OfflinePay :: RemoteEvent

return Module

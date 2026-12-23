--!strict

local Module = {}

-- Client to server: (targetUserId). Asks a nearby player to trade.
Module.RequestTrade = script.RequestTrade :: RemoteFunction
-- Client to server: (fromUserId, accept). Answers a request.
Module.RespondToRequest = script.RespondToRequest :: RemoteFunction
-- Client to server: (kittenIds, eggIds). Replaces what the player offers.
Module.SetOffer = script.SetOffer :: RemoteFunction
-- Client to server: (isAccepted). Locks in, or takes back, the player's yes.
Module.SetAccepted = script.SetAccepted :: RemoteFunction
-- Client to server: (). Leaves the open trade, or withdraws the request.
Module.Cancel = script.Cancel :: RemoteFunction

-- Server to the asked player: (fromUserId, fromName).
Module.RequestReceived = script.RequestReceived :: RemoteEvent
-- Server to the asked player: (). The request ended.
Module.RequestCleared = script.RequestCleared :: RemoteEvent
-- Server to both traders: (view), or nil when the trade is over.
Module.Updated = script.Updated :: RemoteEvent
-- Server to a player: (text). Something to tell them, such as a result.
Module.Notice = script.Notice :: RemoteEvent

return Module

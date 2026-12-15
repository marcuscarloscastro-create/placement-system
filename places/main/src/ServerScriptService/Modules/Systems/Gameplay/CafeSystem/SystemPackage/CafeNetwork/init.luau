--!strict

local Module = {}

Module.AssignKitten = script.AssignKitten :: RemoteFunction
Module.UnassignKitten = script.UnassignKitten :: RemoteFunction
-- Server to every client: (plotNumber, seat, coinsPaid) when a kitten
-- delivers an order.
Module.OrderServed = script.OrderServed :: RemoteEvent

return Module

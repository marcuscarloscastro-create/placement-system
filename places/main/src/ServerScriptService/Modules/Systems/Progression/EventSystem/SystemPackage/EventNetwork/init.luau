--!strict

local Module = {}

-- Client to server: (eventId) the player opened an event's tab for the first
-- time this visit.
Module.Viewed = script.Viewed :: RemoteEvent

return Module

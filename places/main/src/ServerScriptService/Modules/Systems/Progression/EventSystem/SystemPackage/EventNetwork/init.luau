--!strict

local Module = {}

-- Client to server: (eventId) the player opened an event's tab for the first
-- time this visit.
Module.Viewed = script.Viewed :: RemoteEvent

-- Client to server: (milestone) claim a goal reward of the event that can be
-- claimed now. Returns whether it was given.
Module.Claim = script.Claim :: RemoteFunction

return Module

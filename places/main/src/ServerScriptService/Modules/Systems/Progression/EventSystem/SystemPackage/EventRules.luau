--!strict

const EventCatalog = require("./EventCatalog")

const SECONDS_PER_DAY = 86400

local Module = {}

-- Whether the event is on at a time, in seconds since the Unix epoch.
function Module.isActive(event: EventCatalog.Event, now: number): boolean
	return now >= event.StartsAt and now < event.EndsAt
end

-- The event that is on at a time, or nil. Events don't overlap.
function Module.activeEvent(now: number): EventCatalog.Event?
	for _, event in EventCatalog.Events do
		if Module.isActive(event, now) then
			return event
		end
	end
	return nil
end

-- Whole days until the event ends, rounded up so the last day reads 1.
function Module.daysLeft(event: EventCatalog.Event, now: number): number
	return math.max(math.ceil((event.EndsAt - now) / SECONDS_PER_DAY), 0)
end

return Module

--!strict

const EventCatalog = require("./EventCatalog")

const SECONDS_PER_DAY = 86400

local Module = {}

-- How long after an event ends its goal rewards can still be claimed.
Module.CLAIM_GRACE_SECONDS = 7 * SECONDS_PER_DAY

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

-- Whether an event's goal rewards can be claimed at a time: from the start
-- until the grace week after the end is over.
function Module.canClaim(event: EventCatalog.Event, now: number): boolean
	return now >= event.StartsAt and now < event.EndsAt + Module.CLAIM_GRACE_SECONDS
end

-- The event whose rewards can be claimed at a time, or nil.
function Module.claimableEvent(now: number): EventCatalog.Event?
	for _, event in EventCatalog.Events do
		if Module.canClaim(event, now) then
			return event
		end
	end
	return nil
end

-- Whole days until the event ends, rounded up so the last day reads 1.
function Module.daysLeft(event: EventCatalog.Event, now: number): number
	return math.max(math.ceil((event.EndsAt - now) / SECONDS_PER_DAY), 0)
end

-- Whole days until the goal rewards can no longer be claimed.
function Module.claimDaysLeft(event: EventCatalog.Event, now: number): number
	return math.max(
		math.ceil((event.EndsAt + Module.CLAIM_GRACE_SECONDS - now) / SECONDS_PER_DAY),
		0
	)
end

return Module

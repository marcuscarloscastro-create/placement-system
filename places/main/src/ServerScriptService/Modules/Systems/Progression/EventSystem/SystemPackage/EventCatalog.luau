--!strict

export type Event = {
	Id: string,
	DisplayName: string,
	-- Seconds since the Unix epoch, UTC. It is on from StartsAt up to EndsAt.
	StartsAt: number,
	EndsAt: number,
}

local Module = {}

Module.Events = {
	{
		Id = "SnowDay",
		DisplayName = "Snow Day",
		-- December 26, 2026 to January 9, 2027, 00:00 UTC.
		StartsAt = 1798243200,
		EndsAt = 1799452800,
	},
} :: { Event }

const byId: { [string]: Event } = {}
for _, event in Module.Events do
	byId[event.Id] = event
end

function Module.getEvent(id: string): Event?
	return byId[id]
end

return Module

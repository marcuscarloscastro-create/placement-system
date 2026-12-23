--!strict

local Module = {}

Module.SLOT_COUNT = 9

--[[
	The ids the hotbar shows. A player who never pinned anything (pins is nil)
	sees their eggs; otherwise the pinned items that still exist, since a
	pinned kitten may have been traded or merged away.
]]
function Module.resolve(
	pins: { string }?,
	eggIds: { string },
	exists: (id: string) -> boolean
): { string }
	const shown = {}
	for _, id in pins or eggIds do
		if #shown >= Module.SLOT_COUNT then
			break
		end
		if exists(id) then
			table.insert(shown, id)
		end
	end
	return shown
end

--[[
	The hotbar after the player pins or unpins an item, and whether it
	changed. A full hotbar can't take another pin.
]]
function Module.toggle(shown: { string }, id: string): ({ string }, boolean)
	const index = table.find(shown, id)
	const nextShown = table.clone(shown)
	if index then
		table.remove(nextShown, index)
		return nextShown, true
	end
	if #shown >= Module.SLOT_COUNT then
		return shown, false
	end
	table.insert(nextShown, id)
	return nextShown, true
end

--[[
	The pins from a client request, or nil when it isn't a list of up to
	SLOT_COUNT different ids the player owns.
]]
function Module.sanitize(request: unknown, owns: (id: string) -> boolean): { string }?
	if typeof(request) ~= "table" then
		return nil
	end
	const requested = request :: any
	if #requested > Module.SLOT_COUNT then
		return nil
	end
	const pins = {}
	for _, id in requested do
		if typeof(id) ~= "string" or table.find(pins, id) or not owns(id) then
			return nil
		end
		table.insert(pins, id)
	end
	-- A table with other keys than 1 to n isn't a list.
	for key in requested do
		if typeof(key) ~= "number" or key < 1 or key > #pins then
			return nil
		end
	end
	return pins
end

return Module

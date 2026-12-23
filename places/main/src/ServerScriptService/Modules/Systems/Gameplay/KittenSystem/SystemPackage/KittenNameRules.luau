--!strict

--[[
	What a kitten's nickname may be. The server checks every name with these
	rules before it asks Roblox to filter it; the rename screen uses the same
	limit to show how much room is left.
]]

local Module = {}

-- Letters, counting an emoji or accented letter as one.
Module.MAX_LENGTH = 16

--[[
	Cleans up what a player typed. Returns the name with its outer spaces
	trimmed, "" to go back to the breed's name, or nil and a reason the player
	can read when the name can't be used.
]]
function Module.check(input: unknown): (string?, string?)
	if typeof(input) ~= "string" then
		return nil, "Type a name for your kitten."
	end
	const trimmed = string.match(input, "^%s*(.-)%s*$") :: string
	const length = utf8.len(trimmed)
	if not length then
		return nil, "That name has a letter that can't be shown."
	end
	if string.find(trimmed, "%c") then
		return nil, "Names are one line of letters."
	end
	if length > Module.MAX_LENGTH then
		return nil, `Names are up to {Module.MAX_LENGTH} letters.`
	end
	return trimmed, nil
end

return Module

--!strict

-- One ranked line a board lists, as the game gives it.
export type Entry = {
	Name: string,
	-- The score, already worded, such as "34 Hearts".
	Value: string,
}

-- One line as a board draws it.
export type Line = {
	-- The rank and name, such as "1. Ann".
	Label: string,
	Value: string,
}

local Module = {}

--[[
	The board's lines: the first `count` entries, best first, numbered from 1.
	Slots with no entry are drawn empty, so the board never changes shape.
]]
function Module.getLines(entries: { Entry }, count: number): { Line }
	const lines = {}
	for rank = 1, count do
		const entry = entries[rank]
		table.insert(lines, {
			Label = if entry then `{rank}. {entry.Name}` else `{rank}. -`,
			Value = if entry then entry.Value else "",
		})
	end
	return lines
end

return Module

--!strict

--[[
	How an Ultra Legendary kitten's fur flows: a loop of colors and how fast it
	goes around. A style is stored and replicated as a short string like
	"Medium|ff5a5a,ffd24d", so a kitten's style is one value in its data.
]]

export type Speed = "Slow" | "Medium" | "Fast"

export type FurStyle = {
	-- Two to MAX_COLORS colors, in the order the fur flows through them.
	Colors: { Color3 },
	Speed: Speed,
}

export type Preset = {
	Id: string,
	DisplayName: string,
	Colors: { Color3 },
}

local Module = {}

Module.MIN_COLORS = 2
Module.MAX_COLORS = 6

-- Seconds for the colors to go once around the loop.
Module.CycleSeconds = {
	Slow = 14,
	Medium = 8,
	Fast = 4,
} :: { [Speed]: number }

Module.SpeedOrder = { "Slow", "Medium", "Fast" } :: { Speed }

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

Module.Presets = {
	{
		Id = "Rainbow",
		DisplayName = "Rainbow",
		Colors = {
			hex("ff6b6b"),
			hex("ffa94d"),
			hex("ffe066"),
			hex("69db7c"),
			hex("4dabf7"),
			hex("b197fc"),
		},
	},
	{
		Id = "Galaxy",
		DisplayName = "Galaxy",
		Colors = { hex("2b1a7a"), hex("7b3fe4"), hex("e04fd8"), hex("4fd2ff") },
	},
	{
		Id = "Sunset",
		DisplayName = "Sunset",
		Colors = { hex("ff5e62"), hex("ff9966"), hex("ffd35e"), hex("c850c0") },
	},
	{
		Id = "Ocean",
		DisplayName = "Ocean",
		Colors = { hex("0b4fb3"), hex("1fa2ff"), hex("12d8fa"), hex("a6ffcb") },
	},
	{
		Id = "Bubblegum",
		DisplayName = "Bubblegum",
		Colors = { hex("ff9ad5"), hex("ffd1f0"), hex("a0e7ff"), hex("c3a6ff") },
	},
} :: { Preset }

-- The colors a player picks from when editing a slot.
Module.Swatches = {
	hex("ff5a5a"),
	hex("ff9f43"),
	hex("ffd84d"),
	hex("a6e04d"),
	hex("4ddc82"),
	hex("3fd9c8"),
	hex("4dc3ff"),
	hex("4d7dff"),
	hex("8a5cff"),
	hex("d45cff"),
	hex("ff5cc8"),
	hex("ff8fa3"),
	hex("ffffff"),
	hex("b8c0cc"),
	hex("5b6577"),
	hex("1c1f2b"),
} :: { Color3 }

-- What a kitten without its own style has: the first preset at medium speed.
function Module.getDefault(): FurStyle
	return { Colors = table.clone(Module.Presets[1].Colors), Speed = "Medium" }
end

function Module.isSpeed(value: unknown): boolean
	return typeof(value) == "string" and Module.CycleSeconds[value :: Speed] ~= nil
end

-- A six-digit hex color without a "#", or nil.
function Module.parseColor(value: unknown): Color3?
	if typeof(value) ~= "string" or not string.match(value, "^%x%x%x%x%x%x$") then
		return nil
	end
	return Color3.fromHex(value)
end

function Module.encode(style: FurStyle): string
	const parts = {}
	for _, color in style.Colors do
		table.insert(parts, color:ToHex())
	end
	return `{style.Speed}|{table.concat(parts, ",")}`
end

--[[
	The style an encoded string describes, or nil when it is malformed: an
	unknown speed, a bad color, or too few or too many colors.
]]
function Module.decode(encoded: unknown): FurStyle?
	if typeof(encoded) ~= "string" then
		return nil
	end
	const speed, list = string.match(encoded, "^(%a+)|([%x,]+)$")
	if not speed or not list or not Module.isSpeed(speed) then
		return nil
	end
	const colors = {}
	for value in string.gmatch(list, "[^,]+") do
		const color = Module.parseColor(value)
		if not color then
			return nil
		end
		table.insert(colors, color)
	end
	if #colors < Module.MIN_COLORS or #colors > Module.MAX_COLORS then
		return nil
	end
	return { Colors = colors, Speed = speed :: Speed }
end

--[[
	The color a loop of colors has at a point along it. The loop wraps, so
	t = 0 and t = 1 are the same color, and any t is taken modulo 1.
]]
function Module.sample(colors: { Color3 }, t: number): Color3
	const count = #colors
	if count == 0 then
		return Color3.new(1, 1, 1)
	elseif count == 1 then
		return colors[1]
	end
	const position = (t % 1) * count
	const index = math.floor(position)
	const from = colors[index % count + 1]
	const to = colors[(index + 1) % count + 1]
	return from:Lerp(to, position - index)
end

return Module

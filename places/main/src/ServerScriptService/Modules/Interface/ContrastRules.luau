--!strict

local Module = {}

-- WCAG contrast ratios: body text, then large text and icons.
const TEXT_RATIO = 4.5
const LARGE_TEXT_RATIO = 3

local function linearChannel(value: number): number
	return if value <= 0.04045 then value / 12.92 else ((value + 0.055) / 1.055) ^ 2.4
end

local function luminance(color: Color3): number
	return 0.2126 * linearChannel(color.R)
		+ 0.7152 * linearChannel(color.G)
		+ 0.0722 * linearChannel(color.B)
end

-- From 1 (the same color) to 21 (black on white).
function Module.ratio(first: Color3, second: Color3): number
	const lighter = math.max(luminance(first), luminance(second))
	const darker = math.min(luminance(first), luminance(second))
	return (lighter + 0.05) / (darker + 0.05)
end

--[[
	Whether text in one color reads on a surface of another. Large text, 24 px
	or bold 19 px and up, needs less contrast than small text.
]]
function Module.reads(text: Color3, surface: Color3, isLarge: boolean): boolean
	return Module.ratio(text, surface) >= if isLarge then LARGE_TEXT_RATIO else TEXT_RATIO
end

return Module

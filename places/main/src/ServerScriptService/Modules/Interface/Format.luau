--!strict

local Module = {}

-- Whole numbers with thousands separators, and K or M past six digits.
function Module.number(value: number): string
	const whole = math.floor(value)
	if whole >= 10_000_000 then
		return string.format("%.1fM", whole / 1_000_000)
	elseif whole >= 1_000_000 then
		return string.format("%.2fM", whole / 1_000_000)
	end
	const digits = tostring(math.abs(whole))
	const grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	const trimmed = if string.sub(grouped, 1, 1) == "," then string.sub(grouped, 2) else grouped
	return if whole < 0 then "-" .. trimmed else trimmed
end

-- Coins a second with one decimal, dropped when it is zero: 48 or 6.3.
function Module.rate(value: number): string
	const text = string.gsub(string.format("%.1f", value), "%.0$", "")
	return text
end

-- A Robux price with the Robux symbol, which Roblox's fonts draw for U+E002.
function Module.robux(price: number): string
	return `\u{E002} {Module.number(price)}`
end

-- "45s", "2m", "1m 30s", "1h 5m".
function Module.duration(seconds: number): string
	const whole = math.max(math.ceil(seconds), 0)
	if whole < 60 then
		return `{whole}s`
	end
	const minutes = whole // 60
	const rest = whole % 60
	if minutes < 60 then
		return if rest == 0 then `{minutes}m` else `{minutes}m {rest}s`
	end
	return `{minutes // 60}h {minutes % 60}m`
end

-- "8:45 PM", from an hour of the day such as 20.75.
function Module.clockTime(hours: number): string
	const totalMinutes = math.floor(hours * 60) % (24 * 60)
	const hour = totalMinutes // 60
	const minute = totalMinutes % 60
	const hour12 = if hour % 12 == 0 then 12 else hour % 12
	return string.format("%d:%02d %s", hour12, minute, if hour < 12 then "AM" else "PM")
end

-- "1:05", for countdowns.
function Module.clock(seconds: number): string
	const whole = math.max(math.ceil(seconds), 0)
	return string.format("%d:%02d", whole // 60, whole % 60)
end

return Module

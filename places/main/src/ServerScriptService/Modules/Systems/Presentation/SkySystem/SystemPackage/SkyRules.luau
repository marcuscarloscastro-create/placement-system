--!strict

--[[
	The sky as a pure function of server time, so the server and every client
	agree on the hour and the weather without sending anything.
]]

export type WeatherName = "Clear" | "Cloudy" | "Rain" | "Petals" | "Snow"

export type WeatherInfo = {
	Name: WeatherName,
	DisplayName: string,
	-- How likely this weather is, against the others.
	Weight: number,
	-- How many more customers come in this weather.
	CustomerMultiplier: number,
}

local Module = {}

-- Real seconds for a whole 24 hour day.
Module.DAY_SECONDS = 1200
-- The hour of the day when server time is 0.
Module.START_HOUR = 9
-- Real seconds each weather lasts.
Module.WEATHER_SECONDS = 300
-- Customers like cozy weather.
Module.COZY_MULTIPLIER = 1.1

Module.Weathers = {
	{ Name = "Clear", DisplayName = "Sunny", Weight = 5, CustomerMultiplier = 1 },
	{ Name = "Cloudy", DisplayName = "Cloudy", Weight = 2, CustomerMultiplier = 1 },
	{
		Name = "Rain",
		DisplayName = "Rainy",
		Weight = 2,
		CustomerMultiplier = Module.COZY_MULTIPLIER,
	},
	{
		Name = "Petals",
		DisplayName = "Blossom breeze",
		Weight = 1,
		CustomerMultiplier = Module.COZY_MULTIPLIER,
	},
	-- Only in the rotation while snow is on, as in a winter event.
	{
		Name = "Snow",
		DisplayName = "Snowy",
		Weight = 5,
		CustomerMultiplier = Module.COZY_MULTIPLIER,
	},
} :: { WeatherInfo }

-- Hours at which the daylight is full, and where it starts and stops fading.
const SUNRISE_START = 5
const DAY_START = 7
const DAY_END = 17
const SUNSET_END = 19

local function isSeasonal(weather: WeatherInfo): boolean
	return weather.Name == "Snow"
end

local totalWeight = 0
local totalWeightWithSnow = 0
for _, weather in Module.Weathers do
	totalWeightWithSnow += weather.Weight
	if not isSeasonal(weather) then
		totalWeight += weather.Weight
	end
end

-- The hour of the day, from 0 up to 24, at the given server time.
function Module.getClockTime(serverTime: number): number
	return (serverTime / Module.DAY_SECONDS * 24 + Module.START_HOUR) % 24
end

-- How bright the day is at an hour: 0 at night, 1 at midday, fading at dawn and dusk.
function Module.getDaylight(clockTime: number): number
	if clockTime <= SUNRISE_START or clockTime >= SUNSET_END then
		return 0
	elseif clockTime >= DAY_START and clockTime <= DAY_END then
		return 1
	elseif clockTime < DAY_START then
		return (clockTime - SUNRISE_START) / (DAY_START - SUNRISE_START)
	end
	return (SUNSET_END - clockTime) / (SUNSET_END - DAY_END)
end

-- Spreads neighboring slots apart, since weather must not follow a pattern.
local function scramble(slot: number): number
	const once = (slot * 48271) % 2147483647
	return (once * 48271) % 2147483647
end

--[[
	The weather at a server time. With isSnowOn, snow joins the rotation, so
	the server and every client must pass the same value for the same time.
]]
function Module.getWeather(serverTime: number, isSnowOn: boolean?): WeatherInfo
	const slot = math.floor(serverTime / Module.WEATHER_SECONDS)
	const includesSnow = isSnowOn == true
	local roll = scramble(slot) % (if includesSnow then totalWeightWithSnow else totalWeight)
	for _, weather in Module.Weathers do
		if not includesSnow and isSeasonal(weather) then
			continue
		end
		if roll < weather.Weight then
			return weather
		end
		roll -= weather.Weight
	end
	return Module.Weathers[1]
end

function Module.getCustomerMultiplier(serverTime: number, isSnowOn: boolean?): number
	return Module.getWeather(serverTime, isSnowOn).CustomerMultiplier
end

return Module

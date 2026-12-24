--!strict

const Lighting = game:GetService("Lighting")
const RunService = game:GetService("RunService")

const SkyRules = require("./SkyRules")

type WeatherName = SkyRules.WeatherName

-- Seconds a change of weather takes to fade in or out.
const FADE_SECONDS = 20
-- What the sky looks like at night, since Lighting only dims the sun by itself.
const NIGHT_BRIGHTNESS = 0.5
const NIGHT_AMBIENT = Color3.fromRGB(34, 36, 64)
const NIGHT_OUTDOOR_AMBIENT = Color3.fromRGB(70, 82, 130)
const GRAY_SKY = Color3.fromRGB(170, 176, 186)
const ICY_SKY = Color3.fromRGB(205, 222, 242)
-- How much each weather dims the day, and thickens the air.
const CLOUDY_DIM = 0.2
const RAIN_DIM = 0.35
const SNOW_DIM = 0.2
const CLOUDY_HAZE = 0.12
const RAIN_HAZE = 0.2
const SNOW_HAZE = 0.15

const WEATHER_HEIGHT = 32
const WEATHER_AREA = 56
const RAIN_RATE = 320
const PETAL_RATE = 16
const SNOW_RATE = 80
-- Seconds between looks for a roof over the camera.
const ROOF_CHECK_SECONDS = 0.3
const ROOF_CHECK_HEIGHT = 60

type Base = {
	Brightness: number,
	Ambient: Color3,
	OutdoorAmbient: Color3,
	Atmosphere: Atmosphere?,
	Density: number,
	Color: Color3,
}

local Module = {}

-- How strongly each weather shows now, from 0 to 1, easing toward the real one.
const blend = { Clear = 1, Cloudy = 0, Rain = 0, Petals = 0, Snow = 0 }
local base: Base? = nil
local rain: ParticleEmitter? = nil
local petals: ParticleEmitter? = nil
local snow: ParticleEmitter? = nil
local isSnowOn: (serverTime: number) -> boolean = function(_serverTime)
	return false
end
local weatherPart: Part? = nil
local isCovered = false
local nextRoofCheckAt = 0

local function makeRain(): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Rain"
	emitter.Color = ColorSequence.new(Color3.fromRGB(190, 215, 255))
	emitter.Transparency = NumberSequence.new(0.35)
	emitter.Size = NumberSequence.new(0.18)
	emitter.Lifetime = NumberRange.new(0.6, 0.8)
	emitter.Speed = NumberRange.new(50, 60)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.Orientation = Enum.ParticleOrientation.VelocityParallel
	emitter.Squash = NumberSequence.new(-6)
	emitter.Rate = 0
	return emitter
end

local function makePetals(): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Petals"
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 190, 212), Color3.fromRGB(255, 226, 234))
	emitter.Size = NumberSequence.new(0.35)
	emitter.Lifetime = NumberRange.new(7, 9)
	emitter.Speed = NumberRange.new(3, 5)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.SpreadAngle = Vector2.new(25, 25)
	emitter.Acceleration = Vector3.new(2.5, 0, 1.2)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-120, 120)
	emitter.LightEmission = 0.2
	emitter.Rate = 0
	return emitter
end

local function makeSnow(): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Snow"
	emitter.Color = ColorSequence.new(Color3.new(1, 1, 1))
	emitter.Transparency = NumberSequence.new(0.1)
	emitter.Size = NumberSequence.new(0.5)
	emitter.Lifetime = NumberRange.new(4.5, 6)
	emitter.Speed = NumberRange.new(5, 8)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.SpreadAngle = Vector2.new(20, 20)
	emitter.Acceleration = Vector3.new(1.5, 0, 0.8)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-60, 60)
	emitter.LightEmission = 0.3
	emitter.Rate = 0
	return emitter
end

local function setup()
	const atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	base = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Atmosphere = atmosphere,
		Density = if atmosphere then atmosphere.Density else 0,
		Color = if atmosphere then atmosphere.Color else Color3.new(1, 1, 1),
	}

	-- One invisible part above the camera that rain and petals fall from.
	const part = Instance.new("Part")
	part.Name = "WeatherEmitter"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(WEATHER_AREA, 1, WEATHER_AREA)
	part.Parent = workspace
	weatherPart = part

	const rainEmitter = makeRain()
	rainEmitter.Parent = part
	rain = rainEmitter
	const petalEmitter = makePetals()
	petalEmitter.Parent = part
	petals = petalEmitter
	const snowEmitter = makeSnow()
	snowEmitter.Parent = part
	snow = snowEmitter
end

local function approach(value: number, isCurrent: boolean, step: number): number
	return if isCurrent then math.min(value + step, 1) else math.max(value - step, 0)
end

local function easeBlend(current: WeatherName, deltaTime: number)
	const step = deltaTime / FADE_SECONDS
	blend.Clear = approach(blend.Clear, current == "Clear", step)
	blend.Cloudy = approach(blend.Cloudy, current == "Cloudy", step)
	blend.Rain = approach(blend.Rain, current == "Rain", step)
	blend.Petals = approach(blend.Petals, current == "Petals", step)
	blend.Snow = approach(blend.Snow, current == "Snow", step)
end

local function updateRoof(cameraPosition: Vector3, now: number)
	if now < nextRoofCheckAt then
		return
	end
	nextRoofCheckAt = now + ROOF_CHECK_SECONDS
	isCovered = workspace:Raycast(cameraPosition, Vector3.yAxis * ROOF_CHECK_HEIGHT) ~= nil
end

local function step(deltaTime: number)
	const settings = base
	const camera = workspace.CurrentCamera
	const part = weatherPart
	if not settings or not camera or not part then
		return
	end
	const serverTime = workspace:GetServerTimeNow()
	const clockTime = SkyRules.getClockTime(serverTime)
	const daylight = SkyRules.getDaylight(clockTime)
	easeBlend(SkyRules.getWeather(serverTime, isSnowOn(serverTime)).Name, deltaTime)

	const cloudy = blend.Cloudy
	const wet = blend.Rain
	const snowy = blend.Snow
	const dim = 1 - CLOUDY_DIM * cloudy - RAIN_DIM * wet - SNOW_DIM * snowy
	const grayness = math.min(cloudy + wet, 1)

	Lighting.ClockTime = clockTime
	Lighting.Brightness = (NIGHT_BRIGHTNESS + (settings.Brightness - NIGHT_BRIGHTNESS) * daylight)
		* dim
	Lighting.Ambient = NIGHT_AMBIENT:Lerp(settings.Ambient, daylight)
	Lighting.OutdoorAmbient = NIGHT_OUTDOOR_AMBIENT:Lerp(settings.OutdoorAmbient, daylight)
	if settings.Atmosphere then
		settings.Atmosphere.Density = settings.Density
			+ CLOUDY_HAZE * cloudy
			+ RAIN_HAZE * wet
			+ SNOW_HAZE * snowy
		settings.Atmosphere.Color =
			settings.Color:Lerp(GRAY_SKY, 0.5 * grayness):Lerp(ICY_SKY, 0.5 * snowy)
	end

	const position = camera.CFrame.Position
	part.CFrame = CFrame.new(position + Vector3.yAxis * WEATHER_HEIGHT)
	updateRoof(position, os.clock())
	const open = if isCovered then 0 else 1
	if rain then
		rain.Rate = RAIN_RATE * blend.Rain * open
	end
	if petals then
		petals.Rate = PETAL_RATE * blend.Petals * open
	end
	if snow then
		snow.Rate = SNOW_RATE * blend.Snow * open
	end
end

--[[
	Sets when snow is in the weather rotation, given a server time. The server
	must use the same rule, or the weather it sees differs from the client's.
]]
function Module:SetSnowProvider(provider: (serverTime: number) -> boolean)
	isSnowOn = provider
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	setup()
	RunService.Heartbeat:Connect(step)
end

return Module

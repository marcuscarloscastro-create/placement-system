--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const TextService = game:GetService("TextService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const TextScaleRules = require("./TextScaleRules")

const batch = Vide.batch
const source = Vide.source

-- UI is authored for a screen this many pixels on its short side.
const REFERENCE_SHORT_SIDE = 1080
const MINIMUM_SCALE = 1
const MAXIMUM_SCALE = 3
-- TVs are read from a couch: console guidance asks for 26 px body text at
-- 1080p, and the smallest authored text is 16 px.
const LARGE_DISPLAY_BOOST = 1.625
const PHONE_SHORT_SIDE = 600
const FALLBACK_VIEWPORT = Vector2.new(1920, 1080)
-- Text measured at this size shows how tall the player's setting draws text.
const MEASURED_TEXT_SIZE = 100

export type SimulatedScreen = {
	Size: Vector2,
	Inset: Vector2?,
	IsTouch: boolean?,
	IsLargeDisplay: boolean?,
	TextScale: number?,
}

local Module = {}

const realViewport = source(FALLBACK_VIEWPORT)
const realInset = source(Vector2.zero)
const prefersTouch = source(false)
const isLargeDisplay = source(false)
const textScale = source(1)
local isSimulating = false
local viewportConnection: RBXScriptConnection? = nil

local function measureTextScale(): number
	const measured = TextService:GetTextSize(
		"Ag",
		MEASURED_TEXT_SIZE,
		Enum.Font.FredokaOne,
		Vector2.new(math.huge, math.huge)
	)
	return TextScaleRules.fromMeasure(measured.Y, MEASURED_TEXT_SIZE)
end

local function refresh()
	if isSimulating then
		return
	end
	const camera = workspace.CurrentCamera
	const topLeftInset = GuiService:GetGuiInset()
	batch(function()
		-- ViewportSize can read (1, 1) before the first frame, which would
		-- pass for a tiny phone.
		if camera and camera.ViewportSize.X > 1 and camera.ViewportSize.Y > 1 then
			realViewport(camera.ViewportSize)
		end
		realInset(topLeftInset)
		prefersTouch(UserInputService.PreferredInput == Enum.PreferredInput.Touch)
		isLargeDisplay(GuiService.ViewportDisplaySize == Enum.DisplaySize.Large)
		textScale(measureTextScale())
	end)
end

local function watchCamera()
	if viewportConnection then
		viewportConnection:Disconnect()
	end
	const camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	refresh()
end

--[[
	How much the whole UI grows on this screen. Bind it to a UIScale under
	every ScreenGui the game builds.
]]
function Module.uiScale(): number
	const view = realViewport()
	const boost = if isLargeDisplay() then LARGE_DISPLAY_BOOST else 1
	return math.clamp(
		math.min(view.X, view.Y) / REFERENCE_SHORT_SIDE * boost,
		MINIMUM_SCALE,
		MAXIMUM_SCALE
	)
end

-- The viewport in UI units.
function Module.viewport(): Vector2
	return realViewport() / Module.uiScale()
end

-- Whether touch is the primary input, which is when Roblox shows its touch
-- controls.
function Module.isTouch(): boolean
	return prefersTouch()
end

--[[
	How much taller than authored the player's text size setting draws text, 1
	at the default. Panels grow by this much so larger text still fits.
]]
function Module.textScale(): number
	return textScale()
end

function Module.isPhone(): boolean
	const view = Module.viewport()
	return math.min(view.X, view.Y) < PHONE_SHORT_SIDE
end

--[[
	Whether the HUD should use its touch layout: the touch controls are up, or
	the screen is too small for the desktop layout.
]]
function Module.isTouchLayout(): boolean
	return prefersTouch() or Module.isPhone()
end

--[[
	Replaces the live readings with the given screen, for a story or a spec.
	Pass nil to go back to them.
]]
function Module:Simulate(screen: SimulatedScreen?)
	isSimulating = screen ~= nil
	if not screen then
		refresh()
		return
	end
	batch(function()
		realViewport(screen.Size)
		realInset(screen.Inset or Vector2.zero)
		prefersTouch(screen.IsTouch == true)
		isLargeDisplay(screen.IsLargeDisplay == true)
		textScale(screen.TextScale or 1)
	end)
end

if RunService:IsRunning() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(refresh)
	GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(refresh)
	GuiService:GetPropertyChangedSignal("PreferredTextSize"):Connect(refresh)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
else
	refresh()
end

return Module

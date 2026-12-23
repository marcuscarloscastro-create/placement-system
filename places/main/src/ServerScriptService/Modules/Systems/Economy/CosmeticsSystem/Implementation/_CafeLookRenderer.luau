--!strict

const RunService = game:GetService("RunService")

const CafeClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeClientService"
)
const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const PlotClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotClientService"
)

const CHECK_INTERVAL = 0.5
-- The sign style that is real gold: shiny metal with sparkles.
const GOLD_STYLE = "Gold"
const GOLD_REFLECTANCE = 0.25
const SPARKLE_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"
const SPARKLE_NAME = "GoldSparkle"
const GOLD_PLATE_NAME = "GoldPlate"
const GOLD_SWEEP_SPEED = 0.35
-- Dark enough to read on the pale band of light that sweeps across.
const GOLD_TITLE_COLOR = Color3.fromRGB(96, 54, 0)
const GOLD_SHADES = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(184, 126, 12)),
	ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 200, 62)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 243, 186)),
	ColorSequenceKeypoint.new(0.7, Color3.fromRGB(240, 178, 38)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(176, 118, 10)),
})
const FLOOR_MATERIALS: { [string]: Enum.Material } = {
	Wood = Enum.Material.WoodPlanks,
	Tile = Enum.Material.SmoothPlastic,
}

type Original = {
	Color: Color3,
	Material: Enum.Material?,
	Reflectance: number,
}

type PlotLook = {
	-- What the plot looked like before any cosmetic, so clearing one restores it.
	Originals: { [Instance]: Original },
	-- What to take away again when the look changes, such as gold sparkles.
	Undo: { () -> () },
	AppliedKey: string,
}

local Module = {}

const looks: { [number]: PlotLook } = {}
local elapsed = 0

local function lookKey(look: { [string]: string }): string
	const parts = {}
	for slot, itemId in look do
		table.insert(parts, `{slot}={itemId}`)
	end
	table.sort(parts)
	return table.concat(parts, ",")
end

local function remember(plotLook: PlotLook, part: BasePart)
	if not plotLook.Originals[part] then
		plotLook.Originals[part] =
			{ Color = part.Color, Material = part.Material, Reflectance = part.Reflectance }
	end
end

local function paint(plotLook: PlotLook, part: BasePart, color: Color3, material: Enum.Material?)
	remember(plotLook, part)
	part.Color = color
	if material then
		part.Material = material
	end
end

local function makeGold(plotLook: PlotLook, part: BasePart, color: Color3)
	paint(plotLook, part, color, Enum.Material.Metal)
	part.Reflectance = GOLD_REFLECTANCE
	if part:FindFirstChild(SPARKLE_NAME) then
		return
	end

	const sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = SPARKLE_NAME
	sparkles.Texture = SPARKLE_TEXTURE
	sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 236, 150))
	sparkles.LightEmission = 1
	sparkles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0.9),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparkles.Transparency = NumberSequence.new(0.05)
	sparkles.Lifetime = NumberRange.new(0.8, 1.4)
	sparkles.Rate = 14
	sparkles.Speed = NumberRange.new(0.2, 0.8)
	sparkles.Rotation = NumberRange.new(0, 360)
	sparkles.RotSpeed = NumberRange.new(-60, 60)
	sparkles.EmissionDirection = Enum.NormalId.Front
	sparkles.Parent = part
	table.insert(plotLook.Undo, function()
		sparkles:Destroy()
	end)

	-- A flat color reads as yellow paint. The plate shades from dark to bright
	-- gold, and a pale band of light sweeps across it behind the title.
	const gui = part:FindFirstChildWhichIsA("SurfaceGui")
	if not gui then
		return
	end
	const plate = Instance.new("Frame")
	plate.Name = GOLD_PLATE_NAME
	plate.Size = UDim2.fromScale(1, 1)
	plate.BackgroundColor3 = Color3.new(1, 1, 1)
	plate.BorderSizePixel = 0
	plate.ZIndex = 0
	const shine = Instance.new("UIGradient")
	shine.Rotation = 20
	shine.Color = GOLD_SHADES
	shine.Parent = plate
	plate.Parent = gui
	const titleChild = gui:FindFirstChild("Title")
	const title = if titleChild and titleChild:IsA("TextLabel") then titleChild else nil
	const originalColor = if title then title.TextColor3 else GOLD_TITLE_COLOR
	const originalStroke = if title then title.TextStrokeTransparency else 1
	if title then
		title.TextColor3 = GOLD_TITLE_COLOR
		title.TextStrokeTransparency = 1
	end
	const sweep = RunService.Heartbeat:Connect(function()
		shine.Offset = Vector2.new((os.clock() * GOLD_SWEEP_SPEED) % 2 - 1, 0)
	end)
	table.insert(plotLook.Undo, function()
		sweep:Disconnect()
		plate:Destroy()
		if title then
			title.TextColor3 = originalColor
			title.TextStrokeTransparency = originalStroke
		end
	end)
end

local function restore(plotLook: PlotLook)
	for instance, original in plotLook.Originals do
		if instance.Parent and instance:IsA("BasePart") then
			instance.Color = original.Color
			instance.Reflectance = original.Reflectance
			if original.Material then
				instance.Material = original.Material
			end
		end
	end
	table.clear(plotLook.Originals)
	for _, undo in plotLook.Undo do
		undo()
	end
	table.clear(plotLook.Undo)
end

local function getItem(look: { [string]: string }, slot: string): CosmeticCatalog.Cosmetic?
	const itemId = look[slot]
	return if itemId then CosmeticCatalog.getItem(itemId) else nil
end

local function applyLook(plotNumber: number, plotLook: PlotLook, look: { [string]: string })
	const plot = PlotClientService:GetPlotModel(plotNumber)
	if not plot then
		return
	end
	const decor = plot:FindFirstChild("Decor")
	restore(plotLook)

	const wallpaper = getItem(look, "Wallpaper")
	const floor = getItem(look, "Floor")
	if decor then
		for _, part in decor:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end
			if wallpaper and string.sub(part.Name, 1, 4) == "Wall" then
				paint(plotLook, part, wallpaper.Color, nil)
			elseif floor and part.Name == "Floor" then
				paint(plotLook, part, floor.Color, FLOOR_MATERIALS[floor.Style])
			end
		end
	end

	const sign = getItem(look, "Sign")
	const signPart = plot:FindFirstChild("Sign")
	if sign and signPart and signPart:IsA("BasePart") then
		if sign.Style == GOLD_STYLE then
			makeGold(plotLook, signPart, sign.Color)
		else
			paint(plotLook, signPart, sign.Color, nil)
		end
	end

	const lighting = getItem(look, "Lighting")
	const decorations = workspace:FindFirstChild("CafeDecor")
	const cafeDecor = decorations and decorations:FindFirstChild(`Cafe{plotNumber}`)
	if lighting and cafeDecor then
		for _, descendant in cafeDecor:GetDescendants() do
			if descendant:IsA("PointLight") then
				-- Lights aren't parts, so they restore from their own attribute.
				if descendant:GetAttribute("OriginalColor") == nil then
					descendant:SetAttribute("OriginalColor", descendant.Color)
				end
				descendant.Color = lighting.Color
			end
		end
	elseif cafeDecor then
		for _, descendant in cafeDecor:GetDescendants() do
			if descendant:IsA("PointLight") then
				const original = descendant:GetAttribute("OriginalColor")
				if typeof(original) == "Color3" then
					descendant.Color = original
				end
			end
		end
	end
end

local function update(plotNumber: number)
	const state = CafeClientService.getCafe(plotNumber)
	const look = if state then state.Look else {}
	const key = lookKey(look)
	local plotLook = looks[plotNumber]
	if not plotLook then
		-- Nothing to draw, and nothing to restore, for a plot with no cosmetics.
		if key == "" then
			return
		end
		plotLook = { Originals = {}, Undo = {}, AppliedKey = "" }
		looks[plotNumber] = plotLook
	end
	const current = plotLook :: PlotLook
	if current.AppliedKey == key then
		return
	end
	current.AppliedKey = key
	applyLook(plotNumber, current, look)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	RunService.Heartbeat:Connect(function(deltaTime)
		elapsed += deltaTime
		if elapsed < CHECK_INTERVAL then
			return
		end
		elapsed = 0
		for plotNumber = 1, CafeClientService.MAX_CAFES do
			update(plotNumber)
		end
	end)
end

return Module

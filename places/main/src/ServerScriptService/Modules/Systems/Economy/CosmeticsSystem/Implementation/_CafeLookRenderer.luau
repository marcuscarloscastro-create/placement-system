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
const FLOOR_MATERIALS: { [string]: Enum.Material } = {
	Wood = Enum.Material.WoodPlanks,
	Tile = Enum.Material.SmoothPlastic,
}

type Original = {
	Color: Color3,
	Material: Enum.Material?,
}

type PlotLook = {
	-- What the plot looked like before any cosmetic, so clearing one restores it.
	Originals: { [Instance]: Original },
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
		plotLook.Originals[part] = { Color = part.Color, Material = part.Material }
	end
end

local function paint(plotLook: PlotLook, part: BasePart, color: Color3, material: Enum.Material?)
	remember(plotLook, part)
	part.Color = color
	if material then
		part.Material = material
	end
end

local function restore(plotLook: PlotLook)
	for instance, original in plotLook.Originals do
		if instance.Parent and instance:IsA("BasePart") then
			instance.Color = original.Color
			if original.Material then
				instance.Material = original.Material
			end
		end
	end
	table.clear(plotLook.Originals)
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
		paint(plotLook, signPart, sign.Color, nil)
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
		plotLook = { Originals = {}, AppliedKey = "" }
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

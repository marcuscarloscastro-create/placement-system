--!strict

--[[
	Client-only flowing fur for models. PrepareModel swaps a model's textures
	for SurfaceAppearances whose Color cycles through a loop of colors, offset
	along the model so the colors ripple from nose to tail. A prepared model that
	is also in the world sparkles and leaves a trail of stripes behind it. Models
	are prepared once, as templates, and every clone keeps the look; SetStyle
	gives one clone its own colors and speed.
]]

const CollectionService = game:GetService("CollectionService")
const RunService = game:GetService("RunService")

const FurStyle = require("./FurStyle")

const FUR_TAG = "RainbowFur"
const MODEL_TAG = "RainbowModel"
const PHASE_ATTRIBUTE = "RainbowPhase"
const STYLE_ATTRIBUTE = "FurStyle"
const STRIPE_NAME = "RainbowStripe"
const SPARKLES_NAME = "RainbowSparkles"
-- Cycle fraction a part is shifted per stud along the model, so colors flow
-- toward the tail (models face -Z).
const PHASE_PER_STUD = 0.5
const STRIPE_COUNT = 6
const STRIPE_HEIGHT = 0.15
const STRIPES_BASE_HEIGHT = 0.4
-- Studs behind the model's pivot where the stripes start.
const STRIPES_START_Z = 0.7
const TRAIL_SECONDS = 0.8
const SPARKLE_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

type Fur = {
	Phase: number,
	-- The prepared model the fur belongs to, found once it is in the world.
	Model: Model?,
}

local Module = {}

const trackedFurs: { [SurfaceAppearance]: Fur } = {}
const decodedStyles: { [string]: FurStyle.FurStyle } = {}
const defaultStyle = FurStyle.getDefault()
local frameConnection: RBXScriptConnection? = nil

local function findModel(instance: Instance): Model?
	local current = instance.Parent
	while current do
		if current:IsA("Model") and CollectionService:HasTag(current, MODEL_TAG) then
			return current
		end
		current = current.Parent
	end
	return nil
end

local function getStyle(model: Model?): FurStyle.FurStyle
	const encoded = if model then model:GetAttribute(STYLE_ATTRIBUTE) else nil
	if typeof(encoded) ~= "string" then
		return defaultStyle
	end
	local style = decodedStyles[encoded]
	if not style then
		style = FurStyle.decode(encoded) or defaultStyle
		decodedStyles[encoded] = style
	end
	return style
end

local function updateFurs()
	const time = os.clock()
	for fur, record in trackedFurs do
		if not record.Model then
			record.Model = findModel(fur)
		end
		const style = getStyle(record.Model)
		const cycle = time / FurStyle.CycleSeconds[style.Speed]
		fur.Color = FurStyle.sample(style.Colors, cycle + record.Phase)
	end
end

local function trackFur(instance: Instance)
	if not instance:IsA("SurfaceAppearance") then
		return
	end
	const phase = instance:GetAttribute(PHASE_ATTRIBUTE)
	trackedFurs[instance] = {
		Phase = if typeof(phase) == "number" then phase else 0,
		Model = findModel(instance),
	}
	if not frameConnection then
		frameConnection = RunService.RenderStepped:Connect(updateFurs)
	end
end

local function untrackFur(instance: Instance)
	if not instance:IsA("SurfaceAppearance") then
		return
	end
	trackedFurs[instance] = nil
	if frameConnection and next(trackedFurs) == nil then
		frameConnection:Disconnect()
		frameConnection = nil
	end
end

local function colorSequence(colors: { Color3 }): ColorSequence
	const keypoints = {}
	for index, color in colors do
		table.insert(keypoints, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keypoints)
end

-- Colors the model's trail stripes and sparkles from its style.
local function applyEffectColors(model: Model)
	const colors = getStyle(model).Colors
	for _, descendant in model:GetDescendants() do
		if descendant.Name == STRIPE_NAME and descendant:IsA("Trail") then
			const stripe = descendant:GetAttribute("Stripe")
			const position = if typeof(stripe) == "number" then (stripe - 1) / STRIPE_COUNT else 0
			descendant.Color = ColorSequence.new(FurStyle.sample(colors, position))
		elseif descendant.Name == SPARKLES_NAME and descendant:IsA("ParticleEmitter") then
			descendant.Color = colorSequence(colors)
		end
	end
end

-- A viewport can't draw trails or particles, so only models in the world get them.
local function decorate(instance: Instance)
	if not instance:IsA("Model") or not instance:IsDescendantOf(workspace) then
		return
	end
	const root = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	if not root then
		return
	end

	const pivot = instance:GetPivot()
	local function attach(height: number): Attachment
		const attachment = Instance.new("Attachment")
		attachment.Position = root.CFrame:PointToObjectSpace(
			pivot:PointToWorldSpace(Vector3.new(0, height, STRIPES_START_Z))
		)
		attachment.Parent = root
		return attachment
	end

	for index = 1, STRIPE_COUNT do
		const height = STRIPES_BASE_HEIGHT + (index - 1) * STRIPE_HEIGHT
		const trail = Instance.new("Trail")
		trail.Name = STRIPE_NAME
		trail:SetAttribute("Stripe", index)
		trail.Attachment0 = attach(height + STRIPE_HEIGHT / 2)
		trail.Attachment1 = attach(height - STRIPE_HEIGHT / 2)
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.Lifetime = TRAIL_SECONDS
		trail.LightEmission = 0.5
		trail.FaceCamera = true
		trail.MinLength = 0.05
		trail.Parent = root
	end

	const sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = SPARKLES_NAME
	sparkles.Texture = SPARKLE_TEXTURE
	sparkles.LightEmission = 1
	sparkles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparkles.Lifetime = NumberRange.new(0.8, 1.4)
	sparkles.Rate = 8
	sparkles.Speed = NumberRange.new(0.4, 1.2)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Rotation = NumberRange.new(0, 360)
	sparkles.RotSpeed = NumberRange.new(-60, 60)
	sparkles.Parent = root

	applyEffectColors(instance)
end

--[[
	Gives a model the rainbow look. Call it on a template before it is cloned;
	calling it again does nothing.

	Scripts can't set a SurfaceAppearance's texture, so `furs` holds ready-made
	SurfaceAppearances named after the numeric asset id of the texture they
	replace (Opaque, so the tint reaches the whole fur). A mesh without a
	matching one keeps its plain texture.
]]
function Module:PrepareModel(model: Model, furs: Instance)
	if CollectionService:HasTag(model, MODEL_TAG) then
		return
	end
	const pivot = model:GetPivot()
	for _, descendant in model:GetDescendants() do
		if not descendant:IsA("MeshPart") then
			continue
		end
		const textureId = string.match(descendant.TextureID, "%d+")
		const fur = if textureId then furs:FindFirstChild(textureId) else nil
		if not fur or not fur:IsA("SurfaceAppearance") then
			continue
		end
		const appearance = fur:Clone()
		-- Position, not GetPivot: imported meshes keep their pivot far from the mesh.
		const offset = pivot:PointToObjectSpace(descendant.Position)
		-- Nose to tail, and head to feet, so the head leads the ripple.
		const along = offset.Z - offset.Y * 0.5
		appearance:SetAttribute(PHASE_ATTRIBUTE, -along * PHASE_PER_STUD)
		appearance.Parent = descendant
		CollectionService:AddTag(appearance, FUR_TAG)
		descendant.TextureID = ""
	end
	CollectionService:AddTag(model, MODEL_TAG)
end

--[[
	Gives one prepared model its own colors and speed, from an encoded FurStyle,
	or back to the default look for nil or a malformed string.
]]
function Module:SetStyle(model: Model, encoded: string?)
	if model:GetAttribute(STYLE_ATTRIBUTE) == encoded then
		return
	end
	model:SetAttribute(STYLE_ATTRIBUTE, encoded)
	applyEffectColors(model)
end

function Module:Init()
	CollectionService:GetInstanceAddedSignal(FUR_TAG):Connect(trackFur)
	CollectionService:GetInstanceRemovedSignal(FUR_TAG):Connect(untrackFur)
	for _, instance in CollectionService:GetTagged(FUR_TAG) do
		trackFur(instance)
	end

	CollectionService:GetInstanceAddedSignal(MODEL_TAG):Connect(decorate)
	for _, instance in CollectionService:GetTagged(MODEL_TAG) do
		decorate(instance)
	end
end

return Module

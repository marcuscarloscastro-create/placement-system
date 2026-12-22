--!strict

--[[
	Client-only rainbow look for models. PrepareModel swaps a model's textures
	for SurfaceAppearances whose Color cycles through the hues, offset along
	the model so the colors ripple from nose to tail. A prepared model that is
	also in the world sparkles and leaves a trail of rainbow stripes behind it.
	Models are prepared once, as templates, and every clone keeps the look.
]]

const CollectionService = game:GetService("CollectionService")
const RunService = game:GetService("RunService")

const FUR_TAG = "RainbowFur"
const MODEL_TAG = "RainbowModel"
const PHASE_ATTRIBUTE = "RainbowPhase"
-- Seconds for the colors to go once around the hues.
const CYCLE_SECONDS = 8
const SATURATION = 0.7
-- Hue a part is shifted per stud along the model, so colors flow toward the
-- tail (models face -Z).
const HUE_PER_STUD = 0.5
-- Red, orange, yellow, green, blue, violet.
const STRIPE_HUES = { 0, 0.08, 0.16, 0.33, 0.58, 0.75 }
const STRIPE_HEIGHT = 0.15
const STRIPES_BASE_HEIGHT = 0.4
-- Studs behind the model's pivot where the stripes start.
const STRIPES_START_Z = 0.7
const TRAIL_SECONDS = 0.8
const SPARKLE_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

local Module = {}

-- Each tracked appearance with its hue offset.
const trackedFurs: { [SurfaceAppearance]: number? } = {}
local frameConnection: RBXScriptConnection? = nil

local function updateFurs()
	const cycle = os.clock() / CYCLE_SECONDS
	for fur, phase in trackedFurs do
		fur.Color = Color3.fromHSV((cycle + (phase or 0)) % 1, SATURATION, 1)
	end
end

local function trackFur(instance: Instance)
	if not instance:IsA("SurfaceAppearance") then
		return
	end
	const phase = instance:GetAttribute(PHASE_ATTRIBUTE)
	trackedFurs[instance] = if typeof(phase) == "number" then phase else 0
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

local function rainbowColors(): ColorSequence
	const keypoints = {}
	for index, hue in STRIPE_HUES do
		table.insert(
			keypoints,
			ColorSequenceKeypoint.new((index - 1) / (#STRIPE_HUES - 1), Color3.fromHSV(hue, 0.8, 1))
		)
	end
	return ColorSequence.new(keypoints)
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

	for index, hue in STRIPE_HUES do
		const height = STRIPES_BASE_HEIGHT + (index - 1) * STRIPE_HEIGHT
		const trail = Instance.new("Trail")
		trail.Attachment0 = attach(height + STRIPE_HEIGHT / 2)
		trail.Attachment1 = attach(height - STRIPE_HEIGHT / 2)
		trail.Color = ColorSequence.new(Color3.fromHSV(hue, 0.85, 1))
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
	sparkles.Texture = SPARKLE_TEXTURE
	sparkles.Color = rainbowColors()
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
		appearance:SetAttribute(PHASE_ATTRIBUTE, -along * HUE_PER_STUD)
		appearance.Parent = descendant
		CollectionService:AddTag(appearance, FUR_TAG)
		descendant.TextureID = ""
	end
	CollectionService:AddTag(model, MODEL_TAG)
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

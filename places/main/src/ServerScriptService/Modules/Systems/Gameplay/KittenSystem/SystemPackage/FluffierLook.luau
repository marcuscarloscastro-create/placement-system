--!strict

-- How much larger a Fluffier kitten is drawn.
const FLUFFY_SCALE = 1.15
const SPARKLES_NAME = "FluffierSparkles"
const FLUFFIER_ATTRIBUTE = "Fluffier"

local Module = {}

local function getRoot(model: Model): BasePart?
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local function makeSparkles(): ParticleEmitter
	const sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = SPARKLES_NAME
	sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 170, 214), Color3.new(1, 1, 1))
	sparkles.LightEmission = 0.6
	sparkles.Lifetime = NumberRange.new(0.9, 1.4)
	sparkles.Rate = 6
	sparkles.Speed = NumberRange.new(0.5, 1.5)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	return sparkles
end

--[[
	Makes a kitten model look Fluffier (bigger, with a sparkle) or plain again.
	Safe to call every frame: it changes the model only when the look changes.
]]
function Module.apply(model: Model, isFluffier: boolean)
	if (model:GetAttribute(FLUFFIER_ATTRIBUTE) == true) == isFluffier then
		return
	end
	model:SetAttribute(FLUFFIER_ATTRIBUTE, if isFluffier then true else nil)
	model:ScaleTo(model:GetScale() * (if isFluffier then FLUFFY_SCALE else 1 / FLUFFY_SCALE))

	const root = getRoot(model)
	if not root then
		return
	end
	if isFluffier then
		makeSparkles().Parent = root
	else
		const sparkles = root:FindFirstChild(SPARKLES_NAME)
		if sparkles then
			sparkles:Destroy()
		end
	end
end

return Module

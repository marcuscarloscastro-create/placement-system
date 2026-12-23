--!strict

const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const cleanup = Vide.cleanup
const create = Vide.create
const source = Vide.source

export type Props = {
	-- Cloned, so the template stays as it is. Without one, a flat oval in
	-- FallbackColor shows instead.
	Model: Model?,
	FallbackColor: Color3,
	-- Behind the model, so a light model still stands out on a light card.
	GlowColor: Color3?,
	-- Turns the model slowly around, unless ReducedMotion is on.
	Spin: boolean?,
	ReducedMotion: boolean?,
	Size: UDim2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
}

const FIELD_OF_VIEW = 30
-- Turned a little toward the viewer, so the model reads as 3D.
const VIEW_ANGLE = CFrame.Angles(0, math.rad(25), 0) * CFrame.Angles(math.rad(12), 0, 0)
-- Room around the model, as a share of its size.
const MARGIN = 1.1
const SPIN_SPEED = math.rad(30)

local function fallback(color: Color3): Frame
	return create("Frame")({
		Name = "Fallback",
		Size = UDim2.fromScale(0.55, 0.85),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = Color3.new(1, 1, 1), Thickness = 2 }),
	})
end

local function viewport(template: Model, isSpinning: boolean): ViewportFrame
	const model = template:Clone()
	-- Radians the camera has gone around the model.
	const heading = source(0)
	if isSpinning then
		cleanup(RunService.Heartbeat:Connect(function(deltaTime)
			heading(heading() + SPIN_SPEED * deltaTime)
		end))
	end
	-- Models face -Z, so the camera looks at the front from -Z.
	const center, size = model:GetBoundingBox()
	-- Fit the taller of height and width; viewports here are wider than tall.
	const halfExtent = math.max(size.Y, size.X, size.Z) / 2 * MARGIN
	const distance = halfExtent / math.tan(math.rad(FIELD_OF_VIEW / 2)) + size.Z / 2
	const camera = create("Camera")({
		FieldOfView = FIELD_OF_VIEW,
		CFrame = function()
			return CFrame.new(center.Position)
				* CFrame.Angles(0, heading(), 0)
				* VIEW_ANGLE
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.new(0, 0, distance)
		end,
	})

	return create("ViewportFrame")({
		Name = "Model",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 170),
		LightColor = Color3.fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-1, -1.5, 1),
		CurrentCamera = camera,

		camera,
		model,
	})
end

return function(props: Props): Frame
	return create("Frame")({
		Name = "ModelViewport",
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,

		props.GlowColor and create("Frame")({
			Name = "Glow",
			Size = UDim2.fromScale(0.9, 0.9),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = props.GlowColor,
			BackgroundTransparency = 0.55,

			create("UIAspectRatioConstraint")({}),
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("UIGradient")({
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.2),
					NumberSequenceKeypoint.new(1, 0.8),
				}),
				Rotation = 90,
			}),
		}),
		if props.Model
			then viewport(props.Model, props.Spin == true and not props.ReducedMotion)
			else fallback(props.FallbackColor),
	})
end

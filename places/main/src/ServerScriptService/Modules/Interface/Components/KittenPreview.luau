--!strict

const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const KittenAccessories = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/KittenAccessories"
)

const Theme = require("../Theme")

const TextOutline = require("./TextOutline")

const cleanup = Vide.cleanup
const create = Vide.create
const derive = Vide.derive
const effect = Vide.effect
const indexes = Vide.indexes
const source = Vide.source

export type Kitten = {
	-- Changes when another kitten is picked, so the preview is rebuilt.
	Key: string,
	-- Cloned, so the template stays as it is.
	Model: Model?,
	Name: string,
}

export type Props = {
	-- The picked kitten, or nil when none is.
	Kitten: () -> Kitten?,
	-- Cosmetics shown on it: a slot name to a cosmetic id.
	Worn: () -> { [string]: string },
	ReducedMotion: boolean?,
	-- A small card: the name and the hint are left out so the kitten gets the room.
	Compact: (() -> boolean)?,
	Size: UDim2,
	LayoutOrder: number?,
}

const FIELD_OF_VIEW = 30
-- Looking slightly down on the kitten, so it reads as 3D.
const PITCH = CFrame.Angles(math.rad(12), 0, 0)
-- Room around the kitten, as a share of its size. Hats and wings need some.
const MARGIN = 1.2
-- The view is a little taller than wide, which suits a kitten sitting up.
const VIEW_ASPECT = 0.85
-- Turns a button press makes, and how fast the idle spin and a drag turn it.
const BUTTON_TURN = math.rad(45)
const SPIN_SPEED = math.rad(22)
const DRAG_RADIANS_PER_PIXEL = 0.012
-- Room kept above the card's hint and below it for the kitten's name.
const HINT_ROOM = 24
const NAME_ROOM = 38
-- Seconds after the last turn before the idle spin starts again.
const SPIN_RESUME_SECONDS = 2.5

-- With `isLow`, the button sits in a bottom corner, so on a narrow card it
-- doesn't cover the kitten's face and glasses.
local function turnButton(
	text: string,
	name: string,
	side: number,
	isLow: () -> boolean,
	isVisible: () -> boolean,
	onActivate: () -> ()
): TextButton
	return create("TextButton")({
		Name = name,
		Size = UDim2.fromOffset(Theme.MinimumTarget, Theme.MinimumTarget),
		Position = function()
			return UDim2.new(
				side,
				if side == 0 then 6 else -6,
				if isLow() then 1 else 0.5,
				if isLow() then -6 else 0
			)
		end,
		AnchorPoint = function()
			return Vector2.new(side, if isLow() then 1 else 0.5)
		end,
		BackgroundColor3 = Theme.Pink,
		BackgroundTransparency = 0.15,
		FontFace = Theme.Font,
		TextSize = 28,
		TextColor3 = Color3.new(1, 1, 1),
		Text = text,
		Visible = isVisible,
		AutoButtonColor = true,
		Activated = onActivate,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		TextOutline(),
	})
end

local function isCompact(props: Props): boolean
	return props.Compact ~= nil and props.Compact()
end

type Framing = {
	Position: Vector3,
	Distance: number,
}

-- Where the camera looks and how far back it stands to fit the model whole.
local function frameOf(model: Model): Framing
	-- Models face -Z, with their pivot at the feet.
	const center, size = model:GetBoundingBox()
	const halfExtent = math.max(size.Y / 2, math.max(size.X, size.Z) / 2 / VIEW_ASPECT) * MARGIN
	return {
		Position = center.Position,
		Distance = halfExtent / math.tan(math.rad(FIELD_OF_VIEW / 2)) + size.Z / 2,
	}
end

local function stage(kitten: Kitten, props: Props, heading: () -> number): GuiObject
	if not kitten.Model then
		return create("Frame")({ Name = "NoModel", BackgroundTransparency = 1 })
	end
	const model = kitten.Model:Clone()
	const framing = source(frameOf(model))
	const camera = create("Camera")({
		FieldOfView = FIELD_OF_VIEW,
		CFrame = function()
			const frame = framing()
			return CFrame.new(frame.Position)
				* CFrame.Angles(0, heading(), 0)
				* PITCH
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.new(0, 0, frame.Distance)
		end,
	})

	effect(function()
		KittenAccessories.attach(model, props.Worn())
		-- A tall hat or wide wings need more room than the bare kitten does.
		framing(frameOf(model))
	end)

	-- The largest view of that shape the card allows, so the kitten isn't
	-- cropped however tall or wide the card is.
	return create("Frame")({
		Name = "Stage",
		Size = function()
			return if isCompact(props)
				then UDim2.fromScale(1, 1)
				else UDim2.new(1, 0, 1, -(HINT_ROOM + NAME_ROOM))
		end,
		Position = function()
			return UDim2.fromOffset(0, if isCompact(props) then 0 else HINT_ROOM)
		end,
		BackgroundTransparency = 1,

		create("ViewportFrame")({
			Name = "Kitten",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(170, 170, 170),
			LightColor = Color3.fromRGB(255, 250, 240),
			LightDirection = Vector3.new(-1, -1.5, 1),
			CurrentCamera = camera,

			create("UIAspectRatioConstraint")({ AspectRatio = VIEW_ASPECT }),
			camera,
			model,
		}),
	})
end

--[[
	A kitten in a card that turns all the way around: drag it, press the
	arrows, or leave it to spin slowly. Shows the cosmetics it is given, so a
	wardrobe can try an item on before it is bought.
]]
return function(props: Props): Frame
	-- Radians around the kitten; 0 shows its face.
	const heading = source(0)
	const isDragging = source(false)
	local lastTurnAt = -SPIN_RESUME_SECONDS

	local function turnTo(radians: number)
		heading(radians)
		lastTurnAt = os.clock()
	end

	cleanup(UserInputService.InputChanged:Connect(function(input: InputObject)
		if
			isDragging()
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			turnTo(heading() - input.Delta.X * DRAG_RADIANS_PER_PIXEL)
		end
	end))
	cleanup(UserInputService.InputEnded:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			isDragging(false)
		end
	end))
	cleanup(RunService.Heartbeat:Connect(function(deltaTime)
		if props.ReducedMotion or isDragging() or os.clock() - lastTurnAt < SPIN_RESUME_SECONDS then
			return
		end
		heading(heading() + SPIN_SPEED * deltaTime)
	end))

	local function hasKitten(): boolean
		return props.Kitten() ~= nil
	end

	local function isLow(): boolean
		return isCompact(props)
	end

	-- Keyed by kitten, so picking another kitten builds a new stage.
	const kittens = derive(function(): { [string]: Kitten }
		const kitten = props.Kitten()
		return if kitten then { [kitten.Key] = kitten } else {}
	end)

	return create("Frame")({
		Name = "KittenPreview",
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		indexes(kittens, function(kitten)
			return stage(kitten(), props, heading)
		end),
		create("TextButton")({
			Name = "Drag",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			Selectable = false,
			InputBegan = function(input: InputObject)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					isDragging(true)
				end
			end,
		}),
		turnButton("<", "TurnLeft", 0, isLow, hasKitten, function()
			turnTo(heading() - BUTTON_TURN)
		end),
		turnButton(">", "TurnRight", 1, isLow, hasKitten, function()
			turnTo(heading() + BUTTON_TURN)
		end),
		create("TextLabel")({
			Name = "Empty",
			Size = UDim2.new(1, -24, 0.5, 0),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			Text = "Pick a kitten in your Bag to see it here.",
			Visible = function()
				const kitten = props.Kitten()
				return kitten == nil
			end,
		}),
		create("TextLabel")({
			Name = "Name",
			Size = UDim2.new(1, -16, 0, 26),
			Position = UDim2.new(0.5, 0, 1, -8),
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				const kitten = props.Kitten()
				return if kitten and not isCompact(props) then kitten.Name else ""
			end,
		}),
		create("TextLabel")({
			Name = "Hint",
			Size = UDim2.new(1, -16, 0, 20),
			Position = UDim2.new(0.5, 0, 0, 6),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			Text = "Drag to turn",
			Visible = function()
				const kitten = props.Kitten()
				return kitten ~= nil and not isCompact(props)
			end,
		}),
	})
end

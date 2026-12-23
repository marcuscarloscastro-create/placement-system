--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)

const Theme = require("../Theme")

const create = Vide.create
const effect = Vide.effect

export type Props = {
	-- Cosmetics shown: a slot name to a cosmetic id.
	Look: () -> { [string]: string },
	-- Shown on the sign, such as "Ann's Cafe".
	Name: () -> string,
	Size: UDim2,
	LayoutOrder: number?,
}

-- What each slot looks like with nothing chosen.
const DEFAULT_WALL = Color3.fromRGB(243, 233, 220)
const DEFAULT_FLOOR = Color3.fromRGB(214, 178, 132)
const DEFAULT_SIGN = Color3.fromRGB(110, 70, 48)
const DEFAULT_LIGHT = Color3.fromRGB(255, 250, 240)
const DEFAULT_AMBIENT = Color3.fromRGB(170, 170, 170)
const GOLD_STYLE = "Gold"

const ROOM = 16
const WALL_HEIGHT = 9
const FIELD_OF_VIEW = 50
const LOOK_AT = Vector3.new(-1, 3.5, -1)
const CAMERA_AT = LOOK_AT + Vector3.new(0.55, 0.5, 0.67) * 29
-- Width over height of the picture; the room is about as wide as it is tall.
const VIEW_ASPECT = 0.9
-- Height the sign banner takes at the top of the card.
const SIGN_ROOM = 52

const FLOOR_MATERIALS: { [string]: Enum.Material } = {
	Wood = Enum.Material.WoodPlanks,
	Tile = Enum.Material.SmoothPlastic,
}

const GOLD_SHADES = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(184, 126, 12)),
	ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 200, 62)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 243, 186)),
	ColorSequenceKeypoint.new(0.7, Color3.fromRGB(240, 178, 38)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(176, 118, 10)),
})

local function itemOf(look: { [string]: string }, slot: string): CosmeticCatalog.Cosmetic?
	const id = look[slot]
	return if id then CosmeticCatalog.getItem(id) else nil
end

local function addPart(
	parent: Instance,
	shape: Enum.PartType,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	const part = Instance.new("Part")
	part.Shape = shape
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

-- A corner of a cafe: floor, two walls, a window, a table with cushions and a lamp.
local function buildRoom(world: Instance, look: { [string]: string })
	world:ClearAllChildren()

	const wallpaper = itemOf(look, "Wallpaper")
	const floor = itemOf(look, "Floor")
	const lighting = itemOf(look, "Lighting")
	const wallColor = if wallpaper then wallpaper.Color else DEFAULT_WALL
	const floorColor = if floor then floor.Color else DEFAULT_FLOOR
	const floorMaterial = (floor and FLOOR_MATERIALS[floor.Style]) or Enum.Material.WoodPlanks
	const lampColor = if lighting then lighting.Color else Color3.fromRGB(255, 214, 140)

	addPart(
		world,
		Enum.PartType.Block,
		Vector3.new(ROOM, 0.5, ROOM),
		Vector3.new(0, -0.25, 0),
		floorColor,
		floorMaterial
	)
	addPart(
		world,
		Enum.PartType.Block,
		Vector3.new(ROOM, WALL_HEIGHT, 0.6),
		Vector3.new(0, WALL_HEIGHT / 2, -ROOM / 2),
		wallColor
	)
	addPart(
		world,
		Enum.PartType.Block,
		Vector3.new(0.6, WALL_HEIGHT, ROOM),
		Vector3.new(-ROOM / 2, WALL_HEIGHT / 2, 0),
		wallColor
	)
	-- A window with a frame, on the back wall.
	addPart(
		world,
		Enum.PartType.Block,
		Vector3.new(5.4, 4.4, 0.3),
		Vector3.new(2, 5, -ROOM / 2 + 0.4),
		Color3.fromRGB(120, 78, 58)
	)
	addPart(
		world,
		Enum.PartType.Block,
		Vector3.new(4.8, 3.8, 0.3),
		Vector3.new(2, 5, -ROOM / 2 + 0.5),
		Color3.fromRGB(176, 216, 244)
	)
	-- A low table with two cushions.
	addPart(
		world,
		Enum.PartType.Cylinder,
		Vector3.new(0.4, 5, 5),
		Vector3.new(0, 1.6, 0),
		Color3.fromRGB(150, 100, 70),
		Enum.Material.Wood
	).Orientation =
		Vector3.new(0, 0, 90)
	addPart(
		world,
		Enum.PartType.Cylinder,
		Vector3.new(1.6, 1, 1),
		Vector3.new(0, 0.8, 0),
		Color3.fromRGB(120, 80, 56),
		Enum.Material.Wood
	).Orientation =
		Vector3.new(0, 0, 90)
	for _, side in { -1, 1 } do
		addPart(
			world,
			Enum.PartType.Cylinder,
			Vector3.new(0.7, 3, 3),
			Vector3.new(side * 4, 0.35, 0),
			if side < 0 then Color3.fromRGB(246, 140, 172) else Color3.fromRGB(130, 190, 240),
			Enum.Material.Fabric
		).Orientation =
			Vector3.new(0, 0, 90)
	end
	-- A lamp that takes the lighting item's color.
	addPart(
		world,
		Enum.PartType.Ball,
		Vector3.new(2.4, 2.4, 2.4),
		Vector3.new(-5, 6.5, -5),
		lampColor,
		Enum.Material.Neon
	)
end

local function signColor(item: CosmeticCatalog.Cosmetic?): Color3
	return if item then item.Color else DEFAULT_SIGN
end

--[[
	A small cafe corner that shows the wallpaper, floor, lighting, and sign it
	is given, so the wardrobe can try an item on before it is bought.
]]
return function(props: Props): Frame
	const world = create("Model")({ Name = "Room" })
	effect(function()
		buildRoom(world, props.Look())
	end)

	const camera = create("Camera")({
		FieldOfView = FIELD_OF_VIEW,
		CFrame = CFrame.lookAt(CAMERA_AT, LOOK_AT),
	})

	return create("Frame")({
		Name = "CafePreview",
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		-- Below the sign, so the room is never covered by it.
		create("Frame")({
			Name = "Stage",
			Size = UDim2.new(1, 0, 1, -SIGN_ROOM),
			Position = UDim2.fromOffset(0, SIGN_ROOM),
			BackgroundTransparency = 1,

			create("ViewportFrame")({
				Name = "Room",
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				Ambient = function()
					const lighting = itemOf(props.Look(), "Lighting")
					return if lighting
						then lighting.Color:Lerp(DEFAULT_AMBIENT, 0.55)
						else DEFAULT_AMBIENT
				end,
				LightColor = function()
					const lighting = itemOf(props.Look(), "Lighting")
					return if lighting
						then lighting.Color:Lerp(DEFAULT_LIGHT, 0.4)
						else DEFAULT_LIGHT
				end,
				LightDirection = Vector3.new(-1, -1.5, -0.6),
				CurrentCamera = camera,

				create("UIAspectRatioConstraint")({ AspectRatio = VIEW_ASPECT }),
				camera,
				world,
			}),
		}),
		create("Frame")({
			Name = "Sign",
			Size = UDim2.new(1, -24, 0, 38),
			Position = UDim2.fromOffset(12, 8),
			BackgroundColor3 = function()
				const item = itemOf(props.Look(), "Sign")
				return if item and item.Style == GOLD_STYLE
					then Color3.new(1, 1, 1)
					else signColor(item)
			end,

			create("UICorner")({ CornerRadius = UDim.new(0, 10) }),
			create("UIStroke")({ Color = Theme.Ink, Transparency = 0.6, Thickness = 2 }),
			create("UIGradient")({
				Color = function()
					const item = itemOf(props.Look(), "Sign")
					return if item and item.Style == GOLD_STYLE
						then GOLD_SHADES
						else ColorSequence.new(Color3.new(1, 1, 1))
				end,
				Rotation = 20,
			}),
			create("TextLabel")({
				Name = "Title",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				FontFace = Theme.Font,
				TextSize = 22,
				TextColor3 = function()
					const item = itemOf(props.Look(), "Sign")
					return if item and item.Style == GOLD_STYLE
						then Color3.fromRGB(96, 54, 0)
						else Color3.new(1, 1, 1)
				end,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Text = props.Name,
			}),
		}),
	})
end

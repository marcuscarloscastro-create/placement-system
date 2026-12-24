--!strict

const SNOW = Color3.fromRGB(245, 249, 255)
const SNOW_SHADE = Color3.fromRGB(214, 226, 240)
const COAL = Color3.fromRGB(35, 38, 48)
const CARROT = Color3.fromRGB(255, 140, 40)
const SCARF = Color3.fromRGB(215, 55, 70)
const HOLLY = Color3.fromRGB(46, 130, 70)
const BULB_COLORS = {
	Color3.fromRGB(255, 80, 90),
	Color3.fromRGB(255, 205, 80),
	Color3.fromRGB(110, 220, 130),
	Color3.fromRGB(110, 175, 255),
}

--[[
	The egg shop plaza in the map, as numbers. The map streams in around the
	player, so its parts can't be looked up when the decor goes up. Keep in
	sync with Workspace.Map.Plaza.
]]
const STONE_TOP_MIDDLE = Vector3.new(-250, 0.3, 0)
const SIGN_POSITION = Vector3.new(-261.7, 10.5, 0)
const SIGN_SIZE = Vector3.new(0.6, 3, 14)
const AWNING_SIZE = Vector3.new(6, 0.4, 3.6667)
const AWNING_Y = 8.6
const AWNING_X = -260
const AWNING_Z = { -9.1667, -5.5, -1.8333, 1.8333, 5.5, 9.1667 }

-- Where the snowmen stand, as an offset from the middle of the plaza stone.
const SNOWMEN = {
	Vector3.new(12, 0, -17),
	Vector3.new(12, 0, 17),
	Vector3.new(24, 0, 24),
}
-- Snow piles at the plaza edge: offset from the stone's middle, then size.
const PILES = {
	{ Offset = Vector3.new(-26, 0, -28), Size = Vector3.new(7, 2.4, 5) },
	{ Offset = Vector3.new(-26, 0, 28), Size = Vector3.new(6, 2, 5) },
	{ Offset = Vector3.new(28, 0, -29), Size = Vector3.new(8, 2.6, 5) },
	{ Offset = Vector3.new(29, 0, 4), Size = Vector3.new(5, 1.8, 6) },
	{ Offset = Vector3.new(4, 0, 30), Size = Vector3.new(7, 2.2, 4) },
	{ Offset = Vector3.new(0, 0, -30), Size = Vector3.new(6, 2, 4) },
}
const WREATH_RADIUS = 1.3
const WREATH_LEAVES = 12

local Module = {}

local function part(parent: Instance, shape: Enum.PartType, size: Vector3, cframe: CFrame): Part
	const piece = Instance.new("Part")
	piece.Shape = shape
	piece.Size = size
	piece.CFrame = cframe
	piece.Anchored = true
	piece.CanCollide = false
	piece.CanQuery = false
	piece.CanTouch = false
	piece.CastShadow = false
	piece.Material = Enum.Material.SmoothPlastic
	piece.Color = SNOW
	piece.Parent = parent
	return piece
end

local function ball(parent: Instance, diameter: number, position: Vector3, color: Color3): Part
	const piece = part(parent, Enum.PartType.Ball, Vector3.one * diameter, CFrame.new(position))
	piece.Color = color
	return piece
end

-- A snowman standing on the ground at a position, its face toward facing.
local function snowman(parent: Instance, ground: Vector3, facing: Vector3)
	const model = Instance.new("Model")
	model.Name = "Snowman"
	const toward = CFrame.lookAt(ground, Vector3.new(facing.X, ground.Y, facing.Z))
	local function at(offset: Vector3): Vector3
		return (toward * CFrame.new(offset)).Position
	end
	ball(model, 3.2, at(Vector3.new(0, 1.6, 0)), SNOW)
	ball(model, 2.4, at(Vector3.new(0, 4.2, 0)), SNOW)
	ball(model, 1.6, at(Vector3.new(0, 6, 0)), SNOW)
	-- Faces -Z in its own space, so the face is at negative Z.
	ball(model, 0.28, at(Vector3.new(-0.35, 6.25, -0.7)), COAL)
	ball(model, 0.28, at(Vector3.new(0.35, 6.25, -0.7)), COAL)
	part(model, Enum.PartType.Block, Vector3.new(0.3, 0.3, 1), toward * CFrame.new(0, 5.95, -1.1)).Color =
		CARROT
	for index = 1, 3 do
		ball(model, 0.3, at(Vector3.new(0, 4.9 - index * 0.5, -1.15)), COAL)
	end
	-- The scarf, a ring around the neck.
	part(
		model,
		Enum.PartType.Cylinder,
		Vector3.new(0.45, 1.9, 1.9),
		toward * CFrame.new(0, 5.2, 0) * CFrame.Angles(0, 0, math.rad(90))
	).Color =
		SCARF
	-- The hat: a brim and a crown.
	part(
		model,
		Enum.PartType.Cylinder,
		Vector3.new(0.15, 1.9, 1.9),
		toward * CFrame.new(0, 6.75, 0) * CFrame.Angles(0, 0, math.rad(90))
	).Color =
		COAL
	part(
		model,
		Enum.PartType.Cylinder,
		Vector3.new(1, 1.1, 1.1),
		toward * CFrame.new(0, 7.3, 0) * CFrame.Angles(0, 0, math.rad(90))
	).Color =
		COAL
	model.Parent = parent
end

-- A ring of holly leaves with a red bow, flat against a sign facing +X.
local function wreath(parent: Instance, center: Vector3)
	const model = Instance.new("Model")
	model.Name = "Wreath"
	for index = 1, WREATH_LEAVES do
		const angle = index / WREATH_LEAVES * math.pi * 2
		ball(
			model,
			0.7,
			center + Vector3.new(0, math.sin(angle), math.cos(angle)) * WREATH_RADIUS,
			HOLLY
		)
	end
	ball(model, 0.55, center + Vector3.new(0.1, -WREATH_RADIUS, 0), SCARF)
	model.Parent = parent
end

-- A steady row of colored bulbs along the edge of the egg shop's awnings.
local function lights(parent: Instance)
	const model = Instance.new("Model")
	model.Name = "Lights"
	for awningIndex, z in AWNING_Z do
		const middle = Vector3.new(AWNING_X, AWNING_Y, z)
		const front = middle + Vector3.new(AWNING_SIZE.X / 2, -0.3, 0)
		for step = 0, 2 do
			const offset = (step - 1) * AWNING_SIZE.Z / 3
			const bulb = ball(model, 0.55, front + Vector3.new(0.1, 0, offset), SNOW)
			bulb.Color = BULB_COLORS[(awningIndex * 3 + step) % #BULB_COLORS + 1]
			bulb.Material = Enum.Material.Neon
		end
		-- Snow settled on top of the awning.
		part(
			model,
			Enum.PartType.Block,
			Vector3.new(AWNING_SIZE.X + 0.2, 0.35, AWNING_SIZE.Z + 0.2),
			CFrame.new(middle + Vector3.new(0, AWNING_SIZE.Y / 2 + 0.17, 0))
		)
	end
	model.Parent = parent
end

--[[
	Builds the Snow Day decor around the egg shop plaza: snowmen, wreaths on
	the shop sign, string lights and snow on the awnings, and snow piles at the
	edge.
]]
function Module.build(): Instance
	const folder = Instance.new("Folder")
	folder.Name = "SnowDayDecor"

	for _, offset in SNOWMEN do
		snowman(folder, STONE_TOP_MIDDLE + offset, STONE_TOP_MIDDLE)
	end
	for _, pile in PILES do
		const position = STONE_TOP_MIDDLE + pile.Offset + Vector3.yAxis * pile.Size.Y * 0.3
		part(folder, Enum.PartType.Ball, pile.Size, CFrame.new(position)).Color = SNOW_SHADE
	end

	const faceX = SIGN_POSITION.X + SIGN_SIZE.X / 2 + 0.2
	for _, side in { -1, 1 } do
		wreath(
			folder,
			Vector3.new(faceX, SIGN_POSITION.Y, SIGN_POSITION.Z + side * SIGN_SIZE.Z / 2)
		)
	end
	lights(folder)

	return folder
end

return Module

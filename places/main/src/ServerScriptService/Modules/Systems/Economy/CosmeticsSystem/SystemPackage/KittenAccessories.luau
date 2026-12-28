--!strict

--[[
	Draws kitten cosmetics out of shaped parts and attaches them to a kitten
	model. Every piece is placed from the breed's measured fit (see
	KittenFits), so a hat sits on the skull between the ears and a pair of
	glasses sits on the face of each breed. Models face -Z with their pivot at the
	feet, and the parts stay anchored, so the accessories move with the model.

	Wings are the one moving piece: they rest folded and flap now and then,
	driven by one Heartbeat connection that only touches wings that are near
	the camera and mid-flap.
]]

const RunService = game:GetService("RunService")

const CosmeticCatalog = require("./CosmeticCatalog")
const KittenFits = require("./KittenFits")

type Fit = KittenFits.Fit

const FOLDER_NAME = "Cosmetics"
const FELT = Enum.Material.Fabric
const WHITE = Color3.new(1, 1, 1)
const BLACK = Color3.new(0, 0, 0)

-- Wing motion. Angles are radians, positive raises the wing tips.
const WING_REST_ANGLE = 0.5
const WING_FLAP_COUNT = 3
const WING_FLAP_SECONDS = 1.5
const WING_FLAP_RAISE = 0.55
const WING_FLAP_LOWER = 0.45
const WING_MIN_WAIT = 5
const WING_MAX_WAIT = 9
-- Wings farther than this from the camera stay still.
const WING_ANIMATION_RANGE = 60
-- Wings are drawn at this fraction of the lengths their feathers are written with.
const WING_SCALE = 0.72

type Shape = "Ball" | "Block" | "Disc"

-- Where the pieces go, in the model's own space.
type Frame = {
	Pivot: CFrame,
	Fit: Fit,
}

-- One wing part and where it sits relative to its wing's hinge.
type WingPart = {
	Part: Part,
	Local: CFrame,
	Side: number,
}

type WingRig = {
	Folder: Folder,
	Pivot: CFrame,
	-- Hinge frame per side, keyed -1 and 1, in model space.
	Hinges: { [number]: CFrame },
	Parts: { WingPart },
	Model: Model,
	NextFlapAt: number,
	FlapStartedAt: number?,
}

type Builder = (Folder, Frame, CosmeticCatalog.Cosmetic) -> WingRig?

local Module = {}

local random = Random.new()
local rigs: { WingRig } = {}
local heartbeat: RBXScriptConnection? = nil

local function findPart(model: Model, names: { string }): BasePart?
	for _, name in names do
		const found = model:FindFirstChild(name, true)
		if found and found:IsA("BasePart") then
			return found
		end
	end
	return nil
end

-- A fit worked out from the meshes' bounding boxes, for a model nobody measured.
local function estimateFit(head: BasePart, body: BasePart, pivot: CFrame): Fit
	const headAt = pivot:PointToObjectSpace(head.Position)
	const bodyAt = pivot:PointToObjectSpace(body.Position)
	const bodyTop = bodyAt.Y + body.Size.Y / 2
	const bodyBottom = bodyAt.Y - body.Size.Y / 2
	const rows = {}
	for index = 0, 7 do
		const t = index / 7
		const shrink = 1 - 0.2 * t * t
		table.insert(rows, {
			bodyTop - 0.06 - (bodyTop - bodyBottom - 0.16) * t,
			bodyAt.X,
			bodyAt.Z,
			body.Size.X / 2 * 0.9 * shrink,
			body.Size.Z / 2 * 0.85 * shrink,
		})
	end
	return {
		Crown = Vector3.new(headAt.X, headAt.Y + head.Size.Y / 2 - 0.2, headAt.Z),
		Dome = Vector2.new(head.Size.X * 0.42, head.Size.Z * 0.4),
		Tilt = Vector2.zero,
		Head = {
			headAt.X + head.Size.X * 0.45,
			headAt.X - head.Size.X * 0.45,
			headAt.Z - head.Size.Z * 0.5,
			headAt.Z + head.Size.Z * 0.5,
		},
		ChinY = headAt.Y - head.Size.Y / 2 + 0.05,
		Face = {
			headAt.Y + head.Size.Y * 0.1,
			head.Size.X * 0.14,
			headAt.Z - head.Size.Z * 0.5,
			headAt.Z - head.Size.Z * 0.45,
			headAt.X + head.Size.X * 0.45,
			headAt.Z - head.Size.Z * 0.1,
			headAt.X,
		},
		Body = rows,
	}
end

local function readFrame(model: Model): Frame?
	const pivot = model:GetPivot()
	const measured = KittenFits.get(model.Name)
	if measured then
		return { Pivot = pivot, Fit = measured }
	end
	const head = findPart(model, { "Head", "head_geom" })
	const body = findPart(model, { "Body", "body_geom" })
	if not head or not body then
		return nil
	end
	return { Pivot = pivot, Fit = estimateFit(head, body, pivot) }
end

-- The torso's cross section at a height: center x and z, half width and depth.
local function sectionAt(frame: Frame, height: number): (number, number, number, number)
	const rows = frame.Fit.Body
	const first = rows[1]
	if height >= first[1] then
		return first[2], first[3], first[4], first[5]
	end
	for index = 2, #rows do
		const upper = rows[index - 1]
		const lower = rows[index]
		if height >= lower[1] then
			const t = (upper[1] - height) / (upper[1] - lower[1])
			return upper[2] + (lower[2] - upper[2]) * t,
				upper[3] + (lower[3] - upper[3]) * t,
				upper[4] + (lower[4] - upper[4]) * t,
				upper[5] + (lower[5] - upper[5]) * t
		end
	end
	const last = rows[#rows]
	return last[2], last[3], last[4], last[5]
end

local function shade(color: Color3, amount: number): Color3
	return if amount >= 0 then color:Lerp(WHITE, amount) else color:Lerp(BLACK, -amount)
end

--[[
	Adds one part. `size` is the visible size: for a Disc it is the width and
	depth of the ellipse and its height, standing upright. `placement` is in
	the model's space.
]]
local function add(
	folder: Folder,
	frame: Frame,
	shape: Shape,
	size: Vector3,
	placement: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	const part = Instance.new("Part")
	local placed = placement
	if shape == "Ball" then
		-- A Ball part draws as a sphere as wide as its shortest side, so a
		-- stretched one is a block wearing a sphere mesh.
		if size.X ~= size.Y or size.Y ~= size.Z then
			part.Shape = Enum.PartType.Block
			const mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		else
			part.Shape = Enum.PartType.Ball
		end
		part.Size = size
	elseif shape == "Disc" then
		-- A cylinder's axis is its X, so stand it up and swap the sizes to match.
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(size.Y, size.X, size.Z)
		placed = placement * CFrame.Angles(0, 0, math.pi / 2)
	else
		part.Shape = Enum.PartType.Block
		part.Size = size
	end
	part.CFrame = frame.Pivot * placed
	part.Color = color
	part.Material = material or FELT
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = folder
	return part
end

local function ball(
	folder: Folder,
	frame: Frame,
	size: Vector3,
	placement: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	return add(folder, frame, "Ball", size, placement, color, material)
end

local function disc(
	folder: Folder,
	frame: Frame,
	width: number,
	depth: number,
	height: number,
	placement: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	return add(folder, frame, "Disc", Vector3.new(width, height, depth), placement, color, material)
end

-- The frame a hat sits in: on the crown, leaning with the skull.
local function hatFrame(frame: Frame, rake: number): CFrame
	const fit = frame.Fit
	return CFrame.new(fit.Crown.X, fit.Crown.Y - 0.17, fit.Crown.Z)
		* CFrame.Angles(fit.Tilt.X * 0.8 + rake, 0, fit.Tilt.Y * 0.8)
end

-- Half the width and depth of the base of a hat that fits between the ears.
local function hatRadii(frame: Frame, scale: number): (number, number)
	return frame.Fit.Dome.X * 0.7 * scale, frame.Fit.Dome.Y * 0.82 * scale
end

-- The height just under the chin where collars and scarves go.
local function neckHeight(frame: Frame): number
	return frame.Fit.ChinY - 0.02
end

const builders: { [string]: Builder } = {}

function builders.PartyHat(folder, frame, item)
	const base = hatFrame(frame, 0.1)
	const radiusX, radiusZ = hatRadii(frame, 0.85)
	const accent = item.Accent or WHITE
	const light = shade(item.Color, 0.35)
	-- A tall cone built from thin discs, striped in bands of four.
	const steps = 24
	const height = 1.55
	const rise = height / steps
	for index = 0, steps - 1 do
		const taper = 1 - (index / steps) * 0.97
		disc(
			folder,
			frame,
			radiusX * 2 * taper,
			radiusZ * 2 * taper,
			rise * 1.6,
			base * CFrame.new(0, rise * index + rise * 0.5, 0),
			if math.floor(index / 4) % 2 == 0 then item.Color else light
		)
	end
	disc(folder, frame, radiusX * 2.1, radiusZ * 2.1, 0.07, base * CFrame.new(0, 0.03, 0), accent)
	ball(folder, frame, Vector3.one * 0.24, base * CFrame.new(0, height + 0.02, 0), accent)
	-- Polka dots up the cone.
	for dot = 1, 7 do
		const t = 0.08 + dot * 0.11
		const angle = dot * 2.4
		const taper = 1 - t * 0.97
		ball(
			folder,
			frame,
			Vector3.one * 0.09,
			base
				* CFrame.new(
					math.cos(angle) * radiusX * taper * 0.98,
					height * t,
					math.sin(angle) * radiusZ * taper * 0.98
				),
			accent
		)
	end
	return nil
end

function builders.Beanie(folder, frame, item)
	const base = hatFrame(frame, 0.05)
	const radiusX, radiusZ = hatRadii(frame, 1.12)
	const accent = item.Accent or WHITE
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 2.05, radiusX * 1.75, radiusZ * 2.05),
		base * CFrame.new(0, 0.1, 0),
		item.Color
	)
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 2.2, 0.34, radiusZ * 2.2),
		base * CFrame.new(0, 0.03, 0),
		accent
	)
	const top = 0.1 + radiusX * 0.875
	ball(folder, frame, Vector3.one * 0.36, base * CFrame.new(0, top + 0.08, 0), accent)
	for fluff = 1, 5 do
		const angle = fluff / 5 * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.one * 0.18,
			base * CFrame.new(math.cos(angle) * 0.16, top + 0.1, math.sin(angle) * 0.16),
			accent
		)
	end
	return nil
end

function builders.Cap(folder, frame, item)
	const base = hatFrame(frame, 0.1)
	const radiusX, radiusZ = hatRadii(frame, 1.2)
	const accent = item.Accent or WHITE
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 2.2, radiusX * 0.95, radiusZ * 2.2),
		base * CFrame.new(0, 0.12, 0),
		item.Color
	)
	disc(folder, frame, radiusX * 2.05, radiusZ * 2.05, 0.14, base * CFrame.new(0, 0.05, 0), accent)
	disc(
		folder,
		frame,
		radiusX * 2.0,
		radiusZ * 2.0,
		0.08,
		base * CFrame.new(0, 0.18, 0),
		shade(item.Color, -0.15)
	)
	ball(folder, frame, Vector3.one * 0.14, base * CFrame.new(0, 0.12 + radiusX * 0.47, 0), accent)
	-- The visor over the brow.
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 1.5, 0.07, 0.5),
		base * CFrame.new(0, 0.02, -radiusZ * 1.02) * CFrame.Angles(0.28, 0, 0),
		shade(item.Color, -0.2)
	)
	return nil
end

function builders.Crown(folder, frame, item)
	const base = hatFrame(frame, 0.04)
	const radiusX, radiusZ = hatRadii(frame, 0.95)
	const gem = item.Accent or Color3.fromRGB(230, 70, 90)
	const metal = Enum.Material.Metal
	-- The velvet cap showing inside the crown.
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 1.8, 0.5, radiusZ * 1.8),
		base * CFrame.new(0, 0.18, 0),
		shade(gem, -0.2)
	)
	disc(
		folder,
		frame,
		radiusX * 2.05,
		radiusZ * 2.05,
		0.24,
		base * CFrame.new(0, 0.1, 0),
		item.Color,
		metal
	)
	disc(
		folder,
		frame,
		radiusX * 2.12,
		radiusZ * 2.12,
		0.05,
		base * CFrame.new(0, 0.02, 0),
		shade(item.Color, -0.2),
		metal
	)
	for point = 1, 5 do
		const angle = math.pi / 2 + (point - 1) / 5 * math.pi * 2
		const x = math.cos(angle) * radiusX * 0.98
		const z = -math.sin(angle) * radiusZ * 0.98
		-- A diamond standing on the band, its flat face turned outward.
		const spike = base
			* CFrame.new(x, 0.36, z)
			* CFrame.Angles(0, math.atan2(x / radiusX, z / radiusZ), math.pi / 4)
		add(folder, frame, "Block", Vector3.new(0.26, 0.26, 0.07), spike, item.Color, metal)
		ball(folder, frame, Vector3.one * 0.12, base * CFrame.new(x, 0.55, z), gem)
	end
	ball(
		folder,
		frame,
		Vector3.new(0.2, 0.2, 0.12),
		base * CFrame.new(0, 0.12, -radiusZ * 1.03),
		gem
	)
	return nil
end

-- A soft stalk: overlapping ellipsoids along a path that narrows toward its end.
local function stalk(
	folder: Folder,
	frame: Frame,
	base: CFrame,
	count: number,
	length: number,
	roundness: number,
	pathAt: (number) -> Vector3,
	widthAt: (number) -> (number, number),
	color: Color3
)
	const spacing = length / count
	for index = 0, count do
		const t = index / count
		const width, depth = widthAt(t)
		const at = pathAt(t)
		-- Each blob lies along the path, so a bend stays smooth.
		const tangent = pathAt(math.min(t + 0.02, 1)) - pathAt(math.max(t - 0.02, 0))
		ball(
			folder,
			frame,
			Vector3.new(
				width,
				math.max(spacing * 3.4, math.max(width, depth) * roundness, 0.1),
				depth
			),
			base * CFrame.lookAt(at, at + tangent) * CFrame.Angles(-math.pi / 2, 0, 0),
			color
		)
	end
end

-- One flat triangle, drawn as two wedges. The points are in the model's space.
local function triangle(
	folder: Folder,
	frame: Frame,
	pointA: Vector3,
	pointB: Vector3,
	pointC: Vector3,
	thickness: number,
	color: Color3,
	material: Enum.Material?
)
	local a, b, c = pointA, pointB, pointC
	const lengthAB, lengthAC, lengthBC = (b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude
	-- The wedges share the longest edge's perpendicular, so it must be BC.
	if lengthAB > lengthAC and lengthAB > lengthBC then
		c, a = a, c
	elseif lengthAC > lengthBC and lengthAC > lengthAB then
		a, b = b, a
	end
	const ab, ac, bc = b - a, c - a, c - b
	const right = ac:Cross(ab).Unit
	const up = bc:Cross(right).Unit
	const back = bc.Unit
	const height = math.abs(ab:Dot(up))
	for half = 1, 2 do
		const wedge = Instance.new("WedgePart")
		const edge = if half == 1 then ab else ac
		wedge.Size = Vector3.new(thickness, height, math.abs(edge:Dot(back)))
		wedge.CFrame = frame.Pivot
			* if half == 1
				then CFrame.fromMatrix((a + b) / 2, right, up, back)
				else CFrame.fromMatrix((a + c) / 2, -right, up, -back)
		wedge.Color = color
		wedge.Material = material or FELT
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.CanQuery = false
		wedge.CanTouch = false
		wedge.CastShadow = false
		wedge.Parent = folder
	end
end

-- A flat five-point star in the XY plane of `placement`, facing -Z.
local function star(
	folder: Folder,
	frame: Frame,
	placement: CFrame,
	radius: number,
	thickness: number,
	color: Color3,
	material: Enum.Material?
)
	const points = {}
	for index = 0, 9 do
		const angle = math.pi / 2 + index * math.pi / 5
		const reach = if index % 2 == 0 then radius else radius * 0.45
		table.insert(
			points,
			placement * Vector3.new(math.cos(angle) * reach, math.sin(angle) * reach, 0)
		)
	end
	const center = placement.Position
	for index = 1, 10 do
		triangle(
			folder,
			frame,
			center,
			points[index],
			points[index % 10 + 1],
			thickness,
			color,
			material
		)
	end
end

-- A flower facing -Z of `placement`: five petals round a bright heart.
local function flower(
	folder: Folder,
	frame: Frame,
	placement: CFrame,
	size: number,
	petal: Color3,
	heart: Color3
)
	for index = 0, 4 do
		const angle = index / 5 * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.new(size * 0.55, size * 0.55, size * 0.32),
			placement * CFrame.new(math.cos(angle) * size * 0.34, math.sin(angle) * size * 0.34, 0),
			petal
		)
	end
	ball(
		folder,
		frame,
		Vector3.new(size * 0.4, size * 0.4, size * 0.3),
		placement * CFrame.new(0, 0, -size * 0.1),
		heart
	)
end

function builders.ChefHat(folder, frame, item)
	const base = hatFrame(frame, 0.06)
	const radiusX, radiusZ = hatRadii(frame, 1.0)
	const fold = item.Accent or WHITE
	-- The pleated band, then a tall cloud of puffs.
	disc(folder, frame, radiusX * 2.1, radiusZ * 2.1, 0.3, base * CFrame.new(0, 0.1, 0), fold)
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 2.0, 0.5, radiusZ * 2.0),
		base * CFrame.new(0, 0.3, 0),
		item.Color
	)
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 2.5, 0.7, radiusZ * 2.5),
		base * CFrame.new(0, 0.62, 0),
		item.Color
	)
	for puff = 1, 6 do
		const angle = puff / 6 * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.new(radiusX * 0.95, 0.5, radiusZ * 0.95),
			base
				* CFrame.new(
					math.cos(angle) * radiusX * 0.82,
					0.84,
					math.sin(angle) * radiusZ * 0.82
				),
			item.Color
		)
	end
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 1.5, 0.6, radiusZ * 1.5),
		base * CFrame.new(0, 0.98, 0),
		shade(item.Color, 0.04)
	)
	return nil
end

function builders.FlowerCrown(folder, frame, item)
	const base = hatFrame(frame, 0.02)
	const radiusX, radiusZ = hatRadii(frame, 1.1)
	const petals = { item.Accent or WHITE, WHITE, Color3.fromRGB(255, 226, 120) }
	const heart = Color3.fromRGB(255, 196, 60)
	const leaf = shade(item.Color, -0.05)
	-- A wreath of leaves round the skull.
	const leaves = 16
	for index = 0, leaves - 1 do
		const angle = index / leaves * math.pi * 2
		const x, z = math.cos(angle) * radiusX, math.sin(angle) * radiusZ
		ball(
			folder,
			frame,
			Vector3.new(0.3, 0.13, 0.17),
			base * CFrame.new(x, 0.04, z) * CFrame.Angles(0, -angle + math.pi / 2, 0.15),
			if index % 2 == 0 then leaf else shade(leaf, 0.12)
		)
	end
	-- Blooms, one dead centre at the brow.
	const blooms = 7
	for index = 0, blooms - 1 do
		const angle = -math.pi / 2 + (index / blooms) * math.pi * 2
		const x, z = math.cos(angle) * radiusX * 1.02, math.sin(angle) * radiusZ * 1.02
		const at = Vector3.new(x, 0.1, z)
		const outward = Vector3.new(math.cos(angle) * 0.9, 0.55, math.sin(angle) * 0.9)
		flower(
			folder,
			frame,
			base * CFrame.lookAt(at, at + outward),
			if index == 0 then 0.46 else 0.38,
			petals[index % 3 + 1],
			heart
		)
	end
	return nil
end

function builders.WizardHat(folder, frame, item)
	const base = hatFrame(frame, 0.08)
	const radiusX, radiusZ = hatRadii(frame, 0.95)
	const gold = item.Accent or Color3.fromRGB(255, 205, 64)
	const height = 1.6
	const bend = 0.85
	local function pathAt(t: number): Vector3
		return Vector3.new(t * 0.05, 0.1 + height * t, bend * t ^ 2.2)
	end
	local function widthAt(t: number): (number, number)
		const taper = 1 - t * 0.93
		return radiusX * 2 * taper, radiusZ * 2 * taper
	end
	-- The brim is long front to back, so it clears the ears at the sides.
	disc(
		folder,
		frame,
		radiusX * 3.0,
		radiusZ * 3.4,
		0.09,
		base * CFrame.new(0, 0.04, 0),
		shade(item.Color, -0.12)
	)
	stalk(folder, frame, base, 26, height, 0, pathAt, widthAt, item.Color)
	disc(folder, frame, radiusX * 2.3, radiusZ * 2.4, 0.2, base * CFrame.new(0, 0.14, 0), gold)
	ball(folder, frame, Vector3.one * 0.14, base * CFrame.new(pathAt(1)), gold)
	-- Gold stars on the cone, lying flat on its slanted, bent surface.
	const slant = math.atan(radiusX * 0.93 / height)
	for _, mark in { { 0.3, -0.08, 0.2 }, { 0.5, 0.1, 0.14 }, { 0.67, -0.04, 0.1 } } do
		const t = mark[1]
		const taper = 1 - t * 0.93
		const tangent = (pathAt(t + 0.02) - pathAt(t - 0.02)).Unit
		const outward = Vector3.new(0, tangent.Z, -tangent.Y)
		const normal = outward * math.cos(slant) + tangent * math.sin(slant)
		const at = pathAt(t) + outward * radiusZ * taper * 0.99 + Vector3.new(mark[2], 0, 0)
		star(folder, frame, base * CFrame.lookAt(at, at + normal), mark[3], 0.03, gold, nil)
	end
	return nil
end

function builders.SunHat(folder, frame, item)
	const base = hatFrame(frame, 0.04)
	const radiusX, radiusZ = hatRadii(frame, 1.0)
	const ribbon = item.Accent or Color3.fromRGB(240, 110, 120)
	const weave = shade(item.Color, -0.1)
	-- A wide brim that dips a little in front, ringed like woven straw.
	const brim = base * CFrame.new(0, 0.03, 0) * CFrame.Angles(0.06, 0, 0)
	disc(folder, frame, radiusX * 3.1, radiusZ * 3.5, 0.08, brim, item.Color)
	for _, ring in { 0.55, 0.8 } do
		disc(
			folder,
			frame,
			radiusX * 3.1 * ring,
			radiusZ * 3.5 * ring,
			0.088,
			brim * CFrame.new(0, 0.002, 0),
			if ring < 0.7 then weave else shade(item.Color, 0.05)
		)
	end
	ball(
		folder,
		frame,
		Vector3.new(radiusX * 2.0, 0.78, radiusZ * 2.0),
		base * CFrame.new(0, 0.27, 0),
		item.Color
	)
	disc(folder, frame, radiusX * 2.04, radiusZ * 2.04, 0.17, base * CFrame.new(0, 0.12, 0), ribbon)
	-- A bow and a bloom on the ribbon, at the side.
	const side = base * CFrame.new(radiusX * 1.0, 0.12, -radiusZ * 0.35)
	for _, flip in { -1, 1 } do
		ball(
			folder,
			frame,
			Vector3.new(0.12, 0.2, 0.3),
			side * CFrame.new(0.05, 0, flip * 0.16) * CFrame.Angles(flip * 0.45, 0, 0),
			ribbon
		)
	end
	ball(folder, frame, Vector3.new(0.14, 0.16, 0.16), side, shade(ribbon, -0.12))
	flower(
		folder,
		frame,
		base
			* CFrame.lookAt(
				Vector3.new(radiusX * 0.7, 0.34, -radiusZ * 0.78),
				Vector3.new(radiusX * 1.4, 0.55, -radiusZ * 1.6)
			),
		0.3,
		WHITE,
		Color3.fromRGB(255, 196, 60)
	)
	return nil
end

function builders.SantaHat(folder, frame, item)
	const base = hatFrame(frame, 0.06)
	const radiusX, radiusZ = hatRadii(frame, 1.0)
	const fur = item.Accent or WHITE
	-- Straight up, then curling back over the head into a droop.
	const rise = 0.55
	const curl = 0.5
	const sweep = 1.9
	const length = rise + curl * sweep
	local function pathAt(t: number): Vector3
		const along = t * length
		if along <= rise then
			return Vector3.new(0, 0.1 + along, 0)
		end
		const angle = (along - rise) / curl
		return Vector3.new(0, 0.1 + rise + curl * math.sin(angle), curl * (1 - math.cos(angle)))
	end
	local function widthAt(t: number): (number, number)
		const taper = 1 - t * 0.75
		return radiusX * 2 * taper, radiusZ * 2 * taper
	end
	stalk(folder, frame, base, 26, length, 0.62, pathAt, widthAt, item.Color)
	-- The fur brim: a plush roll of puffs round the head.
	const puffs = 14
	for index = 0, puffs - 1 do
		const angle = index / puffs * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.new(0.3, 0.3, 0.3),
			base
				* CFrame.new(
					math.cos(angle) * radiusX * 1.02,
					0.07,
					math.sin(angle) * radiusZ * 1.02
				),
			fur
		)
	end
	disc(folder, frame, radiusX * 2.0, radiusZ * 2.0, 0.28, base * CFrame.new(0, 0.1, 0), fur)
	ball(
		folder,
		frame,
		Vector3.one * 0.36,
		base * CFrame.new(pathAt(1) + Vector3.new(0, -0.08, 0.02)),
		fur
	)
	return nil
end

-- A collar band and the front point under the chin, shared by neck pieces.
local function collar(folder: Folder, frame: Frame, grow: number, height: number, color: Color3)
	const y = neckHeight(frame)
	const cx, cz, rx, rz = sectionAt(frame, y)
	disc(
		folder,
		frame,
		(rx * 0.96 + grow) * 2,
		(rz * 0.96 + grow) * 2,
		height,
		CFrame.new(cx, y, cz),
		color,
		nil
	)
end

local function neckFront(frame: Frame, drop: number, out: number): Vector3
	const y = neckHeight(frame) - drop
	const cx, cz, _, rz = sectionAt(frame, y)
	return Vector3.new(cx, y, cz - rz - out)
end

function builders.Bow(folder, frame, item)
	collar(folder, frame, 0.05, 0.12, shade(item.Color, -0.1))
	const at = neckFront(frame, 0.1, 0.02)
	const knot = CFrame.new(at)
	for _, side in { -1, 1 } do
		ball(
			folder,
			frame,
			Vector3.new(0.44, 0.3, 0.14),
			knot * CFrame.new(side * 0.25, 0.02, 0) * CFrame.Angles(0, 0, side * 0.3),
			item.Color
		)
		ball(
			folder,
			frame,
			Vector3.new(0.26, 0.16, 0.16),
			knot * CFrame.new(side * 0.24, 0.02, -0.02) * CFrame.Angles(0, 0, side * 0.3),
			shade(item.Color, 0.28)
		)
		add(
			folder,
			frame,
			"Block",
			Vector3.new(0.12, 0.34, 0.05),
			knot * CFrame.new(side * 0.1, -0.24, 0.0) * CFrame.Angles(0, 0, side * 0.3),
			item.Color
		)
	end
	ball(folder, frame, Vector3.new(0.2, 0.2, 0.18), knot, shade(item.Color, -0.15))
	return nil
end

function builders.Bell(folder, frame, item)
	const accent = item.Accent or Color3.fromRGB(255, 205, 64)
	collar(folder, frame, 0.06, 0.13, item.Color)
	collar(folder, frame, 0.075, 0.04, shade(item.Color, 0.25))
	const at = neckFront(frame, 0.16, 0.08)
	const metal = Enum.Material.Metal
	ball(folder, frame, Vector3.one * 0.3, CFrame.new(at), accent, metal)
	add(
		folder,
		frame,
		"Block",
		Vector3.new(0.24, 0.03, 0.03),
		CFrame.new(at + Vector3.new(0, -0.05, -0.145)),
		shade(accent, -0.55)
	)
	ball(
		folder,
		frame,
		Vector3.one * 0.06,
		CFrame.new(at + Vector3.new(0, -0.09, -0.15)),
		shade(accent, -0.55)
	)
	disc(
		folder,
		frame,
		0.16,
		0.16,
		0.05,
		CFrame.new(at + Vector3.new(0, 0.17, 0.02)),
		shade(accent, -0.2),
		metal
	)
	return nil
end

function builders.Scarf(folder, frame, item)
	const accent = item.Accent or WHITE
	const y = neckHeight(frame)
	const cx, cz, rx, rz = sectionAt(frame, y)
	disc(folder, frame, (rx + 0.1) * 2, (rz + 0.1) * 2, 0.24, CFrame.new(cx, y, cz), item.Color)
	disc(
		folder,
		frame,
		(rx + 0.115) * 2,
		(rz + 0.115) * 2,
		0.06,
		CFrame.new(cx, y + 0.02, cz),
		accent
	)
	disc(
		folder,
		frame,
		(rx + 0.09) * 2,
		(rz + 0.09) * 2,
		0.2,
		CFrame.new(cx, y - 0.14, cz) * CFrame.Angles(0.12, 0, 0.1),
		item.Color
	)
	-- The knot and the two tails hanging down the chest.
	const front = Vector3.new(cx - rx * 0.4, y - 0.04, cz - rz - 0.1)
	ball(folder, frame, Vector3.new(0.3, 0.28, 0.24), CFrame.new(front), shade(item.Color, -0.08))
	for tail = 1, 2 do
		const length = if tail == 1 then 0.78 else 0.55
		const sway = if tail == 1 then 0.08 else -0.1
		const top = front + Vector3.new(0.02 + (tail - 1) * 0.1, -0.12, -0.04)
		const segments = 4
		for segment = 1, segments do
			const piece = length / segments
			add(
				folder,
				frame,
				"Block",
				Vector3.new(0.2, piece * 1.04, 0.07),
				CFrame.new(
					top
						+ Vector3.new(
							sway * segment / segments,
							-piece * (segment - 0.5),
							-0.02 * segment
						)
				) * CFrame.Angles(0.12, 0, sway),
				if segment % 2 == 0 then accent else item.Color
			)
		end
	end
	return nil
end

-- Where a pair of glasses sits on the face, in the model's space.
type FaceFrame = {
	-- Halfway between the eyes, and the middle of the head.
	CenterX: number,
	HeadX: number,
	EyeY: number,
	EyeX: number,
	CenterZ: number,
	LensZ: number,
	SideX: number,
	SideZ: number,
	Pitch: number,
}

local function faceFrame(frame: Frame): FaceFrame
	const fit = frame.Fit
	const face = fit.Face
	return {
		CenterX = face[7],
		HeadX = (fit.Head[1] + fit.Head[2]) / 2,
		EyeY = face[1],
		EyeX = face[2],
		CenterZ = face[3],
		LensZ = face[4],
		SideX = face[5],
		SideZ = face[6],
		Pitch = fit.Tilt.X * 0.8,
	}
end

-- A lens plane for one eye: -Z faces out of the face, turned to follow the
-- surface, which falls away from the nose toward the cheeks.
local function lensPlane(face: FaceFrame, side: number): CFrame
	const slope = (face.LensZ - face.CenterZ) / face.EyeX
	return CFrame.new(face.CenterX + side * face.EyeX, face.EyeY, face.LensZ)
		* CFrame.Angles(0, -side * math.atan(slope), 0)
		* CFrame.Angles(face.Pitch, 0, 0)
end

type LensShape = "Round" | "Heart" | "Star"

-- A flat lens of `radius` (half its width) at `placement`, facing -Z.
local function lensShape(
	folder: Folder,
	frame: Frame,
	shape: LensShape,
	placement: CFrame,
	radius: number,
	thickness: number,
	color: Color3,
	material: Enum.Material?
)
	if shape == "Round" then
		disc(
			folder,
			frame,
			radius * 2,
			radius * 2.05,
			thickness,
			placement * CFrame.Angles(math.pi / 2, 0, 0),
			color,
			material
		)
	elseif shape == "Heart" then
		-- Two round lobes over a square turned on its corner.
		const lobe = radius * 0.586
		for _, flip in { -1, 1 } do
			disc(
				folder,
				frame,
				lobe * 2,
				lobe * 2,
				thickness,
				placement
					* CFrame.new(flip * radius * 0.414, radius * 0.328, 0)
					* CFrame.Angles(math.pi / 2, 0, 0),
				color,
				material
			)
		end
		add(
			folder,
			frame,
			"Block",
			Vector3.new(radius * 1.171, radius * 1.171, thickness),
			placement * CFrame.new(0, -radius * 0.086, 0) * CFrame.Angles(0, 0, math.pi / 4),
			color,
			material
		)
	else
		star(folder, frame, placement, radius * 1.08, thickness, color, material)
	end
end

-- A temple arm curving round the side of the head to just behind the cheek.
local function templeArm(
	folder: Folder,
	frame: Frame,
	face: FaceFrame,
	side: number,
	color: Color3,
	startX: number
)
	const reachX = face.SideX - face.HeadX
	const reachZ = face.SideZ - face.CenterZ
	const lift = 0.035
	local function point(angle: number): Vector3
		return Vector3.new(
			face.HeadX + side * (reachX + lift) * math.sin(angle),
			face.EyeY + 0.02,
			face.SideZ - (reachZ + lift) * math.cos(angle)
		)
	end
	const startAngle = math.asin(math.clamp(startX / (reachX + lift), 0, 0.99))
	-- Past the widest point the arm keeps curving in, into the fur by the ear.
	const endAngle = math.pi / 2 + 0.38
	const steps = 4
	local previous = point(startAngle)
	for step = 1, steps do
		const angle = startAngle + (endAngle - startAngle) * step / steps
		const current = point(angle)
		const length = (current - previous).Magnitude
		add(
			folder,
			frame,
			"Block",
			Vector3.new(0.04, 0.04, length + 0.02),
			CFrame.lookAt((previous + current) / 2, current),
			color,
			Enum.Material.SmoothPlastic
		)
		previous = current
	end
end

local function shades(
	folder: Folder,
	frame: Frame,
	item: CosmeticCatalog.Cosmetic,
	shape: LensShape
)
	const face = faceFrame(frame)
	const radius = math.clamp(face.EyeX * 0.8, 0.19, 0.27)
	const rimColor = item.Accent or BLACK
	const gloss = Enum.Material.SmoothPlastic
	for _, side in { -1, 1 } do
		const plane = lensPlane(face, side)
		-- The rim sits a hair behind the lens, so the lens is the proud part.
		lensShape(
			folder,
			frame,
			shape,
			plane * CFrame.new(0, 0, 0.01),
			radius * 1.16,
			0.06,
			rimColor,
			gloss
		)
		lensShape(
			folder,
			frame,
			shape,
			plane * CFrame.new(0, 0, -0.02),
			radius,
			0.06,
			item.Color,
			gloss
		)
		ball(
			folder,
			frame,
			Vector3.new(radius * 0.42, radius * 0.22, 0.02),
			plane
				* CFrame.new(-side * radius * 0.28, radius * 0.38, -0.055)
				* CFrame.Angles(0, 0, side * 0.55),
			WHITE,
			gloss
		).Transparency =
			0.35
		templeArm(folder, frame, face, side, rimColor, face.EyeX + radius * 1.1)
	end
	-- The bridge over the nose.
	add(
		folder,
		frame,
		"Block",
		Vector3.new(face.EyeX * 0.9, 0.05, 0.05),
		CFrame.new(face.CenterX, face.EyeY + radius * 0.2, face.CenterZ - 0.02)
			* CFrame.Angles(face.Pitch, 0, 0),
		rimColor,
		gloss
	)
end

function builders.RoundShades(folder, frame, item)
	shades(folder, frame, item, "Round")
	return nil
end

function builders.HeartShades(folder, frame, item)
	shades(folder, frame, item, "Heart")
	return nil
end

function builders.StarShades(folder, frame, item)
	shades(folder, frame, item, "Star")
	return nil
end

--[[
	One feather: a flat ellipse leaving the hinge at `angle` in the wing's
	plane. `layer` pushes it a little back so overlapping feathers don't
	flicker.
]]
type Feather = {
	Angle: number,
	Length: number,
	Width: number,
	Layer: number,
	Color: Color3,
}

local function buildWings(
	folder: Folder,
	frame: Frame,
	item: CosmeticCatalog.Cosmetic,
	feathers: { Feather },
	model: Model
): WingRig
	const fit = frame.Fit
	const shoulderY = fit.Body[3][1]
	const cx, cz, rx, rz = sectionAt(frame, shoulderY)
	const rig: WingRig = {
		Folder = folder,
		Pivot = frame.Pivot,
		Hinges = {},
		Parts = {},
		Model = model,
		NextFlapAt = os.clock() + random:NextNumber(1, WING_MAX_WAIT),
		FlapStartedAt = nil,
	}
	for _, side in { -1, 1 } do
		-- Wings leave the shoulder blades and sweep a little backward.
		const hinge = CFrame.new(cx + side * rx * 0.4, shoulderY, cz + rz * 0.8)
			* CFrame.Angles(0, side * -0.18, 0)
		rig.Hinges[side] = hinge
		for _, feather in feathers do
			const length = feather.Length * WING_SCALE
			const width = feather.Width * WING_SCALE
			const reach = 0.1 + length / 2
			const direction = Vector2.new(math.cos(feather.Angle), math.sin(feather.Angle))
			const placement = CFrame.new(
				side * direction.X * reach,
				direction.Y * reach,
				feather.Layer
			) * CFrame.Angles(0, 0, side * feather.Angle)
			const part = add(
				folder,
				frame,
				"Ball",
				Vector3.new(length, width, 0.05),
				hinge * placement,
				feather.Color,
				Enum.Material.SmoothPlastic
			)
			table.insert(rig.Parts, { Part = part, Local = placement, Side = side })
		end
		-- The shoulder joint the feathers fan from.
		const joint = add(
			folder,
			frame,
			"Ball",
			Vector3.one * 0.26,
			hinge,
			item.Accent or item.Color,
			Enum.Material.SmoothPlastic
		)
		table.insert(rig.Parts, { Part = joint, Local = CFrame.identity, Side = side })
	end
	return rig
end

local function poseWings(rig: WingRig, raise: number)
	for _, wingPart in rig.Parts do
		const hinge = rig.Hinges[wingPart.Side]
		wingPart.Part.CFrame = rig.Pivot
			* hinge
			* CFrame.Angles(0, 0, wingPart.Side * raise)
			* wingPart.Local
	end
end

function builders.Wings(folder, frame, item)
	const accent = item.Accent or item.Color
	const feathers: { Feather } = {}
	-- Long flight feathers fanned from the shoulder, then a shorter layer
	-- over them.
	const primaries = {
		{ 62, 0.95 },
		{ 44, 1.3 },
		{ 27, 1.55 },
		{ 10, 1.65 },
		{ -7, 1.5 },
		{ -24, 1.2 },
	}
	for index, row in primaries do
		table.insert(feathers, {
			Angle = math.rad(row[1]),
			Length = row[2],
			Width = 0.42,
			Layer = 0.02 * index,
			Color = shade(item.Color, if index % 2 == 0 then -0.05 else 0),
		})
	end
	const coverts = { { 54, 0.7 }, { 34, 0.95 }, { 14, 1.05 }, { -6, 0.95 } }
	for index, row in coverts do
		table.insert(feathers, {
			Angle = math.rad(row[1]),
			Length = row[2],
			Width = 0.36,
			Layer = 0.16 + 0.02 * index,
			Color = accent,
		})
	end
	const rig = buildWings(folder, frame, item, feathers, folder.Parent :: Model)
	poseWings(rig, WING_REST_ANGLE)
	return rig
end

function builders.ButterflyWings(folder, frame, item)
	const accent = item.Accent or item.Color
	const dark = shade(item.Color, -0.25)
	const feathers: { Feather } = {
		-- Big upper lobe, small lower lobe.
		{ Angle = math.rad(38), Length = 1.55, Width = 1.05, Layer = 0, Color = item.Color },
		{ Angle = math.rad(-30), Length = 1.05, Width = 0.78, Layer = 0.01, Color = item.Color },
		-- Inner pattern.
		{ Angle = math.rad(38), Length = 1.05, Width = 0.68, Layer = 0.04, Color = accent },
		{ Angle = math.rad(-30), Length = 0.62, Width = 0.46, Layer = 0.05, Color = accent },
		-- Spots and veins.
		{
			Angle = math.rad(52),
			Length = 0.26,
			Width = 0.26,
			Layer = 0.08,
			Color = shade(accent, 0.4),
		},
		{ Angle = math.rad(24), Length = 0.2, Width = 0.2, Layer = 0.08, Color = dark },
		{ Angle = math.rad(-34), Length = 0.2, Width = 0.2, Layer = 0.09, Color = dark },
	}
	const rig = buildWings(folder, frame, item, feathers, folder.Parent :: Model)
	poseWings(rig, WING_REST_ANGLE)
	return rig
end

local function unregister(folder: Folder)
	for index = #rigs, 1, -1 do
		if rigs[index].Folder == folder then
			table.remove(rigs, index)
		end
	end
end

-- Whether a rig's kitten is close enough to the camera to be worth moving.
local function isNear(rig: WingRig): boolean
	if not rig.Model:IsDescendantOf(workspace) then
		-- Shown in a viewport: nothing to measure against, so always move.
		return true
	end
	const camera = workspace.CurrentCamera
	if not camera then
		return false
	end
	return (rig.Model:GetPivot().Position - camera.CFrame.Position).Magnitude
		<= WING_ANIMATION_RANGE
end

local function flapAngle(progress: number): number
	const envelope = math.sin(progress * math.pi)
	const beat = 0.5 + 0.5 * math.sin(progress * math.pi * 2 * WING_FLAP_COUNT - math.pi / 2)
	return WING_REST_ANGLE + envelope * (WING_FLAP_RAISE * beat - WING_FLAP_LOWER * (1 - beat))
end

--[[
	Moves every worn pair of wings that is near the camera: starts a flap when
	its wait is over and poses it while it flaps. `now` is os.clock() time.
]]
function Module.step(now: number)
	for index = #rigs, 1, -1 do
		const rig = rigs[index]
		if rig.Folder.Parent == nil then
			table.remove(rigs, index)
			continue
		end
		const startedAt = rig.FlapStartedAt
		if startedAt then
			const progress = (now - startedAt) / WING_FLAP_SECONDS
			if progress >= 1 then
				rig.FlapStartedAt = nil
				rig.NextFlapAt = now + random:NextNumber(WING_MIN_WAIT, WING_MAX_WAIT)
				rig.Pivot = rig.Model:GetPivot()
				poseWings(rig, WING_REST_ANGLE)
			elseif isNear(rig) then
				rig.Pivot = rig.Model:GetPivot()
				poseWings(rig, flapAngle(progress))
			end
		elseif now >= rig.NextFlapAt and isNear(rig) then
			rig.FlapStartedAt = now
		end
	end
end

local function connect()
	if heartbeat or not RunService:IsRunning() then
		return
	end
	heartbeat = RunService.Heartbeat:Connect(function()
		Module.step(os.clock())
		if #rigs == 0 and heartbeat then
			heartbeat:Disconnect()
			heartbeat = nil
		end
	end)
end

-- Takes every cosmetic off a model.
function Module.clear(model: Model)
	const folder = model:FindFirstChild(FOLDER_NAME)
	if folder and folder:IsA("Folder") then
		unregister(folder)
		folder:Destroy()
	end
end

--[[
	Puts the worn cosmetics on a model, replacing any it already wears. `worn`
	maps a slot name to a cosmetic id. Unknown ids are skipped.
]]
function Module.attach(model: Model, worn: { [string]: string }?)
	Module.clear(model)
	if not worn or next(worn) == nil then
		return
	end
	const frame = readFrame(model)
	if not frame then
		return
	end
	const folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = model
	for _, slot in CosmeticCatalog.KittenSlots do
		const id = worn[slot]
		const item = if id then CosmeticCatalog.getItem(id) else nil
		const build = if item then builders[item.Style] else nil
		if item and build then
			const rig = build(folder, frame, item)
			if rig then
				table.insert(rigs, rig)
			end
		end
	end
	if #rigs > 0 then
		connect()
	end
end

return Module

--!strict

--[[
	Draws kitten cosmetics out of simple parts and attaches them to a kitten
	model. Everything is placed from the model's head and body, so one
	accessory fits every breed. Models face -Z with their pivot at the feet,
	and their parts stay anchored, so the accessories move with the model.
]]

const CosmeticCatalog = require("./CosmeticCatalog")

const FOLDER_NAME = "Cosmetics"
const FELT = Enum.Material.Fabric

-- Where the pieces go, in the model's own space.
type Frame = {
	Pivot: CFrame,
	-- The head's center, and its width, height and depth.
	Head: Vector3,
	HeadSize: Vector3,
	Body: Vector3,
	BodySize: Vector3,
}

local Module = {}

local function findPart(model: Model, names: { string }): BasePart?
	for _, name in names do
		const found = model:FindFirstChild(name, true)
		if found and found:IsA("BasePart") then
			return found
		end
	end
	return nil
end

local function readFrame(model: Model): Frame?
	const head = findPart(model, { "Head", "head_geom" })
	const body = findPart(model, { "Body", "body_geom" })
	if not head or not body then
		return nil
	end
	const pivot = model:GetPivot()
	return {
		Pivot = pivot,
		Head = pivot:PointToObjectSpace(head.Position),
		HeadSize = head.Size,
		Body = pivot:PointToObjectSpace(body.Position),
		BodySize = body.Size,
	}
end

local function newPart(
	folder: Folder,
	frame: Frame,
	shape: Enum.PartType,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	const part = Instance.new("Part")
	-- A Ball part draws as a sphere as wide as its shortest side, so a stretched
	-- one is a block wearing a sphere mesh.
	if shape == Enum.PartType.Ball and (size.X ~= size.Y or size.Y ~= size.Z) then
		part.Shape = Enum.PartType.Block
		const mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	else
		part.Shape = shape
	end
	part.Size = size
	part.CFrame = frame.Pivot * offset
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
	at: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	return newPart(folder, frame, Enum.PartType.Ball, size, CFrame.new(at), color, material)
end

-- A cylinder standing upright, its axis along Y.
local function standing(
	folder: Folder,
	frame: Frame,
	diameter: number,
	height: number,
	at: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	return newPart(
		folder,
		frame,
		Enum.PartType.Cylinder,
		Vector3.new(height, diameter, diameter),
		CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2),
		color,
		material
	)
end

-- Small balls around a ring, which reads as a collar or scarf on a round neck.
local function ring(
	folder: Folder,
	frame: Frame,
	center: Vector3,
	radiusX: number,
	radiusZ: number,
	bead: number,
	count: number,
	color: Color3,
	material: Enum.Material?
)
	for index = 1, count do
		const angle = (index / count) * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.new(bead, bead, bead),
			center + Vector3.new(math.cos(angle) * radiusX, 0, math.sin(angle) * radiusZ),
			color,
			material
		)
	end
end

const builders: { [string]: (Folder, Frame, CosmeticCatalog.Cosmetic) -> () } = {}

function builders.PartyHat(folder, frame, item)
	const width = frame.HeadSize.X
	const top = frame.Head + Vector3.new(0, frame.HeadSize.Y / 2 - 0.05, 0)
	const accent = item.Accent or Color3.new(1, 1, 1)
	standing(folder, frame, width * 0.5, 0.3, top + Vector3.new(0, 0.1, 0), item.Color)
	standing(folder, frame, width * 0.36, 0.3, top + Vector3.new(0, 0.38, 0), accent)
	standing(folder, frame, width * 0.22, 0.3, top + Vector3.new(0, 0.66, 0), item.Color)
	ball(folder, frame, Vector3.one * 0.2, top + Vector3.new(0, 0.88, 0), accent)
end

function builders.Beanie(folder, frame, item)
	const width = frame.HeadSize.X
	const top = frame.Head + Vector3.new(0, frame.HeadSize.Y / 2 - 0.2, 0)
	const accent = item.Accent or Color3.new(1, 1, 1)
	ball(folder, frame, Vector3.new(width * 0.98, width * 0.7, width * 0.92), top, item.Color)
	standing(folder, frame, width * 0.9, 0.16, top - Vector3.new(0, 0.2, 0), accent)
	ball(folder, frame, Vector3.one * 0.3, top + Vector3.new(0, width * 0.36, 0), accent)
end

function builders.Cap(folder, frame, item)
	const width = frame.HeadSize.X
	const top = frame.Head + Vector3.new(0, frame.HeadSize.Y / 2 - 0.1, 0)
	const accent = item.Accent or Color3.new(1, 1, 1)
	standing(folder, frame, width * 0.62, 0.3, top + Vector3.new(0, 0.1, 0), item.Color)
	standing(folder, frame, width * 0.64, 0.1, top - Vector3.new(0, 0.04, 0), accent)
	newPart(
		folder,
		frame,
		Enum.PartType.Block,
		Vector3.new(width * 0.5, 0.06, 0.35),
		CFrame.new(top + Vector3.new(0, 0.0, -width * 0.38)),
		item.Color
	)
end

function builders.Crown(folder, frame, item)
	const width = frame.HeadSize.X
	const top = frame.Head + Vector3.new(0, frame.HeadSize.Y / 2 + 0.02, 0)
	const gem = item.Accent or Color3.new(1, 0, 0)
	standing(
		folder,
		frame,
		width * 0.55,
		0.24,
		top + Vector3.new(0, 0.1, 0),
		item.Color,
		Enum.Material.Metal
	)
	for index = 1, 5 do
		const angle = (index / 5) * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.new(0.17, 0.3, 0.17),
			top + Vector3.new(math.cos(angle) * width * 0.25, 0.32, math.sin(angle) * width * 0.25),
			item.Color,
			Enum.Material.Metal
		)
	end
	ball(folder, frame, Vector3.one * 0.14, top + Vector3.new(0, 0.12, -width * 0.28), gem)
end

function builders.Bow(folder, frame, item)
	const front = frame.Head + Vector3.new(0, -frame.HeadSize.Y * 0.38, -frame.HeadSize.Z * 0.3)
	ball(folder, frame, Vector3.new(0.34, 0.3, 0.26), front + Vector3.new(-0.26, 0, 0), item.Color)
	ball(folder, frame, Vector3.new(0.34, 0.3, 0.26), front + Vector3.new(0.26, 0, 0), item.Color)
	ball(folder, frame, Vector3.one * 0.2, front, item.Color:Lerp(Color3.new(0, 0, 0), 0.2))
end

function builders.Bell(folder, frame, item)
	const center = frame.Head + Vector3.new(0, -frame.HeadSize.Y * 0.4, 0)
	ring(
		folder,
		frame,
		center,
		frame.HeadSize.X * 0.4,
		frame.HeadSize.Z * 0.38,
		0.14,
		12,
		item.Color,
		nil
	)
	ball(
		folder,
		frame,
		Vector3.one * 0.22,
		center + Vector3.new(0, -0.1, -frame.HeadSize.Z * 0.4),
		item.Accent or Color3.new(1, 0.8, 0.2),
		Enum.Material.Metal
	)
end

function builders.Scarf(folder, frame, item)
	const center = frame.Head + Vector3.new(0, -frame.HeadSize.Y * 0.4, 0)
	const accent = item.Accent or Color3.new(1, 1, 1)
	for index = 1, 14 do
		const angle = (index / 14) * math.pi * 2
		ball(
			folder,
			frame,
			Vector3.one * 0.26,
			center
				+ Vector3.new(
					math.cos(angle) * frame.HeadSize.X * 0.4,
					0,
					math.sin(angle) * frame.HeadSize.Z * 0.38
				),
			if index % 3 == 0 then accent else item.Color
		)
	end
	newPart(
		folder,
		frame,
		Enum.PartType.Block,
		Vector3.new(0.22, 0.6, 0.1),
		CFrame.new(center + Vector3.new(0.3, -0.35, -frame.HeadSize.Z * 0.4)),
		item.Color
	)
end

function builders.Sweater(folder, frame, item)
	const size = frame.BodySize
	const accent = item.Accent or Color3.new(1, 1, 1)
	ball(
		folder,
		frame,
		Vector3.new(size.X * 1.04, size.Y * 0.62, size.Z * 1.04),
		frame.Body + Vector3.new(0, size.Y * 0.04, 0),
		item.Color
	)
	ball(
		folder,
		frame,
		Vector3.new(size.X * 1.05, size.Y * 0.14, size.Z * 1.05),
		frame.Body + Vector3.new(0, size.Y * 0.04, 0),
		accent
	)
end

function builders.Wings(folder, frame, item)
	const accent = item.Accent or item.Color
	const back = frame.Body + Vector3.new(0, frame.BodySize.Y * 0.1, frame.BodySize.Z * 0.45)
	const spread = frame.BodySize.X * 0.4
	for _, side in { -1, 1 } do
		const root = back + Vector3.new(side * spread, 0, 0)
		const tilt = CFrame.Angles(0, side * math.rad(-25), side * math.rad(-20))
		newPart(
			folder,
			frame,
			Enum.PartType.Ball,
			Vector3.new(0.7, 0.14, 0.95),
			CFrame.new(root + Vector3.new(side * 0.22, 0.3, 0.1)) * tilt,
			item.Color,
			Enum.Material.SmoothPlastic
		)
		newPart(
			folder,
			frame,
			Enum.PartType.Ball,
			Vector3.new(0.45, 0.12, 0.6),
			CFrame.new(root + Vector3.new(side * 0.16, -0.2, 0.25)) * tilt,
			accent,
			Enum.Material.SmoothPlastic
		)
	end
end

-- Takes every cosmetic off a model.
function Module.clear(model: Model)
	const folder = model:FindFirstChild(FOLDER_NAME)
	if folder then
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
	for _, slot in CosmeticCatalog.KittenSlots do
		const id = worn[slot]
		const item = if id then CosmeticCatalog.getItem(id) else nil
		const build = if item then builders[item.Style] else nil
		if item and build then
			build(folder, frame, item)
		end
	end
	folder.Parent = model
end

return Module

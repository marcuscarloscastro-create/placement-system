--!strict

--[[
	Client-only life in the world: walkers strolling closed routes and swimmers
	circling on water. Nothing here replicates or affects play.

	A route is a Folder tagged AmbientRoute with attributes Walkers (how many)
	and Point1, Point2, ... (Vector3, at foot height). A swimmer is a Model
	tagged AmbientSwimmer with attributes Center, Home (the CFrame it was built
	around), Radius, Speed (studs a second, signed), and Phase (radians).
]]

const CollectionService = game:GetService("CollectionService")
const RunService = game:GetService("RunService")

const ROUTE_TAG = "AmbientRoute"
const SWIMMER_TAG = "AmbientSwimmer"
const WALK_SPEED = 5
-- Studs from the camera past which nothing moves.
const ACTIVE_DISTANCE = 260
const SWING_ANGLE = math.rad(32)
const STRIDES_PER_SECOND = 1.3
-- Which way each limb model swings first, so arms oppose legs.
const LIMB_SWINGS: { [string]: number } = {
	LeftArm = 1,
	RightArm = -1,
	LeftLeg = -1,
	RightLeg = 1,
}
const BOB_HEIGHT = 0.08

type Limb = {
	Model: Model,
	-- The limb's pivot relative to the walker's pivot.
	Rest: CFrame,
	Sign: number,
}

type Walker = {
	Model: Model,
	Limbs: { Limb },
	-- Studs ahead along the route.
	Offset: number,
	-- Every part, with the limb that carries it (0 for the body) and its offset
	-- from that limb's pivot, or the body's.
	Parts: { BasePart },
	Carriers: { number },
	PartOffsets: { CFrame },
}

type Route = {
	Points: { Vector3 },
	Length: number,
	Walkers: { Walker },
}

type Swimmer = {
	Parts: { BasePart },
	Offsets: { CFrame },
}

local Module = {}

local templates: { Model } = {}
const routes: { [Instance]: Route? } = {}
const swimmers: { [Instance]: Swimmer? } = {}
local walkerFolder: Folder? = nil

function Module:RegisterWalkerTemplates(models: { Model })
	templates = table.clone(models)
end

local function newWalker(template: Model, offset: number): Walker
	const model = template:Clone()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
	model:PivotTo(CFrame.new())
	const limbs = {}
	for name, sign in LIMB_SWINGS do
		const limb = model:FindFirstChild(name)
		if limb and limb:IsA("Model") then
			table.insert(limbs, {
				Model = limb,
				Rest = model:GetPivot():ToObjectSpace(limb:GetPivot()),
				Sign = sign,
			})
		end
	end
	const parts = {}
	const carriers = {}
	const partOffsets = {}
	const bodyPivot = model:GetPivot()
	for _, descendant in model:GetDescendants() do
		if not descendant:IsA("BasePart") then
			continue
		end
		local carrier = 0
		local pivot = bodyPivot
		for limbIndex, limb in limbs do
			if limb.Model:IsAncestorOf(descendant) then
				carrier = limbIndex
				pivot = limb.Model:GetPivot()
				break
			end
		end
		table.insert(parts, descendant)
		table.insert(carriers, carrier)
		table.insert(partOffsets, pivot:ToObjectSpace(descendant.CFrame))
	end
	model.Parent = walkerFolder
	return {
		Model = model,
		Limbs = limbs,
		Offset = offset,
		Parts = parts,
		Carriers = carriers,
		PartOffsets = partOffsets,
	}
end

local function readRoute(folder: Instance): Route?
	const points = {}
	local index = 1
	while true do
		const point = folder:GetAttribute(`Point{index}`)
		if typeof(point) ~= "Vector3" then
			break
		end
		table.insert(points, point)
		index += 1
	end
	local length = 0
	for pointIndex, point in points do
		length += (points[pointIndex % #points + 1] - point).Magnitude
	end
	if length == 0 then
		return nil
	end
	return { Points = points, Length = length, Walkers = {} }
end

-- The position and facing a distance along the closed route.
local function poseAlong(route: Route, distance: number): CFrame
	local remaining = distance % route.Length
	local from = route.Points[1]
	local to = from
	for index, point in route.Points do
		from = point
		to = route.Points[index % #route.Points + 1]
		const segment = (to - from).Magnitude
		if remaining <= segment then
			break
		end
		remaining -= segment
	end
	const direction = to - from
	if direction.Magnitude < 0.01 then
		return CFrame.new(from)
	end
	const position = from + direction.Unit * remaining
	return CFrame.lookAlong(position, Vector3.new(direction.X, 0, direction.Z))
end

local function watchRoute(folder: Instance)
	routes[folder] = readRoute(folder)
end

local function forgetRoute(folder: Instance)
	const route = routes[folder]
	if not route then
		return
	end
	for _, walker in route.Walkers do
		walker.Model:Destroy()
	end
	routes[folder] = nil
end

local function watchSwimmer(model: Instance)
	const home = model:GetAttribute("Home")
	if typeof(home) ~= "CFrame" then
		return
	end
	const parts = {}
	const offsets = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
			table.insert(offsets, home:ToObjectSpace(descendant.CFrame))
		end
	end
	swimmers[model] = { Parts = parts, Offsets = offsets }
end

local function isNear(position: Vector3): boolean
	const camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - position).Magnitude < ACTIVE_DISTANCE
end

-- Every walker's parts for this frame, moved together in one engine call.
const batchParts: { BasePart } = {}
const batchFrames: { CFrame } = {}
const limbPoses: { CFrame } = {}

local function queueWalker(walker: Walker, pose: CFrame, swing: number)
	for limbIndex, limb in walker.Limbs do
		limbPoses[limbIndex] = pose * limb.Rest * CFrame.Angles(swing * limb.Sign, 0, 0)
	end
	local queued = #batchParts
	for index, part in walker.Parts do
		queued += 1
		const carrier = walker.Carriers[index]
		batchParts[queued] = part
		batchFrames[queued] = (if carrier == 0 then pose else limbPoses[carrier])
			* walker.PartOffsets[index]
	end
end

local function renderRoute(folder: Instance, route: Route, now: number)
	const count = folder:GetAttribute("Walkers")
	if typeof(count) ~= "number" or #templates == 0 then
		return
	end
	while #route.Walkers < count do
		const index = #route.Walkers + 1
		const template = templates[(index - 1) % #templates + 1]
		table.insert(route.Walkers, newWalker(template, (index - 1) / count * route.Length))
	end
	for index, walker in route.Walkers do
		const pose = poseAlong(route, now * WALK_SPEED + walker.Offset)
		if not isNear(pose.Position) then
			continue
		end
		const swing = math.sin((now + index) * STRIDES_PER_SECOND * math.pi * 2) * SWING_ANGLE
		queueWalker(walker, pose, swing)
	end
end

local function renderSwimmer(model: Instance, swimmer: Swimmer, now: number)
	const center = model:GetAttribute("Center")
	const radius = model:GetAttribute("Radius")
	const speed = model:GetAttribute("Speed")
	const phase = model:GetAttribute("Phase")
	if
		typeof(center) ~= "Vector3"
		or typeof(radius) ~= "number"
		or typeof(speed) ~= "number"
		or typeof(phase) ~= "number"
		or not isNear(center)
	then
		return
	end
	const angle = phase + now * speed / radius
	const around = Vector3.new(math.cos(angle), 0, math.sin(angle))
	const bob = Vector3.yAxis * math.sin(now * 2 + phase) * BOB_HEIGHT
	const heading = Vector3.new(-around.Z, 0, around.X) * math.sign(speed)
	const pose = CFrame.lookAlong(center + around * radius + bob, heading)
	const frames = {}
	for index, offset in swimmer.Offsets do
		frames[index] = pose * offset
	end
	workspace:BulkMoveTo(swimmer.Parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const folder = Instance.new("Folder")
	folder.Name = "AmbientWalkers"
	folder.Parent = workspace
	walkerFolder = folder

	CollectionService:GetInstanceAddedSignal(ROUTE_TAG):Connect(watchRoute)
	CollectionService:GetInstanceRemovedSignal(ROUTE_TAG):Connect(forgetRoute)
	CollectionService:GetInstanceAddedSignal(SWIMMER_TAG):Connect(watchSwimmer)
	CollectionService:GetInstanceRemovedSignal(SWIMMER_TAG):Connect(function(model)
		swimmers[model] = nil
	end)
	for _, route in CollectionService:GetTagged(ROUTE_TAG) do
		watchRoute(route)
	end
	for _, swimmer in CollectionService:GetTagged(SWIMMER_TAG) do
		watchSwimmer(swimmer)
	end

	RunService.Heartbeat:Connect(function()
		const now = workspace:GetServerTimeNow()
		table.clear(batchParts)
		table.clear(batchFrames)
		for instance, route in routes do
			if route then
				renderRoute(instance, route, now)
			end
		end
		if #batchParts > 0 then
			workspace:BulkMoveTo(batchParts, batchFrames, Enum.BulkMoveMode.FireCFrameChanged)
		end
		for instance, swimmer in swimmers do
			if swimmer then
				renderSwimmer(instance, swimmer, now)
			end
		end
	end)
end

return Module

--!strict

-- Part helpers the map builders share. Sizes and positions are in studs.

local roblox = require("@lune/roblox")

local CFrame = roblox.CFrame
local Color3 = roblox.Color3
local Enum = roblox.Enum
local Instance = roblox.Instance
local Vector3 = roblox.Vector3

-- Parts smaller than this in volume cast no shadow, to keep lighting cheap.
local SHADOW_VOLUME = 12

export type Options = {
	Material: string?,
	Name: string?,
	-- Degrees around X, Y, then Z.
	Turn: { number }?,
	Collide: boolean?,
	Transparency: number?,
	Shadow: boolean?,
}

local Module = {}

function Module.vector(x: number, y: number, z: number): any
	return Vector3.new(x, y, z)
end

function Module.color(hex: string): any
	return Color3.fromHex(hex)
end

function Module.material(name: string): any
	return Enum.Material[name]
end

function Module.cframe(x: number, y: number, z: number): any
	return CFrame.new(x, y, z)
end

function Module.group(parent: any, name: string, className: string?): any
	local group = Instance.new(className or "Model")
	group.Name = name
	group.Parent = parent
	return group
end

--[[
	An anchored part centered at (x, y, z) in the frame's space. Parts are
	decoration unless Collide is set: players and the camera pass through.
]]
local function newPart(
	className: string,
	parent: any,
	frame: any,
	position: { number },
	size: { number },
	hex: string,
	options: Options?
): any
	local chosen: Options = options or {}
	local turn = chosen.Turn or { 0, 0, 0 }
	local part = Instance.new(className)
	part.Name = chosen.Name or "Detail"
	part.Anchored = true
	part.Size = Vector3.new(size[1], size[2], size[3])
	part.CFrame = frame
		* CFrame.new(position[1], position[2], position[3])
		* CFrame.Angles(math.rad(turn[1]), math.rad(turn[2]), math.rad(turn[3]))
	part.Color = Color3.fromHex(hex)
	part.Material = Enum.Material[chosen.Material or "SmoothPlastic"]
	part.Transparency = chosen.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	local collides = chosen.Collide == true
	part.CanCollide = collides
	part.CanQuery = collides
	part.CanTouch = false
	part.CastShadow = if chosen.Shadow ~= nil
		then chosen.Shadow
		else size[1] * size[2] * size[3] >= SHADOW_VOLUME
	part.Parent = parent
	return part
end

function Module.block(
	parent: any,
	frame: any,
	position: { number },
	size: { number },
	hex: string,
	options: Options?
): any
	return newPart("Part", parent, frame, position, size, hex, options)
end

-- A wedge's slope runs from its back top edge (+Z) down to its front (-Z).
function Module.wedge(
	parent: any,
	frame: any,
	position: { number },
	size: { number },
	hex: string,
	options: Options?
): any
	return newPart("WedgePart", parent, frame, position, size, hex, options)
end

--[[
	A square pyramid standing on `position`, its base center, built from four
	corner wedges whose tips meet at the apex. Turn it with options.Turn.
]]
function Module.pyramid(
	parent: any,
	frame: any,
	position: { number },
	width: number,
	height: number,
	hex: string,
	options: Options?
)
	-- A corner wedge's tip sits above its +X, -Z corner; each quarter is
	-- turned so that corner points at the middle.
	local quarters = { { 1, 1, 90 }, { 1, -1, 180 }, { -1, 1, 0 }, { -1, -1, 270 } }
	local chosen: Options = if options then table.clone(options) else {}
	local yaw = if chosen.Turn then chosen.Turn[2] else 0
	chosen.Turn = nil
	local group = Module.group(parent, chosen.Name or "Pyramid")
	chosen.Name = "Slope"
	local base = frame
		* CFrame.new(position[1], position[2], position[3])
		* CFrame.Angles(0, math.rad(yaw), 0)
	for _, quarter in quarters do
		chosen.Turn = { 0, quarter[3], 0 }
		newPart(
			"CornerWedgePart",
			group,
			base,
			{ quarter[1] * width / 4, height / 2, quarter[2] * width / 4 },
			{ width / 2, height, width / 2 },
			hex,
			chosen
		)
	end
	return group
end

-- A cylinder standing upright.
function Module.post(
	parent: any,
	frame: any,
	position: { number },
	height: number,
	diameter: number,
	hex: string,
	options: Options?
): any
	local chosen: Options = if options then table.clone(options) else {}
	chosen.Turn = { 0, 0, 90 }
	local part =
		newPart("Part", parent, frame, position, { height, diameter, diameter }, hex, chosen)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- A cylinder lying along the frame's X axis, or turned by options.Turn.
function Module.rod(
	parent: any,
	frame: any,
	position: { number },
	length: number,
	diameter: number,
	hex: string,
	options: Options?
): any
	local part =
		newPart("Part", parent, frame, position, { length, diameter, diameter }, hex, options)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- A sphere, or an ellipsoid when the sizes differ.
function Module.blob(
	parent: any,
	frame: any,
	position: { number },
	size: { number },
	hex: string,
	options: Options?
): any
	local part = newPart("Part", parent, frame, position, size, hex, options)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

-- A round, solid mound: a true ball, so walking on it matches its shape.
function Module.ball(
	parent: any,
	frame: any,
	position: { number },
	diameter: number,
	hex: string,
	options: Options?
): any
	local part =
		newPart("Part", parent, frame, position, { diameter, diameter, diameter }, hex, options)
	part.Shape = Enum.PartType.Ball
	return part
end

-- Text on a face of a part, sized to fill it.
function Module.sign(part: any, face: string, text: string, hex: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId[face]
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.4
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = roblox.UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = roblox.Font.new("rbxasset://fonts/families/FredokaOne.json")
	label.TextScaled = true
	label.TextColor3 = Color3.fromHex(hex)
	label.Text = text
	label.Parent = gui
end

function Module.light(part: any, hex: string, range: number, brightness: number)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromHex(hex)
	light.Range = range
	light.Brightness = brightness
	light.Shadows = false
	light.Parent = part
end

export type Particles = {
	Color: string,
	Size: number,
	Rate: number,
	Lifetime: { number },
	Speed: { number },
	Spread: number,
	-- Studs per second squared; negative falls.
	Gravity: number,
	Direction: string,
}

function Module.particles(part: any, particles: Particles)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = roblox.ColorSequence.new(Color3.fromHex(particles.Color))
	emitter.Size = roblox.NumberSequence.new(particles.Size)
	emitter.Transparency = roblox.NumberSequence.new(0.15)
	emitter.Rate = particles.Rate
	emitter.Lifetime = roblox.NumberRange.new(particles.Lifetime[1], particles.Lifetime[2])
	emitter.Speed = roblox.NumberRange.new(particles.Speed[1], particles.Speed[2])
	emitter.SpreadAngle = roblox.Vector2.new(particles.Spread, particles.Spread)
	emitter.Acceleration = Vector3.new(0, particles.Gravity, 0)
	emitter.EmissionDirection = Enum.NormalId[particles.Direction]
	emitter.LightEmission = 0.2
	emitter.Parent = part
end

return Module

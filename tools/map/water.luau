--!strict

-- The pond south of the avenue's east end, and the fountain at its end.

local roblox = require("@lune/roblox")

local kit = require("./kit")
local props = require("./props")

local CFrame = roblox.CFrame

local WOOD = "8a5a3c"
local VERMILION = "c8473a"
local STONE = "a9a59d"
local WATER = "62bfe0"
local PLANKS = { Material = "WoodPlanks", Collide = true }

local POND_X, POND_Z = 260, -67
local POND_RADIUS = 30

local Module = {}

local function water(parent: any, frame: any, y: number, diameter: number)
	kit.post(
		parent,
		frame,
		{ 0, y, 0 },
		0.12,
		diameter,
		WATER,
		{ Material = "Glass", Transparency = 0.25 }
	)
end

local function stoneRim(parent: any, frame: any, radius: number, count: number)
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local size = 2.6 + (index * 7 % 5) * 0.35
		kit.blob(
			parent,
			frame,
			{ math.cos(angle) * radius, 0.4, math.sin(angle) * radius },
			{ size, size * 0.55, size * 0.9 },
			if index % 3 == 0 then "8d8a83" else STONE,
			{ Material = "Slate" }
		)
	end
end

-- An arched footbridge along X; each step is low enough to walk up.
local function bridge(parent: any)
	local model = kit.group(parent, "Bridge")
	local frame = props.at(POND_X, 0, POND_Z)
	local half, rise, steps = 34, 5.5, 34
	for index = 0, steps - 1 do
		local x = -half + (index + 0.5) * (half * 2 / steps)
		local y = 0.3 + rise * math.cos(x / half * math.pi / 2)
		kit.block(
			model,
			frame,
			{ x, y - 0.25, 0 },
			{ half * 2 / steps + 0.1, 0.6, 8 },
			"b9764a",
			PLANKS
		)
		for _, z in { -4, 4 } do
			kit.block(
				model,
				frame,
				{ x, y + 2.4, z },
				{ half * 2 / steps + 0.25, 0.35, 0.45 },
				VERMILION
			)
			if index % 3 == 1 then
				kit.block(
					model,
					frame,
					{ x, y + 1.2, z },
					{ 0.55, 2.8, 0.55 },
					VERMILION,
					{ Collide = true }
				)
				kit.ball(model, frame, { x, y + 2.9, z }, 0.7, "2f2a33")
			end
		end
	end
end

local function duck(parent: any, index: number, radius: number, speed: number, scale: number)
	local angle = index * 1.7
	local frame =
		props.at(POND_X + math.cos(angle) * radius, 0.45, POND_Z + math.sin(angle) * radius)
	local model = kit.group(parent, "Duck")
	local body = if index % 3 == 0 then "ffffff" else "ffd94a"
	local function part(position: { number }, size: { number }, hex: string)
		return kit.blob(
			model,
			frame,
			{ position[1] * scale, position[2] * scale, position[3] * scale },
			{ size[1] * scale, size[2] * scale, size[3] * scale },
			hex,
			{ Shadow = false }
		)
	end
	part({ 0, 0.55, 0 }, { 1.6, 1.2, 2.2 }, body)
	part({ 0, 1.55, -0.75 }, { 1.1, 1.1, 1.1 }, body)
	part({ 0, 1.42, -1.4 }, { 0.55, 0.28, 0.6 }, "ff8a3d")
	part({ 0, 0.9, 1.15 }, { 0.6, 0.55, 0.7 }, body)
	for _, x in { -0.32, 0.32 } do
		part({ x, 1.75, -1.18 }, { 0.16, 0.2, 0.12 }, "2b2b2b")
		part({ x * 2.4, 0.65, 0.1 }, { 0.3, 0.7, 1.3 }, body)
	end
	-- Streams in whole, so the client never paddles half a duck.
	model.ModelStreamingMode = roblox.Enum.ModelStreamingMode.Atomic
	model:AddTag("AmbientSwimmer")
	model:SetAttribute("Home", frame)
	model:SetAttribute("Center", kit.vector(POND_X, 0.45, POND_Z))
	model:SetAttribute("Radius", radius)
	-- Studs a second; the sign sets the direction.
	model:SetAttribute("Speed", speed)
	model:SetAttribute("Phase", angle)
end

local function dock(parent: any)
	local model = kit.group(parent, "FishingDock")
	local frame = props.at(POND_X, 0, POND_Z - 26)
	for index = 0, 7 do
		kit.block(model, frame, { 0, 0.8, -7 + index * 1.6 }, { 9, 0.4, 1.5 }, "b9764a", PLANKS)
	end
	for _, x in { -4.3, 4.3 } do
		for _, z in { -7, -1, 4.4 } do
			kit.post(
				model,
				frame,
				{ x, 0.9, z },
				2,
				0.8,
				WOOD,
				{ Material = "Wood", Collide = true }
			)
		end
	end
	for _, x in { -2.5, 2.5 } do
		local seat = roblox.Instance.new("Seat")
		seat.Anchored = true
		seat.Size = kit.vector(2, 0.6, 2)
		seat.CFrame = frame * CFrame.new(x, 1.3, 3.6) * CFrame.Angles(0, math.pi, 0)
		seat.Color = kit.color(WOOD)
		seat.Parent = model
		kit.rod(model, frame, { x, 3.2, 6.6 }, 6, 0.14, "3b2b2b", { Turn = { 35, 90, 0 } })
		kit.post(model, frame, { x, 2.6, 9.1 }, 4.4, 0.04, "ffffff")
		kit.ball(model, frame, { x, 0.5, 9.1 }, 0.55, VERMILION)
	end
	local sign = kit.block(
		model,
		frame,
		{ -6, 3, -6 },
		{ 3.6, 1.6, 0.3 },
		WOOD,
		{ Material = "Wood" }
	)
	kit.sign(sign, "Back", "🎣 Fishing", "fbf4e2")
	kit.post(model, frame, { -6, 1.2, -6 }, 2.4, 0.4, WOOD)
end

local function willow(parent: any, frame: any)
	local model = kit.group(parent, "Willow")
	kit.post(model, frame, { 0, 4, 0 }, 8, 1.4, "6b4a3a", { Collide = true })
	kit.blob(model, frame, { 0, 9, 0 }, { 8, 4, 8 }, "8cbf63")
	for index = 1, 18 do
		local angle = index / 18 * math.pi * 2
		local reach = 3.4 + (index % 3) * 0.35
		local length = 4 + (index % 4) * 0.7
		kit.blob(
			model,
			frame,
			{ math.cos(angle) * reach, 8.6 - length / 2, math.sin(angle) * reach },
			{ 0.9, length, 0.9 },
			if index % 2 == 0 then "a3d177" else "8cbf63",
			{ Shadow = false }
		)
	end
end

local function pond(parent: any)
	local model = kit.group(parent, "Pond", "Folder")
	local frame = props.at(POND_X, 0, POND_Z)
	kit.post(model, frame, { 0, 0.2, 0 }, 0.12, POND_RADIUS * 2, "3f8fb5")
	water(model, frame, 0.34, POND_RADIUS * 2)
	stoneRim(model, frame, POND_RADIUS + 0.6, 62)

	bridge(model)
	dock(model)

	for index, pad in { { -16, 12 }, { -12, 17 }, { 18, -12 }, { 12, 19 }, { -20, -10 }, { 20, 9 } } do
		kit.post(model, frame, { pad[1], 0.46, pad[2] }, 0.1, 3.2, "4f9452")
		if index % 2 == 0 then
			for petal = 0, 5 do
				local angle = petal * math.pi / 3
				kit.blob(
					model,
					frame,
					{ pad[1] + math.cos(angle) * 0.6, 0.8, pad[2] + math.sin(angle) * 0.6 },
					{ 0.8, 0.5, 0.8 },
					"ffb0d0"
				)
			end
			kit.ball(model, frame, { pad[1], 1, pad[2] }, 0.6, "ffd166")
		end
	end
	for _, clump in { { -25, 12 }, { -23, 17 }, { 25, -14 }, { 23, 17 } } do
		for reed = 0, 6 do
			local x = clump[1] + (reed % 3) * 0.7 - 0.7
			local z = clump[2] + (reed // 3) * 0.7 - 0.7
			local height = 3 + (reed % 4) * 0.5
			kit.post(model, frame, { x, height / 2, z }, height, 0.18, "6f9c3f")
			kit.blob(model, frame, { x, height, z }, { 0.4, 1.1, 0.4 }, "7a4a2f")
		end
	end

	duck(model, 1, 11, 3, 1.2)
	duck(model, 2, 13, 3, 0.7)
	duck(model, 3, 20, -2.4, 1.1)
	duck(model, 4, 22, -2.4, 0.7)
	duck(model, 5, 24, -2.4, 0.7)

	for _, spot in { { -38, 20 }, { 38, 18 }, { -36, -30 } } do
		willow(model, frame * CFrame.new(spot[1], 0.15, spot[2]))
	end
	for _, spot in { { 36, -32 }, { -14, 38 }, { 24, 37 } } do
		props.sakura(model, frame * CFrame.new(spot[1], 0.15, spot[2]), 1.1)
	end
	for _, spot in { { -37, 3 }, { 37, -3 } } do
		props.stoneLantern(model, frame * CFrame.new(spot[1], 0.15, spot[2] + 8))
		props.bench(
			model,
			frame * props.at(spot[1], 0.15, spot[2] - 12, if spot[1] < 0 then -90 else 90)
		)
	end
	for index, spot in { { -30, 30 }, { 31, 28 }, { 2, 37 }, { -30, -20 } } do
		props.flowerPatch(model, frame * CFrame.new(spot[1], 0.15, spot[2]), 18, 3, index * 5)
	end
end

-- A ring of blocks around the frame.
local function ring(
	parent: any,
	frame: any,
	radius: number,
	height: number,
	thickness: number,
	y: number,
	hex: string
)
	local count = 28
	local width = 2 * math.pi * radius / count + 0.3
	for index = 1, count do
		local around = frame * CFrame.Angles(0, index / count * math.pi * 2, 0)
		kit.block(parent, around, { 0, y, -radius }, { width, height, thickness }, hex, {
			Material = "Marble",
			Collide = true,
		})
	end
end

local function fountain(parent: any)
	local model = kit.group(parent, "Fountain", "Folder")
	local frame = props.at(324, 0, 0)
	kit.post(
		model,
		frame,
		{ 0, 0.15, 0 },
		0.3,
		46,
		"d9cbb4",
		{ Material = "Cobblestone", Collide = true }
	)

	ring(model, frame, 11.5, 2, 1.4, 1.2, "e8e2d5")
	water(model, frame, 1.5, 23)
	kit.post(model, frame, { 0, 3, 0 }, 5.4, 3, "e8e2d5", { Material = "Marble", Collide = true })
	kit.post(model, frame, { 0, 5.6, 0 }, 0.8, 10, "e8e2d5", { Material = "Marble" })
	water(model, frame, 6.05, 9.4)
	kit.post(model, frame, { 0, 7.6, 0 }, 3.4, 1.6, "e8e2d5", { Material = "Marble" })
	kit.post(model, frame, { 0, 9.4, 0 }, 0.7, 5.4, "e8e2d5", { Material = "Marble" })
	water(model, frame, 9.8, 4.9)

	-- A golden sitting cat on top, facing back down the avenue.
	local cat = frame * props.at(0, 9.8, 0, 90)
	local gold = { Material = "Metal" }
	kit.blob(model, cat, { 0, 1.4, 0 }, { 2.2, 2.8, 2 }, "f2c14e", gold)
	local head = kit.blob(model, cat, { 0, 3.3, -0.1 }, { 2.1, 1.8, 1.8 }, "f2c14e", gold)
	for _, x in { -0.65, 0.65 } do
		kit.wedge(model, cat, { x, 4.35, 0 }, { 0.6, 0.8, 0.45 }, "f2c14e", gold)
		kit.blob(model, cat, { x * 0.6, 3.45, -0.95 }, { 0.25, 0.32, 0.15 }, "3b2b2b")
	end
	kit.blob(model, cat, { 1.2, 0.7, 0.3 }, { 0.6, 0.6, 2.4 }, "f2c14e", gold)

	kit.particles(head, {
		Color = "cfefff",
		Size = 0.35,
		Rate = 45,
		Lifetime = { 1, 1.4 },
		Speed = { 9, 12 },
		Spread = 24,
		Gravity = -26,
		Direction = "Top",
	})
	for index = 0, 7 do
		local angle = index * math.pi / 4
		local spout =
			kit.ball(model, frame, { math.cos(angle) * 5, 5.9, math.sin(angle) * 5 }, 0.6, "e8e2d5")
		kit.particles(spout, {
			Color = "bfe8fb",
			Size = 0.28,
			Rate = 14,
			Lifetime = { 0.7, 0.9 },
			Speed = { 6, 7 },
			Spread = 8,
			Gravity = -28,
			Direction = "Top",
		})
	end
	for _, spot in { { 4, 18 }, { 4, -18 }, { 19, 0 } } do
		props.bench(
			model,
			frame
				* props.at(
					spot[1],
					0.3,
					spot[2],
					if spot[2] > 0 then 0 elseif spot[2] < 0 then 180 else 90
				)
		)
	end
	for index, spot in { { 14, 14 }, { 14, -14 }, { -14, 17 }, { -14, -17 } } do
		props.flowerPatch(model, frame * CFrame.new(spot[1], 0.3, spot[2]), 20, 3, index * 7)
	end
end

function Module.build(parent: any)
	pond(parent)
	fountain(parent)
end

return Module

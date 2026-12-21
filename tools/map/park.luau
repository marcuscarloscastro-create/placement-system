--!strict

--[[
	Paw Park, east of the plots and north of the avenue: a climbable cat tree,
	a slide, swings, a tunnel, hoops, and yarn balls players can push around.
]]

local roblox = require("@lune/roblox")

local kit = require("./kit")
local props = require("./props")

local CFrame = roblox.CFrame

local WOOD = "8a5a3c"
local WOOD_LIGHT = "c99b6d"
local CREAM = "fbf4e2"
local PLANKS = { Material = "WoodPlanks", Collide = true }

local Module = {}

local function ground(parent: any)
	kit.block(
		parent,
		props.at(260, 0, 67),
		{ 0, 0.1, 0 },
		{ 94, 0.2, 86 },
		"8fd177",
		{ Material = "Grass", Collide = true }
	)
	-- Paths from the gate to each attraction.
	for _, path in { { 260, 46, 8, 46 }, { 246, 62, 30, 7 }, { 274, 70, 30, 7 } } do
		kit.block(
			parent,
			props.at(path[1], 0, path[2]),
			{ 0, 0.22, 0 },
			{ path[3], 0.1, path[4] },
			"e3cfa6",
			{ Material = "Sand" }
		)
	end
end

local function fence(parent: any)
	local runs = {
		-- { x, z, length, yaw }
		{ 234, 24, 42, 0 },
		{ 286, 24, 42, 0 },
		{ 260, 110, 94, 0 },
		{ 213, 67, 86, 90 },
		{ 307, 67, 86, 90 },
	}
	for _, run in runs do
		local frame = props.at(run[1], 0.2, run[2], run[4])
		props.fence(parent, frame, run[3], "fbf4e2")
		-- Keeps the yarn balls in.
		kit.block(parent, frame, { 0, 1.5, 0 }, { run[3], 3, 0.3 }, "000000", {
			Collide = true,
			Transparency = 1,
			Shadow = false,
		})
	end

	local gate = props.at(260, 0.2, 24)
	for _, x in { -6, 6 } do
		kit.post(parent, gate, { x, 4.5, 0 }, 9, 1.1, "e8799c", { Collide = true })
		kit.ball(parent, gate, { x, 9.4, 0 }, 1.6, "ffd166")
	end
	local board = kit.block(parent, gate, { 0, 8.3, 0 }, { 11, 2.4, 0.5 }, "8fd0c8")
	kit.sign(board, "Front", "🐾 Paw Park 🐾", "ffffff")
	kit.sign(board, "Back", "🐾 Paw Park 🐾", "ffffff")
	for _, ear in { -4.5, 4.5 } do
		kit.wedge(
			parent,
			gate,
			{ ear, 10.2, 0 },
			{ 0.5, 1.4, 1 },
			"8fd0c8",
			{ Turn = { 0, 90, 0 } }
		)
		kit.wedge(
			parent,
			gate,
			{ ear - 1, 10.2, 0 },
			{ 0.5, 1.4, 1 },
			"8fd0c8",
			{ Turn = { 0, -90, 0 } }
		)
	end
end

local function giantCatTree(parent: any)
	local tree = kit.group(parent, "GiantCatTree")
	local frame = props.at(286, 0.2, 90)
	kit.post(tree, frame, { 0, 1, 0 }, 1.6, 16, WOOD, { Material = "Wood", Collide = true })
	kit.post(tree, frame, { 0, 12, 0 }, 22, 3.2, "d9c3a0", { Material = "Fabric", Collide = true })
	for band = 3, 21, 3 do
		kit.post(tree, frame, { 0, band, 0 }, 0.5, 3.45, "b99a6b", { Material = "Fabric" })
	end
	local cushions = { "ee8f86", "8fa8e0", "a7cf7a", "ffd166", "c99bff" }
	-- Spiraling platforms, each a comfortable jump above the last.
	for index = 1, 5 do
		local angle = math.rad(200 + index * 62)
		local x, z = math.cos(angle) * 6, math.sin(angle) * 6
		local y = 1.8 + index * 3.6
		kit.post(tree, frame, { x, y, z }, 0.9, 7, WOOD_LIGHT, PLANKS)
		kit.post(
			tree,
			frame,
			{ x, y + 0.55, z },
			0.3,
			5.6,
			cushions[index],
			{ Material = "Fabric" }
		)
		kit.rod(
			tree,
			frame * props.at(x / 2, y - 0.7, z / 2, -math.deg(angle)),
			{ 0, 0, 0 },
			6,
			0.7,
			WOOD
		)
		kit.post(tree, frame, { x * 1.45, y - 1.6, z * 1.45 }, 2.6, 0.12, "3b2b2b")
		kit.ball(
			tree,
			frame,
			{ x * 1.45, y - 3.2, z * 1.45 },
			1.2,
			cushions[index % 5 + 1],
			{ Material = "Fabric" }
		)
	end
	-- The lookout bed on top.
	kit.post(tree, frame, { 0, 23.4, 0 }, 0.9, 10, WOOD_LIGHT, PLANKS)
	kit.post(tree, frame, { 0, 24.1, 0 }, 0.5, 8, "ee8f86", { Material = "Fabric" })
	for angle = 0, 330, 30 do
		local rad = math.rad(angle)
		kit.blob(
			tree,
			frame,
			{ math.cos(rad) * 4.4, 24.6, math.sin(rad) * 4.4 },
			{ 2.6, 1.6, 2.6 },
			"fbc4bd"
		)
	end
	for _, x in { -1.6, 1.6 } do
		kit.wedge(
			tree,
			frame,
			{ x - 0.6, 27.2, 0 },
			{ 0.8, 2.2, 1.2 },
			"ee8f86",
			{ Turn = { 0, 90, 0 } }
		)
		kit.wedge(
			tree,
			frame,
			{ x + 0.6, 27.2, 0 },
			{ 0.8, 2.2, 1.2 },
			"ee8f86",
			{ Turn = { 0, -90, 0 } }
		)
	end
end

local function slide(parent: any)
	local model = kit.group(parent, "Slide")
	local frame = props.at(232, 0.2, 46)
	-- Steps up the back.
	for step = 1, 8 do
		kit.block(
			model,
			frame,
			{ 0, step * 0.5, -13 + step * 1.3 },
			{ 5, step, 1.3 },
			"6fb7ff",
			{ Collide = true }
		)
	end
	kit.block(model, frame, { 0, 7.6, 0.2 }, { 6, 0.8, 5 }, "ffd166", { Collide = true })
	for _, x in { -2.7, 2.7 } do
		kit.block(model, frame, { x, 3.8, 0.2 }, { 0.6, 7.6, 4.4 }, "4a86c5", { Collide = true })
		kit.block(model, frame, { x, 9.2, 0.2 }, { 0.3, 2.4, 5 }, "e8799c", { Collide = true })
	end
	local roof = kit.wedge(model, frame, { 0, 13, -1.05 }, { 6.6, 1.8, 2.8 }, "e8799c")
	roof.CastShadow = true
	kit.wedge(model, frame, { 0, 13, 1.75 }, { 6.6, 1.8, 2.8 }, "e8799c", { Turn = { 0, 180, 0 } })
	for _, x in { -2.7, 2.7 } do
		for _, z in { -2, 2.4 } do
			kit.post(model, frame, { x, 11, z }, 2.6, 0.35, CREAM)
		end
	end
	-- The chute runs down toward +Z from the platform.
	local length, drop = 15, 7.6
	local angle = math.deg(math.atan(drop / length))
	local run = math.sqrt(length * length + drop * drop)
	local chute = kit.block(model, frame, { 0, 4, 10.2 }, { 4.4, 0.6, run }, "ff7a7a", {
		Turn = { angle, 0, 0 },
		Collide = true,
	})
	chute.CustomPhysicalProperties = roblox.PhysicalProperties.new(1, 0.02, 0, 100, 1)
	for _, x in { -2.35, 2.35 } do
		kit.block(
			model,
			frame,
			{ x, 4.8, 10.2 },
			{ 0.35, 1.4, run },
			"ffd166",
			{ Turn = { angle, 0, 0 }, Collide = true }
		)
	end
end

local function swings(parent: any)
	local model = kit.group(parent, "Swings")
	local frame = props.at(233, 0.2, 80, 90)
	for _, x in { -9, 9 } do
		for _, lean in { -18, 18 } do
			kit.rod(model, frame, { x, 5.4, lean / 7.5 }, 11.6, 0.7, "e8799c", {
				Turn = { 0, 0, 90 },
				Collide = true,
			})
		end
	end
	kit.rod(model, frame, { 0, 10.9, 0 }, 19.4, 0.8, "8fd0c8")
	for _, x in { -4.5, 4.5 } do
		for _, rope in { -1.4, 1.4 } do
			kit.post(
				model,
				frame,
				{ x + rope, 6.5, 0 },
				8.6,
				0.14,
				"6e6a70",
				{ Material = "Metal" }
			)
		end
		local seat = roblox.Instance.new("Seat")
		seat.Anchored = true
		seat.Size = kit.vector(3.4, 0.5, 1.8)
		seat.CFrame = frame * CFrame.new(x, 2.1, 0)
		seat.Color = kit.color("ffd166")
		seat.Parent = model
	end
end

local function yarnBalls(parent: any)
	local balls = {
		{ X = 252, Z = 82, Size = 5, Color = "ff9ec4" },
		{ X = 266, Z = 58, Size = 3.6, Color = "8fd0c8" },
		{ X = 244, Z = 99, Size = 4.2, Color = "c99bff" },
	}
	for index, ball in balls do
		local yarn = kit.ball(
			parent,
			props.at(ball.X, 0, ball.Z),
			{ 0, ball.Size / 2 + 0.4, 0 },
			ball.Size,
			ball.Color,
			{
				Name = `YarnBall{index}`,
				Material = "Fabric",
				Collide = true,
			}
		)
		yarn.Anchored = false
		yarn.CustomPhysicalProperties = roblox.PhysicalProperties.new(0.1, 0.5, 0.4, 1, 1)
	end
end

local function tunnel(parent: any)
	local model = kit.group(parent, "Tunnel")
	local frame = props.at(285, 0.2, 45)
	local colors = { "ff7a7a", "ffd166", "7ecf8a", "6fb7ff", "c99bff" }
	for index, color in colors do
		local z = (index - 3) * 2.6
		for _, x in { -3.6, 3.6 } do
			kit.block(model, frame, { x, 2.8, z }, { 0.7, 5.6, 2.6 }, color, { Collide = true })
			kit.block(model, frame, { x * 0.82, 6.4, z }, { 0.7, 2.6, 2.6 }, color, {
				Turn = { 0, 0, if x < 0 then -45 else 45 },
				Collide = true,
			})
		end
		kit.block(model, frame, { 0, 7.25, z }, { 4.4, 0.7, 2.6 }, color, { Collide = true })
	end
end

local function hoops(parent: any)
	for index = 0, 2 do
		local frame = props.at(271 + index * 0, 0.2, 76 + index * 9)
		local color = ({ "ff7a7a", "ffd166", "6fb7ff" })[index + 1]
		for segment = 0, 11 do
			local angle = segment * math.pi / 6
			kit.block(
				parent,
				frame,
				{ math.cos(angle) * 3.2, 4 + math.sin(angle) * 3.2, 0 },
				{ 0.55, 1.75, 0.55 },
				color,
				{ Turn = { 0, 0, math.deg(angle) } }
			)
		end
		kit.post(parent, frame, { 0, 0.4, 0 }, 0.8, 0.6, WOOD)
	end
end

function Module.build(parent: any)
	local park = kit.group(parent, "PawPark", "Folder")
	ground(park)
	fence(park)
	giantCatTree(park)
	slide(park)
	swings(park)
	yarnBalls(park)
	tunnel(park)
	hoops(park)
	for _, x in { 248, 272 } do
		props.bench(park, props.at(x, 0.2, 31, 180))
	end
	for _, spot in { { 221, 32 }, { 300, 32 }, { 222, 102 }, { 258, 103 }, { 300, 67 } } do
		props.sakura(park, props.at(spot[1], 0.2, spot[2]), 1)
	end
	for index, spot in { { 252, 38 }, { 268, 38 }, { 246, 70 }, { 300, 104 } } do
		props.flowerPatch(park, props.at(spot[1], 0.2, spot[2]), 18, 3, index * 3)
	end
end

return Module

--!strict

--[[
	The backdrop: mountains around the town, woods and flower fields behind the
	plots, clouds, and the routes townspeople stroll.
]]

local kit = require("./kit")
local props = require("./props")

-- The invisible walls that keep players in, and where the mountains stand
-- just outside them. Studs from the middle of the town.
local EDGE = { West = -440, East = 470, South = -235, North = 235 }
local WALL_HEIGHT = 400

local FOOT_GREENS = { "5f9b6b", "6aa874", "58946a" }
local ROCKS = { "8d96aa", "7f8aa3", "98a0b2" }

local Module = {}

-- A steady pseudo-random number from 0 to 1, so every build is the same.
local function noise(index: number, salt: number): number
	return (math.sin(index * 127.1 + salt * 311.7) * 43758.5453) % 1
end

-- One mountain: a green wooded foot, a rocky body, and a snowy cap, all
-- pyramids on one spot. Parts hold no collision; the walls keep players out.
local function mountain(parent: any, at: { number }, width: number, height: number, index: number)
	local frame = props.at(at[1], -1, at[2])
	local turn = { 0, (noise(index, 3) - 0.5) * 30, 0 }
	local rock = ROCKS[index % 3 + 1]
	local options = { Material = "Slate", Shadow = false, Turn = turn }
	kit.pyramid(parent, frame, { 0, 0, 0 }, width * 1.3, height * 0.5, FOOT_GREENS[index % 3 + 1], {
		Material = "Grass",
		Shadow = false,
		Turn = turn,
		Name = "Foot",
	})
	options.Name = "Body"
	kit.pyramid(parent, frame, { 0, 0, 0 }, width, height, rock, options)
	-- The cap starts where the body is a third as wide as at the bottom.
	local capStart = 0.68
	kit.pyramid(
		parent,
		frame,
		{ 0, height * capStart - 0.4, 0 },
		width * (1 - capStart) * 1.03,
		height * (1 - capStart) * 1.02,
		"f4f8ff",
		{ Material = "Snow", Shadow = false, Turn = turn, Name = "Snow" }
	)
end

-- Mountains along one side of the walls. `along` runs the length of the side
-- and `out` pushes away from the town.
local function ridge(
	parent: any,
	from: number,
	to: number,
	place: (along: number, out: number) -> { number },
	row: number,
	salt: number
)
	local along = from
	local index = salt
	while along < to do
		index += 1
		local scale = if row == 1 then 1 else 1.35
		local width = (120 + noise(index, 1) * 50) * scale
		local height = (95 + noise(index, 2) * 60) * (if row == 1 then 1 else 1.5)
		-- The foot reaches 0.65 of a width out from the middle.
		local out = width * 0.65 + 8 + (row - 1) * 150
		mountain(parent, place(along + width / 2, out), width, height, index)
		along += width * 0.7
	end
end

local function mountains(parent: any)
	for row = 1, 2 do
		local salt = row * 100
		-- Each side runs past the corners so they are filled.
		ridge(parent, EDGE.West - 160, EDGE.East + 160, function(x, out)
			return { x, EDGE.North + out }
		end, row, salt)
		ridge(parent, EDGE.West - 160, EDGE.East + 160, function(x, out)
			return { x, EDGE.South - out }
		end, row, salt + 30)
		ridge(parent, EDGE.South, EDGE.North, function(z, out)
			return { EDGE.West - out, z }
		end, row, salt + 60)
		ridge(parent, EDGE.South, EDGE.North, function(z, out)
			return { EDGE.East + out, z }
		end, row, salt + 80)
	end
end

-- Walls players can't see or cross: the edge of the world is the mountains.
local function walls(parent: any)
	local folder = kit.group(parent, "WorldEdge", "Folder")
	local width = EDGE.East - EDGE.West
	local depth = EDGE.North - EDGE.South
	local centerX = (EDGE.East + EDGE.West) / 2
	local centerZ = (EDGE.North + EDGE.South) / 2
	local options = { Collide = true, Transparency = 1, Shadow = false, Name = "Wall" }
	local thickness = 8
	for _, side in { -1, 1 } do
		kit.block(
			folder,
			props.at(centerX, 0, centerZ + side * (depth / 2 + thickness / 2)),
			{ 0, WALL_HEIGHT / 2, 0 },
			{ width + thickness * 2, WALL_HEIGHT, thickness },
			"ffffff",
			options
		)
		kit.block(
			folder,
			props.at(centerX + side * (width / 2 + thickness / 2), 0, centerZ),
			{ 0, WALL_HEIGHT / 2, 0 },
			{ thickness, WALL_HEIGHT, depth },
			"ffffff",
			options
		)
	end
end

local function woods(parent: any)
	local index = 0
	for x = -340, 370, 26 do
		for _, side in { -1, 1 } do
			index += 1
			local z = side * (122 + noise(index, 1) * 36)
			local at = props.at(x + noise(index, 2) * 14, 0, z)
			local kind = index % 4
			if kind == 0 then
				props.sakura(parent, at, 1.2)
			elseif kind == 1 then
				props.bamboo(parent, at, 9 + noise(index, 3) * 4)
			else
				props.pine(parent, at, 1 + noise(index, 4) * 0.6)
			end
			props.bush(
				parent,
				props.at(x + 11, 0, side * (101 + noise(index, 5) * 8)),
				0.8 + noise(index, 6)
			)
			if index % 3 == 0 then
				props.flowerPatch(
					parent,
					props.at(x, 0, side * (110 + noise(index, 7) * 6)),
					16,
					5,
					index
				)
			end
		end
	end
	-- West of the plaza.
	for z = -80, 80, 20 do
		index += 1
		local at = props.at(-305 - noise(index, 1) * 30, 0, z)
		if index % 2 == 0 then
			props.sakura(parent, at, 1.3)
		else
			props.pine(parent, at, 1.4)
		end
		props.bush(parent, props.at(-296, 0, z + 9), 1)
	end
end

local function clouds(parent: any)
	for index = 1, 22 do
		local at = props.at(
			-430 + noise(index, 1) * 900,
			135 + noise(index, 2) * 55,
			-300 + noise(index, 3) * 600
		)
		local scale = 0.7 + noise(index, 4) * 0.8
		for _, puff in { { 0, 0, 0, 34 }, { 15, -2, 3, 24 }, { -16, -3, -2, 26 }, { 4, 5, -3, 22 } } do
			kit.blob(
				parent,
				at,
				{ puff[1] * scale, puff[2] * scale, puff[3] * scale },
				{ puff[4] * scale, puff[4] * 0.45 * scale, puff[4] * 0.7 * scale },
				"ffffff",
				{ Shadow = false, Transparency = 0.12 }
			)
		end
	end
end

-- Townspeople walk each route's points in order and loop.
local function route(parent: any, name: string, walkers: number, points: { { number } })
	local folder = kit.group(parent, name, "Folder")
	folder:AddTag("AmbientRoute")
	folder:SetAttribute("Walkers", walkers)
	for index, point in points do
		folder:SetAttribute(`Point{index}`, kit.vector(point[1], point[2], point[3]))
	end
end

function Module.build(parent: any)
	local landscape = kit.group(parent, "Landscape", "Folder")
	mountains(landscape)
	walls(landscape)
	woods(landscape)
	clouds(kit.group(landscape, "Clouds", "Folder"))

	local routes = kit.group(parent, "Routes", "Folder")
	route(
		routes,
		"North",
		4,
		{ { -205, 0.6, 12 }, { 195, 0.6, 12 }, { 195, 0.6, 14 }, { -205, 0.6, 14 } }
	)
	route(
		routes,
		"South",
		4,
		{ { 195, 0.6, -12 }, { -205, 0.6, -12 }, { -205, 0.6, -14 }, { 195, 0.6, -14 } }
	)
	route(
		routes,
		"NorthShops",
		2,
		{ { -283, 0.3, 39 }, { -215, 0.3, 39 }, { -215, 0.3, 43 }, { -283, 0.3, 43 } }
	)
	route(
		routes,
		"SouthShops",
		2,
		{ { -215, 0.3, -39 }, { -283, 0.3, -39 }, { -283, 0.3, -43 }, { -215, 0.3, -43 } }
	)
	route(
		routes,
		"Park",
		2,
		{ { 260, 0.3, 27 }, { 260, 0.3, 62 }, { 248, 0.3, 66 }, { 256, 0.3, 34 } }
	)
	route(
		routes,
		"Fountain",
		2,
		{ { 307, 0.3, -15 }, { 341, 0.3, -15 }, { 341, 0.3, 15 }, { 307, 0.3, 15 } }
	)
end

return Module

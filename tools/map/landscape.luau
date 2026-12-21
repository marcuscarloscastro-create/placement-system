--!strict

--[[
	The backdrop: hills around the town, woods and flower fields behind the
	plots, clouds, and the routes townspeople stroll.
]]

local kit = require("./kit")
local props = require("./props")

local HILL_GREENS = { "79bf62", "6fb35b", "86c96d" }

local Module = {}

-- A steady pseudo-random number from 0 to 1, so every build is the same.
local function noise(index: number, salt: number): number
	return (math.sin(index * 127.1 + salt * 311.7) * 43758.5453) % 1
end

local function hill(parent: any, x: number, z: number, index: number)
	local diameter = 100 + noise(index, 1) * 60
	local height = 16 + noise(index, 2) * 20
	kit.ball(
		parent,
		props.at(x, 0, z),
		{ 0, height - diameter / 2, 0 },
		diameter,
		HILL_GREENS[index % 3 + 1],
		{
			Material = "Grass",
			Collide = true,
			Shadow = false,
		}
	)
	for tree = 1, 3 do
		local offsetX = (noise(index, 3 + tree) - 0.5) * 34
		local offsetZ = (noise(index, 7 + tree) - 0.5) * 34
		local radius = diameter / 2
		local top = height
			- radius
			+ math.sqrt(radius * radius - offsetX * offsetX - offsetZ * offsetZ)
		props.pine(
			parent,
			props.at(x + offsetX, top - 0.6, z + offsetZ),
			1.2 + noise(index, tree) * 0.8
		)
	end
end

local function hills(parent: any)
	local index = 0
	for x = -400, 480, 88 do
		for _, z in { -215, 215 } do
			index += 1
			hill(
				parent,
				x + (noise(index, 11) - 0.5) * 30,
				z + (noise(index, 12) - 0.5) * 30,
				index
			)
		end
	end
	for z = -130, 130, 87 do
		for _, x in { -410, 455 } do
			index += 1
			hill(parent, x, z, index)
		end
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
	hills(landscape)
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

--!strict

--[[
	The Japanese cat cafe dressing for one plot. Positions are relative to the
	plot: x and z from the lawn's center, y from the ground. The cafe faces -Z,
	with its walls at x = +-17.5, z = -27.5 (front) and z = -0.5 (back).

	Customers walk from the front door to the tables and kittens cross from the
	side cushions to the counter, so the floor between stays clear: furniture
	hugs the walls and corners, and everything here is pass-through.
]]

local roblox = require("@lune/roblox")

local kit = require("./kit")
local props = require("./props")
local slots = require("./slots")

local CFrame = roblox.CFrame

local WOOD_DARK = "6e4630"
local WOOD = "a9744c"
local WOOD_LIGHT = "c99b6d"
local PAPER = "fbf4e2"
local INDIGO = "34406e"
local VERMILION = "c8473a"
local ROOF = "3f4a63"
local ROOF_TRIM = "2f374c"
local WOODGRAIN = { Material = "Wood" }

local Module = {}

local function wainscot(parent: any, frame: any)
	-- { x, z, length, yawed }: the inside face of each wall.
	local runs = {
		{ -16.9, -14, 26, 1 },
		{ 16.9, -14, 26, 1 },
		{ -11.5, -26.9, 11, 0 },
		{ 11.5, -26.9, 11, 0 },
		{ -10.2, -1.1, 14, 0 },
		{ 10.2, -1.1, 14, 0 },
	}
	for _, run in runs do
		local wall = frame * props.at(run[1], 0, run[2], run[4] * 90)
		kit.block(parent, wall, { 0, 1.7, 0 }, { run[3], 2.5, 0.12 }, WOOD_LIGHT, WOODGRAIN)
		kit.block(parent, wall, { 0, 3.05, 0 }, { run[3], 0.3, 0.26 }, WOOD_DARK, WOODGRAIN)
		for offset = -run[3] / 2 + 1, run[3] / 2 - 1, 2.4 do
			kit.block(parent, wall, { offset, 1.7, 0 }, { 0.22, 2.5, 0.22 }, WOOD, WOODGRAIN)
		end
	end
end

local function timberFrame(parent: any, frame: any)
	for _, x in { -16.7, 16.7 } do
		for _, z in { -26.7, -18, -10, -1.3 } do
			kit.block(parent, frame, { x, 5.2, z }, { 0.7, 10, 0.7 }, WOOD_DARK, WOODGRAIN)
		end
		kit.block(parent, frame, { x, 9.8, -14 }, { 0.8, 0.8, 26.6 }, WOOD_DARK, WOODGRAIN)
	end
	for _, z in { -26.7, -1.3 } do
		kit.block(parent, frame, { 0, 10.1, z }, { 34.2, 0.7, 0.7 }, WOOD_DARK, WOODGRAIN)
	end
	-- Thin rods for the lanterns, so the camera still sees into the cafe.
	for _, z in { -18, -10 } do
		kit.block(parent, frame, { 0, 10, z }, { 33.4, 0.18, 0.18 }, WOOD_DARK)
	end
end

-- A sliding-screen window: a paper pane behind a wooden grid. Its front is -Z.
local function shoji(parent: any, frame: any, width: number, height: number)
	kit.block(parent, frame, { 0, 0, 0 }, { width, height, 0.12 }, PAPER)
	for _, x in { -width / 2, width / 2 } do
		kit.block(
			parent,
			frame,
			{ x, 0, -0.1 },
			{ 0.32, height + 0.32, 0.18 },
			WOOD_DARK,
			WOODGRAIN
		)
	end
	for _, y in { -height / 2, height / 2 } do
		kit.block(parent, frame, { 0, y, -0.1 }, { width + 0.32, 0.32, 0.18 }, WOOD_DARK, WOODGRAIN)
	end
	for index = 1, 2 do
		local x = -width / 2 + index * width / 3
		kit.block(parent, frame, { x, 0, -0.09 }, { 0.12, height, 0.1 }, WOOD, WOODGRAIN)
	end
	for index = 1, 2 do
		local y = -height / 2 + index * height / 3
		kit.block(parent, frame, { 0, y, -0.09 }, { width, 0.12, 0.1 }, WOOD, WOODGRAIN)
	end
end

local function windows(parent: any, frame: any)
	for _, z in { -22, -14, -6 } do
		-- Inside and outside of each side wall.
		shoji(parent, frame * props.at(-16.9, 5.9, z, -90), 4.6, 3.8)
		shoji(parent, frame * props.at(16.9, 5.9, z, 90), 4.6, 3.8)
		shoji(parent, frame * props.at(-18.1, 5.9, z, 90), 4.6, 3.8)
		shoji(parent, frame * props.at(18.1, 5.9, z, -90), 4.6, 3.8)
	end
	for _, x in { -11.5, 11.5 } do
		shoji(parent, frame * props.at(x, 5.4, -28.1, 0), 7, 4.4)
		-- A flower box under each front window.
		kit.block(parent, frame, { x, 2.7, -28.5 }, { 7, 0.7, 0.9 }, WOOD, WOODGRAIN)
		for offset = -2.8, 2.8, 1.4 do
			kit.blob(parent, frame, { x + offset, 3.25, -28.5 }, { 1.1, 0.8, 0.9 }, "5fa85a")
			kit.blob(
				parent,
				frame,
				{ x + offset + 0.2, 3.6, -28.7 },
				{ 0.5, 0.5, 0.5 },
				if offset % 2.8 < 1 then "ff9ec4" else "ffffff"
			)
		end
	end
end

local function tatami(parent: any, frame: any)
	for _, x in { -slots.TABLE_X, slots.TABLE_X } do
		for _, z in slots.TABLE_ROWS do
			kit.block(
				parent,
				frame,
				{ x, 0.5, z },
				{ 10.4, 0.1, 6.4 },
				"bfbb78",
				{ Material = "Fabric" }
			)
			for _, edge in { -3.1, 3.1 } do
				kit.block(parent, frame, { x, 0.53, z + edge }, { 10.4, 0.1, 0.35 }, INDIGO, {
					Material = "Fabric",
				})
			end
			kit.block(parent, frame, { x, 0.53, z }, { 0.14, 0.1, 6 }, "8f8a55")
			-- A tea set on the table.
			kit.blob(parent, frame, { x, 2.55, z }, { 0.9, 0.7, 0.9 }, "4a6b62")
			kit.rod(
				parent,
				frame,
				{ x + 0.55, 2.62, z },
				0.55,
				0.18,
				"4a6b62",
				{ Turn = { 0, 0, 25 } }
			)
			for _, side in { -1.2, 1.2 } do
				kit.post(parent, frame, { x + side, 2.42, z + 0.5 }, 0.42, 0.5, PAPER)
				kit.post(parent, frame, { x + side, 2.64, z + 0.5 }, 0.05, 0.4, "8cae5a")
			end
			-- Dango on a little plate.
			kit.post(parent, frame, { x, 2.25, z - 1.2 }, 0.1, 1.4, "f3efe6")
			for index, hex in { "ffb3c7", PAPER, "a7cf7a" } do
				kit.blob(
					parent,
					frame,
					{ x - 0.8 + index * 0.4, 2.52, z - 1.2 },
					{ 0.4, 0.4, 0.4 },
					hex
				)
			end
		end
	end
end

local function hangingLanterns(parent: any, frame: any)
	for _, z in { -18, -10 } do
		for index, x in { -11.5, 11.5 } do
			local hex = if (index == 1) == (z == -18) then "f2b866" else "ee6f5b"
			kit.post(parent, frame, { x, 9.45, z }, 1.1, 0.08, "3b2b2b")
			props.paperLantern(parent, frame * CFrame.new(x, 8, z), hex, hex == "f2b866")
		end
	end
end

-- Short door curtains hung high enough that players only brush them.
local function noren(parent: any, frame: any, width: number, label: { string })
	local flap = width / #label
	kit.rod(parent, frame, { 0, 0.75, 0 }, width + 0.8, 0.22, WOOD_DARK, WOODGRAIN)
	for index, text in label do
		-- A viewer facing +Z has +X on their left, so the first flap goes there.
		local x = width / 2 - (index - 0.5) * flap
		local cloth = kit.block(parent, frame, { x, -0.1, 0 }, { flap - 0.12, 1.6, 0.08 }, INDIGO, {
			Material = "Fabric",
		})
		if text ~= "" then
			kit.sign(cloth, "Front", text, PAPER)
		end
		-- The mirrored flap's text, so the back reads in order too.
		local mirrored = label[#label - index + 1]
		if mirrored ~= "" then
			kit.sign(cloth, "Back", mirrored, PAPER)
		end
	end
end

local function counter(parent: any, frame: any)
	-- The counter top is 12 wide, from y = 0.45 to 3.95, centered at z = -4.
	for offset = -5.4, 5.4, 1.2 do
		kit.block(parent, frame, { offset, 2.1, -5.32 }, { 0.5, 3.2, 0.12 }, WOOD_LIGHT, WOODGRAIN)
	end
	kit.block(parent, frame, { 0, 4.05, -4 }, { 12.8, 0.3, 3.1 }, WOOD_DARK, WOODGRAIN)
	noren(parent, frame * CFrame.new(0, 10.4, -5.4), 9, { "ね", "こ", "カ", "フェ" })
	for _, x in { -5.6, 5.6 } do
		kit.block(parent, frame, { x, 7.7, -5.4 }, { 0.4, 7.4, 0.4 }, WOOD_DARK, WOODGRAIN)
	end

	-- A beckoning cat.
	local cat = kit.group(parent, "ManekiNeko")
	local luck = frame * CFrame.new(-5, 4.2, -4)
	kit.blob(cat, luck, { 0, 0.75, 0 }, { 1.4, 1.6, 1.2 }, "fffaf0")
	kit.blob(cat, luck, { 0, 1.9, -0.05 }, { 1.3, 1.15, 1.1 }, "fffaf0")
	for _, x in { -0.42, 0.42 } do
		kit.wedge(cat, luck, { x, 2.55, 0 }, { 0.35, 0.45, 0.25 }, VERMILION)
		kit.blob(cat, luck, { x * 0.55, 2, -0.56 }, { 0.16, 0.22, 0.1 }, "2b2b2b")
	end
	kit.blob(cat, luck, { 0, 1.75, -0.6 }, { 0.18, 0.12, 0.1 }, "ff8a9a")
	kit.blob(cat, luck, { 0.75, 2, -0.2 }, { 0.45, 0.9, 0.45 }, "fffaf0")
	kit.post(cat, luck, { 0, 1.35, 0 }, 0.18, 1.15, VERMILION)
	kit.blob(cat, luck, { 0, 0.85, -0.62 }, { 0.6, 0.7, 0.2 }, "ffcc4d", { Material = "Metal" })

	-- A bonsai.
	local bonsai = frame * CFrame.new(5, 4.2, -4)
	kit.block(parent, bonsai, { 0, 0.3, 0 }, { 1.6, 0.6, 1.1 }, INDIGO)
	kit.rod(parent, bonsai, { 0.1, 0.95, 0 }, 0.9, 0.28, "6b4a3a", { Turn = { 0, 0, 70 } })
	for _, leaf in { { -0.5, 1.5, 1.2 }, { 0.5, 1.7, 1 }, { 0.1, 2, 0.9 } } do
		kit.blob(
			parent,
			bonsai,
			{ leaf[1], leaf[2], 0 },
			{ leaf[3], leaf[3] * 0.6, leaf[3] },
			"4f9452"
		)
	end

	-- A tray of sweets.
	for index, hex in { "ffb3c7", "d9a05b", "a7cf7a", PAPER, "ffb3c7" } do
		kit.blob(parent, frame, { -1.9 + index * 0.65, 4.4, -4.8 }, { 0.55, 0.4, 0.55 }, hex)
	end
end

local function backWall(parent: any, frame: any)
	for _, side in { -1, 1 } do
		for _, y in { 4.6, 6.4 } do
			kit.block(parent, frame, { side * 7.6, y, -1.55 }, { 7, 0.22, 1 }, WOOD_DARK, WOODGRAIN)
			for index = 0, 5 do
				local x = side * (4.6 + index * 1.2)
				local hex = ({ "7aa6c2", "e8b4a0", "a7cf7a", PAPER, "c8a2d6", "e0c068" })[index + 1]
				if (index + math.floor(y)) % 2 == 0 then
					kit.post(parent, frame, { x, y + 0.6, -1.55 }, 0.95, 0.7, hex)
					kit.post(parent, frame, { x, y + 1.14, -1.55 }, 0.14, 0.76, WOOD)
				else
					kit.blob(parent, frame, { x, y + 0.46, -1.55 }, { 0.85, 0.7, 0.85 }, hex)
				end
			end
		end
		-- A hanging scroll with a paw print.
		local x = side * 14.2
		kit.block(
			parent,
			frame,
			{ x, 6.2, -1.1 },
			{ 2.4, 4.6, 0.1 },
			VERMILION,
			{ Material = "Fabric" }
		)
		local scroll = kit.block(parent, frame, { x, 6.2, -1.2 }, { 1.9, 3.8, 0.1 }, PAPER)
		kit.sign(scroll, "Front", if side < 0 then "福\n🐾" else "猫\n🐾", "3b2b2b")
		for _, y in { 8.55, 3.85 } do
			kit.rod(parent, frame, { x, y, -1.15 }, 2.8, 0.22, WOOD_DARK)
		end
	end

	local menu = kit.block(
		parent,
		frame,
		{ 0, 7.3, -0.9 },
		{ 5.6, 4.2, 0.2 },
		"2f3a33",
		{ Name = "Menu" }
	)
	kit.sign(
		menu,
		"Front",
		"~ Menu ~\nMatcha Latte 抹茶\nHanami Dango 団子\nTaiyaki たい焼き\nSakura Mochi 桜餅",
		PAPER
	)
	kit.block(parent, frame, { 0, 9.6, -0.9 }, { 6.6, 0.4, 0.5 }, WOOD_DARK, WOODGRAIN)
end

local function catTree(parent: any, frame: any, cushion: string)
	local tree = kit.group(parent, "CatTree")
	kit.post(tree, frame, { 0, 0.6, 0 }, 0.3, 2.2, WOOD, WOODGRAIN)
	kit.post(tree, frame, { 0, 3.6, 0 }, 6.2, 0.55, "d9c3a0", { Material = "Fabric" })
	for index, level in { { 2.6, -0.7 }, { 4.8, 0.7 }, { 6.8, 0 } } do
		kit.post(tree, frame, { level[2], level[1], 0 }, 0.3, 2.1, WOOD_LIGHT, WOODGRAIN)
		kit.post(
			tree,
			frame,
			{ level[2], level[1] + 0.25, 0 },
			0.22,
			1.6,
			cushion,
			{ Material = "Fabric" }
		)
		if index == 2 then
			kit.post(tree, frame, { level[2] + 0.6, level[1] - 0.8, -0.6 }, 1.2, 0.05, "3b2b2b")
			kit.ball(tree, frame, { level[2] + 0.6, level[1] - 1.5, -0.6 }, 0.6, VERMILION, {
				Material = "Fabric",
			})
		end
	end
end

local function cornerPieces(parent: any, frame: any)
	catTree(parent, frame * CFrame.new(-15.2, 0.4, -3), "ee8f86")
	catTree(parent, frame * CFrame.new(15.2, 0.4, -3), "8fa8e0")
	for _, x in { -15.4, 15.4 } do
		local pot = frame * CFrame.new(x, 0.45, -25.4)
		kit.post(parent, pot, { 0, 0.8, 0 }, 1.6, 1.8, INDIGO)
		kit.post(parent, pot, { 0, 1.62, 0 }, 0.08, 1.6, "5a3d2b", { Material = "Ground" })
		props.bamboo(parent, pot * CFrame.new(0, 1.6, 0), 5.5)
	end
	-- Wall shelves with yarn between the windows.
	for _, side in { -1, 1 } do
		for index, z in { -18, -10 } do
			kit.block(parent, frame, { side * 16.1, 7.6, z }, { 1.4, 0.22, 2.6 }, WOOD, WOODGRAIN)
			local yarn = if (index + side) % 2 == 0 then "ff9ec4" else "8fd0c8"
			kit.ball(
				parent,
				frame,
				{ side * 16.1, 8.2, z - 0.5 },
				0.95,
				yarn,
				{ Material = "Fabric" }
			)
			kit.ball(
				parent,
				frame,
				{ side * 16.1, 8.05, z + 0.6 },
				0.65,
				"ffd166",
				{ Material = "Fabric" }
			)
		end
	end
end

-- Tiled eaves along the top of every wall, sloping outward.
local function roof(parent: any, frame: any)
	local runs = {
		-- { x, z, length, yaw so local -Z points outward }
		{ 0, -28.6, 39, 0 },
		{ 0, 0.6, 39, 180 },
		{ -18.6, -14, 27, 90 },
		{ 18.6, -14, 27, -90 },
	}
	for _, run in runs do
		local edge = frame * props.at(run[1], 0, run[2], run[4])
		kit.wedge(
			parent,
			edge,
			{ 0, 11.2, -0.4 },
			{ run[3], 1.6, 3.6 },
			ROOF,
			{ Material = "Slate" }
		)
		kit.block(parent, edge, { 0, 10.3, -0.4 }, { run[3], 0.3, 3.8 }, WOOD_DARK, WOODGRAIN)
		kit.rod(parent, edge, { 0, 12.1, 1.45 }, run[3], 0.55, ROOF_TRIM)
		for offset = -run[3] / 2 + 1, run[3] / 2 - 1, 3 do
			kit.rod(
				parent,
				edge,
				{ offset, 11.3, -0.4 },
				3.9,
				0.35,
				ROOF_TRIM,
				{ Turn = { -24, 90, 0 } }
			)
		end
	end
end

local function frontage(parent: any, frame: any)
	noren(parent, frame * CFrame.new(0, 8.4, -28.3), 10, { "", "猫", "🐾", "喫", "" })
	for _, x in { -6.4, 6.4 } do
		kit.block(parent, frame, { x, 9, -28.7 }, { 0.2, 0.2, 1.6 }, WOOD_DARK)
		props.paperLantern(parent, frame * CFrame.new(x, 7.4, -29.3), "ee6f5b", true)
		props.stoneLantern(parent, frame * CFrame.new(x * 1.25, 0.2, -31.5))
	end
	for _, x in { -23, 23 } do
		props.fence(parent, frame * CFrame.new(x, 0.2, -34), 30, "d2b27a")
		for offset = -12, 12, 8 do
			props.flowerPatch(
				parent,
				frame * CFrame.new(x + offset, 0.2, -32.4),
				5,
				1.4,
				offset // 1
			)
		end
	end
end

-- The strip of lawn on each side of the cafe, between its wall and the hedge.
local function gardens(parent: any, frame: any)
	-- West: a koi pool under a blossom tree.
	props.sakura(parent, frame * CFrame.new(-31, 0.2, -8), 0.95)
	local pool = frame * CFrame.new(-28, 0.2, -21)
	kit.post(parent, pool, { 0, 0.2, 0 }, 0.4, 10, "8f8f8a", { Material = "Slate" })
	kit.post(
		parent,
		pool,
		{ 0, 0.42, 0 },
		0.1,
		8.8,
		"6ec6e0",
		{ Material = "Glass", Transparency = 0.2 }
	)
	local fish = {
		{ X = -1.8, Z = 1, Color = "ff8a3d" },
		{ X = 1.6, Z = -1.2, Color = "ffffff" },
		{ X = 0.6, Z = 2.2, Color = "ff5a4f" },
	}
	for index, koi in fish do
		kit.blob(
			parent,
			pool * props.at(koi.X, 0.5, koi.Z, index * 100),
			{ 0, 0, 0 },
			{ 0.5, 0.18, 1.3 },
			koi.Color
		)
	end
	for _, pad in { { -2.4, -2, 1.5 }, { 2.8, 1.6, 1.1 } } do
		kit.post(parent, pool, { pad[1], 0.52, pad[2] }, 0.08, pad[3], "4f9452")
		kit.blob(parent, pool, { pad[1], 0.75, pad[2] }, { 0.5, 0.4, 0.5 }, "ffb0d0")
	end
	for angle = 0, 330, 30 do
		local rad = math.rad(angle)
		kit.blob(
			parent,
			pool,
			{ math.cos(rad) * 5.1, 0.45, math.sin(rad) * 5.1 },
			{ 1.6, 0.9, 1.3 },
			if angle % 60 == 0 then "a3a39d" else "8a8a85",
			{ Material = "Slate" }
		)
	end
	props.bench(parent, frame * props.at(-34.5, 0.2, -23, -90))

	-- East: a raked gravel garden.
	local gravel = frame * CFrame.new(28.5, 0.2, -15)
	kit.block(parent, gravel, { 0, 0.1, 0 }, { 16, 0.2, 24 }, "e4ded0", { Material = "Sand" })
	for offset = -10, 10, 2.5 do
		kit.block(parent, gravel, { 0, 0.22, offset }, { 15, 0.06, 0.25 }, "cfc7b5")
	end
	for _, edge in
		{
			{ 0, 12.2, 16.8, 0.4 },
			{ 0, -12.2, 16.8, 0.4 },
			{ 8.2, 0, 0.4, 24.8 },
			{ -8.2, 0, 0.4, 24.8 },
		}
	do
		kit.block(
			parent,
			gravel,
			{ edge[1], 0.25, edge[2] },
			{ edge[3], 0.5, edge[4] },
			WOOD_DARK,
			WOODGRAIN
		)
	end
	for _, rock in { { -3, -5, 3.2 }, { -1.2, -3.6, 1.6 }, { 3.5, 4, 2.6 }, { 2, 7, 1.3 } } do
		kit.blob(
			parent,
			gravel,
			{ rock[1], 0.6, rock[2] },
			{ rock[3], rock[3] * 0.7, rock[3] },
			"7f817c",
			{
				Material = "Slate",
			}
		)
	end
	props.stoneLantern(parent, gravel * CFrame.new(5, 0.2, -8))
	props.bamboo(parent, gravel * CFrame.new(5.5, 0.2, 9), 8)
	props.bamboo(parent, gravel * CFrame.new(3.5, 0.2, 10.5), 6.5)
end

function Module.build(parent: any, frame: any)
	wainscot(parent, frame)
	timberFrame(parent, frame)
	windows(parent, frame)
	tatami(parent, frame)
	hangingLanterns(parent, frame)
	counter(parent, frame)
	backWall(parent, frame)
	cornerPieces(parent, frame)
	roof(parent, frame)
	frontage(parent, frame)
	gardens(parent, frame)
end

return Module

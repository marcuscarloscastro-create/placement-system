--!strict

-- The shop street around the egg plaza, and the street furniture.

local roblox = require("@lune/roblox")

local kit = require("./kit")
local props = require("./props")

local CFrame = roblox.CFrame

local WOOD = "8a5a3c"
local WOOD_LIGHT = "c99b6d"
local CREAM = "fbf4e2"
local WOODGRAIN = { Material = "Wood" }
local SOLID = { Collide = true }

type Shop = {
	Name: string,
	Sign: string,
	X: number,
	-- 1 for the north side of the plaza, -1 for the south.
	Side: number,
	Wall: string,
	Accent: string,
	Goods: string,
}

local SHOPS: { Shop } = {
	{
		Name = "Bakery",
		Sign = "🥐 Paw Bakery",
		X = -274,
		Side = 1,
		Wall = "f7dfb4",
		Accent = "d9713f",
		Goods = "bread",
	},
	{
		Name = "ToyShop",
		Sign = "🧶 Yarn & Toys",
		X = -250,
		Side = 1,
		Wall = "bfe0ee",
		Accent = "4a86c5",
		Goods = "toys",
	},
	{
		Name = "FlowerShop",
		Sign = "🌸 Blossoms",
		X = -226,
		Side = 1,
		Wall = "f6cbd9",
		Accent = "c65b84",
		Goods = "flowers",
	},
	{
		Name = "TeaHouse",
		Sign = "🍵 Tea House",
		X = -274,
		Side = -1,
		Wall = "e6eecb",
		Accent = "5f8a4c",
		Goods = "tea",
	},
	{
		Name = "Boutique",
		Sign = "🎀 Kitty Boutique",
		X = -250,
		Side = -1,
		Wall = "e2d2f4",
		Accent = "8560b8",
		Goods = "bows",
	},
	{
		Name = "BookShop",
		Sign = "📚 Nap & Read",
		X = -226,
		Side = -1,
		Wall = "f4e1c1",
		Accent = "9c4f3d",
		Goods = "books",
	},
}

local BRIGHT = { "ff7a7a", "ffd166", "7ecf8a", "6fb7ff", "c99bff", "ff9ec4" }

local Module = {}

-- A stall of goods under one window.
local function goods(parent: any, frame: any, kind: string)
	kit.block(
		parent,
		frame,
		{ 0, 1.7, 0 },
		{ 5.4, 0.3, 1.8 },
		WOOD_LIGHT,
		{ Material = "WoodPlanks" }
	)
	for _, x in { -2.4, 2.4 } do
		kit.block(parent, frame, { x, 0.8, 0 }, { 0.3, 1.6, 1.4 }, WOOD, WOODGRAIN)
	end
	for index = 0, 4 do
		local x = -2 + index
		local color = BRIGHT[index % #BRIGHT + 1]
		if kind == "bread" then
			kit.blob(
				parent,
				frame,
				{ x, 2.2, 0 },
				{ 0.85, 0.65, 1.3 },
				if index % 2 == 0 then "d99a4e" else "e8b76a"
			)
			kit.blob(parent, frame, { x, 2.45, 0 }, { 0.6, 0.3, 0.3 }, "f3d39a")
		elseif kind == "toys" then
			kit.ball(parent, frame, { x, 2.3, 0 }, 0.85, color, { Material = "Fabric" })
		elseif kind == "flowers" then
			kit.post(parent, frame, { x, 2.25, 0 }, 0.8, 0.65, "b5683f")
			for petal = -1, 1 do
				kit.blob(
					parent,
					frame,
					{ x + petal * 0.2, 3 + (petal % 2) * 0.2, petal * 0.15 },
					{ 0.5, 0.5, 0.5 },
					color
				)
			end
		elseif kind == "tea" then
			kit.blob(
				parent,
				frame,
				{ x, 2.3, 0 },
				{ 0.75, 0.7, 0.75 },
				if index % 2 == 0 then "4a6b62" else "8a5a3c"
			)
			kit.post(parent, frame, { x, 2.7, 0 }, 0.2, 0.25, "2f2a28")
		elseif kind == "bows" then
			for side = -1, 1, 2 do
				kit.blob(
					parent,
					frame,
					{ x + side * 0.25, 2.25, 0 },
					{ 0.55, 0.45, 0.25 },
					color,
					{ Material = "Fabric" }
				)
			end
			kit.ball(parent, frame, { x, 2.25, -0.05 }, 0.25, CREAM)
		else
			kit.block(parent, frame, { x, 2.4, 0 }, { 0.55, 1.1 + index % 3 * 0.15, 1.1 }, color)
			kit.block(parent, frame, { x, 2.4, -0.57 }, { 0.4, 0.15, 0.04 }, CREAM)
		end
	end
end

local function shop(parent: any, spec: Shop)
	local model = kit.group(parent, spec.Name)
	local frame = props.at(spec.X, 0, spec.Side * 53, if spec.Side > 0 then 0 else 180)

	kit.block(
		model,
		frame,
		{ 0, 0.4, 0 },
		{ 21, 0.8, 13 },
		"9a9288",
		{ Material = "Slate", Collide = true }
	)
	kit.block(model, frame, { 0, 6.3, 0 }, { 20, 11, 12 }, spec.Wall, SOLID)
	for _, x in { -10, 10 } do
		kit.block(model, frame, { x, 6.3, -6 }, { 0.7, 11, 0.7 }, WOOD, WOODGRAIN)
	end

	-- Door.
	kit.block(model, frame, { 0, 4, -6.1 }, { 3.8, 6.6, 0.3 }, WOOD, WOODGRAIN)
	kit.block(model, frame, { 0, 3.9, -6.3 }, { 3, 6, 0.2 }, spec.Accent)
	kit.ball(model, frame, { 1, 3.8, -6.5 }, 0.35, "ffcc4d", { Material = "Metal" })
	kit.block(model, frame, { 0, 5.3, -6.42 }, { 1.7, 1.7, 0.08 }, "bfe6ff", { Material = "Glass" })

	-- Display windows with their stalls.
	for _, x in { -6.2, 6.2 } do
		kit.block(model, frame, { x, 5.2, -6.05 }, { 5.6, 4.4, 0.2 }, WOOD, WOODGRAIN)
		kit.block(
			model,
			frame,
			{ x, 5.2, -6.2 },
			{ 5, 3.8, 0.1 },
			"bfe6ff",
			{ Material = "Glass", Transparency = 0.15 }
		)
		kit.block(model, frame, { x, 5.2, -6.28 }, { 0.2, 3.8, 0.08 }, WOOD)
		kit.block(model, frame, { x, 5.2, -6.28 }, { 5, 0.2, 0.08 }, WOOD)
		goods(model, frame * CFrame.new(x, 0.8, -7.4), spec.Goods)
	end

	-- A striped awning, sloping down toward the street.
	for index = 0, 9 do
		kit.block(
			model,
			frame,
			{ -9 + index * 2, 8.4, -7.6 },
			{ 2, 0.25, 3.6 },
			if index % 2 == 0 then spec.Accent else CREAM,
			{ Turn = { -18, 0, 0 } }
		)
		kit.blob(
			model,
			frame,
			{ -9 + index * 2, 7.75, -9.3 },
			{ 2, 0.8, 0.3 },
			if index % 2 == 0 then spec.Accent else CREAM
		)
	end

	local board = kit.block(
		model,
		frame,
		{ 0, 10.4, -6.4 },
		{ 13, 2.4, 0.4 },
		spec.Accent,
		{ Name = "Sign" }
	)
	kit.sign(board, "Front", spec.Sign, "ffffff")
	kit.block(model, frame, { 0, 11.75, -6.4 }, { 13.6, 0.3, 0.6 }, CREAM)

	-- Tiled gable roof, ridge running along the street front.
	kit.block(model, frame, { 0, 12.1, 0 }, { 22, 0.5, 14 }, WOOD, WOODGRAIN)
	for _, half in { -1, 1 } do
		kit.wedge(
			model,
			frame,
			{ 0, 14.35, half * 3.5 },
			{ 22, 4, 7 },
			spec.Accent,
			{ Material = "Slate", Turn = { 0, if half < 0 then 0 else 180, 0 }, Collide = true }
		)
	end
	kit.rod(model, frame, { 0, 16.4, 0 }, 22.6, 0.8, "4a4358")
	-- Round attic window and a chimney.
	kit.block(model, frame, { 6.5, 15.6, 2 }, { 1.6, 3.4, 1.6 }, "a65a46", { Material = "Brick" })

	for _, x in { -8.8, 8.8 } do
		kit.post(model, frame, { x, 1.5, -8.6 }, 1.4, 1.5, "b5683f")
		props.bush(model, frame * CFrame.new(x, 1.4, -8.6), 0.6)
	end
	props.paperLantern(model, frame * CFrame.new(-2.9, 6.6, -6.8), spec.Accent, true)
	props.paperLantern(model, frame * CFrame.new(2.9, 6.6, -6.8), spec.Accent, false)
end

local function torii(parent: any, frame: any)
	local gate = kit.group(parent, "Torii")
	for _, x in { -15.5, 15.5 } do
		kit.post(gate, frame, { x, 7, 0 }, 14, 1.6, "c8473a", { Collide = true })
		kit.post(gate, frame, { x, 0.7, 0 }, 1.4, 2.3, "3b3540", { Collide = true })
	end
	kit.block(gate, frame, { 0, 12, 0 }, { 33, 0.9, 1 }, "c8473a")
	kit.block(gate, frame, { 0, 14.3, 0 }, { 36, 1.1, 1.4 }, "c8473a")
	kit.block(gate, frame, { 0, 15.2, 0 }, { 38, 0.7, 1.8 }, "2f2a33")
	for _, x in { -18.6, 18.6 } do
		kit.wedge(
			gate,
			frame,
			{ x, 15.9, 0 },
			{ 1.8, 0.8, 2 },
			"2f2a33",
			{ Turn = { 0, if x < 0 then 90 else -90, 0 } }
		)
	end
	local plate = kit.block(gate, frame, { 0, 13.15, -0.2 }, { 8, 1.5, 1.2 }, "2f2a33")
	kit.sign(plate, "Front", "Kitten Town 🐾", "ffe3b0")
	kit.sign(plate, "Back", "Kitten Town 🐾", "ffe3b0")
	for _, x in { -9, 9 } do
		props.paperLantern(gate, frame * CFrame.new(x, 10.4, 0), "ee6f5b", false)
	end
end

function Module.build(parent: any)
	local town = kit.group(parent, "Town", "Folder")
	for _, spec in SHOPS do
		shop(town, spec)
	end

	-- Cobbled walks in front of both rows of shops.
	for _, side in { -1, 1 } do
		kit.block(town, props.at(-250, 0, side * 41), { 0, 0.15, 0 }, { 74, 0.3, 9 }, "cbbfae", {
			Material = "Cobblestone",
			Collide = true,
		})
		props.bench(town, props.at(-262, 0.3, side * 37, if side > 0 then 0 else 180))
		props.bench(town, props.at(-238, 0.3, side * 37, if side > 0 then 0 else 180))
		for _, x in { -286, -212 } do
			props.streetLamp(town, props.at(x, 0.3, side * 41, if x < -250 then 0 else 180))
		end
	end

	-- Lamps along the avenue, between the cafes' front paths.
	for _, x in { -182, -118, -82, -18, 18, 82, 118, 182 } do
		for _, side in { -1, 1 } do
			props.streetLamp(town, props.at(x, 0.6, side * 15.2, side * 90))
		end
	end
	for _, x in { -100, 0, 100 } do
		for _, side in { -1, 1 } do
			props.bench(town, props.at(x - 7, 0.6, side * 15, if side > 0 then 0 else 180))
			props.flowerPatch(town, props.at(x + 6, 0, side * 19.5), 20, 3, x // 1 + side)
			props.bush(town, props.at(x, 0, side * 19), 0.9)
		end
	end

	torii(town, props.at(-198, 0, 0, 90))
	torii(town, props.at(206, 0, 0, 90))
end

return Module

--!strict

-- Props used in more than one area. Each stands on the frame's ground point.

local roblox = require("@lune/roblox")

local kit = require("./kit")

local CFrame = roblox.CFrame

local LEAF_GREENS = { "5fa85a", "74bd63", "4f9452" }
local PETALS = { "ff9ec4", "ffd166", "c6a4ff", "ffffff", "ff8a80" }

local Module = {}

function Module.at(x: number, y: number, z: number, yaw: number?): any
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw or 0), 0)
end

function Module.sakura(parent: any, frame: any, scale: number)
	local tree = kit.group(parent, "Sakura")
	kit.post(tree, frame, { 0, 3 * scale, 0 }, 6 * scale, 1.1 * scale, "6b4a3a", { Collide = true })
	local blobs = {
		{ 0, 7.4, 0, 6.4 },
		{ 2.3, 6.5, 0.8, 4.2 },
		{ -2.2, 6.7, -0.7, 4.4 },
		{ 0.4, 8.9, -0.4, 4 },
	}
	for index, blob in blobs do
		local crown = kit.blob(
			tree,
			frame,
			{ blob[1] * scale, blob[2] * scale, blob[3] * scale },
			{ blob[4] * scale, blob[4] * 0.75 * scale, blob[4] * scale },
			if index % 2 == 0 then "ffc4dc" else "ffb0d0",
			{ Shadow = index == 1 }
		)
		if index == 1 then
			kit.particles(crown, {
				Color = "ffc4dc",
				Size = 0.22,
				Rate = 2,
				Lifetime = { 4, 6 },
				Speed = { 0.5, 1.5 },
				Spread = 180,
				Gravity = -1.2,
				Direction = "Bottom",
			})
		end
	end
end

function Module.pine(parent: any, frame: any, scale: number)
	local tree = kit.group(parent, "Pine")
	kit.post(tree, frame, { 0, 1.5 * scale, 0 }, 3 * scale, 1 * scale, "6b4a3a", { Collide = true })
	for tier = 0, 3 do
		local width = (6 - tier * 1.3) * scale
		kit.blob(
			tree,
			frame,
			{ 0, (3.6 + tier * 1.8) * scale, 0 },
			{ width, 2.4 * scale, width },
			if tier % 2 == 0 then "3f7d55" else "4a8f60"
		)
	end
end

function Module.bamboo(parent: any, frame: any, height: number)
	local clump = kit.group(parent, "Bamboo")
	local stalks = { { 0, 0, 1 }, { 0.5, 0.3, 0.8 }, { -0.4, 0.35, 0.9 } }
	for _, stalk in stalks do
		local tall = height * stalk[3]
		kit.post(clump, frame, { stalk[1], tall / 2, stalk[2] }, tall, 0.28, "8fbf5a")
		for joint = 1, 3 do
			kit.post(clump, frame, { stalk[1], tall * joint / 4, stalk[2] }, 0.1, 0.36, "6f9c3f")
		end
		for leaf = 0, 2 do
			kit.blob(
				clump,
				frame
					* CFrame.new(stalk[1], tall - leaf * 0.6, stalk[2])
					* CFrame.Angles(0, leaf * 2.1, 0),
				{ 0.6, 0, 0 },
				{ 1.3, 0.12, 0.4 },
				"7cb342"
			)
		end
	end
end

function Module.bush(parent: any, frame: any, scale: number)
	for index, offset in { { 0, 1, 0, 2.6 }, { 1.2, 0.7, 0.3, 1.8 }, { -1.1, 0.7, -0.2, 2 } } do
		kit.blob(
			parent,
			frame,
			{ offset[1] * scale, offset[2] * scale, offset[3] * scale },
			{ offset[4] * scale, offset[4] * 0.75 * scale, offset[4] * scale },
			LEAF_GREENS[index]
		)
	end
end

function Module.flowerPatch(parent: any, frame: any, count: number, radius: number, seed: number)
	local patch = kit.group(parent, "Flowers")
	for index = 1, count do
		-- A golden-angle spiral spreads the flowers without clumps.
		local angle = index * 2.39996 + seed
		local distance = radius * math.sqrt(index / count)
		local height = 0.55 + ((index * 7 + seed) % 5) * 0.09
		local x = math.cos(angle) * distance
		local z = math.sin(angle) * distance
		kit.post(patch, frame, { x, height / 2, z }, height, 0.12, "4f9452")
		kit.blob(
			patch,
			frame,
			{ x, height + 0.1, z },
			{ 0.55, 0.35, 0.55 },
			PETALS[(index + seed) % #PETALS + 1]
		)
	end
end

function Module.stoneLantern(parent: any, frame: any)
	local lantern = kit.group(parent, "StoneLantern")
	local stone = { Material = "Slate" }
	kit.post(lantern, frame, { 0, 0.3, 0 }, 0.6, 1.8, "9a9a95", stone)
	kit.post(lantern, frame, { 0, 1.5, 0 }, 1.8, 0.7, "a8a8a2", stone)
	kit.block(lantern, frame, { 0, 2.6, 0 }, { 1.5, 0.4, 1.5 }, "9a9a95", stone)
	local lamp = kit.block(
		lantern,
		frame,
		{ 0, 3.3, 0 },
		{ 1, 1, 1 },
		"ffdf9e",
		{ Material = "Neon" }
	)
	kit.light(lamp, "ffd27a", 10, 0.7)
	for _, corner in { { -0.55, -0.55 }, { 0.55, -0.55 }, { -0.55, 0.55 }, { 0.55, 0.55 } } do
		kit.block(lantern, frame, { corner[1], 3.3, corner[2] }, { 0.2, 1, 0.2 }, "9a9a95", stone)
	end
	kit.block(lantern, frame, { 0, 4, 0 }, { 2.1, 0.4, 2.1 }, "8d8d88", stone)
	kit.blob(lantern, frame, { 0, 4.45, 0 }, { 0.6, 0.6, 0.6 }, "8d8d88", stone)
end

-- A round paper lantern hanging with its center at the frame.
function Module.paperLantern(parent: any, frame: any, hex: string, lit: boolean)
	local lantern = kit.group(parent, "PaperLantern")
	local paper = kit.blob(lantern, frame, { 0, 0, 0 }, { 1.5, 1.8, 1.5 }, hex, {
		-- Neon blooms hard, so only the light it casts glows.
		Material = if lit then "SmoothPlastic" else "Fabric",
		Shadow = false,
	})
	if lit then
		kit.light(paper, "ffcf8f", 14, 0.8)
	end
	for _, height in { 0.9, -0.9 } do
		kit.post(lantern, frame, { 0, height, 0 }, 0.22, 0.9, "3b2b2b")
	end
	for _, height in { 0.45, 0, -0.45 } do
		kit.post(lantern, frame, { 0, height, 0 }, 0.06, 1.52, "7a4a3a")
	end
	kit.post(lantern, frame, { 0, -1.3, 0 }, 0.6, 0.12, "e8b23a")
end

function Module.bench(parent: any, frame: any)
	local bench = kit.group(parent, "Bench")
	for index = -1, 1 do
		kit.block(bench, frame, { 0, 1.5, index * 0.55 }, { 5, 0.3, 0.45 }, "b57f4f", {
			Material = "WoodPlanks",
		})
		if index > -1 then
			kit.block(bench, frame, { 0, 2 + index * 0.65, 1 }, { 5, 0.45, 0.25 }, "b57f4f", {
				Material = "WoodPlanks",
			})
		end
	end
	-- One solid block to sit on and bump into, so the slats stay decoration.
	kit.block(bench, frame, { 0, 0.9, 0 }, { 5, 1.4, 1.6 }, "000000", {
		Collide = true,
		Transparency = 1,
		Shadow = false,
	})
	for _, side in { -2.1, 2.1 } do
		kit.block(
			bench,
			frame,
			{ side, 0.75, 0 },
			{ 0.35, 1.5, 1.6 },
			"4a4350",
			{ Material = "Metal" }
		)
	end
end

function Module.streetLamp(parent: any, frame: any)
	local lamp = kit.group(parent, "StreetLamp")
	kit.post(lamp, frame, { 0, 0.4, 0 }, 0.8, 1.2, "3f3a4a", { Collide = true })
	kit.post(lamp, frame, { 0, 5, 0 }, 9, 0.45, "4a4358", { Collide = true })
	kit.block(lamp, frame, { 0.8, 9.4, 0 }, { 1.8, 0.2, 0.2 }, "4a4358")
	local glow = kit.blob(lamp, frame, { 1.6, 8.5, 0 }, { 1.3, 1.5, 1.3 }, "ffe6b0", {
		Material = "Neon",
	})
	kit.light(glow, "ffd9a0", 18, 0.6)
	kit.post(lamp, frame, { 1.6, 9.35, 0 }, 0.3, 1.5, "3f3a4a")
end

function Module.fence(parent: any, frame: any, length: number, hex: string)
	local fence = kit.group(parent, "Fence")
	for _, height in { 0.9, 1.7 } do
		kit.block(fence, frame, { 0, height, 0 }, { length, 0.22, 0.2 }, hex, { Material = "Wood" })
	end
	local posts = math.max(1, math.floor(length / 2))
	for index = 0, posts do
		local x = -length / 2 + index * length / posts
		kit.post(fence, frame, { x, 1.1, 0 }, 2.2, 0.36, hex, { Material = "Wood" })
	end
end

return Module

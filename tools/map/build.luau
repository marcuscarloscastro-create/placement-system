--!strict

--[[
	Generates the world's decoration: `lune run tools/map/build`.

	Writes places/main/src/Workspace/CafeDecor.rbxm and Scenery.rbxm from
	scratch, and restyles the cafe parts in Map.rbxm. Edit the builders, not the
	generated files: the next run overwrites them.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local cafe = require("./cafe")
local kit = require("./kit")
local landscape = require("./landscape")
local park = require("./park")
local restyle = require("./restyle")
local slots = require("./slots")
local town = require("./town")
local water = require("./water")

local WORKSPACE = "places/main/src/Workspace"

local function countParts(root: any): number
	local count = 0
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

local function save(root: any)
	fs.writeFile(`{WORKSPACE}/{root.Name}.rbxm`, roblox.serializeModel({ root }))
	print(`{root.Name}: {countParts(root)} parts`)
end

local map = roblox.deserializeModel(fs.readFile(`{WORKSPACE}/Map.rbxm`))[1]
local cafeDecor = kit.group(nil, "CafeDecor", "Folder")
for number = 1, 8 do
	local plot = (map :: any).Plots:FindFirstChild(`Plot{number}`)
	-- Before restyle, which colors and sizes the tables and stools slots adds.
	slots.apply(plot)
	restyle.apply(plot)
	local lawn = plot.Lawn.CFrame
	-- The lawn's center and facing, at ground height.
	local frame = lawn * kit.cframe(0, -lawn.Position.Y, 0)
	cafe.build(kit.group(cafeDecor, `Cafe{number}`, "Model"), frame)
end

local scenery = kit.group(nil, "Scenery", "Folder")
town.build(scenery)
park.build(scenery)
water.build(scenery)
landscape.build(scenery)

save(map)
save(cafeDecor)
save(scenery)

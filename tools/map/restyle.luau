--!strict

--[[
	Recolors and reshapes the cafe parts already in Map.rbxm to match the
	Japanese cafe. It sets absolute values, so running it again changes nothing.
]]

local kit = require("./kit")

local WALL_PARTS = {
	WallFrontLeft = true,
	WallFrontRight = true,
	WallBackLeft = true,
	WallBackRight = true,
	WallLeft = true,
	WallRight = true,
	DoorLintel = true,
}
local CUSHION_COLORS = { "34406e", "c8473a", "6f8f4f", "d99a3d" }

local Module = {}

function Module.apply(plot: any)
	local decor = plot:FindFirstChild("Decor")
	local origin = plot:FindFirstChild("Lawn").CFrame
	local stools = 0
	for _, part in decor:GetChildren() do
		local name = part.Name
		if WALL_PARTS[name] then
			part.Color = kit.color("f4ead3")
		elseif name == "Floor" then
			part.Color = kit.color("b98a5e")
		elseif name == "Awning" then
			-- The tiled eaves replace the striped awning.
			part.Transparency = 1
			part.CanCollide = false
			part.CastShadow = false
		elseif name == "CounterTop" then
			part.Color = kit.color("8a5a3c")
			part.Material = kit.material("Wood")
		elseif name == "TableTop" or name == "TableLeg" then
			local isTop = name == "TableTop"
			local position = part.CFrame.Position
			-- Low tables, to suit floor cushions.
			part.Color = kit.color(if isTop then "a9744c" else "6e4630")
			part.Material = kit.material("Wood")
			part.Size = if isTop then kit.vector(0.35, 4.8, 4.8) else kit.vector(1.2, 1.6, 1.2)
			local height = if isTop then 2.02 else 1.2
			part.CFrame = kit.cframe(position.X, height, position.Z) * part.CFrame.Rotation
		elseif name == "Stool" then
			local position = part.CFrame.Position
			-- One color per table, counted in pairs.
			local color = CUSHION_COLORS[(stools // 2) % #CUSHION_COLORS + 1]
			stools += 1
			part.Color = kit.color(color)
			part.Material = kit.material("Fabric")
			part.Size = kit.vector(0.6, 2.8, 2.8)
			part.CFrame = kit.cframe(position.X, 0.75, position.Z) * part.CFrame.Rotation
			part.CanCollide = false
		end
	end
	local sign = plot:FindFirstChild("Sign")
	sign.Color = kit.color("6e4630")
	sign.Material = kit.material("Wood")
	-- Above the eaves.
	local front = (origin * kit.cframe(0, 0, -28.6)).Position
	sign.CFrame = kit.cframe(sign.CFrame.Position.X, 14, front.Z) * sign.CFrame.Rotation
end

return Module

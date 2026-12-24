--!strict

const EggCatalog = require("./EggCatalog")
const EggTypes = require("./EggTypes")

local Module = {}

const tintedModels: { [string]: Model? } = {}

--[[
	The model an egg of this tier is drawn with: the model of its look, with the
	shell recolored when the egg has a tint. The model is shared, so clone it
	before parenting or changing it.
]]
function Module.get(tier: EggTypes.EggTier): Model?
	const info = EggCatalog.getEgg(tier)
	const base = EggTypes.Eggs:FindFirstChild(EggCatalog.getLook(tier)) :: Model?
	const tint = info.Tint
	if not base or not tint then
		return base
	end

	local model = tintedModels[tier]
	if not model then
		const copy = base:Clone()
		for _, part in copy:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end
			if part.Name == "Shell" then
				part.Color = tint
			elseif part.Name == "Band" then
				part.Color = Color3.new(1, 1, 1)
			end
		end
		tintedModels[tier] = copy
		model = copy
	end
	return model
end

return Module

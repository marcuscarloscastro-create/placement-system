--!strict

const KittenTypes = require("./KittenTypes")
const KittenVariants = require("./KittenVariants")

-- Recolored copies, built on first use and shared by every caller.
const variantModels: { [string]: Model? } = {}

local Module = {}

--[[
	The model to clone for a breed: its own model, or its base breed's model
	recolored for a variant. Callers clone the result and never change it.
	Nil for a breed with no model.
]]
function Module.get(breedId: string): Model?
	const own = KittenTypes.Models:FindFirstChild(breedId)
	if own and own:IsA("Model") then
		return own
	end

	const cached = variantModels[breedId]
	if cached then
		return cached
	end

	const variant = KittenVariants.Variants[breedId]
	const base = if variant then KittenTypes.Models:FindFirstChild(variant.BaseId) else nil
	if not variant or not base or not base:IsA("Model") then
		return nil
	end

	const model = base:Clone()
	model.Name = breedId
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("MeshPart") then
			const textureId = variant.Textures[descendant.Name]
			if textureId then
				descendant.TextureID = `rbxassetid://{textureId}`
			end
		end
	end
	variantModels[breedId] = model
	return model
end

return Module

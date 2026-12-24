--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Theme = require("../Theme")

const create = Vide.create

--[[
	A dark outline around the text of the object it sits in, so white text reads
	on the light pink, green and gray fills it is drawn over.
]]
return function(): UIStroke
	return create("UIStroke")({
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		Color = Theme.Ink,
		Transparency = 0.1,
		Thickness = 2,
	})
end

--!strict

const REVISION_ATTRIBUTE = "Revision"

local Module = {}

--[[
	Rises each time the server swaps loaded models into their templates. Code
	that keeps clones of those templates rebuilds them when it changes.
]]
function Module.getRevision(): number
	const revision = script:GetAttribute(REVISION_ATTRIBUTE)
	return if typeof(revision) == "number" then revision else 0
end

-- Kept on this module's instance because it replicates to every client.
function Module._raiseRevision()
	script:SetAttribute(REVISION_ATTRIBUTE, Module.getRevision() + 1)
end

return Module

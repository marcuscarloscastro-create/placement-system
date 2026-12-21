--!strict

const InsertService = game:GetService("InsertService")
const RunService = game:GetService("RunService")

const ModelAssetSharedService = require("./ModelAssetSharedService")

const LOAD_ATTEMPTS = 3
const RETRY_SECONDS = 2

type Targets = { [string]: Model }

type Registration = {
	AssetId: number,
	Targets: Targets,
}

local Module = setmetatable({}, { __index = ModelAssetSharedService })

const pending: { Registration } = {}
local hasStarted = false

--[[
	Moves the source's parts into the target instead of replacing the target,
	so modules and clones that already hold the template keep working.
]]
local function swapInto(target: Model, source: Model)
	const primaryName = (source.PrimaryPart :: BasePart).Name
	source:PivotTo(target:GetPivot())
	target:ClearAllChildren()
	for _, child in source:GetChildren() do
		child.Parent = target
	end
	target.PrimaryPart = target:FindFirstChild(primaryName) :: BasePart
end

local function loadAsync(assetId: number): Model?
	for attempt = 1, LOAD_ATTEMPTS do
		-- LoadAsset errors on network failures, and on assets that the
		-- experience's owner doesn't own.
		const ok, result = pcall(function()
			return InsertService:LoadAsset(assetId)
		end)
		if ok then
			return result
		end
		if attempt == LOAD_ATTEMPTS then
			warn(`Couldn't load model asset {assetId}, keeping placeholders: {result}`)
		else
			task.wait(RETRY_SECONDS * attempt)
		end
	end
	return nil
end

local function applyAsync(registration: Registration)
	const container = loadAsync(registration.AssetId)
	const root = container and container:FindFirstChildWhichIsA("Model")
	if not container or not root then
		return
	end
	for _, source in root:GetChildren() do
		const target = registration.Targets[source.Name]
		if not target then
			continue
		end
		if source:IsA("Model") and source.PrimaryPart then
			swapInto(target, source)
		else
			warn(`Model asset {registration.AssetId} has no PrimaryPart in {source.Name}`)
		end
	end
	container:Destroy()
	ModelAssetSharedService._raiseRevision()
end

--[[
	Loads a model asset once the game runs and swaps each model inside it into
	the target template with the same name. Models without a target are
	ignored, and targets the asset lacks, or every target of a load that
	fails, keep their placeholders. An asset id of 0 is skipped.
]]
function Module:Register(assetId: number, targets: Targets)
	if assetId == 0 then
		return
	end
	const registration = {
		AssetId = assetId,
		Targets = targets,
	}
	if hasStarted then
		task.spawn(applyAsync, registration)
	else
		table.insert(pending, registration)
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	hasStarted = true
	for _, registration in pending do
		task.spawn(applyAsync, registration)
	end
	table.clear(pending)
end

return Module

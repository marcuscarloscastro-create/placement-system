--!strict

const RunService = game:GetService("RunService")

-- Seconds between looks at which decor set should be up.
const CHECK_SECONDS = 2

local Module = {}

const builders: { [string]: () -> Instance } = {}
local activeSetProvider: (serverTime: number) -> string? = function(_serverTime)
	return nil
end
local currentSetId: string? = nil
local current: Instance? = nil

--[[
	Adds a decor set. Its builder makes everything the set puts in the world
	under one instance, which is destroyed when the set goes away.
]]
function Module:RegisterSet(setId: string, builder: () -> Instance)
	builders[setId] = builder
end

-- Sets which decor set is up at a server time, or nil for none.
function Module:SetActiveSetProvider(provider: (serverTime: number) -> string?)
	activeSetProvider = provider
end

local function refresh()
	const wanted = activeSetProvider(workspace:GetServerTimeNow())
	if wanted == currentSetId then
		return
	end
	if current then
		current:Destroy()
		current = nil
	end
	currentSetId = wanted
	const builder = if wanted then builders[wanted] else nil
	if builder then
		const decor = builder()
		decor.Parent = workspace
		current = decor
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			refresh()
			task.wait(CHECK_SECONDS)
		end
	end)
end

return Module

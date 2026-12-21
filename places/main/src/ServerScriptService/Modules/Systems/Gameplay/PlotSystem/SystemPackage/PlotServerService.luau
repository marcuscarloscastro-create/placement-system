--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const PlotSharedService = require("./PlotSharedService")
const ReplicationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationServerService"
)

type Callback = (player: Player, plotNumber: number) -> ()

local Module = setmetatable({}, PlotSharedService)

const claimedCallbacks: { Callback } = {}
const releasedCallbacks: { Callback } = {}

-- Runs for each plot a player claims, including plots claimed before it was
-- registered.
function Module:OnPlotClaimed(callback: Callback)
	table.insert(claimedCallbacks, callback)
	for key, owner in Module.getOwners() do
		const player = owner and Players:GetPlayerByUserId(owner.UserId)
		if player then
			task.spawn(callback, player, tonumber(key) :: number)
		end
	end
end

function Module:OnPlotReleased(callback: Callback)
	table.insert(releasedCallbacks, callback)
end

local function moveToPlot(player: Player, character: Model)
	const plotNumber = Module:GetPlotNumberOf(player.UserId)
	const plot = plotNumber and Module:GetPlotModel(plotNumber)
	const spawn = plot and plot:FindFirstChild("Spawn")
	if spawn and spawn:IsA("BasePart") then
		character:PivotTo(spawn.CFrame + Vector3.new(0, 4, 0))
	end
end

--[[
	Gives the player the lowest-numbered free plot and returns its number, or
	nil when every plot is taken.
]]
function Module:ClaimPlot(player: Player): number?
	const existing = Module:GetPlotNumberOf(player.UserId)
	if existing then
		return existing
	end
	const owners = Module.getOwners()
	const plotNumbers = {}
	for plotNumber in Module:GetPlotModels() do
		table.insert(plotNumbers, plotNumber)
	end
	-- Lowest first, so the plots nearest the shop fill first.
	table.sort(plotNumbers)
	for _, plotNumber in plotNumbers do
		if not owners[tostring(plotNumber)] then
			Module._setOwners(function(current)
				const nextOwners = table.clone(current)
				nextOwners[tostring(plotNumber)] = {
					UserId = player.UserId,
					Name = player.DisplayName,
				}
				return nextOwners
			end)
			for _, callback in claimedCallbacks do
				task.spawn(callback, player, plotNumber)
			end
			return plotNumber
		end
	end
	return nil
end

function Module:ReleasePlot(player: Player)
	const plotNumber = Module:GetPlotNumberOf(player.UserId)
	if not plotNumber then
		return
	end
	Module._setOwners(function(current)
		const nextOwners = table.clone(current)
		nextOwners[tostring(plotNumber)] = nil
		return nextOwners
	end)
	for _, callback in releasedCallbacks do
		task.spawn(callback, player, plotNumber)
	end
end

local function onPlayerAdded(player: Player)
	Module:ClaimPlot(player)
	player.CharacterAdded:Connect(function(character)
		-- The default spawn places the character after CharacterAdded fires.
		task.defer(moveToPlot, player, character)
	end)
	if player.Character then
		moveToPlot(player, player.Character)
	end
end

function Module:Init()
	ReplicationServerService:ShareWithEveryone({ Plots = Module.getOwners })
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		Module:ReleasePlot(player)
	end)
end

return Module

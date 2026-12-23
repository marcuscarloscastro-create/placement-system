--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CafeRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeRules")
const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const DailyRewardRules = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardRules"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlotSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotSharedService"
)
const ReplicationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationServerService"
)
const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)
const VisitNetwork = require("./VisitNetwork")
const VisitRules = require("./VisitRules")
const VisitSharedService = require("./VisitSharedService")
const VisitTypes = require("./VisitTypes")

const REFRESH_SECONDS = 1
const VISIT_COOLDOWN_SECONDS = 3
const PET_COOLDOWN_SECONDS = 1
-- Studs above the plot's spawn a visitor lands, as when a player joins.
const ARRIVE_LIFT = 4

type BoardRow = VisitTypes.BoardRow

--[[
	What the service does to the world and the players, so a spec can stand in
	for it.
]]
export type Environment = {
	-- Puts the player's character on the plot's spawn; false if it can't.
	MoveToPlot: (player: Player, plotNumber: number) -> boolean,
	SetSign: (plotNumber: number, text: string) -> (),
	-- Tells every client that a kitten was petted.
	Petted: (ownerUserId: number, kittenId: string) -> (),
	-- Shows a player a line of text, if they are in the server.
	Notify: (userId: number, text: string) -> (),
}

local Module = setmetatable({}, VisitSharedService)

const lastVisitAt: { [number]: number? } = {}
const lastPetAt: { [number]: number? } = {}
-- The text each sign shows now, so it is only written when it changes.
local signTexts: { [number]: string? } = {}
local boardSignature = ""

local function moveToPlot(player: Player, plotNumber: number): boolean
	const character = player.Character
	const plot = PlotSharedService:GetPlotModel(plotNumber)
	const spawn = plot and plot:FindFirstChild("Spawn")
	if not character or not spawn or not spawn:IsA("BasePart") then
		return false
	end
	character:PivotTo(spawn.CFrame + Vector3.new(0, ARRIVE_LIFT, 0))
	return true
end

local function setSign(plotNumber: number, text: string)
	const plot = PlotSharedService:GetPlotModel(plotNumber)
	const sign = plot and plot:FindFirstChild("Sign")
	const title = sign and sign:FindFirstChild("Title", true)
	if title and title:IsA("TextLabel") then
		title.Text = text
	end
end

local environment: Environment = {
	MoveToPlot = moveToPlot,
	SetSign = setSign,
	Petted = function(ownerUserId, kittenId)
		VisitNetwork.Petted:FireAllClients(ownerUserId, kittenId)
	end,
	Notify = function(userId, text)
		const player = Players:GetPlayerByUserId(userId)
		if player then
			VisitNetwork.Notice:FireClient(player, text)
		end
	end,
}

-- For specs: replaces what the service does to the world, and forgets what
-- it last wrote there.
function Module:SetEnvironment(replacement: Environment)
	environment = replacement
	signTexts = {}
	boardSignature = ""
end

--[[
	Teleports the player to the cafe plot of the player with this UserId.
	Returns false, changing nothing, when that player has no plot or the
	player visited a moment ago. `clock` is a reading of os.clock().
]]
function Module:VisitAt(player: Player, ownerUserId: unknown, clock: number): boolean
	if typeof(ownerUserId) ~= "number" then
		return false
	end
	const plotNumber = PlotSharedService:GetPlotNumberOf(ownerUserId)
	if not plotNumber then
		return false
	end
	const last = lastVisitAt[player.UserId]
	if last and clock - last < VISIT_COOLDOWN_SECONDS then
		return false
	end
	if not environment.MoveToPlot(player, plotNumber) then
		return false
	end
	lastVisitAt[player.UserId] = clock
	return true
end

--[[
	Leaves one Heart on the owner's cafe, at the time given in Unix seconds. A
	visitor leaves one Heart per cafe per UTC day, and none on their own.
]]
function Module:GiveHeartAt(
	player: Player,
	ownerUserId: unknown,
	unixNow: number
): VisitTypes.HeartResult
	if typeof(ownerUserId) ~= "number" or not PlotSharedService:GetPlotNumberOf(ownerUserId) then
		return "Unavailable"
	elseif ownerUserId == player.UserId then
		return "OwnCafe"
	end
	const visitor = DataSharedService:GetData(player.UserId)
	const owner = DataSharedService:GetData(ownerUserId)
	if not visitor or not owner then
		return "Unavailable"
	end
	const day = DailyRewardRules.getDay(unixNow)
	if not VisitRules.canGiveHeart(visitor.HeartsGiven, ownerUserId, day) then
		return "AlreadyGave"
	end

	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.HeartsGiven = VisitRules.recordHeart(current.HeartsGiven, ownerUserId, day)
		return nextData
	end)
	DataSharedService:UpdateData(ownerUserId, function(current)
		const nextData = table.clone(current)
		nextData.Hearts = current.Hearts + 1
		return nextData
	end)
	environment.Notify(ownerUserId, `{player.DisplayName} left a Heart on your cafe!`)
	Module:Refresh()
	return "Given"
end

--[[
	Tells everyone a visitor petted a working kitten in the owner's cafe.
	Returns false when it isn't a visitor's pet of a working kitten, or the
	visitor petted a moment ago.
]]
function Module:PetKittenAt(
	player: Player,
	ownerUserId: unknown,
	kittenId: unknown,
	clock: number
): boolean
	if
		typeof(ownerUserId) ~= "number"
		or typeof(kittenId) ~= "string"
		or ownerUserId == player.UserId
		or not PlotSharedService:GetPlotNumberOf(ownerUserId)
	then
		return false
	end
	const owner = DataSharedService:GetData(ownerUserId)
	const kitten = owner and owner.Kittens[kittenId]
	if not kitten or kitten.Job ~= "Working" then
		return false
	end
	const last = lastPetAt[player.UserId]
	if last and clock - last < PET_COOLDOWN_SECONDS then
		return false
	end
	lastPetAt[player.UserId] = clock
	environment.Petted(ownerUserId, kittenId)
	return true
end

local function roundToTenth(value: number): number
	return math.floor(value * 10 + 0.5) / 10
end

--[[
	Rebuilds the Visit board and the plot signs from the cafes open now,
	writing only what changed.
]]
function Module:Refresh()
	const rows: { [string]: BoardRow? } = {}
	const signs: { [number]: string } = {}
	const signature = {}
	for key, owner in PlotSharedService.getOwners() do
		const plotNumber = tonumber(key)
		const data = owner and DataSharedService:GetData(owner.UserId)
		if not owner or not plotNumber or not data then
			continue
		end
		const income = CafeRules.getIncomePerSecond(
			CafeServerService.getWorkingCuteness(data),
			UpgradeCatalog.getIncomeMultiplier(data.DecorLevel, data.MenuLevel)
		)
		const row: BoardRow = {
			UserId = owner.UserId,
			Name = owner.Name,
			PlotNumber = plotNumber,
			Level = VisitRules.getCafeLevel(data),
			Hearts = data.Hearts,
			IncomePerSecond = roundToTenth(income),
		}
		rows[tostring(owner.UserId)] = row
		signs[plotNumber] = VisitRules.getSignText(row.Name, row.Level, row.IncomePerSecond)
		table.insert(
			signature,
			`{row.UserId}:{row.Name}:{plotNumber}:{row.Level}:{row.Hearts}:{row.IncomePerSecond}`
		)
	end

	table.sort(signature)
	const joined = table.concat(signature, ",")
	if joined ~= boardSignature then
		boardSignature = joined
		Module._setBoard(rows)
	end

	const openText = VisitRules.getSignText(nil, 1, 0)
	for plotNumber in PlotSharedService:GetPlotModels() do
		const text = signs[plotNumber] or openText
		if signTexts[plotNumber] ~= text then
			signTexts[plotNumber] = text
			environment.SetSign(plotNumber, text)
		end
	end
end

function Module:Init()
	VisitNetwork.VisitPlayer.OnServerInvoke = function(player, ownerUserId)
		return Module:VisitAt(player, ownerUserId, os.clock())
	end
	VisitNetwork.GiveHeart.OnServerInvoke = function(player, ownerUserId)
		return Module:GiveHeartAt(player, ownerUserId, os.time())
	end
	VisitNetwork.PetKitten.OnServerInvoke = function(player, ownerUserId, kittenId)
		return Module:PetKittenAt(player, ownerUserId, kittenId, os.clock())
	end
	ReplicationServerService:ShareWithEveryone({ VisitBoard = Module.getBoard })
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	Players.PlayerRemoving:Connect(function(player)
		lastVisitAt[player.UserId] = nil
		lastPetAt[player.UserId] = nil
	end)
	task.spawn(function()
		while true do
			Module:Refresh()
			task.wait(REFRESH_SECONDS)
		end
	end)
end

return Module

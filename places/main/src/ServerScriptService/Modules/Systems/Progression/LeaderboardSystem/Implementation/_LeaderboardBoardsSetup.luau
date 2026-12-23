--!strict

const RunService = game:GetService("RunService")

const LeaderboardRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/LeaderboardSystem/SystemPackage/LeaderboardRules"
)
const LeaderboardServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/LeaderboardSystem/SystemPackage/LeaderboardServerService"
)
const VisitRules =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitRules")
const VisitSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitSharedService"
)
const VisitTypes =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitTypes")

-- Just inside the park's entrance, either side of the path, facing the
-- avenue. Keep in sync with the park in tools/map/park.luau.
const HEARTS_BOARD_POSITION = Vector3.new(236, 0, 28)
const INCOME_BOARD_POSITION = Vector3.new(284, 0, 28)

local Module = {}

local function getEntries(
	sortBy: VisitTypes.SortBy,
	getValue: (VisitTypes.BoardRow) -> string
): { LeaderboardRules.Entry }
	const rows = {}
	for _, row in VisitSharedService.getBoard() do
		if row then
			table.insert(rows, row)
		end
	end
	const entries = {}
	for _, row in VisitRules.sortRows(rows, sortBy) do
		table.insert(entries, { Name = row.Name, Value = getValue(row) })
	end
	return entries
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const folder = Instance.new("Folder")
	folder.Name = "Leaderboards"
	folder.Parent = workspace

	LeaderboardServerService:AddBoard({
		Title = "Most Hearts",
		Position = HEARTS_BOARD_POSITION,
		GetEntries = function()
			return getEntries("Hearts", function(row)
				return `{row.Hearts} {if row.Hearts == 1 then "Heart" else "Hearts"}`
			end)
		end,
	}, folder)
	LeaderboardServerService:AddBoard({
		Title = "Top Income",
		Position = INCOME_BOARD_POSITION,
		GetEntries = function()
			return getEntries("Income", function(row)
				return `{row.IncomePerSecond} coins/s`
			end)
		end,
	}, folder)
end

return Module

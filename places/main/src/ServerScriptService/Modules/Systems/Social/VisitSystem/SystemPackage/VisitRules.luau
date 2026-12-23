--!strict

const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)
const VisitTypes = require("./VisitTypes")

type BoardRow = VisitTypes.BoardRow
type SortBy = VisitTypes.SortBy

local Module = {}

--[[
	The cafe's level: 1 for a new cafe, plus one for every upgrade level
	bought, so any purchase raises the number on the sign.
]]
function Module.getCafeLevel(data: PlayerData.PlayerData): number
	local level = 1
	for _, id in UpgradeCatalog.Order do
		const info = UpgradeCatalog.getUpgrade(id)
		if info then
			level += info.GetLevel(data) - info.StartLevel
		end
	end
	return level
end

-- Whether a visitor may leave a Heart on this owner's cafe on this UTC day.
function Module.canGiveHeart(given: { [string]: number }, ownerUserId: number, day: number): boolean
	const lastDay = given[tostring(ownerUserId)]
	return lastDay == nil or lastDay < day
end

--[[
	The visitor's record after leaving a Heart today. Older days are dropped,
	since only today's entries ever matter, so the record stays small.
]]
function Module.recordHeart(
	given: { [string]: number },
	ownerUserId: number,
	day: number
): { [string]: number }
	const record = {}
	for key, lastDay in given do
		if lastDay >= day then
			record[key] = lastDay
		end
	end
	record[tostring(ownerUserId)] = day
	return record
end

--[[
	The rows, best first by Hearts or by income a second, as a new list. Ties
	go to the name, then the UserId, so the order never shuffles.
]]
function Module.sortRows(rows: { BoardRow }, sortBy: SortBy): { BoardRow }
	const sorted = table.clone(rows)
	table.sort(sorted, function(a, b)
		const first = if sortBy == "Hearts" then a.Hearts else a.IncomePerSecond
		const second = if sortBy == "Hearts" then b.Hearts else b.IncomePerSecond
		if first ~= second then
			return first > second
		elseif a.Name ~= b.Name then
			return a.Name < b.Name
		end
		return a.UserId < b.UserId
	end)
	return sorted
end

-- One decimal, dropped when it is zero: 48 or 6.3.
local function formatIncome(income: number): string
	const text = string.format("%.1f", income):gsub("%.0$", "")
	return text
end

-- What a plot's sign says; nil for ownerName means nobody has the plot.
function Module.getSignText(ownerName: string?, level: number, incomePerSecond: number): string
	if not ownerName then
		return "Kitten Cafe\nOpen plot"
	end
	return `{ownerName}'s Cafe\nLevel {level}  -  {formatIncome(incomePerSecond)} coins/s`
end

return Module

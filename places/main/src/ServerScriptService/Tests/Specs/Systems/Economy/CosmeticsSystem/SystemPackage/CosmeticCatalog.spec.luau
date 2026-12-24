--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const EventCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventCatalog"
)

describe("CosmeticCatalog", function()
	it("gives every item a unique id, a slot of its kind, and a way to get it", function()
		local problems = {}
		local seen: { [string]: boolean } = {}
		for _, item in CosmeticCatalog.Items do
			if seen[item.Id] then
				table.insert(problems, `{item.Id} is listed twice`)
			end
			seen[item.Id] = true
			if not CosmeticCatalog.isSlotOf(item.Kind, item.Slot) then
				table.insert(problems, `{item.Id} has slot {item.Slot}, which {item.Kind} has no`)
			end
			if not item.CoinPrice and not item.Robux and not item.RewardOfEvent then
				table.insert(problems, `{item.Id} can't be bought`)
			end
		end

		expect(problems).toEqual({})
	end)

	it("sells every event item for coins during an event that exists", function()
		local problems = {}
		for _, item in CosmeticCatalog.Items do
			if not item.EventId then
				continue
			end
			if not EventCatalog.getEvent(item.EventId) then
				table.insert(problems, `{item.Id} belongs to the missing event {item.EventId}`)
			end
			if not item.CoinPrice or item.Robux then
				table.insert(problems, `{item.Id} is not sold for coins only`)
			end
		end

		expect(problems).toEqual({})
	end)

	it("offers something to wear in every slot", function()
		local function hasItem(kind: CosmeticCatalog.Kind, slot: string): boolean
			for _, item in CosmeticCatalog.getItemsOfKind(kind) do
				if item.Slot == slot then
					return true
				end
			end
			return false
		end

		local empty = {}
		for _, slot in CosmeticCatalog.KittenSlots do
			if not hasItem("Kitten", slot) then
				table.insert(empty, slot)
			end
		end
		for _, slot in CosmeticCatalog.CafeSlots do
			if not hasItem("Cafe", slot) then
				table.insert(empty, slot)
			end
		end

		expect(empty).toEqual({})
	end)
end)

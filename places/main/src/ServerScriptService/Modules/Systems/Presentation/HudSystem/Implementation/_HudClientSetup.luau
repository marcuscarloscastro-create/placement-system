--!strict

const CollectionService = game:GetService("CollectionService")
const ContextActionService = game:GetService("ContextActionService")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const VideCharm = require("@game/ReplicatedStorage/Packages/VideCharm")

const BackpackPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/BackpackPanel")
const Accessibility = require("@game/ServerScriptService/Modules/Interface/Accessibility")
const BackpackSections = require("@game/ServerScriptService/Modules/Interface/BackpackSections")
const Button = require("@game/ServerScriptService/Modules/Interface/Components/Button")
const CoinCounter = require("@game/ServerScriptService/Modules/Interface/Components/CoinCounter")
const DailyRewardPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/DailyRewardPanel")
const EggShopPanel = require("@game/ServerScriptService/Modules/Interface/Components/EggShopPanel")
const EventGoalStrip =
	require("@game/ServerScriptService/Modules/Interface/Components/EventGoalStrip")
const Focus = require("@game/ServerScriptService/Modules/Interface/Focus")
const Format = require("@game/ServerScriptService/Modules/Interface/Format")
const HatchReveal = require("@game/ServerScriptService/Modules/Interface/Components/HatchReveal")
const Hotbar = require("@game/ServerScriptService/Modules/Interface/Components/Hotbar")
const ItemActionBar =
	require("@game/ServerScriptService/Modules/Interface/Components/ItemActionBar")
const ItemTile = require("@game/ServerScriptService/Modules/Interface/Components/ItemTile")
const OfflinePayPopup =
	require("@game/ServerScriptService/Modules/Interface/Components/OfflinePayPopup")
const RenamePanel = require("@game/ServerScriptService/Modules/Interface/Components/RenamePanel")
const Screen = require("@game/ServerScriptService/Modules/Interface/Screen")
const Theme = require("@game/ServerScriptService/Modules/Interface/Theme")
const TradePanel = require("@game/ServerScriptService/Modules/Interface/Components/TradePanel")
const TutorialBanner =
	require("@game/ServerScriptService/Modules/Interface/Components/TutorialBanner")
const UpgradesPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/UpgradesPanel")
const VisitPanel = require("@game/ServerScriptService/Modules/Interface/Components/VisitPanel")
const WardrobePanel =
	require("@game/ServerScriptService/Modules/Interface/Components/WardrobePanel")

const CafeClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeClientService"
)
const CafeNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeNetwork"
)
const CafeRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeRules")
const CompanionNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CompanionSystem/SystemPackage/CompanionNetwork"
)
const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const CosmeticsNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticsNetwork"
)
const CurrencyNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyNetwork"
)
const DailyRewardCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardCatalog"
)
const DailyRewardNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardNetwork"
)
const DailyRewardRules = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardRules"
)
const DataClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataClientService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggModels =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggModels")
const EggNetwork =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggNetwork")
const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const EventCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventCatalog"
)
const EventGoalCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalCatalog"
)
const EventNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventNetwork"
)
const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)
const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)
const HotbarRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HotbarRules"
)
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudClientService"
)
const HudNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudNetwork"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenMerge = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenMerge"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const KittenNameRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenNameRules"
)
const KittenNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenNetwork"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const MonetizationCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationCatalog"
)
const MonetizationNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationNetwork"
)
const MusicNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/MusicSystem/SystemPackage/MusicNetwork"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const PlotClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotClientService"
)
const SkyRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/SkySystem/SystemPackage/SkyRules"
)
const TradeClientService = require(
	"@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeClientService"
)
const TradeRules =
	require("@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeRules")
const TradeTypes =
	require("@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeTypes")
const TutorialClientService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialClientService"
)
const TutorialRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialRules"
)
const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)
const UpgradeNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeNetwork"
)
const VisitClientService = require(
	"@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitClientService"
)
const VisitRules =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitRules")
const VisitTypes =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitTypes")

const cleanup = Vide.cleanup
const create = Vide.create
const derive = Vide.derive
const effect = Vide.effect
const indexes = Vide.indexes
const mount = Vide.mount
const show = Vide.show
const source = Vide.source
const switch = Vide.switch
const untrack = Vide.untrack

const SHOP_TAG = "EggShop"
const RAIL_BUTTON_WIDTH = 110
const RAIL_GAP = 10
-- A desktop rail is centered, which on a screen shorter than this many UI
-- units (a TV) would put its top edge into the weather chip, whose two lines
-- end near 114. There it starts just below the chip instead.
const RAIL_CENTERED_MIN_HEIGHT = 760
const RAIL_TOP_UNDER_CHIP = 124
const SHORT_PHONE_HEIGHT = 380
const SHORT_RAIL_BUTTON_HEIGHT = 36
const SHORT_RAIL_GAP = 6
-- Room kept at each side of the hotbar for the touch controls.
const HOTBAR_THUMB_ROOM = 140
-- How long after the first Merge press the second one still confirms.
const MERGE_CONFIRM_SECONDS = 8
-- A touch screen narrower than this is a small phone.
const SMALL_PHONE_WIDTH = 860
-- Where the item bar starts on a small phone: past the thumbstick.
const COMPACT_BAR_LEFT = 120
-- The tutorial banner on a small phone: right of the Music button, clear of the rail.
const TUTORIAL_COMPACT_LEFT = 156
const TUTORIAL_COMPACT_WIDTH = 304
const WHEEL_ACTION = "HotbarScroll"
const SLOT_KEYS = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
}

type PlayerData = PlayerData.PlayerData
type EggTier = EggTypes.EggTier
type Rarity = KittenTypes.Rarity
type TileItem = ItemTile.TileItem
type OfflinePay = { Coins: number, SecondsAway: number }
-- The picked item: exactly one of the two is set.
type Selected = { Egg: EggTypes.Egg?, Kitten: KittenTypes.Kitten? }

local Module = {}

const getReveal, setReveal = Charm.signal(nil :: HatchReveal.Reveal?)
const getOfflinePay, setOfflinePay = Charm.signal(nil :: OfflinePay?)
-- The kitten the open reveal is for, selected once the player closes it.
local revealedKittenId: string? = nil

local function rarityRank(rarity: Rarity): number
	return table.find(KittenCatalog.Rarities, rarity) or 0
end

-- Working kittens list first, then the follower, then the resting ones.
local function jobRank(job: KittenTypes.KittenJob): number
	return if job == "Working" then 1 elseif job == "Following" then 2 else 3
end

local function buildItems(data: PlayerData?): { TileItem }
	if not data then
		return {}
	end
	const eggs = {}
	for id, egg in data.Eggs do
		if egg then
			table.insert(eggs, { Id = id, Tier = egg.Tier })
		end
	end
	table.sort(eggs, function(a, b)
		const rankA = rarityRank(EggCatalog.getLook(a.Tier))
		const rankB = rarityRank(EggCatalog.getLook(b.Tier))
		if rankA ~= rankB then
			return rankA > rankB
		end
		return if a.Tier ~= b.Tier then a.Tier < b.Tier else a.Id < b.Id
	end)

	const kittens = {}
	for id, kitten in data.Kittens do
		const breed = kitten and KittenCatalog.getBreed(kitten.BreedId)
		if kitten and breed then
			table.insert(kittens, {
				Id = id,
				Name = kitten.Nickname or breed.DisplayName,
				BreedId = breed.Id,
				Rarity = breed.Rarity,
				Job = kitten.Job,
				IsFluffier = kitten.IsFluffier == true,
			})
		end
	end
	table.sort(kittens, function(a, b)
		if a.Job ~= b.Job then
			return jobRank(a.Job) < jobRank(b.Job)
		end
		const rankA, rankB = rarityRank(a.Rarity), rarityRank(b.Rarity)
		return if rankA ~= rankB then rankA > rankB else a.Id < b.Id
	end)

	const items: { TileItem } = {}
	for _, egg in eggs do
		const info = KittenCatalog.getRarityInfo(EggCatalog.getLook(egg.Tier))
		table.insert(items, {
			Id = egg.Id,
			Kind = "Egg",
			Name = EggCatalog.getEgg(egg.Tier).TileName or info.DisplayName,
			Color = info.Color,
			Model = EggModels.get(egg.Tier),
		})
	end
	for _, kitten in kittens do
		table.insert(items, {
			Id = kitten.Id,
			Kind = "Kitten",
			Name = kitten.Name,
			Color = KittenCatalog.getRarityInfo(kitten.Rarity).Color,
			Model = KittenModels.get(kitten.BreedId),
			Rarity = kitten.Rarity,
			Badge = if kitten.Job ~= "Resting"
				then kitten.Job :: string
				elseif kitten.IsFluffier then "Fluffier"
				else nil,
		})
	end
	return items
end

const getItems = Charm.computed(function()
	return buildItems(DataClientService.getMyData())
end)

-- What the hotbar shows: the player's pins, or their eggs until they pin.
const getHotbarItems = Charm.computed(function()
	const data = DataClientService.getMyData()
	const byId: { [string]: TileItem } = {}
	const eggIds = {}
	for _, item in getItems() do
		byId[item.Id] = item
		if item.Kind == "Egg" then
			table.insert(eggIds, item.Id)
		end
	end
	const shown: { TileItem } = {}
	const ids = HotbarRules.resolve(data and data.Hotbar, eggIds, function(itemId)
		return byId[itemId] ~= nil
	end)
	for _, id in ids do
		table.insert(shown, byId[id])
	end
	return shown
end)

local function countWorking(data: PlayerData): number
	local count = 0
	for _, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" then
			count += 1
		end
	end
	return count
end

-- Coins a second the cafe would earn at the given Decor and Menu levels.
local function getIncomeAt(data: PlayerData, decorLevel: number, menuLevel: number): number
	const cuteness = {}
	for _, kitten in data.Kittens do
		if kitten and kitten.Job == "Working" then
			table.insert(cuteness, KittenCatalog.getCuteness(kitten.BreedId, kitten.IsFluffier))
		end
	end
	return CafeRules.getIncomePerSecond(
		cuteness,
		UpgradeCatalog.getIncomeMultiplier(decorLevel, menuLevel)
	)
end

local function getIncomePerSecond(data: PlayerData?): number
	if not data then
		return 0
	end
	return getIncomeAt(data, data.DecorLevel, data.MenuLevel)
end

-- What buying the next level of an upgrade changes, or nil at the top level.
local function describeChange(id: string, level: number, data: PlayerData): string?
	if id == "Decor" then
		return `{Format.rate(getIncomeAt(data, level, data.MenuLevel))} to {Format.rate(
			getIncomeAt(data, level + 1, data.MenuLevel)
		)} coins/s`
	elseif id == "Menu" then
		return `{Format.rate(getIncomeAt(data, data.DecorLevel, level))} to {Format.rate(
			getIncomeAt(data, data.DecorLevel, level + 1)
		)} coins/s`
	end
	const unit = if id == "Houses"
		then "cat houses"
		elseif id == "Spots" then "kitten spots"
		else "seats"
	return `{level} to {level + 1} {unit}`
end

local function buildUpgradeRows(data: PlayerData?): { UpgradesPanel.UpgradeRow }
	const rows = {}
	if not data then
		return rows
	end
	for _, id in UpgradeCatalog.Order do
		const info = UpgradeCatalog.getUpgrade(id) :: UpgradeCatalog.UpgradeInfo
		const level = info.GetLevel(data)
		table.insert(rows, {
			Id = id,
			Name = info.DisplayName,
			Description = info.Description,
			Level = level,
			MaxLevel = info.MaxLevel,
			Cost = UpgradeCatalog.getCost(info, level),
			Change = if level < info.MaxLevel then describeChange(id, level, data) else nil,
		})
	end
	return rows
end

local function buildRobuxRows(data: PlayerData?): { UpgradesPanel.RobuxRow }
	if not data then
		return {}
	end
	const extraHouse = MonetizationCatalog.ExtraHouse
	const nursery = MonetizationCatalog.BiggerNursery
	return {
		{
			Id = "ExtraHouse",
			Name = "+1 Cat House",
			Description = "Build a cat house right away",
			Price = extraHouse.Robux,
			Model = EggTypes.CatHouse,
			Badge = "+1",
			Reason = if data.HouseCount >= MonetizationCatalog.MAX_HOUSES
				then "All houses built"
				elseif not MonetizationCatalog.isConfigured(extraHouse.ProductId) then "Coming soon"
				else nil,
		},
		{
			Id = "BiggerNursery",
			Name = "Bigger Nursery",
			Description = `{MonetizationCatalog.BIGGER_NURSERY_HOUSES} more cat houses, forever`,
			Price = nursery.Robux,
			Model = EggTypes.CatHouse,
			Badge = `+{MonetizationCatalog.BIGGER_NURSERY_HOUSES}`,
			Reason = if data.HasBiggerNursery
				then "Owned"
				elseif not MonetizationCatalog.isConfigured(nursery.GamePassId) then "Coming soon"
				else nil,
		},
	}
end

-- Every egg's card, with its odds. A limited egg's is tagged when it is shown.
const SHOP_CARDS: { [string]: EggShopPanel.EggCard } = {}
const NORMAL_TIERS: { EggTier } = {}
const LIMITED_TIERS: { EggTier } = {}
for eggKey, egg in EggCatalog.Eggs do
	-- luau-lsp types the key of a generic for over a literal-keyed table as string.
	const tier: EggTier = eggKey :: EggTier
	table.insert(if egg.EventId then LIMITED_TIERS else NORMAL_TIERS, tier)
	const groups = {}
	for _, entry in egg.Odds do
		const info = KittenCatalog.getRarityInfo(entry.Rarity)
		const kittens = {}
		for _, breed in KittenCatalog.getBreedsOfRarity(entry.Rarity) do
			table.insert(kittens, { Id = breed.Id, Name = breed.DisplayName })
		end
		table.insert(groups, {
			RarityName = info.DisplayName,
			Color = info.Color,
			Percent = math.round(entry.Chance * 100),
			Kittens = kittens,
		})
	end
	SHOP_CARDS[tier] = {
		Tier = tier :: string,
		Name = egg.DisplayName,
		Price = egg.Price,
		HatchSeconds = egg.HatchSeconds,
		Color = KittenCatalog.getRarityInfo(EggCatalog.getLook(tier)).Color,
		Groups = groups,
	}
end
table.sort(NORMAL_TIERS, function(a, b)
	return rarityRank(EggCatalog.getLook(a :: EggTier))
		< rarityRank(EggCatalog.getLook(b :: EggTier))
end)
table.sort(LIMITED_TIERS)

-- The cards on sale now, limited eggs first. `event` is the event that is on.
local function shopCards(event: EventCatalog.Event?, time: number): { EggShopPanel.EggCard }
	const cards = {}
	for _, tier in LIMITED_TIERS do
		if EggRules.isForSale(tier :: EggTier, if event then event.Id else nil) and event then
			const card = table.clone(SHOP_CARDS[tier])
			const days = EventRules.daysLeft(event, time)
			card.Limited = `Limited\n{days} {if days == 1 then "day" else "days"} left`
			table.insert(cards, card)
		end
	end
	for _, tier in NORMAL_TIERS do
		table.insert(cards, SHOP_CARDS[tier])
	end
	return cards
end

local function rewardText(reward: EventGoalCatalog.Reward): string
	if reward.Kind == "Coins" then
		return `{Format.number(reward.Amount)} coins`
	elseif reward.Kind == "Egg" then
		return `{reward.Tier} egg`
	end
	const item = CosmeticCatalog.getItem(reward.ItemId)
	return if item then item.DisplayName else reward.ItemId
end

local function milestoneState(
	goal: PlayerData.EventGoal?,
	index: number,
	milestone: EventGoalCatalog.Milestone
): EventGoalStrip.ChipState
	if goal and goal.Claimed[tostring(index)] then
		return "Claimed"
	end
	return if goal and goal.Served >= milestone.Customers then "Ready" else "Locked"
end

local function countEggs(data: PlayerData): number
	local count = 0
	for _, egg in data.Eggs do
		if egg then
			count += 1
		end
	end
	return count
end

-- The event's goal for the strip, or nil when the event has none.
local function buildGoal(
	data: PlayerData?,
	eventId: string,
	eventName: string
): EventGoalStrip.Goal?
	const milestones = EventGoalCatalog.getMilestones(eventId)
	if not data or #milestones == 0 then
		return nil
	end
	const goal = data.EventGoals[eventId]
	const chips: { EventGoalStrip.Chip } = {}
	local block: string? = nil
	for index, milestone in milestones do
		const state: EventGoalStrip.ChipState = milestoneState(goal, index, milestone)
		table.insert(chips, {
			Customers = milestone.Customers,
			Reward = rewardText(milestone.Reward),
			State = state,
		})
		if
			state == "Ready"
			and block == nil
			and milestone.Reward.Kind == "Egg"
			and countEggs(data) >= EggCatalog.MAX_EGGS
		then
			block = "Your bag is full of eggs"
		end
	end
	return {
		Name = eventName,
		Served = if goal then goal.Served else 0,
		Chips = chips,
		Block = block,
	}
end

-- Whether any milestone of the event is reached and not claimed yet.
local function hasReadyReward(data: PlayerData?, eventId: string): boolean
	if not data then
		return false
	end
	const goal = data.EventGoals[eventId]
	for index, milestone in EventGoalCatalog.getMilestones(eventId) do
		if milestoneState(goal, index, milestone) == "Ready" then
			return true
		end
	end
	return false
end

local function buildWardrobeRows(
	data: PlayerData?,
	kitten: KittenTypes.Kitten?,
	activeEventId: string?
): { WardrobePanel.Row }
	const rows = {}
	if not data then
		return rows
	end
	for _, item in CosmeticCatalog.Items do
		-- A goal reward is never sold, so it is listed once earned.
		if item.RewardOfEvent and not data.OwnedCosmetics[item.Id] then
			continue
		end
		-- An event item nobody can buy now is only listed for those who own it.
		if item.EventId and item.EventId ~= activeEventId and not data.OwnedCosmetics[item.Id] then
			continue
		end
		const isWorn = if item.Kind == "Kitten"
			then kitten ~= nil and kitten.Cosmetics ~= nil and kitten.Cosmetics[item.Slot] == item.Id
			else data.CafeLook[item.Slot] == item.Id
		table.insert(rows, {
			Id = item.Id,
			Name = item.DisplayName,
			Kind = item.Kind,
			Slot = item.Slot,
			Swatch = item.Color,
			State = if isWorn
				then "Worn"
				elseif data.OwnedCosmetics[item.Id] then "Owned"
				else "Locked",
			CoinPrice = item.CoinPrice,
			Robux = item.Robux,
			EventId = item.EventId,
			RobuxReason = if item.Robux
					and not MonetizationCatalog.isConfigured(item.ProductId)
				then "Coming soon"
				else nil,
		})
	end
	return rows
end

-- Looked up when the shop opens: right after joining, the egg and kitten
-- models may still be arriving.
local function withModels(cards: { EggShopPanel.EggCard }): { EggShopPanel.EggCard }
	const withModel = {}
	for _, card in cards do
		const copy = table.clone(card)
		copy.Model = EggModels.get(card.Tier :: EggTier)
		const groups = {}
		for _, group in card.Groups do
			const groupCopy = table.clone(group)
			const kittens = {}
			for _, kitten in group.Kittens do
				const kittenCopy = table.clone(kitten)
				kittenCopy.Model = KittenModels.get(kitten.Id)
				table.insert(kittens, kittenCopy)
			end
			groupCopy.Kittens = kittens
			table.insert(groups, groupCopy)
		end
		copy.Groups = groups
		table.insert(withModel, copy)
	end
	return withModel
end

local function invoke(remote: RemoteFunction, ...: any)
	const arguments = table.pack(...)
	task.spawn(function()
		-- A refused or failed request changes nothing; the next data update
		-- shows the true state.
		pcall(function()
			remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
		end)
	end)
end

-- Puts a cosmetic on, or takes it off, the picked kitten or the cafe.
local function setWorn(itemId: string, current: Selected?, isWorn: boolean)
	const item = CosmeticCatalog.getItem(itemId)
	if not item then
		return
	end
	const wanted = if isWorn then itemId else nil
	if item.Kind == "Cafe" then
		invoke(CosmeticsNetwork.EquipCafeCosmetic, item.Slot, wanted)
		return
	end
	const kitten = current and current.Kitten
	if kitten then
		invoke(CosmeticsNetwork.EquipKittenCosmetic, kitten.Id, item.Slot, wanted)
	end
end

-- The tile for an item in a trade, built from what the server sent.
local function toTradeTile(view: TradeTypes.ItemView): TileItem
	if view.Kind == "Egg" then
		const tier: EggTier = view.Tier or "Common"
		const info = KittenCatalog.getRarityInfo(EggCatalog.getLook(tier))
		return {
			Id = view.Id,
			Kind = "Egg",
			Name = EggCatalog.getEgg(tier).TileName or info.DisplayName,
			Color = info.Color,
			Model = EggModels.get(tier),
		}
	end
	const breedId = view.BreedId or ""
	const breed = KittenCatalog.getBreed(breedId)
	return {
		Id = view.Id,
		Kind = "Kitten",
		Name = if breed then breed.DisplayName else "Kitten",
		Color = if breed then KittenCatalog.getRarityInfo(breed.Rarity).Color else Theme.SlotFill,
		Model = KittenModels.get(breedId),
		Badge = if view.IsFluffier then "Fluffier" else nil,
	}
end

-- The ids of the items a trade side offers, kittens first and then eggs.
local function splitOffer(offered: { TradeTypes.ItemView }): ({ string }, { string })
	const kittenIds, eggIds = {}, {}
	for _, item in offered do
		table.insert(if item.Kind == "Kitten" then kittenIds else eggIds, item.Id)
	end
	return kittenIds, eggIds
end

local function selectSlot(index: number)
	const item = getHotbarItems()[index]
	if item then
		HudClientService:SelectItem(item.Id)
	end
end

local function cycleSlot(step: number)
	const items = getHotbarItems()
	const count = math.min(#items, Hotbar.SLOT_COUNT)
	if count == 0 then
		return
	end
	local current = 0
	for index = 1, count do
		if items[index].Id == HudClientService.getSelectedItemId() then
			current = index
		end
	end
	selectSlot((current - 1 + step) % count + 1)
end

-- One-line guidance for where the player is in the first loop.
local function getHint(data: PlayerData?, cafe: any, now: number): string?
	if not data then
		return nil
	end
	if cafe then
		for _, house in cafe.Houses do
			if house and house.Need then
				return "Your egg needs some love! Visit your cat house."
			elseif house and house.HatchAt <= now then
				return "Your egg is ready to hatch!"
			end
		end
	end
	local hasEggInBag = false
	for _, egg in data.Eggs do
		if egg then
			hasEggInBag = true
		end
	end
	local placedCount = 0
	for _, placed in data.Houses do
		if placed then
			placedCount += 1
		end
	end
	if hasEggInBag and placedCount < data.HouseCount then
		return "Pick your egg in the hotbar, then place it in a cat house."
	end
	if next(data.Kittens) == nil then
		return if placedCount > 0 then "Your egg is warming up. A kitten is on the way!" else nil
	end
	if placedCount == 0 and not hasEggInBag then
		return "Buy another egg at the Egg Shop!"
	end
	return nil
end

local function buildDailyDays(status: DailyRewardRules.Status?): { DailyRewardPanel.Day }
	const days = {}
	if not status then
		return days
	end
	for step, reward in DailyRewardCatalog.Rewards do
		const state: DailyRewardPanel.DayState = if step < status.Step
			then "Claimed"
			elseif step > status.Step then "Later"
			elseif status.Block then "Next"
			else "Ready"
		table.insert(days, {
			Step = step,
			Reward = if reward.Kind == "Coins"
				then `{Format.number(reward.Amount)} coins`
				else EggCatalog.getEgg(reward.Tier).DisplayName,
			State = state,
			IsFinal = step == DailyRewardCatalog.CYCLE_LENGTH,
		})
	end
	return days
end

local function getDailyReason(status: DailyRewardRules.Status?): string?
	if not status then
		return "Loading"
	elseif status.Block == "ClaimedToday" then
		return `Next reward in {Format.duration(status.SecondsUntilNextDay)}`
	elseif status.Block == "BagFull" then
		return "Your bag is full of eggs"
	end
	return nil
end

local function railButton(
	text: string,
	order: number,
	height: () -> number,
	onActivate: () -> ()
): TextButton
	return Button({
		Name = text,
		Text = text,
		Size = function()
			return UDim2.fromOffset(110, height())
		end,
		LayoutOrder = order,
		OnActivate = onActivate,
	})
end

-- A yellow "!" on the corner of a rail button; the mark keeps it from relying
-- on color alone.
local function railBadge(name: string, isVisible: () -> boolean): any
	return create("TextLabel")({
		Name = name,
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(1, -2, 0, 2),
		AnchorPoint = Vector2.new(1, 0),
		ZIndex = 2,
		BackgroundColor3 = Theme.Coin,
		FontFace = Theme.Font,
		TextSize = 18,
		TextColor3 = Theme.Ink,
		Text = "!",
		Visible = isVisible,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = Theme.CoinDark, Thickness = 2 }),
	})
end

local function isSmallPhone(): boolean
	return Screen.isTouchLayout() and Screen.viewport().X < SMALL_PHONE_WIDTH
end

local function app(): ScreenGui
	const data = VideCharm.useSignalState(DataClientService.getMyData)
	const items = VideCharm.useSignalState(getItems)
	const hotbarItems = VideCharm.useSignalState(getHotbarItems)
	const selectedId = VideCharm.useSignalState(HudClientService.getSelectedItemId)
	const openPanel = VideCharm.useSignalState(HudClientService.getOpenPanel)
	const reveal = VideCharm.useSignalState(getReveal)
	-- The HUD's own size in pixels, which is less than the screen by the inset
	-- Roblox keeps for its controls.
	const hudSize = source(Vector2.zero)
	-- The space panels have, in UI units.
	local function hudViewport(): Vector2
		const size = hudSize()
		return if size.Y > 0 then size / Screen.uiScale() else Screen.viewport()
	end
	-- The space a panel's layout has: with larger text a panel grows by the text
	-- scale, so its contents are laid out in that much less room.
	local function panelViewport(): Vector2
		return hudViewport() / Screen.textScale()
	end
	const offlinePay = VideCharm.useSignalState(getOfflinePay)
	const myCafe = VideCharm.useSignalState(function()
		const plotNumber = PlotClientService:GetMyPlotNumber()
		return if plotNumber then CafeClientService.getCafe(plotNumber) else nil
	end)

	const now = source(workspace:GetServerTimeNow())
	cleanup(RunService.Heartbeat:Connect(function()
		const time = workspace:GetServerTimeNow()
		-- Hints only change on whole seconds.
		if math.floor(time) ~= math.floor(now()) then
			now(time)
		end
	end))

	-- The id of the event that is on, so a panel only updates when it changes
	-- and not every second.
	const eventId = derive(function(): string?
		const event = EventRules.activeEvent(now())
		return if event then event.Id else nil
	end)

	-- The Egg Shop builds its cards when it opens, so one left open as an event
	-- starts or ends would sell an egg the server now refuses. Closing it makes
	-- the next open show the right cards.
	local lastEventId = eventId()
	effect(function()
		const id = eventId()
		if id == lastEventId then
			return
		end
		lastEventId = id
		if HudClientService.getOpenPanel() == "Shop" then
			HudClientService:OpenPanel(nil)
		end
	end)

	-- The event whose tab shows: the one that is on, then for a week after it
	-- ends one whose goal rewards can still be claimed.
	const tabEvent = derive(function()
		return EventRules.claimableEvent(now())
	end)
	const tabEventId = derive(function(): string?
		const event = tabEvent()
		return if event then event.Id else nil
	end)
	const tabEventName = derive(function(): string
		const event = tabEvent()
		return if event then event.DisplayName else ""
	end)
	const tabEventDaysLeft = derive(function(): number
		const event = tabEvent()
		if not event then
			return 0
		end
		return if EventRules.isActive(event, now())
			then EventRules.daysLeft(event, now())
			else EventRules.claimDaysLeft(event, now())
	end)
	const hasReadyGoalReward = derive(function(): boolean
		const id = tabEventId()
		return id ~= nil and hasReadyReward(data(), id)
	end)
	-- Whether the player has opened the event's tab this visit.
	const eventSeen = source(false)

	const dailyStatus = derive(function(): DailyRewardRules.Status?
		const current = data()
		return if current then DailyRewardRules.getStatus(current, now()) else nil
	end)

	const trade = VideCharm.useSignalState(TradeClientService.getTrade)
	const tradeRequest = VideCharm.useSignalState(TradeClientService.getRequest)
	const tradeNotice = VideCharm.useSignalState(TradeClientService.getNotice)

	const tradeMine = derive(function(): { TileItem }
		const view = trade()
		const offered: { TradeTypes.ItemView } = if view then view.Mine else {}
		const tiles = {}
		for _, item in offered do
			table.insert(tiles, toTradeTile(item))
		end
		return tiles
	end)
	const tradeTheirs = derive(function(): { TileItem }
		const view = trade()
		const offered: { TradeTypes.ItemView } = if view then view.Theirs else {}
		const tiles = {}
		for _, item in offered do
			table.insert(tiles, toTradeTile(item))
		end
		return tiles
	end)
	-- Only resting kittens and bagged eggs can be offered, and not twice.
	const tradeBag = derive(function(): { TileItem }
		const view = trade()
		const current = data()
		const bag = {}
		if not view or not current then
			return bag
		end
		const offered: { [string]: boolean } = {}
		for _, item in view.Mine do
			offered[item.Id] = true
		end
		for _, item in items() do
			const kitten = current.Kittens[item.Id]
			if
				offered[item.Id]
				or (item.Kind == "Kitten" and (not kitten or kitten.Job ~= "Resting"))
			then
				continue
			end
			table.insert(bag, item)
		end
		return bag
	end)
	const tradeStatus = derive(function(): string
		const view = trade()
		if not view then
			return ""
		elseif view.CountdownEndsAt then
			return `Trading in {math.max(1, math.ceil(view.CountdownEndsAt - now()))}...`
		elseif view.MineAccepted then
			return `Waiting for {view.PartnerName} to accept.`
		elseif view.TheirsAccepted then
			return `{view.PartnerName} accepted. Check the offer, then accept.`
		end
		return "Pick what to offer, then accept."
	end)

	const isMusicMuted = derive(function(): boolean
		const current = data()
		return current ~= nil and current.MusicMuted
	end)

	const visitBoard = VideCharm.useSignalState(VisitClientService.getBoard)
	const visitNotice = VideCharm.useSignalState(VisitClientService.getNotice)
	const visitSort = source("Hearts" :: VisitTypes.SortBy)
	const visitRows = derive(function(): { VisitTypes.BoardRow }
		const rows = {}
		for _, row in visitBoard() do
			if row then
				table.insert(rows, row)
			end
		end
		return VisitRules.sortRows(rows, visitSort())
	end)

	-- Six rail buttons stack too tall for a phone held sideways, so on a phone
	-- they shrink to the smallest touch target and sit in two columns.
	-- A screen under 380 tall has no room for three full rows above the jump
	-- button, so the rows tighten.
	const isShortPhone = derive(function(): boolean
		return Screen.isTouchLayout() and Screen.viewport().Y < SHORT_PHONE_HEIGHT
	end)
	const railHeight = derive(function(): number
		if isShortPhone() then
			return SHORT_RAIL_BUTTON_HEIGHT
		end
		return if Screen.isTouchLayout() then Theme.MinimumTarget else Theme.PrimaryTarget
	end)
	const railGap = derive(function(): number
		return if isShortPhone() then SHORT_RAIL_GAP else RAIL_GAP
	end)
	const railColumns = derive(function(): number
		return if Screen.isTouchLayout() then 2 else 1
	end)
	-- On a phone the nine slots must fit between the thumbstick and the jump
	-- button, so they shrink with the screen.
	const hotbarSlot = derive(function(): number
		if not Screen.isTouchLayout() then
			return 60
		end
		return math.clamp(
			math.floor((Screen.viewport().X - 2 * HOTBAR_THUMB_ROOM) / Hotbar.SLOT_COUNT) - 4,
			40,
			50
		)
	end)
	const isRailUnderChip = derive(function(): boolean
		return not Screen.isTouchLayout() and Screen.viewport().Y < RAIL_CENTERED_MIN_HEIGHT
	end)
	const bannerWidth = derive(function(): number
		return math.min(520, Screen.viewport().X - 24)
	end)

	-- What the sky says right now, for the weather chip.
	const skyText = derive(function(): string
		const time = now()
		const weather = SkyRules.getWeather(time, eventId() ~= nil)
		const text = `{weather.DisplayName}  {Format.clockTime(SkyRules.getClockTime(time))}`
		if weather.CustomerMultiplier <= 1 then
			return text
		end
		return `{text}\nCozy: +{math.round((weather.CustomerMultiplier - 1) * 100)}% customers`
	end)

	const selected = derive(function(): Selected?
		const id = selectedId()
		const current = data()
		if not id or not current then
			return nil
		end
		const egg = current.Eggs[id]
		if egg then
			return { Egg = egg }
		end
		const kitten = current.Kittens[id]
		if kitten then
			return { Kitten = kitten }
		end
		return nil
	end)

	local function getRarityName(breedId: string): string
		const breed = KittenCatalog.getBreed(breedId)
		return if breed then KittenCatalog.getRarityInfo(breed.Rarity).DisplayName else ""
	end

	const backpackSections = derive(function()
		return BackpackSections.build(items())
	end)

	-- The hotbar slot of each pinned item, by id.
	const pinnedSlots = derive(function()
		const slots: { [string]: number } = {}
		for slot, item in hotbarItems() do
			slots[item.Id] = slot
		end
		return slots
	end)

	local function pinState(): BackpackPanel.PinState
		const id = selectedId()
		if not id or not selected() then
			return "NoneSelected"
		elseif pinnedSlots()[id] then
			return "Pinned"
		end
		return if #hotbarItems() >= HotbarRules.SLOT_COUNT then "Full" else "Free"
	end

	-- Pins the selected item to the hotbar, or takes it off. The request carries
	-- the whole list, so items that are gone are dropped from the save.
	local function togglePin()
		const id = selectedId()
		if not id then
			return
		end
		const shown = {}
		for _, item in hotbarItems() do
			table.insert(shown, item.Id)
		end
		const nextShown, changed = HotbarRules.toggle(shown, id)
		if changed then
			invoke(HudNetwork.SetHotbar, nextShown)
		end
	end

	-- The kitten being renamed, whether the server is checking a name, and why
	-- the last name was refused.
	const renameTarget = source(nil :: string?)
	const renameBusy = source(false)
	const renameMessage = source(nil :: string?)

	local function requestRename(kittenId: string, name: string)
		if renameBusy() then
			return
		end
		renameBusy(true)
		renameMessage(nil)
		task.spawn(function()
			const reached, accepted, text = pcall(function()
				return KittenNetwork.RenameKitten:InvokeServer(kittenId, name)
			end)
			renameBusy(false)
			if reached and accepted then
				HudClientService:OpenPanel(nil)
			elseif reached then
				renameMessage(if typeof(text) == "string" then text else "That name didn't work.")
			else
				renameMessage("Couldn't reach the server. Try again.")
			end
		end)
	end

	-- The kitten a first Merge press is waiting on, and when it was pressed.
	const mergeArmed = source(nil :: { Id: string, At: number }?)
	local function isMergeArmed(kittenId: string): boolean
		const armed = mergeArmed()
		return armed ~= nil and armed.Id == kittenId and now() - armed.At < MERGE_CONFIRM_SECONDS
	end

	-- The tutorial's next step while it is running; it takes the place of the
	-- general hint below until it ends.
	const tutorialHint = derive(function()
		const current = data()
		return if current
				and current.TutorialStep >= 1
				and current.TutorialStep < TutorialRules.STEP_DONE
			then TutorialRules.getHint(current, now())
			else nil
	end)
	-- On a small phone the banner sits between the Music button and the rail.
	local function tutorialWidth(): number
		return if isSmallPhone()
			then TUTORIAL_COMPACT_WIDTH
			else math.clamp(hudViewport().X - 300, 260, 560)
	end
	local function tutorialPosition(): UDim2
		return if isSmallPhone()
			then UDim2.fromOffset(TUTORIAL_COMPACT_LEFT, 72)
			else UDim2.new(0.5, 0, 0, 72)
	end
	local function tutorialAnchor(): Vector2
		return if isSmallPhone() then Vector2.zero else Vector2.new(0.5, 0)
	end
	const tutorialFinished = VideCharm.useSignalState(TutorialClientService.getFinished)
	const hint = derive(function(): string?
		if tutorialHint() or tutorialFinished() then
			return nil
		end
		return getHint(data(), myCafe(), now())
	end)

	const hud = create("ScreenGui")({
		Name = "Hud",
		-- Above Roblox's touch controls, so an open panel covers the thumbstick and Jump.
		DisplayOrder = 1,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		Vide.changed("AbsoluteSize", function(size: Vector2)
			hudSize(size)
		end),
		create("UIScale")({ Scale = Screen.uiScale }),

		CoinCounter({
			Coins = function()
				const current = data()
				return if current then current.Coins else 0
			end,
			IncomePerSecond = function()
				return getIncomePerSecond(data())
			end,
			Position = UDim2.new(0.5, 0, 0, 8),
			AnchorPoint = Vector2.new(0.5, 0),
			ReducedMotion = GuiService.ReducedMotionEnabled,
		}),

		-- Hidden while a trade or its request is up: the banner would show through the gap
		-- between the offers, with its Skip button under the panel.
		show(function()
			return tutorialHint() ~= nil and trade() == nil and tradeRequest() == nil
		end, function()
			return TutorialBanner({
				Step = function()
					const current = tutorialHint()
					return if current then current.Step else 1
				end,
				StepCount = TutorialRules.STEP_COUNT,
				Text = function()
					const current = tutorialHint()
					return if current then current.Text else ""
				end,
				OnSkip = function()
					TutorialClientService:Skip()
				end,
				Width = tutorialWidth,
				IsCompact = isSmallPhone,
				Position = tutorialPosition,
				AnchorPoint = tutorialAnchor,
			})
		end),

		show(function()
			const finished = tutorialFinished()
			return finished ~= nil and finished.Rewarded
		end, function()
			return TutorialBanner({
				Step = TutorialRules.STEP_COUNT + 1,
				StepCount = TutorialRules.STEP_COUNT,
				Text = "You finished the tutorial! A free Common egg is in your bag.",
				CanSkip = false,
				OnSkip = function() end,
				Width = tutorialWidth,
				IsCompact = isSmallPhone,
				Position = tutorialPosition,
				AnchorPoint = tutorialAnchor,
			})
		end),

		create("TextLabel")({
			Name = "Hint",
			-- Between the Music button and the rail on a phone, so it wraps.
			Size = function()
				return UDim2.fromOffset(math.clamp(Screen.viewport().X - 500, 220, 560), 36)
			end,
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new(0.5, 0, 0, 72),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Theme.Paper,
			BackgroundTransparency = 0.15,
			FontFace = Theme.Font,
			TextSize = function()
				return if Screen.isTouchLayout() then 16 else 20
			end,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			Text = function()
				return hint() or ""
			end,
			Visible = function()
				return hint() ~= nil
			end,

			create("UICorner")({ CornerRadius = UDim.new(0, 18) }),
			create("UIPadding")({
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
			}),
		}),

		-- Top right on a desktop. On a phone the rail takes that corner, so the
		-- chip sits under the Music button instead.
		create("TextLabel")({
			Name = "SkyChip",
			AutomaticSize = Enum.AutomaticSize.XY,
			Position = function()
				return if Screen.isTouchLayout()
					then UDim2.fromOffset(12, 116)
					else UDim2.new(1, -12, 0, 64)
			end,
			AnchorPoint = function()
				return if Screen.isTouchLayout() then Vector2.zero else Vector2.new(1, 0)
			end,
			BackgroundColor3 = Theme.Paper,
			BackgroundTransparency = 0.1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.Ink,
			Text = skyText,

			create("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			create("UIPadding")({
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
		}),

		Button({
			Name = "MusicToggle",
			Text = function()
				return if isMusicMuted() then "Music Off" else "Music On"
			end,
			Color = function()
				return if isMusicMuted() then Theme.Disabled else Theme.Pink
			end,
			Size = UDim2.fromOffset(120, Theme.MinimumTarget),
			Position = UDim2.fromOffset(12, 64),
			TextSize = 20,
			OnActivate = function()
				invoke(MusicNetwork.SetMuted, not isMusicMuted())
			end,
		}),

		show(function()
			return tradeRequest() ~= nil
		end, function()
			const accept = Button({
				Name = "Accept",
				Text = "Accept",
				Color = Theme.Green,
				Size = UDim2.fromOffset(100, Theme.MinimumTarget),
				Position = UDim2.new(1, -118, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				TextSize = 20,
				OnActivate = function()
					TradeClientService:RespondToRequest(true)
				end,
			})
			-- A controller player has a few seconds to answer, so Accept starts selected.
			Focus.select(accept)

			return create("Frame")({
				Name = "TradeRequest",
				-- Over the rail, which it may cover for the few seconds it is up.
				ZIndex = 5,
				Size = function()
					return UDim2.fromOffset(bannerWidth(), 60)
				end,
				Position = UDim2.new(0.5, 0, 0, 116),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Theme.Paper,

				create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
				create("UIStroke")({ Color = Theme.PinkDark, Thickness = 3 }),
				create("TextLabel")({
					Name = "Text",
					Size = UDim2.new(1, -230, 1, 0),
					Position = UDim2.fromOffset(14, 0),
					BackgroundTransparency = 1,
					FontFace = Theme.Font,
					TextSize = 20,
					TextColor3 = Theme.Ink,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = function()
						const request = tradeRequest()
						return if request then `{request.Name} wants to trade` else ""
					end,
				}),
				accept,
				Button({
					Name = "Decline",
					Text = "Decline",
					Color = Theme.Disabled,
					Size = UDim2.fromOffset(100, Theme.MinimumTarget),
					Position = UDim2.new(1, -10, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					TextSize = 20,
					OnActivate = function()
						TradeClientService:RespondToRequest(false)
					end,
				}),
			})
		end),

		create("TextLabel")({
			Name = "TradeNotice",
			ZIndex = 5,
			Size = function()
				return UDim2.fromOffset(bannerWidth(), 36)
			end,
			Position = UDim2.new(0.5, 0, 0, 184),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Theme.Paper,
			BackgroundTransparency = 0.15,
			FontFace = Theme.Font,
			TextSize = 20,
			TextColor3 = Theme.Ink,
			Text = function()
				const notice = tradeNotice()
				return if notice then notice.Text else ""
			end,
			Visible = function()
				return tradeNotice() ~= nil
			end,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		}),

		create("TextLabel")({
			Name = "VisitNotice",
			ZIndex = 5,
			Size = function()
				return UDim2.fromOffset(bannerWidth(), 36)
			end,
			Position = UDim2.new(0.5, 0, 0, 228),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Theme.Paper,
			BackgroundTransparency = 0.15,
			FontFace = Theme.Font,
			TextSize = 20,
			TextColor3 = Theme.Ink,
			Text = function()
				const notice = visitNotice()
				return if notice then notice.Text else ""
			end,
			Visible = function()
				return visitNotice() ~= nil
			end,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		}),

		create("Frame")({
			Name = "Rail",
			Size = function()
				const columns = railColumns()
				const rows = math.ceil(6 / columns)
				const gap = railGap()
				return UDim2.fromOffset(
					columns * RAIL_BUTTON_WIDTH + (columns - 1) * gap,
					rows * railHeight() + (rows - 1) * gap
				)
			end,
			-- Beside the middle of the screen on a desktop; in the top corner on
			-- a phone, clear of the jump button and thumbstick below.
			Position = function()
				if Screen.isTouchLayout() then
					return UDim2.new(1, -12, 0, 64)
				end
				return if isRailUnderChip()
					then UDim2.new(1, -12, 0, RAIL_TOP_UNDER_CHIP)
					else UDim2.new(1, -12, 0.45, 0)
			end,
			AnchorPoint = function()
				return if Screen.isTouchLayout() or isRailUnderChip()
					then Vector2.new(1, 0)
					else Vector2.new(1, 0.5)
			end,
			BackgroundTransparency = 1,

			create("UIGridLayout")({
				CellSize = function()
					return UDim2.fromOffset(RAIL_BUTTON_WIDTH, railHeight())
				end,
				CellPadding = function()
					return UDim2.fromOffset(railGap(), railGap())
				end,
				FillDirectionMaxCells = railColumns,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			railButton("Shop", 1, railHeight, function()
				HudClientService:TogglePanel("Shop")
			end),
			railButton("Bag", 2, railHeight, function()
				HudClientService:TogglePanel("Backpack")
			end),
			railButton("Upgrades", 3, railHeight, function()
				HudClientService:TogglePanel("Upgrades")
			end),
			railButton("Visit", 6, railHeight, function()
				HudClientService:TogglePanel("Visit")
			end),
			create("Frame")({
				Name = "StyleRail",
				Size = function()
					return UDim2.fromOffset(110, railHeight())
				end,
				LayoutOrder = 4,
				BackgroundTransparency = 1,

				railButton("Style", 1, railHeight, function()
					HudClientService:TogglePanel("Wardrobe")
				end),
				-- Marks an event whose tab hasn't been opened yet.
				railBadge("NewEvent", function()
					return (eventId() ~= nil and not eventSeen()) or hasReadyGoalReward()
				end),
			}),
			create("Frame")({
				Name = "DailyRail",
				Size = function()
					return UDim2.fromOffset(110, railHeight())
				end,
				LayoutOrder = 5,
				BackgroundTransparency = 1,

				railButton("Daily", 1, railHeight, function()
					HudClientService:TogglePanel("Daily")
				end),
				-- Marks a reward waiting to be claimed.
				railBadge("Waiting", function()
					const status = dailyStatus()
					return status ~= nil and status.Block == nil
				end),
			}),
		}),

		ItemActionBar({
			Title = function()
				const current = selected()
				if not current then
					return nil
				end
				if current.Egg then
					return EggCatalog.getEgg(current.Egg.Tier).DisplayName
				end
				const kitten = current.Kitten :: any
				const breed = KittenCatalog.getBreed(kitten.BreedId)
				if not breed then
					return nil
				end
				if kitten.Nickname then
					return kitten.Nickname
				end
				-- A Fluffier title is longer, so its rarity moves to the hint.
				if kitten.IsFluffier then
					return `Fluffier {breed.DisplayName}`
				end
				return `{breed.DisplayName} ({KittenCatalog.getRarityInfo(breed.Rarity).DisplayName})`
			end,
			Hint = function()
				const current = selected()
				if not current then
					return nil
				end
				if current.Egg then
					return if Screen.isTouch()
						then "Walk to an empty cat house and tap Place egg."
						else "Walk to an empty cat house and press E."
				end
				const kitten = current.Kitten :: any
				if isMergeArmed(kitten.Id) then
					return "Uses up 2 more kittens."
				end
				if kitten.Nickname then
					const breed = KittenCatalog.getBreed(kitten.BreedId)
					const kind = `{if kitten.IsFluffier then "Fluffier " else ""}{if breed
						then breed.DisplayName
						else ""}`
					return `{kind}, {getRarityName(kitten.BreedId)}. {if kitten.Job
							== "Working"
						then "Working"
						elseif kitten.Job == "Following" then "Following"
						else "Resting"}.`
				end
				return if kitten.Job == "Working"
					then "Working in your cafe."
					elseif kitten.Job == "Following" then "Following you around."
					elseif kitten.IsFluffier then `{getRarityName(kitten.BreedId)}, 50% cuter.`
					else "Resting at home."
			end,
			Actions = function()
				const current = selected()
				const kitten = current and current.Kitten
				const owner = data()
				if not kitten or not owner then
					return {}
				end
				const kittenId = kitten.Id
				if kitten.Job == "Working" then
					return {
						{
							Text = "Rest",
							OnActivate = function()
								invoke(CafeNetwork.UnassignKitten, kittenId)
							end,
						},
					}
				elseif kitten.Job == "Following" then
					return {
						{
							Text = "Unfollow",
							OnActivate = function()
								invoke(CompanionNetwork.UnfollowKitten, kittenId)
							end,
						},
					}
				end

				const actions: { ItemActionBar.Action } = {}
				if not kitten.IsFluffier then
					const matching = #KittenMerge.getDonors(owner.Kittens, kittenId) + 1
					const armed = isMergeArmed(kittenId)
					table.insert(actions, {
						Text = if armed
							then "Confirm"
							else `Merge {math.min(matching, KittenMerge.MERGE_COUNT)}/{KittenMerge.MERGE_COUNT}`,
						Color = Theme.CoinDark,
						DisabledReason = if matching >= KittenMerge.MERGE_COUNT
							then nil
							else `Merging needs {KittenMerge.MERGE_COUNT} of the same kitten, resting`,
						OnActivate = function()
							if armed then
								mergeArmed(nil)
								invoke(KittenNetwork.MergeKittens, kittenId)
							else
								mergeArmed({ Id = kittenId, At = now() })
							end
						end,
					})
				end
				table.insert(actions, {
					Text = "Follow me",
					Color = Theme.Green,
					OnActivate = function()
						invoke(CompanionNetwork.FollowKitten, kittenId)
					end,
				})
				const working = countWorking(owner)
				table.insert(actions, {
					Text = "Put to work",
					DisabledReason = if working >= owner.CafeSpotCount
						then `Cafe is full ({working}/{owner.CafeSpotCount})`
						else nil,
					OnActivate = function()
						invoke(CafeNetwork.AssignKitten, kittenId)
					end,
				})
				return actions
			end,
			CanRename = function()
				const current = selected()
				return current ~= nil and current.Kitten ~= nil
			end,
			OnRename = function()
				const current = selected()
				const kitten = current and current.Kitten
				if kitten then
					renameTarget(kitten.Id)
					renameMessage(nil)
					HudClientService:OpenPanel("Rename")
				end
			end,
			Compact = isSmallPhone,
			-- On a small phone it sits between the thumbstick and the button rail.
			Position = function()
				const slot = hotbarSlot()
				return if isSmallPhone()
					then UDim2.new(0, COMPACT_BAR_LEFT, 1, -(slot + 12) - 20)
					else UDim2.new(0.5, 0, 1, -(slot + 12) - 20)
			end,
			AnchorPoint = function()
				return if isSmallPhone() then Vector2.new(0, 1) else Vector2.new(0.5, 1)
			end,
		}),

		Hotbar.component({
			Items = hotbarItems,
			SelectedId = selectedId,
			OnSelect = function(itemId)
				HudClientService:SelectItem(itemId)
			end,
			ShowKeys = function()
				return not Screen.isTouch()
			end,
			SlotSize = function()
				return hotbarSlot()
			end,
			-- On a small phone it steps left to leave room for the Sprint button
			-- beside Jump.
			Position = function()
				return UDim2.new(0.5, if isSmallPhone() then -16 else 0, 1, -10)
			end,
			AnchorPoint = Vector2.new(0.5, 1),
		}),

		switch(openPanel)({
			Shop = function()
				return EggShopPanel({
					Eggs = withModels(shopCards(EventRules.activeEvent(now()), now())),
					Coins = function()
						const current = data()
						return if current then current.Coins else 0
					end,
					IsBagFull = function()
						const current = data()
						if not current then
							return true
						end
						local count = 0
						for _, egg in current.Eggs do
							if egg then
								count += 1
							end
						end
						return count >= EggCatalog.MAX_EGGS
					end,
					OnBuy = function(tier)
						invoke(EggNetwork.BuyEgg, tier)
					end,
					OnClose = function()
						HudClientService:OpenPanel(nil)
					end,
					Viewport = panelViewport,
				})
			end,
			Daily = function()
				return DailyRewardPanel({
					Days = function()
						return buildDailyDays(dailyStatus())
					end,
					Reason = function()
						return getDailyReason(dailyStatus())
					end,
					OnClaim = function()
						invoke(DailyRewardNetwork.Claim)
					end,
					OnClose = function()
						HudClientService:OpenPanel(nil)
					end,
					Viewport = panelViewport,
				})
			end,
			Upgrades = function()
				return UpgradesPanel({
					Rows = function()
						return buildUpgradeRows(data())
					end,
					Coins = function()
						const current = data()
						return if current then current.Coins else 0
					end,
					OnBuy = function(upgradeId)
						invoke(UpgradeNetwork.BuyUpgrade, upgradeId)
					end,
					RobuxRows = function()
						return buildRobuxRows(data())
					end,
					OnBuyRobux = function(productId)
						if productId == "ExtraHouse" then
							invoke(MonetizationNetwork.RequestExtraHouse)
						elseif productId == "BiggerNursery" then
							invoke(MonetizationNetwork.RequestBiggerNursery)
						end
					end,
					OnClose = function()
						HudClientService:OpenPanel(nil)
					end,
					Viewport = panelViewport,
				})
			end,
			Wardrobe = function()
				return WardrobePanel({
					Rows = function()
						const current = selected()
						return buildWardrobeRows(data(), current and current.Kitten, eventId())
					end,
					Event = function()
						const id = tabEventId()
						return if id
							then {
								Id = id,
								Name = tabEventName(),
								IsOn = eventId() ~= nil,
								DaysLeft = tabEventDaysLeft(),
							}
							else nil
					end,
					OnEventTabOpened = function(openedId)
						eventSeen(true)
						EventNetwork.Viewed:FireServer(openedId)
					end,
					Goal = function()
						const id = tabEventId()
						return if id then buildGoal(data(), id, tabEventName()) else nil
					end,
					OnClaim = function(milestone)
						invoke(EventNetwork.Claim, milestone)
					end,
					Coins = function()
						const current = data()
						return if current then current.Coins else 0
					end,
					KittenName = function()
						const current = selected()
						const kitten = current and current.Kitten
						const breed = kitten and KittenCatalog.getBreed(kitten.BreedId)
						return if kitten and breed
							then kitten.Nickname or breed.DisplayName
							else nil
					end,
					Kitten = function()
						const current = selected()
						const kitten = current and current.Kitten
						const breed = kitten and KittenCatalog.getBreed(kitten.BreedId)
						if not kitten or not breed then
							return nil
						end
						return {
							Key = kitten.Id,
							Model = KittenModels.get(kitten.BreedId),
							Name = kitten.Nickname or breed.DisplayName,
						}
					end,
					KittenWorn = function()
						const current = selected()
						const kitten = current and current.Kitten
						return if kitten and kitten.Cosmetics then kitten.Cosmetics else {}
					end,
					CafeLook = function()
						const current = data()
						return if current then current.CafeLook else {}
					end,
					CafeName = function()
						return `{Players.LocalPlayer.Name}'s Cafe`
					end,
					ReducedMotion = GuiService.ReducedMotionEnabled,
					OnBuy = function(itemId)
						invoke(CosmeticsNetwork.BuyCosmetic, itemId)
					end,
					OnBuyRobux = function(itemId)
						invoke(CosmeticsNetwork.BuyCosmeticWithRobux, itemId)
					end,
					OnWear = function(itemId)
						setWorn(itemId, selected(), true)
					end,
					OnTakeOff = function(itemId)
						setWorn(itemId, selected(), false)
					end,
					FurKitten = function()
						const current = selected()
						const kitten = current and current.Kitten
						const breed = kitten and KittenCatalog.getBreed(kitten.BreedId)
						if
							kitten
							and breed
							and KittenCatalog.getRarityInfo(breed.Rarity).IsRainbow
						then
							return { Id = kitten.Id, Name = kitten.Nickname or breed.DisplayName }
						end
						return nil
					end,
					FurStyleOf = function(kittenId)
						const current = data()
						const kitten = current and current.Kittens[kittenId]
						return (kitten and FurStyle.decode(kitten.Fur)) or FurStyle.getDefault()
					end,
					OnApplyFur = function(kittenId, colors, speed)
						invoke(CosmeticsNetwork.SetFurStyle, kittenId, colors, speed)
					end,
					OnClose = function()
						HudClientService:OpenPanel(nil)
					end,
					Viewport = panelViewport,
				})
			end,
			Rename = function()
				return untrack(function()
					const kittenId = renameTarget() or ""
					const current = data()
					const kitten = current and current.Kittens[kittenId]
					const breed = kitten and KittenCatalog.getBreed(kitten.BreedId)
					return RenamePanel({
						Breed = if breed then breed.DisplayName else "Kitten",
						Model = if kitten then KittenModels.get(kitten.BreedId) else nil,
						Color = if breed
							then KittenCatalog.getRarityInfo(breed.Rarity).Color
							else Theme.SlotFill,
						Initial = if kitten then kitten.Nickname or "" else "",
						MaxLength = KittenNameRules.MAX_LENGTH,
						Message = renameMessage,
						IsBusy = renameBusy,
						OnSave = function(name)
							requestRename(kittenId, name)
						end,
						OnClose = function()
							HudClientService:OpenPanel(nil)
						end,
						Viewport = panelViewport,
					})
				end)
			end,
			Visit = function()
				return VisitPanel({
					Rows = visitRows,
					SortBy = visitSort,
					OnSortBy = function(sortBy)
						visitSort(sortBy)
					end,
					MyUserId = Players.LocalPlayer.UserId,
					OnVisit = function(userId)
						VisitClientService:VisitPlayer(userId)
						HudClientService:OpenPanel(nil)
					end,
					OnClose = function()
						HudClientService:OpenPanel(nil)
					end,
					Viewport = panelViewport,
				})
			end,
			Backpack = function()
				return BackpackPanel({
					Sections = backpackSections,
					SelectedId = selectedId,
					OnSelect = function(itemId)
						HudClientService:SelectItem(itemId)
					end,
					PinnedSlots = pinnedSlots,
					SelectedName = function()
						const id = selectedId()
						for _, item in items() do
							if item.Id == id then
								return item.Name
							end
						end
						return nil
					end,
					PinState = pinState,
					OnTogglePin = togglePin,
					OnClose = function()
						HudClientService:OpenPanel(nil)
					end,
					Viewport = panelViewport,
				})
			end,
		}),

		show(function()
			return trade() ~= nil
		end, function()
			return TradePanel({
				PartnerName = function()
					const view = trade()
					return if view then view.PartnerName else ""
				end,
				Mine = tradeMine,
				Theirs = tradeTheirs,
				Bag = tradeBag,
				MineAccepted = function()
					const view = trade()
					return view ~= nil and view.MineAccepted
				end,
				TheirsAccepted = function()
					const view = trade()
					return view ~= nil and view.TheirsAccepted
				end,
				Status = tradeStatus,
				OnOffer = function(itemId)
					const view = trade()
					const current = data()
					if not view or not current or #view.Mine >= TradeRules.MAX_ITEMS_PER_SIDE then
						return
					end
					const kittenIds, eggIds = splitOffer(view.Mine)
					table.insert(if current.Kittens[itemId] then kittenIds else eggIds, itemId)
					TradeClientService:SetOffer(kittenIds, eggIds)
				end,
				OnTakeBack = function(itemId)
					const view = trade()
					if not view then
						return
					end
					const kept = {}
					for _, item in view.Mine do
						if item.Id ~= itemId then
							table.insert(kept, item)
						end
					end
					const kittenIds, eggIds = splitOffer(kept)
					TradeClientService:SetOffer(kittenIds, eggIds)
				end,
				OnToggleAccept = function()
					const view = trade()
					if view then
						TradeClientService:SetAccepted(not view.MineAccepted)
					end
				end,
				OnClose = function()
					TradeClientService:Cancel()
				end,
				Viewport = panelViewport,
			})
		end),

		show(offlinePay, function(pay)
			const current = pay() :: OfflinePay
			return OfflinePayPopup({
				Coins = current.Coins,
				SecondsAway = current.SecondsAway,
				OnClose = function()
					setOfflinePay(nil)
				end,
			})
		end),

		-- Keyed by the reveal itself, so a second hatch starts a fresh reveal.
		indexes(function(): { [HatchReveal.Reveal]: boolean }
			const current = reveal()
			return if current then { [current] = true } else {}
		end, function(_, current)
			return HatchReveal({
				Reveal = current,
				ReducedMotion = GuiService.ReducedMotionEnabled,
				Viewport = hudViewport,
				OnClose = function()
					setReveal(nil)
					if revealedKittenId then
						HudClientService:SelectItem(revealedKittenId)
					end
				end,
			})
		end),
	})
	Accessibility.watch(hud)
	return hud
end

local function onInputBegan(input: InputObject, isProcessed: boolean)
	if input.KeyCode == Enum.KeyCode.ButtonB and HudClientService.getOpenPanel() then
		HudClientService:OpenPanel(nil)
		return
	end
	if isProcessed then
		return
	end
	const slot = table.find(SLOT_KEYS, input.KeyCode)
	if slot then
		selectSlot(slot)
	elseif input.KeyCode == Enum.KeyCode.B or input.KeyCode == Enum.KeyCode.ButtonX then
		HudClientService:TogglePanel("Backpack")
	elseif input.KeyCode == Enum.KeyCode.ButtonL1 then
		cycleSlot(-1)
	elseif input.KeyCode == Enum.KeyCode.ButtonR1 then
		cycleSlot(1)
	end
end

local function onWheel(_action: string, state: Enum.UserInputState, input: InputObject)
	if state ~= Enum.UserInputState.Change then
		return Enum.ContextActionResult.Pass
	end
	cycleSlot(if input.Position.Z > 0 then -1 else 1)
	-- Sunk, so the wheel picks a slot instead of zooming the camera.
	return Enum.ContextActionResult.Sink
end

local function addShopPrompt(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	const prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Browse eggs"
	prompt.ObjectText = "Egg Shop"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		HudClientService:OpenPanel("Shop")
	end)
	prompt.Parent = instance
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	EggNetwork.EggHatched.OnClientEvent:Connect(function(_houseNumber, breedId, kittenId)
		const breed = KittenCatalog.getBreed(breedId)
		if not breed then
			return
		end
		const info = KittenCatalog.getRarityInfo(breed.Rarity)
		revealedKittenId = kittenId
		setReveal({
			BreedName = breed.DisplayName,
			RarityName = info.DisplayName,
			Tier = rarityRank(breed.Rarity),
			Color = info.Color,
			KittenModel = KittenModels.get(breedId),
			EggModel = EggTypes.Eggs:FindFirstChild(breed.Rarity) :: Model?,
			Cuteness = KittenCatalog.getCuteness(breedId),
			WorkSpeed = KittenCatalog.getWorkSpeed(breedId),
		})
	end)
	CurrencyNetwork.OfflinePay.OnClientEvent:Connect(function(coins, secondsAway)
		setOfflinePay({ Coins = coins, SecondsAway = secondsAway })
	end)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	UserInputService.InputBegan:Connect(onInputBegan)
	-- Bound only while no panel is open, so panels' lists still scroll.
	Charm.effect(function()
		if HudClientService.getOpenPanel() then
			ContextActionService:UnbindAction(WHEEL_ACTION)
		else
			ContextActionService:BindActionAtPriority(
				WHEEL_ACTION,
				onWheel,
				false,
				Enum.ContextActionPriority.High.Value,
				Enum.UserInputType.MouseWheel
			)
		end
	end)

	for _, instance in CollectionService:GetTagged(SHOP_TAG) do
		addShopPrompt(instance)
	end
	CollectionService:GetInstanceAddedSignal(SHOP_TAG):Connect(addShopPrompt)

	Vide.strict = RunService:IsStudio()
	task.spawn(function()
		const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		mount(app, playerGui)
	end)
end

return Module

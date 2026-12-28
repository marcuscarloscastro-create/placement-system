--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenServerService"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const TradeNetwork = require("./TradeNetwork")
const TradeRules = require("./TradeRules")
const TradeTypes = require("./TradeTypes")

-- Seconds between looks for a finished countdown or an unanswered request.
const STEP_INTERVAL = 0.25
-- Studs two players may stand apart and still ask each other to trade.
const REQUEST_RANGE = 24
-- Seconds a player waits between their own trade requests.
const REQUEST_COOLDOWN = 2

type Egg = EggTypes.Egg
type ItemView = TradeTypes.ItemView
type Kitten = KittenTypes.Kitten
type Offer = TradeRules.Offer
type PlayerData = PlayerData.PlayerData
type TradeView = TradeTypes.TradeView

type Session = {
	-- Always two players.
	Members: { Player },
	Offers: { [Player]: Offer },
	Accepted: { [Player]: boolean },
	CountdownEndsAt: number?,
}

type Request = {
	From: Player,
	ExpiresAt: number,
}

-- Everything the service needs from the running game, so a spec can stand in.
export type Environment = {
	findPlayer: (userId: number) -> Player?,
	isNear: (first: Player, second: Player) -> boolean,
	now: () -> number,
	sendView: (player: Player, view: TradeView?) -> (),
	sendNotice: (player: Player, text: string) -> (),
	sendRequest: (player: Player, from: Player) -> (),
	clearRequest: (player: Player) -> (),
	-- Writes the player's data to the store at once.
	saveNow: (player: Player) -> (),
}

local Module = {}

-- Both members of an open trade point at the same session.
const sessions: { [Player]: Session } = {}
-- Requests by the player they ask.
const requests: { [Player]: Request } = {}
const lastRequestAt: { [Player]: number } = {}

local function isNear(first: Player, second: Player): boolean
	const firstRoot = first.Character and first.Character:FindFirstChild("HumanoidRootPart")
	const secondRoot = second.Character and second.Character:FindFirstChild("HumanoidRootPart")
	if not firstRoot or not secondRoot then
		return false
	end
	return ((firstRoot :: BasePart).Position - (secondRoot :: BasePart).Position).Magnitude
		<= REQUEST_RANGE
end

local environment: Environment = {
	findPlayer = function(userId)
		return Players:GetPlayerByUserId(userId)
	end,
	isNear = isNear,
	now = function()
		return workspace:GetServerTimeNow()
	end,
	sendView = function(player, view)
		TradeNetwork.Updated:FireClient(player, view)
	end,
	sendNotice = function(player, text)
		TradeNetwork.Notice:FireClient(player, text)
	end,
	sendRequest = function(player, from)
		TradeNetwork.RequestReceived:FireClient(player, from.UserId, from.DisplayName)
	end,
	clearRequest = function(player)
		TradeNetwork.RequestCleared:FireClient(player)
	end,
	saveNow = function(player)
		DataServerService:SaveNow(player)
	end,
}

-- Swaps in another environment. Only a spec does this.
function Module:SetEnvironment(replacement: Environment)
	environment = replacement
end

local function dataOf(player: Player): PlayerData?
	return DataSharedService:GetData(player.UserId)
end

local function partnerOf(session: Session, player: Player): Player
	return if session.Members[1] == player then session.Members[2] else session.Members[1]
end

local function toItemViews(data: PlayerData?, offer: Offer): { ItemView }
	const views: { ItemView } = {}
	if not data then
		return views
	end
	for _, id in offer.Kittens do
		const kitten = data.Kittens[id]
		if kitten then
			table.insert(views, {
				Id = id,
				Kind = "Kitten",
				BreedId = kitten.BreedId,
				IsFluffier = kitten.IsFluffier == true,
			})
		end
	end
	for _, id in offer.Eggs do
		const egg = data.Eggs[id]
		if egg then
			table.insert(views, { Id = id, Kind = "Egg", Tier = egg.Tier })
		end
	end
	return views
end

local function buildView(session: Session, viewer: Player): TradeView
	const partner = partnerOf(session, viewer)
	return {
		PartnerUserId = partner.UserId,
		PartnerName = partner.DisplayName,
		Mine = toItemViews(dataOf(viewer), session.Offers[viewer]),
		Theirs = toItemViews(dataOf(partner), session.Offers[partner]),
		MineAccepted = session.Accepted[viewer] == true,
		TheirsAccepted = session.Accepted[partner] == true,
		CountdownEndsAt = session.CountdownEndsAt,
	}
end

local function broadcast(session: Session)
	for _, member in session.Members do
		environment.sendView(member, buildView(session, member))
	end
end

-- Closes the trade for both players, telling each what happened.
local function endSession(session: Session, notices: { [Player]: string }?)
	for _, member in session.Members do
		sessions[member] = nil
		environment.sendView(member, nil)
		const text = notices and notices[member]
		if text then
			environment.sendNotice(member, text)
		end
	end
end

-- Locking in or changing the offer starts the wait over.
local function clearAcceptances(session: Session)
	session.Accepted = {}
	session.CountdownEndsAt = nil
end

local function holdingsOf(data: PlayerData): TradeRules.Holdings
	return { Kittens = data.Kittens, Eggs = data.Eggs }
end

--[[
	Why the trade can't go through right now, or nil when it can: a missing
	item, a busy kitten, or a side with no room for what it would get.
]]
local function findBlock(session: Session): string?
	const limits: TradeRules.Limits = {
		MaxKittens = KittenServerService.MAX_KITTENS,
		MaxEggs = EggCatalog.MAX_EGGS,
	}
	for _, member in session.Members do
		const partner = partnerOf(session, member)
		const data, partnerData = dataOf(member), dataOf(partner)
		if not data or not partnerData then
			return "A player's data isn't ready."
		end
		const offer = session.Offers[member]
		const problem = TradeRules.findProblem(holdingsOf(data), offer)
		if problem then
			return `{member.DisplayName}'s offer changed: {problem}.`
		end
		if not TradeRules.hasRoom(holdingsOf(data), offer, session.Offers[partner], limits) then
			return `{member.DisplayName} doesn't have room for all of that.`
		end
	end
	return nil
end

-- New items for the receiver, with ids from the receiver's own counter.
local function copyForReceiver(receiver: Player, giver: PlayerData, offer: Offer)
	const kittens: { Kitten } = {}
	const eggs: { Egg } = {}
	for _, id in offer.Kittens do
		const source = giver.Kittens[id] :: Kitten
		-- Cosmetics stay behind with the giver's wardrobe; the fur style goes along.
		table.insert(kittens, {
			Id = DataSharedService:TakeNextId(receiver.UserId) :: string,
			BreedId = source.BreedId,
			Job = "Resting",
			Fur = source.Fur,
			IsFluffier = source.IsFluffier,
		})
	end
	for _, id in offer.Eggs do
		const source = giver.Eggs[id] :: Egg
		table.insert(eggs, {
			Id = DataSharedService:TakeNextId(receiver.UserId) :: string,
			Tier = source.Tier,
		})
	end
	return { Kittens = kittens, Eggs = eggs }
end

local function applyTrade(
	player: Player,
	giving: Offer,
	got: { Kittens: { Kitten }, Eggs: { Egg } }
)
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Kittens = table.clone(current.Kittens)
		nextData.Eggs = table.clone(current.Eggs)
		for _, id in giving.Kittens do
			nextData.Kittens[id] = nil
		end
		for _, id in giving.Eggs do
			nextData.Eggs[id] = nil
		end
		for _, kitten in got.Kittens do
			nextData.Kittens[kitten.Id] = kitten
		end
		for _, egg in got.Eggs do
			nextData.Eggs[egg.Id] = egg
		end
		return nextData
	end)
end

--[[
	Checks everything again and moves the items. Nothing here yields, so
	neither side can change between the check and the move.
]]
local function execute(session: Session)
	const block = findBlock(session)
	if block then
		const text = `The trade was cancelled. {block}`
		endSession(session, { [session.Members[1]] = text, [session.Members[2]] = text })
		return
	end
	const first, second = session.Members[1], session.Members[2]
	const firstData, secondData = dataOf(first) :: PlayerData, dataOf(second) :: PlayerData
	const firstGives, secondGives = session.Offers[first], session.Offers[second]

	const firstGets = copyForReceiver(first, secondData, secondGives)
	const secondGets = copyForReceiver(second, firstData, firstGives)
	applyTrade(first, firstGives, firstGets)
	applyTrade(second, secondGives, secondGets)
	-- Both profiles are written back to back, so a crash can't leave one side
	-- holding the items the other gave away for long.
	environment.saveNow(first)
	environment.saveNow(second)

	endSession(session, {
		[first] = "Trade complete!",
		[second] = "Trade complete!",
	})
end

local function newOffer(): Offer
	return { Kittens = {}, Eggs = {} }
end

local function findOutgoing(player: Player): Player?
	for target, request in requests do
		if request.From == player then
			return target
		end
	end
	return nil
end

local function clearRequestFor(target: Player)
	if requests[target] then
		requests[target] = nil
		environment.clearRequest(target)
	end
end

local function isBusy(player: Player): boolean
	return sessions[player] ~= nil or requests[player] ~= nil or findOutgoing(player) ~= nil
end

--[[
	Asks another player to trade. Returns false, doing nothing, when the other
	player isn't there, is far away, either player is already trading or has a
	request open, or the asker is sending requests too fast.
]]
function Module:RequestTrade(player: Player, targetUserId: unknown): boolean
	if typeof(targetUserId) ~= "number" then
		return false
	end
	const target = environment.findPlayer(targetUserId)
	if not target or target == player or not dataOf(player) or not dataOf(target) then
		return false
	end
	const now = environment.now()
	const last = lastRequestAt[player]
	if last and now - last < REQUEST_COOLDOWN then
		return false
	end
	if isBusy(player) or not environment.isNear(player, target) then
		return false
	end
	if isBusy(target) then
		environment.sendNotice(player, `{target.DisplayName} is busy right now.`)
		return false
	end
	lastRequestAt[player] = now
	requests[target] = { From = player, ExpiresAt = now + TradeRules.REQUEST_SECONDS }
	environment.sendRequest(target, player)
	environment.sendNotice(player, `Trade request sent to {target.DisplayName}.`)
	return true
end

--[[
	Answers the request from this player. Accepting opens a trade for both;
	declining tells the asker. Returns false when there is no such request,
		telling an accepting player it ran out.
]]
function Module:RespondToRequest(player: Player, fromUserId: unknown, accept: unknown): boolean
	if typeof(fromUserId) ~= "number" or typeof(accept) ~= "boolean" then
		return false
	end
	const request = requests[player]
	if not request or request.From.UserId ~= fromUserId then
		if accept then
			environment.sendNotice(player, "That trade request ran out.")
		end
		return false
	end
	const asker = request.From
	clearRequestFor(player)
	if not accept then
		environment.sendNotice(asker, `{player.DisplayName} said no to trading.`)
		return true
	end
	if sessions[asker] or sessions[player] or not dataOf(asker) or not dataOf(player) then
		environment.sendNotice(asker, `{player.DisplayName} can't trade right now.`)
		return false
	end
	const session: Session = {
		Members = { asker, player },
		Offers = { [asker] = newOffer(), [player] = newOffer() },
		Accepted = {},
		CountdownEndsAt = nil,
	}
	sessions[asker] = session
	sessions[player] = session
	broadcast(session)
	return true
end

--[[
	Replaces what the player offers. Returns false, changing nothing, when
	they aren't trading, the lists are malformed, or an item isn't theirs to
	give. A change takes back both players' acceptance.
]]
function Module:SetOffer(player: Player, kittenIds: unknown, eggIds: unknown): boolean
	const session = sessions[player]
	const data = dataOf(player)
	const offer = TradeRules.toOffer(kittenIds, eggIds)
	if not session or not data or not offer then
		return false
	end
	if TradeRules.findProblem(holdingsOf(data), offer) then
		return false
	end
	session.Offers[player] = offer
	clearAcceptances(session)
	broadcast(session)
	return true
end

--[[
	Locks in the player's yes, or takes it back. When both have said yes the
	countdown starts. Returns false when the player isn't trading, nothing is
	being traded, or the trade couldn't go through as it stands.
]]
function Module:SetAccepted(player: Player, isAccepted: unknown): boolean
	const session = sessions[player]
	if not session or typeof(isAccepted) ~= "boolean" then
		return false
	end
	if not isAccepted then
		session.Accepted[player] = nil
		session.CountdownEndsAt = nil
		broadcast(session)
		return true
	end
	if session.Accepted[player] then
		return true
	end
	const partner = partnerOf(session, player)
	if
		TradeRules.isEmpty(session.Offers[player]) and TradeRules.isEmpty(session.Offers[partner])
	then
		environment.sendNotice(player, "Add something to trade first.")
		return false
	end
	const block = findBlock(session)
	if block then
		environment.sendNotice(player, block)
		return false
	end
	session.Accepted[player] = true
	if session.Accepted[partner] then
		session.CountdownEndsAt = environment.now() + TradeRules.COUNTDOWN_SECONDS
	end
	broadcast(session)
	return true
end

--[[
	Leaves the player's open trade, telling the other player, or withdraws
	the request they sent. Returns false when they have neither.
]]
function Module:Cancel(player: Player): boolean
	const session = sessions[player]
	if session then
		endSession(session, {
			[partnerOf(session, player)] = `{player.DisplayName} cancelled the trade.`,
		})
		return true
	end
	const target = findOutgoing(player)
	if target then
		clearRequestFor(target)
		return true
	end
	return false
end

-- Drops everything a leaving player was part of.
function Module:OnPlayerLeft(player: Player)
	Module:Cancel(player)
	clearRequestFor(player)
	lastRequestAt[player] = nil
end

--[[
	Finishes the trades whose countdown is over and drops requests nobody
	answered. Runs on a timer; a spec calls it with the time it wants.
]]
function Module:StepAt(now: number)
	const due: { Session } = {}
	for _, session in sessions do
		const endsAt = session.CountdownEndsAt
		if endsAt and now >= endsAt and not table.find(due, session) then
			table.insert(due, session)
		end
	end
	for _, session in due do
		execute(session)
	end
	for target, request in requests do
		if now >= request.ExpiresAt then
			clearRequestFor(target)
			environment.sendNotice(request.From, `{target.DisplayName} didn't answer.`)
			environment.sendNotice(target, `{request.From.DisplayName}'s trade request ran out.`)
		end
	end
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	TradeNetwork.RequestTrade.OnServerInvoke = function(player, targetUserId)
		return Module:RequestTrade(player, targetUserId)
	end
	TradeNetwork.RespondToRequest.OnServerInvoke = function(player, fromUserId, accept)
		return Module:RespondToRequest(player, fromUserId, accept)
	end
	TradeNetwork.SetOffer.OnServerInvoke = function(player, kittenIds, eggIds)
		return Module:SetOffer(player, kittenIds, eggIds)
	end
	TradeNetwork.SetAccepted.OnServerInvoke = function(player, isAccepted)
		return Module:SetAccepted(player, isAccepted)
	end
	TradeNetwork.Cancel.OnServerInvoke = function(player)
		return Module:Cancel(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		Module:OnPlayerLeft(player)
	end)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			task.wait(STEP_INTERVAL)
			Module:StepAt(environment.now())
		end
	end)
end

return Module

--!strict

const RunService = game:GetService("RunService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const TradeNetwork = require("./TradeNetwork")
const TradeTypes = require("./TradeTypes")

-- Seconds a notice stays up.
const NOTICE_SECONDS = 4

type TradeView = TradeTypes.TradeView

export type Request = {
	UserId: number,
	Name: string,
}

export type Notice = {
	Text: string,
}

local Module = {}

-- The player's open trade, or nil.
const getTrade, setTrade = Charm.signal(nil :: TradeView?)
-- Another player's request waiting for an answer, or nil.
const getRequest, setRequest = Charm.signal(nil :: Request?)
-- The latest thing the server told the player, shown for a few seconds.
const getNotice, setNotice = Charm.signal(nil :: Notice?)

Module.getTrade = getTrade
Module.getRequest = getRequest
Module.getNotice = getNotice

-- A refused or failed request changes nothing; the next update from the
-- server shows the true state.
local function invoke(remote: RemoteFunction, ...: any)
	const arguments = table.pack(...)
	task.spawn(function()
		pcall(function()
			remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
		end)
	end)
end

function Module:RequestTrade(userId: number)
	invoke(TradeNetwork.RequestTrade, userId)
end

function Module:RespondToRequest(accept: boolean)
	const request = getRequest()
	if not request then
		return
	end
	setRequest(nil)
	invoke(TradeNetwork.RespondToRequest, request.UserId, accept)
end

function Module:SetOffer(kittenIds: { string }, eggIds: { string })
	invoke(TradeNetwork.SetOffer, kittenIds, eggIds)
end

function Module:SetAccepted(isAccepted: boolean)
	invoke(TradeNetwork.SetAccepted, isAccepted)
end

function Module:Cancel()
	invoke(TradeNetwork.Cancel)
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	TradeNetwork.Updated.OnClientEvent:Connect(function(view)
		setTrade(view)
	end)
	TradeNetwork.RequestReceived.OnClientEvent:Connect(function(userId, name)
		if typeof(userId) == "number" and typeof(name) == "string" then
			setRequest({ UserId = userId, Name = name })
		end
	end)
	TradeNetwork.RequestCleared.OnClientEvent:Connect(function()
		setRequest(nil)
	end)
	TradeNetwork.Notice.OnClientEvent:Connect(function(text)
		if typeof(text) ~= "string" then
			return
		end
		const notice: Notice = { Text = text }
		setNotice(notice)
		task.delay(NOTICE_SECONDS, function()
			if getNotice() == notice then
				setNotice(nil)
			end
		end)
	end)
end

return Module

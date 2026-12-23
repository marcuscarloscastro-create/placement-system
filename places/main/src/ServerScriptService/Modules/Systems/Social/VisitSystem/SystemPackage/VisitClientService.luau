--!strict

const RunService = game:GetService("RunService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const ReplicationClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ReplicationSystem/SystemPackage/ReplicationClientService"
)
const VisitNetwork = require("./VisitNetwork")
const VisitSharedService = require("./VisitSharedService")
const VisitTypes = require("./VisitTypes")

-- Seconds a notice stays up.
const NOTICE_SECONDS = 4

export type Notice = {
	Text: string,
}

local Module = setmetatable({}, VisitSharedService)

-- The latest thing worth telling the player, shown for a few seconds.
const getNotice, setNotice = Charm.signal(nil :: Notice?)

Module.getNotice = getNotice

local function say(text: string)
	const notice: Notice = { Text = text }
	setNotice(notice)
	task.delay(NOTICE_SECONDS, function()
		if getNotice() == notice then
			setNotice(nil)
		end
	end)
end

local function getHeartText(result: VisitTypes.HeartResult, ownerName: string): string
	if result == "Given" then
		return `You left a Heart on {ownerName}'s cafe!`
	elseif result == "OwnCafe" then
		return "You can't leave a Heart on your own cafe."
	elseif result == "AlreadyGave" then
		return `You already left a Heart on {ownerName}'s cafe today.`
	end
	return "That cafe isn't open right now."
end

function Module:VisitPlayer(ownerUserId: number)
	task.spawn(function()
		-- A refused or failed request changes nothing.
		pcall(function()
			VisitNetwork.VisitPlayer:InvokeServer(ownerUserId)
		end)
	end)
end

function Module:GiveHeart(ownerUserId: number)
	task.spawn(function()
		const ok, result = pcall(function()
			return VisitNetwork.GiveHeart:InvokeServer(ownerUserId)
		end)
		if not ok then
			return
		end
		const owner = Module.getBoard()[tostring(ownerUserId)]
		say(getHeartText(result, if owner then owner.Name else "this"))
	end)
end

function Module:PetKitten(ownerUserId: number, kittenId: string)
	task.spawn(function()
		pcall(function()
			VisitNetwork.PetKitten:InvokeServer(ownerUserId, kittenId)
		end)
	end)
end

function Module:Init()
	ReplicationClientService:Receive({ VisitBoard = Module._setBoard })
	if not RunService:IsRunning() then
		return
	end
	VisitNetwork.Notice.OnClientEvent:Connect(function(text)
		if typeof(text) == "string" then
			say(text)
		end
	end)
end

return Module

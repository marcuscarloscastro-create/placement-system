--!strict

const RunService = game:GetService("RunService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const TutorialNetwork = require("./TutorialNetwork")

-- Seconds the finishing message stays up.
const FINISHED_SECONDS = 7

export type Finished = {
	Rewarded: boolean,
}

local Module = {}

-- How the tutorial just ended, shown for a few seconds, or nil.
const getFinished, setFinished = Charm.signal(nil :: Finished?)

Module.getFinished = getFinished

function Module:Skip()
	TutorialNetwork.Skip:FireServer()
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	TutorialNetwork.Finished.OnClientEvent:Connect(function(rewarded: unknown)
		const finished: Finished = { Rewarded = rewarded == true }
		setFinished(finished)
		task.delay(FINISHED_SECONDS, function()
			if getFinished() == finished then
				setFinished(nil)
			end
		end)
	end)
end

return Module

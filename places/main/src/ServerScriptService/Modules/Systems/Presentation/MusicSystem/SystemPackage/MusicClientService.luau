--!strict

const RunService = game:GetService("RunService")
const SoundService = game:GetService("SoundService")

const DataClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataClientService"
)
const MusicCatalog = require("./MusicCatalog")

local Module = {}

local music: Sound? = nil
local trackIndex = 1

local function playTrack(index: number)
	const sound = music
	if not sound then
		return
	end
	trackIndex = (index - 1) % #MusicCatalog.Tracks + 1
	sound.SoundId = MusicCatalog.Tracks[trackIndex]
	sound:Play()
end

-- Fades toward the volume the player wants, and pauses once it is silent.
local function step(deltaTime: number)
	const sound = music
	if not sound then
		return
	end
	const data = DataClientService.getMyData()
	-- Wait for the saved setting, so a muted player never hears a blip.
	const target = if data and not data.MusicMuted then MusicCatalog.VOLUME else 0
	const change = MusicCatalog.FADE_RATE * deltaTime
	sound.Volume = if sound.Volume < target
		then math.min(sound.Volume + change, target)
		else math.max(sound.Volume - change, target)

	if sound.Volume > 0 and not sound.IsPlaying then
		sound:Resume()
	elseif sound.Volume <= 0 and sound.IsPlaying then
		sound:Pause()
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const sound = Instance.new("Sound")
	sound.Name = "LofiMusic"
	sound.Volume = 0
	sound.Parent = SoundService
	music = sound

	sound.Ended:Connect(function()
		playTrack(trackIndex + 1)
	end)
	-- A different track first each visit.
	playTrack(math.random(1, #MusicCatalog.Tracks))
	RunService.Heartbeat:Connect(step)
end

return Module

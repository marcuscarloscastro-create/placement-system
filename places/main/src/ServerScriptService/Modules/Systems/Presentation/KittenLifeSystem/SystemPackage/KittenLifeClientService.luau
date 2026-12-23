--!strict

const CollectionService = game:GetService("CollectionService")
const ContentProvider = game:GetService("ContentProvider")
const Debris = game:GetService("Debris")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const SoundService = game:GetService("SoundService")

const KittenLifeCatalog = require("./KittenLifeCatalog")
const KittenLifeRules = require("./KittenLifeRules")

type Blink = {
	StartedAt: number,
	RestSizes: { [BasePart]: Vector3 },
	StartScale: number,
	RestTransparencies: { [BasePart]: number },
}

type Tracked = {
	Model: Model,
	-- Where the kitten is, and where its sounds come from.
	Anchor: BasePart,
	-- The parts that change size during a blink, and how.
	Pieces: { BasePart },
	-- Eye highlights, hidden while the eyes are shut so they don't float.
	Highlights: { BasePart },
	-- Whether the pieces are painted eyes (they close) or the head itself
	-- (it squashes), since models are built either way.
	ClosesEyes: boolean,
	NextBlinkAt: number,
	NextMeowAt: number,
	Blink: Blink?,
}

-- The parts of a model's eyes that close, by name. The nose stays.
const EYE_PART_NAMES = { Iris = true, Pupil = true, Liner = true }
const HIGHLIGHT_PART_NAMES = { Glint = true, Spark = true }

-- How quickly the purr fades in and out, in volume per second.
const PURR_FADE_RATE = 0.6
const MEOW_SECONDS_TO_LIVE = 4

local Module = {}

const tracked: { [Model]: Tracked? } = {}
const random = Random.new()
local lastMeowAt = -math.huge
local purr: Sound? = nil
local purrModel: Model? = nil
-- The purr plays from this part, which follows the purring kitten, so the
-- sound outlives any one kitten model.
local purrEmitter: BasePart? = nil

local function findPieces(model: Model): ({ BasePart }, { BasePart }, boolean)
	const eyes = {}
	const highlights = {}
	const expression = model:FindFirstChild("Expression", true)
	if expression then
		for _, part in expression:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end
			if EYE_PART_NAMES[part.Name] then
				table.insert(eyes, part)
			elseif HIGHLIGHT_PART_NAMES[part.Name] then
				table.insert(highlights, part)
			end
		end
	end
	if #eyes > 0 then
		return eyes, highlights, true
	end
	const head = model:FindFirstChild("Head", true)
	return if head and head:IsA("BasePart") then { head } else {}, {}, false
end

local function track(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	const pieces, highlights, closesEyes = findPieces(instance)
	const head = instance:FindFirstChild("head_geom", true) or pieces[1]
	const anchor = if head and head:IsA("BasePart")
		then head
		else instance:FindFirstChildWhichIsA("BasePart", true)
	if not anchor then
		return
	end
	const now = os.clock()
	tracked[instance] = {
		Model = instance,
		Anchor = anchor,
		Pieces = pieces,
		Highlights = highlights,
		ClosesEyes = closesEyes,
		-- Spread out, so kittens that appear together don't blink together.
		NextBlinkAt = now + KittenLifeRules.getBlinkDelay(random:NextNumber()),
		NextMeowAt = now + KittenLifeRules.getMeowDelay(random:NextNumber()),
	}
end

local function untrack(instance: Instance)
	if instance:IsA("Model") then
		tracked[instance] = nil
		if purrModel == instance then
			purrModel = nil
		end
	end
end

local function meow(kitten: Tracked)
	const ids = KittenLifeCatalog.MeowIds
	const sound = Instance.new("Sound")
	sound.SoundId = ids[random:NextInteger(1, #ids)]
	sound.Volume = KittenLifeCatalog.MEOW_VOLUME
	-- Kittens squeak higher than the clip, and no two meows sound alike.
	sound.PlaybackSpeed = random:NextNumber(1, 1.35)
	sound.RollOffMaxDistance = KittenLifeCatalog.MEOW_RANGE
	sound.Parent = kitten.Anchor
	sound:Play()
	Debris:AddItem(sound, MEOW_SECONDS_TO_LIVE)
end

local function updateBlink(kitten: Tracked, now: number, focus: Vector3)
	const blink = kitten.Blink
	if not blink then
		if
			#kitten.Pieces > 0
			and now >= kitten.NextBlinkAt
			and (kitten.Anchor.Position - focus).Magnitude <= KittenLifeCatalog.BLINK_RANGE
		then
			const restSizes = {}
			for _, part in kitten.Pieces do
				restSizes[part] = part.Size
			end
			const restTransparencies = {}
			for _, part in kitten.Highlights do
				restTransparencies[part] = part.Transparency
				part.Transparency = 1
			end
			kitten.Blink = {
				StartedAt = now,
				RestSizes = restSizes,
				StartScale = kitten.Model:GetScale(),
				RestTransparencies = restTransparencies,
			}
		end
		return
	end
	-- A model resized mid-blink (a merge makes it bigger) keeps its new size.
	const ratio = kitten.Model:GetScale() / blink.StartScale
	const progress = (now - blink.StartedAt) / KittenLifeRules.BLINK_SECONDS
	const isDone = progress >= 1
	const scale = if kitten.ClosesEyes
		then KittenLifeRules.getEyeScale(progress)
		else KittenLifeRules.getBlinkScale(progress)
	for part, restSize in blink.RestSizes do
		part.Size = if isDone then restSize * ratio else restSize * ratio * scale
	end
	if isDone then
		for part, transparency in blink.RestTransparencies do
			part.Transparency = transparency
		end
		kitten.Blink = nil
		kitten.NextBlinkAt = now + KittenLifeRules.getBlinkDelay(random:NextNumber())
	end
end

-- The idle kitten closest to the player's character, if one is close enough.
local function findPurrer(): Model?
	const character = Players.LocalPlayer.Character
	const root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil
	end
	local best: Model? = nil
	local bestDistance = KittenLifeCatalog.PURR_RANGE
	for model, kitten in tracked do
		if kitten and model:GetAttribute(KittenLifeCatalog.IDLE_ATTRIBUTE) == true then
			const distance = (kitten.Anchor.Position - root.Position).Magnitude
			if distance <= bestDistance then
				best = model
				bestDistance = distance
			end
		end
	end
	return best
end

local function updatePurr(deltaTime: number)
	const sound = purr
	const emitter = purrEmitter
	if not sound or not emitter then
		return
	end
	const wanted = findPurrer()
	-- Fade out before moving to another kitten, so the purr never jumps.
	if wanted ~= purrModel and sound.Volume <= 0.005 then
		purrModel = wanted
	end
	const kitten = if purrModel then tracked[purrModel] else nil
	if kitten then
		emitter.CFrame = kitten.Anchor.CFrame
	end
	const target = if wanted ~= nil and wanted == purrModel
		then KittenLifeCatalog.PURR_VOLUME
		else 0
	const step = PURR_FADE_RATE * deltaTime
	sound.Volume = if sound.Volume < target
		then math.min(sound.Volume + step, target)
		else math.max(sound.Volume - step, target)
	if sound.Volume > 0 and not sound.IsPlaying then
		sound:Play()
	elseif sound.Volume <= 0 and sound.IsPlaying then
		sound:Pause()
	end
end

local function step(deltaTime: number)
	const camera = workspace.CurrentCamera
	if not camera then
		return
	end
	const focus = camera.CFrame.Position
	const now = os.clock()
	for _, kitten in tracked do
		if not kitten then
			continue
		end
		updateBlink(kitten, now, focus)
		if now >= kitten.NextMeowAt then
			kitten.NextMeowAt = now + KittenLifeRules.getMeowDelay(random:NextNumber())
			const distance = (kitten.Anchor.Position - focus).Magnitude
			if KittenLifeRules.canMeow(now, lastMeowAt, distance, KittenLifeCatalog.MEOW_RANGE) then
				lastMeowAt = now
				meow(kitten)
			end
		end
	end
	updatePurr(deltaTime)
end

-- Keeps every sound loaded for as long as the game runs, so each starts at once.
local function cacheSounds()
	const folder = Instance.new("Folder")
	folder.Name = "KittenLifeSounds"
	folder.Parent = SoundService

	const sounds: { Instance } = {}
	for _, id in KittenLifeCatalog.MeowIds do
		const sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Parent = folder
		table.insert(sounds, sound)
	end

	const loop = Instance.new("Sound")
	loop.Name = "Purr"
	loop.SoundId = KittenLifeCatalog.PurrId
	loop.Looped = true
	loop.Volume = 0
	loop.RollOffMaxDistance = KittenLifeCatalog.PURR_RANGE * 2
	table.insert(sounds, loop)

	const emitter = Instance.new("Part")
	emitter.Name = "KittenPurrEmitter"
	emitter.Anchored = true
	emitter.CanCollide = false
	emitter.CanQuery = false
	emitter.CanTouch = false
	emitter.Transparency = 1
	emitter.Size = Vector3.one
	emitter.Parent = workspace
	loop.Parent = emitter
	purr = loop
	purrEmitter = emitter

	task.spawn(function()
		ContentProvider:PreloadAsync(sounds)
	end)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	cacheSounds()
	for _, instance in CollectionService:GetTagged(KittenLifeCatalog.KITTEN_TAG) do
		track(instance)
	end
	CollectionService:GetInstanceAddedSignal(KittenLifeCatalog.KITTEN_TAG):Connect(track)
	CollectionService:GetInstanceRemovedSignal(KittenLifeCatalog.KITTEN_TAG):Connect(untrack)
	RunService.Heartbeat:Connect(step)
end

return Module

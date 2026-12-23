--!strict

const CollectionService = game:GetService("CollectionService")
const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const DailyRewardRules = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardRules"
)
const DataClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataClientService"
)
const KittenLifeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/KittenLifeSystem/SystemPackage/KittenLifeCatalog"
)
const PlotClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotClientService"
)
const VisitClientService = require(
	"@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitClientService"
)
const VisitNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitNetwork"
)

const HEART_PROMPT_NAME = "VisitHeartPrompt"
const PET_PROMPT_NAME = "VisitPetPrompt"
-- How often the cafe doors' prompts are brought up to date.
const SCAN_SECONDS = 0.5
const HEART_GLYPH = "♥"
const HEART_COLOR = Color3.fromRGB(246, 112, 150)
const HEART_SECONDS = 1.4
const HEART_RISE = 3
const PET_MEOW_VOLUME = 0.3

local Module = {}

-- The part a kitten's prompt and effects attach to: its head, as the kitten's
-- sounds do.
local function findAnchor(model: Model): BasePart?
	const head = model:FindFirstChild("head_geom", true)
	if head and head:IsA("BasePart") then
		return head
	end
	return model:FindFirstChildWhichIsA("BasePart", true)
end

local function addPetPrompt(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	const ownerUserId = instance:GetAttribute("CafeOwnerId")
	const kittenId = instance:GetAttribute("CafeKittenId")
	const anchor = findAnchor(instance)
	-- Only kittens working in a cafe have an owner; a follower has none.
	if typeof(ownerUserId) ~= "number" or typeof(kittenId) ~= "string" or not anchor then
		return
	end
	const prompt = Instance.new("ProximityPrompt")
	prompt.Name = PET_PROMPT_NAME
	prompt.ActionText = "Pet"
	prompt.ObjectText = "Kitten"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	-- Visitors pet kittens; owners already have theirs to cuddle.
	prompt.Enabled = ownerUserId ~= Players.LocalPlayer.UserId
	prompt.Triggered:Connect(function()
		VisitClientService:PetKitten(ownerUserId, kittenId)
	end)
	prompt.Parent = anchor
end

local function createHeartPrompt(door: BasePart, plotNumber: number): ProximityPrompt
	const prompt = Instance.new("ProximityPrompt")
	prompt.Name = HEART_PROMPT_NAME
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		const owner = PlotClientService.getOwners()[tostring(plotNumber)]
		if owner then
			VisitClientService:GiveHeart(owner.UserId)
		end
	end)
	prompt.Parent = door
	return prompt
end

-- Keeps a "Leave a Heart" prompt on each plot's door, shown only on a cafe
-- somebody else owns.
local function updateHeartPrompts()
	const me = Players.LocalPlayer.UserId
	const owners = PlotClientService.getOwners()
	const data = DataClientService.getMyData()
	const today = DailyRewardRules.getDay(workspace:GetServerTimeNow())
	for plotNumber, plot in PlotClientService:GetPlotModels() do
		const door = plot:FindFirstChild("CafeDoor")
		if not door or not door:IsA("BasePart") then
			continue
		end
		const existing = door:FindFirstChild(HEART_PROMPT_NAME)
		const prompt = if existing and existing:IsA("ProximityPrompt")
			then existing
			else createHeartPrompt(door, plotNumber)

		const owner = owners[tostring(plotNumber)]
		const hasGivenToday = owner ~= nil
			and data ~= nil
			and (data.HeartsGiven[tostring(owner.UserId)] or -1) >= today
		prompt.Enabled = owner ~= nil and owner.UserId ~= me
		prompt.ObjectText = if owner then `{owner.Name}'s Cafe` else ""
		prompt.ActionText = if hasGivenToday then "Heart given today" else "Leave a Heart"
	end
end

local function playPetEffect(anchor: BasePart)
	const sound = Instance.new("Sound")
	const meowIds = KittenLifeCatalog.MeowIds
	sound.SoundId = meowIds[math.random(1, #meowIds)]
	sound.Volume = PET_MEOW_VOLUME
	sound.PlaybackSpeed = 1.25
	sound.RollOffMaxDistance = KittenLifeCatalog.MEOW_RANGE
	sound.Parent = anchor
	sound:Play()
	Debris:AddItem(sound, 4)

	const gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(64, 64)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 80
	gui.Adornee = anchor
	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = HEART_COLOR
	label.TextStrokeColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Text = HEART_GLYPH
	label.Parent = gui
	gui.Parent = anchor

	const info = TweenInfo.new(HEART_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	-- Players who ask for less motion see the heart fade in place.
	if not GuiService.ReducedMotionEnabled then
		TweenService:Create(gui, info, {
			StudsOffsetWorldSpace = Vector3.new(0, 1.5 + HEART_RISE, 0),
		}):Play()
	end
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(gui, HEART_SECONDS)
end

local function showPetted(ownerUserId: unknown, kittenId: unknown)
	for _, instance in CollectionService:GetTagged(KittenLifeCatalog.KITTEN_TAG) do
		if
			instance:IsA("Model")
			and instance:GetAttribute("CafeOwnerId") == ownerUserId
			and instance:GetAttribute("CafeKittenId") == kittenId
		then
			const anchor = findAnchor(instance)
			if anchor then
				playPetEffect(anchor)
			end
			return
		end
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	for _, instance in CollectionService:GetTagged(KittenLifeCatalog.KITTEN_TAG) do
		addPetPrompt(instance)
	end
	CollectionService:GetInstanceAddedSignal(KittenLifeCatalog.KITTEN_TAG):Connect(addPetPrompt)
	VisitNetwork.Petted.OnClientEvent:Connect(showPetted)
	task.spawn(function()
		while true do
			updateHeartPrompts()
			task.wait(SCAN_SECONDS)
		end
	end)
end

return Module

--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CompanionRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CompanionSystem/SystemPackage/CompanionRules"
)
const KittenAccessories = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/KittenAccessories"
)
const FluffierLook = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/FluffierLook"
)
const KittenLifeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/KittenLifeSystem/SystemPackage/KittenLifeCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const ModelAssetSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ModelAssetSystem/SystemPackage/ModelAssetSharedService"
)
const RainbowClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/RainbowClientService"
)

-- The attributes the server puts on a player that has a follower.
const BREED_ATTRIBUTE = "FollowBreedId"
const FUR_ATTRIBUTE = "FollowFur"
const FLUFFIER_ATTRIBUTE = "FollowFluffier"
const LOOK_ATTRIBUTE = "FollowLook"

-- What a bench seat carries, set by the server: where a follower sits beside
-- its owner.
const SEAT_ATTRIBUTE = "BenchSeat"
const MATE_SPOT_ATTRIBUTE = "BenchMateSpot"

const LEASH_COLOR = Color3.fromRGB(235, 87, 87)
const LEASH_WIDTH = 0.14
-- Studs above the kitten's feet where the leash clips on, at its collar.
const COLLAR_HEIGHT = 1.2
const GRIP_ATTACHMENT = "RightGripAttachment"

const HOP_HEIGHT = 0.3
const HOPS_PER_SECOND = 3
-- How quickly the kitten turns to face where it goes (higher is quicker).
const TURN_RATE = 12
const GROUND_PROBE_UP = 6
const GROUND_PROBE_DOWN = 24
-- A character's root sits this far above the ground when there is no floor to
-- measure.
const ROOT_HEIGHT = 3

type Companion = {
	Model: Model,
	BreedId: string,
	LookKey: string,
	Position: Vector3,
	Rotation: CFrame,
	Phase: number,
	-- The invisible part the leash clips onto, while the kitten is on a leash.
	Collar: Part?,
}

local Module = {}

const companions: { [Player]: Companion? } = {}
local folder: Folder? = nil

local function prepareModel(template: Model): Model
	const model = template:Clone()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
	return model
end

local function getRoot(player: Player): BasePart?
	const character = player.Character
	const root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- The floor under a point, ignoring characters and the followers themselves.
local function groundAt(point: Vector3, fallbackHeight: number): Vector3
	const ignored: { Instance } = {}
	if folder then
		table.insert(ignored, folder)
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end
	const params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignored
	const result = workspace:Raycast(
		point + Vector3.new(0, GROUND_PROBE_UP, 0),
		Vector3.new(0, -(GROUND_PROBE_UP + GROUND_PROBE_DOWN), 0),
		params
	)
	return if result then result.Position else Vector3.new(point.X, fallbackHeight, point.Z)
end

local function removeLeash(companion: Companion)
	if companion.Collar then
		companion.Collar:Destroy()
		companion.Collar = nil
	end
end

local function destroyCompanionModel(companion: Companion)
	removeLeash(companion)
	companion.Model:Destroy()
end

local function destroyCompanion(player: Player)
	const companion = companions[player]
	if companion then
		destroyCompanionModel(companion)
		companions[player] = nil
	end
end

-- The attachment on the owner's hand a leash is held by.
local function findGrip(player: Player): Attachment?
	const character = player.Character
	const hand = character
		and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	const grip = hand and hand:FindFirstChild(GRIP_ATTACHMENT)
	return if grip and grip:IsA("Attachment") then grip else nil
end

-- Draws a leash from the owner's hand to the kitten's collar, or takes it away.
local function updateLeash(player: Player, companion: Companion, isLeashed: boolean)
	const grip = if isLeashed then findGrip(player) else nil
	if not grip then
		removeLeash(companion)
		return
	end
	local collar = companion.Collar
	if not collar then
		const made = Instance.new("Part")
		made.Name = "LeashCollar"
		made.Size = Vector3.one * 0.2
		made.Transparency = 1
		made.Anchored = true
		made.CanCollide = false
		made.CanQuery = false
		made.CanTouch = false
		made.CFrame = companion.Model:GetPivot() * CFrame.new(0, COLLAR_HEIGHT, 0)

		const end1 = Instance.new("Attachment")
		end1.Name = "CollarEnd"
		end1.Parent = made
		const beam = Instance.new("Beam")
		beam.Name = "Leash"
		beam.Attachment1 = end1
		beam.Color = ColorSequence.new(LEASH_COLOR)
		beam.Width0 = LEASH_WIDTH
		beam.Width1 = LEASH_WIDTH
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Parent = made

		made.Parent = companion.Model
		companion.Collar = made
		collar = made
	end
	-- A respawned owner has a new hand, so the beam is pointed at it every frame.
	const beam = (collar :: Part):FindFirstChild("Leash") :: Beam
	if beam.Attachment0 ~= grip then
		beam.Attachment0 = grip
	end
end

local function createCompanion(breedId: string, position: Vector3): Companion?
	const template = KittenModels.get(breedId) or KittenTypes.Models:GetChildren()[1]
	if not template or not folder then
		return nil
	end
	const model = prepareModel(template :: Model)
	model:PivotTo(CFrame.new(position))
	model.Parent = folder
	CollectionService:AddTag(model, KittenLifeCatalog.KITTEN_TAG)
	return {
		Model = model,
		BreedId = breedId,
		LookKey = "",
		Position = position,
		Rotation = CFrame.new(),
		Phase = math.random() * math.pi * 2,
		Collar = nil,
	}
end

local function wearLook(companion: Companion, look: string)
	if companion.LookKey == look then
		return
	end
	companion.LookKey = look
	KittenAccessories.clear(companion.Model)
	KittenAccessories.attach(companion.Model, CompanionRules.decodeLook(look))
end

local function updatePlayer(player: Player, deltaTime: number, now: number)
	const breedId = player:GetAttribute(BREED_ATTRIBUTE)
	if typeof(breedId) ~= "string" then
		destroyCompanion(player)
		return
	end
	const root = getRoot(player)
	if not root then
		return
	end

	-- Seated on a bench, the owner's follower hops up onto the other seat.
	const humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	const seat = humanoid and humanoid.SeatPart
	const mateSpot = if seat and seat:GetAttribute(SEAT_ATTRIBUTE) == true
		then seat:GetAttribute(MATE_SPOT_ATTRIBUTE)
		else nil
	const spot = if typeof(mateSpot) == "Vector3"
		then mateSpot
		else CompanionRules.getTarget(root.Position, root.CFrame.LookVector)
	const target = groundAt(spot, root.Position.Y - ROOT_HEIGHT)

	local companion = companions[player]
	if companion and companion.BreedId ~= breedId then
		destroyCompanion(player)
		companion = nil
	end
	if not companion then
		companion = createCompanion(breedId, target)
		if not companion then
			return
		end
		companions[player] = companion
	end
	const current = companion :: Companion

	const nextPosition, isMoving = CompanionRules.step(current.Position, target, deltaTime)
	const travel =
		Vector3.new(nextPosition.X - current.Position.X, 0, nextPosition.Z - current.Position.Z)
	-- Walking, it faces where it goes; sitting, it watches its owner.
	const toOwner =
		Vector3.new(root.Position.X - nextPosition.X, 0, root.Position.Z - nextPosition.Z)
	const heading = if isMoving and travel.Magnitude > 0 then travel else toOwner
	if heading.Magnitude > 0.01 then
		const wanted = CFrame.lookAt(Vector3.zero, heading)
		current.Rotation = current.Rotation:Lerp(wanted, 1 - math.exp(-TURN_RATE * deltaTime))
	end
	current.Position = nextPosition
	current.Model:SetAttribute(KittenLifeCatalog.IDLE_ATTRIBUTE, not isMoving)

	local lift = 0
	if isMoving then
		lift = math.abs(math.sin((now + current.Phase) * HOPS_PER_SECOND * math.pi)) * HOP_HEIGHT
	else
		-- A slow rise and fall reads as breathing, or purring, at rest.
		lift = (math.sin((now + current.Phase) * 2) + 1) * 0.03
	end
	current.Model:PivotTo(CFrame.new(nextPosition + Vector3.new(0, lift, 0)) * current.Rotation)
	updateLeash(player, current, CompanionRules.isInPark(root.Position))

	const look = player:GetAttribute(LOOK_ATTRIBUTE)
	wearLook(current, if typeof(look) == "string" then look else "")
	const fur = player:GetAttribute(FUR_ATTRIBUTE)
	RainbowClientService:SetStyle(current.Model, if typeof(fur) == "string" then fur else nil)
	FluffierLook.apply(current.Model, player:GetAttribute(FLUFFIER_ATTRIBUTE) == true)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const visuals = Instance.new("Folder")
	visuals.Name = "CompanionVisuals"
	visuals.Parent = workspace
	folder = visuals

	Players.PlayerRemoving:Connect(destroyCompanion)
	local modelRevision = ModelAssetSharedService.getRevision()
	RunService.Heartbeat:Connect(function(deltaTime)
		-- Real models replaced the templates, so rebuild every clone of them.
		const revision = ModelAssetSharedService.getRevision()
		if revision ~= modelRevision then
			modelRevision = revision
			for player in companions do
				destroyCompanion(player)
			end
		end
		const now = workspace:GetServerTimeNow()
		for _, player in Players:GetPlayers() do
			updatePlayer(player, deltaTime, now)
		end
	end)
end

return Module

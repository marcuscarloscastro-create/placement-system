--!strict

const CollectionService = game:GetService("CollectionService")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const EggCatalog = require("../SystemPackage/EggCatalog")
const EggTypes = require("../SystemPackage/EggTypes")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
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
const Theme = require("@game/ServerScriptService/Modules/Interface/Theme")

-- A podium model with a Tier attribute and a part named Stage, whose front
-- faces the viewer.
const PODIUM_TAG = "EggPodium"
-- Studs. Real models arrive at their own size, so each is fit to a height.
const EGG_HEIGHT = 2.2
const KITTEN_HEIGHT = 2.4
-- Each model turns in its own half of the stage, so its widest diagonal stays
-- inside this radius, in studs.
const SLOT_RADIUS = 1.15
-- The stage's right is the viewer's left, so the egg shows on the left.
const EGG_OFFSET = CFrame.new(1.15, 0, 0)
const KITTEN_OFFSET = CFrame.new(-1.15, 0, 0)
-- Radians a second.
const SPIN_SPEED = math.rad(35)
const LABEL_HEIGHT = 4.6
-- Studs; podiums stand 6 studs apart.
const LABEL_WIDTH = 5.4
const LABEL_DISTANCE = 90

type Rarity = KittenTypes.Rarity

-- Lift raises the pivot so the model's lowest point rests on the stage.
type Placed = {
	Model: Model,
	Lift: CFrame,
}

type Display = {
	Stage: BasePart,
	Folder: Folder,
	Egg: Placed?,
	Kitten: Placed?,
}

local Module = {}

const displays: { [Instance]: Display } = {}
local visualsFolder: Folder? = nil

local function prepareModel(template: Model, height: number): Placed
	const model = template:Clone()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
	model:PivotTo(CFrame.new())
	const _, size = model:GetBoundingBox()
	const radius = math.sqrt(size.X ^ 2 + size.Z ^ 2) / 2
	const factor = math.min(height / math.max(size.Y, 0.01), SLOT_RADIUS / math.max(radius, 0.01))
	model:ScaleTo(model:GetScale() * factor)

	-- Templates disagree on where their pivot sits, so measure the feet.
	const box, scaledSize = model:GetBoundingBox()
	const bottom = box.Position.Y - scaledSize.Y / 2
	return {
		Model = model,
		Lift = CFrame.new(0, model:GetPivot().Y - bottom, 0),
	}
end

local function makeLabel(stage: BasePart, tier: Rarity, kittenName: string?): BillboardGui
	const rarity = KittenCatalog.getRarityInfo(tier)
	const gui = Instance.new("BillboardGui")
	-- A BillboardGui's scale size is in studs, so labels shrink with distance
	-- and never overlap their neighbors.
	gui.Size = UDim2.fromScale(LABEL_WIDTH, LABEL_WIDTH * 0.3)
	gui.StudsOffsetWorldSpace = Vector3.new(0, LABEL_HEIGHT, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = LABEL_DISTANCE
	gui.Adornee = stage

	const title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.fromScale(1, 0.6)
	title.BackgroundTransparency = 1
	title.FontFace = Theme.Font
	title.TextScaled = true
	title.TextColor3 = rarity.Color
	title.TextStrokeColor3 = Theme.Ink
	title.TextStrokeTransparency = 0
	title.Text = EggCatalog.getEgg(tier).DisplayName
	title.Parent = gui

	const subtitle = Instance.new("TextLabel")
	subtitle.Name = "Kitten"
	subtitle.Size = UDim2.fromScale(1, 0.4)
	subtitle.Position = UDim2.fromScale(0, 0.6)
	subtitle.BackgroundTransparency = 1
	subtitle.FontFace = Theme.BodyFont
	subtitle.TextScaled = true
	subtitle.TextColor3 = Color3.new(1, 1, 1)
	subtitle.TextStrokeColor3 = Theme.Ink
	subtitle.TextStrokeTransparency = 0.2
	subtitle.Text = if kittenName then `{rarity.DisplayName} kitten: {kittenName}` else ""
	subtitle.Parent = gui
	return gui
end

local function addDisplay(podium: Instance)
	const tier = podium:GetAttribute("Tier")
	const stage = podium:FindFirstChild("Stage")
	if
		displays[podium]
		or not visualsFolder
		or type(tier) ~= "string"
		or not EggCatalog.Eggs[tier :: any]
		or not stage
		or not stage:IsA("BasePart")
	then
		return
	end
	const rarity: Rarity = tier :: any
	const folder = Instance.new("Folder")
	folder.Name = `{tier}Display`

	const eggTemplate = EggTypes.Eggs:FindFirstChild(tier)
	const egg = if eggTemplate and eggTemplate:IsA("Model")
		then prepareModel(eggTemplate, EGG_HEIGHT)
		else nil
	if egg then
		egg.Model.Parent = folder
	end

	const breed = KittenCatalog.getBreedsOfRarity(rarity)[1]
	const kittenTemplate = breed and KittenModels.get(breed.Id)
	const kitten = if kittenTemplate then prepareModel(kittenTemplate, KITTEN_HEIGHT) else nil
	if kitten then
		kitten.Model.Parent = folder
	end

	makeLabel(stage, rarity, breed and breed.DisplayName).Parent = folder
	folder.Parent = visualsFolder
	displays[podium] = {
		Stage = stage,
		Folder = folder,
		Egg = egg,
		Kitten = kitten,
	}
end

-- A podium can reach the client before its parts do.
local function watchPodium(podium: Instance)
	if podium:FindFirstChild("Stage") then
		addDisplay(podium)
		return
	end
	local connection: RBXScriptConnection? = nil
	connection = podium.ChildAdded:Connect(function(child)
		if child.Name == "Stage" then
			(connection :: RBXScriptConnection):Disconnect()
			addDisplay(podium)
		end
	end)
end

local function removeDisplay(podium: Instance)
	const display = displays[podium]
	if display then
		display.Folder:Destroy()
		displays[podium] = nil
	end
end

-- Kittens look at the player, turning only about the vertical axis, and face
-- the front of the stage when there is no character.
local function facing(position: Vector3, stageTop: CFrame, viewer: Vector3?): CFrame
	if viewer then
		const target = Vector3.new(viewer.X, position.Y, viewer.Z)
		if (target - position).Magnitude > 0.1 then
			return CFrame.lookAt(position, target).Rotation
		end
	end
	return stageTop.Rotation
end

local function render(now: number)
	const angle = if GuiService.ReducedMotionEnabled then 0 else now * SPIN_SPEED
	const character = Players.LocalPlayer.Character
	const root = character and character.PrimaryPart
	const viewer = if root then root.Position else nil
	for _, display in displays do
		const stage = display.Stage
		const top = CFrame.new(stage.Position + Vector3.new(0, stage.Size.Y / 2, 0))
			* stage.CFrame.Rotation
		const egg = display.Egg
		if egg then
			egg.Model:PivotTo(top * EGG_OFFSET * egg.Lift * CFrame.Angles(0, angle, 0))
		end
		const kitten = display.Kitten
		if kitten then
			const position = (top * KITTEN_OFFSET).Position
			kitten.Model:PivotTo(CFrame.new(position) * facing(position, top, viewer) * kitten.Lift)
		end
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const folder = Instance.new("Folder")
	folder.Name = "EggDisplayVisuals"
	folder.Parent = workspace
	visualsFolder = folder

	-- With streaming on, podiums arrive and leave as the player moves.
	CollectionService:GetInstanceAddedSignal(PODIUM_TAG):Connect(watchPodium)
	CollectionService:GetInstanceRemovedSignal(PODIUM_TAG):Connect(removeDisplay)
	for _, podium in CollectionService:GetTagged(PODIUM_TAG) do
		watchPodium(podium)
	end

	local modelRevision = ModelAssetSharedService.getRevision()
	RunService.Heartbeat:Connect(function()
		-- Real models replaced the templates, so rebuild every clone of them.
		const revision = ModelAssetSharedService.getRevision()
		if revision ~= modelRevision then
			modelRevision = revision
			const podiums = {}
			for podium in displays do
				table.insert(podiums, podium)
			end
			for _, podium in podiums do
				removeDisplay(podium)
				addDisplay(podium)
			end
		end
		render(workspace:GetServerTimeNow())
	end)
end

return Module

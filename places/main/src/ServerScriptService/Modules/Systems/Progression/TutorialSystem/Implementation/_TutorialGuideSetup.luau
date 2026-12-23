--!strict

const CollectionService = game:GetService("CollectionService")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const DataClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataClientService"
)
const PlotClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotClientService"
)
const TutorialRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialRules"
)

const SHOP_TAG = "EggShop"
const REFRESH_SECONDS = 0.5
-- Closer than this the player has found it, so the beam goes away.
const BEAM_HIDE_DISTANCE = 18
const MARKER_COLOR = Color3.fromRGB(246, 140, 172)
-- Studs above the target the arrow floats; a cat house is about 6 studs tall.
const HOUSE_MARKER_HEIGHT = 9
const BOUNCE_STUDS = 1.5
const MARKER_STUDS = 5

local Module = {}

type Marker = {
	Target: BasePart,
	Gui: BillboardGui,
	Beam: Beam,
	FromAttachment: Attachment,
	ToAttachment: Attachment,
	Bounce: Tween?,
}

local marker: Marker? = nil

local function getRoot(): BasePart?
	const character = Players.LocalPlayer.Character
	const root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function findHouse(): BasePart?
	const plotNumber = PlotClientService:GetMyPlotNumber()
	const plot = plotNumber and PlotClientService:GetPlotModel(plotNumber)
	const pads = plot and plot:FindFirstChild("Houses", true)
	const pad = pads and pads:FindFirstChild("1")
	return if pad and pad:IsA("BasePart") then pad else nil
end

local function findShop(from: BasePart?): BasePart?
	local best: BasePart? = nil
	local bestDistance = math.huge
	for _, instance in CollectionService:GetTagged(SHOP_TAG) do
		if instance:IsA("BasePart") then
			const distance = if from then (instance.Position - from.Position).Magnitude else 0
			if distance < bestDistance then
				best = instance
				bestDistance = distance
			end
		end
	end
	return best
end

local function clearMarker()
	if not marker then
		return
	end
	if marker.Bounce then
		marker.Bounce:Cancel()
	end
	marker.Gui:Destroy()
	marker.Beam:Destroy()
	marker.FromAttachment:Destroy()
	marker.ToAttachment:Destroy()
	marker = nil
end

-- The offset is along the adornee's own axes, and cat house pads are
-- cylinders on their side, so world up has to be turned into the pad's space.
local function upIn(target: BasePart, studs: number): Vector3
	return target.CFrame:VectorToObjectSpace(Vector3.new(0, studs, 0))
end

local function makeMarker(target: BasePart, root: BasePart, height: number): Marker
	const gui = Instance.new("BillboardGui")
	gui.Name = "TutorialMarker"
	gui.Adornee = target
	-- Sized in studs and kept in the world: an always-on-top billboard from the
	-- player's PlayerGui doesn't draw reliably.
	gui.Size = UDim2.fromScale(MARKER_STUDS, MARKER_STUDS)
	gui.LightInfluence = 0
	gui.StudsOffsetWorldSpace = upIn(target, height)
	const arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromScale(1, 1)
	arrow.BackgroundTransparency = 1
	arrow.Text = "▼"
	arrow.TextScaled = true
	arrow.Font = Enum.Font.FredokaOne
	arrow.TextColor3 = MARKER_COLOR
	arrow.TextStrokeTransparency = 0
	arrow.TextStrokeColor3 = Color3.fromRGB(70, 48, 58)
	arrow.Parent = gui
	gui.Parent = target

	const fromAttachment = Instance.new("Attachment")
	fromAttachment.Parent = root
	const toAttachment = Instance.new("Attachment")
	toAttachment.Parent = target
	const beam = Instance.new("Beam")
	beam.Attachment0 = fromAttachment
	beam.Attachment1 = toAttachment
	beam.Color = ColorSequence.new(MARKER_COLOR)
	beam.Width0 = 0.6
	beam.Width1 = 0.6
	beam.FaceCamera = true
	beam.LightEmission = 0.5
	beam.Transparency = NumberSequence.new(0.3)
	beam.Parent = root

	local bounce: Tween? = nil
	if not GuiService.ReducedMotionEnabled then
		const tween = TweenService:Create(
			gui,
			TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ StudsOffsetWorldSpace = gui.StudsOffsetWorldSpace + upIn(target, BOUNCE_STUDS) }
		)
		tween:Play()
		bounce = tween
	end
	return {
		Target = target,
		Gui = gui,
		Beam = beam,
		FromAttachment = fromAttachment,
		ToAttachment = toAttachment,
		Bounce = bounce,
	}
end

local function refresh()
	const data = DataClientService.getMyData()
	const hint = if data and data.TutorialStep >= 1
		then TutorialRules.getHint(data, os.time())
		else nil
	const root = getRoot()
	if not hint or not hint.Target or not root then
		clearMarker()
		return
	end
	const target = if hint.Target == "House" then findHouse() else findShop(root)
	if not target then
		clearMarker()
		return
	end
	if not marker or marker.Target ~= target or marker.FromAttachment.Parent ~= root then
		clearMarker()
		const height = if hint.Target == "House" then HOUSE_MARKER_HEIGHT else target.Size.Y / 2 + 4
		marker = makeMarker(target, root, height)
	end
	if marker then
		marker.Beam.Enabled = (root.Position - target.Position).Magnitude > BEAM_HIDE_DISTANCE
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			-- The character or a target can be destroyed in the middle of an update;
			-- the next one starts over from what exists then.
			const ok, problem = pcall(function()
				refresh()
				return nil
			end)
			if not ok then
				warn(`Tutorial guide update failed: {problem}`)
				clearMarker()
			end
			task.wait(REFRESH_SECONDS)
		end
	end)
end

return Module

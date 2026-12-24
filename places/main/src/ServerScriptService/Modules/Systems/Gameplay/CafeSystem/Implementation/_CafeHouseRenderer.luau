--!strict

const RunService = game:GetService("RunService")

const CafeClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeClientService"
)
const CafeTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeTypes")
const DataClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataClientService"
)
const EggModels =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggModels")
const EggNetwork =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggNetwork")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const Format = require("@game/ServerScriptService/Modules/Interface/Format")
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudClientService"
)
const ModelAssetSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ModelAssetSystem/SystemPackage/ModelAssetSharedService"
)
const MonetizationNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationNetwork"
)
const PlotClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotClientService"
)

-- In front of the house door, in the house's own space (houses face -Z).
const EGG_OFFSET = CFrame.new(0, 0, -3.2)
const BUBBLE_HEIGHT = 7
const BUBBLE_DISTANCE = 120
const PROMPT_DISTANCE = 10
const NEED_PROMPTS: { [EggTypes.CareNeed]: { Text: string, Icon: string } } = {
	Warm = { Text = "Warm up", Icon = "🔥" },
	Pet = { Text = "Pet", Icon = "🤚" },
	Play = { Text = "Play", Icon = "🧶" },
	Clean = { Text = "Clean", Icon = "🧼" },
}

type HouseView = CafeTypes.HouseView

type HouseSlot = {
	Pad: BasePart,
	Base: CFrame,
	Model: Model?,
	Lock: BillboardGui?,
	Egg: Model?,
	EggTier: string?,
	Bubble: TextLabel?,
	Prompt: ProximityPrompt?,
	-- Hatches a waiting egg at once, paid for with Robux.
	SkipPrompt: ProximityPrompt?,
}

type PlotHouses = {
	Folder: Folder,
	Slots: { [number]: HouseSlot },
}

local Module = {}

const plots: { [number]: PlotHouses? } = {}
local visualsFolder: Folder? = nil
-- Houses with a request in flight, so a double press sends one request.
const busy: { [number]: boolean } = {}

local function prepareModel(template: Model): Model
	const model = template:Clone()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
	return model
end

local function makeBillboard(
	adornee: BasePart,
	height: number,
	size: number
): (BillboardGui, TextLabel)
	const gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(size, size * 0.5)
	-- The offset is along the adornee's own axes, and pads are cylinders on
	-- their side, so turn world up into the pad's space.
	gui.StudsOffsetWorldSpace = adornee.CFrame:VectorToObjectSpace(Vector3.new(0, height, 0))
	gui.LightInfluence = 0
	gui.MaxDistance = BUBBLE_DISTANCE
	gui.Adornee = adornee
	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Parent = gui
	return gui, label
end

-- The egg to place: the one picked in the hotbar, else the newest one.
local function pickEggId(): string?
	const data = DataClientService.getMyData()
	if not data then
		return nil
	end
	const selectedId = HudClientService.getSelectedItemId()
	if selectedId and data.Eggs[selectedId] then
		return selectedId
	end
	local bestId: string? = nil
	local bestNumber = -math.huge
	for id, egg in data.Eggs do
		const number = tonumber(id) or 0
		if egg and number > bestNumber then
			bestId = id
			bestNumber = number
		end
	end
	return bestId
end

local function request(houseNumber: number, send: () -> ())
	if busy[houseNumber] then
		return
	end
	busy[houseNumber] = true
	task.spawn(function()
		-- A failed invoke only means the press did nothing; the next state
		-- update shows the house as it is.
		pcall(send)
		busy[houseNumber] = nil
	end)
end

local function onPromptTriggered(houseNumber: number)
	const plotNumber = PlotClientService:GetMyPlotNumber()
	const state = plotNumber and CafeClientService.getCafe(plotNumber)
	if not state then
		return
	end
	const house = state.Houses[tostring(houseNumber)]
	if not house then
		const eggId = pickEggId()
		if eggId then
			request(houseNumber, function()
				EggNetwork.PlaceEgg:InvokeServer(eggId, houseNumber)
			end)
		end
	elseif house.Need then
		request(houseNumber, function()
			EggNetwork.CareForEgg:InvokeServer(houseNumber)
		end)
	elseif house.HatchAt <= workspace:GetServerTimeNow() then
		request(houseNumber, function()
			EggNetwork.HatchEgg:InvokeServer(houseNumber)
		end)
	end
end

local function makePrompt(slot: HouseSlot, houseNumber: number): ProximityPrompt
	const prompt = Instance.new("ProximityPrompt")
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.ObjectText = `Cat house {houseNumber}`
	prompt.Triggered:Connect(function()
		onPromptTriggered(houseNumber)
	end)
	prompt.Parent = slot.Pad
	return prompt
end

local function makeSkipPrompt(slot: HouseSlot, houseNumber: number): ProximityPrompt
	const prompt = Instance.new("ProximityPrompt")
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	-- U+E002 is the Robux symbol.
	prompt.ActionText = "Hatch now \u{E002}"
	prompt.ObjectText = `Cat house {houseNumber}`
	prompt.UIOffset = Vector2.new(0, 70)
	prompt.Triggered:Connect(function()
		request(houseNumber, function()
			MonetizationNetwork.RequestInstantHatch:InvokeServer(houseNumber)
		end)
	end)
	prompt.Parent = slot.Pad
	return prompt
end

local function setPrompt(prompt: ProximityPrompt, house: HouseView?, now: number, hasEgg: boolean)
	if not house then
		prompt.ActionText = "Place egg"
		prompt.Enabled = hasEgg
	elseif house.Need then
		prompt.ActionText = NEED_PROMPTS[house.Need].Text
		prompt.Enabled = true
	elseif house.HatchAt <= now then
		prompt.ActionText = "Hatch!"
		prompt.Enabled = true
	else
		prompt.Enabled = false
	end
end

local function renderEgg(slot: HouseSlot, house: HouseView?, now: number)
	if not house then
		if slot.Egg then
			slot.Egg:Destroy()
			slot.Egg = nil
			slot.EggTier = nil
		end
		if slot.Bubble then
			slot.Bubble.Text = ""
		end
		return
	end
	if slot.EggTier ~= house.Tier then
		if slot.Egg then
			slot.Egg:Destroy()
		end
		const template = EggModels.get(house.Tier)
		if template then
			const egg = prepareModel(template)
			egg.Parent = slot.Model
			slot.Egg = egg
		end
		slot.EggTier = house.Tier
	end

	const remaining = house.HatchAt - now
	const isReady = remaining <= 0
	-- Eggs wobble harder as they get close to hatching.
	const wobble = if isReady then 14 elseif remaining < 10 then 8 else 3
	const speed = if isReady then 9 else 3
	if slot.Egg then
		slot.Egg:PivotTo(
			slot.Base * EGG_OFFSET * CFrame.Angles(0, 0, math.rad(math.sin(now * speed) * wobble))
		)
	end
	if slot.Bubble then
		slot.Bubble.Text = if house.Need
			then NEED_PROMPTS[house.Need].Icon
			elseif isReady then "✨ Ready!"
			else Format.clock(remaining)
	end
end

local function ensureSlot(houses: PlotHouses, houseNumber: number, isOwned: boolean): HouseSlot?
	const slot = houses.Slots[houseNumber]
	if not slot then
		return nil
	end
	if isOwned and not slot.Model then
		if slot.Lock then
			slot.Lock:Destroy()
			slot.Lock = nil
		end
		const model = prepareModel(EggTypes.CatHouse)
		model:PivotTo(slot.Base)
		model.Parent = houses.Folder
		slot.Model = model
		const bubbleGui, bubble = makeBillboard(slot.Pad, BUBBLE_HEIGHT, 4)
		bubbleGui.Parent = model
		slot.Bubble = bubble
	elseif not isOwned and not slot.Lock then
		const lockGui, lock = makeBillboard(slot.Pad, 1.5, 3)
		lock.Text = "Locked"
		lock.TextColor3 = Color3.fromRGB(70, 48, 58)
		lock.TextStrokeTransparency = 1
		lock.BackgroundColor3 = Color3.fromRGB(255, 248, 240)
		lock.BackgroundTransparency = 0.2
		lockGui.Parent = houses.Folder
		slot.Lock = lockGui
	end
	return slot
end

local function getHouses(plotNumber: number): PlotHouses?
	const existing = plots[plotNumber]
	if existing then
		return existing
	end
	const plot = PlotClientService:GetPlotModel(plotNumber)
	const pads = plot and plot:FindFirstChild("Houses", true)
	-- Found by name: Rojo's live sync drops a plot's PrimaryPart when the map
	-- file changes.
	const lawn = plot and plot:FindFirstChild("Lawn")
	if not pads or not lawn or not lawn:IsA("BasePart") or not visualsFolder then
		return nil
	end
	const folder = Instance.new("Folder")
	folder.Name = `Houses{plotNumber}`
	folder.Parent = visualsFolder
	const slots = {}
	for _, pad in pads:GetChildren() do
		const houseNumber = tonumber(pad.Name)
		if houseNumber and pad:IsA("BasePart") then
			-- Houses take the plot's facing, so their doors face the cafe.
			const top = pad.Position + Vector3.new(0, pad.Size.X / 2, 0)
			slots[houseNumber] = {
				Pad = pad,
				Base = CFrame.new(top) * lawn.CFrame.Rotation,
			}
		end
	end
	const houses = {
		Folder = folder,
		Slots = slots,
	}
	plots[plotNumber] = houses
	return houses
end

local function clearHouses(plotNumber: number)
	const houses = plots[plotNumber]
	if not houses then
		return
	end
	for _, slot in houses.Slots do
		if slot.Prompt then
			slot.Prompt:Destroy()
		end
		if slot.SkipPrompt then
			slot.SkipPrompt:Destroy()
		end
	end
	houses.Folder:Destroy()
	plots[plotNumber] = nil
end

local function renderPlot(plotNumber: number, myPlotNumber: number?, hasEgg: boolean, now: number)
	const state = CafeClientService.getCafe(plotNumber)
	if not state then
		clearHouses(plotNumber)
		return
	end
	const houses = getHouses(plotNumber)
	if not houses then
		return
	end
	const isMine = plotNumber == myPlotNumber
	for houseNumber in houses.Slots do
		const isOwned = houseNumber <= state.HouseCount
		const slot = ensureSlot(houses, houseNumber, isOwned)
		if not slot or not isOwned then
			continue
		end
		const house = state.Houses[tostring(houseNumber)]
		renderEgg(slot, house, now)
		if isMine then
			const prompt = slot.Prompt or makePrompt(slot, houseNumber)
			slot.Prompt = prompt
			setPrompt(prompt, house, now, hasEgg)
			const skipPrompt = slot.SkipPrompt or makeSkipPrompt(slot, houseNumber)
			slot.SkipPrompt = skipPrompt
			skipPrompt.Enabled = house ~= nil and house.HatchAt > now
		end
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const folder = Instance.new("Folder")
	folder.Name = "HouseVisuals"
	folder.Parent = workspace
	visualsFolder = folder

	local modelRevision = ModelAssetSharedService.getRevision()
	RunService.Heartbeat:Connect(function()
		-- Real models replaced the templates, so rebuild every clone of them.
		const revision = ModelAssetSharedService.getRevision()
		if revision ~= modelRevision then
			modelRevision = revision
			for plotNumber in plots do
				clearHouses(plotNumber)
			end
		end
		const now = workspace:GetServerTimeNow()
		const myPlotNumber = PlotClientService:GetMyPlotNumber()
		const hasEgg = pickEggId() ~= nil
		for plotNumber = 1, CafeClientService.MAX_CAFES do
			renderPlot(plotNumber, myPlotNumber, hasEgg, now)
		end
	end)
end

return Module

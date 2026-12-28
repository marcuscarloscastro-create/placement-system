--!strict

const CollectionService = game:GetService("CollectionService")
const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const CafeClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeClientService"
)
const CafeNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeNetwork"
)
const CafeRoute =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeRoute")
const CafeTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeTypes")
const FluffierLook = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/FluffierLook"
)
const KittenAccessories = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/KittenAccessories"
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
const PlotClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotClientService"
)
const RainbowClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/RainbowClientService"
)

const HOP_HEIGHT = 0.45
const HOPS_PER_SECOND = 3
-- Kittens stop this far short of a customer, on the counter side, so they
-- don't stand inside them.
const SERVE_GAP = 1.8
-- On the kitten's back, behind its head (models face -Z).
const TRAY_OFFSET = CFrame.new(0, 1.35, 0.35)
const BUBBLES: { [string]: string } = {
	Waiting = "☕",
	Eating = "😋",
}
const POPUP_SECONDS = 1.2
const POPUP_COLOR = Color3.fromRGB(255, 214, 92)
const BUBBLE_DISTANCE = 120
-- Limb models a customer swings as it walks, and which way each one swings
-- first, so arms swing opposite their legs.
const LIMB_SWINGS: { [string]: number } = {
	LeftArm = 1,
	RightArm = -1,
	LeftLeg = -1,
	RightLeg = 1,
}
const SWING_ANGLE = math.rad(35)
const STRIDES_PER_SECOND = 1.5
-- Seconds of cosmetic building per frame. A fully dressed kitten takes about
-- 4 ms on a desktop, so a cafe full of them would otherwise hitch one frame.
const DRESS_BUDGET_SECONDS = 0.003

type CafeState = CafeTypes.CafeState
type Customer = CafeTypes.Customer
type Geometry = CafeTypes.Geometry
type KittenTask = CafeTypes.KittenTask

type Limb = {
	Model: Model,
	-- The limb's pivot (its shoulder or hip) relative to the walker's pivot.
	Rest: CFrame,
	Sign: number,
}

type Walker = {
	Model: Model,
	StateKey: string,
	From: Vector3,
	Position: Vector3,
	Phase: number,
	Limbs: { Limb },
	Tray: Model?,
	Bubble: TextLabel?,
	-- The cosmetics drawn on the model, so a change redraws them.
	LookKey: string,
	-- The pivot last drawn, so a walker standing still isn't moved again.
	Pivot: CFrame?,
	-- Whether the limbs hang at rest, so they are posed only when that changes.
	LimbsRested: boolean,
}

type PlotView = {
	Folder: Folder,
	Geometry: Geometry,
	Customers: { [string]: Walker },
	Kittens: { [string]: Walker },
}

local Module = {}

const views: { [number]: PlotView? } = {}
local visualsFolder: Folder? = nil
local dressSecondsThisFrame = 0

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

local function makeBubble(model: Model): TextLabel
	const root = (model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")) :: BasePart
	const gui = Instance.new("BillboardGui")
	-- A BillboardGui's scale size is in studs.
	gui.Size = UDim2.fromScale(2, 2)
	gui.StudsOffsetWorldSpace =
		Vector3.new(0, model:GetExtentsSize().Y + 1 - (root.Position.Y - model:GetPivot().Y), 0)
	gui.LightInfluence = 0
	gui.MaxDistance = BUBBLE_DISTANCE
	gui.Adornee = root
	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Text = ""
	label.Parent = gui
	gui.Parent = model
	return label
end

local function newWalker(template: Model, folder: Folder, start: Vector3): Walker
	const model = prepareModel(template)
	model:PivotTo(CFrame.new(start))
	model.Parent = folder
	const pivot = model:GetPivot()
	const limbs = {}
	for name, sign in LIMB_SWINGS do
		const limb = model:FindFirstChild(name)
		if limb and limb:IsA("Model") then
			table.insert(limbs, {
				Model = limb,
				Rest = pivot:ToObjectSpace(limb:GetPivot()),
				Sign = sign,
			})
		end
	end
	return {
		Model = model,
		StateKey = "",
		From = start,
		Position = start,
		Phase = math.random() * math.pi * 2,
		Limbs = limbs,
		LookKey = "",
		Pivot = nil,
		LimbsRested = true,
	}
end

local function wearCosmetics(walker: Walker, worn: { [string]: string }?)
	const parts = {}
	if worn then
		for slot, itemId in worn do
			table.insert(parts, `{slot}={itemId}`)
		end
	end
	table.sort(parts)
	const key = table.concat(parts, ",")
	if walker.LookKey == key then
		return
	end
	-- The look is left unset, so a later frame dresses this kitten.
	if dressSecondsThisFrame >= DRESS_BUDGET_SECONDS then
		return
	end
	walker.LookKey = key
	const startedAt = os.clock()
	KittenAccessories.clear(walker.Model)
	KittenAccessories.attach(walker.Model, worn)
	dressSecondsThisFrame += os.clock() - startedAt
end

-- Swings the walker's limbs for a stride at that time, or rests them for nil.
local function swingLimbs(walker: Walker, time: number?)
	if #walker.Limbs == 0 then
		return
	end
	-- Limbs at rest follow the body when it moves, so they need no new pose.
	if not time and walker.LimbsRested then
		return
	end
	walker.LimbsRested = time == nil
	const angle = if time
		then math.sin((time + walker.Phase) * STRIDES_PER_SECOND * math.pi * 2) * SWING_ANGLE
		else 0
	const pivot = walker.Model:GetPivot()
	for _, limb in walker.Limbs do
		limb.Model:PivotTo(pivot * limb.Rest * CFrame.Angles(angle * limb.Sign, 0, 0))
	end
end

local function destroyWalker(walker: Walker)
	walker.Model:Destroy()
	if walker.Tray then
		walker.Tray:Destroy()
	end
end

local function flatten(position: Vector3, height: number): Vector3
	return Vector3.new(position.X, height, position.Z)
end

local function facing(position: Vector3, toward: Vector3): CFrame
	const target = flatten(toward, position.Y)
	if (target - position).Magnitude < 0.01 then
		return CFrame.new(position)
	end
	return CFrame.lookAt(position, target)
end

--[[
	Moves a walker along its state's route and returns how far along it is (0
	to 1) and the point it heads toward. A walker that changes state starts
	from where it was drawn, so routes join up even when the server's start
	point differs.
]]
local function advance(
	walker: Walker,
	key: string,
	route: { Vector3 },
	startedAt: number,
	untilTime: number,
	now: number
): (number, Vector3)
	if walker.StateKey ~= key then
		walker.StateKey = key
		walker.From = walker.Position
	end
	const drawn = table.clone(route)
	drawn[1] = walker.From
	const duration = untilTime - startedAt
	const alpha = if duration > 0 then math.clamp((now - startedAt) / duration, 0, 1) else 1
	walker.Position = CafeRoute.getPointAt(drawn, alpha)
	return alpha, CafeRoute.getHeadingAt(drawn, alpha)
end

local function customerRoute(geometry: Geometry, customer: Customer): { Vector3 }
	const seat = geometry.Seats[customer.Seat] or geometry.Door
	if customer.State == "Arriving" then
		return CafeRoute.toSeat(geometry, seat)
	elseif customer.State == "Leaving" then
		const route = CafeRoute.toSeat(geometry, seat)
		local reversed = {}
		for index = #route, 1, -1 do
			table.insert(reversed, route[index])
		end
		return reversed
	end
	return { seat, seat }
end

local function servingPoint(geometry: Geometry, seat: Vector3): Vector3
	const toCounter = flatten(geometry.Counter, seat.Y) - seat
	if toCounter.Magnitude < SERVE_GAP then
		return seat
	end
	return seat + toCounter.Unit * SERVE_GAP
end

local function kittenPath(
	geometry: Geometry,
	job: KittenTask,
	customers: { [string]: Customer? }
): (Vector3, Vector3)
	const spot = geometry.KittenSpots[job.Spot] or geometry.Counter
	if job.State == "ToCounter" then
		return spot, geometry.Counter
	elseif job.State == "Preparing" then
		return geometry.Counter, geometry.Counter
	elseif job.State == "ToCustomer" then
		const customer = job.CustomerId and customers[job.CustomerId]
		const seat = customer and geometry.Seats[customer.Seat]
		return geometry.Counter, if seat then servingPoint(geometry, seat) else geometry.Counter
	elseif job.State == "Returning" then
		return geometry.Counter, spot
	end
	return spot, spot
end

local function renderCustomers(view: PlotView, customers: { [string]: Customer? }, now: number)
	for id, walker in view.Customers do
		if not customers[id] then
			destroyWalker(walker)
			view.Customers[id] = nil
		end
	end
	const geometry = view.Geometry
	for id, customer in customers do
		if not customer then
			continue
		end
		const route = customerRoute(geometry, customer)
		local walker = view.Customers[id]
		if not walker then
			const template = CafeTypes.CustomerLooks[customer.Look] or CafeTypes.CustomerLooks[1]
			const created = newWalker(template, view.Folder, route[1])
			view.Customers[id] = created
			created.Bubble = makeBubble(created.Model)
			walker = created
		end
		const current = walker :: Walker
		const alpha, heading = advance(
			current,
			`{customer.State}@{customer.StartedAt}`,
			route,
			customer.StartedAt,
			customer.Until,
			now
		)
		const isWalking = alpha < 1 and (heading - current.Position).Magnitude > 0.05
		const lookAt = if isWalking then heading else geometry.Counter
		const pivot = facing(current.Position, lookAt)
		if current.Pivot ~= pivot then
			current.Pivot = pivot
			current.Model:PivotTo(pivot)
		end
		swingLimbs(current, if isWalking then now else nil)
		if current.Bubble then
			current.Bubble.Text = BUBBLES[customer.State] or ""
		end
	end
end

local function renderKittens(view: PlotView, state: CafeState, now: number)
	for id, walker in view.Kittens do
		if not state.Kittens[id] then
			destroyWalker(walker)
			view.Kittens[id] = nil
		end
	end
	const geometry = view.Geometry
	for id, job in state.Kittens do
		if not job then
			continue
		end
		const start, finish = kittenPath(geometry, job, state.Customers)
		local walker = view.Kittens[id]
		if not walker then
			const template = KittenModels.get(job.BreedId) or KittenTypes.Models:GetChildren()[1]
			const created = newWalker(template :: Model, view.Folder, start)
			-- Set before the tag, so systems reacting to the tag can tell whose
			-- kitten it is.
			created.Model:SetAttribute("CafeOwnerId", state.OwnerUserId)
			created.Model:SetAttribute("CafeKittenId", id)
			CollectionService:AddTag(created.Model, KittenLifeCatalog.KITTEN_TAG)
			view.Kittens[id] = created
			walker = created
		end
		const current = walker :: Walker
		wearCosmetics(current, state.KittenLooks[id])
		RainbowClientService:SetStyle(current.Model, state.KittenFurs[id])
		FluffierLook.apply(current.Model, state.KittenFluffy[id] == true)
		const alpha = advance(
			current,
			`{job.State}@{job.StartedAt}`,
			{ start, finish },
			job.StartedAt,
			job.Until,
			now
		)
		const isWalking = alpha < 1 and (finish - current.From).Magnitude > 0.05
		current.Model:SetAttribute(
			KittenLifeCatalog.IDLE_ATTRIBUTE,
			not isWalking and job.State ~= "Preparing"
		)

		local lift = 0
		if isWalking then
			lift = math.abs(math.sin((now + current.Phase) * HOPS_PER_SECOND * math.pi))
				* HOP_HEIGHT
		elseif job.State == "Preparing" then
			lift = math.abs(math.sin((now + current.Phase) * 6 * math.pi)) * 0.15
		else
			-- A slow rise and fall reads as breathing, or purring, at rest.
			lift = (math.sin((now + current.Phase) * 2) + 1) * 0.03
		end
		const lookAt = if isWalking
			then finish
			elseif job.State == "Preparing" then geometry.Counter * 2 - geometry.Door
			else geometry.Counter
		const pivot = facing(current.Position, lookAt) + Vector3.new(0, lift, 0)
		current.Model:PivotTo(pivot)

		if job.State == "ToCustomer" then
			const tray = current.Tray or prepareModel(CafeTypes.OrderTray)
			if not current.Tray then
				tray.Parent = view.Folder
				current.Tray = tray
			end
			tray:PivotTo(pivot * TRAY_OFFSET)
		elseif current.Tray then
			current.Tray:Destroy()
			current.Tray = nil
		end
	end
end

local function clearView(plotNumber: number)
	const view = views[plotNumber]
	if not view then
		return
	end
	view.Folder:Destroy()
	views[plotNumber] = nil
end

local function getView(plotNumber: number): PlotView?
	const existing = views[plotNumber]
	if existing then
		return existing
	end
	-- With streaming on, a far plot's parts may not exist on this client yet.
	const plot = PlotClientService:GetPlotModel(plotNumber)
	const geometry = plot and CafeClientService.readGeometry(plot)
	if not geometry or not visualsFolder then
		return nil
	end
	const folder = Instance.new("Folder")
	folder.Name = `Cafe{plotNumber}`
	folder.Parent = visualsFolder
	const view = {
		Folder = folder,
		Geometry = geometry,
		Customers = {},
		Kittens = {},
	}
	views[plotNumber] = view
	return view
end

local function renderPlot(plotNumber: number, now: number)
	const state = CafeClientService.getCafe(plotNumber)
	if not state then
		clearView(plotNumber)
		return
	end
	const view = getView(plotNumber)
	if not view then
		return
	end
	renderCustomers(view, state.Customers, now)
	renderKittens(view, state, now)
end

local function showPayment(plotNumber: number, seat: number, coins: number)
	const view = views[plotNumber]
	const position = view and view.Geometry.Seats[seat]
	if not position then
		return
	end
	const attachment = Instance.new("Attachment")
	attachment.WorldPosition = position + Vector3.new(0, 6, 0)
	attachment.Parent = workspace.Terrain

	const gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 48)
	gui.LightInfluence = 0
	gui.MaxDistance = BUBBLE_DISTANCE
	gui.Adornee = attachment
	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = POPUP_COLOR
	label.TextStrokeTransparency = 0.4
	label.Text = `+{coins}`
	label.Parent = gui
	gui.Parent = attachment

	const info = TweenInfo.new(POPUP_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	if not GuiService.ReducedMotionEnabled then
		TweenService:Create(gui, info, { StudsOffsetWorldSpace = Vector3.new(0, 3, 0) }):Play()
	end
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(POPUP_SECONDS, function()
		attachment:Destroy()
	end)
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	const folder = Instance.new("Folder")
	folder.Name = "CafeVisuals"
	folder.Parent = workspace
	visualsFolder = folder

	CafeNetwork.OrderServed.OnClientEvent:Connect(showPayment)
	local modelRevision = ModelAssetSharedService.getRevision()
	RunService.Heartbeat:Connect(function()
		-- Real models replaced the templates, so rebuild every clone of them.
		const revision = ModelAssetSharedService.getRevision()
		if revision ~= modelRevision then
			modelRevision = revision
			for plotNumber in views do
				clearView(plotNumber)
			end
		end
		const now = workspace:GetServerTimeNow()
		dressSecondsThisFrame = 0
		for plotNumber = 1, CafeClientService.MAX_CAFES do
			renderPlot(plotNumber, now)
		end
	end)
end

return Module

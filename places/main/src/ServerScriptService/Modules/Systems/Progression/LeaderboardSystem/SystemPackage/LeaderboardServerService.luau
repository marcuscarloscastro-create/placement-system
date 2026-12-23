--!strict

const RunService = game:GetService("RunService")

const LeaderboardRules = require("./LeaderboardRules")

-- How many ranks a board lists.
const ROW_COUNT = 5
const REFRESH_SECONDS = 2

const BOARD_WIDTH = 10
const BOARD_HEIGHT = 6.6
const POST_HEIGHT = 4
const POST_SIZE = 0.8
const WOOD_COLOR = Color3.fromRGB(104, 64, 48)
const PAPER_COLOR = Color3.fromRGB(255, 248, 240)
const INK_COLOR = Color3.fromRGB(70, 48, 58)
const PINK_COLOR = Color3.fromRGB(206, 92, 132)
const GOLD_COLOR = Color3.fromRGB(214, 150, 20)
-- The face's pixel size, in the board's own proportions.
const CANVAS_SIZE = Vector2.new(600, 396)

type Entry = LeaderboardRules.Entry

export type BoardConfig = {
	Title: string,
	-- Where the board's base stands; it faces along -Z.
	Position: Vector3,
	-- The ranked entries, best first, read on every refresh.
	GetEntries: () -> { Entry },
}

type Board = {
	Config: BoardConfig,
	Labels: { { Name: TextLabel, Value: TextLabel } },
}

local Module = {}

const boards: { Board } = {}

local function newPart(name: string, size: Vector3, cframe: CFrame, parent: Instance): Part
	const part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Material = Enum.Material.Wood
	part.Color = WOOD_COLOR
	part.Parent = parent
	return part
end

local function newLabel(
	parent: Instance,
	name: string,
	size: UDim2,
	position: UDim2,
	alignment: Enum.TextXAlignment,
	color: Color3
): TextLabel
	const label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.TextScaled = true
	label.TextColor3 = color
	label.TextXAlignment = alignment
	label.Text = ""
	label.Parent = parent
	return label
end

local function buildBoard(config: BoardConfig, parent: Instance): (Model, Board)
	const model = Instance.new("Model")
	model.Name = `Leaderboard {config.Title}`

	const halfWidth = BOARD_WIDTH / 2 - 1
	for _, side in { -1, 1 } do
		newPart(
			"Post",
			Vector3.new(POST_SIZE, POST_HEIGHT + 1, POST_SIZE),
			CFrame.new(config.Position + Vector3.new(side * halfWidth, (POST_HEIGHT + 1) / 2, 0)),
			model
		)
	end
	const face = newPart(
		"Face",
		Vector3.new(BOARD_WIDTH, BOARD_HEIGHT, 0.6),
		CFrame.new(config.Position + Vector3.new(0, POST_HEIGHT + BOARD_HEIGHT / 2, -0.3)),
		model
	)
	model.PrimaryPart = face

	const gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = CANVAS_SIZE
	gui.LightInfluence = 0
	gui.Parent = face

	const paper = Instance.new("Frame")
	paper.Name = "Paper"
	paper.Size = UDim2.fromScale(0.94, 0.9)
	paper.Position = UDim2.fromScale(0.5, 0.5)
	paper.AnchorPoint = Vector2.new(0.5, 0.5)
	paper.BackgroundColor3 = PAPER_COLOR
	paper.Parent = gui
	const corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = paper

	newLabel(
		paper,
		"Title",
		UDim2.fromScale(0.9, 0.14),
		UDim2.fromScale(0.05, 0.03),
		Enum.TextXAlignment.Center,
		PINK_COLOR
	).Text =
		config.Title

	const labels = {}
	for index = 1, ROW_COUNT do
		const top = 0.21 + (index - 1) * 0.15
		const color = if index == 1 then GOLD_COLOR else INK_COLOR
		table.insert(labels, {
			Name = newLabel(
				paper,
				`Name{index}`,
				UDim2.fromScale(0.56, 0.11),
				UDim2.fromScale(0.05, top),
				Enum.TextXAlignment.Left,
				color
			),
			Value = newLabel(
				paper,
				`Value{index}`,
				UDim2.fromScale(0.34, 0.11),
				UDim2.fromScale(0.61, top),
				Enum.TextXAlignment.Right,
				color
			),
		})
	end

	model.Parent = parent
	return model, { Config = config, Labels = labels }
end

local function refreshBoard(board: Board)
	const lines = LeaderboardRules.getLines(board.Config.GetEntries(), ROW_COUNT)
	for index, line in lines do
		const labels = board.Labels[index]
		labels.Name.Text = line.Label
		labels.Value.Text = line.Value
	end
end

--[[
	Stands a board in the world under `parent` and keeps it up to date. Returns
	the board's model.
]]
function Module:AddBoard(config: BoardConfig, parent: Instance): Model
	const model, board = buildBoard(config, parent)
	table.insert(boards, board)
	-- Drop the board with its model, so a spec's boards don't pile up.
	model.Destroying:Once(function()
		const index = table.find(boards, board)
		if index then
			table.remove(boards, index)
		end
	end)
	refreshBoard(board)
	return model
end

function Module:Refresh()
	for _, board in boards do
		refreshBoard(board)
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			task.wait(REFRESH_SECONDS)
			Module:Refresh()
		end
	end)
end

return Module

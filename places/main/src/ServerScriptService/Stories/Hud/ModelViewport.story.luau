--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const ModelViewport =
	require("@game/ServerScriptService/Modules/Interface/Components/ModelViewport")

const create = Vide.create
const switch = Vide.switch

const NO_MODEL = "No model"

const CHOICES = {}
for index = 1, #KittenCatalog.Rarities do
	table.insert(CHOICES, KittenCatalog.Rarities[index] :: string)
end
table.insert(CHOICES, NO_MODEL)

const CONTROLS = {
	-- An egg tier, or no model to show the flat fallback.
	Egg = UILabs.Ordered(UILabs.Choose(CHOICES), 1),
	-- In UI units.
	Size = UILabs.Ordered(UILabs.Slider(96, 32, 300, 4), 2),
}

type StoryProps = {
	controls: {
		Egg: () -> string,
		Size: () -> number,
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	-- The viewport reads its props once, so each choice mounts its own.
	const builders = {}
	for _, choice in CHOICES do
		const isModel = choice ~= NO_MODEL
		const color = if isModel
			then KittenCatalog.getRarityInfo(choice :: any).Color
			else Color3.fromRGB(246, 140, 172)
		builders[choice] = function()
			return ModelViewport({
				Model = if isModel then EggTypes.Eggs:FindFirstChild(choice) :: Model? else nil,
				FallbackColor = color,
				GlowColor = color,
				Size = UDim2.fromScale(1, 1),
			})
		end
	end

	return create("Frame")({
		Name = "Holder",
		Size = function()
			return UDim2.fromOffset(controls.Size(), controls.Size() * 0.75)
		end,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(245, 228, 214),

		switch(controls.Egg)(builders),
	})
end

return {
	summary = "A 3D model in a viewport, as the egg shop shows each egg.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

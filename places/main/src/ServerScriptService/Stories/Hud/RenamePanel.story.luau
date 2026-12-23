--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const KittenNameRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenNameRules"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const RenamePanel = require("@game/ServerScriptService/Modules/Interface/Components/RenamePanel")

const CONTROLS = {
	Kitten = UILabs.Ordered(
		UILabs.ControlGroup({
			Rarity = UILabs.Ordered(UILabs.Choose(KittenCatalog.Rarities), 1),
			-- The name the kitten has now; empty shows the breed name as a hint.
			Initial = UILabs.Ordered("", 2),
		}),
		1
	),
	Server = UILabs.Ordered(
		UILabs.ControlGroup({
			IsBusy = UILabs.Ordered(false, 1),
			-- Shown under the box when the server refuses a name.
			Message = UILabs.Ordered("", 2),
		}),
		2
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		3
	),
}

type StoryProps = {
	controls: {
		Kitten: {
			Rarity: () -> KittenTypes.Rarity,
			Initial: () -> string,
		},
		Server: {
			IsBusy: () -> boolean,
			Message: () -> string,
		},
		Preview: {
			Width: () -> number,
			Height: () -> number,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const controls = props.controls
	-- The picture and the starting name are read once, so a changed control
	-- starts the story over.
	const rarity: KittenTypes.Rarity = controls.Kitten.Rarity()
	const breed = KittenCatalog.getBreedsOfRarity(rarity)[1]

	return RenamePanel({
		Breed = if breed then breed.DisplayName else "Kitten",
		Model = if breed then KittenModels.get(breed.Id) else nil,
		Color = KittenCatalog.getRarityInfo(rarity).Color,
		Initial = controls.Kitten.Initial(),
		MaxLength = KittenNameRules.MAX_LENGTH,
		Message = function()
			const message = controls.Server.Message()
			return if message == "" then nil else message
		end,
		IsBusy = controls.Server.IsBusy,
		OnSave = function(name)
			print("Save", name)
		end,
		OnClose = function()
			print("Close")
		end,
		Viewport = function()
			return Vector2.new(controls.Preview.Width(), controls.Preview.Height())
		end,
	})
end

return {
	summary = "Naming a kitten: a picture, a text box with a letter count, and Save.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FurEditor = require("@game/ServerScriptService/Modules/Interface/Components/FurEditor")
const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)

const create = Vide.create
const indexes = Vide.indexes

const CONTROLS = {
	Kitten = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Changing the name or the preset starts the editor over.
			Name = UILabs.Ordered("Aurora Angora", 1),
			Preset = UILabs.Ordered(
				UILabs.Choose({ "Rainbow", "Galaxy", "Sunset", "Ocean", "Bubblegum" }),
				2
			),
		}),
		1
	),
}

type StoryProps = {
	controls: {
		Kitten: {
			Name: () -> string,
			Preset: () -> string,
		},
	},
	target: Frame,
}

local function startingStyle(presetId: string): FurStyle.FurStyle
	for _, preset in FurStyle.Presets do
		if preset.Id == presetId then
			return { Colors = table.clone(preset.Colors), Speed = "Medium" }
		end
	end
	return FurStyle.getDefault()
end

local function story(props: StoryProps)
	const kitten = props.controls.Kitten
	return create("Frame")({
		Size = UDim2.fromOffset(560, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 248, 240),

		-- The editor keeps its own draft, so each choice gets a new editor.
		indexes(function(): { [string]: boolean }
			return { [`{kitten.Preset()}|{kitten.Name()}`] = true }
		end, function(_, key)
			const presetId, name = string.match(key, "^([^|]*)|(.*)$")
			return FurEditor({
				KittenName = name or "",
				Initial = startingStyle(presetId or ""),
				OnApply = function(colors, speed)
					print(`Apply {table.concat(colors, ",")} at {speed}`)
				end,
			})
		end),
	})
end

return {
	summary = "The fur color editor for an Ultra Legendary kitten.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

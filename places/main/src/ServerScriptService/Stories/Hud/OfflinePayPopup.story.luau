--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const OfflinePayPopup =
	require("@game/ServerScriptService/Modules/Interface/Components/OfflinePayPopup")

const CONTROLS = {
	Coins = UILabs.Ordered(UILabs.Slider(1350, 0, 2_000_000, 50), 1),
	-- Offline pay stops counting after 2 hours.
	SecondsAway = UILabs.Ordered(UILabs.Slider(5400, 60, 7200, 60), 2),
}

type StoryProps = {
	controls: {
		Coins: () -> number,
		SecondsAway: () -> number,
	},
	target: Frame,
}

local function story(props: StoryProps)
	return OfflinePayPopup({
		Coins = props.controls.Coins,
		SecondsAway = props.controls.SecondsAway,
		OnClose = function()
			print("Collect")
		end,
	})
end

return {
	summary = "The welcome-back popup with coins earned while away.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

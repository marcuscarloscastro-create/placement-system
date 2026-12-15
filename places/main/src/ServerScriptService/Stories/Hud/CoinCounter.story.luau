--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const CoinCounter = require("@game/ServerScriptService/Modules/Interface/Components/CoinCounter")

const CONTROLS = {
	-- Changing it shows the count rolling up or down.
	Coins = UILabs.Ordered(UILabs.Slider(250, 0, 2_000_000, 50), 1),
	IncomePerSecond = UILabs.Ordered(UILabs.Slider(9, 0, 5000, 1), 2),
}

type StoryProps = {
	controls: {
		Coins: () -> number,
		IncomePerSecond: () -> number,
	},
	target: Frame,
}

local function story(props: StoryProps)
	return CoinCounter({
		Coins = props.controls.Coins,
		IncomePerSecond = props.controls.IncomePerSecond,
		Position = UDim2.fromScale(0.5, 0.2),
		AnchorPoint = Vector2.new(0.5, 0),
	})
end

return {
	summary = "The coin balance and income at the top of the HUD.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)
const UpgradesPanel =
	require("@game/ServerScriptService/Modules/Interface/Components/UpgradesPanel")

const CONTROLS = {
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Below an upgrade's cost, its button shows how much is missing.
			Coins = UILabs.Ordered(UILabs.Slider(1500, 0, 100000, 50), 1),
			-- Every upgrade starts here, so a value past an upgrade's top level shows MAX.
			Level = UILabs.Ordered(UILabs.Slider(1, 1, 10, 1), 2),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The screen in UI units; small values show the phone fit.
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Player: {
			Coins: () -> number,
			Level: () -> number,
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
	return UpgradesPanel({
		Rows = function()
			const rows = {}
			for _, id in UpgradeCatalog.Order do
				const info = UpgradeCatalog.getUpgrade(id) :: UpgradeCatalog.UpgradeInfo
				const level =
					math.clamp(info.StartLevel + controls.Player.Level() - 1, 1, info.MaxLevel)
				table.insert(rows, {
					Id = id,
					Name = info.DisplayName,
					Description = info.Description,
					Level = level,
					MaxLevel = info.MaxLevel,
					Cost = UpgradeCatalog.getCost(info, level),
				})
			end
			return rows
		end,
		Coins = controls.Player.Coins,
		OnBuy = function(upgradeId)
			print(`Buy {upgradeId}`)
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
	summary = "The cafe upgrades, with each one's level and what the next level costs.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

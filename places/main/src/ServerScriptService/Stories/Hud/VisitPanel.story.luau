--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const VisitPanel = require("@game/ServerScriptService/Modules/Interface/Components/VisitPanel")
const VisitRules =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitRules")
const VisitTypes =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitTypes")

const source = Vide.source

const MY_USER_ID = 1

-- Names like a full server's, with one long name to test the row.
const NAMES = {
	"You",
	"Ann",
	"Bartholomew the Third of Kittenham",
	"Cleo",
	"Dee",
	"Eli",
	"Fay",
	"Gus",
}

const CONTROLS = {
	Server = UILabs.Ordered(
		UILabs.ControlGroup({
			-- How many cafes are open, from none to a full server of eight.
			Cafes = UILabs.Ordered(UILabs.Slider(5, 0, 8, 1), 1),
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
		Server: {
			Cafes: () -> number,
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
	const sortBy = source("Hearts" :: VisitTypes.SortBy)
	return VisitPanel({
		Rows = function()
			const rows: { VisitTypes.BoardRow } = {}
			for index = 1, controls.Server.Cafes() do
				table.insert(rows, {
					UserId = index,
					Name = NAMES[index],
					PlotNumber = index,
					Level = 3 + index * 2,
					Hearts = (index * 37) % 23,
					IncomePerSecond = 12 + (index * 53) % 41,
				})
			end
			return VisitRules.sortRows(rows, sortBy())
		end,
		SortBy = sortBy,
		OnSortBy = function(next)
			sortBy(next)
		end,
		MyUserId = MY_USER_ID,
		OnVisit = function(userId)
			print("Visit", userId)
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
	summary = "The Visit panel: every cafe on the server, sorted by Hearts or income.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

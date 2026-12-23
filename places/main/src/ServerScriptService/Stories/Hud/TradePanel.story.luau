--!strict

const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const StoryData = require("@game/ServerScriptService/Stories/StoryData")
const TradePanel = require("@game/ServerScriptService/Modules/Interface/Components/TradePanel")

const source = Vide.source

const CONTROLS = {
	Trade = UILabs.Ordered(
		UILabs.ControlGroup({
			PartnerName = UILabs.Ordered("Sam", 1),
			-- Up to eight items fit one side.
			YouOffer = UILabs.Ordered(UILabs.Slider(2, 0, 8, 1), 2),
			TheyOffer = UILabs.Ordered(UILabs.Slider(3, 0, 8, 1), 3),
			BagCount = UILabs.Ordered(UILabs.Slider(12, 0, 24, 1), 4),
			TheyAccepted = UILabs.Ordered(false, 5),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			Width = UILabs.Ordered(UILabs.Slider(1920, 640, 1920, 10), 1),
			Height = UILabs.Ordered(UILabs.Slider(1080, 360, 1080, 10), 2),
		}),
		2
	),
}

type StoryProps = {
	controls: {
		Trade: {
			PartnerName: () -> string,
			YouOffer: () -> number,
			TheyOffer: () -> number,
			BagCount: () -> number,
			TheyAccepted: () -> boolean,
		},
		Preview: {
			Width: () -> number,
			Height: () -> number,
		},
	},
	target: Frame,
}

local function story(props: StoryProps)
	const trade = props.controls.Trade
	const iAccepted = source(false)

	return TradePanel({
		PartnerName = trade.PartnerName,
		Mine = function()
			return StoryData.items(trade.YouOffer(), 0)
		end,
		Theirs = function()
			return StoryData.items(trade.TheyOffer(), 0)
		end,
		Bag = function()
			return StoryData.items(trade.BagCount(), 0)
		end,
		MineAccepted = iAccepted,
		TheirsAccepted = trade.TheyAccepted,
		Status = function()
			if iAccepted() and trade.TheyAccepted() then
				return "Trading in 3..."
			elseif iAccepted() then
				return `Waiting for {trade.PartnerName()} to accept.`
			elseif trade.TheyAccepted() then
				return `{trade.PartnerName()} accepted. Check the offer, then accept.`
			end
			return "Pick what to offer, then accept."
		end,
		OnOffer = function(itemId)
			print("Offer", itemId)
		end,
		OnTakeBack = function(itemId)
			print("Take back", itemId)
		end,
		OnToggleAccept = function()
			iAccepted(not iAccepted())
		end,
		OnClose = function()
			print("Close")
		end,
		Viewport = function()
			return Vector2.new(props.controls.Preview.Width(), props.controls.Preview.Height())
		end,
	})
end

return {
	summary = "A trade with another player: both offers, the bag, and the accept button.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}

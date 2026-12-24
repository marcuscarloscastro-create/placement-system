--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)

const Button = require("./Button")
const CafePreview = require("./CafePreview")
const EventGoalStrip = require("./EventGoalStrip")
const Format = require("../Format")
const FurEditor = require("./FurEditor")
const KittenPreview = require("./KittenPreview")
const Panel = require("./Panel")
const Screen = require("../Screen")
const Theme = require("../Theme")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes
const show = Vide.show
const source = Vide.source

export type Kind = "Kitten" | "Cafe"

type Tab = "Kitten" | "Cafe" | "Fur" | "Event"

export type FurKitten = {
	Id: string,
	Name: string,
}

export type Row = {
	Id: string,
	Name: string,
	Kind: Kind,
	Slot: string,
	Swatch: Color3,
	-- Locked: not bought yet. Owned: bought, not on. Worn: on the kitten or cafe.
	State: "Locked" | "Owned" | "Worn",
	CoinPrice: number?,
	Robux: number?,
	-- Why a Robux item can't be bought right now, such as "Coming soon".
	RobuxReason: string?,
	-- The event that sells it, or nil for an item that is always on sale.
	EventId: string?,
}

-- An event with a tab: from its start until its goal rewards can no longer be
-- claimed. Its items are in the tab while it is on.
export type ActiveEvent = {
	Id: string,
	Name: string,
	-- Whether its items can be bought now.
	IsOn: boolean,
	-- Whole days until it ends, or until its rewards can no longer be claimed
	-- once it is over.
	DaysLeft: number,
}

export type Props = {
	Rows: () -> { Row },
	Event: () -> ActiveEvent?,
	-- The player opened the event's tab.
	OnEventTabOpened: (eventId: string) -> (),
	-- The event's goal, or nil when it has none.
	Goal: () -> EventGoalStrip.Goal?,
	OnClaim: (milestone: number) -> (),
	Coins: () -> number,
	-- The kitten being dressed, or nil when none is picked in the Bag.
	KittenName: () -> string?,
	-- The same kitten for the preview, with its model.
	Kitten: () -> KittenPreview.Kitten?,
	-- What the kitten wears now, and what the cafe looks like now: a slot name
	-- to a cosmetic id.
	KittenWorn: () -> { [string]: string },
	CafeLook: () -> { [string]: string },
	CafeName: () -> string,
	ReducedMotion: boolean?,
	OnBuy: (itemId: string) -> (),
	OnBuyRobux: (itemId: string) -> (),
	OnWear: (itemId: string) -> (),
	OnTakeOff: (itemId: string) -> (),
	-- The picked kitten when it is Ultra Legendary and so has its own fur
	-- colors, else nil.
	FurKitten: () -> FurKitten?,
	-- The fur style a kitten has now; read when the editor opens.
	FurStyleOf: (kittenId: string) -> FurStyle.FurStyle,
	OnApplyFur: (kittenId: string, colors: { string }, speed: FurStyle.Speed) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const ROW_HEIGHT = 84
-- Rows on a short screen: the reason an item can't be used moves up beside
-- its name, so the row needs no room under the button.
const COMPACT_ROW_HEIGHT = 68
const TAB_HEIGHT = 48
-- On a short screen the tabs sit in the title row, right of the title and
-- left of the close button.
const HEADER_TABS_X = 180
const HEADER_TABS_RIGHT = 64
-- The title row has room for the tabs only while each can hold its name; with
-- larger text the window is narrower, and the tabs stay in the body.
const MIN_HEADER_TABS_WIDTH = 420
const NOTE_HEIGHT = 24
const PREVIEW_WIDTH = 240
-- On a short screen the preview column slims down so the list keeps its room.
const SHORT_WINDOW = 500
const SHORT_PREVIEW_WIDTH = 150
-- Below this window width the preview sits above the list, not beside it.
const NARROW_WINDOW = 560
const NARROW_PREVIEW_HEIGHT = 170
const WINDOW_MARGIN = 24
-- Room Panel keeps between its window and the screen's edge.
const PANEL_MARGIN = 8
const PREFERRED_SIZE = Vector2.new(780, 640)
const GAP = 8

local function actionReason(props: Props, row: Row): string?
	if row.State == "Locked" then
		if row.CoinPrice then
			const missing = row.CoinPrice - props.Coins()
			return if missing > 0 then `Need {Format.number(missing)} more` else nil
		end
		return row.RobuxReason
	end
	if row.Kind == "Kitten" and not props.KittenName() then
		return "Pick a kitten in your Bag"
	end
	return nil
end

local function actionText(row: Row): string
	if row.State == "Locked" then
		return if row.CoinPrice then Format.number(row.CoinPrice) else Format.robux(row.Robux or 0)
	end
	return if row.State == "Worn" then "Take off" else "Wear"
end

local function actionColor(row: Row): Color3
	if row.State == "Locked" then
		return if row.CoinPrice then Theme.Green else Theme.Robux
	end
	return if row.State == "Worn" then Theme.PinkDark else Theme.Pink
end

local function row(
	props: Props,
	value: () -> Row,
	order: number,
	previewed: () -> string?,
	onPreview: (itemId: string) -> (),
	isCompact: () -> boolean
): Frame
	return create("Frame")({
		Name = "Row",
		LayoutOrder = order,
		Size = function()
			return UDim2.new(1, 0, 0, if isCompact() then COMPACT_ROW_HEIGHT else ROW_HEIGHT)
		end,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("UIStroke")({
			Color = Theme.Pink,
			Thickness = 3,
			Enabled = function()
				return previewed() == value().Id
			end,
		}),
		-- Under the other controls, so tapping the row tries the item on.
		create("TextButton")({
			Name = "Preview",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			Selectable = false,
			Activated = function()
				onPreview(value().Id)
			end,
		}),
		create("Frame")({
			Name = "Swatch",
			Size = UDim2.fromOffset(44, 44),
			Position = UDim2.new(0, 14, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = function()
				return value().Swatch
			end,

			create("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			create("UIStroke")({ Color = Theme.Ink, Transparency = 0.7, Thickness = 2 }),
		}),
		create("TextLabel")({
			Name = "ItemName",
			Size = UDim2.new(1, -240, 0, 28),
			Position = function()
				return UDim2.fromOffset(72, if isCompact() then 8 else 12)
			end,
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return value().Name
			end,
		}),
		create("TextLabel")({
			Name = "Slot",
			Size = UDim2.new(1, -240, 0, 20),
			Position = function()
				return UDim2.fromOffset(72, if isCompact() then 38 else 40)
			end,
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				const current = value()
				const reason = if isCompact() then actionReason(props, current) else nil
				if reason then
					return reason
				end
				return if current.State == "Worn" then `{current.Slot} · On` else current.Slot
			end,
		}),
		Button({
			Name = "Action",
			Text = function()
				return actionText(value())
			end,
			Color = function()
				return actionColor(value())
			end,
			Size = function()
				return UDim2.fromOffset(
					140,
					if isCompact() then Theme.MinimumTarget else Theme.PrimaryTarget - 8
				)
			end,
			Position = function()
				return UDim2.new(1, -12, 0, if isCompact() then 12 else 8)
			end,
			AnchorPoint = Vector2.new(1, 0),
			IsDisabled = function()
				return actionReason(props, value()) ~= nil
			end,
			OnActivate = function()
				const current = value()
				if actionReason(props, current) then
					return
				end
				if current.State == "Locked" then
					if current.CoinPrice then
						props.OnBuy(current.Id)
					else
						props.OnBuyRobux(current.Id)
					end
				elseif current.State == "Worn" then
					props.OnTakeOff(current.Id)
				else
					props.OnWear(current.Id)
				end
			end,
		}),
		create("TextLabel")({
			Name = "Reason",
			Visible = function()
				return not isCompact()
			end,
			Size = UDim2.fromOffset(150, 20),
			Position = UDim2.new(1, -12, 1, -6),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			Text = function()
				return actionReason(props, value()) or ""
			end,
		}),
	})
end

local function tab(
	text: string,
	count: () -> number,
	order: number,
	isSelected: () -> boolean,
	onActivate: () -> (),
	height: number
): TextButton
	return Button({
		Name = text,
		Text = text,
		LayoutOrder = order,
		-- Four tabs share the row when an event is on, so their names shrink.
		TextSize = function()
			return if count() > 3 then 20 else 24
		end,
		Size = function()
			return UDim2.new(1 / count(), -7, 0, height)
		end,
		Color = function()
			return if isSelected() then Theme.Pink else Theme.Disabled
		end,
		OnActivate = onActivate,
	})
end

return function(props: Props): Frame
	const currentTab = source("Kitten" :: Tab)
	-- The item being tried on; nil shows what is worn now.
	const previewedId = source(nil :: string?)

	const event = derive(props.Event)
	const hasEvent = derive(function(): boolean
		return event() ~= nil
	end)
	const tabCount = derive(function(): number
		return if hasEvent() then 4 else 3
	end)

	-- While an event is on its items sit in its own tab; after it ends the ones
	-- a player owns go back to the Kitten and Cafe tabs.
	const visibleRows = derive(function()
		const wanted = currentTab()
		const activeEvent = event()
		const rows = {}
		for _, item in props.Rows() do
			const isEventItem = activeEvent ~= nil
				and activeEvent.IsOn
				and item.EventId == activeEvent.Id
			if wanted == "Event" then
				if isEventItem then
					table.insert(rows, item)
				end
			elseif item.Kind == wanted and not isEventItem then
				table.insert(rows, item)
			end
		end
		return rows
	end)

	-- Which preview the list is dressing: the picked kind's, or in the event
	-- tab the kind of the item being tried on.
	const previewKind = derive(function(): Kind
		const wanted = currentTab()
		if wanted == "Event" then
			const id = previewedId()
			const item = if id then CosmeticCatalog.getItem(id) else nil
			return if item then item.Kind else "Kitten"
		end
		return if wanted == "Cafe" then "Cafe" else "Kitten"
	end)

	-- What the previews show: what is worn, with the tried-on item in its slot.
	local function withPreview(worn: { [string]: string }, kind: Kind): { [string]: string }
		const id = previewedId()
		const item = if id then CosmeticCatalog.getItem(id) else nil
		if not item or item.Kind ~= kind then
			return worn
		end
		const tried = table.clone(worn)
		tried[item.Slot] = item.Id
		return tried
	end

	-- Keyed by kitten, so picking another kitten starts a fresh editor.
	const furEditors = derive(function(): { [string]: string }
		const kitten = props.FurKitten()
		return if currentTab() == "Fur" and kitten then { [kitten.Id] = kitten.Name } else {}
	end)

	const hasGoal = derive(function(): boolean
		return currentTab() == "Event" and props.Goal() ~= nil
	end)
	const isShopClosed = derive(function(): boolean
		const current = event()
		return currentTab() == "Event" and current ~= nil and not current.IsOn
	end)

	const isNarrow = derive(function(): boolean
		return props.Viewport().X - WINDOW_MARGIN * 2 < NARROW_WINDOW
	end)

	const isShort = derive(function(): boolean
		return props.Viewport().Y < SHORT_WINDOW
	end)
	-- The window's width in UI units, as Panel sizes it.
	const windowWidth = derive(function(): number
		return math.min(
			PREFERRED_SIZE.X,
			props.Viewport().X - PANEL_MARGIN * 2 / Screen.textScale()
		)
	end)
	const hasHeaderTabs = derive(function(): boolean
		return isShort()
			and windowWidth() - HEADER_TABS_X - HEADER_TABS_RIGHT >= MIN_HEADER_TABS_WIDTH
	end)
	const hasBodyTabs = derive(function(): boolean
		return not hasHeaderTabs()
	end)
	-- On a screen both narrow and short, which is a phone with large text, the
	-- preview and the note would leave no room for the list, so they go.
	const isCramped = derive(function(): boolean
		return isNarrow() and isShort()
	end)
	const hasPreview = derive(function(): boolean
		return not isCramped()
	end)
	-- The note and the gap under it.
	const noteSpace = derive(function(): number
		return if isCramped() then 0 else NOTE_HEIGHT + GAP
	end)
	const previewWidth = derive(function(): number
		return if isShort() then SHORT_PREVIEW_WIDTH else PREVIEW_WIDTH
	end)

	-- The tabs sit above the note, or in the title row on a short screen.
	local function buildTabs(size: UDim2, position: UDim2?, height: number): Frame
		return create("Frame")({
			Name = "Tabs",
			LayoutOrder = 1,
			Size = size,
			Position = position,
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
			}),
			show(hasEvent, function()
				const current = event()
				return tab(if current then current.Name else "", tabCount, 0, function()
					return currentTab() == "Event"
				end, function()
					currentTab("Event")
					const opened = event()
					if opened then
						props.OnEventTabOpened(opened.Id)
					end
				end, height)
			end),
			tab("Kitten", tabCount, 1, function()
				return currentTab() == "Kitten"
			end, function()
				currentTab("Kitten")
			end, height),
			tab("Cafe", tabCount, 2, function()
				return currentTab() == "Cafe"
			end, function()
				currentTab("Cafe")
			end, height),
			tab("Fur", tabCount, 3, function()
				return currentTab() == "Fur"
			end, function()
				currentTab("Fur")
			end, height),
		})
	end

	return Panel({
		Title = "Wardrobe",
		HeaderContent = show(hasHeaderTabs, function()
			return buildTabs(
				UDim2.new(1, -(HEADER_TABS_X + HEADER_TABS_RIGHT), 0, Theme.MinimumTarget),
				UDim2.fromOffset(HEADER_TABS_X, 8),
				Theme.MinimumTarget
			)
		end),
		PreferredSize = PREFERRED_SIZE,
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Wardrobe",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, GAP),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			show(hasBodyTabs, function()
				return buildTabs(UDim2.new(1, 0, 0, TAB_HEIGHT), nil, TAB_HEIGHT)
			end),
			create("TextLabel")({
				Name = "Note",
				LayoutOrder = 2,
				Visible = hasPreview,
				Size = UDim2.new(1, 0, 0, NOTE_HEIGHT),
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 16,
				TextColor3 = Theme.Ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Text = function()
					if currentTab() == "Event" then
						const current = event()
						if not current then
							return ""
						end
						const days = if current.DaysLeft == 1
							then "1 day"
							else `{current.DaysLeft} days`
						return if current.IsOn
							then `{current.Name} ends in {days}. Items you buy are yours to keep.`
							else `{current.Name} is over. Claim your rewards within {days}.`
					elseif currentTab() == "Cafe" then
						return "Tap an item to see it in your cafe."
					elseif currentTab() == "Fur" then
						const kitten = props.FurKitten()
						return if kitten
							then `Fur colors: {kitten.Name}`
							else "Pick an Ultra Legendary kitten in your Bag."
					end
					const name = props.KittenName()
					return if name
						then `Dressing: {name}. Tap an item to try it on.`
						else "Pick a kitten in your Bag to dress it."
				end,
			}),
			create("Frame")({
				Name = "Body",
				LayoutOrder = 3,
				Size = function()
					-- The tabs take a row of the body unless they are in the title.
					return UDim2.new(
						1,
						0,
						1,
						-(noteSpace() + if hasHeaderTabs() then 0 else TAB_HEIGHT + GAP)
					)
				end,
				BackgroundTransparency = 1,

				create("UIListLayout")({
					Padding = UDim.new(0, GAP),
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = function()
						return if isNarrow()
							then Enum.FillDirection.Vertical
							else Enum.FillDirection.Horizontal
					end,
				}),
				create("Frame")({
					Name = "Preview",
					LayoutOrder = 1,
					Visible = hasPreview,
					Size = function()
						return if isNarrow()
							then UDim2.new(
								1,
								0,
								0,
								if hasPreview() then NARROW_PREVIEW_HEIGHT else 0
							)
							else UDim2.new(0, previewWidth(), 1, 0)
					end,
					BackgroundTransparency = 1,

					KittenPreview({
						Kitten = props.Kitten,
						Worn = function()
							return withPreview(props.KittenWorn(), "Kitten")
						end,
						ReducedMotion = props.ReducedMotion,
						Compact = isShort,
						Size = UDim2.fromScale(1, 1),
					}),
					create("Frame")({
						Name = "CafeSide",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Visible = function()
							return previewKind() == "Cafe"
						end,

						CafePreview({
							Look = function()
								return withPreview(props.CafeLook(), "Cafe")
							end,
							Name = props.CafeName,
							Size = UDim2.fromScale(1, 1),
						}),
					}),
				}),
				create("ScrollingFrame")({
					Name = "Items",
					LayoutOrder = 2,
					Size = function()
						return if isNarrow()
							then UDim2.new(
								1,
								0,
								1,
								-(if hasPreview() then NARROW_PREVIEW_HEIGHT + GAP else 0)
							)
							else UDim2.new(1, -(previewWidth() + GAP), 1, 0)
					end,
					BackgroundTransparency = 1,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(),
					ScrollBarThickness = 8,
					ScrollBarImageColor3 = Theme.PinkDark,
					VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,

					create("UIPadding")({
						PaddingTop = UDim.new(0, 4),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 4),
						PaddingRight = UDim.new(0, 12),
					}),
					create("UIListLayout")({
						Padding = UDim.new(0, GAP),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					show(hasGoal, function()
						return EventGoalStrip({
							LayoutOrder = 0,
							Compact = isShort,
							Goal = function()
								return props.Goal() :: EventGoalStrip.Goal
							end,
							OnClaim = props.OnClaim,
						})
					end),
					show(isShopClosed, function()
						return create("TextLabel")({
							Name = "ShopClosed",
							LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, 64),
							BackgroundTransparency = 1,
							FontFace = Theme.BodyFont,
							TextSize = 16,
							TextColor3 = Theme.Ink,
							TextWrapped = true,
							Text = "The shop for this event is closed. Items you bought are in the Kitten and Cafe tabs.",
						})
					end),
					indexes(visibleRows, function(value, key)
						return row(props, value, key, previewedId, function(itemId)
							previewedId(itemId)
						end, isShort)
					end),
					indexes(furEditors, function(name, kittenId)
						return FurEditor({
							KittenName = name(),
							Initial = props.FurStyleOf(kittenId),
							OnApply = function(colors, speed)
								props.OnApplyFur(kittenId, colors, speed)
							end,
						})
					end),
				}),
			}),
		}),
	})
end

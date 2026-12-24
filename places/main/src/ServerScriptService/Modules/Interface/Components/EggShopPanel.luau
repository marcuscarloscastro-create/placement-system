--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Format = require("../Format")
const ModelViewport = require("./ModelViewport")
const Panel = require("./Panel")
const Theme = require("../Theme")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes
const source = Vide.source

export type KittenEntry = {
	Id: string,
	Name: string,
	-- Cloned, so the template stays as it is.
	Model: Model?,
}

-- The kittens an egg can hatch from one rarity, and how likely that rarity is.
export type OddsGroup = {
	RarityName: string,
	Color: Color3,
	-- Whole percent, such as 85.
	Percent: number,
	Kittens: { KittenEntry },
}

export type EggCard = {
	Tier: string,
	Name: string,
	Price: number,
	HatchSeconds: number,
	Color: Color3,
	-- The egg as it looks in the world; without one, a flat oval shows.
	Model: Model?,
	-- Lowest rarity first.
	Groups: { OddsGroup },
	-- Tags a limited egg on its card, such as "Limited\n5 days left"; nil for
	-- an egg that is always on sale.
	Limited: string?,
}

export type Props = {
	Eggs: { EggCard },
	Coins: () -> number,
	IsBagFull: () -> boolean,
	OnBuy: (tier: string) -> (),
	OnClose: () -> (),
	ReducedMotion: boolean?,
	Viewport: () -> Vector2,
}

const CARD_SIZE = Vector2.new(220, 344)
const ART_HEIGHT = 102
const SHORT_ART_HEIGHT = 50
const CARD_SIZE_SHORT = Vector2.new(220, 248)
-- Screens shorter than this get the short cards.
const SHORT_WINDOW = 500
const TILE_SIZE = Vector2.new(104, 134)
const SUMMARY_HEIGHT = 178
-- On a short screen the summary is a left column (picture, then Back) beside
-- a right column (name, info, Buy, reason), so Buy shows without scrolling.
const SHORT_SUMMARY_HEIGHT = 156
const SHORT_BACK_HEIGHT = 44
const GAP = 10
-- How much of its rarity color an egg's backdrop takes, against white.
const BACKDROP_TINT = 0.45

local function reasonFor(props: Props, egg: EggCard): string?
	if props.IsBagFull() then
		return "Egg bag full"
	end
	const missing = egg.Price - props.Coins()
	return if missing > 0 then `Need {Format.number(missing)} more` else nil
end

local function oddsText(egg: EggCard): string
	const parts = {}
	for _, group in egg.Groups do
		table.insert(parts, `{group.Percent}% {group.RarityName}`)
	end
	return table.concat(parts, ", ")
end

-- A bar split by each rarity's chance, so the odds read at a glance.
local function oddsBar(egg: EggCard, size: UDim2, position: () -> UDim2): Frame
	const segments = {}
	for index, group in egg.Groups do
		table.insert(
			segments,
			create("Frame")({
				Name = group.RarityName,
				LayoutOrder = index,
				Size = UDim2.fromScale(group.Percent / 100, 1),
				BackgroundColor3 = group.Color,
				BorderSizePixel = 0,
			})
		)
	end
	return create("Frame")({
		Name = "OddsBar",
		Size = size,
		Position = position,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = Theme.Ink, Transparency = 0.7, Thickness = 1 }),
		create("Frame")({
			Name = "Segments",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,

			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			segments,
		}),
	})
end

-- How much of a limited egg's picture the tag takes, from the left.
const LIMITED_TAG_SHARE = 0.54
-- Two lines of 16 px text and its padding; an automatic height measured one
-- line on a phone.
const LIMITED_TAG_HEIGHT = 40

local function limitedTag(text: string): TextLabel
	return create("TextLabel")({
		Name = "Limited",
		Size = UDim2.new(LIMITED_TAG_SHARE, -10, 0, LIMITED_TAG_HEIGHT),
		Position = UDim2.new(0, 6, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Theme.PinkText,
		FontFace = Theme.BodyFont,
		TextSize = 16,
		TextColor3 = Color3.new(1, 1, 1),
		TextWrapped = true,
		Text = text,

		create("UICorner")({ CornerRadius = UDim.new(0, 10) }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
		}),
	})
end

local function eggArt(
	props: Props,
	egg: EggCard,
	size: UDim2 | () -> UDim2,
	onActivate: (() -> ())?
): Frame
	const tagged = if onActivate then egg.Limited else nil
	return create("Frame")({
		Name = "Art",
		Size = size,
		BackgroundColor3 = Color3.new(1, 1, 1):Lerp(egg.Color, BACKDROP_TINT),

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		create("UIGradient")({
			Rotation = 90,
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(225, 225, 225)),
		}),
		ModelViewport({
			Model = egg.Model,
			FallbackColor = egg.Color,
			GlowColor = egg.Color,
			Spin = true,
			ReducedMotion = props.ReducedMotion,
			-- A tagged egg's picture leaves the left side to the tag.
			Size = if tagged
				then UDim2.fromScale(1 - LIMITED_TAG_SHARE, 1)
				else UDim2.fromScale(1, 1),
			Position = if tagged then UDim2.fromScale(LIMITED_TAG_SHARE, 0) else UDim2.new(),
		}),
		tagged and limitedTag(tagged),
		onActivate and create("TextButton")({
			Name = "Open",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			Activated = onActivate,
		}),
	})
end

-- Where each part of a card sits: the roomy layout, then the short one for
-- screens too short to scroll a card's Buy button into view.
local function card(
	props: Props,
	egg: EggCard,
	order: number,
	isShort: () -> boolean,
	onOpen: (tier: string) -> ()
): Frame
	local function open()
		onOpen(egg.Tier)
	end
	local function pick(roomy: number, short: number): number
		return if isShort() then short else roomy
	end

	return create("Frame")({
		Name = egg.Tier,
		LayoutOrder = order,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
		create("UIStroke")({ Color = egg.Color, Thickness = 2, Transparency = 0.2 }),
		eggArt(props, egg, function()
			return UDim2.new(1, -12, 0, pick(ART_HEIGHT, SHORT_ART_HEIGHT))
		end, open),
		create("TextLabel")({
			Name = "EggName",
			Size = function()
				return UDim2.new(1, -12, 0, pick(26, 24))
			end,
			Position = function()
				return UDim2.fromOffset(6, pick(112, 52))
			end,
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 22,
			TextColor3 = Theme.Ink,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = egg.Name,
		}),
		oddsBar(egg, UDim2.new(1, -28, 0, 10), function()
			return UDim2.fromOffset(14, pick(144, 80))
		end),
		create("TextLabel")({
			Name = "Odds",
			Size = UDim2.new(1, -16, 0, 42),
			Position = UDim2.fromOffset(8, 158),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			Visible = function()
				return not isShort()
			end,
			Text = oddsText(egg),
		}),
		create("TextLabel")({
			Name = "Hatch",
			Size = UDim2.new(1, -16, 0, 20),
			Position = function()
				return UDim2.fromOffset(8, pick(202, 92))
			end,
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.Ink,
			Text = `Hatches in {Format.duration(egg.HatchSeconds)}`,
		}),
		Button({
			Name = "Buy",
			Text = Format.number(egg.Price),
			Color = Theme.Green,
			Size = function()
				return UDim2.new(1, -24, 0, pick(44, Theme.MinimumTarget))
			end,
			Position = function()
				return UDim2.fromOffset(12, pick(226, 116))
			end,
			IsDisabled = function()
				return reasonFor(props, egg) ~= nil
			end,
			OnActivate = function()
				if not reasonFor(props, egg) then
					props.OnBuy(egg.Tier)
				end
			end,
		}),
		create("TextLabel")({
			Name = "Reason",
			Size = UDim2.new(1, -12, 0, 20),
			-- On the short card it sits right under Buy, inside the window.
			Position = function()
				return if isShort() then UDim2.new(0.5, 0, 0, 184) else UDim2.new(0.5, 0, 1, -36)
			end,
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			Text = function()
				return reasonFor(props, egg) or ""
			end,
		}),
		create("TextButton")({
			Name = "SeeKittens",
			Size = UDim2.new(1, -24, 0, 28),
			Position = UDim2.new(0.5, 0, 1, -6),
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Theme.Paper,
			FontFace = Theme.Font,
			TextSize = 16,
			TextColor3 = Theme.PinkText,
			Text = "See the kittens",
			Activated = open,

			create("UICorner")({ CornerRadius = UDim.new(0, 10) }),
		}),
	})
end

local function chip(text: string, color: Color3, order: number): TextLabel
	return create("TextLabel")({
		Name = "Chip",
		LayoutOrder = order,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 26),
		BackgroundColor3 = color,
		FontFace = Theme.Font,
		TextSize = 16,
		TextColor3 = Theme.Ink,
		Text = text,

		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
	})
end

local function kittenTile(entry: KittenEntry, color: Color3, order: number): Frame
	return create("Frame")({
		Name = entry.Id,
		LayoutOrder = order,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 12) }),
		create("UIStroke")({ Color = color, Thickness = 2, Transparency = 0.3 }),
		ModelViewport({
			Model = entry.Model,
			FallbackColor = color,
			GlowColor = color,
			Size = UDim2.new(1, -8, 0, 82),
			Position = UDim2.fromOffset(4, 4),
		}),
		create("TextLabel")({
			Name = "KittenName",
			Size = UDim2.new(1, -8, 0, 40),
			Position = UDim2.new(0.5, 0, 1, -4),
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Theme.BodyFont,
			TextSize = 16,
			TextWrapped = true,
			TextColor3 = Theme.Ink,
			Text = entry.Name,
		}),
	})
end

local function group(entry: OddsGroup, order: number): Frame
	const tiles = {}
	for index, kitten in entry.Kittens do
		table.insert(tiles, kittenTile(kitten, entry.Color, index))
	end
	return create("Frame")({
		Name = entry.RarityName,
		LayoutOrder = order,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,

		create("UIListLayout")({
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		chip(`{entry.Percent}% chance: {entry.RarityName}`, entry.Color, 1),
		create("Frame")({
			Name = "Kittens",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,

			create("UIGridLayout")({
				CellSize = UDim2.fromOffset(TILE_SIZE.X, TILE_SIZE.Y),
				CellPadding = UDim2.fromOffset(8, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			tiles,
		}),
	})
end

-- One egg in full: its price and odds, then every kitten it can hatch.
local function details(
	props: Props,
	egg: EggCard,
	isShort: () -> boolean,
	onBack: () -> ()
): ScrollingFrame
	local function pick(roomy: number, short: number): number
		return if isShort() then short else roomy
	end
	const groups = {}
	for index, entry in egg.Groups do
		table.insert(groups, group(entry, index))
	end

	return create("ScrollingFrame")({
		Name = "Details",
		Size = UDim2.fromScale(1, 1),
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
		-- A row of its own, until the short summary takes Back into its left column.
		create("Frame")({
			Name = "BackRow",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, Theme.MinimumTarget),
			BackgroundTransparency = 1,
			Visible = function()
				return not isShort()
			end,

			Button({
				Name = "Back",
				Text = "< All eggs",
				Size = UDim2.fromOffset(150, Theme.MinimumTarget),
				OnActivate = onBack,
			}),
		}),
		create("Frame")({
			Name = "Summary",
			LayoutOrder = 2,
			Size = function()
				return UDim2.new(1, 0, 0, pick(SUMMARY_HEIGHT, SHORT_SUMMARY_HEIGHT))
			end,
			BackgroundColor3 = Theme.PaperShade,

			create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
			create("UIStroke")({ Color = egg.Color, Thickness = 2, Transparency = 0.2 }),
			eggArt(props, egg, function()
				return if isShort()
					then UDim2.new(0, 130, 1, -(SHORT_BACK_HEIGHT + 20))
					else UDim2.new(0, 130, 1, -16)
			end, nil),
			create("Frame")({
				Name = "ShortBack",
				Size = UDim2.fromOffset(130, SHORT_BACK_HEIGHT),
				Position = UDim2.new(0, 0, 1, -8),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				Visible = isShort,

				Button({
					Name = "Back",
					Text = "< All eggs",
					TextSize = 20,
					Size = UDim2.fromScale(1, 1),
					OnActivate = onBack,
				}),
			}),
			create("TextLabel")({
				Name = "EggName",
				Size = UDim2.new(1, -154, 0, 28),
				Position = UDim2.fromOffset(146, 8),
				BackgroundTransparency = 1,
				FontFace = Theme.Font,
				TextSize = 24,
				TextColor3 = Theme.Ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Text = egg.Name,
			}),
			create("TextLabel")({
				Name = "Info",
				Size = function()
					return UDim2.new(1, -154, 0, pick(62, 42))
				end,
				Position = UDim2.fromOffset(146, 38),
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 16,
				TextWrapped = true,
				TextColor3 = Theme.Ink,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Text = `Hatches in {Format.duration(egg.HatchSeconds)}\n{oddsText(egg)}`,
			}),
			Button({
				Name = "Buy",
				Text = Format.number(egg.Price),
				Color = Theme.Green,
				Size = UDim2.new(1, -154, 0, 44),
				Position = function()
					return UDim2.new(0, 146, 1, -pick(28, 30))
				end,
				AnchorPoint = Vector2.new(0, 1),
				IsDisabled = function()
					return reasonFor(props, egg) ~= nil
				end,
				OnActivate = function()
					if not reasonFor(props, egg) then
						props.OnBuy(egg.Tier)
					end
				end,
			}),
			create("TextLabel")({
				Name = "Reason",
				Size = UDim2.new(1, -154, 0, 20),
				Position = UDim2.new(0, 146, 1, -6),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 16,
				TextColor3 = Theme.PinkText,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = function()
					return reasonFor(props, egg) or ""
				end,
			}),
		}),
		create("TextLabel")({
			Name = "Heading",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 20,
			TextColor3 = Theme.Ink,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "Kittens that can hatch",
		}),
		create("Frame")({
			Name = "Groups",
			LayoutOrder = 4,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			groups,
		}),
	})
end

--[[
	The egg shop: a card per egg with its price and odds, and a page for each
	egg that shows every kitten it can hatch.
]]
return function(props: Props): Frame
	-- The tier whose page is open, or nil on the list of eggs.
	const openTier = source(nil :: string?)

	const isShort = derive(function(): boolean
		return props.Viewport().Y < SHORT_WINDOW
	end)

	const cards = {}
	const eggsByTier: { [string]: EggCard } = {}
	for order, egg in props.Eggs do
		eggsByTier[egg.Tier] = egg
		table.insert(
			cards,
			card(props, egg, order, isShort, function(tier)
				openTier(tier)
			end)
		)
	end

	-- Keyed by tier, so each egg gets a fresh page.
	const pages = derive(function(): { [string]: EggCard }
		const tier = openTier()
		const egg = if tier then eggsByTier[tier] else nil
		return if tier and egg then { [tier] = egg } else {}
	end)

	return Panel({
		Title = "Egg Shop",
		PreferredSize = Vector2.new(740, 600),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Shop",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("ScrollingFrame")({
				Name = "Eggs",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Visible = function()
					return openTier() == nil
				end,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 8,
				ScrollBarImageColor3 = Theme.PinkDark,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,

				create("UIPadding")({
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 4),
				}),
				create("UIGridLayout")({
					CellSize = function()
						const size = if isShort() then CARD_SIZE_SHORT else CARD_SIZE
						return UDim2.fromOffset(size.X, size.Y)
					end,
					CellPadding = UDim2.fromOffset(12, 12),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				cards,
			}),
			indexes(pages, function(egg)
				return details(props, egg(), isShort, function()
					openTier(nil)
				end)
			end),
		}),
	})
end

--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Format = require("../Format")
const Panel = require("./Panel")
const Theme = require("../Theme")
const VisitTypes =
	require("@game/ServerScriptService/Modules/Systems/Social/VisitSystem/SystemPackage/VisitTypes")
const Button = require("./Button")

const create = Vide.create
const indexes = Vide.indexes

export type Row = VisitTypes.BoardRow
export type SortBy = VisitTypes.SortBy

export type Props = {
	-- The cafes on the server, best first for the chosen sort.
	Rows: () -> { Row },
	SortBy: () -> SortBy,
	OnSortBy: (sortBy: SortBy) -> (),
	-- The player's own UserId, whose row has no Visit button.
	MyUserId: number,
	OnVisit: (userId: number) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const ROW_HEIGHT = 60
const TAB_HEIGHT = 44

local function sortTab(props: Props, text: string, sortBy: SortBy, order: number)
	return Button({
		Name = text,
		Text = text,
		Size = UDim2.new(0.5, -5, 0, TAB_HEIGHT),
		LayoutOrder = order,
		TextSize = 20,
		Color = function()
			return if props.SortBy() == sortBy then Theme.Pink else Theme.Disabled
		end,
		OnActivate = function()
			props.OnSortBy(sortBy)
		end,
	})
end

local function column(name: string, size: UDim2, position: UDim2, text: () -> string)
	return create("TextLabel")({
		Name = name,
		Size = size,
		Position = position,
		BackgroundTransparency = 1,
		FontFace = Theme.BodyFont,
		TextSize = 18,
		TextColor3 = Theme.Ink,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = text,
	})
end

local function row(props: Props, value: () -> Row, rank: number)
	return create("Frame")({
		Name = "Row",
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		LayoutOrder = rank,
		BackgroundColor3 = Theme.PaperShade,

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		create("TextLabel")({
			Name = "Rank",
			Size = UDim2.fromOffset(40, ROW_HEIGHT),
			BackgroundTransparency = 1,
			FontFace = Theme.Font,
			TextSize = 24,
			TextColor3 = Theme.PinkDark,
			Text = `{rank}`,
		}),
		column("Name", UDim2.new(0.4, -90, 0, 24), UDim2.fromOffset(44, 8), function()
			const current = value()
			return if current.UserId == props.MyUserId then `{current.Name} (you)` else current.Name
		end),
		column("Level", UDim2.new(0.4, -90, 0, 20), UDim2.fromOffset(44, 32), function()
			return `Level {value().Level}`
		end),
		column("Hearts", UDim2.fromScale(0.3, 1), UDim2.new(0.4, -40, 0, 0), function()
			const hearts = value().Hearts
			return `{Format.number(hearts)} {if hearts == 1 then "Heart" else "Hearts"}`
		end),
		column("Income", UDim2.fromScale(0.3, 1), UDim2.new(0.62, -40, 0, 0), function()
			return `{Format.number(value().IncomePerSecond)} coins/s`
		end),
		Button({
			Name = "Visit",
			Text = "Visit",
			Color = Theme.Green,
			Size = UDim2.fromOffset(84, Theme.MinimumTarget),
			Position = UDim2.new(1, -8, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			TextSize = 20,
			IsDisabled = function()
				return value().UserId == props.MyUserId
			end,
			OnActivate = function()
				const current = value()
				if current.UserId ~= props.MyUserId then
					props.OnVisit(current.UserId)
				end
			end,
		}),
	})
end

return function(props: Props): Frame
	return Panel({
		Title = "Visit Cafes",
		PreferredSize = Vector2.new(720, 520),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Visit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("Frame")({
				Name = "Tabs",
				Size = UDim2.new(1, 0, 0, TAB_HEIGHT),
				BackgroundTransparency = 1,

				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 10),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				sortTab(props, "Most Hearts", "Hearts", 1),
				sortTab(props, "Top Income", "Income", 2),
			}),
			create("ScrollingFrame")({
				Name = "Cafes",
				Size = UDim2.new(1, 0, 1, -TAB_HEIGHT - 10),
				Position = UDim2.fromOffset(0, TAB_HEIGHT + 10),
				BackgroundTransparency = 1,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 8,
				ScrollBarImageColor3 = Theme.PinkDark,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,

				create("UIPadding")({ PaddingRight = UDim.new(0, 14) }),
				create("UIListLayout")({
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				indexes(props.Rows, function(value, key)
					return row(props, value, key)
				end),
			}),
		}),
	})
end

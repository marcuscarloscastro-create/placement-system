--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const ModelViewport = require("./ModelViewport")
const Panel = require("./Panel")
const Theme = require("../Theme")

const changed = Vide.changed
const create = Vide.create
const source = Vide.source

export type Props = {
	-- What the kitten is called until it gets a name, such as "Siamese".
	Breed: string,
	Model: Model?,
	Color: Color3,
	-- The name the kitten has now, or "" when it has none.
	Initial: string,
	MaxLength: number,
	-- Why the last try was refused, shown under the box.
	Message: () -> string?,
	-- True while the server is checking a name.
	IsBusy: () -> boolean,
	-- Gets the text in the box, trimmed or not; the server decides.
	OnSave: (name: string) -> (),
	OnClose: () -> (),
	Viewport: () -> Vector2,
}

const BOX_HEIGHT = 52
-- Below this height the picture moves beside the box instead of above it.
const SHORT_WINDOW = 420
const SHORT_PICTURE = 110
-- Where the box and message start, beside the short picture.
const SHORT_TEXT_LEFT = SHORT_PICTURE + 12

return function(props: Props): Frame
	const length = source(utf8.len(props.Initial) or 0)
	local box: TextBox

	local function isShort(): boolean
		return props.Viewport().Y < SHORT_WINDOW
	end

	local function save(name: string)
		if not props.IsBusy() then
			props.OnSave(name)
		end
	end

	box = create("TextBox")({
		Name = "NameBox",
		Size = UDim2.new(1, 0, 0, BOX_HEIGHT),
		BackgroundColor3 = Color3.new(1, 1, 1),
		FontFace = Theme.Font,
		TextSize = 26,
		TextColor3 = Theme.Ink,
		PlaceholderText = props.Breed,
		PlaceholderColor3 = Theme.Disabled,
		Text = props.Initial,
		ClearTextOnFocus = false,
		TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Selectable = true,

		FocusLost = function(enterPressed)
			if enterPressed then
				save(box.Text)
			end
		end,

		changed("Text", function(text: string)
			length(utf8.len(text) or #text)
		end),

		create("UICorner")({ CornerRadius = UDim.new(0, 14) }),
		create("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Theme.PinkDark,
			Thickness = 2,
		}),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 60),
		}),
	}) :: TextBox

	return Panel({
		Title = "Name your kitten",
		PreferredSize = Vector2.new(520, 400),
		Viewport = props.Viewport,
		OnClose = props.OnClose,
		Content = create("Frame")({
			Name = "Rename",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			create("Frame")({
				Name = "Picture",
				Size = function()
					return if isShort()
						then UDim2.fromOffset(SHORT_PICTURE, SHORT_PICTURE)
						else UDim2.new(1, 0, 0, 150)
				end,
				BackgroundColor3 = props.Color,
				BackgroundTransparency = 0.6,

				create("UICorner")({ CornerRadius = UDim.new(0, 16) }),
				ModelViewport({
					Model = props.Model,
					FallbackColor = props.Color,
					Size = UDim2.fromScale(1, 1),
				}),
			}),
			create("Frame")({
				Name = "Entry",
				Size = function()
					return if isShort()
						then UDim2.new(1, -SHORT_TEXT_LEFT, 0, BOX_HEIGHT)
						else UDim2.new(1, 0, 0, BOX_HEIGHT)
				end,
				Position = function()
					return if isShort()
						then UDim2.fromOffset(SHORT_TEXT_LEFT, 0)
						else UDim2.fromOffset(0, 164)
				end,
				BackgroundTransparency = 1,

				box,
				create("TextLabel")({
					Name = "Count",
					Size = UDim2.fromOffset(52, 24),
					Position = UDim2.new(1, -8, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundTransparency = 1,
					FontFace = Theme.BodyFont,
					TextSize = 16,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = function()
						return if length() > props.MaxLength then Theme.PinkDark else Theme.Ink
					end,
					Text = function()
						return `{length()}/{props.MaxLength}`
					end,
					ZIndex = 2,
				}),
			}),
			create("TextLabel")({
				Name = "Message",
				Size = function()
					return if isShort()
						then UDim2.new(1, -SHORT_TEXT_LEFT, 0, 22)
						else UDim2.new(1, 0, 0, 22)
				end,
				Position = function()
					return if isShort()
						then UDim2.fromOffset(SHORT_TEXT_LEFT, BOX_HEIGHT + 8)
						else UDim2.fromOffset(0, 224)
				end,
				BackgroundTransparency = 1,
				FontFace = Theme.BodyFont,
				TextSize = 17,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = function()
					return if props.Message() then Theme.PinkDark else Theme.Ink
				end,
				Text = function()
					return props.Message() or "Up to 16 letters. Everyone can see it."
				end,
			}),
			create("Frame")({
				Name = "Buttons",
				Size = UDim2.new(1, 0, 0, Theme.PrimaryTarget),
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,

				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 12),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Button({
					Name = "UseBreedName",
					Text = "Use breed name",
					Color = Theme.PinkDark,
					LayoutOrder = 1,
					Size = UDim2.fromOffset(200, Theme.PrimaryTarget),
					TextSize = 20,
					IsDisabled = props.IsBusy,
					OnActivate = function()
						save("")
					end,
				}),
				Button({
					Name = "Save",
					Text = function()
						return if props.IsBusy() then "Checking..." else "Save"
					end,
					Color = Theme.Green,
					LayoutOrder = 2,
					Size = UDim2.fromOffset(200, Theme.PrimaryTarget),
					IsDisabled = props.IsBusy,
					OnActivate = function()
						save(box.Text)
					end,
				}),
			}),
		}),
	})
end

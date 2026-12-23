--!strict

const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("./Button")
const Theme = require("../Theme")

const cleanup = Vide.cleanup
const create = Vide.create
const source = Vide.source

export type Reveal = {
	BreedName: string,
	RarityName: string,
	-- 1 for Common up to 6 for Ultra Legendary; higher tiers get a longer,
	-- bigger show.
	Tier: number,
	Color: Color3,
}

export type Props = {
	Reveal: Reveal,
	ReducedMotion: boolean,
	OnClose: () -> (),
}

const FLASH_SECONDS = 0.3
const CARD_POP_SECONDS = 0.35
const RAYS_FROM_TIER = 4
const RAY_COUNT = 8
-- Back to front. The card is last so nothing behind it washes out its words.
const LAYER_RAYS = 1
const LAYER_SPARKLES = 2
const LAYER_EGG = 3
const LAYER_CARD = 4

local function shakeSeconds(tier: number): number
	return 0.9 + tier * 0.3
end

--[[
	Full-screen hatch moment: the egg shakes, flashes, and turns into the
	kitten's card. Mount it once per hatch.
]]
return function(props: Props): Frame
	const reveal = props.Reveal
	const tier = reveal.Tier
	const elapsed = source(0)
	-- With reduced motion the egg opens at once, with no shake, flash, or spin.
	const shakeEnd = if props.ReducedMotion then 0 else shakeSeconds(tier)
	const revealAt = shakeEnd + (if props.ReducedMotion then 0 else FLASH_SECONDS * 0.5)

	cleanup(RunService.Heartbeat:Connect(function(deltaTime)
		elapsed(elapsed() + deltaTime)
	end))

	local function isRevealed(): boolean
		return elapsed() >= revealAt
	end

	local function cardScale(): number
		const t = math.clamp((elapsed() - revealAt) / CARD_POP_SECONDS, 0, 1)
		-- Ease out with a small overshoot, the "pop".
		const c = 1.7
		return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2
	end

	const rays = {}
	if tier >= RAYS_FROM_TIER then
		for index = 1, RAY_COUNT do
			table.insert(
				rays,
				create("Frame")({
					Name = "Ray",
					ZIndex = LAYER_RAYS,
					Size = UDim2.fromOffset(46, 900),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = reveal.Color,
					BackgroundTransparency = 0.75,
					BorderSizePixel = 0,
					Rotation = function()
						const spin = if props.ReducedMotion then 0 else elapsed() * 25
						return index * (180 / RAY_COUNT) + spin
					end,
					Visible = isRevealed,

					create("UIGradient")({
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}),
				})
			)
		end
	end

	const sparkles = {}
	for index = 1, tier * 4 do
		const angle = (index / (tier * 4)) * math.pi * 2
		const reach = 180 + (index % 3) * 60
		table.insert(
			sparkles,
			create("Frame")({
				Name = "Sparkle",
				ZIndex = LAYER_SPARKLES,
				Size = UDim2.fromOffset(14, 14),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = 45,
				BackgroundColor3 = if index % 2 == 0 then reveal.Color else Theme.Coin,
				Position = function()
					const t = math.clamp((elapsed() - revealAt) / 0.9, 0, 1)
					const distance = reach * (1 - (1 - t) ^ 3)
					return UDim2.new(
						0.5,
						math.cos(angle) * distance,
						0.5,
						math.sin(angle) * distance
					)
				end,
				BackgroundTransparency = function()
					return math.clamp((elapsed() - revealAt - 0.6) / 0.6, 0, 1)
				end,
				Visible = function()
					return isRevealed() and elapsed() < revealAt + 1.2
				end,
			})
		)
	end

	return create("Frame")({
		Name = "HatchReveal",
		-- Above panels and popups: a hatch is the moment the player waits for.
		ZIndex = 30,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Overlay,
		BackgroundTransparency = math.clamp(0.55 - tier * 0.05, 0.2, 0.55),
		Active = true,

		create("Frame")({
			Name = "Stage",
			Size = UDim2.fromOffset(600, 600),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ClipsDescendants = false,

			rays,
			create("Frame")({
				Name = "Egg",
				ZIndex = LAYER_EGG,
				Size = UDim2.fromOffset(150, 190),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = reveal.Color,
				Visible = function()
					return not isRevealed()
				end,
				Rotation = function()
					const t = elapsed()
					const strength = math.clamp(t / math.max(shakeEnd, 0.01), 0, 1)
					return math.sin(t * (10 + tier * 2)) * (4 + strength * (8 + tier * 2))
				end,

				create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
				create("UIStroke")({ Color = Color3.new(1, 1, 1), Thickness = 5 }),
			}),
			sparkles,
			create("Frame")({
				Name = "Card",
				ZIndex = LAYER_CARD,
				Size = UDim2.fromOffset(380, 220),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Theme.Paper,
				Visible = isRevealed,

				create("UIScale")({ Scale = cardScale }),
				create("UICorner")({ CornerRadius = UDim.new(0, 24) }),
				create("UIStroke")({ Color = reveal.Color, Thickness = 6 }),
				create("TextLabel")({
					Name = "Rarity",
					Size = UDim2.new(1, -24, 0, 44),
					Position = UDim2.fromOffset(12, 18),
					BackgroundTransparency = 1,
					FontFace = Theme.Font,
					TextSize = 34,
					TextColor3 = reveal.Color,
					TextStrokeColor3 = Theme.Ink,
					TextStrokeTransparency = 0.6,
					Text = reveal.RarityName,
				}),
				create("TextLabel")({
					Name = "Breed",
					Size = UDim2.new(1, -24, 0, 40),
					Position = UDim2.fromOffset(12, 64),
					BackgroundTransparency = 1,
					FontFace = Theme.Font,
					TextSize = 30,
					TextColor3 = Theme.Ink,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = reveal.BreedName,
				}),
				Button({
					Name = "Yay",
					Text = "Yay!",
					Size = UDim2.fromOffset(180, Theme.PrimaryTarget),
					Position = UDim2.new(0.5, 0, 1, -18),
					AnchorPoint = Vector2.new(0.5, 1),
					OnActivate = props.OnClose,
				}),
			}),
		}),
		create("Frame")({
			Name = "Flash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = function()
				if props.ReducedMotion then
					return 1
				end
				return math.clamp(math.abs(elapsed() - shakeEnd) / (FLASH_SECONDS * 0.5), 0, 1)
			end,
		}),
	})
end

--!strict

local Module = {}

Module.Font = Font.fromEnum(Enum.Font.FredokaOne)
Module.BodyFont = Font.fromEnum(Enum.Font.GothamBold)

Module.Ink = Color3.fromRGB(70, 48, 58)
Module.Paper = Color3.fromRGB(255, 248, 240)
Module.PaperShade = Color3.fromRGB(245, 228, 214)
Module.Pink = Color3.fromRGB(246, 140, 172)
Module.PinkDark = Color3.fromRGB(206, 92, 132)
-- Pink text on the cream cards: PinkDark is too light to read at small sizes.
Module.PinkText = Color3.fromRGB(178, 50, 100)
Module.Coin = Color3.fromRGB(255, 205, 64)
Module.CoinDark = Color3.fromRGB(214, 150, 20)
Module.Green = Color3.fromRGB(96, 196, 120)
-- Green text for small sizes on the cream cards.
Module.GreenText = Color3.fromRGB(30, 110, 52)
-- Buttons that spend Robux, apart from coin buttons.
Module.Robux = Color3.fromRGB(58, 142, 232)
Module.Disabled = Color3.fromRGB(190, 180, 176)
Module.Overlay = Color3.fromRGB(30, 18, 26)

-- The hotbar borrows a block game's look: gray beveled slots, a white frame
-- on the selected one.
Module.SlotFill = Color3.fromRGB(139, 139, 139)
Module.SlotLight = Color3.fromRGB(200, 200, 200)
Module.SlotDark = Color3.fromRGB(55, 55, 55)
Module.SlotSelected = Color3.fromRGB(255, 255, 255)

-- Touch targets: 44 UI units is the floor, primary actions larger.
Module.MinimumTarget = 44
Module.PrimaryTarget = 56

return Module

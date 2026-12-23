--!strict

local Module = {}

-- Client to server. Each returns whether it worked.
-- (itemId): buys with coins.
Module.BuyCosmetic = script.BuyCosmetic :: RemoteFunction
-- (itemId): opens the Robux purchase prompt.
Module.BuyCosmeticWithRobux = script.BuyCosmeticWithRobux :: RemoteFunction
-- (kittenId, slot, itemId): wears an item, or takes the slot's item off when
-- itemId is nil.
Module.EquipKittenCosmetic = script.EquipKittenCosmetic :: RemoteFunction
-- (slot, itemId): the same for the cafe.
Module.EquipCafeCosmetic = script.EquipCafeCosmetic :: RemoteFunction
-- (kittenId, colors, speed): sets an Ultra Legendary kitten's fur colors, as
-- six-digit hex strings, and how fast they flow.
Module.SetFurStyle = script.SetFurStyle :: RemoteFunction

return Module

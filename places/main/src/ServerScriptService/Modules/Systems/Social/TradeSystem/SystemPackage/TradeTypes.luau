--!strict

const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

-- One offered item, with what the other player needs to see it.
export type ItemView = {
	Id: string,
	Kind: "Kitten" | "Egg",
	-- A kitten's breed.
	BreedId: string?,
	IsFluffier: boolean?,
	-- An egg's tier.
	Tier: KittenTypes.Rarity?,
}

-- What a trader sees of their open trade.
export type TradeView = {
	PartnerUserId: number,
	PartnerName: string,
	Mine: { ItemView },
	Theirs: { ItemView },
	MineAccepted: boolean,
	TheirsAccepted: boolean,
	-- Server time when the items change hands, while both have accepted.
	CountdownEndsAt: number?,
}

return {}

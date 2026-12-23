--!strict

-- One cafe owner on the server, as the Visit board lists them.
export type BoardRow = {
	UserId: number,
	Name: string,
	PlotNumber: number,
	-- 1 for a new cafe, plus one for every upgrade level bought.
	Level: number,
	Hearts: number,
	IncomePerSecond: number,
}

-- What leaving a Heart came to.
export type HeartResult = "Given" | "OwnCafe" | "AlreadyGave" | "Unavailable"

export type SortBy = "Hearts" | "Income"

return {}

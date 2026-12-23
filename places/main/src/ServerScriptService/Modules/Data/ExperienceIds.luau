--!strict

--[[
	Picks a Robux product id by the experience the game is running in. A
	developer product or gamepass belongs to a single experience, so each one
	has a different id in CI, staging and production. An experience with no id
	for a product gets 0, which the game treats as "Coming soon".
]]

export type Ids = {
	ci: number?,
	staging: number?,
	production: number?,
}

local Module = {}

-- Keep in sync with the universes in places.json. Add staging and production
-- once those experiences exist.
Module.UniverseIds = {
	ci = 10787607308,
} :: Ids

-- The id for the given universe, or 0 when it isn't one of ours or has no id.
function Module.pickFor(universeId: number, ids: Ids): number
	const universes = Module.UniverseIds
	if universeId == universes.ci then
		return ids.ci or 0
	elseif universeId == universes.staging then
		return ids.staging or 0
	elseif universeId == universes.production then
		return ids.production or 0
	end
	return 0
end

-- The id for the experience that is running now.
function Module.pick(ids: Ids): number
	return Module.pickFor(game.GameId, ids)
end

return Module

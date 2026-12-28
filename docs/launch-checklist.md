# Launch checklist

What is left before Kitten Cafe can go public, in order. Everything here is a step only the
game's owner can do in Roblox or GitHub. Send the ids back and the code side is a single change.

State on `main`: all checks pass, nothing in the game is blocked. Staging publishing is skipped
and Robux buttons show "Coming soon" until the ids below exist.

## 1. Create the staging and production experiences

Each needs the same place as the CI experience (the start place). From each experience's card menu in
the Creator Dashboard, copy:

- the **Universe ID**
- the **Start Place ID**

Send both for staging and for production. They go in `places.json`:

```json
{
  "universes": { "ci": 10787607308, "staging": <id>, "production": <id> },
  "places": { "main": { "ci": 124494699357551, "staging": <id>, "production": <id> } }
}
```

## 2. Give the CI key access to the new experiences

In the Creator Dashboard, API Keys, open the CI key (`placement-ci`). Under **universe-places**,
add the staging and production experiences (Write). Keep **Restrict by Experience** on. Luau
Execution stays on the CI experience only.

Without this, publishing to staging fails with a 401 or 403 after the ids are in.

Also check who owns the new experiences. The seven kitten meshes were uploaded under your own
account, and a private mesh only loads for players when the experience belongs to the same
account (or the asset is shared with the group that owns it). Players would otherwise see
invisible kittens. The music and kitten sounds are public Creator Store audio and are fine.

## 3. Create the Robux products

Create these in the experience they will be sold in. Each experience has its own ids, so a product
made in production does not work in staging.

Developer products (Monetization, Developer Products):

| Product | Robux | Used for |
|---|---|---|
| Instant Hatch, Common | 25 | Hatch an egg at once |
| Instant Hatch, Uncommon | 49 | same |
| Instant Hatch, Rare | 79 | same |
| Instant Hatch, Epic | 119 | same |
| Instant Hatch, Legendary | 159 | same |
| Instant Hatch, Ultra Legendary | 199 | same |
| Instant Hatch, Snowflake | 99 | Snow Day egg (event ends Jan 9, 2027) |
| Extra Cat House | 99 | One more house |
| Royal Crown | 99 | Kitten hat |
| Angel Wings | 149 | Kitten wings |
| Midnight wallpaper | 79 | Cafe wallpaper |
| Moonlight | 49 | Cafe lighting |

Game pass (Monetization, Passes):

| Pass | Robux | Used for |
|---|---|---|
| Bigger Nursery | 399 | Three extra cat houses, once |

The price you set in the Dashboard is the real price. The numbers above are what the game shows.

Send back each product's id, named as in the table. Production ids are enough to launch. Staging ids
are optional: without them staging shows "Coming soon" on those buttons.

## 4. Protect `main`

In the repo's Settings, Rules, add a branch ruleset for `main` that requires the status checks
`Checks` and `Specs`. After that, changes reach `main`, and with it staging, only through a passing
pull request.

## 5. Launch

Once the ids are in `places.json` and the catalogs and merged, publish a GitHub release. The
`Release` workflow publishes every place at that commit to production, if the commit is on `main`.
Before the first release, close any Studio window that has the production place open: the publish
fails with a 409 while it is open.

## What the code change looks like

I fill in these, from the ids you send:

- `places.json`: the staging and production universe and place ids.
- `Modules/Data/ExperienceIds.luau`: the staging and production universe ids.
- `MonetizationCatalog.luau`: the seven hatch products, the extra house, and the pass.
- `CosmeticCatalog.luau`: `PRODUCT_IDS` for the four Robux cosmetics.

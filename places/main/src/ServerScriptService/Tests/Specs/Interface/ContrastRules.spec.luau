--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ContrastRules = require("@game/ServerScriptService/Modules/Interface/ContrastRules")
const Theme = require("@game/ServerScriptService/Modules/Interface/Theme")

const WHITE = Color3.new(1, 1, 1)

-- Every text color the panels draw, on each surface it sits on. White button
-- text is read against its dark outline, since the fills are pastel.
const SMALL_TEXT_PAIRS: { { any } } = {
	{ "Ink on Paper", Theme.Ink, Theme.Paper },
	{ "Ink on PaperShade", Theme.Ink, Theme.PaperShade },
	{ "PinkText on Paper", Theme.PinkText, Theme.Paper },
	{ "PinkText on PaperShade", Theme.PinkText, Theme.PaperShade },
	{ "GreenText on Paper", Theme.GreenText, Theme.Paper },
	{ "GreenText on PaperShade", Theme.GreenText, Theme.PaperShade },
	{ "white text on its Ink outline", WHITE, Theme.Ink },
}

describe("ContrastRules", function()
	it("rates black on white 21 and a color on itself 1", function()
		expect(ContrastRules.ratio(Color3.new(0, 0, 0), WHITE)).toBeCloseTo(21)
		expect(ContrastRules.ratio(Theme.Pink, Theme.Pink)).toBeCloseTo(1)
	end)

	it("asks less of large text than of small text", function()
		-- White on the dark pink is 3.8 to 1: enough for large text only.
		expect(ContrastRules.reads(WHITE, Theme.PinkDark, true)).toBe(true)
		expect(ContrastRules.reads(WHITE, Theme.PinkDark, false)).toBe(false)
	end)

	it("keeps every small text color of the theme readable on its surface", function()
		local unreadable = {}
		for _, pair in SMALL_TEXT_PAIRS do
			if not ContrastRules.reads(pair[2], pair[3], false) then
				table.insert(unreadable, pair[1])
			end
		end

		expect(unreadable).toEqual({})
	end)
end)

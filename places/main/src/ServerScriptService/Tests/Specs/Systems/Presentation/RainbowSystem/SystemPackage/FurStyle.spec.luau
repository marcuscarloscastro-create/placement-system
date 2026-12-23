--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FurStyle = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/RainbowSystem/SystemPackage/FurStyle"
)

describe("FurStyle", function()
	it("reads back the colors and speed it was encoded from", function()
		local style: FurStyle.FurStyle = {
			Colors = {
				Color3.fromHex("ff5a5a"),
				Color3.fromHex("4dabf7"),
				Color3.fromHex("1c1f2b"),
			},
			Speed = "Fast",
		}

		local decoded = FurStyle.decode(FurStyle.encode(style))

		expect(decoded).never.toBeNil()
		expect((decoded :: FurStyle.FurStyle).Speed).toBe("Fast")
		expect((decoded :: FurStyle.FurStyle).Colors).toEqual(style.Colors)
	end)

	it.each({
		{ Case = "an unknown speed", Encoded = "Warp|ff0000,00ff00" },
		{ Case = "a single color", Encoded = "Slow|ff0000" },
		{
			Case = "seven colors",
			Encoded = "Slow|ff0000,00ff00,0000ff,ffff00,00ffff,ff00ff,ffffff",
		},
		{ Case = "a color that isn't hex", Encoded = "Slow|ff0000,zz0000" },
		{ Case = "a color of the wrong length", Encoded = "Slow|ff0000,fff" },
		{ Case = "no speed", Encoded = "ff0000,00ff00" },
		{ Case = "something that isn't a string", Encoded = 7 :: any },
	})("refuses $Case", function(row)
		expect(FurStyle.decode(row.Encoded)).toBeNil()
	end)

	it("blends between neighboring colors and wraps back to the first", function()
		local colors = { Color3.new(0, 0, 0), Color3.new(1, 1, 1) }

		local start = FurStyle.sample(colors, 0)
		local quarter = FurStyle.sample(colors, 0.25)
		local wrapped = FurStyle.sample(colors, 1)

		expect(start).toEqual(Color3.new(0, 0, 0))
		expect(quarter).toEqual(Color3.new(0.5, 0.5, 0.5))
		expect(wrapped).toEqual(start)
	end)
end)

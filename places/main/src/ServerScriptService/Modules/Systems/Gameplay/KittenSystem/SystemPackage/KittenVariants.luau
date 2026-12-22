--!strict

const KittenTypes = require("./KittenTypes")

type Variant = KittenTypes.Variant

local Module = {}

--[[
	Recolors of a base breed: the same meshes with new textures, keyed by the
	new breed's id. Textures are image asset ids keyed by MeshPart name.
]]
Module.Variants = {
	PeachShorthair = {
		BaseId = "AmericanShorthair",
		Textures = {
			Head = 88467213224714,
			Body = 83806364318702,
			Tail = 74793912109128,
		},
	},
	MintLonghair = {
		BaseId = "DomesticLonghair",
		Textures = {
			Head = 117640330298484,
			Body = 82704324041215,
			Tail = 75039026883132,
		},
	},
	LilacExotic = {
		BaseId = "ExoticShorthair",
		Textures = {
			Head = 88281610477535,
			Body = 77811222292504,
			Tail = 119216029828993,
		},
	},
	RosePersian = {
		BaseId = "Persian",
		Textures = {
			Head = 112462080636557,
			Body = 101077354734108,
			Tail = 122037275045184,
		},
	},
	SageFold = {
		BaseId = "ScottishFold",
		Textures = {
			Head = 74147945925391,
			Body = 106255891072250,
			Tail = 108879402410884,
		},
	},
	LemonMunchkin = {
		BaseId = "Munchkin",
		Textures = {
			Head = 118871110101277,
			Body = 138066803089975,
			Tail = 77728095764549,
		},
	},
	LavenderRagdoll = {
		BaseId = "Ragdoll",
		Textures = {
			Head = 81652883859915,
			Body = 96406388826633,
			Tail = 87130145863048,
		},
	},
	CoralBirman = {
		BaseId = "Birman",
		Textures = {
			Head = 100163629860617,
			Body = 106848823185579,
			Tail = 89178748004899,
		},
	},
	TealSiamese = {
		BaseId = "Siamese",
		Textures = {
			head_geom = 117495792312393,
			body_geom = 114248252288772,
			tail_geom = 99900486063215,
			["rear right leg_geom"] = 103462880290470,
			["rear left leg_geom"] = 77097938688551,
			["front right leg_geom"] = 86233950584975,
			["front left leg_geom"] = 97536895377061,
		},
	},
	VioletMaineCoon = {
		BaseId = "MaineCoon",
		Textures = {
			Head = 91390510286319,
			Body = 102784699008195,
			Tail = 140506981074208,
		},
	},
	TealNorwegian = {
		BaseId = "NorwegianForest",
		Textures = {
			Head = 86487321607970,
			Body = 101194935008677,
			Tail = 121372899028900,
		},
	},
	RubySiberian = {
		BaseId = "Siberian",
		Textures = {
			Head = 107778168468634,
			Body = 113729319308987,
			Tail = 140727709463057,
		},
	},
	BlueberryPumpkin = {
		BaseId = "Pumpkin",
		Textures = {
			Head = 100235860339487,
			Body = 112561280526291,
			Tail = 138653558428801,
		},
	},
	CometStardust = {
		BaseId = "Stardust",
		Textures = {
			Head = 90343796468640,
			Body = 119958072033768,
			Tail = 123714687306604,
		},
	},
	BerryBiscuit = {
		BaseId = "Biscuit",
		Textures = {
			Head = 110537442823621,
			Body = 110958298265659,
			Tail = 80929473012415,
		},
	},
	PrismMaineCoon = {
		BaseId = "MaineCoon",
		Textures = {
			Head = 122932308649222,
			Body = 103191710741646,
			Tail = 101839258806502,
		},
	},
	OpalPersian = {
		BaseId = "Persian",
		Textures = {
			Head = 113292249697623,
			Body = 90487444772399,
			Tail = 126293919721152,
		},
	},
	SpectrumFold = {
		BaseId = "ScottishFold",
		Textures = {
			Head = 128024493066765,
			Body = 71293854631703,
			Tail = 93354150610987,
		},
	},
} :: { [string]: Variant }

return Module

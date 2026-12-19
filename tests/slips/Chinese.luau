--!strict
--- The mutants of src/Chinese.luau: each a small slip in a rule, and the rule it breaks.
local Mutant = require("./Mutant")

local MUTANTS: { Mutant.Mutant } = {
	{
		file = "src/Chinese.luau",
		from = "if glyph ~= nil then",
		to = "if false then",
		breaks = "a glyph of the other Chinese script is named by its code point",
	},
	{
		file = "src/Chinese.luau",
		from = 'local points = if code == "zh-hant" then SIMPLIFIED else TRADITIONAL',
		to = 'local points = if code == "zh-hant" then TRADITIONAL else SIMPLIFIED',
		breaks = "the Traditional table holds no Simplified glyph, and the reverse",
	},
	{
		file = "src/Chinese.luau",
		from = "\ttable.sort(keys)\n",
		to = "",
		breaks = "the punctuation samples are the first keys in order",
	},
	{
		file = "src/Chinese.luau",
		from = "if full ~= nil and half ~= nil then",
		to = "if false then",
		breaks = "a Chinese table uses one width of punctuation",
	},
}

return MUTANTS

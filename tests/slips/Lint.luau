--!strict
--- The mutants of src/Lint.luau: each a small slip in a rule, and the rule it breaks.
local Mutant = require("./Mutant")

local MUTANTS: { Mutant.Mutant } = {
	{
		file = "src/Lint.luau",
		from = "\tif #a ~= #b then\n\t\treturn false\n\tend\n",
		to = "",
		breaks = "a translation with more placeholders than English is found",
	},
	{
		file = "src/Lint.luau",
		from = "if a[index] ~= b[index] then",
		to = "if false then",
		breaks = "placeholders match in kind and order",
	},
	{
		file = "src/Lint.luau",
		from = '\t\t\tif value == nil then\n\t\t\t\tbad(`{code}: missing key "{key}"`)\n\t\t\telse',
		to = "\t\t\tif value == nil then\n\t\t\t\tcontinue\n\t\t\telse",
		breaks = "every locale holds every English key",
	},
	{
		file = "src/Lint.luau",
		from = "\t\t\tif en[key] == nil then\n",
		to = "\t\t\tif false then\n",
		breaks = "no locale holds a key English lacks",
	},
	{
		file = "src/Lint.luau",
		from = '\t\tif value == "" then\n\t\t\tbad(`en.{key}: empty string`)\n\t\tend\n',
		to = "",
		breaks = "an empty English string is a problem",
	},
	{
		file = "src/Lint.luau",
		from = '\t\t\tif value == "" then\n\t\t\t\tbad(`{code}.{key}: empty string`)\n\t\t\tend\n',
		to = "",
		breaks = "an empty translation is a problem",
	},
	{
		file = "src/Lint.luau",
		from = "if contains(value, COMBINING_ACUTE) then",
		to = "if false then",
		breaks = "a combining acute accent is a problem",
	},
	{
		file = "src/Lint.luau",
		from = 'if code == "zh-hant" or code == "zh-hans" then\n\t\t\tfor _, problem in Chinese.problems(code, own) do',
		to = "if true then\n\t\t\tfor _, problem in Chinese.problems(code, own) do",
		breaks = "only Chinese tables are held to the Chinese rules",
	},
	{
		file = "src/Lint.luau",
		from = "\t\t\t\tif not CATEGORIES[category] then",
		to = "\t\t\t\tif false then",
		breaks = "a plural form is filed under a CLDR category",
	},
	{
		file = "src/Lint.luau",
		from = "if forms.other == nil and forms.many == nil then",
		to = "if forms.other == nil and forms.many == nil and forms.few == nil then",
		breaks = "plural forms have a form to fall back on",
	},
	{
		file = "src/Lint.luau",
		from = "\t\t\t\t\tif not sameSpecifiers(wanted, Parse.specifiers(form)) then",
		to = "\t\t\t\t\tif false then",
		breaks = "a plural form has English's placeholders",
	},
	{
		file = "src/Lint.luau",
		from = "\t\t\tif source == nil then\n\t\t\t\ttable.insert(out, `{code}.{key}: counted key is not in English`)\n\t\t\t\tcontinue\n\t\t\tend\n",
		to = "\t\t\tif source == nil then\n\t\t\t\tcontinue\n\t\t\tend\n",
		breaks = "a counted key exists in English",
	},
	{
		file = "src/Lint.luau",
		from = "if not sameSpecifiers(found, wanted) then",
		to = "if false then",
		breaks = "rich-text tags must match English in name and count",
	},
	{
		file = "src/Lint.luau",
		from = "if edgeSpace(value) and not edgeSpace(source) then",
		to = "if false then",
		breaks = "a leading or trailing space English lacks is named",
	},
	{
		file = "src/Lint.luau",
		from = "\t\tif not KNOWN[code] then\n\t\t\tbad(`{code}: not a locale of Locale.ALL`)",
		to = "\t\tif false then\n\t\t\tbad(`{code}: not a locale of Locale.ALL`)",
		breaks = "a table must be named by a locale of Locale.ALL",
	},
	{
		file = "src/Lint.luau",
		from = "\t\tif not KNOWN[code] then\n\t\t\ttable.insert(out, `{place}/{code}: not a locale of Locale.ALL`)",
		to = "\t\tif false then\n\t\t\ttable.insert(out, `{place}/{code}: not a locale of Locale.ALL`)",
		breaks = "a name table must be named by a locale of Locale.ALL",
	},
	{
		file = "src/Lint.luau",
		from = 'if identical and value == source and value ~= "" then',
		to = 'if value == source and value ~= "" then',
		breaks = "identical translations are named only when asked",
	},
	{
		file = "src/Lint.luau",
		from = 'if identical and value == source and value ~= "" then',
		to = "if identical and value == source then",
		breaks = "an empty string is not also named as identical",
	},
	{
		file = "src/Lint.luau",
		from = "if not sameSpecifiers(wantedTags, Markup.tags(form)) then",
		to = "if false then",
		breaks = "plural forms carry English's rich-text tags",
	},
}

return MUTANTS

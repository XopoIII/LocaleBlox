--!strict
--- Do a game's tables agree with each other? Every function returns the problems it found, sorted,
--- as lines a person can act on; an empty list is a clean result.
---
--- - keys: every English key is in every locale, and no locale holds a key English lacks;
--- - placeholders: a translation has English's `string.format` specifiers, in number and order
---   (a mismatch hands `string.format` the wrong argument and errors on the client);
--- - rich text: a translation carries English's Roblox rich-text tags, each as often;
--- - spaces: a translation has no leading or trailing space English lacks;
--- - locale codes: every table is named by a locale of `Locale.ALL`;
--- - no empty string, no combining acute accent;
--- - Chinese: no Simplified glyph in the Traditional table and the reverse, and one width of
---   "!" and "?" per table (`Chinese`).
---
--- `Lint.tables(given, { identical = true })` also names every translation that is identical to
--- its English, which is usually an untranslated entry and occasionally a deliberate one ("OK").
--- It does not judge whether a translation reads well.
local Chinese = require("./Chinese")
local Locale = require("./Locale")
local Markup = require("./Markup")
local Parse = require("./Parse")

local Lint = {}

type Table = { [string]: string }
export type Locales = { [string]: Table }
export type Forms = { [string]: string }
export type Plurals = { [string]: { [string]: Forms } }
export type Options = {
	--- Name translations identical to their English as problems.
	identical: boolean?,
}

local COMBINING_ACUTE = utf8.char(0x301)

local CATEGORIES: { [string]: boolean } = {
	zero = true,
	one = true,
	two = true,
	few = true,
	many = true,
	other = true,
}

local KNOWN: { [string]: boolean } = {}
for _, code in Locale.ALL do
	KNOWN[code] = true
end

local function contains(haystack: string, needle: string): boolean
	return string.find(haystack, needle, 1, true) ~= nil
end

local function sameSpecifiers(a: { string }, b: { string }): boolean
	if #a ~= #b then
		return false
	end
	for index = 1, #a do
		if a[index] ~= b[index] then
			return false
		end
	end
	return true
end

local function edgeSpace(text: string): boolean
	return string.match(text, "^%s") ~= nil or string.match(text, "%s$") ~= nil
end

--> The disagreements between every locale and the English table. The tables are keyed by locale
--> code: a game's own `Tables`, or what `Parse.source` read.
function Lint.tables<Code>(given: { [Code]: Table }, options: Options?): { string }
	local locales: Locales = {}
	for code, own in given do
		locales[tostring(code)] = own
	end
	local out: { string } = {}
	local function bad(message: string)
		table.insert(out, message)
	end
	local identical = options ~= nil and options.identical == true

	local en = locales.en
	if en == nil then
		return { "en: there is no English table" }
	end
	for key, value in en do
		if value == "" then
			bad(`en.{key}: empty string`)
		end
	end

	for code, own in locales do
		if code == "en" then
			continue
		end
		if not KNOWN[code] then
			bad(`{code}: not a locale of Locale.ALL`)
			continue
		end
		for key, source in en do
			local value = own[key]
			if value == nil then
				bad(`{code}: missing key "{key}"`)
			else
				if not sameSpecifiers(Parse.specifiers(source), Parse.specifiers(value)) then
					local theirs = table.concat(Parse.specifiers(value), ",")
					local ours = table.concat(Parse.specifiers(source), ",")
					bad(`{code}.{key}: placeholders [{theirs}] are not English's [{ours}]`)
				end
				local found = Markup.tags(value)
				local wanted = Markup.tags(source)
				if not sameSpecifiers(found, wanted) then
					bad(
						`{code}.{key}: rich-text tags [{table.concat(found, ",")}] are not English's [{table.concat(
							wanted,
							","
						)}]`
					)
				end
				if edgeSpace(value) and not edgeSpace(source) then
					bad(`{code}.{key}: leading or trailing space`)
				end
				if identical and value == source and value ~= "" then
					bad(`{code}.{key}: identical to English (untranslated?)`)
				end
			end
		end
		for key, value in own do
			if en[key] == nil then
				bad(`{code}: key "{key}" is not in English`)
			end
			if value == "" then
				bad(`{code}.{key}: empty string`)
			end
			if contains(value, COMBINING_ACUTE) then
				bad(`{code}.{key}: combining acute accent U+0301`)
			end
		end
		if code == "zh-hant" or code == "zh-hans" then
			for _, problem in Chinese.problems(code, own) do
				bad(problem)
			end
		end
	end

	table.sort(out)
	return out
end

--> The faults of a plural overlay against the English table: a counted key English lacks, a
--> category that is not CLDR's, a form whose placeholders or rich-text tags are not English's, an
--> empty form, and a set of forms without "other" or "many" to fall back on.
function Lint.plurals(en: Table, plurals: Plurals): { string }
	local out: { string } = {}
	for code, byKey in plurals do
		for key, forms in byKey do
			local source = en[key]
			if source == nil then
				table.insert(out, `{code}.{key}: counted key is not in English`)
				continue
			end
			local wanted = Parse.specifiers(source)
			local wantedTags = Markup.tags(source)
			for category, form in forms do
				if not CATEGORIES[category] then
					table.insert(out, `{code}.{key}.{category}: not a plural category`)
				end
				if form == "" then
					table.insert(out, `{code}.{key}.{category}: empty string`)
				else
					if not sameSpecifiers(wanted, Parse.specifiers(form)) then
						table.insert(out, `{code}.{key}.{category}: placeholders are not English's`)
					end
					if not sameSpecifiers(wantedTags, Markup.tags(form)) then
						table.insert(out, `{code}.{key}.{category}: rich-text tags are not English's`)
					end
				end
			end
			if forms.other == nil and forms.many == nil then
				table.insert(out, `{code}.{key}: no "other" or "many" form to fall back on`)
			end
		end
	end
	table.sort(out)
	return out
end

--> The faults of a kind's name tables: a locale with no table, a locale code that is not one of
--> `Locale.ALL`, an id a table does not name (it would show the id), two ids one name in one
--> locale, a name that is a UI word of its locale, and a table entry that is no id of the game.
-->
--> `names` is the kind's names by locale code and id (`Names.Tables`, or what `Parse.source` read),
--> `ids` every id the game has of that kind, and `ui` the game's text tables by locale code: a name
--> that is also a word of the UI in its own locale reads as that word, not as a name. `locales`
--> lists the locale codes that must each have a table (absent: only the tables given are looked
--> at), and `where` is what a problem is said to be in ("names" by default).
function Lint.names<Code, UiCode>(
	given: { [Code]: Table },
	ids: { string },
	words: { [UiCode]: Table }?,
	locales: { string }?,
	where: string?
): { string }
	local place = where or "names"
	local asked: { string } = locales or {}
	local names: Locales = {}
	for code, own in given do
		names[tostring(code)] = own
	end
	local ui: Locales = {}
	if words ~= nil then
		for code, own in words do
			ui[tostring(code)] = own
		end
	end
	local known: { [string]: boolean } = {}
	for _, id in ids do
		known[id] = true
	end

	local out: { string } = {}
	for _, code in asked do
		if names[code] == nil then
			table.insert(out, `{place}/{code}: no table`)
		end
	end
	for code, own in names do
		if not KNOWN[code] then
			table.insert(out, `{place}/{code}: not a locale of Locale.ALL`)
			continue
		end
		local taken: { [string]: string } = {}
		local uiWords: { [string]: string } = {}
		local ownWords = ui[code]
		if ownWords ~= nil then
			for key, value in ownWords do
				uiWords[string.lower(value)] = key
			end
		end
		for _, id in ids do
			local name = own[id]
			if name == nil or name == "" then
				table.insert(out, `{place}/{code}.{id}: missing (it would show its id)`)
				continue
			end
			if taken[name] ~= nil then
				table.insert(out, `{place}/{code}.{id}: "{name}" is also {taken[name]}'s name`)
			end
			taken[name] = id
			local word = uiWords[string.lower(name)]
			if word ~= nil then
				table.insert(out, `{place}/{code}.{id}: "{name}" is the same word as {code}.{word}`)
			end
		end
		for id in own do
			if not known[id] then
				table.insert(out, `{place}/{code}.{id}: no such id`)
			end
		end
	end
	table.sort(out)
	return out
end

return table.freeze(Lint)

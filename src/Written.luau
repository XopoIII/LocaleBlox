--!strict
--- Is every string whole, and written in its own script? Returns the problems found, sorted.
---
--- - encoding: valid UTF-8, no U+FFFD, no control character, no combining accent;
--- - double encoding: text that was encoded twice, the sequence named by its code points;
--- - rich text: the balance of Roblox rich-text tags (`<b>`, `<font>`, `<br>` and the rest);
--- - script: Russian and Ukrainian are Cyrillic, Arabic Arabic, Hindi Devanagari, Thai Thai,
---   Japanese kana or kanji, Korean Hangul, Chinese Han, and a Latin-script table carries no other
---   script, so an untranslated or cross-pasted string shows up;
--- - right to left: an Arabic string starts with an Arabic letter and holds no Latin word.
---
--- Latin kept on purpose in every language is named by the game as `keep` patterns; format
--- specifiers, multipliers ("x2"), "R$", "Robux" and "Roblox" are always kept.
local Markup = require("./Markup")
local Parse = require("./Parse")

local Written = {}

type Range = { number }
export type Locales = { [string]: { [string]: string } }
export type Options = {
	--- Lua patterns for Latin text a translation may keep (a brand, a key cap).
	keep: { string }?,
}

local SCRIPTS: { [string]: { Range } } = {
	latin = { { 0x41, 0x5A }, { 0x61, 0x7A }, { 0xC0, 0x24F }, { 0x1E00, 0x1EFF } },
	cyrillic = { { 0x400, 0x4FF } },
	arabic = { { 0x600, 0x6FF }, { 0x750, 0x77F }, { 0xFB50, 0xFDFF }, { 0xFE70, 0xFEFF } },
	devanagari = { { 0x900, 0x97F } },
	thai = { { 0xE00, 0xE7F } },
	hangul = { { 0xAC00, 0xD7AF }, { 0x1100, 0x11FF }, { 0x3130, 0x318F } },
	kana = { { 0x3040, 0x30FF } },
	han = { { 0x4E00, 0x9FFF }, { 0x3400, 0x4DBF }, { 0xF900, 0xFAFF } },
}

-- The scripts a locale must be written in; an unlisted locale is Latin.
local NATIVE: { [string]: { string } } = {
	ru = { "cyrillic" },
	uk = { "cyrillic" },
	ar = { "arabic" },
	hi = { "devanagari" },
	th = { "thai" },
	ja = { "kana", "han" },
	ko = { "hangul" },
	["zh-hant"] = { "han" },
	["zh-hans"] = { "han" },
}

-- Multipliers go first, so "x%s" is taken whole before its specifier is.
local ALWAYS_KEPT = { "x" .. Parse.SPECIFIER, "x%d+", Parse.SPECIFIER, "R%$", "Robux", "Roblox" }

local function scriptOf(point: number): string?
	for name, ranges in SCRIPTS do
		for _, range in ranges do
			if point >= range[1] and point <= range[2] then
				return name
			end
		end
	end
	return nil
end

-- The scripts of the letters of `text`, in order, once the kept patterns are taken out.
local function letters(text: string, keep: { string }): { string }
	local rest = text
	for _, pattern in keep do
		rest = string.gsub(rest, pattern, "")
	end
	for _, pattern in ALWAYS_KEPT do
		rest = string.gsub(rest, pattern, "")
	end
	local out: { string } = {}
	for _, point in utf8.codes(rest) do
		local name = scriptOf(point)
		if name ~= nil then
			table.insert(out, name)
		end
	end
	return out
end

-- The Windows-1252 characters of bytes 0x80 to 0x9F, the bytes a double-encoded UTF-8 sequence
-- shows up as. Bytes 0xA0 to 0xFF are their own code points.
local CP1252: { [number]: number } = {
	[0x80] = 0x20AC,
	[0x82] = 0x201A,
	[0x83] = 0x0192,
	[0x84] = 0x201E,
	[0x85] = 0x2026,
	[0x86] = 0x2020,
	[0x87] = 0x2021,
	[0x88] = 0x02C6,
	[0x89] = 0x2030,
	[0x8A] = 0x0160,
	[0x8B] = 0x2039,
	[0x8C] = 0x0152,
	[0x8E] = 0x017D,
	[0x91] = 0x2018,
	[0x92] = 0x2019,
	[0x93] = 0x201C,
	[0x94] = 0x201D,
	[0x95] = 0x2022,
	[0x96] = 0x2013,
	[0x97] = 0x2014,
	[0x98] = 0x02DC,
	[0x99] = 0x2122,
	[0x9A] = 0x0161,
	[0x9B] = 0x203A,
	[0x9C] = 0x0153,
	[0x9E] = 0x017E,
	[0x9F] = 0x0178,
}

local BYTE_OF: { [number]: number } = {}
for byte, point in CP1252 do
	BYTE_OF[point] = byte
end
for byte = 0xA0, 0xFF do
	BYTE_OF[byte] = byte
end

-- How many bytes a UTF-8 lead byte starts, or 0 when it starts none.
local function utf8Length(lead: number): number
	if lead >= 0xC2 and lead <= 0xDF then
		return 2
	elseif lead >= 0xE0 and lead <= 0xEF then
		return 3
	elseif lead >= 0xF0 and lead <= 0xF4 then
		return 4
	end
	return 0
end

-- The code points of the first double-encoded sequence of `text` (as "U+00C3 U+00A9"), or nil.
-- The sequence is flagged only when its Windows-1252 bytes are one whole valid UTF-8 character.
local function mojibake(text: string): string?
	local points: { number } = {}
	for _, point in utf8.codes(text) do
		table.insert(points, point)
	end
	local index = 1
	while index <= #points do
		local lead = points[index]
		local length = utf8Length(lead)
		if length > 0 and index + length - 1 <= #points then
			local bytes: { number } = { lead }
			local whole = true
			for step = 1, length - 1 do
				local byte = BYTE_OF[points[index + step]]
				if byte == nil then
					whole = false
					break
				end
				table.insert(bytes, byte)
			end
			if whole then
				local raw: { string } = {}
				for _, byte in bytes do
					table.insert(raw, string.char(byte))
				end
				if utf8.len(table.concat(raw)) == 1 then
					local sample: { string } = {}
					for step = 0, length - 1 do
						table.insert(sample, string.format("U+%04X", points[index + step]))
					end
					return table.concat(sample, " ")
				end
			end
		end
		index += 1
	end
	return nil
end

local function encoding(where: string, text: string, bad: (string) -> ()): boolean
	if utf8.len(text) == nil then
		bad(`{where}: not valid UTF-8`)
		return false
	end
	for _, point in utf8.codes(text) do
		if point == 0xFFFD then
			bad(`{where}: U+FFFD, a glyph was lost on the way in`)
		elseif point < 0x20 then
			bad(`{where}: control character U+{string.format("%04X", point)}`)
		elseif point >= 0x300 and point <= 0x36F then
			bad(`{where}: combining accent U+{string.format("%04X", point)}, write the precomposed letter`)
		end
	end
	return true
end

local function script(code: string, where: string, text: string, keep: { string }, bad: (string) -> ())
	local found = letters(text, keep)
	if #found == 0 then
		return
	end
	local native = NATIVE[code]
	if native ~= nil then
		local has = false
		for _, name in found do
			if table.find(native, name) ~= nil then
				has = true
				break
			end
		end
		if not has then
			bad(`{where}: no {table.concat(native, "/")} letter (untranslated?)`)
		end
	else
		for _, name in found do
			if name ~= "latin" then
				bad(`{where}: {name} letters in a Latin-script table`)
				break
			end
		end
	end
	if code == "ar" then
		if found[1] ~= "arabic" then
			bad(`{where}: does not start with an Arabic letter, it would read left to right`)
		end
		if table.find(found, "latin") ~= nil then
			bad(`{where}: Latin words inside right-to-left text`)
		end
	end
end

--> The problems of one string of locale `code`, named `where` in each line.
function Written.one(code: string, where: string, text: string, options: Options?): { string }
	local out: { string } = {}
	local function bad(message: string)
		table.insert(out, message)
	end
	if encoding(where, text, bad) then
		for _, problem in Markup.problems(where, text) do
			bad(problem)
		end
		local doubled = mojibake(text)
		if doubled ~= nil then
			bad(`{where}: double-encoded text ({doubled})`)
		end
		if code ~= "en" then
			script(code, where, text, if options ~= nil and options.keep ~= nil then options.keep else {}, bad)
		end
	end
	return out
end

--> The problems of every string of every locale. The tables are keyed by locale code: a game's
--> own `Tables`, or what `Parse.source` read.
function Written.check<Code>(locales: { [Code]: { [string]: string } }, options: Options?): { string }
	local out: { string } = {}
	for given, own in locales do
		local code = tostring(given)
		for key, value in own do
			for _, problem in Written.one(code, `{code}.{key}`, value, options) do
				table.insert(out, problem)
			end
		end
	end
	table.sort(out)
	return out
end

return table.freeze(Written)

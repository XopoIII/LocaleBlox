--!strict
--- The Chinese table rules of the lint: no glyph of the other script, and one width of "!" and
--- "?" per table. Chinese-specific lists live here so `Lint` stays the agreement between tables.
local Chinese = {}

type Table = { [string]: string }

local FULLWIDTH_BANG, FULLWIDTH_QUERY = utf8.char(0xFF01), utf8.char(0xFF1F)

-- Glyphs that exist in one Chinese script only, by code point: the Simplified forms, and the
-- Traditional forms of the same words in the same order.
-- stylua: ignore
local SIMPLIFIED = {
	0x4EEC, 0x95E8, 0x5F00, 0x5173, 0x53D1, 0x65F6, 0x7535, 0x89C1, 0x8BF4, 0x8BED, 0x4E70, 0x5356,
	0x56FD, 0x5B66, 0x5B9E, 0x6218, 0x56FE, 0x56E2, 0x5458, 0x4E66, 0x8D39, 0x987A, 0x949F, 0x4E1C,
}
-- stylua: ignore
local TRADITIONAL = {
	0x5011, 0x9580, 0x958B, 0x95DC, 0x767C, 0x6642, 0x96FB, 0x898B, 0x8AAA, 0x8A9E, 0x8CB7, 0x8CE3,
	0x570B, 0x5B78, 0x5BE6, 0x6230, 0x5716, 0x5718, 0x54E1, 0x66F8, 0x8CBB, 0x9806, 0x9418, 0x6771,
}

local function contains(haystack: string, needle: string): boolean
	return string.find(haystack, needle, 1, true) ~= nil
end

-- The first glyph of `points` found in `text`, as a "U+XXXX" label.
local function foreign(text: string, points: { number }): string?
	for _, point in points do
		if contains(text, utf8.char(point)) then
			return string.format("U+%04X", point)
		end
	end
	return nil
end

--> The problems of one Chinese table, named by its locale code.
function Chinese.problems(code: string, own: Table): { string }
	local out: { string } = {}
	local function bad(message: string)
		table.insert(out, message)
	end
	local points = if code == "zh-hant" then SIMPLIFIED else TRADITIONAL
	local wrong = if code == "zh-hant" then "Simplified" else "Traditional"
	local full: string? = nil
	local half: string? = nil
	local keys: { string } = {}
	for key in own do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		local value = own[key]
		local glyph = foreign(value, points)
		if glyph ~= nil then
			bad(`{code}.{key}: {wrong} glyph {glyph} in this table`)
		end
		if full == nil and (contains(value, FULLWIDTH_BANG) or contains(value, FULLWIDTH_QUERY)) then
			full = key
		end
		if half == nil and (contains(value, "!") or contains(value, "?")) then
			half = key
		end
	end
	if full ~= nil and half ~= nil then
		bad(`{code}: mixes full-width (as in {full}) and half-width (as in {half}) "!" and "?"`)
	end
	return out
end

return table.freeze(Chinese)

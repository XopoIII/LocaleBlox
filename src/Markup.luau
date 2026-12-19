--!strict
--- The Roblox rich-text tags of a string: are they balanced, and which tags does it carry? Returns
--- the problems found as lines a person can act on; an empty list is clean.
---
--- A tag is one of Roblox's rich-text tags (`b`, `i`, `u`, `s`, `font`, `stroke`, `uppercase`,
--- `smallcaps`, `mark`, `br`, `a`, in either case) between `<` and `>`. Anything else between
--- angle brackets is text (`a < b`, `&lt;b&gt;`), so prose is not mistaken for markup. `<br>` is
--- void and takes no closing tag; any other tag may close itself with a trailing `/`.
local Markup = {}

type Token = { name: string, closing: boolean, single: boolean }

local NAMES: { [string]: boolean } = {
	b = true,
	i = true,
	u = true,
	s = true,
	font = true,
	stroke = true,
	uppercase = true,
	smallcaps = true,
	mark = true,
	br = true,
	a = true,
}

local VOID: { [string]: boolean } = {
	br = true,
}

-- Every tag of `text` that is one of Roblox's, in the order it appears. What does not parse as a
-- tag is skipped one character at a time, so a tag after a stray `<` is still found.
local function tokens(text: string): { Token }
	local out: { Token } = {}
	local at = 1
	while true do
		local open = string.find(text, "<", at, true)
		if open == nil then
			break
		end
		local close = string.find(text, ">", open + 1, true)
		if close == nil then
			break
		end
		local inner = string.sub(text, open + 1, close - 1)
		local closing = string.sub(inner, 1, 1) == "/"
		local body = if closing then string.sub(inner, 2) else inner
		local name = string.match(body, "^([%a][%w%-]*)(.*)$")
		local rest = string.match(body, "^[%a][%w%-]*(.*)$") or ""
		if
			name ~= nil
			and NAMES[string.lower(name)] == true
			and (not closing or string.match(rest, "^%s*$") ~= nil)
		then
			local lower = string.lower(name)
			local trimmed = string.match(rest, "^%s*(.-)%s*$") or ""
			local single = not closing and string.sub(trimmed, -1) == "/"
			table.insert(out, { name = lower, closing = closing, single = single })
			at = close + 1
		else
			at = open + 1
		end
	end
	return out
end

--> The tag names `text` carries, each opening or void tag once, sorted.
function Markup.tags(text: string): { string }
	local out: { string } = {}
	for _, token in tokens(text) do
		if not token.closing then
			table.insert(out, token.name)
		end
	end
	table.sort(out)
	return out
end

--> The balance problems of a string's rich-text tags, named `where` in each line.
function Markup.problems(where: string, text: string): { string }
	local out: { string } = {}
	local stack: { string } = {}
	for _, token in tokens(text) do
		if token.closing then
			local top = stack[#stack]
			if VOID[token.name] or top == nil then
				table.insert(out, `{where}: </{token.name}> closes nothing`)
			elseif top ~= token.name then
				table.insert(out, `{where}: </{token.name}> closes <{top}>`)
			else
				table.remove(stack)
			end
		elseif not VOID[token.name] and not token.single then
			table.insert(stack, token.name)
		end
	end
	for _, name in stack do
		table.insert(out, `{where}: unclosed <{name}>`)
	end
	return out
end

return table.freeze(Markup)

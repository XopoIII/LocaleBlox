--!strict
--- Rich-text tags are balanced, and named in order.
local Markup = require("@localeblox/Markup")
local Spec = require("../Spec")

Spec.test("balanced tags of every kind are clean", function()
	Spec.equal(Markup.problems("a", "<b>bold</b>"), {})
	Spec.equal(Markup.problems("a", '<font color="#FF0000">red</font>'), {})
	Spec.equal(Markup.problems("a", "<b><i>x</i></b>"), {})
	Spec.equal(Markup.problems("a", "one<br>two"), {})
	Spec.equal(Markup.problems("a", "one<br/>two"), {})
	Spec.equal(Markup.problems("a", '<a href="https://example.com">x</a>'), {})
	Spec.equal(
		Markup.problems(
			"a",
			'<uppercase><smallcaps><mark>m</mark></smallcaps></uppercase><stroke color="#fff" thickness="2">s</stroke>'
		),
		{}
	)
	Spec.equal(Markup.problems("a", "<b/>x"), {}, "a tag may close itself")
	Spec.equal(Markup.problems("a", "<B>x</B>"), {}, "tag case does not matter")
	Spec.equal(Markup.problems("a", "<u><s>x</s></u>"), {})
end)

Spec.test("an open tag left open, or a close with no open, is named", function()
	Spec.equal(Markup.problems("ru.a", "<b>x"), { "ru.a: unclosed <b>" })
	Spec.equal(Markup.problems("ru.a", "</b>x"), { "ru.a: </b> closes nothing" })
	Spec.equal(Markup.problems("ru.a", "x</br>"), { "ru.a: </br> closes nothing" })
	Spec.equal(Markup.problems("ru.a", "<b><i>x</i>"), { "ru.a: unclosed <b>" })
end)

Spec.test("a close that closes another tag breaks the nesting", function()
	Spec.equal(Markup.problems("ru.a", "<b><i>x</b>y</i>"), {
		"ru.a: </b> closes <i>",
		"ru.a: unclosed <b>",
	})
end)

Spec.test("anything that is not a Roblox tag is text", function()
	Spec.equal(Markup.problems("a", "1 < 2 and 3 > 2"), {})
	Spec.equal(Markup.problems("a", "<span>x</span>"), {}, "an unknown tag is text")
	Spec.equal(Markup.problems("a", "&lt;b&gt;x&lt;/b&gt;"), {}, "an entity is text")
	Spec.equal(Markup.problems("a", "x < b"), {})
	Spec.equal(Markup.problems("a", "< b>"), {})
	Spec.equal(Markup.problems("a", "x <b"), {}, "no closing angle bracket is no tag")
end)

Spec.test("a string's tags are its opening and void tags, sorted with repeats", function()
	Spec.equal(Markup.tags("<b>x</b>"), { "b" })
	Spec.equal(Markup.tags("<b><i>x</i></b><b>y</b>"), { "b", "b", "i" })
	Spec.equal(Markup.tags("one<br>two"), { "br" })
	Spec.equal(Markup.tags("plain"), {})
	Spec.equal(Markup.tags("<span>x</span>"), {})
	Spec.equal(Markup.tags('<font color="#fff">x</font>'), { "font" })
	Spec.equal(Markup.tags("<b>x"), { "b" }, "an unclosed tag is still carried")
end)

return nil

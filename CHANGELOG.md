# Changelog

Every release is listed here, newest first. The format follows Keep a Changelog, and versions follow
semantic versioning.

## 0.5.0 - 2026-12-19

The lint checks more of what a translation can break, and it checks the names of the tables as
well. The reader, the plural forms and every lookup answer what 0.4.7 did; a game that never calls
the lint changes nothing but the version number.

### Added

- `Markup.problems(where, text)` and `Markup.tags(text)`, and `LocaleBlox.Markup`: the balance of
  Roblox rich-text tags (`b`, `i`, `u`, `s`, `font`, `stroke`, `uppercase`, `smallcaps`, `mark`,
  `br`, `a`) and the tag names a string carries. Anything else between angle brackets is text,
  and `<br>` is void. A game's own checks can call it as `LocaleBlox.Markup`.
- `Written`: a string with unbalanced rich-text tags is a problem, and so is text that was
  encoded twice; the double-encoded sequence is named by its code points. English is checked for
  encoding, markup and double encoding, not for script.
- `Lint.tables`: a translation carries English's rich-text tags, each as often; a leading or
  trailing space English lacks is named; a table must be named by a locale of `Locale.ALL`.
- `Lint.plurals`: every plural form carries English's rich-text tags.
- `Lint.names`: a name table must be named by a locale of `Locale.ALL`.
- `Lint.tables(locales, { identical = true })` names every translation identical to its English;
  off by default, because words such as "OK" are deliberately the same.

### Changed

- The Chinese table rules live in `src/Chinese.luau`, so `Lint` stays under the 300-line cap.

## 0.4.7 - 2026-12-14

A maintenance release. The package holds the same files of `src/` as 0.4.5: a game that moves to
it changes a version number. It is 0.4.7 because a 0.4.6 was published to the registry and yanked,
and a published version cannot be replaced.

### Changed

- **The toolchain is at its latest releases**: LuneBlox 0.15.1, luau-lsp 1.71.0, selene 0.33.0,
  StyLua 2.7.0, lefthook 2.3.2 and pesde 0.7.6+registry.0.2.4. The specs run on LuneBlox 0.15.1,
  from 0.11.4, and the `@lune` alias in `.luaurc` follows it. Every gate passes on the new pins: the
  format, lint, strict-mode, file-size, English-only, type, package, spec and mutant checks, with
  206 of 206 mutants killed. The CI actions were checked and stay at their latest releases.

## 0.4.5 - 2026-11-06

A maintenance release. The package holds the same files of `src/` as 0.4.4: a game that moves to
it changes a version number.

### Changed

- **The specs run on LuneBlox 0.11.4**, from 0.11.3. It fixes numeric attribute precision, empty
  model DOM cleanup and conditional-spill bookkeeping, and refreshes fast flags against Roblox
  client 0.746. The `@lune` alias in `.luaurc` follows it. Every other tool and CI action was
  checked against its latest stable release and stays at its current pin.

## 0.4.4 - 2026-10-27

A maintenance release. The package holds the same files of `src/` as 0.4.3: a game that moves to
it changes a version number.

### Changed

- **The specs run on LuneBlox 0.11.3**, from 0.11.2. It adds reverse Roblox property migrations,
  optional OCALE conformance tooling and compression security fixes. The `@lune` alias in `.luaurc`
  follows it.

## 0.4.3 - 2026-10-25

A maintenance release. The package holds the same files of `src/` as 0.4.2: a game that moves to
it changes a version number.

### Changed

- **The specs run on LuneBlox 0.11.2**, from 0.11.1. It sets the Roblox client 0.744's fast flags,
  which turned `DebugCodegenOptSize` off, and its macOS binaries are built with Clang 21. The
  `@lune` alias in `.luaurc` follows it. Every other tool and CI action was at its latest release.

## 0.4.2 - 2026-10-25

A maintenance release. The package holds the same files of `src/` as 0.4.1: a game that moves to
it changes a version number.

### Changed

- **The toolchain is at its latest releases**: LuneBlox 0.11.1, StyLua 2.6.0 and lefthook 2.2.2.
  StyLua 2.6.0 leaves the tree as it was. LuneBlox 0.11.1's `setup` declares no globals here, since
  the editor settings keep the Roblox types, so every `Enum` stays checked against them.

## 0.4.1 - 2026-10-10

A maintenance release. The package holds the same files of `src/` as 0.4.0: a game that moves to
it changes a version number.

### Changed

- The tools the repository checks itself with are the newest releases: LuneBlox 0.10.16, which runs
  the specs and the mutants, and lefthook 2.2.1.

## 0.4.0 - 2026-10-09

A game can hear of a sentence that did not fit. Nothing else changes: on the first game's
twenty-five tables every answer of 0.3.0 and of this version was compared (105,225 of them: a key
alone, a formatted sentence, a count for each whole number tried, the plural category), and none
differ; a lookup that fits costs what it did.

### Added

- `Text.new` takes `misfit`, a function called when a sentence's arguments do not fit its
  placeholders, the case the reader answers with the bare template since 0.3.0. It is handed the
  key, the locale the reader reads in, the template as read and `string.format`'s message, and
  never the arguments. Closes #4.
  - A reader tells of a key and a template once, so a label redrawn every frame reports once;
    another plural form of the same key is told for itself.
  - The hook runs in a coroutine of its own: one that raises or yields costs the reader nothing,
    and the template is returned either way.
  - `Label`, `Said.read` and `Localize` format through the reader they are given, so they are
    covered by that reader's hook and take no option of their own.
  - Without `misfit` the reader does what 0.3.0 did, and keeps no memory.
- `LocaleBlox.Misfit` and `Text.Misfit`: the hook's type.

## 0.3.0 - 2026-10-09

A reader that never raises, a lint that reads code as code, and the same words as 0.2.0: on the
first game's twenty-five tables every answer of the two versions was compared, and none differ.

### Changed

- `Text.get` and `Text.count` never raise. Arguments that do not fit the placeholders (a `%d`
  handed a word, an argument short, a `nil`) give the bare template back; in 0.2.0 the call
  raised. A game that caught that error to learn of a bad sentence no longer hears of it: nothing
  reports the failure yet (issue #4), and the lint stays the gate.
- `Plural.category`: a fractional count is "other" in every locale (CLDR: a fraction agrees with
  no noun); it was rounded down before. Whole counts are as they were.
- `Usage.check` reads code as code. A key may stand in single quotes or backticks as well as in
  double quotes, and a comment is not read: `--` to the end of its line, and a `--[[ ]]` or
  `--[=[ ]=]` block. A name in a comment is no longer judged, and a key that only a comment names
  is no longer counted as used. Two dashes inside a string open no comment.
- `Parse.specifiers`, and the specifiers `Written` leaves out of its script check, are the ones
  Luau's `string.format` takes: a conversion of `c d e E f g G i o q s u x X`, or `*`. A lone `%`
  of plain text ("Save 50% today") is no longer a specifier, and neither is `%p` or any other
  letter the VM refuses; `%*` now is one. In 0.2.0 both took any letter after a percent.
- Every module table is frozen, and so is the table the package returns. A reader is still the
  caller's own table.
- The sources are written with `local` for every binding; 0.2.0 used `const`. Luau reads both,
  and 0.2.0 ran in a live game as it was, so nothing changes for a game that installs the
  package. `Parse.opens` and `Parse.source` read a table declared with either word.

### Added

- `Parse.SPECIFIER`: the Lua pattern of one `string.format` specifier, the one `Parse`, `Lint`
  and `Written` share.

### Fixed

- `Localize` drops a label's listeners when its instance is destroyed, instead of holding a dead
  instance's connections.

### Faster

- A sentence with up to three arguments, and a count with up to two beside it, are formatted
  without a table made to hold the arguments. With more, the call is 0.2.0's with the guard
  around it. The lookup of a key alone is as it was.
- `Usage.check` walks a source once with plain searches; over the first game's 534 files it costs
  what 0.2.0's did, with the comments now left out.

### Known, not fixed

- A sentence that does not fit shows its bare template and nothing reports it (issue #4).
- `Usage.check` walks strings to tell a comment from text, and does not follow a backtick string
  nested inside another's `{}`; a `--` after such a nesting may be read on the wrong side.

## 0.2.0 - 2026-10-07

What the first game still kept beside the package, made general: the names of a game's things, and
a server's sentences. Nothing here names a game or one of its kinds of thing.

### Added

- `Names`: display names by locale and id, with `get`, `coverage` and `keys`. A locale with no
  table, and an id its table lacks or leaves empty, show the id.
- `Text.new` takes `names`, by kind: `{ <kind> = "<id>" }` is then an argument of `get` and
  `count`, and `name(kind, id)` a lookup. A table argument that is neither a key nor a known thing
  is left as it came.
- `Text.new` takes `locale`: the table to read, used as given in place of what `localeId` resolves
  to. For a server writing in one locale and for a spec walking every table.
- `Said`: a sentence as a key and its arguments in one string, over the game's own codec, with
  `encode`, `decode`, `read`, `same` and `copy`.
- `Label` and `Localize`: a server's text on a replicated instance as a sentence, and the client's
  rewrite of it. The instance and the collection service are arguments; neither module reads a
  service.
- `Lint.names`: the faults of a kind's name tables.
- `Parse.opens(line)`, and `Parse.source` reads a table whose type is written out
  (`local names: { [string]: string } = {`), which is the shape of a names file.

### Changed

- No file names a game any more: the examples and the specs' words are neutral ones.

### Kept as they were, on purpose

- `es-ES`, `pt-PT` and `fr-CA` have a singular, and a locale with no table counts by English's
  rules. The first game's own copy differed in both; neither showed on its data, and these are
  the languages' rules.

## 0.1.1 - 2026-10-06

### Fixed

- `Lint.tables` and `Written.check` take a game's own `Tables` as well as what `Parse.source`
  read. In 0.1.0 their parameter was keyed by `string`, so a spec that handed them the tables it
  requires failed the type gate under the new solver, and only a cast would pass it. The first
  game to pin the package found it; the consumer file now makes both calls.

## 0.1.0 - 2026-10-06

The locale machinery of a live game as a package: the same routing, the same plural rules and the
same lint, with every seam to the game cut. A module reads nothing of the game it is in.

### Added

- `Text.new`: one reader per client, bound to a game's tables, its plural forms and a LocaleId.
  `get` formats a key and looks up an argument that is itself a key; `count` picks the form that
  agrees with a number; `data` reads a piece of game data by its key; `has`, `locale`, `localeId`
  and `isRtl` say what the reader holds.
- `Locale.localeFor`: a Roblox LocaleId to one of twenty-five locales. Belarusian and Kazakh read
  Russian, Tagalog reads Filipino, Chinese is routed by script, Spanish of Spain, Portuguese of
  Portugal and French of Canada have their own tables, and anything unknown reads English.
- `Locale.router`: the lookup that falls back from the locale to English to the key itself, and
  `Locale.isRtl`, `Locale.ALL`.
- `Plural.category`: the CLDR category of a whole count.
- `Keys.of`: the text key of a piece of game data.
- `Parse.source`, `Parse.specifiers`: tables read out of a Luau source as text.
- `Lint.tables`, `Lint.plurals`: key parity both ways, placeholder parity, no empty string, no
  combining acute accent, the two Chinese scripts kept apart, and the plural overlay held to
  English.
- `Written.check`, `Written.one`: valid encoding, every locale in its own script, Arabic that
  starts with an Arabic letter and holds no Latin word.
- `Usage.check`: the code and the English table name the same keys.

### Changed from the game's own copy

- The reader is made by `Text.new(options)` from a LocaleId, in place of a module that read
  `Players.LocalPlayer` and a `DevLocale` attribute of Workspace when it loaded.
- The lint is functions over text and tables that return their problems, in place of three scripts
  that read a fixed folder and exited. The Latin a game keeps on purpose and the first words of
  its data keys are options, in place of lists that named that game's.
- The three regional locales count as their languages do: `fr-CA` counts zero with one, and `es-ES`
  and `pt-PT` have a singular. In the game's own copy they had one form.
- A locale that ships no table counts in English by English's rules, when English has forms.
- `Lint.tables` names a Chinese glyph of the wrong script by its code point.
- `Locale.router` refuses tables without English by name, in place of failing at the first lookup.

### Not done

- Nothing in this repository runs in Roblox. Every module is plain Luau and runs on LuneBlox, the
  Luau version Roblox runs. Before this release the sources were mounted once into a test place
  and required in a real server, where every module answered; no game has shipped with it.
- Not ported: `Said`, which carried a server's sentence as a key and arguments in an attribute or a
  tagged instance, and the creature names with their checks. A game sends keys over its own wire.
  (Both came in 0.2.0, made general: `Said`, `Label`, `Localize` and `Names`.)
- `Parse.source` reads one shape of table: one `key = "value",` a line, one tab deep. A value that
  spans lines or is built by an expression is not read.
- `Usage.check` knows a key by its shape, a lowercase word and then a capital. A key that is one
  lowercase word is never found in code and is always reported unused.
- No Wally package, no `.rbxm` and no roblox-ts typings.

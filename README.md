<img src="./assets/banner.svg" width="100%" alt="lingua — localization for Roblox games, in Luau" />

# lingua

Lightweight localization for Roblox games, written in strict Luau.

Most localization helpers stop at `if count == 1`. That works in English and breaks in Russian, Ukrainian, Polish and many other languages, where the noun changes with the number: *1 яблоко, 3 яблока, 5 яблок, 21 яблоко*. **lingua** follows the Unicode CLDR plural rules, so every player reads a correct sentence.

## Features

- **Fallback chains** — `pt-br` → `pt` → default language, resolved automatically.
- **Interpolation** — `"Hello, {name}!"`, with missing values left visible instead of crashing.
- **CLDR plural rules** — `one / few / many / other` for EN, PT, ES, FR, DE, IT, RU, UK, ZH, JA, KO; register more with one function.
- **Missing-key reporting** — each missing key warns once, so the console stays readable.
- **Strict typing** — `--!strict` throughout, with exported types for catalogs and variables.
- **No dependencies** — one `ModuleScript` folder; works on server and client.

## Usage

```lua
local Lingua = require(ReplicatedStorage.Packages.Lingua)

local lingua = Lingua.new({
	en = {
		welcome = "Welcome, {name}!",
		coins = { one = "{count} coin", other = "{count} coins" },
	},
	pt = {
		welcome = "Bem-vindo, {name}!",
		coins = { one = "{count} moeda", other = "{count} moedas" },
	},
	ru = {
		welcome = "Добро пожаловать, {name}!",
		coins = { one = "{count} монета", few = "{count} монеты", many = "{count} монет", other = "{count} монеты" },
	},
}, "en")

lingua:t("pt-BR", "welcome", { name = "Ana" })   --> Bem-vindo, Ana!
lingua:plural("ru", "coins", 3)                 --> 3 монеты
lingua:plural("ru", "coins", 25)                --> 25 монет

-- Uses the language the player set in their Roblox client
local t = lingua:forPlayer(player)
label.Text = t("welcome", { name = player.DisplayName })
```

### Plural categories

| Language | Rule | Example |
| --- | --- | --- |
| English, Spanish | `one` for 1 | 1 coin · 2 coins |
| Portuguese, French | `one` for 0 and 1 | 0 moeda · 1 moeda · 2 moedas |
| Russian, Ukrainian | `one` · `few` · `many` | 1 монета · 3 монеты · 5 монет · 21 монета |
| Chinese, Japanese, Korean | `other` only | 3 枚金币 |

Add a language that is not built in:

```lua
Lingua.Plural.register("pl", function(n)
	-- your CLDR rule here
	return "other"
end)
```

## Installation

**Rojo** — copy `src/` into your project, or sync `default.project.json`.

**Studio** — create a `ModuleScript` named `Lingua` with the contents of `src/init.luau`, and a child `ModuleScript` named `Plural` with `src/Plural.luau`.

## Tests

`tests/Lingua.spec.luau` uses [TestEZ](https://github.com/Roblox/testez). It covers fallback, interpolation and the Russian, Portuguese and cross-language plural cases.

## License

MIT

--!strict
--[[
	Lingua — localização leve para jogos Roblox.

	- Cadeia de fallback: "pt-br" → "pt" → idioma padrão
	- Interpolação: "Olá, {name}!"
	- Plurais corretos segundo o CLDR (inclui one/few/many do russo e do ucraniano)
	- Funciona no servidor e no cliente; não depende de serviços externos
]]

local Plural = require(script.Plural)

export type Vars = { [string]: string | number }
export type Forms = { [string]: string } -- { one = "...", few = "...", many = "...", other = "..." }
export type Entry = string | Forms
export type Catalog = { [string]: Entry }

local Lingua = {}
Lingua.__index = Lingua

export type Lingua = typeof(setmetatable(
	{} :: {
		default: string,
		catalogs: { [string]: Catalog },
		missing: { [string]: boolean },
	},
	Lingua
))

local function normalize(locale: string): string
	return (string.gsub(string.lower(locale), "_", "-"))
end

--[[ Cria um tradutor. `catalogs` é indexado por código de idioma. ]]
function Lingua.new(catalogs: { [string]: Catalog }, default: string?): Lingua
	local normalized: { [string]: Catalog } = {}
	for locale, catalog in catalogs do
		normalized[normalize(locale)] = catalog
	end
	return setmetatable({
		default = normalize(default or "en"),
		catalogs = normalized,
		missing = {},
	}, Lingua)
end

--[[ Ordem de busca para um idioma: completo → base → padrão (sem repetições). ]]
function Lingua.chain(self: Lingua, locale: string): { string }
	local full = normalize(locale)
	local base = string.match(full, "^(%a+)") or full
	local out: { string } = {}
	for _, candidate in { full, base, self.default } do
		if not table.find(out, candidate) then
			table.insert(out, candidate)
		end
	end
	return out
end

-- Procura a chave seguindo a cadeia; devolve a entrada e o idioma onde foi achada.
local function lookup(self: Lingua, locale: string, key: string): (Entry?, string)
	for _, candidate in self:chain(locale) do
		local catalog = self.catalogs[candidate]
		local entry = catalog and catalog[key]
		if entry ~= nil then
			return entry, candidate
		end
	end
	return nil, self.default
end

local function interpolate(text: string, vars: Vars?): string
	if not vars then
		return text
	end
	return (string.gsub(text, "{([%w_]+)}", function(name: string): string?
		local value = vars[name]
		return if value ~= nil then tostring(value) else nil -- nil mantém "{name}" visível
	end))
end

local function reportMissing(self: Lingua, locale: string, key: string)
	local id = locale .. ":" .. key
	if not self.missing[id] then
		self.missing[id] = true
		warn(`[Lingua] chave ausente "{key}" para "{locale}"`)
	end
end

--[[ Traduz uma chave. Se não existir em nenhum idioma da cadeia, devolve a própria chave. ]]
function Lingua.t(self: Lingua, locale: string, key: string, vars: Vars?): string
	local entry = lookup(self, locale, key)
	if entry == nil then
		reportMissing(self, locale, key)
		return key
	end
	if typeof(entry) == "table" then
		return interpolate(entry.other or key, vars)
	end
	return interpolate(entry, vars)
end

--[[
	Traduz uma chave com formas plurais escolhendo a forma pela contagem.
	`{count}` fica disponível automaticamente na frase.
]]
function Lingua.plural(self: Lingua, locale: string, key: string, count: number, vars: Vars?): string
	local entry, foundIn = lookup(self, locale, key)
	if entry == nil then
		reportMissing(self, locale, key)
		return key
	end
	local merged: Vars = { count = count }
	if vars then
		for name, value in vars do
			merged[name] = value
		end
	end
	if typeof(entry) == "string" then
		return interpolate(entry, merged)
	end
	-- a regra usada é a do idioma onde a frase foi encontrada
	local category = Plural.category(foundIn, count)
	local form = entry[category] or entry.other or key
	return interpolate(form, merged)
end

--[[ Atalho para usar o idioma configurado no cliente do jogador. ]]
function Lingua.forPlayer(self: Lingua, player: Player): (key: string, vars: Vars?) -> string
	local locale = player.LocaleId
	return function(key: string, vars: Vars?): string
		return self:t(locale, key, vars)
	end
end

Lingua.Plural = Plural

return Lingua

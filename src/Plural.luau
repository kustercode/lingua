--!strict
--[[
	Plural
	Regras de plural do CLDR (Unicode) para números inteiros e decimais.
	Retorna a categoria usada para escolher a forma certa da frase.
]]

export type Category = "zero" | "one" | "two" | "few" | "many" | "other"

local Plural = {}

local function isInteger(n: number): boolean
	return n == math.floor(n)
end

-- Cada regra recebe o valor absoluto do número.
local RULES: { [string]: (number) -> Category } = {
	-- inglês, espanhol: "one" só para exatamente 1
	en = function(n)
		return if n == 1 then "one" else "other"
	end,
	es = function(n)
		return if n == 1 then "one" else "other"
	end,
	-- português (BR) e francês: 0 e 1 são singulares ("0 item", "1 item")
	pt = function(n)
		return if isInteger(n) and n <= 1 then "one" else "other"
	end,
	fr = function(n)
		return if n < 2 then "one" else "other"
	end,
	-- russo e ucraniano: one / few / many (1 яблоко, 2 яблока, 5 яблок)
	ru = function(n)
		if not isInteger(n) then
			return "other"
		end
		local mod10, mod100 = n % 10, n % 100
		if mod10 == 1 and mod100 ~= 11 then
			return "one"
		elseif mod10 >= 2 and mod10 <= 4 and (mod100 < 12 or mod100 > 14) then
			return "few"
		end
		return "many"
	end,
	-- chinês: sem flexão de número
	zh = function(_n)
		return "other"
	end,
}
RULES.uk = RULES.ru
RULES.ja = RULES.zh
RULES.ko = RULES.zh
RULES.de = RULES.en
RULES.it = RULES.en

--[[
	Devolve a categoria de plural para um idioma.
	Aceita códigos completos ("pt-br", "ru-RU") e usa só a língua base.
]]
function Plural.category(locale: string, n: number): Category
	local base = string.lower(string.match(locale, "^(%a+)") or locale)
	local rule = RULES[base] or RULES.en
	return rule(math.abs(n))
end

--[[ Permite registrar uma regra para um idioma que não está na lista. ]]
function Plural.register(language: string, rule: (number) -> Category)
	RULES[string.lower(language)] = rule
end

return Plural

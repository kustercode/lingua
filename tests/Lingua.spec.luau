--!strict
-- Testes no formato TestEZ. Rode com o TestEZ no Roblox Studio (ver README).
return function()
	local Lingua = require(script.Parent.Parent.src)

	local lingua = Lingua.new({
		en = {
			greeting = "Hello, {name}!",
			apples = { one = "{count} apple", other = "{count} apples" },
		},
		pt = {
			greeting = "Olá, {name}!",
			apples = { one = "{count} maçã", other = "{count} maçãs" },
		},
		ru = {
			apples = { one = "{count} яблоко", few = "{count} яблока", many = "{count} яблок", other = "{count} яблока" },
		},
		zh = {
			greeting = "你好，{name}！",
		},
	}, "en")

	describe("t", function()
		it("interpola variáveis", function()
			expect(lingua:t("pt", "greeting", { name = "Ana" })).to.equal("Olá, Ana!")
		end)
		it("cai do regional para o idioma base", function()
			expect(lingua:t("pt-BR", "greeting", { name = "Ana" })).to.equal("Olá, Ana!")
		end)
		it("cai para o idioma padrão", function()
			expect(lingua:t("ru", "greeting", { name = "Ivan" })).to.equal("Hello, Ivan!")
		end)
		it("devolve a chave quando não existe", function()
			expect(lingua:t("en", "nope")).to.equal("nope")
		end)
		it("mantém placeholders sem valor", function()
			expect(lingua:t("zh", "greeting")).to.equal("你好，{name}！")
		end)
	end)

	describe("plural", function()
		it("russo: one / few / many", function()
			expect(lingua:plural("ru", "apples", 1)).to.equal("1 яблоко")
			expect(lingua:plural("ru", "apples", 3)).to.equal("3 яблока")
			expect(lingua:plural("ru", "apples", 5)).to.equal("5 яблок")
			expect(lingua:plural("ru", "apples", 11)).to.equal("11 яблок")
			expect(lingua:plural("ru", "apples", 21)).to.equal("21 яблоко")
		end)
		it("português trata 0 como singular", function()
			expect(lingua:plural("pt-br", "apples", 0)).to.equal("0 maçã")
			expect(lingua:plural("pt", "apples", 2)).to.equal("2 maçãs")
		end)
		it("usa a regra do idioma onde a frase foi encontrada", function()
			-- zh não tem "apples": cai para en, que deve usar a regra do inglês
			expect(lingua:plural("zh", "apples", 1)).to.equal("1 apple")
		end)
	end)
end

--!strict
-- English and Brazilian Portuguese (GT-M03 S05): the same keys, the same blanks to fill in, the same number of lines, and a
-- text that was written once finds its way to the other language and back. And what the boards drew: a picture for every place,
-- and an agent who comes to the side that the player sees.

return function(t: any)
	local GravityLab, GravityTown = game.ReplicatedStorage.GravityLab, game.ReplicatedStorage.GravityTown
	local Client = game.StarterPlayer.StarterPlayerScripts.GravityTownClient
	local Language = require(GravityLab.Language)
	local Strings = require(GravityLab.Strings)
	local UptownStrings = require(GravityTown.UptownStrings)
	local PortugueseStrings = require(GravityTown.PortugueseStrings) :: { [string]: string }
	local PortugueseWards = require(GravityTown.PortugueseWards) :: { [string]: string }
	local ExplorationRules = require(GravityTown.ExplorationRules)
	local test, expect = t.test, t.expect

	local function blanks(text: string): string
		local found: { string } = {}
		for name in string.gmatch(text, "{(%w+)}") do
			if not table.find(found, name) then
				table.insert(found, name)
			end
		end
		table.sort(found)
		return table.concat(found, " ")
	end
	local function lines(text: string): number
		return select(2, string.gsub(text, "\n", "")) + 1
	end

	test("the language comes from the player's Roblox, and English is for everybody else", function()
		expect.equal(Language.of("pt-br"), "pt")
		expect.equal(Language.of("pt_BR"), "pt")
		expect.equal(Language.of("en-us"), "en")
		expect.equal(Language.of("es-es"), "en")
		expect.equal(Language.of(nil), "en")
		expect.equal(Language.get(), "en") -- the server speaks English
	end)

	test("no Portuguese for a key that does not exist, and none twice", function()
		local unknown, twice = {}, {}
		for _, words in { PortugueseStrings, PortugueseWards } do
			for key in words do
				if not UptownStrings.has(key) then
					table.insert(unknown, key)
				end
			end
		end
		for key in PortugueseStrings do
			if PortugueseWards[key] then
				table.insert(twice, key)
			end
		end
		expect.equal(table.concat(unknown, " "), "")
		expect.equal(table.concat(twice, " "), "")
	end)

	test("both languages have the same blanks and the same number of lines", function()
		local wrong = {}
		for _, words in { PortugueseStrings, PortugueseWards } do
			for key, text in words do
				local english = UptownStrings.get(key)
				if blanks(english) ~= blanks(text) or lines(english) ~= lines(text) then
					table.insert(wrong, key)
				end
			end
		end
		local labEnglish, labPortuguese = Strings.both()
		for key, text in labPortuguese do
			if labEnglish[key] == nil or blanks(labEnglish[key]) ~= blanks(text) then
				table.insert(wrong, key)
			end
		end
		expect.equal(table.concat(wrong, " "), "")
	end)

	test("what the displays of the island say is there in Portuguese", function()
		local missing = {}
		for _, start in { "trials.", "explore.", "found.", "party.", "lesson.", "ex.", "rescue.", "pulse." } do
			for key in UptownStrings.portugueseGaps(start) do
				local words = string.gsub(UptownStrings.get(key), "{%w+}", "")
				local name = string.sub(key, 1, 3) == "ex." and string.sub(key, -5) ~= ".hint" -- the name of a place stays as it is
				if string.find(words, "%l") and not name then
					table.insert(missing, key)
				end
			end
		end
		table.sort(missing)
		expect.equal(table.concat(missing, " "), "")
	end)

	test("a text that was written once finds the other language, and the way back", function()
		local over, back = UptownStrings.swap("en", "pt"), UptownStrings.swap("pt", "en")
		for _, key in { "menu.language", "explore.group.PLACE", "trials.train.CONTROL", "party.train", "asc.safety" } do
			if UptownStrings.has(key) then
				local english, portuguese = UptownStrings.get(key), UptownStrings.portuguese(key)
				expect.equal(over[english], portuguese)
				expect.truthy(back[portuguese :: string] ~= nil)
			end
		end
		for text in over do
			expect.equal(string.find(text, "{", 1, true), nil)
		end
	end)

	test("every place, secret and orbit has an engraving", function()
		local Engravings = require(Client.Engravings)
		local bare = {}
		for _, place in ExplorationRules.Places do
			if not Engravings.has((place :: any).id) then
				table.insert(bare, (place :: any).id)
			end
		end
		for _, entry in ExplorationRules.Entries do
			if entry.group == "FIND" and not Engravings.has(entry.id) then
				table.insert(bare, entry.id)
			end
		end
		expect.equal(table.concat(bare, " "), "")
		expect.truthy(Engravings.has("STONE"))
	end)

	test("the agent kneels where the player sees it, never behind their back and never in the wrong height", function()
		local FirstLesson = require(Client.FirstLesson)
		local home, feet = Vector3.new(45.5, 120, 13.5), Vector3.new(36, 122.9, 21)
		for step = 0, 11 do
			local look = CFrame.Angles(0, math.rad(step * 30), 0).LookVector
			local side = FirstLesson.sideFor(home, feet, look)
			expect.near(side.Magnitude, 1, 0.001)
			expect.truthy(side:Dot(look) < 0.5)
			local stands = FirstLesson.beside(CFrame.new(home), feet, side)
			expect.near(stands.Position.Y, 120, 0.001)
			expect.truthy((stands.Position - Vector3.new(feet.X, 120, feet.Z)).Magnitude < 3.5)
			expect.truthy(stands.LookVector:Dot(-side) > 0.99)
		end
	end)
end

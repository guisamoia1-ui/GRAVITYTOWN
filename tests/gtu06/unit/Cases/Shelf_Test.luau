--!strict
-- K4: the city is not downloaded by whoever only stands in one street. The rules of the shelf that hands it out.

return function(t: any)
	local ArtPost = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.ArtPost)
	local ArtShelf = require(game.ServerScriptService.GravityTownServer.ArtShelf)
	local CityMap = require(game.ReplicatedStorage.GravityTown.CityMap)
	local test, expect = t.test, t.expect
	local data, shelf = game.ReplicatedStorage.GT002ArtData, game.ServerStorage.GT002ArtShelf
	local index = game:GetService("HttpService"):JSONDecode(data.Index.Value)

	test("only what a ward is drawn with waits on the shelf, and nothing is in both places", function()
		for _, piece in shelf:GetChildren() do
			expect.equal(piece.ClassName, "StringValue")
			expect.truthy(ArtShelf.modelOf(piece.Name))
			expect.equal(data:FindFirstChild(piece.Name), nil)
		end
		ArtShelf.load()
		for _, name in index.shelf do
			expect.truthy(string.find(name, "^Gear") == nil) -- what people wear comes first
			if string.find(name, "^Far") then -- a horizon belongs to one side of the city (GT-D02); what is seen of or from neutral ground, to both (GT-W01)
				local side: string? = nil
				for _, ward in ArtShelf.wardsOf(name) do
					local region = CityMap.regionOf(ward)
					if region ~= "NEUTRAL" and CityMap.regionOf(string.sub(name, 4)) ~= "NEUTRAL" then
						side = side or region
						expect.equal(region, side)
					end
				end
				expect.truthy(#ArtShelf.wardsOf(name) > 0)
			end
		end
		local first, later = 0, 0
		for _, piece in data:GetChildren() do
			first += #piece.Value
		end
		for _, piece in shelf:GetChildren() do
			later += #piece.Value
		end
		print(string.format("[Shelf_Test] %.1f MB with everybody who joins, %.1f MB only for whoever goes there", first / 1e6, later / 1e6))
		expect.truthy(later > first)
	end)

	test("nothing but the name of a model of the shelf is understood", function()
		for _, name in { "Index", "GT002ArtShelf", "../Index", "m.ShellROOFLINE.Paint.1", "", string.rep("A", 1000) } do
			expect.equal(ArtShelf.has(name), false)
		end
		for _, odd in { 1, true, {}, 0 / 0 } :: { any } do
			expect.equal(ArtShelf.has(odd), false)
		end
		expect.equal(ArtShelf.modelOf("t.PavingStone.1"), nil)
		expect.equal(ArtShelf.modelOf("m.ShellROOFLINE.Paint.12"), "ShellROOFLINE")
	end)

	test("the budget fills up with time and never beyond its limit", function()
		expect.equal(ArtShelf.refill(0, 3), 3 * ArtShelf.BYTES_PER_SECOND)
		expect.equal(ArtShelf.refill(0, 1e9), ArtShelf.BUDGET_BYTES)
		expect.equal(ArtShelf.refill(5, -10), 5)
	end)

	test("the drawings go out at a steady pace, and a quiet hour is not saved up for a flood", function()
		local pace = ArtShelf.PACE_BYTES
		expect.equal(ArtShelf.clearAfter(0, 100, pace), 101)
		expect.equal(ArtShelf.clearAfter(103, 100, pace), 104)
		for _, piece in shelf:GetChildren() do
			expect.truthy(#piece.Value / pace < 0.25) -- the longest a message of the game waits behind one piece
		end
	end)

	test("the richest ward fits the budget and the cache at once", function()
		local bytes: { [string]: number } = {}
		for _, piece in shelf:GetChildren() do
			local name = ArtShelf.modelOf(piece.Name) :: string
			bytes[name] = (bytes[name] or 0) + #piece.Value
		end
		for id in index.wards do
			local pack = game:GetService("HttpService"):JSONDecode(data[`Ward.{id}`].Value)
			local sum = bytes[`Shell{id}`]
			for _, name in pack.modules do
				sum += bytes[name] or 0
			end
			expect.truthy(sum < ArtShelf.BUDGET_BYTES / 2 and sum < ArtPost.CACHE_BYTES / 2)
		end
	end)

	test("the cache forgets what was not used for the longest time, and only as much as it must", function()
		local sizes = { A = { bytes = 10, usedAt = 1 }, B = { bytes = 10, usedAt = 3 }, C = { bytes = 10, usedAt = 2 } }
		expect.equal(table.concat(ArtPost.toForget(sizes, 30, 5, 40), " "), "")
		expect.equal(table.concat(ArtPost.toForget(sizes, 30, 5, 30), " "), "A")
		expect.equal(table.concat(ArtPost.toForget(sizes, 30, 15, 30), " "), "A C")
	end)
end

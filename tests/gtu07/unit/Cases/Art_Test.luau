--!strict
-- L1: drawing the town never holds a frame, and nobody gets more of it than their place and their share.

return function(t: any)
	local ArtDecoder = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.ArtDecoder)
	local ArtShelf = require(game.ServerScriptService.GravityTownServer.ArtShelf) :: any
	local Atlas = require(game.ReplicatedStorage.GravityTown.Atlas)
	local MeshFiller = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.MeshFiller)
	local EncodingService, HttpService = game:GetService("EncodingService"), game:GetService("HttpService")
	local test, expect = t.test, t.expect
	local data, shelf = game.ReplicatedStorage.GT002ArtData, game.ServerStorage.GT002ArtShelf
	local index = HttpService:JSONDecode(data.Index.Value)

	-- The heaviest mesh of the city, in pieces.
	local function heaviest(): (string, { string })
		local best, bestPieces = "", 0
		for _, piece in shelf:GetChildren() do
			local name, number = string.match(piece.Name, "^(.+)%.(%d+)$")
			if tonumber(number) :: number > bestPieces then
				best, bestPieces = name :: string, tonumber(number) :: number
			end
		end
		local pieces = {}
		for i = 1, bestPieces do
			pieces[i] = shelf[`{best}.{i}`].Value
		end
		return best, pieces
	end

	-- Takes what an EditableMesh takes and hands out ids that never look like positions in a list.
	local function newMesh(): any
		local mesh = { values = {} :: { [Enum.MeshAttribute]: { any } }, faces = {} :: { any }, byFace = {} :: { [number]: { any } }, calls = 0, longest = 0 }
		function mesh.BatchAdd(self: any, attribute: Enum.MeshAttribute, values: { any }, _alphas: any): { number }
			self.calls += 1
			self.longest = math.max(self.longest, #values)
			local list = self.values[attribute] or {}
			self.values[attribute] = list
			local ids = {}
			for _, value in values do
				table.insert(list, value)
				table.insert(ids, attribute.Value * 1000000 + #list * 3)
			end
			return ids
		end
		function mesh.BatchSetFaceAttributes(self: any, faceIds: { number }, corners: { any })
			assert(#faceIds == #corners, "one set of corners for each face")
			for i, id in faceIds do
				self.byFace[id] = self.byFace[id] or {}
				table.insert(self.byFace[id], corners[i])
			end
		end
		return mesh
	end

	test("GT-U07-E1 a mesh decoded piece by piece and in portions is the same mesh", function()
		local _, pieces = heaviest()
		local whole = EncodingService:Base64Decode(buffer.fromstring(table.concat(pieces)))
		local size = 0
		local at = buffer.create(buffer.len(whole))
		for _, piece in pieces do
			expect.equal(#piece % 4, 0) -- a whole number of Base64 groups, or the pieces could not be decoded alone
			local part = EncodingService:Base64Decode(buffer.fromstring(piece))
			buffer.copy(at, size, part)
			size += buffer.len(part)
		end
		expect.equal(size, buffer.len(whole))
		expect.truthy(buffer.tostring(at) == buffer.tostring(whole))
		local breaths = 0
		local source = ArtDecoder.mesh(whole, function()
			breaths += 1
		end)
		expect.truthy(breaths >= (#source.positions + #source.triangles) // 512 - 1)
		local mesh = newMesh()
		MeshFiller.fill(mesh, source, function() end)
		expect.equal(#mesh.values[Enum.MeshAttribute.Vertex], #source.positions)
		expect.equal(#mesh.values[Enum.MeshAttribute.Normal], #source.normals)
		expect.equal(#mesh.values[Enum.MeshAttribute.UV], #source.uvs)
		expect.equal(#mesh.values[Enum.MeshAttribute.Face], #source.triangles)
		local wrong = 0
		for i, corners in mesh.values[Enum.MeshAttribute.Face] do
			local triangle, others = source.triangles[i], mesh.byFace[Enum.MeshAttribute.Face.Value * 1000000 + i * 3]
			for corner = 1, 3 do
				local vertex = (corners[corner] - Enum.MeshAttribute.Vertex.Value * 1000000) / 3
				local normal = (others[1][corner] - Enum.MeshAttribute.Normal.Value * 1000000) / 3
				local uv = (others[2][corner] - Enum.MeshAttribute.UV.Value * 1000000) / 3
				wrong += if vertex == triangle[corner] and normal == vertex and uv == vertex then 0 else 1
			end
		end
		expect.equal(wrong, 0)
		expect.truthy(mesh.longest <= MeshFiller.AT_ONCE)
	end)

	test("no portion of the work on the heaviest mesh is long enough to be seen", function()
		local name, pieces = heaviest()
		local worst, last = 0, os.clock()
		local function breathe()
			worst = math.max(worst, os.clock() - last)
			last = os.clock()
		end
		local source = ArtDecoder.mesh(EncodingService:Base64Decode(buffer.fromstring(table.concat(pieces))), nil)
		local editable = game:GetService("AssetService"):CreateEditableMesh()
		last = os.clock()
		MeshFiller.fill(editable, source, breathe)
		print(string.format("[Art_Test] %s: %d triangles, longest portion %.1f ms", name, #source.triangles, worst * 1000))
		editable:Destroy()
		expect.truthy(worst < 0.008)
	end)

	test("every model of the shelf is given for the wards that are drawn with it, and for no other place", function()
		ArtShelf.load()
		local seen: { [string]: boolean } = {}
		for _, name in index.shelf do
			local wards = ArtShelf.wardsOf(name)
			expect.truthy(#wards >= 1)
			for _, ward in wards do
				if Atlas.map.charts[ward] == nil then
					error(`{name} is given for {ward}, which is no ward`)
				end
				seen[ward] = true
			end
		end
		for ward in index.wards do
			if not seen[ward] then
				error(`nothing is given for {ward}`)
			end
			local node = Atlas.map.charts[ward].nodes[1]
			expect.equal(ArtShelf.distance(`Shell{ward}`, node), 0)
			expect.truthy(ArtShelf.distance(`Shell{ward}`, node + Vector3.new(0, 0, 5000)) > ArtShelf.NEAR_STUDS)
		end
	end)

	test("the budget belongs to the account: leaving and coming back does not fill it", function()
		local somebody = -7070
		expect.equal(ArtShelf.spend(somebody, ArtShelf.BUDGET_BYTES - 1000), true)
		ArtShelf.forgetFull(os.clock()) -- what happens whenever somebody joins
		expect.equal(ArtShelf.spend(somebody, 2e6), false)
		ArtShelf.forgetFull(os.clock() + ArtShelf.BUDGET_BYTES / ArtShelf.BYTES_PER_SECOND + 1) -- by then it is full again, and forgotten
		expect.equal(ArtShelf.spend(somebody, 2e6), true)
	end)

	test("the server gives drawings from further away than the client asks for them", function()
		expect.truthy(ArtShelf.NEAR_STUDS > 420 + 100)
	end)

	test("GT-U07-N1 the next piece leaves when the ones before it have arrived, and nothing a client says opens the window wider", function()
		local window = ArtShelf.WINDOW_BYTES
		expect.truthy(window < ArtShelf.PACE_BYTES / 4)
		expect.equal(ArtShelf.mayGo(0, 0, 10 * window), true) -- alone, whatever its size
		expect.equal(ArtShelf.mayGo(window, 0, 1), false)
		expect.equal(ArtShelf.mayGo(window, 1, 1), true)
		expect.equal(ArtShelf.hear(100, 40, 70), 70)
		expect.equal(ArtShelf.hear(100, 40, 1e12), 100) -- no further than what was sent
		expect.equal(ArtShelf.hear(100, 40, math.huge), 100)
		expect.equal(ArtShelf.hear(100, 40, 10), 40) -- and never back
		for _, odd in { 0 / 0, "70", true, {}, -math.huge } :: { any } do
			expect.equal(ArtShelf.hear(100, 40, odd), 40)
		end
		for _, piece in shelf:GetChildren() do
			expect.truthy(#piece.Value <= window) -- no single piece is longer than what may be on its way
		end
	end)

	test("one message of the drawings is short on the server's wire too, and five players at once keep their pace", function()
		expect.truthy(ArtShelf.SERVER_PACE_BYTES >= 5 * ArtShelf.PACE_BYTES)
		expect.equal(ArtShelf.clearAfter(10, 10, ArtShelf.SERVER_PACE_BYTES, ArtShelf.SERVER_PACE_BYTES), 11)
		expect.truthy(ArtShelf.UNREAD_BYTES < ArtShelf.BUDGET_BYTES / 4)
	end)
end

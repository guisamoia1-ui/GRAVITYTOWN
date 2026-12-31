--!strict
-- The art data, the carried rigs and the lock pose. What the clients draw is checked by the integration suite, and what
-- it looks like by screenshots.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local GravityConfig = require(ReplicatedStorage.GravityLab.GravityConfig)
local UptownStrings = require(ReplicatedStorage.GravityTown.UptownStrings)
local ArtClient = StarterPlayer.StarterPlayerScripts.GravityTownClient
local ArtDecoder = require(ArtClient.ArtDecoder)
local CameraWalls = require(ArtClient.CameraWalls)
local UptownArt = require(ArtClient.UptownArt)
local CargoArt = require(ServerScriptService.GravityTownServer.CargoArt)

local TORSO = Vector3.new(2, 1.6, 1)

return function(t: any)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")
	local data = ReplicatedStorage.GT002ArtData
	local index = HttpService:JSONDecode(data.Index.Value)
	local art = workspace.GT002Art

	test("decodes a BC1 block, rows top to bottom", function()
		local block = buffer.create(16)
		buffer.writestring(block, 0, "GTT1")
		buffer.writeu16(block, 4, 4)
		buffer.writeu16(block, 6, 4)
		buffer.writeu16(block, 8, 0xF800) -- red
		buffer.writeu16(block, 10, 0x001F) -- blue
		buffer.writeu32(block, 12, 0b01) -- first pixel takes the second colour
		local pixels, size = ArtDecoder.texture(block)
		expect.equal(size, Vector2.new(4, 4))
		expect.equal(buffer.readu32(pixels, 0), 0xFFFF0000) -- A B G R: blue
		expect.equal(buffer.readu32(pixels, 4), 0xFF0000FF) -- red
	end)

	test("refuses a blob of another kind", function()
		expect.throws(function()
			ArtDecoder.mesh(buffer.fromstring("GTT1" .. string.rep("\0", 60)))
		end)
	end)

	test("every piece named in the index is in the place", function()
		local shelf, onShelf = game:GetService("ServerStorage").GT002ArtShelf, {}
		for _, assetName in index.shelf do
			onShelf[assetName] = true
		end
		local function whole(name: string, pieces: number, from: Instance)
			for i = 1, pieces do
				expect.truthy(from:FindFirstChild(`{name}.{i}`))
			end
			expect.equal(from:FindFirstChild(`{name}.{pieces + 1}`), nil)
		end
		for assetName, asset in index.assets do
			for groupName, group in asset.groups do
				whole(`m.{assetName}.{groupName}`, group.pieces, if onShelf[assetName] then shelf else data)
				expect.truthy(group.texture == nil or index.textures[group.texture] ~= nil)
			end
		end
		for name, pieces in index.textures do
			whole(`t.{name}`, pieces, data)
		end
	end)

	test("every origin in the world names a known model and known groups", function()
		local count = 0
		for _, origin in CollectionService:GetTagged("UptownArtOrigin") do
			if origin:IsDescendantOf(art) then
				count += 1
				local asset = index.assets[origin:GetAttribute("Asset")]
				expect.truthy(asset)
				local groups = origin:GetAttribute("Groups")
				for _, group in if groups then string.split(groups, ",") else {} do
					expect.truthy(asset.groups[group])
				end
			end
		end
		expect.truthy(count > 0)
	end)

	onBlock("the server replicates no mesh, and no art part registers as gameplay", function()
		local rails, roofs = 0, 0
		for _, instance in art:GetDescendants() do
			expect.equal(instance:IsA("MeshPart"), false)
			for name, tag in GravityConfig.Tags do
				if name == "Vault" and CollectionService:HasTag(instance, tag) then -- the rails to jump over (GT-B01), and only what is as low as one
					expect.truthy(instance:IsA("BasePart") and instance.Anchored and instance.Size.Y <= 3)
					rails += 1
				elseif name == "Hook" and CollectionService:HasTag(instance, tag) then -- the roofs and decks that the hook holds (GT-B02): solid boxes, never a drawing
					expect.truthy(instance:IsA("BasePart") and instance.Anchored and instance.CanCollide and instance.Transparency == 1)
					roofs += 1
				else
					expect.equal(CollectionService:HasTag(instance, tag), false)
				end
			end
		end
		expect.truthy(rails > 0 and rails < 12)
		expect.truthy(roofs > 0 and roofs < 60)
	end)

	test("a carried cargo has no weight, no collision and one lock state", function()
		for _, kind in { "CargoBoxRoof7", "CrateMedium" } do
			local cargo = CargoArt.newCarry(kind, TORSO, if kind == "CrateMedium" then "MARA'S" else nil)
			for _, part in cargo:GetDescendants() do
				if part:IsA("BasePart") then
					expect.truthy(part.Massless and not part.Anchored)
					expect.truthy(not part.CanCollide and not part.CanQuery and not part.CanTouch)
				end
			end
			expect.equal(cargo:GetAttribute("LockState"), "OPEN")
			cargo:Destroy()
		end
	end)

	test("the lock pose does not drift when it is set many times", function()
		local meshes = {}
		for _, mesh in UptownArt.getMeshes("CargoLock") do
			local copy = mesh:Clone()
			local weld = Instance.new("Weld")
			weld.Name = "ArtWeld"
			weld.Parent = copy
			meshes[copy.Name] = copy
		end
		local list = {}
		for _, mesh in meshes do
			table.insert(list, mesh)
		end
		UptownArt.poseLock(list, "OPEN")
		local open = meshes.Drum.ArtWeld.C1
		expect.near(open.LookVector:Dot(Vector3.new(0, 0, -1)), 1, 1e-5)
		expect.equal(meshes.LampRedGlow.Transparency, 0)
		expect.equal(meshes.LampGreenGlow.Transparency, 1)
		for _ = 1, 50 do
			UptownArt.poseLock(list, "LOCKED")
			UptownArt.poseLock(list, "OPEN")
		end
		expect.near((meshes.Drum.ArtWeld.C1.Position - open.Position).Magnitude, 0, 1e-5)
		UptownArt.poseLock(list, "LOCKED")
		expect.near(meshes.Drum.ArtWeld.C1.LookVector:Dot(open.LookVector), -1, 1e-4)
		expect.equal(meshes.LampRedGlow.Transparency, 1)
		expect.equal(meshes.LampGreenGlow.Transparency, 0)
	end)

	onBlock("the camera stops in front of the houses and nowhere else", function()
		local boxes = CameraWalls.boxes()
		local atMara = Vector3.new(-2, 4.5, -5) -- since GT-B01 both counters stand north and south of the west end of the shelter
		local back = Vector3.new(0, 3.2, -12.1)
		local distance = CameraWalls.distance(atMara, back, boxes)
		expect.truthy(distance < back.Magnitude)
		expect.truthy((atMara + back.Unit * distance).Z > -11.3) -- in front of the houses behind her kiosk
		for _, free in { Vector3.new(12, 3, 0), Vector3.new(-12, 3, 0), Vector3.new(0, 3, 11) } do
			expect.near(CameraWalls.distance(atMara, free, boxes), free.Magnitude, 1e-4)
		end
		-- In the hall: a wall stops the camera, the open height above the belt does not.
		local inHall = Vector3.new(-28, 4.5, 30)
		local house, high = Vector3.new(0, 5, -13), Vector3.new(9, 14, 6)
		local stopped = inHall + house.Unit * CameraWalls.distance(inHall, house, boxes)
		expect.truthy(stopped.Z > 27)
		expect.near(CameraWalls.distance(inHall, high, boxes), high.Magnitude, 1e-4)
		local atLaunch, pastPillar = Vector3.new(-23, 4.5, 4), Vector3.new(15, 3, 7.4)
		expect.truthy(CameraWalls.distance(atLaunch, pastPillar, boxes) < 13)
	end)

	test("the avatar gives way to a camera that a wall holds behind it", function()
		expect.equal(CameraWalls.fade(15), 0)
		expect.equal(CameraWalls.fade(6), 0)
		expect.equal(CameraWalls.fade(0.5), 1)
		expect.truthy(CameraWalls.fade(4) > 0.3 and CameraWalls.fade(4) < 0.7)
	end)

	test("an unknown asset is an error, not an empty model", function()
		expect.equal(UptownArt.has("Nope"), false)
		expect.throws(function()
			UptownArt.getMeshes("Nope")
		end)
	end)

	test("board and sign texts exist", function()
		local count = 0
		for _, sign in CollectionService:GetTagged("UptownSign") do
			local key = sign:GetAttribute("TextKey")
			expect.truthy(UptownStrings.get(key) ~= key)
			count += 1
		end
		expect.truthy(count > 30)
		expect.equal(UptownStrings.get("board.seconds", { seconds = "08" }), "08 SECONDS")
	end)
end

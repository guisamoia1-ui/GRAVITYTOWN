--!strict
-- The sky: a small picture through SkyCodec, and the shapes and places of CloudSea. What it looks like is judged by screenshots.

local EncodingService = game:GetService("EncodingService")
local StarterPlayer = game:GetService("StarterPlayer")

local ArtClient = StarterPlayer.StarterPlayerScripts.GravityTownClient
local CloudSea = require(ArtClient.CloudSea)
local SkyCodec = require(ArtClient.SkyCodec)

-- 16 x 16 with cover, written and read back by tools/blender/sky.py: every kind of token, and steps larger than a byte holds.
local PACKED = table.concat({
	"R1RTMRAAEAAEAAcAeyJhIjoxfQAAAAAQJCQpJikuKiouNS8tLzU7NTIyNTtCPDg2ODxCSUM+Ozs+Q0lKRUFAQUVKTEdFRUdMTktKS05SUFBSVlVWW1tgBAAA",
	"AAgAAAAWAAAAHgAAABYAAAAMAAAA3jZYYg0FCA8ICAgDBwcIGQkXCQ8PCgUFJwkPCBUEGS4JeQcHBwYZCQkJNwcHFwQHCYkLCVkHAwcHdwkLCQdJADkJAAln",
	"VweJCSknBwlnVweJCSkXBwfz//b/EAAJAPb/6f8BAAAAGDU1Ozc7Qjw8QkpDQUNKUktHR0tSW1NOTE5TW2RcVVJSVVxkZV5ZWFleZWZhXl5hZmpmZWZqbmtr",
	"bnNyc3l5gAEAAAACAAAABQAAAAYAAAACAAAABAAAAIgIJwMICgo5GQUXB1c7qQDh/wsAAQAAABg1NTs3O0I8PEJKQ0FDSlJLR0dLUltTTkxOU1tkXFVSUlVc",
	"ZGVeWVhZXmVmYV5eYWZqZmVmam5ra25zcnN5eYABAAAAAgAAAAYAAAAJAAAABQAAAAQAAAB0CAgdBA0DAgkkGQkHCgoHS2cHZrl3OQ0AFAAAAAAAGEVFTUhN",
	"Vk9PVl9XVFdfaWBbW2Bpc2pkYWRqc350bWlpbXR+f3dycHJ3f4F7eHh7gYWBf4GFioeHipGPkZiYoAQAAAAIAAAAGwAAAD4AAABvAAAAKgAAAFWgoKUICAgI",
	"CAgICAUIBQkICAkCCAELCAgbAQgCGAgLCAcIDQgIDQsHAQcLFgQEBhkGCQ0JBgkGBgQXCQ0BCQkKCwcHBScUBgYLCQkBDQkHJQcHCwoHDg4OBxQLCwQXCgQE",
	"BAoHBwkKCQkKCQczOQUlCRoJChoqBQkFKQcJCgQJFwkLBxYpCwsbCQkHFgkKCgcKBgcGFgkHGQQKCQcHJhcLCQkLGwsJCQYXCQoHCgoGBwYGGQcJCysJBwkG",
	"CwkLBgkJBQcHBQkJFhkKCQkKBgoGBwcJ3//f/xAACwALAB4A2//3/wwA8v/b/x4A9//y/wwAIAAgAPb/9v/1//X/",
})
local SUM = 18235011 -- of its bytes, each one times its place (from 1 to 251, again and again)

return function(t: any)
	local test, expect = t.test, t.expect
	local function none() end

	test("reads the picture that sky.py wrote", function()
		local picture = SkyCodec.decode(EncodingService:Base64Decode(buffer.fromstring(PACKED)), none)
		expect.equal(picture.width, 16)
		expect.equal(picture.height, 16)
		expect.equal(picture.notes, '{"a":1}')
		local sum = 0
		for i = 0, buffer.len(picture.pixels) - 1 do
			sum += (i % 251 + 1) * buffer.readu8(picture.pixels, i)
		end
		expect.near(sum, SUM, 2000) -- a few points may fall on the other side of a whole number
	end)

	test("refuses a picture of another kind", function()
		expect.throws(function()
			SkyCodec.decode(buffer.fromstring("GTT1" .. string.rep("\0", 400)), none)
		end)
	end)

	test("a cloud has the sun on the side where it stands", function()
		local function side(picture: string, azimuth: number, name: string, back: boolean)
			local gotName, gotBack = CloudSea.sideOf(picture, azimuth)
			expect.equal(gotName, name)
			expect.equal(gotBack, back)
		end
		side("greatA", 90, "greatA", true) -- in the east the sun is on the right
		side("greatA", 290, "greatDusk", false) -- in the west on the left, and still before the courier
		side("bank", 340, "bank", false)
		side("bank", 200, "bankDusk", true)
		side("field", 200, "field", false)
	end)

	test("the mesh of a cloud is cut from its cell and looks the same from behind", function()
		local card = { cell = { 256, 512, 512, 256 }, top = { 0.5, 0, 0.25 }, low = { 0.75, 1, 1 } }
		local mesh = CloudSea.meshOf(card, 1024, false)
		expect.equal(#mesh.positions, 6)
		expect.equal(#mesh.triangles, 8)
		expect.equal(mesh.uvs[1], Vector2.new(0.25, 0.625))
		expect.equal(mesh.uvs[6], Vector2.new(0.75, 0.75))
		local lowest, highest = mesh.positions[1], mesh.positions[1]
		for _, position in mesh.positions do
			lowest, highest = lowest:Min(position), highest:Max(position)
		end
		expect.near((lowest + highest).Magnitude, 0, 1e-3)
		expect.near(highest.X - lowest.X, 100, 1e-3)
		expect.near(highest.Y - lowest.Y, 50, 1e-3)
		for i = 1, #mesh.triangles, 4 do -- two of a kind, seen from the other side
			expect.equal(mesh.triangles[i][2], mesh.triangles[i + 2][3])
			expect.equal(mesh.triangles[i][3], mesh.triangles[i + 2][2])
		end
	end)

	test("no cloud stands between a courier and the streets", function()
		local count = 0
		for _, layer in CloudSea.Layers do
			for _, place in layer do
				count += 1
				local _, back = CloudSea.sideOf(place.picture, place.azimuth)
				expect.equal(type(back), "boolean")
				if place.reach < 860 then
					expect.truthy(place.y + place.wide * 0.15 < 60)
				end
			end
		end
		expect.truthy(count <= 45)
	end)
end

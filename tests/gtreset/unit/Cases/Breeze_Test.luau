--!strict
-- GT-M03-S06.1C: the wind in the leaves and the button of Fast Mode. Only looks, so only their rules are held here.

return function(t: any)
	local test, expect = t.test, t.expect
	local client = game.StarterPlayer.StarterPlayerScripts.GravityTownClient
	local Breeze = require(client.Breeze)
	local Quality = require(client.Quality)
	local FastLook = require(client.FastLook)
	local WAY = Vector3.new(0.87, 0, 0.49)

	test("Fast Mode: its slabs hold every ward, and a spot under the feet fades with the height", function()
		local charts = require(game.ReplicatedStorage.GravityTown.WardAtlas) :: any
		local slabs = FastLook.slabs(charts)
		expect.truthy(#slabs >= 8 and #slabs <= 24)
		for _, chart in charts do
			for _, volume in chart.limits do
				local at = volume.cframe.Position
				local held = false
				for _, slab in slabs do
					local off, half = (at - slab.CFrame.Position):Abs(), slab.Size / 2
					held = held or (off.X <= half.X and off.Y <= half.Y and off.Z <= half.Z)
				end
				expect.truthy(held)
			end
		end
		expect.equal(#FastLook.slabs({}), 0)
		local wide, left = FastLook.spotAt(0)
		expect.near(wide, 1)
		expect.near(left, 1)
		local wider, less = FastLook.spotAt(12)
		expect.truthy(wider > wide and less < left and less > 0)
		expect.near((select(2, FastLook.spotAt(400))), 0)
	end)

	local function plant(name: string): (any, BasePart)
		local leaves = Instance.new("Part")
		leaves.Name, leaves.Anchored, leaves.Size = "Boughs", true, Vector3.new(14, 10, 14)
		leaves.CFrame = CFrame.new(40, 215, -60)
		local trunk = Instance.new("Part")
		trunk.Name, trunk.Anchored, trunk.Size, trunk.CFrame = "Woods", true, Vector3.new(2, 12, 2), CFrame.new(40, 206, -60)
		local sway = Breeze.of(name, { trunk, leaves }, CFrame.new(40, 200, -60), Vector3.new(14, 20, 14))
		trunk:Destroy()
		return sway, leaves
	end

	test("wind: always a little, never a storm, and stronger high up", function()
		local low, high = 0, 0
		for i = 0, 400 do
			local a = Breeze.strength(i * 0.37, i * 7 % 600, 130, i * 13 % 500, WAY)
			local b = Breeze.strength(i * 0.37, i * 7 % 600, 400, i * 13 % 500, WAY)
			expect.truthy(a > 0 and b < 1.6)
			low += a
			high += b
		end
		expect.truthy(high > low * 1.4)
	end)

	test("wind: gusts come and go at one place, and two places are not in step", function()
		local least, most, apart = 9, 0, 0
		for i = 0, 300 do
			local a = Breeze.strength(i * 0.25, 0, 200, 0, WAY)
			least, most = math.min(least, a), math.max(most, a)
			apart = math.max(apart, math.abs(a - Breeze.strength(i * 0.25, 260, 200, 90, WAY)))
		end
		expect.truthy(most > least * 1.8)
		expect.truthy(apart > 0.2)
	end)

	test("a tree moves its leaves and not its trunk, and only by a few degrees", function()
		local sway, leaves = plant("TreeUmbrella")
		expect.equal(#sway.parts, 1)
		expect.equal(sway.parts[1], leaves)
		for i = 0, 300 do
			local along, across = Breeze.lean(sway, i * 0.21, 1.5, 0)
			expect.truthy(math.abs(along) < math.rad(3) and math.abs(across) < math.rad(3))
		end
		leaves:Destroy()
	end)

	test("walls and lamps do not sway", function()
		local sway, leaves = plant("HillWall")
		expect.equal(sway, nil)
		leaves:Destroy()
	end)

	test("Fast Mode: one touch there, one touch back to what was chosen", function()
		local before = Quality.getChoice()
		Quality.choose("HIGH")
		Quality.toggleFast()
		expect.equal(Quality.getLevel(), "LOW")
		expect.truthy(Quality.isFast())
		Quality.toggleFast()
		expect.equal(Quality.getChoice(), "HIGH")
		Quality.choose(before)
	end)
end

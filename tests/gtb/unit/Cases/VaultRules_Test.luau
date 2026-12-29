--!strict
-- Contract of the vault over a low rail (GT-B01 / T1.B): which boxes are rails, which runs go over one, and how.

return function(t: any)
	local config = require(game.ReplicatedStorage.GravityLab.GravityConfig)
	local VaultRules = require(game.ReplicatedStorage.GravityLab.VaultRules)
	local test, expect = t.test, t.expect
	local VAULT = config.Vault
	local AHEAD = Vector3.new(0, 0, -1)

	-- A rail along X at Z = 0 on a floor at 0; the avatar comes from +Z.
	local function railOf(height: number, long: number?, turn: number?): any
		return VaultRules.read(CFrame.new(0, height / 2, 0) * CFrame.Angles(0, turn or 0, 0), Vector3.new(long or 8, height, 0.5), nil, VAULT)
	end
	local function cross(rail: any, x: number, z: number, velocity: Vector3): (any, string?)
		return VaultRules.cross(rail, Vector3.new(x, 3, z), velocity, 0, 1, VAULT)
	end

	test("the numbers: no rail over 3.4 studs", function()
		expect.near(VAULT.MaxHeight, 3.4)
		expect.equal(config.Tags.Vault, "GravityVault")
	end)

	test("a rail is upright, thin and long enough for two hands", function()
		expect.truthy(railOf(3))
		expect.equal(railOf(3, 2), nil)
		expect.equal(VaultRules.read(CFrame.new(0, 1.5, 0), Vector3.new(8, 3, 2.5), nil, VAULT), nil)
		expect.equal(VaultRules.read(CFrame.Angles(0, 0, 0.4), Vector3.new(8, 3, 0.5), nil, VAULT), nil)
		local rail = VaultRules.read(CFrame.new(5, 1.5, 5), Vector3.new(0.5, 3, 8), nil, VAULT) :: any
		expect.near(math.abs(rail.across.X), 1, 1e-4) -- the short side is the way across
		expect.near(rail.top, 3, 1e-4)
	end)

	test("a run goes over it from either side, along its own way", function()
		for _, side in { 1, -1 } do
			local crossing = cross(railOf(3), 1, side * 2.5, AHEAD * side * 21)
			expect.truthy(crossing)
			expect.near(crossing.over.X, 1, 1e-3)
			expect.truthy(crossing.over.Z * side < -0.25) -- behind the far face
			expect.near(crossing.over.Y, 3 + VAULT.Clearance + 1, 1e-3) -- the root clears the rail
			expect.near(crossing.gap, 2.25, 1e-3)
			expect.truthy(crossing.landing.Z * side < crossing.over.Z * side)
		end
		local slant = cross(railOf(3), 0, 2, (AHEAD + Vector3.new(0.5, 0, 0)).Unit * 21)
		expect.truthy(slant and slant.over.X > 1)
	end)

	test("and nobody else does", function()
		local function refusal(rail: any, x: number, z: number, velocity: Vector3): string?
			local crossing, reason = cross(rail, x, z, velocity)
			return if crossing then "OVER" else reason
		end
		local rail = railOf(3)
		expect.equal(refusal(rail, 0, 2, AHEAD * (VAULT.MinSpeed - 1)), "SLOW")
		expect.equal(refusal(rail, 0, 2, -AHEAD * 21), "FAR") -- away from it
		expect.equal(refusal(rail, 0, 2, Vector3.new(21, 0, 0)), "SLOW") -- along it
		expect.equal(refusal(rail, 0, 2, (AHEAD + Vector3.new(1.2, 0, 0)).Unit * 27), "ASLANT")
		expect.equal(refusal(rail, 0, 6, AHEAD * 27), "FAR")
		expect.equal(refusal(rail, 3.6, 2, AHEAD * 21), "EDGE")
		expect.equal(refusal(rail, 9, 2, AHEAD * 21), "EDGE")
		expect.equal(refusal(railOf(3.5), 0, 2, AHEAD * 21), "HIGH")
		expect.equal(refusal(railOf(1), 0, 2, AHEAD * 21), "LOW")
	end)

	test("the height is that over the floor one runs on, not that of the box", function()
		local rail = railOf(5) -- its foot is 2 studs below a higher floor
		expect.equal((select(2, VaultRules.cross(rail, Vector3.new(0, 3, 2), AHEAD * 21, 0, 1, VAULT))), "HIGH")
		expect.truthy((VaultRules.cross(rail, Vector3.new(0, 5, 2), AHEAD * 21, 2, 1, VAULT)))
	end)

	test("over the highest rail at either speed: clear at the rail, soft behind it", function()
		for _, speed in { 18, 21, 27 } do
			local position, velocity, start = Vector3.new(0, 3, 6), AHEAD * speed, nil :: any
			local rail, dt, highest = railOf(VAULT.MaxHeight), 1 / 60, 0
			for _ = 1, 120 do
				if start == nil then
					start = cross(rail, position.X, position.Z, velocity)
				end
				local over = if start then VaultRules.velocity(position, start.over, velocity, dt, 196.2, VAULT) else velocity
				if over == nil then
					break
				end
				position += over * dt - (if start then Vector3.new(0, 196.2 * dt * dt / 2, 0) else Vector3.zero)
				highest = math.max(highest, position.Y)
				if math.abs(position.Z) < 0.25 + 0.5 then -- the avatar is over the rail
					expect.truthy(position.Y - 1 >= VAULT.MaxHeight - 0.05)
				end
			end
			expect.truthy(start and position.Z < 0)
			expect.near(highest, VAULT.MaxHeight + VAULT.Clearance + 1, 0.05)
			expect.truthy(math.sqrt(2 * 196.2 * (highest - 3)) < 28) -- what falls from there does not hurt a fragile cargo
		end
	end)

	test("the way down is told from the way over, and ends below the floor behind the rail", function()
		local over = Vector3.new(12, 40, -7)
		local down = VaultRules.wayDown(over)
		expect.equal(VaultRules.isWayDown(over), false)
		expect.equal(VaultRules.isWayDown(Vector3.zero), false)
		expect.equal(VaultRules.isWayDown(down), true)
		local floor = over.Y - 1 - VAULT.Clearance - VAULT.MaxHeight -- behind the highest rail; a root stands 3 above its floor
		expect.equal(VaultRules.isDown(Vector3.new(12, floor + 3 - VAULT.MaxDrop, -9), down, VAULT), false)
		expect.equal(VaultRules.isDown(Vector3.new(12, floor - 1, -9), down, VAULT), true)
	end)

	test("a rail far away is not even measured", function()
		local rail = railOf(3)
		expect.equal(VaultRules.isNear(rail, Vector3.new(0, 3, 2), VAULT), true)
		expect.equal(VaultRules.isNear(rail, Vector3.new(0, 3, 9), VAULT), false)
		expect.equal(VaultRules.isNear(rail, Vector3.new(7, 3, 2), VAULT), false)
	end)
end

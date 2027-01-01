--!strict
-- The camera and the pillars of the arcades: one may stand between it and the avatar, but it is never inside one.

local CollectionService = game:GetService("CollectionService")

return function(t: any)
	local CameraWalls = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.CameraWalls)
	local test, expect = t.test, t.expect

	local function insideOf(part: BasePart, point: Vector3): boolean
		local at, half = part.CFrame:PointToObjectSpace(point), part.Size / 2
		return math.abs(at.X) < half.X and math.abs(at.Y) < half.Y and math.abs(at.Z) < half.Z
	end

	test("the camera never stands inside a pillar", function()
		local city, pillars, pulled = CameraWalls.city(CameraWalls.boxes()), CollectionService:GetTagged("UptownPillar"), 0
		expect.truthy(#pillars > 100)
		for index, pillar in pillars do
			for turn = 0, 7 do
				-- an avatar 12 studs in front of the pillar, and a camera that wants to be right in its middle
				local toward = CFrame.Angles(0, turn * math.pi / 4 + 0.2, 0).LookVector
				local eye = pillar.Position + Vector3.new(0, 4.6 - pillar.Size.Y / 2, 0)
				local focus, offset = eye - toward * 12, toward * 12
				local held = CameraWalls.distance(focus, offset, CameraWalls.around(city, focus, 12))
				expect.equal(insideOf(pillar, focus + offset.Unit * held), false)
				pulled += if held < 12 then 1 else 0
			end
			if index % 50 == 0 then
				task.wait()
			end
		end
		expect.truthy(pulled > #pillars)
	end)

	test("a pillar between the two does not bring the camera closer", function()
		local box = { cframe = CFrame.new(0, 5, -6), half = Vector3.new(1.6, 6, 1.6), thin = true }
		expect.near(CameraWalls.distance(Vector3.new(0, 4, 0), Vector3.new(0, 0, -12), { box }), 12, 1e-6)
		-- inside it, it comes out on the side of the avatar
		expect.near(CameraWalls.distance(Vector3.new(0, 4, 0), Vector3.new(0, 0, -6), { box }), 4.4, 1e-6)
		-- and with the back against it, it stays where it is instead of jumping into the head
		expect.near(CameraWalls.distance(Vector3.new(0, 4, -5), Vector3.new(0, 0, -2), { box }), 2, 1e-6)
	end)

	test("whoever stops behind a pillar is seen again, and a run past a row of them moves nothing", function()
		local box = { cframe = CFrame.new(0, 5, -9), half = Vector3.new(1, 6, 1), thin = true }
		local focus = Vector3.new(0, 4, 0)
		expect.near(CameraWalls.past(focus, Vector3.new(0, 0, -12), { box }) :: number, 7.7, 1e-6) -- between the two of them
		expect.equal(CameraWalls.past(focus, Vector3.new(0, 0, 12), { box }), nil) -- it stands somewhere else
		expect.equal(CameraWalls.past(Vector3.new(0, 4, -4), Vector3.new(0, 0, -12), { box }), nil) -- too close to them
		expect.truthy(CameraWalls.covered(Vector3.new(0, 4, -4), Vector3.new(0, 0, -12), { box })) -- so their outline is drawn instead
		expect.truthy(not CameraWalls.covered(focus, Vector3.new(0, 0, -12), { box }))
		expect.truthy(not CameraWalls.covered(Vector3.new(0, 4, -4), Vector3.new(0, 0, 12), { box }))
		local real = { cframe = box.cframe, half = box.half, thin = true, core = { cframe = box.cframe, half = Vector3.new(0.5, 5, 0.5) } }
		expect.truthy(CameraWalls.covered(Vector3.new(0.4, 4, -4), Vector3.new(0, 0, -12), { real }))
		expect.truthy(not CameraWalls.covered(Vector3.new(0.8, 4, -4), Vector3.new(0, 0, -12), { real })) -- it only brushes them
		local drawn, hidden = 0, 0
		for frame = 1, 240 do -- four seconds along an arcade: a pillar in the way for a third of a second, then none
			local now = frame % 40 < 20
			hidden = if now then hidden + 1 / 60 else 0
			drawn = CameraWalls.slide(drawn, hidden, if now then 4 else 0, 1 / 60)
			expect.equal(drawn, 0)
		end
		local most = 0
		for _ = 1, 90 do -- and now they stop
			hidden += 1 / 60
			local nextDrawn = CameraWalls.slide(drawn, hidden, 4.3, 1 / 60)
			most, drawn = math.max(most, nextDrawn - drawn), nextDrawn
		end
		expect.near(drawn, 4.3, 1e-6)
		expect.truthy(most < 0.3) -- without a jump
		for _ = 1, 60 do
			drawn = CameraWalls.slide(drawn, 0, 0, 1 / 60)
		end
		expect.equal(drawn, 0)
	end)
end

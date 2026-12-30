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
end

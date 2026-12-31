--!strict
-- Contract: limits, stable zones and the arena itself (GT-001 step 1, TESTING.md G08 and G09).
return function(t: any)
	local CollectionService = game:GetService("CollectionService")
	local GravityLab = game.ReplicatedStorage.GravityLab
	local ZoneRules = require(GravityLab.ZoneRules)
	local Strings = require(GravityLab.Strings)
	local config = require(GravityLab.GravityConfig)
	local registry = require(GravityLab.WorldRegistry)
	local town = game.ReplicatedStorage:FindFirstChild("GravityTown")
	if town and town:FindFirstChild("Atlas") then
		require(town.Atlas).applyLimits() -- a place with wards has one volume for each part of them
	end
	local test, expect = t.test, t.expect
	local inArena = t.part(workspace:FindFirstChild("GravityLab") ~= nil, "the arena of the laboratory")

	test("limits report each side, and a broken position counts as outside", function()
		local bounds = { MinY = -10, MaxY = 10, HalfX = 5, HalfZ = 5 }
		expect.equal(ZoneRules.outOfBounds(Vector3.zero, bounds), nil)
		expect.equal(ZoneRules.outOfBounds(Vector3.new(0, -11, 0), bounds), "TOO_LOW")
		expect.equal(ZoneRules.outOfBounds(Vector3.new(0, 11, 0), bounds), "TOO_HIGH")
		expect.equal(ZoneRules.outOfBounds(Vector3.new(-6, 0, 0), bounds), "TOO_FAR")
		expect.truthy(ZoneRules.outOfBounds(Vector3.new(0 / 0, 0 / 0, 0 / 0), bounds))
	end)

	test("a rotated zone contains by its own axes", function()
		local zone = { cframe = CFrame.Angles(0, math.rad(90), 0), size = Vector3.new(20, 4, 2) }
		expect.truthy(ZoneRules.contains(zone, Vector3.new(0, 0, 9)))
		expect.truthy(not ZoneRules.contains(zone, Vector3.new(9, 0, 0)))
	end)

	inArena("the arena has at least three usable anchors, all inside the limits, with unique ids", function()
		local seen = {}
		for _, anchor in CollectionService:GetTagged(config.Tags.Anchor) do
			local id = anchor:GetAttribute("Id")
			expect.equal(seen[id], nil)
			seen[id] = true
			expect.equal(registry.isOutside(anchor.Position), false)
		end
		for _, id in { "ANCHOR_START", "ANCHOR_HIGH", "ANCHOR_LOW" } do
			expect.truthy(seen[id])
		end
	end)

	inArena("every checkpoint recovers into a stable zone, and exactly one is the default", function()
		local zones = {}
		for _, zone in CollectionService:GetTagged(config.Tags.StableZone) do
			table.insert(zones, { cframe = zone.CFrame, size = zone.Size })
		end
		local defaults = 0
		for _, pad in CollectionService:GetTagged(config.Tags.Checkpoint) do
			expect.truthy(ZoneRules.containsAny(zones, pad.Position + Vector3.new(0, pad.Size.Y / 2 + 3.5, 0)))
			defaults += if pad:GetAttribute("Default") == true then 1 else 0
		end
		expect.equal(defaults, 1)
	end)

	inArena("the straight routes between docks and openings are clear, and their anchors are in reach", function()
		local avatar = Vector3.new(4, 5, 4)
		local routes = {
			{ from = Vector3.new(0, 4, 0), to = Vector3.new(22, 4, 0) }, -- shelter to the shaft
			{ from = Vector3.new(0, 4, 0), to = Vector3.new(-34, 4, 0) }, -- shelter to the launch pad
			{ from = Vector3.new(-1, 64, 0), to = Vector3.new(-26, 64, 0) }, -- upper dock to its opening
			{ from = Vector3.new(34, -66, 0), to = Vector3.new(-1, -66, 0) }, -- shaft landing to the lower dock
		}
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { workspace.GravityLab }
		for _, route in routes do
			local hit = workspace:Blockcast(CFrame.new(route.from), avatar, route.to - route.from, params)
			expect.equal(hit and hit.Instance.Name, nil)
		end
		for id, centre in { ANCHOR_HIGH = Vector3.new(-34, 64.5, 0), ANCHOR_SHAFT = Vector3.new(34, 4.5, 0) } do
			for _, anchor in CollectionService:GetTagged(config.Tags.Anchor) do
				if anchor:GetAttribute("Id") == id then
					expect.truthy((anchor.Position - centre).Magnitude < config.Anchor.Range)
				end
			end
		end
	end)

	inArena("only the two test crates are free to move", function()
		local loose = {}
		for _, part in workspace.GravityLab:GetDescendants() do
			if part:IsA("BasePart") and not part.Anchored then
				table.insert(loose, part:GetAttribute("Id"))
			end
		end
		table.sort(loose)
		expect.equal(table.concat(loose, ","), "CRATE_LOOSE,CRATE_TIED")
	end)

	inArena("no joint ties a test crate to the arena, or arena parts to each other", function()
		for _, item in workspace.GravityLab:GetDescendants() do
			expect.truthy(not item:IsA("JointInstance"))
			if item:IsA("BasePart") and not item.Anchored then
				expect.equal(item.AssemblyRootPart, item)
				expect.truthy(not item:IsGrounded())
			end
		end
	end)

	test("every sign has its text", function()
		for _, sign in CollectionService:GetTagged(config.Tags.Label) do
			expect.truthy(Strings.has(sign:GetAttribute("LabelKey")))
		end
	end)
end

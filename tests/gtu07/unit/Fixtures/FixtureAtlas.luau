--!strict
-- The map of the city with one ward more, as the build would write it. Only for NextDistrict_Test; nothing of it is in the
-- game. It lies far below the streets, joined to the founding block by one gate.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local atlas = table.clone(require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("WardAtlas")) :: any)

atlas.FIXTURE_GATE = {
	limits = { { cframe = CFrame.new(0, -500, 0), size = Vector3.new(200, 60, 200) } },
	gates = { { id = "FIXTURE_LIFT", from = "CLOCKGATE", to = "FIXTURE_GATE", a = Vector3.new(20, 0, 1.5), b = Vector3.new(0, -520, 0) } },
	shortcuts = {},
	nodes = { Vector3.new(0, -520, 0), Vector3.new(60, -520, 0) },
	edges = { 1, 2 },
}

return atlas

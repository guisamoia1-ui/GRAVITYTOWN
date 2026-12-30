--!strict
-- ViewCost: what the city costs to draw from its own streets. It sleeps until somebody, in the CLIENT console of a running
-- Play in Studio, writes
--     game.ReplicatedStorage:SetAttribute("ViewCost", "ALL")        -- or some wards: "ROOFLINE,KITE_GREEN"
-- Then it looks in eight directions from every street corner of those wards and leaves one line per ward in
-- ReplicatedStorage.ViewCost, and DONE. The camera travels alone: nothing moves the avatar. A ward is looked at when it and
-- its neighbours are drawn, not while their models are still on the way; if they never come, the line says so.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats") :: any

if not RunService:IsStudio() then
	return
end

local Atlas = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Atlas"))

local MAX_DRAWS, MAX_TRIANGLES = 300, 400000 -- the budget of a joint view, in the prompt of the functional alpha
local EYE = Vector3.new(0, 8, 0)
local APART_STUDS = 20
local SHOW_STUDS = 80 -- closer than this a ward is drawn in full at every level of quality (WardArt)
local PATIENCE_SECONDS = 30

while ReplicatedStorage:GetAttribute("ViewCost") == nil do
	ReplicatedStorage:GetAttributeChangedSignal("ViewCost"):Wait()
end

local charts = Atlas.map.charts
local player = game:GetService("Players").LocalPlayer
local WardArt = require(player:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient"):WaitForChild("WardArt")) :: any
local asked = tostring(ReplicatedStorage:GetAttribute("ViewCost"))
local wards: { string } = {}
if asked == "ALL" then
	for id in charts do
		table.insert(wards, id)
	end
	table.sort(wards)
else
	wards = string.split(asked, ",")
end

local store = Instance.new("Configuration")
store.Name = "ViewCost"
store.Parent = ReplicatedStorage
local camera = workspace.CurrentCamera

local function look(eye: Vector3, heading: number)
	local angle = heading * math.pi / 4
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(eye, eye + Vector3.new(math.cos(angle), -0.05, math.sin(angle)))
	camera.Focus = CFrame.new(eye - Vector3.new(0, 5, 0)) -- where the avatar would be
end

local function isDrawn(eye: Vector3): boolean
	for id, chart in charts do
		if id ~= "CLOCKGATE" and not WardArt.isShown(id) then
			for _, volume in chart.limits do
				local at, half = volume.cframe:PointToObjectSpace(eye), volume.size / 2
				if (at - at:Max(-half):Min(half)).Magnitude < SHOW_STUDS then
					return false
				end
			end
		end
	end
	return true
end

local all, allOver, late = 0, 0, 0
for _, id in wards do
	local corners: { Vector3 } = {}
	for _, node in charts[id].nodes do
		local alone = true
		for _, other in corners do
			alone = alone and (other - EYE - node).Magnitude >= APART_STUDS
		end
		if alone then
			table.insert(corners, node + EYE)
		end
	end
	look(corners[1], 0)
	task.wait(5)
	local views, over, sum, shadows = 0, 0, 0, 0
	local draws, triangles, worstDraws, worstTriangles = 0, 0, "", ""
	local list: { string } = {}
	for _, eye in corners do
		for heading = 0, 7 do
			look(eye, heading)
			if heading == 0 then
				task.wait(0.6) -- what is drawn follows the distance four times a second
				local since = os.clock()
				while not isDrawn(eye) and os.clock() - since < PATIENCE_SECONDS do
					task.wait(0.1)
				end
				late += if isDrawn(eye) then 0 else 1
			end
			for _ = 1, 6 do
				RunService.RenderStepped:Wait()
			end
			local d, t = Stats.SceneDrawcallCount, Stats.SceneTriangleCount
			local name = string.format("(%.0f,%.0f,%.0f)h%d", eye.X, eye.Y, eye.Z, heading)
			views += 1
			sum += d
			shadows = math.max(shadows, Stats.ShadowsDrawcallCount)
			if d > draws then
				draws, worstDraws = d, name
			end
			if t > triangles then
				triangles, worstTriangles = t, name
			end
			if d > MAX_DRAWS or t > MAX_TRIANGLES then
				over += 1
				table.insert(list, string.format("%d %.0fk %s", d, t / 1000, name))
			end
		end
	end
	all += views
	allOver += over
	store:SetAttribute(
		id,
		string.format(
			"%d views, %d over, mean %.0f draws, worst %d draws %s, %.1fk triangles %s, shadows %d | %s",
			views,
			over,
			sum / views,
			draws,
			worstDraws,
			triangles / 1000,
			worstTriangles,
			shadows,
			table.concat(list, "; ", 1, math.min(#list, 14))
		)
	)
end
store:SetAttribute("DONE", `{all} views, {allOver} over, {late} corners looked at before everything near was drawn`)

--!strict
-- GT-002 art suite, client half. Waits for the folder that only the server half creates.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("GT002ArtTest", 5)
if folder == nil then
	return
end
local report = folder:WaitForChild("Report") :: RemoteEvent
local player = Players.LocalPlayer
local UptownArt = require(player:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient"):WaitForChild("UptownArt")) :: any

local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, detail or "")
end
LogService.MessageOut:Connect(function(message, kind)
	-- Studio's own player list and top bar fail to load in simulated clients; that is not ours.
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

-- What this client must draw, from the index and the origins alone.
local function countWanted(): number
	local index = HttpService:JSONDecode((ReplicatedStorage:WaitForChild("GT002ArtData"):WaitForChild("Index") :: any).Value)
	local count = 0
	for _, origin in CollectionService:GetTagged("UptownArtOrigin") do
		if origin:IsDescendantOf(workspace:WaitForChild("GT002Art")) then
			local groups = origin:GetAttribute("Groups")
			if groups then
				count += #string.split(groups, ",")
			else
				for _ in index.assets[origin:GetAttribute("Asset")].groups do
					count += 1
				end
			end
		end
	end
	return count
end

local function checkArt()
	local startedAt = os.clock()
	while not UptownArt.isReady() and os.clock() - startedAt < 30 do
		task.wait(0.1)
	end
	local seconds = os.clock() - startedAt
	local wanted, drawn, triangles, plain, solid, ids = countWanted(), 0, 0, 0, 0, 0
	local function standing(): number
		local count = 0
		for _, part in workspace.GT002Art:GetDescendants() do
			count += if part:IsA("MeshPart") then 1 else 0
		end
		return count
	end
	local since = os.clock()
	while standing() < wanted and os.clock() - since < 10 do -- the horizon goes up once the block stands
		task.wait(0.1)
	end
	for _, part in workspace.GT002Art:GetDescendants() do
		if part:IsA("MeshPart") then
			local ok, mesh = pcall(function()
				return AssetService:CreateEditableMeshAsync(part.MeshContent)
			end)
			if ok and mesh then
				local faces = #mesh:GetFaces()
				drawn += if faces > 0 then 1 else 0
				triangles += faces
				mesh:Destroy()
			end
			plain += if part.TextureContent.SourceType == Enum.ContentSourceType.None and part.Material ~= Enum.Material.Neon then 1 else 0
			solid += if part.CanCollide or part.CanQuery or part.CanTouch or not part.Anchored then 1 else 0
			ids += if part.MeshId ~= "" or part.TextureID ~= "" then 1 else 0
		end
	end
	check("A01", "every mesh is built, with its geometry", wanted > 0 and drawn == wanted, string.format("%d of %d meshes, %d triangles, ready after %.1f s, %d without a texture", drawn, wanted, triangles, seconds, plain))
	check("A03", "no mesh collides, blocks a ray or can be touched", solid == 0, `{solid} solid`)
	check("A09", "no mesh uses an uploaded asset", ids == 0, `{ids} with an id`)
	report:FireServer("done", "art")
end

-- The clock of Gravity Instrument 2.0 (GT-B02): what comes next, and in how long.
local function findHudCountdown(): { next: TextLabel, countdown: TextLabel }?
	local panel = player:WaitForChild("PlayerGui"):FindFirstChild("ClockPanel", true)
	local coming, countdown = panel and panel:FindFirstChild("Next"), panel and panel:FindFirstChild("Countdown")
	if coming and countdown and string.match((countdown :: any).Text, "^%d%d:%d%d$") then
		return { next = coming :: TextLabel, countdown = countdown :: TextLabel }
	end
	return nil
end

-- Compares every board with the HUD on every frame until it has seen a flip and some seconds after it.
local function checkBoards()
	local hud = findHudCountdown()
	while hud == nil do
		task.wait(0.1)
		hud = findHudCountdown()
	end
	local frames, wrong, sample, flips, last = 0, 0, "", 0, ""
	local seen = {}
	local boards = 0
	local deadline = os.clock() + 40
	while os.clock() < deadline and not (flips >= 1 and frames > 600) do
		-- After every RenderStepped callback of this frame, so both displays are written.
		RunService.Heartbeat:Wait()
		local direction = string.match(hud.next.Text, "^(%u+) IN$")
		local minutes, seconds = string.match(hud.countdown.Text, "^(%d+):(%d+)$")
		if direction and minutes then
			local top = `GRAVITY {direction} IN`
			local bottom = string.format("%02d SECONDS", tonumber(minutes) :: number * 60 + tonumber(seconds) :: number)
			boards = 0
			for _, part in CollectionService:GetTagged("GravityBoard") do
				local gui = part:FindFirstChild("BoardGui")
				if gui then
					boards += 1
					local shown = `{(gui :: any).Top.Text.Text} / {(gui :: any).Bottom.Text.Text}`
					if shown ~= `{top} / {bottom}` then
						wrong += 1
						sample = `board "{shown}", HUD "{hud.next.Text} {hud.countdown.Text}"`
					end
				end
			end
			seen[direction] = true
			if last ~= "" and direction ~= last then
				flips += 1
			end
			last = direction
			frames += 1
		end
	end
	check("A05", "all boards (street, Roof 7, tower, and those of the wards) said what the HUD said, through a flip", boards >= 3 and flips >= 1 and wrong == 0 and seen.UP and seen.DOWN, `{frames} frames, {boards} boards, {flips} flips, {wrong} differences {sample}`)
	report:FireServer("done", "boards")
end

local function carried(character: Instance?): { Instance }
	local found = {}
	for _, child in if character then character:GetChildren() else {} do
		if child.Name == "CarriedCargo" then
			table.insert(found, child)
		end
	end
	return found
end

-- The drawn meshes of the harness everybody wears.
local function beltOf(character: Instance?): number
	local count = 0
	for _, part in if character then character:GetDescendants() else {} do
		local weld = part:IsA("MeshPart") and part:FindFirstChild("ArtWeld")
		local origin = weld and (weld :: Weld).Part0
		count += if origin and origin:GetAttribute("Asset") == "GearHarness" then 1 else 0
	end
	return count
end

report.OnClientEvent:Connect(function(kind, states)
	if kind == "cargo" then
		for name, state in states do
			local owner = Players:WaitForChild(name) :: Player
			local list = {}
			local deadline = os.clock() + 8
			repeat
				task.wait(0.1)
				list = carried(owner.Character)
			until (#list == 1 and list[1]:GetAttribute("LockState") == state) or os.clock() > deadline
			local cargo = list[1]
			check("A10", `sees the harness of {name}`, beltOf(owner.Character) > 0, `{beltOf(owner.Character)} meshes`)
			check("A06", `sees one cargo on {name}, {state}`, #list == 1 and cargo:GetAttribute("LockState") == state, `{#list} cargo, {cargo and cargo:GetAttribute("LockState")}`)
			-- This client turns the drum and lights the lamp itself, from the state; allow it a few frames.
			local wanted = if state == "LOCKED" then 0 else 1
			local since = os.clock()
			local green: any
			repeat
				green = cargo and cargo:FindFirstChild("LampGreenGlow")
				if not (green and green.Transparency == wanted) then
					task.wait()
				end
			until (green and green.Transparency == wanted) or os.clock() - since > 0.5
			check("A06", `the lamp of {name} matches`, green ~= nil and green.Transparency == wanted, string.format("lamp %s after %.3f s", if green then tostring(green.Transparency) else "missing", os.clock() - since))
		end
		report:FireServer("done", "cargo")
	elseif kind == "empty" then
		local left = 0
		for _, other in Players:GetPlayers() do
			left += #carried(other.Character)
		end
		check("A04", "no cargo is left after removal", left == 0, `{left} left`)
		report:FireServer("done", "empty")
	end
end)

-- Shows the three destinations in turn, so that a person or a window capture can see what this client draws.
local VIEWS = {
	{ Vector3.new(-6, 5, 1.5), Vector3.new(-6, 2.8, 10) }, -- Dispatch
	{ Vector3.new(-3, 5, -2), Vector3.new(-6, 3, -9.4) }, -- Mara's Kiosk
	{ Vector3.new(-5, 64.5, 0.5), Vector3.new(-0.6, 64.8, 10) }, -- Roof 7
}
local function showDestinations()
	local camera = workspace.CurrentCamera
	local startedAt = os.clock()
	RunService:BindToRenderStep("GT002ArtViews", Enum.RenderPriority.Last.Value, function()
		local view = VIEWS[1 + math.floor((os.clock() - startedAt) / 4) % #VIEWS]
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(view[1], view[2])
	end)
end

showDestinations()
task.spawn(checkBoards)
checkArt()

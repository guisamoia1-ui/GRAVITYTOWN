--!strict
-- Director: films one creature after another for the proofs, always with the same shots. Only for captures: it runs when
-- somebody writes `workspace:SetAttribute("CF_Film", "GT_CF_...|GT_CF_...,FULL")` on this client, and it gives the camera back.
-- Studio records 30 seconds at most, so it waits for `CF_Roll` once everything is loaded, and there are three reels: FULL and
-- FAST (sleep, discovery, awake) and MOVES (walk, attack preview, stagger, open core). PULSE is FULL once more for a site with
-- a gravity pulse, with the opt-in of this player switched on and the camera beside the one who is lifted.
-- The character really walks into range, so the film shows the trigger by proximity and not a button.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Sites = require(ReplicatedStorage:WaitForChild("CreatureForge"):WaitForChild("Sites"))

local Director = {}

type One = { site: any, board: Instance, puppet: any }

local function say(text: string)
	workspace:SetAttribute("CF_FilmState", text)
end

local function box(info: any, clip: string, site: any): (Vector3, Vector3)
	local b = info.bounds.swept[clip]
	local perched = site.lens ~= nil
	if not b or site.lift or (info.bounds.active.hi[2] < 20 and not perched) then -- the small ones: the body alone, without the tree or the mound it left
		b = info.bounds.active
	end
	local lo, hi = Vector3.new(b.lo[1], b.lo[2], b.lo[3]), Vector3.new(b.hi[1], b.hi[2], b.hi[3])
	return (lo + hi) / 2, hi - lo
end

local function fit(size: Vector3, fov: number): number
	local view = workspace.CurrentCamera.ViewportSize
	local wide = math.max(size.X, size.Z) * 0.8 / (view.X / view.Y)
	return math.max(size.Y, wide) * 0.56 / math.tan(math.rad(fov / 2))
end

function Director.film(one: One, remote: RemoteEvent, mode: string)
	local camera = workspace.CurrentCamera
	local character = Players.LocalPlayer.Character :: Model
	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = character.PrimaryPart :: BasePart
	local site, board = one.site, one.board
	local fast = mode == "FAST"
	local lifted = mode == "PULSE" and site.lift ~= nil
	local function ask(action: string, extra: any?)
		remote:FireServer(action, site.id, extra)
		task.wait(0.15)
	end
	say(`{site.id} loading`)
	ask("Visit", "Far")
	local limit = os.clock() + 40
	repeat
		task.wait(0.1)
	until (one.puppet and one.puppet.shown == 0) or os.clock() > limit
	if mode == "MOVES" then
		if board:GetAttribute("State") ~= "READY" then
			ask("Play")
			repeat
				task.wait(0.1)
				if board:GetAttribute("State") == "WATCHING" then
					ask("Commit")
				end
			until board:GetAttribute("State") == "READY"
		end
	elseif board:GetAttribute("State") ~= "DORMANT" then
		ask("Reset")
		repeat
			task.wait(0.1)
		until board:GetAttribute("State") == "DORMANT"
	end
	if (board:GetAttribute("Fast") == true) ~= fast then
		ask("Fast")
	end
	if (Players.LocalPlayer:GetAttribute("CF_Pulse") == true) ~= lifted then
		ask("Pulse")
	end
	say(`{site.id} loaded`)
	repeat
		task.wait()
	until workspace:GetAttribute("CF_Roll") == site.id
	workspace:SetAttribute("CF_Roll", nil)
	local info = one.puppet.info
	local _, whole = box(info, "ReadyIdle", site)
	local height = math.max(whole.Y, 6)
	local aim = CFrame.new()
	local shot: (number) -> (Vector3, Vector3, number)
	local began = os.clock()
	local function take(fn: (number) -> (Vector3, Vector3, number))
		shot, began = fn, os.clock()
	end
	local side = if site.boss then Vector3.new(7, 2.2, 15) else Vector3.new(7.5, 2.4, 2.5)
	local centre = if site.boss then height * 0.47 else height * 0.55
	local goal = Vector3.new(0, centre, if site.boss then 0 else -4)
	take(function(_t)
		return root.Position + side, site.at + (site.gaze or goal), site.lens or if site.boss then 70 elseif site.gaze then 36 else 52
	end)
	local connection = RunService.PreRender:Connect(function()
		local from, to, fov = shot(os.clock() - began)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = fov
		local shiver = humanoid.CameraOffset
		aim = CFrame.lookAt(from, to) * CFrame.new(shiver)
		camera.CFrame = aim
		camera.Focus = CFrame.new(to)
	end)
	local moves = mode == "MOVES"
	if not moves then
		say(`{site.id} {mode} dormant`)
		task.wait(if site.boss then 1.2 else 1)
		-- walks in until the creature notices, a little further, and stops
		humanoid:MoveTo(site.at + Vector3.new(site.range * 0.1, 0, site.range * (if site.boss then 0.86 else 0.74)))
		say(`{site.id} {mode} walking`)
		limit = os.clock() + 24
		local committed = false
		local turned = false
		repeat
			task.wait(0.05)
			local state = board:GetAttribute("State")
			if lifted and not turned and state == "EMERGE" then
				turned = true
				local back = root.Position
				take(function(t) -- goes round to the side, then stays with the one who floats
					local k = math.clamp(t / 1.4, 0, 1)
					k = k * k * (3 - 2 * k)
					back = back:Lerp(root.Position, 0.12)
					return back + side:Lerp(Vector3.new(30, 9, 34), k), (site.at + goal):Lerp(back + Vector3.new(-14, 13, -44), k), 70
				end)
			end
			if site.side ~= 0 and not turned and (state == "OMEN" or state == "EMERGE") then
				turned = true -- it comes out sideways: in the second half the eye follows its head
				local whole = info.clips.Reveal.seconds * (if fast then 1 / 1.6 else 1)
				local eye = site.at + (site.gaze or goal)
				take(function(t)
					local k = math.clamp((t - whole * 0.42) / (whole * 0.4), 0, 1)
					k = k * k * (3 - 2 * k)
					local head = one.puppet:socket("Head")
					return root.Position + side, if head then eye:Lerp(head.Position, k * 0.75) else eye, 70
				end)
			end
			if state == "WATCHING" and not committed then
				committed = true
				say(`{site.id} {mode} watching`)
				task.wait(if fast then 0.6 else 1.2)
				local volume = site.commit
				if volume then
					local eye = site.at + (site.gaze or goal)
					take(function(t) -- through the passage: from the one who hides to the one who stands
						local k = math.clamp((t - 2) / 3, 0, 1)
						k = k * k * (3 - 2 * k)
						return root.Position + side, eye:Lerp(site.at + goal, k), 70 + 12 * k
					end)
					humanoid:MoveTo(site.at + volume.at * Vector3.new(1, 0, 1) + Vector3.new(0, 0, volume.size.Z * 0.35))
				end
				limit = os.clock() + 30
			end
		until state == "READY" or os.clock() > limit
	end
	say(`{site.id} {mode} ready`)
	local middle, size = box(info, "ReadyIdle", site)
	local lens = if site.commit then 75 else 50 -- between the trees there is less room
	local far = fit(size, lens) + (if site.commit then 0 else size.Z * 0.35)
	if moves and not site.commit then
		far *= if size.Y > math.max(size.X, size.Z) then 0.95 else 0.72 -- one clip at a time needs less air than the whole discovery
	end
	local heart = Sites.root(site, "UP", 0) * (middle * Vector3.new(0.5, 1, 0.5))
	local hand = if site.turn < 0 then -1 else 1 -- the camera goes round towards the head
	local low = math.max(3, height * 0.10)
	local seconds = if site.boss then 5 else 4
	if not moves then
	take(function(t)
		local a = hand * math.rad(if site.commit then 4 + 20 * math.min(1, t / seconds) else 12 + 50 * math.min(1, t / seconds))
		return heart + Vector3.new(math.sin(a) * far, low - middle.Y + height * 0.12, math.cos(a) * far), heart, lens
	end)
	task.wait(seconds)
	end
	if moves or not (fast or site.boss) then
		ask("Demo", "Walk")
		say(`{site.id} {mode} walk`)
		take(function()
			local at = one.puppet.root.Position
			local a = hand * math.rad(if site.commit then 16 else 58)
			return at + Vector3.new(math.sin(a) * far * 1.02, height * 0.28, math.cos(a) * far * 1.02), at + Vector3.new(0, middle.Y * (if site.lens then 1.4 else 0.92), 0), lens
		end)
		task.wait(if site.boss then 6 else 3.2)
		ask("Demo", "Action")
		say(`{site.id} {mode} action`)
		take(function()
			local a = if site.turn < 0 then math.rad(-64) else math.rad(if site.commit then 62 else -34) -- from the side where no tree stands before it
			return heart + Vector3.new(math.sin(a) * far * 1.08, height * 0.02, math.cos(a) * far * 1.08), heart, lens
		end)
		local clips = info.clips
		task.wait(clips.TelegraphPreview.seconds + clips.ActionPreview.seconds + clips.Recovery.seconds)
		if moves then
			for _, name in { "Stagger", "Core" } do
				local clip = clips[if name == "Core" then "CoreOpen" else name]
				if clip then
					ask("Demo", name)
					say(`{site.id} {mode} {name}`)
					task.wait(clip.seconds * (if name == "Core" then 2.1 else 1))
				end
			end
		end
	end
	if moves or not site.boss then
		ask("Reset")
	end
	connection:Disconnect()
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
	say(`{site.id} {mode} done`)
end

function Director.watch(all: { One }, remote: RemoteEvent, gui: ScreenGui)
	workspace:GetAttributeChangedSignal("CF_Film"):Connect(function()
		local text = workspace:GetAttribute("CF_Film")
		if type(text) ~= "string" or text == "" then
			return
		end
		local parts = string.split(text, ",")
		gui.Enabled = false
		for _, id in string.split(parts[1], "|") do
			for _, one in all do
				if one.site.id == id or one.site.creature == id then
					local ok, why = pcall(Director.film, one, remote, parts[2] or "FULL")
					if not ok then
						warn(`[CreatureForge] film {id}: {why}`)
						workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
					end
				end
			end
		end
		gui.Enabled = true
		say("finished")
	end)
end

return Director

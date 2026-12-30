--!strict
-- GT-B01 / build T1.5: the Gravity Hook between two couriers of Uptown on the same street (sides = "UPTOWN"). ABOVE has the
-- north row between the stair and the garden and brings a parcel over the roofs; BELOW has the clockmaker's roof, watches,
-- and carries what is fragile and what is heavy.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig")) :: any
local LAB = "GravityLabClient"

type Flight = { states: { string }, peak: number, highest: number, seconds: number, at: Vector3, casts: number }

local STREET = 2 -- z of the middle of the street
local EYE = Vector3.new(0, 1.5, 0)

local function play(T: any)
	local above = T.role == "ABOVE"
	local LANE = if above then -32 else -20
	local EDGE = Vector3.new(LANE, if above then 32 else 27, -14)
	local ROOF = if above then 33.1 else 27.1
	local scripts = T.player:WaitForChild("PlayerScripts")
	local HookSight = require(scripts:WaitForChild(LAB):WaitForChild("HookSight")) :: any
	local HookLook = require(T.town:WaitForChild("HookLook")) :: any

	local keys: { [string]: any } = {}
	for _, name in { "HookAction", "AnchorAction", "RecoverAction" } do
		local binding: any = Instance.new("InputBinding")
		binding.Name = "HookSceneBinding"
		binding.Type = Enum.InputBindingType.Scriptable
		binding.Parent = T.player:WaitForChild("GravityLabContext"):WaitForChild(name)
		keys[name] = binding
	end
	local function press(name: string)
		keys[name]:Fire(true)
		task.wait(0.06)
		keys[name]:Fire(false)
	end

	-- The eyes of the player: the camera of the game from where it stands, turned towards a point.
	local target: Vector3? = nil
	RunService:BindToRenderStep("HookSceneCamera", Enum.RenderPriority.Camera.Value + 5, function()
		local camera, character = workspace.CurrentCamera, T.player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if target and root then
			local look = (target - root.Position - EYE).Unit
			camera.CFrame = CFrame.lookAlong(root.Position + EYE - look * 11, look)
		end
	end)

	local function state(name: string): any
		return T.root():GetAttribute("GT_" .. name)
	end
	local function street(x: number?): Vector3
		return Vector3.new(x or LANE, 0, STREET) + T.HIP
	end
	-- Presses the hook now and looks at every step until it is over, or for so many seconds.
	local function fly(seconds: number, ends: ((string) -> boolean)?): Flight
		local flight: Flight = { states = { T.motion() }, peak = 0, highest = -math.huge, seconds = 0, at = Vector3.zero, casts = 0 }
		local from, over = os.clock(), false
		local watch = RunService.PostSimulation:Connect(function()
			local root, now = T.root(), T.motion()
			if flight.states[#flight.states] ~= now then
				table.insert(flight.states, now)
				flight.casts += if now == "HOOKED" then 1 else 0
			end
			if now == "HOOKED" then
				flight.peak = math.max(flight.peak, root.AssemblyLinearVelocity.Magnitude)
			end
			flight.highest = math.max(flight.highest, root.Position.Y)
		end)
		press("HookAction")
		T.until_(seconds, function()
			over = flight.casts > 0 and (if ends then ends(T.motion()) else T.motion() == "GROUNDED")
			return over
		end)
		watch:Disconnect()
		flight.seconds, flight.at = os.clock() - from, T.root().Position
		return flight
	end
	local function told(flight: Flight): string
		return string.format("%s, %.2f s, %.0f studs/s, at (%.1f, %.1f, %.1f)", table.concat(flight.states, " > "), flight.seconds, flight.peak, flight.at.X, flight.at.Y, flight.at.Z)
	end
	local function stand(at: Vector3, look: Vector3): boolean
		target = look
		local stood = T.place(at)
		task.wait(0.35)
		return stood
	end
	local function onRoof(at: Vector3, roof: number): boolean
		return math.abs(at.Y - roof - 2.8) < 1.6
	end

	T.ask("clock", { down = 34, up = 14 })

	-- 1. From the street onto the roof.
	T.awaitPhase("DOWN", 60, 14)
	stand(street(), EDGE)
	T.check("H01", "a mark stands on the edge before the press", HookSight.getTarget() ~= nil)
	local flight = fly(3)
	task.wait(0.4) -- the server plays the same steps a moment later
	local truth = T.ask("truth")
	T.check("H01", "one press brings a courier from the street onto the roof", onRoof(flight.at, ROOF), told(flight))
	T.check("H01", "over the cable and the edge, then on their feet", table.concat(flight.states, " ") == "GROUNDED HOOKED LEDGE GROUNDED", told(flight))
	T.check("H01", "at the speed of the hook, in no more than two seconds", flight.peak < GravityConfig.Hook.Speed + 4 and flight.seconds < 2, told(flight))
	T.check("H01", "the server saw the same", truth.position and (truth.position - flight.at).Magnitude < 4 and truth.motion == "GROUNDED" and truth.recoveries == 0, `{truth.position}, {truth.motion}`)
	T.measure(`hook.{T.role}.down`, told(flight))

	-- 2. What is no target says why, and nothing happens.
	for reason, case in
		{
			HOOK_NONE = { street(), street() + Vector3.new(0, -8, 0.5) },
			HOOK_WALL = { street(10), Vector3.new(10, 28, -13) },
			HOOK_FAR = { Vector3.new(if above then -60 else -66, 0, -2) + T.HIP, Vector3.new(-62, 24, -44) },
			-- since GT-B02 there is no ward without edges to hook: what is said there is that nothing lies where one looks
			HOOK_NONE_ELSEWHERE = { T.at(if above then "APOTHECARY" else "ROOFLIGHT"), T.at(if above then "APOTHECARY" else "ROOFLIGHT") + Vector3.new(0, -8, 0.5) },
		} :: { [string]: { Vector3 } }
	do
		T.awaitPhase("DOWN", 60, 4)
		stand(case[1], case[2])
		local at, before = T.root().Position, state("RejectAt")
		press("HookAction")
		local said = T.until_(1, function()
			return state("RejectAt") ~= before
		end)
		task.wait(0.3)
		reason = string.gsub(reason, "_ELSEWHERE", "")
		T.check("H02", `{reason} is said, and the courier stays where they are`, said and state("RejectReason") == reason and T.motion() == "GROUNDED" and (T.root().Position - at).Magnitude < 1, `{state("RejectReason")}, {T.motion()}`)
		T.check("H02", `{reason}: no mark promised anything`, HookSight.getTarget() == nil)
	end

	-- 3. Letting go on the way, by the same key and by the key of the rings.
	for _, key in { "HookAction", "AnchorAction" } do
		T.awaitPhase("DOWN", 60, 9)
		stand(street(), EDGE)
		task.delay(0.34, press, key)
		flight = fly(4)
		local after = flight.states[3]
		if key == "AnchorAction" and T.motion() == "ANCHORED" then -- it also takes a ring that is in reach
			press(key)
			T.until_(3, function()
				return T.motion() == "GROUNDED"
			end)
		end
		T.check("H03", `{key} lets go of the cable`, (after == "FREE" or key == "AnchorAction" and after == "ANCHORED") and flight.highest < ROOF + 6 and T.motion() == "GROUNDED", told(flight))
		T.check("H03", `{key}: and nothing is left of it`, state("HoldPoint") == Vector3.zero and HookLook.edgeOf(T.player) == nil, state("HoldPoint"))
	end

	-- 4. As often as a finger can.
	T.awaitPhase("DOWN", 60, 12)
	stand(street(), EDGE)
	local casts, last = 0, ""
	local count = RunService.PostSimulation:Connect(function()
		casts += if T.motion() == "HOOKED" and last ~= "HOOKED" then 1 else 0
		last = T.motion()
	end)
	for _ = 1, 16 do
		press("HookAction")
		task.wait(0.03)
	end
	count:Disconnect()
	T.until_(4, function()
		return T.motion() == "GROUNDED"
	end)
	task.wait(0.2)
	T.check("H04", "sixteen presses in a second and a half are a few shots", casts >= 1 and casts <= 5, casts)
	T.check("H04", "after which one stands", T.motion() == "GROUNDED" and T.ask("truth").motion == "GROUNDED", T.motion())

	-- 5. Two of them.
	T.awaitPhase("DOWN", 60, 12)
	stand(street(), EDGE)
	T.meet("pair")
	local other: Player? = nil
	for _, player in game:GetService("Players"):GetPlayers() do
		other = if player ~= T.player then player else other
	end
	local function watchOther(name: string)
		local seen = T.until_(6, function()
			return other and HookLook.edgeOf(other) ~= nil
		end)
		local gone = T.until_(4, function()
			return other and HookLook.edgeOf(other) == nil
		end)
		T.check("H05", `{name} sees the hook of the other, and sees it come back`, seen and gone, `{seen} {gone}`)
	end
	if above then
		T.await("watching")
		task.wait(0.2)
		fly(3)
		T.mark("flown")
		watchOther("ABOVE")
	else
		T.mark("watching")
		watchOther("BELOW")
		T.await("flown")
		fly(3)
	end
	T.meet("paired")

	-- 6. Gravity turns while one is on the cable: over the edge, and held there.
	stand(street(), EDGE)
	T.until_(80, function()
		local clock = T.phase()
		return clock and clock.phase == "DOWN" and clock.remaining < 0.55 and clock.remaining > 0.2
	end)
	flight = fly(3, function(now)
		return now == "LEDGE"
	end)
	task.wait(1.6)
	local held = T.root().Position
	task.wait(1)
	T.check("H06", "a turn of gravity does not break the cable", T.phase().phase == "UP" and T.motion() == "LEDGE" and onRoof(held, ROOF), `{T.motion()}, {held}`)
	T.check("H06", "in UP one hangs still at the edge", (T.root().Position - held).Magnitude < 0.5, (T.root().Position - held).Magnitude)
	target = T.root().Position + Vector3.new(0, -20, 14)
	task.wait(0.3)
	press("HookAction")
	T.check("H06", "the key lets go, and gravity takes over again", T.until_(1, function()
		return T.motion() == "FREE" and T.root().AssemblyLinearVelocity.Y > 4
	end), `{T.motion()}, {T.root().AssemblyLinearVelocity.Y}`)

	-- 7. Out of the ascent to an edge, and down with the turn.
	T.awaitPhase("DOWN", 60, 3)
	stand(street(), EDGE)
	T.until_(60, function()
		return T.phase().phase == "UP" and T.motion() == "FREE" and HookSight.getTarget() ~= nil and T.root().Position.Y > 6
	end)
	flight = fly(3, function(now)
		return now == "LEDGE"
	end)
	task.wait(0.8)
	T.check("H07", "whoever is pulled up can take an edge on the way", T.motion() == "LEDGE" and onRoof(T.root().Position, ROOF), told(flight))
	T.measure(`hook.{T.role}.up`, told(flight))
	T.awaitPhase("DOWN", 40)
	T.check("H07", "and stands there when gravity comes back", T.until_(2, function()
		return T.motion() == "GROUNDED"
	end) and onRoof(T.root().Position, ROOF), `{T.motion()}, {T.root().Position}`)

	-- 8. Out of a ring.
	T.awaitPhase("DOWN", 60, 10)
	local ring: Vector3? = nil
	for _, part in CollectionService:GetTagged("GravityAnchor") do
		local at = (part :: BasePart).Position
		if at.Y > 3 and at.Y < 12 and math.abs(at.Z - STREET) < 6 and at.X > -50 and at.X < 6 and (ring == nil or math.abs(at.X - LANE) < math.abs(ring.X - LANE)) then
			ring = at
		end
	end
	T.check("H08", "there is a ring over the street", ring ~= nil)
	if ring then
		stand(Vector3.new(ring.X, 0, ring.Z) + T.HIP, Vector3.new(ring.X, ROOF - 1, -14))
		T.check("H08", "right under a ring there is no way up, and no mark", HookSight.getTarget() == nil)
		stand(Vector3.new(ring.X, 0, ring.Z - 3.4) + T.HIP, Vector3.new(ring.X, ROOF - 1, -14))
		press("AnchorAction")
		local hung = T.until_(1.5, function()
			return T.motion() == "ANCHORED"
		end)
		task.wait(0.5)
		flight = fly(3)
		T.check("H08", "from a ring to the roof", hung and flight.states[1] == "ANCHORED" and flight.states[2] == "HOOKED" and T.motion() == "GROUNDED" and flight.at.Y > 20, told(flight))
		T.check("H08", "and the ring is let go", state("AnchorId") == "", state("AnchorId"))
	end

	-- 9. Back to Safety and death on the way.
	T.awaitPhase("DOWN", 60, 10)
	stand(street(), EDGE)
	local recoveries = state("RecoverCount")
	task.delay(0.34, press, "RecoverAction")
	flight = fly(4)
	T.check("H09", "Back to Safety is stronger than the cable", state("RecoverCount") == recoveries + 1 and T.motion() == "GROUNDED" and flight.at.Y < 12, told(flight))
	stand(street(), EDGE)
	press("HookAction")
	task.wait(0.3)
	local hooked = T.motion() == "HOOKED"
	T.check("H09", "whoever dies on the cable stands again without it", hooked and T.die() and state("HoldPoint") == Vector3.zero and HookLook.edgeOf(T.player) == nil, `{hooked}, {T.motion()}`)
	stand(street(), EDGE)
	flight = fly(3)
	T.check("H09", "and can hook again", onRoof(flight.at, ROOF), told(flight))

	-- 10. Work.
	T.ask("licensed")
	if above then
		T.check("H10", "the first delivery, on foot", T.work("LOCAL"), T.refusals[#T.refusals])
		T.awaitPhase("DOWN", 60, 17)
		local before, receipts = T.snapshot(), #T.receipts
		local contract = T.take("UPPER")
		T.check("H10", "a parcel for Roof 7", contract ~= nil and T.status("IN_TRANSIT"), T.refusals[#T.refusals])
		stand(street(-33), Vector3.new(-33, 32, -14))
		local began = os.clock()
		local first = fly(3)
		target = Vector3.new(-33, 61, 10)
		T.walk(Vector3.new(-33, 0, -16), 1, 1)
		task.wait(0.25)
		local second = fly(3)
		T.check("H10", "two hooks bring it from the street to Upper Street", onRoof(first.at, 33.1) and second.at.Y > 60 and second.at.Y < 66, `{told(first)}; {told(second)}`)
		target = nil
		T.walk(Vector3.new(-22, 0, 14), 3, 2)
		local came = T.walk(T.at("ROOF7_UPPER"), 5, 3)
		T.measure("hook.ABOVE.shortcut", string.format("%.1f s from the street to the counter of Roof 7", os.clock() - began))
		T.check("H10", "from there one walks to the counter", came, T.root().Position)
		if contract then
			for _ = 1, 3 do
				T.fire("DELIVER", contract.id)
			end
			T.status(nil)
			task.wait(0.5)
			T.check("H10", "one receipt and one payment", #T.receipts == receipts + 1 and T.snapshot().credits == before.credits + 140, `{#T.receipts - receipts} receipts, {T.snapshot().credits - before.credits} Credits`)
		end
	else
		for _, case in { { id = "POTTED_HERBS", kind = "FRAGILE", most = GravityConfig.Hook.Speed + 4 }, { id = "HARBOR_FLOUR", kind = "HEAVY", most = 54 } } do
			target = nil
			T.awaitPhase("DOWN", 60, 8)
			local contract = T.take(case.id)
			T.check("H11", `{case.kind}: on the way`, contract ~= nil and T.status("IN_TRANSIT"), T.refusals[#T.refusals])
			T.awaitPhase("DOWN", 60, 9)
			stand(street(), EDGE)
			flight = fly(3)
			local now = T.contract()
			T.check("H11", `{case.kind}: comes onto the roof as well, with its cargo`, onRoof(flight.at, ROOF) and now and now.status == "IN_TRANSIT" and flight.peak < case.most, told(flight))
			T.measure(`hook.BELOW.{case.kind}`, told(flight))
			if case.kind == "FRAGILE" then
				T.check("H11", "the hook does a fragile cargo no harm", now and now.condition == 100, now and now.condition)
				T.ask("place", Vector3.new(LANE, 36, 5))
				task.wait(2.5)
				now = T.contract()
				T.check("H11", "a jump from the roof still does", now and now.condition < 100, now and now.condition)
			else
				-- What is predicted may hold 1024 bytes of attributes: the longest names of the city have to fit as well.
				local room, needed = T.ask("room"), #"RECOVERING" + #"HOOK_AREA" - #T.motion() - #state("RejectReason")
				for tag, attribute in { GravityAnchor = "AnchorId", GravityCheckpoint = "CheckpointId" } do
					local longest = 0
					for _, thing in CollectionService:GetTagged(tag) do
						longest = math.max(longest, #tostring(thing:GetAttribute(attribute) or thing:GetAttribute("Id") or ""))
					end
					needed += longest - #tostring(state(attribute) or "")
				end
				T.check("H11", "the state of an avatar has room for every name", room >= needed, `{room} free, {needed} needed`)
				T.measure("hook.BELOW.room", `{room} of {needed}`)
			end
			T.fire("CANCEL", now and now.id)
			T.status(nil)
		end
	end
	T.meet("worked", 150)

	-- 11. The switch.
	T.ask("tune", { vault = true, hook = false })
	T.until_(3, function()
		return GravityLab:GetAttribute("HookEnabled") == false
	end)
	T.meet("switched")
	T.awaitPhase("DOWN", 60, 5)
	stand(street(), EDGE)
	local before = state("RejectAt")
	press("HookAction")
	task.wait(0.6)
	T.check("H12", "switched off there is no hook, no mark and no message", T.motion() == "GROUNDED" and HookSight.getTarget() == nil and not HookSight.isNear() and state("RejectAt") == before, T.motion())
	T.meet("switched_seen")
	T.ask("tune", { vault = true, hook = true })
	T.ask("clock", { down = 14, up = 14 })
	RunService:UnbindFromRenderStep("HookSceneCamera")
	for _, binding in keys do
		binding:Destroy()
	end
end

return { ABOVE = play, BELOW = play }

--!strict
-- GT-B01 / build T1: how a courier runs, goes over a rail and hands a parcel over. Both couriers play it at the same time,
-- each in an arcade of Bridge Market, where gravity is always DOWN; the turn of gravity is met in the street between them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig")) :: any

type Sample = { t: number, speed: number, up: number, at: Vector3, state: string, over: boolean }

local FLOOR = -90
local FLAT = Vector3.new(1, 0, 1)

local function play(T: any)
	local above = T.role == "ABOVE"
	local LANE = if above then 12.4 else -14.4
	local STREET = if above then -1.5 else -5.7
	local FROM, TO, RAIL = 224, 290, 255
	local FLOW = GravityConfig.Runs.FLOW

	local function spot(x: number, z: number?): Vector3
		return Vector3.new(x, FLOOR, z or LANE) + T.HIP
	end
	local anchor: any = Instance.new("InputBinding")
	anchor.Name = "FlowBinding"
	anchor.Type = Enum.InputBindingType.Scriptable
	anchor.Parent = T.player:WaitForChild("GravityLabContext"):WaitForChild("AnchorAction")
	local hook = anchor:Clone()
	hook.Parent = T.player.GravityLabContext:WaitForChild("HookAction")
	local function press()
		anchor:Fire(true)
		task.wait(0.05)
		anchor:Fire(false)
		task.wait(0.05)
	end

	-- Runs towards a point and looks at every step of it.
	local function dash(goal: Vector3, seconds: number, near: number?): ({ Sample }, boolean)
		local list: { Sample }, from = {}, os.clock()
		local watch = RunService.PostSimulation:Connect(function()
			local root = T.root()
			local velocity = root.AssemblyLinearVelocity
			local hold = root:GetAttribute("GT_HoldPoint")
			table.insert(list, {
				t = os.clock() - from,
				speed = (velocity * FLAT).Magnitude,
				up = velocity.Y,
				at = root.Position,
				state = T.motion(),
				over = T.motion() == "FREE" and typeof(hold) == "Vector3" and hold ~= Vector3.zero,
			})
		end)
		local came = T.walk(goal, seconds, near or 2)
		watch:Disconnect()
		return list, came
	end
	local function most(list: { Sample }, from: number, to: number): number
		local best = 0
		for _, sample in list do
			best = if sample.t >= from and sample.t <= to then math.max(best, sample.speed) else best
		end
		return best
	end
	local function least(list: { Sample }, from: number, to: number): number
		local best = math.huge
		for _, sample in list do
			best = if sample.t >= from and sample.t <= to then math.min(best, sample.speed) else best
		end
		return best
	end
	-- When this speed was first reached, or nil.
	local function when(list: { Sample }, speed: number): number?
		for _, sample in list do
			if sample.speed >= speed then
				return sample.t
			end
		end
		return nil
	end
	local function ready(x: number, z: number?)
		T.place(spot(x, z))
		task.wait(0.35)
	end

	-- Speeds, with empty hands.
	ready(FROM)
	local list = dash(spot(TO), 6)
	local quick, sprint = when(list, FLOW.Speed - 1), when(list, FLOW.SprintSpeed - 0.7)
	T.check("F01", "a run is at its speed almost at once", quick and quick < 0.5, quick)
	T.check("F01", "and becomes a sprint by itself, not before a moment has passed", sprint and sprint > 0.6 and sprint < 1.4, sprint)
	T.check("F01", "a sprint has a limit", most(list, 0, 9) < FLOW.SprintSpeed + 1.5, most(list, 0, 9))
	T.measure(`flow.{T.role}.empty`, string.format("%.2f s to run, %.2f s to sprint, %.1f at most", quick or -1, sprint or -1, most(list, 0, 9)))
	local stopped, slid = T.root().Position, os.clock()
	T.until_(1, function()
		return (T.root().AssemblyLinearVelocity * FLAT).Magnitude < 1
	end)
	T.check("F01", "it ends soon after the stick is let go", os.clock() - slid < 0.6 and (T.root().Position - stopped).Magnitude < 7, string.format("%.2f s, %.1f studs", os.clock() - slid, (T.root().Position - stopped).Magnitude))

	-- Turning back ends a sprint.
	ready(FROM)
	dash(spot(FROM + 40), 4, 3)
	list = dash(spot(FROM), 4)
	while #list > 0 and list[1].speed > FLOW.Speed / 2 do -- what is left of the way there
		table.remove(list, 1)
	end
	T.check("F02", "whoever turns back sprints again only after a moment", (when(list, FLOW.SprintSpeed - 0.7) or 9) > 0.6, when(list, FLOW.SprintSpeed - 0.7))
	T.check("F02", "and is at a run before that", (when(list, FLOW.Speed - 1) or 9) < 0.8, when(list, FLOW.Speed - 1))

	-- Under a heavy cargo.
	T.ask("weigh", 0.75)
	ready(FROM)
	list = dash(spot(TO), 6)
	T.check("F03", "a heavy cargo slows a courier, but never below a run", (when(list, 18) or 9) < 0.8 and least(list, 0.8, 1.6) >= 17.5, least(list, 0.8, 1.6))
	T.check("F03", "and it shows", most(list, 0, 9) < FLOW.SprintSpeed - 2, most(list, 0, 9))
	T.measure(`flow.{T.role}.heavy`, string.format("%.1f at most", most(list, 0, 9)))
	T.ask("weigh", 1)

	-- Rails.
	-- A rail of the city has stood there long before anybody runs at it. The one of this test is new every time: the run
	-- begins when this client has it too, and how long that took is written down.
	local latest = 0
	local function crossing(rail: any): ({ Sample }, boolean, boolean)
		T.ask("rail", rail)
		local asked = os.clock()
		local here = T.until_(8, function()
			for _, folder in workspace:GetChildren() do
				for _, part in if folder.Name == "TestRail" then folder:GetChildren() else {} do -- the rail, not the wall behind it
					if (part.Position - rail.at - Vector3.new(0, rail.height / 2, 0)).Magnitude < 0.05 then
						return true
					end
				end
			end
			return false
		end)
		latest = math.max(latest, os.clock() - asked)
		T.check("F04", `a rail of {rail.height} studs has reached this client`, here, `{os.clock() - asked} s`)
		ready(FROM + 6)
		local samples = dash(spot(RAIL + 12), 2.6)
		local vaulted = false
		for _, sample in samples do
			vaulted = vaulted or sample.over
		end
		return samples, T.root().Position.X > RAIL + 3, vaulted
	end
	-- The longest frame of a run: a vault lasts half a second, and a frozen client sees nothing of it.
	local function longest(samples: { Sample }): string
		local gap, when_ = 0, 0
		for index = 2, #samples do
			local took = samples[index].t - samples[index - 1].t
			if took > gap then
				gap, when_ = took, samples[index].at.X
			end
		end
		return string.format("longest frame %.2f s before x %.1f, %d samples", gap, when_, #samples)
	end
	local at = Vector3.new(RAIL, FLOOR, LANE)
	for _, height in { 1.6, 3, 3.4 } do
		local samples, passed, vaulted = crossing({ at = at, height = height })
		T.check("F04", `a rail of {height} studs is vaulted in the run`, passed and vaulted, `{passed} {vaulted}, x {T.root().Position.X}, {longest(samples)}`)
		T.measure(`flow.{T.role}.frames.{height}`, longest(samples))
		local slowest, fall = math.huge, 0
		for _, sample in samples do
			if math.abs(sample.at.X - RAIL) < 5 then
				slowest = math.min(slowest, sample.speed)
			end
			fall = math.min(fall, sample.up)
		end
		T.check("F04", `{height}: without losing the run`, slowest > 15, slowest)
		T.check("F04", `{height}: and without a landing that would hurt a fragile cargo`, fall > -28, fall)
		T.check("F04", `{height}: and it is over`, T.motion() == "GROUNDED" and T.root():GetAttribute("GT_HoldPoint") == Vector3.zero, T.motion())
	end
	T.measure(`flow.{T.role}.vault`, "1.6, 3 and 3.4 studs")
	T.measure(`flow.{T.role}.rail`, string.format("%.2f s until a new rail had reached the client, at most", latest))
	for name, rail in {
		["a rail that nobody marked"] = { at = at, height = 3, tagged = false },
		["a rail that is too high"] = { at = at, height = 4.6 },
		["a rail with a wall behind it"] = { at = at, height = 3, wall = 1.6 },
	} do
		local _, passed, vaulted = crossing(rail)
		T.check("F05", `{name} is not vaulted`, not passed and not vaulted, `{passed} {vaulted}, x {T.root().Position.X}`)
	end
	-- The body of a runner is solid: a pose that touched a wall would shake whoever runs against it.
	T.ask("rail", { at = at, height = 9, tagged = false })
	ready(FROM + 6)
	local pushed = dash(spot(RAIL + 12), 2.6)
	local from, to = math.huge, -math.huge
	for _, sample in pushed do
		if sample.t > 1.9 then
			from, to = math.min(from, sample.at.X), math.max(to, sample.at.X)
		end
	end
	T.check("F05", "whoever runs against a wall stands still there", to - from < 0.15 and to < RAIL, `{to - from} studs`)
	T.meet("rails")
	T.ask("tune", { vault = false })
	GravityConfig.Vault.Enabled = false
	T.meet("vault_off")
	local _, passed, vaulted = crossing({ at = at, height = 3 })
	T.check("F05", "the switch turns it off", not passed and not vaulted, `{passed} {vaulted}`)
	T.meet("vault_seen")
	T.ask("tune", { vault = true })
	GravityConfig.Vault.Enabled = true
	T.ask("rail", nil)

	-- A ring in the middle of a sprint: first the one, then the other courier, for it is one ring.
	local function hang()
		T.awaitPhase("DOWN", 40, 9)
		ready(FROM + 24, STREET)
		local goal = Vector3.new(281.6, FLOOR, STREET) + T.HIP
		task.delay(1.2, press)
		dash(goal, 1.5, 1)
		local caught = T.until_(1, function()
			return T.motion() == "ANCHORED"
		end)
		T.check("F06", "a sprint ends at the ring that is taken", caught, T.motion())
		if not caught then
			return
		end
		task.wait(0.8)
		local before = T.root().Position
		T.walk(before + Vector3.new(30, 0, 0), 0.7, 1)
		T.check("F06", "and a stick that is pushed there moves nobody", T.motion() == "ANCHORED" and (T.root().Position - before).Magnitude < 1.5, (T.root().Position - before).Magnitude)
		press()
		T.check("F06", "letting go, one stands again", T.until_(3, function()
			return T.motion() == "GROUNDED"
		end), T.motion())
		local again = dash(T.root().Position - Vector3.new(25, 0, 0), 1.5)
		T.check("F06", "and runs as before", most(again, 0, 2) > FLOW.Speed - 1.5, most(again, 0, 2))
	end
	if above then
		hang()
		T.mark("ring_free")
	else
		T.await("ring_free", 90)
		hang()
	end
	T.meet("ring_done", 90)

	-- Gravity turns under a sprint.
	T.awaitPhase("DOWN", 40, 5)
	ready(FROM + 4, STREET)
	T.until_(60 * T.slow, function()
		local clock = T.phase()
		return clock and clock.phase == "DOWN" and clock.remaining < 1.3
	end)
	list = dash(spot(TO + 8, STREET), 2.2)
	local left: Sample?, kept = nil, 0
	for _, sample in list do
		if left == nil and sample.state == "FREE" then
			left = sample
		elseif left and sample.t - left.t < 0.25 then
			kept = math.max(kept, sample.speed)
		end
	end
	T.check("F07", "the turn takes a runner off the floor", left ~= nil, T.motion())
	T.check("F07", "with the speed of the run, which the air then brakes", kept > 17 and list[#list].speed < 23, `{kept}, later {list[#list].speed}`)
	T.awaitPhase("DOWN", 40, 5)

	-- The Gravity Hook works everywhere since GT-B02: here too it either holds something, or says why not.
	ready(FROM)
	local held = false
	hook:Fire(true)
	task.wait(0.05)
	hook:Fire(false)
	T.until_(0.6, function()
		held = held or T.motion() == "HOOKED"
		return held
	end)
	local reason = T.root():GetAttribute("GT_RejectReason")
	T.check("F08", "the hook answers in this ward too", held or (T.motion() == "GROUNDED" and type(reason) == "string" and string.find(reason, "^HOOK_") ~= nil and reason ~= "HOOK_AREA"), `{held} {reason}`)

	-- Outside the world.
	ready(FROM)
	dash(spot(FROM + 30), 1.3)
	T.ask("place", Vector3.new(322, -130, 60))
	T.check("F08", "a runner who leaves the world is brought back", T.until_(4, function()
		return T.motion() == "RECOVERING"
	end) and T.until_(5, function()
		return T.motion() == "GROUNDED"
	end), T.motion())
	T.check("F08", "and stands", (T.root().AssemblyLinearVelocity * FLAT).Magnitude < 2, T.root().AssemblyLinearVelocity)
	ready(FROM)
	list = dash(spot(FROM + 14), 1.5)
	T.check("F08", "then runs as before, and does not start with a sprint", most(list, 0.3, 0.55) > FLOW.Speed - 1.5 and most(list, 0, 0.55) < FLOW.SprintSpeed - 1, most(list, 0, 0.55))

	-- The seat of the freight lift is stronger than a run.
	T.place(Vector3.new(213, FLOOR, if above then 5 else 9) + T.HIP) -- at its upper door, where it can be called
	T.check("F09", "the lift is at rest above", T.until_(45, function()
		local now = T.ask("lift")
		task.wait(0.2)
		if now.state == "DOCKED" and now.dock == "LOW" and above then
			T.fire("LIFT_CALL", "HIGH")
			task.wait(1)
		end
		return now.state == "DOCKED" and now.dock == "HIGH"
	end))
	local seat = Vector3.new(201, FLOOR, 7) + T.HIP + Vector3.new(if above then -3 else 3, 0, 0)
	T.place(seat)
	T.meet("in_lift")
	local rides = T.until_(12, function()
		if above then
			T.fire("LIFT_GO", "") -- it rests for a moment at a dock
			task.wait(0.4)
		end
		return T.motion() == "RIDING"
	end)
	local held = T.root().Position
	T.walk(held + Vector3.new(0, 0, 40), 1.5, 1)
	local aside = ((T.root().Position - held) * FLAT).Magnitude
	hook:Fire(true)
	task.wait(0.05)
	hook:Fire(false)
	task.wait(0.2)
	T.check("F09", "nor does a hook take a rider off the seat", T.motion() == "RIDING", T.motion())
	T.check("F09", "a rider who pushes the stick stays on the seat", rides and T.motion() == "RIDING" and aside < 1.5, `{T.motion()}, {aside} studs`)
	T.until_(20, function()
		return T.motion() == "GROUNDED"
	end)
	T.meet("lift_done")

	-- Handing over: paid once, shown once, and nobody waits for it.
	local terminal, before = "PLAZA_POST", T.snapshot()
	local receipts = #T.receipts
	local contract = T.take("MARKET_RATES")
	T.check("F10", "a contract is taken", contract ~= nil, T.refusals[#T.refusals])
	if contract then
		T.check("F10", "too far away it is refused, and nothing is shown", T.send("DELIVER", contract.id) ~= "" and workspace:FindFirstChild("Handover") == nil, T.refusals[#T.refusals])
		T.place(T.at(terminal))
		local shown, together = false, 0
		local watch = RunService.PreRender:Connect(function()
			local count = 0
			for _, thing in workspace:GetChildren() do
				count += if thing.Name == "Handover" then 1 else 0
			end
			shown, together = shown or count > 0, math.max(together, count)
		end)
		for _ = 1, 3 do
			T.fire("DELIVER", contract.id)
		end
		T.status(nil)
		local free = dash(T.root().Position - Vector3.new(14, 0, 0), 1, 1)
		T.check("F10", "the courier runs on at once", most(free, 0, 1) > 15, most(free, 0, 1))
		task.wait(1.6)
		watch:Disconnect()
		T.check("F10", "the parcel is handed over once, in sight", shown and together == 1, `{shown} {together}`)
		T.check("F10", "and the picture is gone afterwards", workspace:FindFirstChild("Handover") == nil)
		T.check("F10", "one receipt, one payment", #T.receipts == receipts + 1 and T.snapshot().credits == before.credits + 90, `{#T.receipts - receipts} receipts, {T.snapshot().credits - before.credits} Credits`)
	end

	-- Build S again, for whoever compares.
	T.meet("compare", 90)
	T.ask("tune", { profile = "S", vault = true })
	T.until_(3, function()
		return GravityLab:GetAttribute("MotionProfile") == "S"
	end)
	T.meet("compare_set")
	ready(FROM)
	list = dash(spot(TO), 2.5)
	T.check("F11", "the profile S runs at 16 and never sprints", most(list, 0.5, 9) < 17.5 and most(list, 0.5, 9) > 14.5, most(list, 0.5, 9))
	T.meet("compared")
	T.ask("tune", { vault = true })
	T.until_(3, function()
		return GravityLab:GetAttribute("MotionProfile") == nil
	end)

	local room, needed = T.ask("room"), #"NO_TARGET" + #"RECOVERING" - #"GROUNDED"
	T.check("F12", "the state of an avatar still has room for every name", room >= needed, `{room} free, {needed} needed`)
	T.measure(`flow.{T.role}.room`, room)
	anchor:Destroy()
	T.meet("flow_end", 90)
end

return { ABOVE = play, BELOW = play }

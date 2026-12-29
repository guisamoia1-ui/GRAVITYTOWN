--!strict
-- Build R: the salvage yard: the machine, the shield, the tether, one run of three crates, and nothing of it outside.

local function play(T: any)
	local LOBBY = Vector3.new(162, -297, -50)
	local STAND = Vector3.new(167, -297, -47)

	local function yard(): any
		return T.snapshot().field.yard
	end
	local function spot(x: number, z: number): Vector3
		return Vector3.new(x, -297, z)
	end
	local RACKS = { { "RACK_1", spot(128, -112) }, { "RACK_2", spot(146, -112) }, { "RACK_3", spot(170, -112) }, { "RACK_4", spot(188, -112) } } :: { { any } }

	if T.role == "BELOW" then
		-- Looks on from outside: nothing in here is theirs, and nothing reaches them.
		T.place(Vector3.new(170, -297, 10))
		T.meet("yard")
		T.check("Y01", "no tool works outside of the yard", T.send("SHIELD", "") == "TOOL_PLACE" and T.send("TETHER", "") == "TOOL_PLACE", T.refusals[#T.refusals])
		T.check("Y01", "nothing of the yard is offered outside", yard() == nil)
		T.await("yard_run", 120)
		local machine = T.ask("machine")
		local at = Vector3.new(math.clamp(machine.at.X, 130, 186), -297, math.clamp(machine.at.Z + 6, -108, -64))
		T.place(at)
		task.wait(2)
		T.check("Y06", "the machine leaves empty hands alone", T.motion() == "GROUNDED" and (T.root().Position - at).Magnitude < 3 and T.humanoid().Health == T.humanoid().MaxHealth, T.root().Position)
		T.meet("yard_end", 60)
		return
	end
	T.ask("clock", { down = 200, up = 30 })
	T.awaitPhase("DOWN", 40, 60)
	T.place(LOBBY)
	T.meet("yard")
	T.check("Y01", "tools are lent at the door", T.until_(4, function()
		return yard() ~= nil
	end))
	T.check("Y01", "and work only on the ground of the machine", T.send("SHIELD", "") == "TOOL_PLACE", T.refusals[#T.refusals])
	local before = T.snapshot()

	-- Seen with a crate: warned, then it is taken back; the courier stands where they stood.
	T.place(RACKS[2][2])
	T.check("Y02", "a crate is taken from a rack", T.until_(8, function()
		return T.send("YARD_TAKE", "RACK_2") == ""
	end) and yard().load == "CRATE")
	T.check("Y02", "one at a time", T.send("YARD_TAKE", "RACK_2") ~= "")
	local function meetMachine(): Vector3
		local machine = T.ask("machine")
		local at = Vector3.new(math.clamp(machine.at.X, 136, 180), -297, math.clamp(machine.at.Z + (if machine.at.Z < -88 then 7 else -7), -104, -68))
		T.place(at)
		return at
	end
	local at = meetMachine()
	local warned = T.until_(6, function()
		return T.ask("machine").mode == "ALERT"
	end)
	T.check("Y03", "it warns first", warned, T.ask("machine").mode)
	T.check("Y03", "and takes the crate back", T.until_(6, function()
		return yard() and yard().load == nil
	end))
	local took = (T.told("yard.took") or 0) - (T.told("yard.seen") or math.huge)
	T.check("Y03", "after a moment that can be answered", took > 0.8, string.format("%.1f s", took))
	T.check("Y03", "without touching the courier", (T.root().Position - at).Magnitude < 5 and T.humanoid().Health == T.humanoid().MaxHealth and T.motion() == "GROUNDED", T.root().Position)

	-- The shield, at the right moment.
	T.place(RACKS[3][2])
	T.until_(10, function()
		return T.send("YARD_TAKE", "RACK_3") == ""
	end)
	T.until_(12, function()
		task.wait(0.1)
		return T.ask("machine").mode == "PATROL"
	end)
	meetMachine()
	T.until_(6, function()
		return T.ask("machine").mode == "ALERT"
	end)
	T.check("Y04", "the shield is raised", T.send("SHIELD", "") == "")
	T.check("Y04", "it needs a moment before the next time", T.send("SHIELD", "") == "TOOL_WAIT", T.refusals[#T.refusals])
	T.check("Y04", "a blocked machine stands still", T.until_(4, function()
		return T.ask("machine").mode == "STUNNED"
	end), T.ask("machine").mode)
	T.check("Y04", "and the crate stays", yard().load == "CRATE")
	-- Out of the yard, and the count of the run.
	T.place(STAND)
	T.check("Y05", "one crate on the stand", T.send("YARD_DROP", "") == "" and T.until_(3, function()
		return yard().crates == 1
	end), yard() and yard().crates)
	T.check("Y05", "nothing for a crate that is not there", T.send("YARD_DROP", "") == "GONE", T.refusals[#T.refusals])

	-- The tether brings a crate from a rack.
	T.place(spot(146, -98))
	T.check("Y05", "the tether brings something", T.until_(14, function()
		return T.send("TETHER", "") == "" and yard().load == "CRATE"
	end), `{T.refusals[#T.refusals]} {yard() and yard().load}`)
	T.place(STAND)
	T.send("YARD_DROP", "")
	T.place(RACKS[4][2])
	T.until_(12, function()
		return T.send("YARD_TAKE", "RACK_4") == ""
	end)
	T.place(STAND)
	for _ = 1, 3 do
		T.fire("YARD_DROP", "")
	end
	task.wait(1)
	T.check("Y05", "a run of three is paid once", T.snapshot().credits == before.credits + 90 and T.snapshot().reputation == before.reputation + 1, T.snapshot().credits - before.credits)
	T.mark("yard_run")
	-- With a crate out of the door: it stays in the yard.
	T.place(RACKS[1][2])
	T.until_(12, function()
		return T.send("YARD_TAKE", "RACK_1") == ""
	end)
	T.place(Vector3.new(170, -297, 10))
	T.check("Y06", "nothing leaves the yard", T.until_(4, function()
		return yard() == nil
	end))
	T.check("Y06", "ordinary work goes on as before", T.work("GREASE_AND_CHAIN"))
	T.ask("clock", { down = 14, up = 14 })
	T.meet("yard_end", 60)
end

return { ABOVE = play, BELOW = play }

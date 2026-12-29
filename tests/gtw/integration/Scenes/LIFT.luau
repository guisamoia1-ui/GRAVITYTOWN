--!strict
-- Build R: the freight lift with two couriers in it, through a turn of gravity, and with one of them dying on the way.

local function play(T: any)
	local DROPGATE = Vector3.new(254, -297, 22) -- where the side of BELOW arrives
	local LOW, HIGH = Vector3.new(201, -297, 7), Vector3.new(201, -87, 7)
	local MINE = if T.role == "ABOVE" then Vector3.new(-3, 0, 0) else Vector3.new(3, 0, 1)

	local function lift(): any
		return T.ask("lift")
	end
	local function docked(dock: string, seconds: number): boolean
		return T.until_(seconds, function()
			local now = lift()
			task.wait(0.1)
			return now.state == "DOCKED" and now.dock == dock
		end)
	end
	-- Rides to the other end. Says how smooth it was and where one came out.
	local function ride(goal: Vector3, starts: boolean): (number, number, number)
		if starts then
			T.fire("LIFT_GO", "")
			T.fire("LIFT_GO", "")
		end
		local began = T.until_(8, function()
			return T.motion() == "RIDING"
		end)
		T.check("L02", "everybody inside rides", began, T.motion())
		local jump, sideways, last, seat = 0, 0, T.root().Position, T.root().Position
		local from = os.clock()
		while T.motion() == "RIDING" and os.clock() - from < 20 do
			task.wait()
			local at = T.root().Position
			jump = math.max(jump, (at - last).Magnitude)
			sideways = math.max(sideways, ((at - seat) * Vector3.new(1, 0, 1)).Magnitude)
			last = at
		end
		T.until_(3, function()
			return T.motion() == "GROUNDED"
		end)
		return jump, sideways, (T.root().Position - goal).Magnitude
	end

	T.check("L01", "the lift is at rest below", docked("LOW", 40))
	T.place(LOW + MINE)
	T.meet("in_lift")
	local jump, sideways, off = ride(HIGH + MINE, T.role == "ABOVE")
	T.check("L03", "the way up is smooth", jump < 4, string.format("largest step of a frame %.2f studs", jump))
	T.check("L03", "nobody slides or is pushed", sideways < 1.5, string.format("%.2f studs", sideways))
	T.check("L03", "both stand on the upper dock", off < 4 and T.motion() == "GROUNDED", string.format("%.1f studs off, %s", off, T.motion()))
	T.measure(`lift.{T.role}.up`, string.format("step %.2f, side %.2f, off %.2f", jump, sideways, off))
	-- Out of the car, and onto the market.
	T.check("L04", "one walks out of it", T.walk(Vector3.new(213, -90, 7 + MINE.X / 2), 6, 2.5) and T.motion() == "GROUNDED", T.root().Position)
	T.meet("out")

	-- Called from the other end while nobody is in it; the shaft is shut behind it.
	if T.role == "ABOVE" then
		T.place(Vector3.new(201, -297, 19))
		T.check("L05", "it comes when it is called", T.send("LIFT_CALL", "LOW") == "")
		T.check("L05", "a second call changes nothing", T.send("LIFT_CALL", "LOW") == "LIFT_AWAY")
		T.mark("called")
		T.check("L05", "it arrives", docked("LOW", 30))
	else
		T.await("called")
		T.until_(8, function()
			return lift().state == "MOVING"
		end)
		T.walk(Vector3.new(203, -90, 7), 3, 2)
		T.check("L05", "the gate keeps whoever is outside out of the shaft", T.root().Position.X > 207 and T.motion() == "GROUNDED", T.root().Position)
		docked("LOW", 30)
	end

	-- Through a turn of gravity, and one of them dies halfway.
	T.place(LOW + MINE)
	T.meet("in_again")
	T.ask("clock", { down = 9, up = 9 })
	T.until_(8, function()
		if T.role == "ABOVE" and lift().state == "DOCKED" then
			T.fire("LIFT_GO", "") -- it rests for a moment at a dock
			task.wait(0.4)
		end
		return T.motion() == "RIDING"
	end)
	local phaseId, turned = (T.phase() or {}).phaseId, false
	if T.role == "BELOW" then
		task.wait(5)
		T.ask("die")
		T.check("L06", "whoever dies on the way starts again at home", T.until_(12, function()
			return T.motion() == "GROUNDED" and (T.root().Position - DROPGATE).Magnitude < 12
		end), T.root().Position)
	else
		while T.motion() == "RIDING" do
			turned = turned or (T.phase() or {}).phaseId ~= phaseId
			task.wait()
		end
		T.until_(3, function()
			return T.motion() == "GROUNDED"
		end)
		T.check("L06", "gravity turned on the way and changed nothing", turned and (T.root().Position - (HIGH + MINE)).Magnitude < 4, `{turned} {T.root().Position}`)
	end
	T.ask("clock", { down = 14, up = 14 })
	T.meet("lift_end", 60)
end

return { ABOVE = play, BELOW = play }

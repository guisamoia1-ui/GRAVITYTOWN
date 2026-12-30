--!strict
-- GT-B02 / T2.A-X, D: a Gravity Convergence with two clients. One round with both sides, in both phases of gravity, and one
-- that a single courier begins and leaves.

local Town = game:GetService("ReplicatedStorage"):WaitForChild("GravityTown")
local FieldConfig = require(Town:WaitForChild("FieldConfig"))
local Spots = require(Town:WaitForChild("Spots"))

local CV = FieldConfig.Convergence

local function play(T: any)
	local above = T.role == "ABOVE"
	local DESK = Vector3.new(if above then 151 else 154, -297, -47)
	local BESIDE = { REGULATOR = Vector3.new(0, 0, 4.6), TURBINE = Vector3.new(-3.4, -1, 0), VALVE = Vector3.new(0, 0, if above then 2.4 else -2.4) }

	local function op(): any
		local snapshot = T.snapshot()
		return snapshot.field and snapshot.field.operation
	end
	local function phase(name: string, seconds: number): boolean
		return T.until_(seconds, function()
			local now = op()
			return if name == "IDLE" then now == nil and T.ask("round").phase == "IDLE" else now ~= nil and now.phase == name
		end)
	end
	local function things(): string
		return T.ask("leftovers").things
	end
	local function countOf(name: string): number
		return select(2, string.gsub(things(), name, ""))
	end
	local function go(station: string)
		T.ask("place", (Spots.get(station) :: Vector3) + BESIDE[CV.Stations[station].work] + T.HIP)
		T.until_(1.5, function()
			return Spots.isAt(T.root().Position, Spots.get(station), FieldConfig.HAND_STUDS)
		end)
	end
	-- Works at a station until it counted; the machine may shake one off, then once more.
	local function work(station: string, seconds: number): boolean
		local had = op() and op().mine or 0
		go(station)
		return T.until_(seconds, function()
			local now = op()
			if now == nil or now.phase ~= "ACTIVE" or now.mine > had then
				return true
			end
			if now.heldTill == nil then
				if not Spots.isAt(T.root().Position, Spots.get(station), FieldConfig.HAND_STUDS) then
					go(station)
				end
				T.fire("OP_WORK", station)
				T.until_(0.6, function()
					return op() == nil or op().heldTill ~= nil or op().mine > had
				end)
			end
			return false
		end) and (op() == nil or op().phase ~= "ACTIVE" or op().mine > had)
	end

	T.ask("clock", { down = 60, up = 60 })
	T.ask("rested", "CONVERGENCE")
	T.until_(15, function()
		return Spots.get("VALVE_EAST") ~= nil
	end)
	T.place(DESK)
	T.meet("desk", 90)
	local before = T.snapshot()

	-- One: both sides.
	if above then
		T.check("C01", "one calls it at the desk", T.send("OP_JOIN", "CONVERGENCE") == "" and phase("SIGNUP", 3), T.refusals[#T.refusals])
		T.mark("opened")
	else
		T.await("opened")
		T.check("C01", "the other joins whatever gathers", T.send("OP_JOIN", "") == "" and T.until_(3, function()
			return op() ~= nil and op().side == "DOWNTOWN"
		end), op() and op().side)
	end
	T.meet("joined")
	T.check("C01", "both are in the same kind of round", op().kind == "CONVERGENCE", op().kind)
	T.check("C01", "the weight and the alarm are there before it begins", countOf("RupturedWeight") == 1 and countOf("AlarmLamp") == 2, things())
	T.check("C02", "nothing to work at yet", T.send("OP_WORK", "VALVE_WEST") == "GONE", T.refusals[#T.refusals])
	T.check("C02", "it begins by itself", phase("ACTIVE", 32))
	T.check("C02", "as a contest, fair by the head", op().mode == "CONTEST" and op().needUp == CV.Need and op().needDown == CV.Need, `{op().needUp} {op().needDown}`)
	T.check("C02", "six stations are lit", countOf("StationRing") == 6, countOf("StationRing"))
	T.check("C03", "nobody works from afar", T.send("OP_WORK", "VALVE_WEST") == "WRONG_PLACE", T.refusals[#T.refusals])
	T.check("C03", "nor at something that is no station", T.send("OP_WORK", "YARD_DESK") == "GONE", T.refusals[#T.refusals])
	T.meet("active")
	-- Both at the same valve in the same moment: it counts for each side.
	T.check("C03", "one station serves both sides at once", work("VALVE_WEST", 12))
	T.meet("valve")
	T.check("C03", "and is counted for each of them", T.until_(3, function()
		return op().up == 1 and op().down == 1
	end), `{op().up} {op().down}`)
	T.check("C03", "but not twice before gravity turns", T.send("OP_WORK", "VALVE_WEST") == "STATION_DONE", T.refusals[#T.refusals])
	local worked = T.phase().phaseId
	if above then
		go("VALVE_EAST")
		T.fire("OP_WORK", "VALVE_EAST")
		T.check("C04", "hands on a valve", T.until_(3, function()
			return op().heldTill ~= nil
		end))
		T.place(DESK)
		T.check("C04", "who walks off has done nothing", T.until_(2, function()
			return op().heldTill == nil
		end) and op().mine == 1, op().mine)
	else
		go("VALVE_EAST")
		T.fire("OP_WORK", "VALVE_EAST")
		T.until_(1, function()
			return op().heldTill ~= nil
		end)
		T.die()
		T.check("C04", "a death ends the work and nothing else", op() ~= nil and op().side == "DOWNTOWN" and op().heldTill == nil and op().mine == 1, op() and op().mine)
	end
	T.meet("broken", 40)
	T.check("C05", "a brake on a gantry", work("TURBINE_NORTH", 14))
	if above then
		-- The regulators stand in the open: with gravity UP nobody can stay beside one, and the other gantry is the way.
		if T.phase().phase == "UP" then
			T.check("C05", "a regulator is out of reach from the net", T.send("OP_WORK", "REGULATOR_EAST") == "WRONG_PLACE", T.refusals[#T.refusals])
			T.check("C05", "the other brake is not", work("TURBINE_SOUTH", 14))
		else
			T.check("C05", "a regulator on the ground", work("REGULATOR_EAST", 14), T.phase().phase)
		end
	end
	T.meet("high", 60)
	-- The turn of gravity opens everything again.
	T.until_(65, function()
		return T.phase().phaseId ~= worked
	end)
	if above then
		T.check("C06", "after the turn the same station counts again", work("VALVE_WEST", 12), T.phase().phase)
		for _, station in { "TURBINE_NORTH", "TURBINE_SOUTH", "VALVE_EAST", "TURBINE_NORTH", "VALVE_WEST" } do
			if op() and op().phase == "ACTIVE" then
				T.say(`{station} {T.phase().phase}: {work(station, 12)} {op().up}`)
			end
		end
	end
	T.check("C06", "the larger share ends it", phase("RESULT", 70) and op().winner == "UPTOWN", op() and `{op().phase} {op().winner} {op().up} {op().down}`)
	task.wait(1.5)
	local after = T.snapshot()
	T.check("C07", "both are paid for what they did, once", after.credits == before.credits + (if above then 130 else 110) and after.reputation == before.reputation + 2, `{after.credits - before.credits} Cr, {after.reputation - before.reputation} Rep`)
	T.check("C07", "the colours of the winner go up", countOf("FlagUptown") == 1 and countOf("FlagDowntown") == 0, things())
	T.check("C07", "the yard is empty again", phase("IDLE", 25))
	T.check("C07", "nothing of it is left but the flag", countOf("StationRing") + countOf("RupturedWeight") + countOf("AlarmLamp") == 0, things())
	T.meet("first_over", 90)

	-- Two: one courier alone, who leaves.
	T.place(DESK)
	T.meet("desk_two")
	before = T.snapshot()
	if above then
		T.check("C08", "one can call it alone", T.send("OP_JOIN", "CONVERGENCE") == "")
		T.check("C08", "and works against the clock", phase("ACTIVE", 32) and op().mode == "TOGETHER" and op().needUp == CV.NeedTogether, op() and op().mode)
		T.mark("second")
		T.await("tried")
		T.check("C08", "it counts", work("VALVE_EAST", 14) and op().up == 1, op() and op().up)
		T.check("C08", "leaving is one word", T.send("OP_LEAVE", "") == "")
	else
		T.await("second")
		go("VALVE_EAST")
		T.check("C08", "who is not in it works at nothing", T.send("OP_WORK", "VALVE_EAST") == "GONE", T.refusals[#T.refusals])
		T.check("C08", "and gets in no more", T.send("OP_JOIN", "") ~= "", T.refusals[#T.refusals])
		T.place(DESK)
		T.mark("tried")
	end
	T.check("C09", "without couriers it ends by itself", T.until_(45, function()
		task.wait(0.2)
		return T.ask("round").phase == "IDLE"
	end), T.ask("round").phase)
	T.check("C09", "nobody is paid for nothing", T.snapshot().credits == before.credits, T.snapshot().credits - before.credits)
	T.check("C09", "and nothing is left", countOf("StationRing") + countOf("RupturedWeight") + countOf("AlarmLamp") == 0, things())
	T.ask("clock", { down = 14, up = 14 })
	T.meet("convergence_end", 120)
end

return { ABOVE = play, BELOW = play }

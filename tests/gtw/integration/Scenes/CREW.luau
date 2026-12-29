--!strict
-- Build R: the great cargo, by two couriers of opposite sides, and what happens when one of them goes.

local function play(T: any)
	local BAY = Vector3.new(184, -297, -9)
	local POSTS = { STEADY_EXCHANGE = Vector3.new(160, -297, 44), STEADY_SPAN = Vector3.new(230, -187, 31.4), STEADY_PLAZA = Vector3.new(311, -87, 12) }
	local ORDER = { "STEADY_EXCHANGE", "STEADY_SPAN", "STEADY_PLAZA" }

	local function crew(): any
		return T.snapshot().field.crew
	end
	local function count(value: number, seconds: number): boolean
		return T.until_(seconds, function()
			return crew() ~= nil and crew().post == value
		end)
	end
	local function steady(name: string, spot: Vector3, again: string?)
		T.place(spot + Vector3.new(3, 0, -2))
		T.meet(`at_{name}{again or ""}`, 40)
		return spot
	end

	T.place(BAY + (if T.role == "ABOVE" then Vector3.new(2, 0, 2) else Vector3.new(-6, 0, 0))) -- under the roof of the bay, for either phase
	T.check("C01", "both are at the bay", T.motion() == "GROUNDED" and (T.root().Position - BAY).Magnitude < 9, `{T.root().Position} {T.motion()}`)
	T.meet("bay")
	if T.role == "ABOVE" then
		T.check("C01", "a great cargo starts at its bay and nowhere else", T.send("CREW_START", "MAYBE") == "UNKNOWN")
		T.check("C01", "the call goes out", T.send("CREW_START", "TOGETHER") == "" and T.until_(3, function()
			return crew() ~= nil
		end), `{T.refusals[#T.refusals]} {T.root().Position} {T.motion()}`)
		T.check("C01", "nothing is carried before somebody agreed", T.send("CREW_TAKE", "") == "NOT_READY")
		T.mark("called")
		T.await("joined")
		T.until_(3, function()
			return crew().state == "LOOSE"
		end)
		T.check("C02", "the roles are said", crew().role == "CARRIER" and crew().partner ~= nil, crew().role)
		T.check("C02", "no contract beside it", T.send("ACCEPT", "RISING_POST") == "IN_CREW" or T.refusals[#T.refusals] == "WRONG_PLACE", T.refusals[#T.refusals])
		T.check("C02", "the carrier takes it", T.send("CREW_TAKE", "") == "" and T.until_(3, function()
			return crew().state == "CARRIED"
		end))
		T.check("C02", "it weighs", T.until_(3, function()
			return ((T.ask("control") or {}).GT_CargoControl or 1) < 1
		end))
		local before = T.snapshot()
		for index, name in ORDER do
			steady(name, POSTS[name])
			if index == 1 then
				T.check("C03", "the carrier cannot steady it", T.send("CREW_HOLD", name) == "NOT_READY", T.refusals[#T.refusals])
				T.check("C03", "no delivery before the posts", T.send("CREW_DELIVER", "") ~= "")
				T.mark("carrier_tried")
			end
			T.check("C03", `post {index} is held`, count(index, 12), crew() and crew().post)
		end
		T.place(T.at("PLAZA_POST"))
		for _ = 1, 3 do
			T.fire("CREW_DELIVER", "")
		end
		T.until_(4, function()
			return crew() == nil
		end)
		task.wait(0.6)
		T.check("C04", "the carrier is paid once", T.snapshot().credits == before.credits + 150 and T.snapshot().reputation == before.reputation + 2, T.snapshot().credits - before.credits)
		T.mark("crew_paid")
		T.await("crew_counted")
		T.place(BAY + Vector3.new(2, 0, 2))
		T.check("C04", "and not again right away", T.send("CREW_START", "ALONE") == "RESTING", T.refusals[#T.refusals])
		-- Again, and the carrier leaves in the middle.
		T.ask("rested", "GREAT_CARGO")
		T.meet("again")
		T.send("CREW_START", "TOGETHER")
		T.await("joined_again")
		T.until_(3, function()
			return crew() ~= nil and crew().state == "LOOSE"
		end)
		T.check("C05", "the same two may do it again", T.send("CREW_TAKE", "") == "", T.refusals[#T.refusals])
		steady(ORDER[1], POSTS[ORDER[1]], "_again")
		T.check("C05", "the first post is held", count(1, 12), crew() and crew().post)
		T.meet("before_leave")
		T.check("C05", "leaving is always possible", T.send("CREW_LEAVE", "") == "" and T.until_(3, function()
			return crew() == nil
		end))
		local kept = T.snapshot().credits
		T.mark("left")
		T.await("solo_done", 90)
		T.check("C05", "whoever left is not paid", T.snapshot().credits == kept)
		local left = T.ask("leftovers")
		T.check("C07", "nothing of it is left behind", string.find(left.things, "GreatCargo") == nil, left.things)
	else
		T.check("C01", "the other side is asked too", T.until_(8, function()
			return T.snapshot().field.invite ~= nil
		end), T.snapshot().field.invite and T.snapshot().field.invite.kind)
		T.await("called")
		T.check("C02", "and joins", T.send("INVITE_YES", T.snapshot().field.invite.id) == "" and T.until_(3, function()
			return crew() ~= nil and crew().role == "STEADY"
		end), crew() and crew().role)
		T.mark("joined")
		local before = T.snapshot()
		for index, name in ORDER do
			steady(name, POSTS[name])
			if index == 1 then
				T.await("carrier_tried")
				T.check("C03", "a post out of turn is refused", T.send("CREW_HOLD", ORDER[3]) == "WRONG_PLACE", T.refusals[#T.refusals])
			end
			T.fire("CREW_HOLD", name)
			T.fire("CREW_HOLD", name)
			T.check("C03", `post {index} is held`, count(index, 12), crew() and crew().post)
		end
		T.check("C04", "the second courier cannot deliver it", T.send("CREW_DELIVER", "") ~= "")
		T.await("crew_paid")
		task.wait(0.5)
		T.check("C04", "the second courier is paid once too", T.snapshot().credits == before.credits + 150, T.snapshot().credits - before.credits)
		T.mark("crew_counted")
		T.ask("rested", "GREAT_CARGO")
		T.place(BAY + Vector3.new(-6, 0, 0))
		T.meet("again")
		T.until_(8, function()
			return T.snapshot().field.invite ~= nil
		end)
		T.send("INVITE_YES", T.snapshot().field.invite and T.snapshot().field.invite.id)
		T.mark("joined_again")
		steady(ORDER[1], POSTS[ORDER[1]], "_again")
		task.wait(0.5)
		T.fire("CREW_HOLD", ORDER[1])
		count(1, 12)
		T.meet("before_leave")
		T.await("left")
		T.check("C05", "whoever stays goes on alone from the last post", T.until_(4, function()
			return crew() ~= nil and crew().role == "ALONE" and crew().state == "LOOSE" and crew().post == 1
		end), crew() and `{crew().role} {crew().state} {crew().post}`)
		before = T.snapshot()
		T.place(crew().rest + T.HIP + Vector3.new(3, 0, 0))
		T.check("C06", "takes it up", T.send("CREW_TAKE", "") == "")
		-- A fall puts it back to the last post and costs nothing else.
		T.die()
		T.until_(3, function()
			return crew() ~= nil and crew().state == "LOOSE"
		end)
		T.check("C06", "a death puts it back to the last post", crew() ~= nil and crew().post == 1 and crew().drops == 2, crew() and crew().drops)
		T.place(POSTS[ORDER[1]] + Vector3.new(3, 0, -2))
		T.send("CREW_TAKE", "")
		for index = 2, 3 do
			T.place(POSTS[ORDER[index]] + Vector3.new(3, 0, -2))
			T.send("CREW_HOLD", ORDER[index])
			T.check("C06", `post {index} is held alone`, count(index, 16), crew() and crew().post)
		end
		T.place(T.at("PLAZA_POST"))
		T.fire("CREW_DELIVER", "")
		T.fire("CREW_DELIVER", "")
		T.until_(4, function()
			return crew() == nil
		end)
		task.wait(0.6)
		T.check("C06", "one courier alone is paid for it as well", T.snapshot().credits == before.credits + 125, T.snapshot().credits - before.credits)
		T.mark("solo_done")
	end
	T.meet("crew_end", 60)
end

return { ABOVE = play, BELOW = play }

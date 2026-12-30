--!strict
-- Build R, first half: a parcel that was lost, brought back by a courier of the other side.

local function play(T: any)
	local LOST = Vector3.new(230, -87, 13) -- on the street of Bridge Market
	local AWAY = Vector3.new(322, -87, 4)

	local function lose(contractId: string)
		T.take(contractId)
		T.place(LOST)
		task.wait(0.4)
		T.fire("RECOVER_TEST") -- unknown to the server: only an answer, never an effect
		T.die()
		T.until_(3, function()
			return T.contract() == nil and T.snapshot().field.lost ~= nil
		end)
	end

	if T.role == "ABOVE" then
		-- The owner. Death is a loss: the contract ends, the parcel stays where the courier stood.
		lose("MARKET_RATES")
		local lost = T.snapshot().field.lost
		T.check("R01", "a parcel that was lost lies where its courier last stood", lost and (lost.point - (LOST - T.HIP)).Magnitude < 9, lost and lost.point)
		T.check("R01", "the lost contract itself is closed", T.contract() == nil)
		T.place(AWAY)
		T.meet("lost")
		T.check("R02", "the owner asks", T.send("RESCUE_ASK", lost.id) == "", T.refusals[#T.refusals])
		T.check("R02", "asking again at once is refused", T.send("RESCUE_ASK", lost.id) == "ASKED", T.refusals[#T.refusals])
		T.await("declined")
		T.check("R02", "a no leaves the owner free", T.snapshot().field.lost ~= nil and T.snapshot().field.lost.helper == nil)
		-- The limit between two calls is for players; the scene waits for it.
		local asked = T.told("rescue.asked")
		T.check("R02", "and may ask again later", T.until_(55, function()
			T.fire("RESCUE_ASK", lost.id)
			task.wait(1.5)
			return T.told("rescue.asked") ~= asked
		end), T.refusals[#T.refusals])
		T.await("said_yes", 70)
		T.until_(3, function()
			return T.snapshot().field.lost.helper ~= nil
		end)
		T.check("R03", "the owner sees who comes", T.snapshot().field.lost.helper ~= nil, T.snapshot().field.lost.helper)
		T.check("R03", "the owner can take no other contract meanwhile", T.send("ACCEPT", "BALLAST_ORDERS") ~= "")
		local before = T.snapshot().credits
		T.mark("ready")
		T.await("fetched")
		-- Two people meet on the same floor: the scene before this one may have left the clock in any place.
		T.awaitPhase("DOWN", 40, 5)
		T.place(AWAY)
		T.mark("beside")
		T.await("handed")
		T.check("R04", "the parcel is the owner's again, on the way", T.status("IN_TRANSIT", 4), T.contract() and T.contract().status)
		T.check("R04", "the parcel is gone from the street", T.snapshot().field.lost == nil)
		local contract = T.contract()
		T.place(T.at("PLAZA_POST"))
		for _ = 1, 3 do
			T.fire("DELIVER", contract.id)
		end
		T.status(nil)
		task.wait(0.5)
		T.check("R05", "the owner is paid their share, once", T.snapshot().credits == before + 72, T.snapshot().credits - before)
		T.mark("delivered")
		T.await("counted")
		-- Fetching it alone.
		lose("WEIGHT_SLIPS")
		local own = T.snapshot().field.lost
		T.check("R06", "one's own parcel cannot be fetched from afar", T.send("RESCUE_FETCH", own.id) == "WRONG_PLACE", T.refusals[#T.refusals])
		T.place(own.point + T.HIP)
		T.check("R06", "and can be picked up where it lies", T.send("RESCUE_FETCH", own.id) == "" and T.status("IN_TRANSIT", 3))
		-- Lost twice is lost.
		T.die()
		task.wait(0.5)
		T.check("R06", "a parcel that is lost again is gone", T.snapshot().field.lost == nil)
		T.meet("rescue_end", 90)
		local left = T.ask("leftovers")
		T.check("R07", "nothing is left of it in the street or on a back", not string.find(left.things, "Crate") or T.snapshot().field.lost == nil, left.things)
	else
		-- The helper, of the other side. Another scene may have been played before this one.
		local wrote = T.ask("counts") or {}
		T.place(Vector3.new(250, -87, 9))
		T.meet("lost")
		T.check("R02", "the call arrives", T.until_(8, function()
			return T.snapshot().field.invite ~= nil
		end), T.snapshot().field.invite and T.snapshot().field.invite.kind)
		local invite = T.snapshot().field.invite
		T.check("R02", "nothing is taken by whoever has not agreed", T.send("RESCUE_TAKE", invite and invite.id) == "GONE", T.refusals[#T.refusals])
		T.fire("INVITE_NO", invite.id)
		T.until_(3, function()
			return T.snapshot().field.invite == nil or T.snapshot().field.invite.id ~= invite.id
		end)
		T.mark("declined")
		T.until_(70, function()
			return T.snapshot().field.invite ~= nil
		end)
		invite = T.snapshot().field.invite
		T.check("R03", "a yes makes one a helper", T.send("INVITE_YES", invite.id) == "" and T.until_(3, function()
			return T.snapshot().field.helping ~= nil
		end))
		T.check("R03", "a second yes finds nothing", T.send("INVITE_YES", invite.id) == "GONE")
		T.mark("said_yes")
		local job = T.snapshot().field.helping
		local before = T.snapshot().credits
		T.await("ready")
		T.check("R04", "not handed over before it was taken", T.send("RESCUE_HAND", job.id) == "GONE")
		T.check("R04", "not taken from afar", (job.point - T.root().Position).Magnitude < 9 or T.send("RESCUE_TAKE", job.id) == "WRONG_PLACE")
		T.place(job.point + T.HIP)
		T.check("R04", "taken where it lies", T.send("RESCUE_TAKE", job.id) == "" and T.until_(3, function()
			return T.snapshot().field.helping.carried
		end))
		T.check("R04", "the helper cannot deliver it", T.contract() == nil and T.send("DELIVER", job.id) ~= "")
		T.check("R04", "not handed over from afar", T.send("RESCUE_HAND", job.id) == "WRONG_PLACE")
		T.mark("fetched")
		T.await("beside")
		T.place(AWAY + Vector3.new(-4, 0, 2))
		T.check("R04", "handed over beside the owner", T.send("RESCUE_HAND", job.id) == "", `{T.refusals[#T.refusals]} {T.root().Position} {T.phase() and T.phase().phase}`)
		task.wait(0.4)
		T.check("R05", "carrying it back alone pays nothing yet", T.snapshot().credits == before)
		T.mark("handed")
		T.await("delivered")
		T.until_(4, function()
			return T.snapshot().credits > before
		end)
		task.wait(0.5)
		T.check("R05", "the helper is paid once, when the owner has delivered", T.snapshot().credits == before + 45, T.snapshot().credits - before)
		T.check("R05", "and nothing of the owner's work is written to the helper", (T.ask("counts") or {}).MARKET_RATES == wrote.MARKET_RATES and (T.ask("counts") or {}).CARGO_RESCUE == (wrote.CARGO_RESCUE or 0) + 1)
		T.mark("counted")
		T.meet("rescue_end", 90)
	end
end

return { ABOVE = play, BELOW = play }

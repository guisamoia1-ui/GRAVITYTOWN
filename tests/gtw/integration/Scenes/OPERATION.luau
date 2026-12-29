--!strict
-- Build S: three rounds of a Gravity Operation. One with both sides, one with a single courier while the other goes on
-- with ordinary work, one that everybody leaves. Then the page that both sides want, by an operation and alone.

local Town = game:GetService("ReplicatedStorage"):WaitForChild("GravityTown")
local Chapter = require(Town:WaitForChild("Chapter"))
local FieldConfig = require(Town:WaitForChild("FieldConfig"))
local Spots = require(Town:WaitForChild("Spots"))
local GearStats = require(game:GetService("ReplicatedStorage"):WaitForChild("GravityLab"):WaitForChild("GearStats"))

local function play(T: any)
	local above = T.role == "ABOVE"
	local DESK = Vector3.new(if above then 151 else 154, -297, -47)
	local OUTSIDE = Vector3.new(170, -297, 10)
	local mine, theirs = FieldConfig.Operation.Stands[T.side], FieldConfig.Operation.Stands[if above then "DOWNTOWN" else "UPTOWN"]
	local GEAR = if above then "MK2" else "RIVETLINE"

	local function op(): any
		local snapshot = T.snapshot()
		return snapshot.field and snapshot.field.operation
	end
	local function load(): string?
		local field = T.snapshot().field
		return if field and field.yard then field.yard.load else nil
	end
	local function phase(name: string, seconds: number): boolean
		return T.until_(seconds, function()
			local now = op()
			return if name == "IDLE" then now == nil and T.ask("round").phase == "IDLE" else now ~= nil and now.phase == name
		end)
	end
	local function spot(id: string): Vector3
		T.until_(15, function()
			return Spots.get(id) ~= nil
		end)
		return (Spots.get(id) :: Vector3) + T.HIP
	end
	-- Gets a page, from the place where it lies.
	local function find(from: number, seconds: number): boolean
		local at = from
		return load() == "PAGE" or T.until_(seconds, function()
			T.place(spot(`PAGE_{at}`))
			T.fire("OP_TAKE", "")
			at = at % 6 + 1
			return T.until_(1, function()
				return load() == "PAGE"
			end)
		end)
	end
	-- Brings one to the own stand; the machine may take it on the way, then once more.
	local function bring(from: number): boolean
		local had = op() and op().mine or 0
		return T.until_(35, function()
			if op() == nil or op().phase ~= "ACTIVE" then
				return true
			end
			if find(from, 10) then
				T.place(spot(mine))
				T.fire("OP_BRING", "")
				T.fire("OP_BRING", "")
				T.until_(4, function()
					return load() == nil
				end)
			end
			return op() == nil or op().phase ~= "ACTIVE" or op().mine > had
		end)
	end
	-- The numbers of the avatar's own motion that gear changes, as the server has them.
	local function motion(): { [string]: number }
		local all, list = T.ask("control") or {}, {}
		for field, limit in GearStats.Limits do
			list[field] = all[limit.attribute]
		end
		return list
	end
	local function same(a: { [string]: number }, b: { [string]: number }): boolean
		for field in GearStats.Limits do
			if a[field] ~= b[field] then
				return false
			end
		end
		return true
	end

	-- Before: gear of their own, and for one of them the last chapter waits for a page.
	T.ask("clock", { down = 200, up = 30 })
	T.ask("wear", GEAR)
	if above then
		T.ask("before", "SAME_MANIFEST")
		T.place(Vector3.new(272, -87, -23))
		T.check("G08", "Odile asks for a page", T.send("TALK", "Odile") == "", T.refusals[#T.refusals])
	end
	-- What is predicted may hold 1024 bytes of attributes: the longest names of the city have to fit as well.
	local room, needed = T.ask("room"), #"NO_TARGET" + #"RECOVERING" - #"GROUNDED"
	for tag, attribute in { GravityAnchor = "AnchorId", GravityCheckpoint = "CheckpointId" } do
		local longest = 0
		for _, thing in game:GetService("CollectionService"):GetTagged(tag) do
			longest = math.max(longest, #tostring(thing:GetAttribute(attribute) or thing:GetAttribute("Id") or ""))
		end
		needed += longest - (if tag == "GravityCheckpoint" then #tostring(T.root():GetAttribute("GT_CheckpointId") or "") else 0)
	end
	T.check("G00", "the state of an avatar has room for every name", room >= needed, `{room} free, {needed} needed`)
	T.measure(`room.{T.role}`, `{room} of {needed}`)
	T.place(OUTSIDE)
	T.meet("ready", 90)
	T.check("G01", "one signs up at the desk and nowhere else", T.send("OP_JOIN", "") == "WRONG_PLACE", T.refusals[#T.refusals])
	T.place(DESK)
	T.meet("desk")
	local own, before = motion(), T.snapshot()
	T.check("G04", "the gear works before", not same(own, GearStats.of(nil) :: any))

	-- One: both sides.
	if above then
		T.check("G01", "one opens a round", T.send("OP_JOIN", "") == "" and phase("SIGNUP", 3))
		T.mark("opened")
	else
		T.await("opened")
		T.check("G01", "the other is told and is not in it", phase("SIGNUP", 3) and op().side == nil)
		T.check("G01", "and joins by their own word", T.send("OP_JOIN", "") == "" and T.until_(3, function()
			return op().side == "DOWNTOWN"
		end), op() and op().side)
	end
	T.meet("joined")
	T.check("G01", "nobody joins twice", T.send("OP_JOIN", "") ~= "" and T.ask("round").count == 2, T.ask("round").count)
	T.check("G02", "it begins by itself", phase("ACTIVE", 32))
	T.check("G02", "as a contest", op().mode == "CONTEST" and op().target == FieldConfig.Operation.Target, op().mode)
	T.check("G04", "everybody has the same equipment in it", T.until_(3, function()
		return same(motion(), GearStats.of(nil) :: any)
	end))
	T.meet("active")
	-- Both reach for the same page in the same moment.
	T.place(spot("PAGE_1") + Vector3.new(if above then -2 else 2, 0, 0))
	T.meet("page")
	local fired = time()
	for _ = 1, 3 do
		T.fire("OP_TAKE", "")
	end
	T.until_(0.7, function()
		return load() == "PAGE"
	end)
	local got, held = load() == "PAGE", T.ask("pages_held")
	T.mark("got", got)
	local other = T.await("got")
	T.check("G03", "one page goes to one courier", got ~= other and held == 1, string.format("%s %s, %d held, asked at %.2f, now %.2f %s, machine seen %s took %s", tostring(got), tostring(other), held, fired, time(), tostring(load()), tostring(T.told("yard.seen")), tostring(T.told("yard.took"))))
	if above then
		T.check("G03", "a page counts once", bring(1) and op().mine == 1 and op().up == 1, `{op().mine} {op().up}`)
		for index = 2, 5 do
			bring(index)
		end
		T.check("G03", "five are counted", op().up == 5, op().up)
		T.await("one", 90)
		bring(1)
	else
		T.check("G05", "a page in hand", find(5, 12))
		T.place(spot(theirs))
		T.check("G03", "the other stand takes nothing from them", T.send("OP_BRING", "") == "WRONG_PLACE" or load() == nil, T.refusals[#T.refusals])
		T.die()
		T.check("G05", "a death takes the page and nothing else", op() ~= nil and op().side == "DOWNTOWN" and load() == nil, op() and op().side)
		T.check("G04", "still the same equipment after it", T.until_(3, function()
			return same(motion(), GearStats.of(nil) :: any)
		end))
		T.check("G05", "and one goes on", bring(4) and op().down == 1, op() and op().down)
		T.mark("one")
	end
	T.check("G06", "the sixth page ends it", phase("RESULT", 60) and op().winner == "UPTOWN", op() and op().winner)
	task.wait(1)
	local after = T.snapshot()
	T.check("G06", "both are paid for what they brought, once", after.credits == before.credits + (if above then 130 else 110) and after.reputation == before.reputation + 2, `{after.credits - before.credits} Cr, {after.reputation - before.reputation} Rep`)
	T.check("G04", "their own gear is back", T.until_(3, function()
		return same(motion(), own)
	end))
	local gear = T.ask("gear")
	T.check("G04", "and was theirs all the time", gear.upgrades[GEAR] == true)
	T.check("G06", "the yard is empty again", phase("IDLE", 25))
	T.check("G06", "no page is left", string.find(T.ask("leftovers").things, "Manifest") == nil, T.ask("leftovers").things)
	T.meet("first_over", 90)

	-- Two: one courier alone. The other looks on, cannot get in any more, and has their ordinary work.
	T.place(DESK)
	T.meet("desk_two")
	before = T.snapshot()
	if above then
		T.check("G07", "a second round can be called", T.send("OP_JOIN", "") == "")
		T.check("G07", "alone it is a job against the clock", phase("ACTIVE", 32) and op().mode == "TOGETHER" and op().target == FieldConfig.Operation.Quota, op() and op().mode)
		T.mark("second")
		T.await("tried")
		for index = 1, 3 do
			bring(index * 2 - 1)
		end
		T.check("G07", "and it can be done", phase("RESULT", 10) and op().winner == "BOTH", op() and op().winner)
		task.wait(1)
		T.check("G07", "too soon after the last one it pays nothing", T.snapshot().credits == before.credits and T.told("op.unpaid") ~= nil, T.snapshot().credits - before.credits)
	else
		T.await("second")
		T.check("G07", "nobody gets in late", T.send("OP_JOIN", "") == "OP_RUNNING", T.refusals[#T.refusals])
		T.place(spot("PAGE_6"))
		T.check("G07", "who is not in it takes no page", T.send("OP_TAKE", "") ~= "" and load() == nil, T.refusals[#T.refusals])
		T.check("G07", "and keeps their own gear", same(motion(), own))
		T.mark("tried")
		T.check("G07", "ordinary work goes on beside it", T.work("GREASE_AND_CHAIN"))
	end
	phase("IDLE", 90)
	T.meet("second_over", 90)

	-- Three: everybody goes, one by a word and one by walking away.
	T.ask("rested", "OPERATION")
	T.place(DESK)
	T.meet("desk_three")
	before = T.snapshot()
	if above then
		T.send("OP_JOIN", "")
		T.mark("third")
	else
		T.await("third")
		T.send("OP_JOIN", "")
	end
	phase("ACTIVE", 32)
	T.meet("third_active")
	if above then
		T.check("G09", "leaving is one word", T.send("OP_LEAVE", "") == "" and T.until_(2, function()
			return op() == nil or op().side == nil
		end))
		T.check("G09", "their gear is back at once", T.until_(2, function()
			return same(motion(), own)
		end))
	else
		T.place(OUTSIDE)
	end
	T.check("G09", "without couriers it ends by itself", T.until_(45, function()
		task.wait(0.2)
		return T.ask("round").phase == "IDLE"
	end), T.ask("round").phase)
	T.check("G09", "nobody is paid for nothing", T.snapshot().credits == before.credits, T.snapshot().credits - before.credits)
	local left = T.ask("leftovers")
	T.check("G09", "nothing is left of it", string.find(left.things, "Manifest") == nil, left.things)
	T.meet("third_over", 60)

	-- The page: one of them has theirs from the operation, the other gets one alone.
	if not above then
		T.ask("before", "SAME_MANIFEST")
		T.place(Vector3.new(272, -87, -23))
		T.send("TALK", "Odile")
		for _, rack in { { "RACK_2", 146 }, { "RACK_3", 170 }, { "RACK_1", 128 } } :: { { any } } do
			T.until_(30, function()
				T.place(Vector3.new(rack[2], -297, -109))
				T.fire("YARD_TAKE", rack[1])
				T.until_(1, function()
					return load() == "CRATE"
				end)
				T.place(Vector3.new(167, -297, -47))
				return load() == "CRATE" and T.send("YARD_DROP", "") == ""
			end)
		end
	end
	T.place(Vector3.new(256, -87, -16))
	T.check("G08", "Aldwyn has something to say to it", T.send("TALK", "Aldwyn") == "", `{T.refusals[#T.refusals]} {(T.ask("counts") or {}).MANIFEST_PAGE}`)
	T.place(Vector3.new(290, -87, -16))
	T.check("G08", "so has Renske", T.send("TALK", "Renske") == "", T.refusals[#T.refusals])
	T.place(Vector3.new(272, -87, -23))
	T.check("G08", "Odile asks what to do with it", T.send("TALK", "Odile") == "DECIDE", T.refusals[#T.refusals])
	before = T.snapshot()
	for _ = 1, 3 do
		T.fire("DECIDE", if above then "READ" else "SEAL")
	end
	task.wait(1)
	after = T.snapshot()
	T.check("G08", "either answer is paid the same, once", after.credits == before.credits + 220 and after.reputation == before.reputation + 3, `{after.credits - before.credits} Cr`)
	local written = false
	for _, page in Chapter.Shared do
		written = written or page.id == "SAME_MANIFEST" and Chapter.isDone(after, page)
	end
	T.check("G08", "and the page is in the book", written)
	T.ask("clock", { down = 14, up = 14 })
	T.meet("operation_end", 120)
end

return { ABOVE = play, BELOW = play }

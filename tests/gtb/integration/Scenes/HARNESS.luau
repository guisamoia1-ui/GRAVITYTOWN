--!strict
-- GT-B02 / T2.A-X.1: the Gravity Lock Harness between two couriers on Clockgate Square (sides = "UPTOWN"). ABOVE hangs on the
-- ring at the north-east corner and lets go of it in every way there is; BELOW stands beside it and says what is seen and
-- heard from there. The cable and its sounds come once, after the server's word, and never outlive the hold.

local RING, ID = Vector3.new(-59.5, 4.5, -7), "ANCHOR_SQUARE_NE"
local STAND, WATCH = Vector3.new(-63, 3, -7), Vector3.new(-66, 3, 3)
local BESIDE = Vector3.new(-59.5, 3, -3.5)
local NOWHERE = Vector3.new(-66, 3, 40) -- no ring within reach
local CUES = { "GLH_LOCK", "GLH_RELEASE", "GLH_TENSION", "GLH_DENY" }

local function play(T: any)
	local above = T.role == "ABOVE"
	local Players = game:GetService("Players")
	local CollectionService = game:GetService("CollectionService")
	local HarnessLook = require(T.town:WaitForChild("HarnessLook")) :: any
	local Audio = require(T.town:WaitForChild("Audio")) :: any

	local keys: { [string]: any } = {}
	for _, name in { "AnchorAction", "RecoverAction" } do
		local binding: any = Instance.new("InputBinding")
		binding.Name = "HarnessSceneBinding"
		binding.Type = Enum.InputBindingType.Scriptable
		binding.Parent = T.player:WaitForChild("GravityLabContext"):WaitForChild(name)
		keys[name] = binding
	end
	local function press(name: string)
		keys[name]:Fire(true)
		task.wait(0.06)
		keys[name]:Fire(false)
	end

	-- Whose harness this client looks at: ABOVE at their own, BELOW at that of ABOVE.
	local function hanger(): Player?
		if above then
			return T.player
		end
		for _, player in Players:GetPlayers() do
			if player:GetAttribute("TestRole") == "ABOVE" then
				return player
			end
		end
		return nil
	end
	local function look(): any
		local player = hanger()
		return if player then HarnessLook.stateOf(player) else nil
	end
	local function latched(): string?
		local player = hanger()
		return if player then player:GetAttribute("LatchedTo") :: string? else nil
	end
	local function hangs(): boolean
		local now = look()
		return now ~= nil and now.locked and now.cable and now.away and latched() == ID
	end
	local function free(): boolean
		local now = look()
		return latched() == nil and (now == nil or (not now.locked and not now.cable and not now.away))
	end
	local function heard(since: number): { [string]: number }
		local count: { [string]: number } = {}
		for _, cue in CUES do
			count[cue] = 0
		end
		for _, entry in Audio.log do
			if entry.at >= since and count[entry.name] and entry.self == above then
				count[entry.name] += 1
			end
		end
		return count
	end
	local function told(count: { [string]: number }): string
		local now = look()
		return string.format("lock %d, release %d, creak %d, deny %d, ring %s, %s", count.GLH_LOCK, count.GLH_RELEASE, count.GLH_TENSION, count.GLH_DENY, tostring(latched()), if now then `cable {now.cable}, clip away {now.away}` else "no harness")
	end
	local who = if above then "on oneself" else "on the other"

	-- One way to hang and one way to come off, looked at by both.
	local function round(id: string, name: string, off: () -> (), releases: { number })
		T.meet(`{id} ready`)
		local from = os.clock()
		if above then
			press("AnchorAction")
		end
		local came = T.until_(4, hangs)
		task.wait(0.4)
		local count = heard(from)
		T.check(id, `{name}: the cable is on the ring, {who}, with one sound`, came and count.GLH_LOCK == 1 and count.GLH_RELEASE == 0 and count.GLH_DENY == 0, told(count))
		T.meet(`{id} seen`)
		off()
		local left = T.until_(4, free)
		task.wait(0.5)
		count = heard(from)
		T.check(id, `{name}: nothing of it stays, {who}, and no sound comes twice`, left and free() and count.GLH_LOCK == 1 and count.GLH_RELEASE >= releases[1] and count.GLH_RELEASE <= releases[2], told(count))
		T.meet(`{id} over`)
	end
	local function act(what: () -> ()): () -> ()
		return if above then what else function() end
	end
	local function stand()
		T.place(if above then STAND else WATCH)
		task.wait(0.4)
	end

	T.ask("clock", { down = 40, up = 14 })
	T.ask("licensed")

	-- 1. By the key.
	T.awaitPhase("DOWN", 70, 16)
	stand()
	T.check("G01", "the belt is on the avatar", look() ~= nil)
	round("G01", "by the key", act(function() press("AnchorAction") end), { 1, 1 })

	-- 2. Four presses with no ring in reach: one small sound for oneself, nothing for the other.
	if above then
		T.place(NOWHERE)
	end
	T.meet("nowhere")
	local from = os.clock()
	if above then
		for _ = 1, 4 do
			press("AnchorAction")
			task.wait(0.15)
		end
	end
	task.wait(1.4)
	local count = heard(from)
	T.check("G02", `a press that finds nothing makes no cable, {who}`, free() and count.GLH_LOCK == 0 and count.GLH_RELEASE == 0 and count.GLH_DENY <= (if above then 2 else 0) and (not above or count.GLH_DENY >= 1), told(count))
	T.meet("nowhere over")

	-- 3. Away from the ring all at once, back to safety, and a death.
	T.awaitPhase("DOWN", 70, 24)
	stand()
	round("G03", "carried far away", act(function() T.ask("place", NOWHERE) end), { 0, 1 })
	stand()
	round("G04", "back to safety", act(function() press("RecoverAction") end), { 0, 1 })
	T.awaitPhase("DOWN", 70, 14)
	stand()
	round("G05", "death", act(function() T.die() end), { 0, 1 })
	T.until_(6, function() return look() ~= nil end)
	T.check("G05", `the new avatar wears the belt, {who}`, look() ~= nil and free())

	-- 4. With a parcel on the back.
	if above then
		T.take("UPPER")
	end
	T.meet("cargo", 90)
	T.awaitPhase("DOWN", 70, 14)
	stand()
	round("G06", "with cargo", act(function() press("AnchorAction") end), { 1, 1 })
	if above then
		local contract = T.contract()
		T.check("G06", "the parcel is still there", contract ~= nil and contract.status == "IN_TRANSIT" and (contract.condition or 100) == 100, contract and `{contract.status}, {contract.condition}`)
	end

	-- 5. Gravity turns while one hangs: the same hold, the same single sound, and the leather that creaks now and then.
	-- BELOW holds the same ring from its other side, or the sky would take them.
	T.awaitPhase("DOWN", 70, 16)
	stand()
	if not above then
		T.place(BESIDE)
		task.wait(0.4)
		press("AnchorAction")
		T.check("G07", "two hang on one ring", T.until_(3, function() return T.player:GetAttribute("LatchedTo") == ID end), T.player:GetAttribute("LatchedTo"))
	end
	T.meet("two on one ring")
	round("G07", "gravity turns twice", function()
		T.awaitPhase("UP", 70)
		task.wait(9)
		local during = heard(os.clock() - 9)
		T.check("G07", `in UP the cable holds and creaks, not all the time, {who}`, hangs() and during.GLH_LOCK == 0 and during.GLH_RELEASE == 0 and during.GLH_TENSION >= 1 and during.GLH_TENSION <= 3, told(during))
		T.awaitPhase("DOWN", 70)
		task.wait(0.5)
		if above then
			press("AnchorAction")
		end
	end, { 1, 1 })
	if not above then
		press("AnchorAction")
	end

	-- 6. Nobody decorates anything: the cable is a picture.
	local solid = 0
	for _, player in Players:GetPlayers() do
		for _, part in (player.Character :: Model):GetDescendants() do
			if part:IsA("BasePart") and part:FindFirstAncestor("ClipTip") and (part.CanCollide or part.CanQuery or part.CanTouch) then
				solid += 1
			end
		end
	end
	T.check("G08", "no piece of the harness can be touched", solid == 0 and #CollectionService:GetTagged("GravityAnchor") > 0, solid)
end

return { ABOVE = play, BELOW = play }

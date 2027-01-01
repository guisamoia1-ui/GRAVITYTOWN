--!strict
-- PulseRules: the Orbital Pulse, a thing that happens on the island by itself and that anybody may help with (GT-RESET-03).
-- On a round deck at the edge gravity begins to beat: down, up, down. Three anchors have to be steadied before it breaks
-- off, one on the floor and two on the ring above, which is the floor while everything falls up. Alone it can be done, with
-- others it asks for more. Pure: the server keeps one state and moves it on with who stands where.
--
--   IDLE -> WARNING (a beam in the sky) -> ACTIVE (gravity beats) -> SUCCESS or FAILURE -> IDLE

export type Phase = "IDLE" | "WARNING" | "ACTIVE" | "SUCCESS" | "FAILURE"
export type Anchor = { at: Vector3, up: boolean } -- where one stands for it, and on which floor
export type State = {
	phase: Phase,
	till: number, -- when this phase ends
	serial: number, -- of the event; the first is 1
	up: boolean,
	flipAt: number, -- 0: nothing turns
	charges: { number }, -- 0 to 1, of every anchor
	parts: { [any]: number }, -- seconds each of them has really held an anchor
	most: number, -- so many were in it at once: what it asks for goes with that and never down again
}

export type Board = { phase: Phase, till: number, serial: number, up: boolean, flipAt: number, count: number, charges: { number } } -- times of the server

local PulseRules = {}

PulseRules.BOARD = "OrbitalPulse" -- the instance in GravityTown that the server writes and everybody reads

PulseRules.VERSION = "OP-0.1"
PulseRules.Seconds = { First = 80, Idle = 240, Warning = 20, Active = 92, Result = 14 }
PulseRules.FLIP = 8 -- seconds of every pull
PulseRules.HOLD = 6 -- seconds one person needs for one anchor, alone
PulseRules.MORE = 0.5 -- and so much more of it for everybody who comes along
PulseRules.MOST = 4
PulseRules.REACH = 6.5 -- studs around an anchor
PulseRules.PART_SECONDS, PulseRules.PART_SHARE = 3, 0.08 -- what counts as having helped

-- The deck (tools/blender/living.py, PulseDais; art/isle.json): its floor, turned with the walk towards the island.
PulseRules.Deck = CFrame.new(214, 312, -852) * CFrame.Angles(0, math.rad(-90), 0)
PulseRules.CENTRE = PulseRules.Deck.Position
PulseRules.RING = 26 -- studs above the floor: the underside of the ring
PulseRules.WIDE, PulseRules.LOW, PulseRules.HIGH = 31, -8, 54 -- the room in which the beat is felt

local function anchor(radius: number, degrees: number, up: boolean): Anchor
	local a = math.rad(degrees)
	return { at = PulseRules.Deck * Vector3.new(math.cos(a) * radius, if up then PulseRules.RING else 0, -math.sin(a) * radius), up = up }
end

PulseRules.Anchors = { anchor(14, 270, false), anchor(18, 30, true), anchor(18, 150, true) }

function PulseRules.isInside(position: Vector3): boolean
	local offset = position - PulseRules.CENTRE
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= PulseRules.WIDE and offset.Y > PulseRules.LOW and offset.Y < PulseRules.HIGH
end

-- Which anchor does somebody hold who stands here?
function PulseRules.anchorAt(position: Vector3, up: boolean): number?
	for index, entry in PulseRules.Anchors do
		local offset = position - entry.at
		local high = if up then -offset.Y else offset.Y
		if entry.up == up and Vector3.new(offset.X, 0, offset.Z).Magnitude <= PulseRules.REACH and high > 0.5 and high < 7.5 then
			return index
		end
	end
	return nil
end

-- What the board in this container says, or nil before it is there.
function PulseRules.read(container: Instance): Board?
	local board = container:FindFirstChild(PulseRules.BOARD)
	local phase = if board then board:GetAttribute("Phase") else nil
	if board == nil or phase == nil then
		return nil
	end
	local function get(name: string, otherwise: any): any
		local value = board:GetAttribute(name)
		return if value == nil then otherwise else value
	end
	local charges = {}
	for index = 1, #PulseRules.Anchors do
		charges[index] = get(`Charge{index}`, 0)
	end
	return { phase = phase :: any, till = get("Till", 0), serial = get("Serial", 0), up = get("Up", false), flipAt = get("FlipAt", 0), count = get("Count", 0), charges = charges }
end

function PulseRules.new(now: number): State
	return { phase = "IDLE", till = now + PulseRules.Seconds.First, serial = 0, up = false, flipAt = 0, charges = { 0, 0, 0 }, parts = {}, most = 1 }
end

-- How much of an anchor one person steadies in a second.
function PulseRules.pace(count: number): number
	return 1 / (PulseRules.HOLD * (1 + PulseRules.MORE * (math.clamp(count, 1, PulseRules.MOST) - 1)))
end

function PulseRules.done(state: State): number
	local n = 0
	for _, charge in state.charges do
		n += if charge >= 1 then 1 else 0
	end
	return n
end

-- Has somebody really helped? By holding an anchor, never by standing on the deck.
function PulseRules.tookPart(state: State, who: any): boolean
	local mine, all = state.parts[who] or 0, 0
	for _, seconds in state.parts do
		all += seconds
	end
	return mine >= PulseRules.PART_SECONDS or (all > 0 and mine > 0.5 and mine / all >= PulseRules.PART_SHARE)
end

-- Moves the event on. `holding`: everybody who is in it, with the anchor they stand at (0: none). Returns what happened.
function PulseRules.advance(state: State, now: number, deltaTime: number, holding: { [any]: number }): string?
	local seconds = PulseRules.Seconds
	if state.phase == "ACTIVE" then
		local count, before = 0, PulseRules.done(state)
		for _ in holding do
			count += 1
		end
		state.most = math.clamp(math.max(state.most, count), 1, PulseRules.MOST)
		for who, index in holding do
			local charge = state.charges[index]
			if charge and charge < 1 then
				state.charges[index] = math.min(1, charge + PulseRules.pace(state.most) * deltaTime)
				state.parts[who] = (state.parts[who] or 0) + deltaTime
			end
		end
		local after = PulseRules.done(state)
		if after == #state.charges then
			state.phase, state.till, state.up, state.flipAt = "SUCCESS", now + seconds.Result, false, 0
			return "SUCCESS"
		elseif now >= state.till then
			state.phase, state.till, state.up, state.flipAt = "FAILURE", now + seconds.Result, false, 0
			return "FAILURE"
		elseif now >= state.flipAt then
			state.up = not state.up
			state.flipAt += PulseRules.FLIP
			return "FLIP"
		end
		return if after > before then "ANCHOR" else nil
	elseif now < state.till then
		return nil
	elseif state.phase == "IDLE" then
		state.phase, state.till, state.serial = "WARNING", now + seconds.Warning, state.serial + 1
		state.charges, state.parts, state.most, state.up, state.flipAt = { 0, 0, 0 }, {}, 1, false, 0
		return "WARNING"
	elseif state.phase == "WARNING" then
		state.phase, state.till, state.up, state.flipAt = "ACTIVE", now + seconds.Active, false, now + PulseRules.FLIP
		return "ACTIVE"
	end
	state.phase, state.till = "IDLE", now + seconds.Idle
	return "IDLE"
end

return PulseRules

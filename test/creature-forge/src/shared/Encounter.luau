--!strict
-- Encounter: what a sleeping creature does when somebody comes near. Pure: time and observers come from outside, so the
-- rules can be tested without a place. Nothing here knows about damage: waking is a discovery, not a fight.
--
--   DORMANT -> OMEN -> (WATCHING, only where the site has a second threshold) -> EMERGE -> READY -> ACTIVE_DEMO
--   READY is neutral for as long as anybody is around. Only a voluntary attack that the server accepted leaves it.

local Encounter = {}

export type Spec = {
	range: number, -- studs at which it notices somebody
	debounce: number, -- seconds that somebody must stay in range and in sight
	release: number, -- nobody within range * release ...
	idle: number, -- ... for this many seconds: back to sleep
	hold: number?, -- time in the Reveal at which it waits for the second threshold
	reveal: number, part: number, -- length of the Reveal; when the first piece comes off
	reset: number, active: number,
	fast: number, -- speed of the Reveal in FAST
}
export type Observer = { key: any, distance: number, sight: boolean, commit: boolean }
export type State = {
	name: string, clip: string, epoch: number, rate: number, cycle: number,
	seen: { [any]: number }, alone: number?, fast: boolean, queue: { { clip: string, seconds: number, loop: boolean } }, until_: number?, walk: boolean,
	discoverer: any,
}

function Encounter.new(now: number): State
	return { name = "DORMANT", clip = "Dormant", epoch = now, rate = 1, cycle = 0, seen = {}, alone = nil, fast = false, queue = {}, until_ = nil, walk = false, discoverer = nil }
end

local function go(state: State, name: string, clip: string, epoch: number, rate: number?)
	state.name, state.clip, state.epoch, state.rate = name, clip, epoch, rate or 1
	state.until_, state.walk = nil, false
end

-- Starts the signature. Returns false when one is already running: ten players are one discovery.
function Encounter.discover(state: State, spec: Spec, now: number, who: any): boolean
	if state.name ~= "DORMANT" then
		return false
	end
	state.cycle += 1
	state.discoverer = who
	table.clear(state.seen)
	table.clear(state.queue)
	go(state, "OMEN", "Reveal", now, if state.fast then spec.fast else 1)
	return true
end

function Encounter.reset(state: State, spec: Spec, now: number): boolean
	if state.name == "DORMANT" or state.name == "RESETTING" then
		return false
	end
	local asleep = state.name == "OMEN" and now - state.epoch < 0.5
	table.clear(state.queue)
	if asleep then
		go(state, "DORMANT", "Dormant", now)
	else
		go(state, "RESETTING", "Reset", now)
	end
	return true
end

-- A demonstration of clips from READY. `walk` moves the root along the loop of the test ground.
function Encounter.demo(state: State, now: number, queue: { { clip: string, seconds: number, loop: boolean } }, walk: boolean?): boolean
	if state.name ~= "READY" and state.name ~= "ACTIVE_DEMO" then
		return false
	end
	local first = table.remove(queue, 1)
	if not first then
		return false
	end
	state.queue = queue
	state.clip, state.epoch, state.rate, state.until_, state.walk = first.clip, now, 1, now + first.seconds, walk == true
	return true
end

-- A voluntary attack. The server has already checked aim and distance (`valid`) and the index of the player (`index`).
function Encounter.attack(state: State, spec: Spec, now: number, valid: boolean, index: string): (boolean, string)
	if state.name ~= "READY" then
		return false, "NOT_READY"
	elseif not valid then
		return false, "NO_TARGET"
	elseif index ~= "PREPARED" then
		return false, index
	end
	state.name = "ACTIVE_DEMO"
	return true, "ACTIVE_DEMO"
end

-- One step of time. Returns true if anything that clients must know has changed.
function Encounter.step(state: State, spec: Spec, now: number, observers: { Observer }): boolean
	local name, clip, epoch = state.name, state.clip, state.epoch
	if state.name == "DORMANT" then
		local present = {}
		for _, o in observers do
			if o.distance <= spec.range and o.sight then
				present[o.key] = true
				local since = state.seen[o.key] or now
				state.seen[o.key] = since
				if now - since >= spec.debounce then
					Encounter.discover(state, spec, now, o.key)
					break
				end
			elseif o.distance <= spec.range * 1.08 and state.seen[o.key] then
				present[o.key] = true -- at the edge: the count goes on, nothing starts
			end
		end
		for key in state.seen do
			if not present[key] then
				state.seen[key] = nil
			end
		end
	elseif state.name == "RESETTING" then
		if now - state.epoch >= spec.reset then
			go(state, "DORMANT", "Dormant", state.epoch + spec.reset)
		end
	else
		local t = (now - state.epoch) * state.rate
		if state.name == "OMEN" then
			if spec.hold and t >= spec.hold then
				go(state, "WATCHING", "Watching", state.epoch + spec.hold / state.rate)
			elseif not spec.hold and t >= spec.part then
				state.name = "EMERGE"
			end
		end
		if state.name == "WATCHING" then
			for _, o in observers do
				if o.commit then
					local rate = if state.fast then spec.fast else 1
					go(state, "EMERGE", "Reveal", now - (spec.hold :: number) / rate, rate)
					break
				end
			end
		elseif state.name == "EMERGE" and t >= spec.reveal then
			go(state, "READY", "ReadyIdle", state.epoch + spec.reveal / state.rate)
		elseif state.until_ and now >= state.until_ then
			local nextClip = table.remove(state.queue, 1)
			if nextClip then
				state.clip, state.epoch, state.until_ = nextClip.clip, state.until_, state.until_ + nextClip.seconds
			else
				state.clip, state.epoch, state.until_, state.walk = "ReadyIdle", state.until_, nil, false
				state.name = "READY"
			end
		end
		-- nobody left: back to sleep. Somebody who watches keeps it awake and neutral for ever.
		local near = false
		for _, o in observers do
			near = near or o.distance <= spec.range * spec.release
		end
		if near then
			state.alone = nil
		else
			state.alone = state.alone or now
			if now - state.alone >= spec.idle and state.name ~= "EMERGE" and state.name ~= "OMEN" then
				state.alone = nil
				Encounter.reset(state, spec, now)
			end
		end
	end
	return state.name ~= name or state.clip ~= clip or state.epoch ~= epoch
end

return Encounter

--!strict
-- CrewRules: the life of one great cargo, as pure functions. No players, no money: a member is a key, and what the server
-- saw (who stands near what) comes in with each call.
--
--   INVITED -> LOOSE <-> CARRIED -> DONE
--        \________\__________\____-> FAILED
--
-- One courier carries, the other steadies it at each post. Whoever is left alone goes on alone: the posts then take longer
-- and it pays a little less, but nobody is ever held by somebody who left.

local FieldConfig = require(script.Parent.FieldConfig)

local CREW = FieldConfig.Crew

export type Member = string
export type Crew = {
	id: string,
	state: "INVITED" | "LOOSE" | "CARRIED" | "DONE" | "FAILED",
	carrier: Member,
	helper: Member?, -- nil while nobody accepted, and for whoever works alone
	startedAt: number, -- Unix seconds, for the profile
	deadline: number,
	posts: { string }, -- the ones that were held, in order
	drops: number,
	held: { by: Member, post: string, till: number }?,
	steadied: { [Member]: number },
	reason: string,
}

local CrewRules = {}

function CrewRules.new(id: string, carrier: Member, alone: boolean, now: number, unix: number): Crew
	return {
		id = id,
		state = if alone then "LOOSE" else "INVITED",
		carrier = carrier,
		helper = nil,
		startedAt = unix,
		deadline = now + (if alone then CREW.Seconds else FieldConfig.INVITE_SECONDS),
		posts = {},
		drops = 0,
		held = nil,
		steadied = {},
		reason = "",
	}
end

function CrewRules.isOpen(crew: Crew): boolean
	return crew.state ~= "DONE" and crew.state ~= "FAILED"
end

function CrewRules.isMember(crew: Crew, member: Member): boolean
	return crew.carrier == member or crew.helper == member
end

local function fail(crew: Crew, reason: string)
	crew.state, crew.reason, crew.held = "FAILED", reason, nil
end

-- The second courier. Exactly one call can return true.
function CrewRules.join(crew: Crew, member: Member, now: number): boolean
	if crew.state ~= "INVITED" or crew.helper ~= nil or member == crew.carrier then
		return false
	end
	crew.helper = member
	crew.state = "LOOSE"
	crew.deadline = now + CREW.Seconds
	return true
end

-- Nobody came: the first one goes on alone, if they want to.
function CrewRules.alone(crew: Crew, member: Member, now: number): boolean
	if crew.state ~= "INVITED" or member ~= crew.carrier then
		return false
	end
	crew.state = "LOOSE"
	crew.deadline = now + CREW.Seconds
	return true
end

function CrewRules.take(crew: Crew, member: Member): boolean
	if crew.state ~= "LOOSE" or member ~= crew.carrier then
		return false
	end
	crew.state = "CARRIED"
	return true
end

-- The names of the posts that may be held next; nil when all of them were.
function CrewRules.nextPosts(crew: Crew): { string }?
	return CREW.Posts[#crew.posts + 1]
end

-- Who has to hold a post: the second courier, or the only one.
function CrewRules.holder(crew: Crew): Member
	return crew.helper or crew.carrier
end

function CrewRules.hold(crew: Crew, member: Member, post: string, now: number): boolean
	local nexts = CrewRules.nextPosts(crew)
	if crew.state ~= "CARRIED" or crew.held or member ~= CrewRules.holder(crew) or nexts == nil or table.find(nexts, post) == nil then
		return false
	end
	crew.held = { by = member, post = post, till = now + (if crew.helper then CREW.HoldSeconds else CREW.SoloSeconds) }
	return true
end

-- Runs all the time. `near` says whether a member is within reach of a post now. Returns what happened, if anything did.
function CrewRules.step(crew: Crew, now: number, near: (Member, string) -> boolean): ("HELD" | "LET_GO" | "FAILED")?
	if not CrewRules.isOpen(crew) then
		return nil
	elseif now >= crew.deadline then
		fail(crew, if crew.state == "INVITED" then "NOBODY" else "LATE")
		return "FAILED"
	end
	local held = crew.held
	if held then
		if crew.state ~= "CARRIED" or not near(crew.carrier, held.post) or not near(held.by, held.post) then
			crew.held = nil
			return "LET_GO"
		elseif now >= held.till then
			crew.held = nil
			table.insert(crew.posts, held.post)
			crew.steadied[held.by] = (crew.steadied[held.by] or 0) + 1
			return "HELD"
		end
	end
	return nil
end

-- The carrier fell, died or went back to safety: the cargo is at the last post again.
function CrewRules.drop(crew: Crew): boolean
	if crew.state ~= "CARRIED" then
		return false
	end
	crew.held = nil
	crew.drops += 1
	if crew.drops > CREW.MaxDrops then
		fail(crew, "DROPPED")
	else
		crew.state = "LOOSE"
	end
	return true
end

-- Somebody goes. Whoever stays carries on alone from the last post.
function CrewRules.leave(crew: Crew, member: Member)
	if not CrewRules.isOpen(crew) or not CrewRules.isMember(crew, member) then
		return
	end
	crew.held = nil
	if crew.helper == nil then
		fail(crew, "LEFT")
	elseif member == crew.carrier then
		crew.carrier, crew.helper = crew.helper :: Member, nil
		crew.state = "LOOSE"
	else
		crew.helper = nil
	end
end

-- Delivered at the end of the way. Exactly one call can return true.
function CrewRules.deliver(crew: Crew, member: Member): boolean
	if crew.state ~= "CARRIED" or member ~= crew.carrier or CrewRules.nextPosts(crew) ~= nil then
		return false
	end
	crew.state = "DONE"
	return true
end

-- What a member earned: the name of the award, or nil for nothing.
function CrewRules.earned(crew: Crew, member: Member): string?
	if crew.state ~= "DONE" then
		return nil
	elseif member == crew.carrier then
		return if crew.helper then "GREAT_CARGO" else "GREAT_CARGO_SOLO"
	elseif member == crew.helper and (crew.steadied[member] or 0) >= CREW.HelperShare then
		return "GREAT_CARGO"
	end
	return nil
end

return CrewRules

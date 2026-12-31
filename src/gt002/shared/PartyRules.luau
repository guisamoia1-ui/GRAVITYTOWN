--!strict
-- PartyRules: the life of a Gravity Party (GT-DPLAY11) as pure functions over one book: who is with whom, who leads, who
-- was asked. No players and no money: a member is a key, and the time comes in with each call. A party gives nothing by
-- itself, not a point and not a strike more; it only says who may go into the same encounter together.
--
-- One party per member, two to MOST of them. Nobody is ever put into one without having said yes, nobody is asked by two
-- at once, and whoever is left alone is in no party any more.

export type Key = string
export type Party = { id: string, leader: Key, members: { Key } } -- in the order in which they came
export type Invite = { from: Key, to: Key, till: number }
export type Book = {
	parties: { [string]: Party },
	of: { [Key]: Party },
	asked: { [Key]: Invite }, -- by the one who was asked
	sent: { [Key]: { number } }, -- when somebody asked, lately
	quiet: { [string]: number }, -- "from>to": until when the same question is not asked again
	made: number,
}

local PartyRules = {}

PartyRules.VERSION = "GP-0.1"
PartyRules.MOST = 4
PartyRules.INVITE_SECONDS = 25
PartyRules.QUIET_SECONDS = 40 -- after a no
PartyRules.WINDOW, PartyRules.IN_WINDOW = 30, 5 -- questions somebody may send in so many seconds

function PartyRules.newBook(): Book
	return { parties = {}, of = {}, asked = {}, sent = {}, quiet = {}, made = 0 }
end

function PartyRules.partyOf(book: Book, key: Key): Party?
	return book.of[key]
end

function PartyRules.isLeader(book: Book, key: Key): boolean
	local party = book.of[key]
	return party ~= nil and party.leader == key
end

-- The open questions of one asker.
function PartyRules.invitesOf(book: Book, from: Key): { Invite }
	local list = {}
	for _, invite in book.asked do
		if invite.from == from then
			table.insert(list, invite)
		end
	end
	return list
end

-- Asks somebody. Returns why not, or nil.
function PartyRules.invite(book: Book, from: Key, to: Key, now: number): string?
	local mine = book.of[from]
	if from == to then
		return "UNKNOWN"
	elseif book.of[to] then
		return "IN_PARTY"
	elseif mine and mine.leader ~= from then
		return "NOT_LEADER"
	elseif book.asked[to] then
		return "ASKED_NOW"
	elseif (if mine then #mine.members else 1) + #PartyRules.invitesOf(book, from) >= PartyRules.MOST then
		return "PARTY_FULL"
	elseif (book.quiet[`{from}>{to}`] or -math.huge) > now then
		return "ASKED"
	end
	local lately = {}
	for _, at in book.sent[from] or {} do
		if now - at < PartyRules.WINDOW then
			table.insert(lately, at)
		end
	end
	book.sent[from] = lately
	if #lately >= PartyRules.IN_WINDOW then
		return "ASKED"
	end
	table.insert(lately, now)
	book.asked[to] = { from = from, to = to, till = now + PartyRules.INVITE_SECONDS }
	return nil
end

-- Says yes. The party is made with the first one who does. Returns the party, or why not.
function PartyRules.accept(book: Book, to: Key, now: number): (Party?, string?)
	local invite = book.asked[to]
	if invite == nil or now >= invite.till then
		return nil, "GONE"
	end
	book.asked[to] = nil
	if book.of[to] then
		return nil, "IN_PARTY"
	end
	local party = book.of[invite.from]
	if party == nil then
		book.made += 1
		party = { id = tostring(book.made), leader = invite.from, members = { invite.from } };
		book.parties[(party :: Party).id] = party :: Party
		book.of[invite.from] = party :: Party
	elseif party.leader ~= invite.from then
		return nil, "GONE" -- the one who asked has joined somebody else since
	elseif #party.members >= PartyRules.MOST then
		return nil, "PARTY_FULL"
	end
	table.insert((party :: Party).members, to)
	book.of[to] = party :: Party
	return party, nil
end

-- Says no. Returns who had asked.
function PartyRules.decline(book: Book, to: Key, now: number): Key?
	local invite = book.asked[to]
	if invite == nil then
		return nil
	end
	book.asked[to] = nil
	book.quiet[`{invite.from}>{to}`] = now + PartyRules.QUIET_SECONDS
	return invite.from
end

-- Takes a question back.
function PartyRules.cancel(book: Book, from: Key, to: Key): boolean
	local invite = book.asked[to]
	if invite and invite.from == from then
		book.asked[to] = nil
		return true
	end
	return false
end

-- Somebody goes, or is gone. Returns the party they were in, and whether it ended with them.
function PartyRules.leave(book: Book, key: Key): (Party?, boolean)
	for _, invite in PartyRules.invitesOf(book, key) do
		book.asked[invite.to] = nil
	end
	local party = book.of[key]
	if party == nil then
		return nil, false
	end
	book.of[key] = nil
	table.remove(party.members, table.find(party.members, key) :: number)
	if #party.members < 2 then
		for _, last in party.members do
			book.of[last] = nil
		end
		book.parties[party.id] = nil
		return party, true
	end
	if party.leader == key then
		party.leader = party.members[1] -- whoever has been there longest
	end
	return party, false
end

-- The leader hands it over.
function PartyRules.lead(book: Book, from: Key, to: Key): string?
	local party = book.of[from]
	if party == nil or party.leader ~= from or from == to then
		return "NOT_LEADER"
	elseif book.of[to] ~= party then
		return "UNKNOWN"
	end
	party.leader = to
	return nil
end

-- Questions that nobody answered. They are closed and returned.
function PartyRules.expire(book: Book, now: number): { Invite }
	local gone = {}
	for to, invite in table.clone(book.asked) do
		if now >= invite.till then
			book.asked[to] = nil
			table.insert(gone, invite)
		end
	end
	return gone
end

-- Everything about somebody who has left the game.
function PartyRules.forget(book: Book, key: Key): (Party?, boolean)
	local party, ended = PartyRules.leave(book, key)
	book.asked[key], book.sent[key] = nil, nil
	for pair in table.clone(book.quiet) do
		local from, to = string.match(pair, "^(.-)>(.+)$")
		if from == key or to == key then
			book.quiet[pair] = nil
		end
	end
	return party, ended
end

return PartyRules

--!strict
-- ArtPost: the client's side of the server's ArtShelf. Asks for the models of a ward, waits for all of their pieces and
-- keeps the text of the latest ones, up to a limit, so that walking back and forth between two wards downloads nothing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Art") :: RemoteEvent

type Parcel = { text: { [string]: string }, bytes: number, usedAt: number }

local ArtPost = {}

ArtPost.CACHE_BYTES = 24e6
local ASK_AGAIN_SECONDS = 1.5
local PATIENCE_SECONDS = 60

local parcels: { [string]: Parcel } = {}
local held = 0
local waiting: { [string]: boolean } = {}
local received, asked = 0, 0 -- for the measurements

-- Which parcels to forget so that `incoming` more bytes fit, the longest unused first. Pure.
function ArtPost.toForget(sizes: { [string]: { bytes: number, usedAt: number } }, total: number, incoming: number, limit: number): { string }
	local names = {}
	for name in sizes do
		table.insert(names, name)
	end
	table.sort(names, function(a, b)
		return sizes[a].usedAt < sizes[b].usedAt
	end)
	local list = {}
	for _, name in names do
		if total + incoming <= limit then
			break
		end
		total -= sizes[name].bytes
		table.insert(list, name)
	end
	return list
end

local function boxOf(): Instance?
	local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	return gui and gui:FindFirstChild("ArtShelf")
end

-- The server puts up the folder of a model as soon as it has accepted the request. Until then it is asked again: this
-- avatar may not have been near enough yet, in the server's eyes.
local function isHeard(name: string): boolean
	local box = boxOf()
	return box ~= nil and box:FindFirstChild(name) ~= nil
end

-- All pieces of a model that has arrived whole, or nil.
local function open(name: string): Parcel?
	local box = boxOf()
	local folder = box and box:FindFirstChild(name)
	local expected = folder and folder:GetAttribute("Pieces")
	if folder == nil or type(expected) ~= "number" or #folder:GetChildren() < expected then
		return nil
	end
	local parcel = { text = {}, bytes = 0, usedAt = os.clock() }
	for _, piece in folder:GetChildren() do
		local text = (piece :: StringValue).Value
		parcel.text[piece.Name] = text
		parcel.bytes += #text
	end
	return parcel
end

-- The pieces of a model by name. Yields until they are here; nil when they do not come.
function ArtPost.fetch(name: string): { [string]: string }?
	while waiting[name] do
		task.wait()
	end
	local known = parcels[name]
	if known then
		known.usedAt = os.clock()
		return known.text
	end
	waiting[name] = true
	local startedAt, askedAt = os.clock(), -math.huge
	local parcel: Parcel? = nil
	while parcel == nil and os.clock() - startedAt < PATIENCE_SECONDS do
		if os.clock() - askedAt > ASK_AGAIN_SECONDS and not isHeard(name) then
			askedAt = os.clock()
			asked += 1
			request:FireServer("WANT", name)
		end
		task.wait()
		parcel = open(name)
	end
	if parcel then
		request:FireServer("GOT", name)
		for _, old in ArtPost.toForget(parcels, held, parcel.bytes, ArtPost.CACHE_BYTES) do
			held -= parcels[old].bytes
			parcels[old] = nil
		end
		parcels[name] = parcel
		held += parcel.bytes
		received += parcel.bytes
	end
	waiting[name] = nil
	return if parcel then parcel.text else nil
end

-- For the measurements: bytes received since the start, bytes kept now, and requests sent.
function ArtPost.count(): (number, number, number)
	return received, held, asked
end

return ArtPost

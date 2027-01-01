--!strict
-- ArtShelf: gives a client the models of a ward when it asks for them, so that nobody downloads the whole city to stand in
-- one street. Only drawings are on the shelf: floors, walls, rings, counters, signs and people are parts of the place and
-- are always there, whatever this module does.
--
-- What a client may do is name a model. Everything else is decided here (GT-U07):
--   * only the drawings of wards near the avatar are given, by the position the server knows, the nearest ward first, and
--     only of its own side of the city and of the neutral ground: nobody downloads both. What an opposite city looks like
--     from there is its silhouettes, and those are given to whoever is near enough to the neutral ground to look;
--   * each player has a budget of bytes that fills up again with time. It belongs to the account, so leaving and coming back
--     does not fill it;
--   * the pieces go out one after the other at a steady pace, for each player and for the whole server;
--   * no more than WINDOW_BYTES are on their way to a player at once. On a slow or lossy network everything else that the
--     game says waits behind what is on its way, so the next piece leaves when the client says that the ones before it have
--     arrived (GT-U07-N1). The connection sets its own pace this way, whatever it is;
--   * whoever never says that a model arrived gets no more than UNREAD_BYTES of copies, which are thrown away after a while.
-- What a client gets are clones in a container that only this player receives.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local HomeWard = require(GravityTown:WaitForChild("HomeWard"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local Arrival = require(script.Parent.Arrival)

type Model = { pieces: { { value: StringValue, bytes: number } }, bytes: number, wards: { string } }
type Allowance = { bytes: number, at: number }
type Customer = {
	player: Player,
	box: ScreenGui,
	given: { [string]: Folder }, -- waiting to go out, on the way, or there and not yet acknowledged
	queue: { string }, -- of those, what waits
	unread: number, -- bytes of those that went out
	out: number, -- bytes sent to this player, all in all
	arrived: number, -- how far into those its client says to have come
	sending: boolean,
	clearAt: number,
	asks: Allowance, -- requests, not bytes
}

local ArtShelf = {}

ArtShelf.BOX = "ArtShelf" -- the container in PlayerGui
ArtShelf.NEAR_STUDS = 560 -- the client asks from 420 studs of its camera; the server sees the avatar a moment later
ArtShelf.BUDGET_BYTES = 76e6 -- the whole shelf of the larger side once, so that nobody who crosses the city in seconds waits for the budget
ArtShelf.BYTES_PER_SECOND = 1e6
ArtShelf.UNREAD_BYTES = 8e6 -- copies that one client may leave unacknowledged
ArtShelf.WINDOW_BYTES = 300e3 -- on their way to one player at once
ArtShelf.KEEP_SECONDS = 90 -- a client that never says GOT does not hold the copies for ever
ArtShelf.PACE_BYTES = 3e6 -- a second to one player. All at once, the game's own messages would have to wait behind the drawings
ArtShelf.HOME_PACE_BYTES = 5e6 -- the ward where this courier arrives: everybody waits for it, and nothing else is going on yet
ArtShelf.SERVER_PACE_BYTES = 15e6 -- a second to all players together: five who join at once still get the full pace
ArtShelf.ASKS = NumberRange.new(40, 300) -- requests a second, and at once: a client names all models of the wards around it
ArtShelf.FINISH_STUDS = 40 -- a ward nearer than this goes before what only finishes the town: relief, and the rock under it
local BREATH_SECONDS = 0.05
local LONGEST_NAME = 60
local HEART = "^Heart" -- the middle of the view from the first square: it does not wait like the rest of the horizon

local models: { [string]: Model } = {}
local finish: { [string]: boolean } = {} -- the models nobody waits for
local customers: { [Player]: Customer } = {}
local allowances: { [number]: Allowance } = {} -- by user id
local serverClearAt = 0
local sent = 0 -- for the measurements

-- What is left to spend after `seconds` without spending. Pure.
function ArtShelf.refill(budget: number, seconds: number): number
	return math.min(ArtShelf.BUDGET_BYTES, budget + math.max(0, seconds) * ArtShelf.BYTES_PER_SECOND)
end

-- The model that a piece "m.<model>.<group>.<number>" belongs to, or nil. Pure.
function ArtShelf.modelOf(pieceName: string): string?
	return string.match(pieceName, "^m%.([%w_]+)%.[%w_]+%.%d+$")
end

function ArtShelf.has(name: any): boolean
	return type(name) == "string" and #name <= LONGEST_NAME and models[name] ~= nil
end

-- When the wire is clear again after `bytes` more, if it is clear at `clearAt`. Pure.
function ArtShelf.clearAfter(clearAt: number, now: number, bytes: number, pace: number?): number
	return math.max(clearAt, now) + bytes / (pace or ArtShelf.PACE_BYTES)
end

-- Whether `bytes` more may leave now. A piece larger than the window goes alone. Pure.
function ArtShelf.mayGo(out: number, arrived: number, bytes: number): boolean
	return arrived >= out or out - arrived + bytes <= ArtShelf.WINDOW_BYTES
end

-- How far a client has come, by what it says now: never back, and never further than what was sent. Pure.
function ArtShelf.hear(out: number, arrived: number, said: any): number
	return if type(said) == "number" and said == said then math.clamp(said, arrived, out) else arrived
end

-- The wards that are drawn with this model.
function ArtShelf.wardsOf(name: string): { string }
	return if models[name] then table.clone(models[name].wards) else {}
end

-- How far this point is from the nearest ward that is drawn with the model; with `region`, for a courier of that side.
function ArtShelf.distance(name: string, point: Vector3, region: string?): number
	local best = math.huge
	for _, ward in models[name].wards do
		if region == nil or Regions.mayVisit(region, CityMap.regionOf(ward)) then
			best = math.min(best, Atlas.distanceTo(ward, point))
		end
	end
	return best
end

-- Bytes sent since the server started, and bytes of copies that lie with this player unacknowledged.
function ArtShelf.count(player: Player?): (number, number)
	local customer = player and customers[player]
	return sent, if customer then customer.unread else 0
end

local function positionOf(player: Player): Vector3?
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else Arrival.startOf(player) -- the avatar is on its way
end

-- Takes so many bytes from the budget of this account. false, and nothing taken, when there are not enough left.
function ArtShelf.spend(userId: number, bytes: number): boolean
	local now = os.clock()
	local allowance = allowances[userId]
	if allowance == nil then
		allowance = { bytes = ArtShelf.BUDGET_BYTES, at = now }
		allowances[userId] = allowance
	end
	allowance.bytes, allowance.at = ArtShelf.refill(allowance.bytes, now - allowance.at), now
	if allowance.bytes < bytes then
		return false
	end
	allowance.bytes -= bytes
	return true
end

-- Whoever left long ago has a full budget again: nothing to remember.
function ArtShelf.forgetFull(now: number)
	for userId, allowance in allowances do
		if ArtShelf.refill(allowance.bytes, now - allowance.at) >= ArtShelf.BUDGET_BYTES then
			allowances[userId] = nil
		end
	end
end

local function takeBack(customer: Customer, name: string)
	local folder = customer.given[name]
	if folder then
		customer.given[name] = nil
		local waiting = table.find(customer.queue, name)
		if waiting then
			table.remove(customer.queue, waiting)
		else
			customer.unread -= models[name].bytes
		end
		folder:Destroy()
	end
end

-- One model, piece by piece, no faster than this player's and the whole server's pace.
local function send(customer: Customer, name: string)
	local model, folder = models[name], customer.given[name]
	customer.unread += model.bytes
	local region = Arrival.regionOf(customer.player)
	local ofHome = region ~= nil and table.find(model.wards, Regions.of(region).home) ~= nil
	for _, piece in model.pieces do
		local bytes = piece.bytes
		while folder.Parent and not ArtShelf.mayGo(customer.out, customer.arrived, bytes) do
			task.wait()
		end
		if folder.Parent == nil then
			break -- its player has left
		end
		customer.out += bytes
		sent += bytes
		local copy = piece.value:Clone()
		copy:SetAttribute("Upto", customer.out) -- the client says this number when the piece is there
		copy.Parent = folder
		local now = os.clock()
		customer.clearAt = ArtShelf.clearAfter(customer.clearAt, now, bytes, if ofHome then ArtShelf.HOME_PACE_BYTES else nil)
		serverClearAt = ArtShelf.clearAfter(serverClearAt, now, bytes, ArtShelf.SERVER_PACE_BYTES)
		local rest = math.max(customer.clearAt, serverClearAt) - now
		if rest > BREATH_SECONDS then -- small pieces go together
			task.wait(rest)
		end
	end
	task.delay(ArtShelf.KEEP_SECONDS, function()
		if customer.given[name] == folder then
			takeBack(customer, name)
		end
	end)
end

-- Whether the client asks for this model only once its town stands (Relief, UptownArt).
function ArtShelf.isFinish(name: string): boolean
	return finish[name] == true
end

-- Of what waits, the place in the queue of the ward that is nearest now: whoever moved on does not wait for the street they
-- left, and whoever walks into a ward does not wait for the finish of the one before.
local function nextOf(customer: Customer): number
	local at, region = positionOf(customer.player), Arrival.regionOf(customer.player)
	local best, bestDistance = 1, math.huge
	for index, name in if at then customer.queue else {} do
		local distance = if finish[name] then ArtShelf.FINISH_STUDS else ArtShelf.distance(name, at :: Vector3, region)
		if distance < bestDistance then
			best, bestDistance = index, distance
		end
	end
	return best
end

local function put(customer: Customer, name: string)
	local model, at = models[name], positionOf(customer.player)
	local region = Arrival.regionOf(customer.player)
	if customer.given[name] or at == nil or region == nil or ArtShelf.distance(name, at, region) > ArtShelf.NEAR_STUDS then
		return -- it is on its way, or it has no business there; a client that comes near asks again
	end
	if not ArtShelf.spend(customer.player.UserId, model.bytes) then
		return
	end
	local folder = Instance.new("Folder") -- it also tells the client that its request was heard
	folder.Name = name
	folder:SetAttribute("Pieces", #model.pieces)
	folder.Parent = customer.box
	customer.given[name] = folder
	table.insert(customer.queue, name)
	if customer.sending then
		return
	end
	customer.sending = true
	while customer.queue[1] and customer.box.Parent do
		local index = nextOf(customer)
		if customer.unread > 0 and customer.unread + models[customer.queue[index]].bytes > ArtShelf.UNREAD_BYTES then
			task.wait(BREATH_SECONDS)
		else
			send(customer, table.remove(customer.queue, index) :: string)
		end
	end
	customer.sending = false
end

local function mayAsk(customer: Customer): boolean
	local asks, now = customer.asks, os.clock()
	asks.bytes, asks.at = math.min(ArtShelf.ASKS.Max, asks.bytes + (now - asks.at) * ArtShelf.ASKS.Min), now
	if asks.bytes < 1 then
		return false
	end
	asks.bytes -= 1
	return true
end

local function open(player: Player)
	local gui = player:WaitForChild("PlayerGui", 30)
	if gui == nil or customers[player] or player.Parent == nil then
		return
	end
	ArtShelf.forgetFull(os.clock())
	local box = Instance.new("ScreenGui")
	box.Name = ArtShelf.BOX
	box.Enabled = false
	box.ResetOnSpawn = false
	box.Parent = gui
	customers[player] = {
		player = player, box = box, given = {}, queue = {}, unread = 0, out = 0, arrived = 0, sending = false, clearAt = 0,
		asks = { bytes = ArtShelf.ASKS.Max, at = os.clock() },
	}
end

-- Which wards are drawn with which model: the same lists that the client draws from.
local function readWards()
	local data = ReplicatedStorage:WaitForChild("GT002ArtData")
	local index = HttpService:JSONDecode((data:WaitForChild("Index") :: StringValue).Value)
	local function add(name: any, ward: string)
		local model = models[name]
		if model and not table.find(model.wards, ward) then
			table.insert(model.wards, ward)
		end
	end
	table.clear(finish)
	for _, name in index.home do
		add(name, HomeWard.id)
		local horizon = true
		for _, group in index.assets[name].groups do
			horizon = horizon and group.far == true
		end
		finish[name] = if horizon and not string.find(name, HEART) then true else nil
	end
	for family in index.reliefs or {} do -- how the surfaces stand out, the same everywhere (Relief)
		add(`Relief{family}`, HomeWard.id)
		finish[`Relief{family}`] = true
		for ward in index.wards do
			add(`Relief{family}`, ward)
		end
	end
	for _, name in index.people or {} do -- the people who walk through Uptown and the neutral ground (Citizens)
		add(name, HomeWard.id)
		for ward in index.wards do
			if CityMap.regionOf(ward) ~= "DOWNTOWN" then
				add(name, ward)
			end
		end
	end
	for ward in index.wards do
		local region = CityMap.regionOf(ward)
		for other in index.wards do -- silhouettes are seen from everywhere on their side; from and on the neutral ground, by both
			local from = CityMap.regionOf(other)
			if from == region or from == Regions.NEUTRAL or region == Regions.NEUTRAL then
				add(`Far{ward}`, other)
			end
		end
		if region ~= "UPTOWN" then
			for _, name in index.below or {} do
				add(name, ward)
			end
		end
		if region ~= "DOWNTOWN" then
			add(`Far{ward}`, HomeWard.id)
		end
		add(`Shell{ward}`, ward)
		for _, name in HttpService:JSONDecode((data:WaitForChild(`Ward.{ward}`) :: StringValue).Value).modules do
			add(name, ward)
		end
	end
	for _, origin in CollectionService:GetTagged("UptownArtOrigin") do
		local ward = origin:GetAttribute("Ward")
		if type(ward) == "string" then
			add(origin:GetAttribute("Asset"), ward)
		end
	end
end

-- Reads what is on the shelf and which ward it belongs to.
function ArtShelf.load()
	table.clear(models)
	for _, piece in ServerStorage:WaitForChild("GT002ArtShelf"):GetChildren() do
		local name = ArtShelf.modelOf(piece.Name)
		if name and piece:IsA("StringValue") then
			local model = models[name] or { pieces = {}, bytes = 0, wards = {} }
			local bytes = #piece.Value
			table.insert(model.pieces, { value = piece, bytes = bytes })
			model.bytes += bytes
			models[name] = model
		end
	end
	readWards()
end

function ArtShelf.start()
	ArtShelf.load()
	local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Art") :: RemoteEvent
	request.OnServerEvent:Connect(function(player: Player, action: any, name: any)
		local customer = customers[player]
		if customer and action == "HERE" then
			customer.arrived = ArtShelf.hear(customer.out, customer.arrived, name)
			return
		end
		if customer == nil or not ArtShelf.has(name) or not mayAsk(customer) then
			return
		elseif action == "WANT" then
			put(customer, name)
		elseif action == "GOT" then
			takeBack(customer, name)
		end
	end)
	Players.PlayerAdded:Connect(open)
	Players.PlayerRemoving:Connect(function(player)
		customers[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(open, player)
	end
end

return ArtShelf

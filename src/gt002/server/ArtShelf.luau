--!strict
-- ArtShelf: gives a client the models of a ward when it asks for them, so that nobody downloads the whole city to stand in
-- one street. Only drawings are on the shelf: floors, walls, rings, counters, signs and people are parts of the place and
-- are always there, whatever this module does.
--
-- A client may name nothing but a model of the shelf, gets each one once until it says that it has it, and spends a budget
-- of bytes that fills up again with time. The pieces go out one after the other at a steady pace, so that the game's own
-- messages never wait behind them. What it gets are clones in a container that only this player receives.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

type Model = { pieces: { StringValue }, bytes: number }
type Customer = {
	box: ScreenGui,
	given: { [string]: Folder },
	queue: { string }, -- what it asked for and still waits for, in that order
	sending: boolean,
	clearAt: number,
	budget: number,
	at: number,
}

local ArtShelf = {}

ArtShelf.BOX = "ArtShelf" -- the container in PlayerGui
ArtShelf.BUDGET_BYTES = 40e6 -- the whole shelf once, so that nobody who crosses the city in seconds waits for the budget
ArtShelf.BYTES_PER_SECOND = 1e6
ArtShelf.KEEP_SECONDS = 90 -- a client that never says GOT does not hold the copies for ever
ArtShelf.PACE_BYTES = 1.5e6 -- a second to one player. All at once, the game's own messages would have to wait behind the drawings
local BREATH_SECONDS = 0.05
local LONGEST_NAME = 60

local models: { [string]: Model } = {}
local customers: { [Player]: Customer } = {}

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
function ArtShelf.clearAfter(clearAt: number, now: number, bytes: number): number
	return math.max(clearAt, now) + bytes / ArtShelf.PACE_BYTES
end

local function send(customer: Customer, name: string)
	local model = models[name]
	local folder = Instance.new("Folder")
	folder.Name = name
	folder:SetAttribute("Pieces", #model.pieces)
	folder.Parent = customer.box
	customer.given[name] = folder
	for _, piece in model.pieces do
		if folder.Parent == nil then
			break -- its player has left
		end
		piece:Clone().Parent = folder
		local now = os.clock()
		customer.clearAt = ArtShelf.clearAfter(customer.clearAt, now, #piece.Value)
		if customer.clearAt - now > BREATH_SECONDS then -- small pieces go together
			task.wait(customer.clearAt - now)
		end
	end
	task.delay(ArtShelf.KEEP_SECONDS, function()
		if customer.given[name] == folder then
			customer.given[name] = nil
			folder:Destroy()
		end
	end)
end

local function put(customer: Customer, name: string)
	local model = models[name]
	local now = os.clock()
	customer.budget, customer.at = ArtShelf.refill(customer.budget, now - customer.at), now
	if customer.given[name] or table.find(customer.queue, name) or customer.budget < model.bytes then
		return -- it asks again
	end
	customer.budget -= model.bytes
	table.insert(customer.queue, name)
	if customer.sending then
		return
	end
	customer.sending = true
	while customer.queue[1] and customer.box.Parent do
		send(customer, table.remove(customer.queue, 1) :: string)
	end
	customer.sending = false
end

local function open(player: Player)
	local gui = player:WaitForChild("PlayerGui", 30)
	if gui == nil or customers[player] or player.Parent == nil then
		return
	end
	local box = Instance.new("ScreenGui")
	box.Name = ArtShelf.BOX
	box.Enabled = false
	box.ResetOnSpawn = false
	box.Parent = gui
	customers[player] = { box = box, given = {}, queue = {}, sending = false, clearAt = 0, budget = ArtShelf.BUDGET_BYTES, at = os.clock() }
end

function ArtShelf.start()
	for _, piece in ServerStorage:WaitForChild("GT002ArtShelf"):GetChildren() do
		local name = ArtShelf.modelOf(piece.Name)
		if name and piece:IsA("StringValue") then
			local model = models[name] or { pieces = {}, bytes = 0 }
			table.insert(model.pieces, piece)
			model.bytes += #piece.Value
			models[name] = model
		end
	end
	local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Art") :: RemoteEvent
	request.OnServerEvent:Connect(function(player: Player, action: any, name: any)
		local customer = customers[player]
		if customer == nil or not ArtShelf.has(name) then
			return
		elseif action == "WANT" then
			put(customer, name)
		elseif action == "GOT" and customer.given[name] then
			customer.given[name]:Destroy()
			customer.given[name] = nil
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

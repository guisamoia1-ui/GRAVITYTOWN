--!strict
-- ArtShelf: gives a client the models of a ward when it asks for them, so that nobody downloads the whole city to stand in
-- one street. Only drawings are on the shelf: floors, walls, rings, counters, signs and people are parts of the place and
-- are always there, whatever this module does.
--
-- A client may name nothing but a model of the shelf, gets each one once until it says that it has it, and spends a budget
-- of bytes that fills up again with time. What it gets are clones in a container that only this player receives.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

type Model = { pieces: { StringValue }, bytes: number }
type Customer = { box: ScreenGui, given: { [string]: Folder }, budget: number, at: number }

local ArtShelf = {}

ArtShelf.BOX = "ArtShelf" -- the container in PlayerGui
ArtShelf.BUDGET_BYTES = 24e6 -- the richest neighbourhood, four wards, at once
ArtShelf.BYTES_PER_SECOND = 1e6
ArtShelf.KEEP_SECONDS = 90 -- a client that never says GOT does not hold the copies for ever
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

local function put(customer: Customer, name: string)
	local model = models[name]
	local now = os.clock()
	customer.budget, customer.at = ArtShelf.refill(customer.budget, now - customer.at), now
	if customer.given[name] or customer.budget < model.bytes then
		return -- it asks again
	end
	customer.budget -= model.bytes
	local folder = Instance.new("Folder")
	folder.Name = name
	folder:SetAttribute("Pieces", #model.pieces)
	for _, piece in model.pieces do
		piece:Clone().Parent = folder
	end
	folder.Parent = customer.box
	customer.given[name] = folder
	task.delay(ArtShelf.KEEP_SECONDS, function()
		if customer.given[name] == folder then
			customer.given[name] = nil
			folder:Destroy()
		end
	end)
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
	customers[player] = { box = box, given = {}, budget = ArtShelf.BUDGET_BYTES, at = os.clock() }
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

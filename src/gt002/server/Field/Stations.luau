--!strict
-- Stations: the stage of a Gravity Convergence: the six stations around the salvage yard and the hands at them, the weight
-- that swings over the net, its alarm, and the flag of whoever won. What counts is in ConvergenceRules and OperationRules;
-- who is in a round and what it pays is in Operation, which asks this module.
--
-- Everything here is shown by small parts that every client draws (Props, FieldArt); none of it is solid, and all of it is
-- gone when the round is.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ConvergenceRules = require(GravityTown.ConvergenceRules)
local FieldConfig = require(GravityTown.FieldConfig)
local OperationRules = require(GravityTown.OperationRules)
local Spots = require(GravityTown.Spots)
local CourierService = require(script.Parent.Parent.CourierService)
local Props = require(script.Parent.Props)

local CV = FieldConfig.Convergence
local REACH = FieldConfig.HAND_STUDS + FieldConfig.SLACK_STUDS
local GOLD = Color3.fromRGB(230, 170, 80)

type Hold = { station: string, done: number, at: number } -- `done`: the share of the work, and when it was reckoned

local Stations = {}

local holds: { [Player]: Hold } = {}
local marks: { [string]: Part } = {}
local weight: Part? = nil
local alarms: { Part } = {}
local flag: Part?, flagTill = nil, 0

local function keyOf(player: Player): string
	return tostring(player.UserId)
end

local function handsAt(round: OperationRules.Round, station: string, side: string): { Player }
	local list = {}
	for player, hold in holds do
		if hold.station == station and round.members[keyOf(player)] == side then
			table.insert(list, player)
		end
	end
	return list
end

local function showHands(station: string)
	local busy = false
	for _, hold in holds do
		busy = busy or hold.station == station
	end
	if marks[station] then
		marks[station]:SetAttribute("Busy", busy)
	end
end

-- The weight breaks loose when a round gathers: it is seen from the Lift Exchange, and the alarm turns beside the door.
function Stations.warn()
	local pivot = Spots.get(CV.Pivot)
	if weight == nil and pivot then
		weight = Props.new("RupturedWeight", CFrame.new(pivot), Vector3.new(12, 12, 12), GOLD, { Motion = "SWAY", Swing = 7, Calm = 0, Rise = 7, Rule = "WEIGHT" })
	end
	for _, id in CV.Alarms do
		local at = Spots.get(id)
		if at and #alarms < #CV.Alarms then
			table.insert(alarms, Props.new("AlarmLamp", CFrame.new(at), Vector3.new(1, 1, 1), Color3.fromRGB(255, 70, 40), { Rule = "ALARM" }))
		end
	end
end

function Stations.open()
	Stations.warn()
	for id, station in CV.Stations do
		local at = Spots.get(id)
		if at and marks[id] == nil then
			marks[id] = Props.new("StationRing", CFrame.new(at + Vector3.new(0, station.mark, 0)), Vector3.new(3, 3, 0.6), GOLD, { Rule = "STATION", Station = id, Beacon = true, Busy = false })
		end
	end
end

-- The work is over: hands off, the rings and the alarm go out. The weight hangs still, or not, until Stations.close.
function Stations.finish(calm: boolean)
	table.clear(holds)
	for id, mark in marks do
		mark:Destroy()
		marks[id] = nil
	end
	for _, alarm in alarms do
		alarm:Destroy()
	end
	table.clear(alarms)
	if weight and calm then
		weight:SetAttribute("Calm", 1)
	end
end

function Stations.close()
	Stations.finish(false)
	if weight then
		weight:Destroy()
		weight = nil
	end
end

function Stations.raise(side: string, now: number)
	local pole = Spots.get(CV.Flag)
	if flag then
		flag:Destroy()
		flag = nil
	end
	if pole then
		flag, flagTill = Props.new(if side == "UPTOWN" then "FlagUptown" else "FlagDowntown", CFrame.new(pole) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(7, 1, 1), GOLD), now + CV.FlagSeconds
	end
end

function Stations.keepFlag(now: number)
	if flag and now >= flagTill then
		flag:Destroy()
		flag = nil
	end
end

local function isThere(player: Player, station: string): boolean
	local avatar = CourierService.avatarOf(player)
	return avatar ~= nil and avatar.root:GetAttribute("GT_State") ~= "RECOVERING" and Spots.isAt(avatar.root.Position, Spots.get(station), REACH)
end

-- A courier puts their hands on a station. Returns why not, or nil.
function Stations.take(round: OperationRules.Round, player: Player, station: string, turn: number, now: number): string?
	local side = round.members[keyOf(player)]
	if round.phase ~= "ACTIVE" or round.work == nil or side == nil or CV.Stations[station] == nil then
		return "GONE"
	elseif not isThere(player, station) then
		return "WRONG_PLACE"
	elseif holds[player] and holds[player].station == station then
		return nil
	elseif not ConvergenceRules.isOpen(round.work, keyOf(player), side, station, turn, now) then
		return "STATION_DONE"
	end
	local before = holds[player]
	holds[player] = { station = station, done = 0, at = now }
	if before then
		showHands(before.station)
	end
	showHands(station)
	return nil
end

function Stations.isWorking(player: Player): boolean
	return holds[player] ~= nil
end

-- Hands off: they left, fell, or the machine shook them off. Returns whether they had any there.
function Stations.release(player: Player): boolean
	local hold = holds[player]
	holds[player] = nil
	if hold then
		showHands(hold.station)
	end
	return hold ~= nil
end

-- When the work of this courier will be done, if nothing changes, and where; nil when they are not at one.
function Stations.holdOf(round: OperationRules.Round, player: Player): (number?, string?)
	local hold, side = holds[player], round.members[keyOf(player)]
	if hold == nil or side == nil then
		return nil, nil
	end
	return hold.at + (1 - hold.done) * ConvergenceRules.seconds(hold.station, #handsAt(round, hold.station, side)), hold.station
end

-- Runs a few times a second. Returns the couriers whose state has changed, and whether something was finished.
function Stations.step(round: OperationRules.Round, turn: number, now: number): ({ Player }, boolean)
	local changed: { Player }, any = {}, false
	for player, hold in table.clone(holds) do
		local side = round.members[keyOf(player)]
		if side == nil or not isThere(player, hold.station) then
			Stations.release(player)
			table.insert(changed, player)
			continue
		end
		local hands = handsAt(round, hold.station, side)
		hold.done += (now - hold.at) / ConvergenceRules.seconds(hold.station, #hands)
		hold.at = now
		if hold.done >= 1 and holds[player] == hold then
			local workers = { keyOf(player) }
			for _, other in hands do
				if other ~= player then
					table.insert(workers, keyOf(other))
				end
			end
			if OperationRules.work(round, workers, hold.station, turn, now) then
				any = true
				local mark = marks[hold.station]
				if mark then
					mark:SetAttribute("DoneBy", side)
					mark:SetAttribute("DoneAt", workspace:GetServerTimeNow())
				end
				if weight then
					weight:SetAttribute("Calm", math.max(OperationRules.share(round, "UPTOWN"), OperationRules.share(round, "DOWNTOWN")) * 0.9)
				end
			end
			for _, other in hands do
				Stations.release(other)
				table.insert(changed, other)
			end
			if round.phase ~= "ACTIVE" then
				break
			end
		end
	end
	return changed, any
end

return Stations

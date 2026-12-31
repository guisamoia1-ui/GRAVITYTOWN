--!strict
-- Training: runs the two trials of the Institute (TrainingRules) in its great chamber. Where a trial begins one is held by a
-- steady field; while it runs the field goes with whoever does it through the whole chamber and turns as the trial says,
-- always announced. Everybody else in the chamber keeps the pull of the city. Everything that counts is read from the avatar
-- the server simulates; a client can only ask to begin or to stop. A run can fail, be left or begun again at any time, and
-- costs nothing: whoever breaks it off over the void falls, and stands on the landing again.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalField = require(ReplicatedStorage:WaitForChild("GravityLab").LocalField)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local TrainingRules = require(GravityTown.TrainingRules)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)
local Fields = require(script.Parent.Fields)

local OWNER = "TRAINING"
local BESIDE_SECONDS = 0.3 -- on a wall this long, but not on the pad: a slip
local STABILIZER_SECONDS = 1.15

type Run = {
	trial: TrainingRules.Trial,
	begunAt: number, -- of the clock that counts: after the announcement
	mark: number, -- the next ring, or the pad that is stood on
	turnAt: number, -- 0 while nothing is announced
	up: boolean,
	ups: number,
	slips: number,
	beside: number, -- since when on a wall and not on the pad; 0 not, -1 it has been counted
}

local Training = {}

local runs: { [Player]: Run } = {}
local chambers: { [Player]: TrainingRules.Trial } = {} -- whose field one is in
local settling: { [Player]: boolean } = {} -- a run was broken off in the air: down, whatever the city does
local roots: { [Player]: BasePart } = {}

local function tell(player: Player, event: string, run: Run, more: { [string]: any }?)
	local data: { [string]: any } = { event = event, trial = run.trial, mark = run.mark }
	for name, value in more or {} do
		data[name] = value
	end
	CourierService.tell(player, "TRAINING", data)
	CourierService.refresh(player)
end

local function calm(player: Player, now: number)
	Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now)
end

-- The orbit stabilizer of whoever has mastered the tower: read by the movement on both sides.
function Training.equip(player: Player)
	local account = CourierService.accountOf(player)
	local wanted = if account and (account.flags["orbit.mk1"] or 0) > 0 then STABILIZER_SECONDS else nil
	if player:GetAttribute("Stabilizer") ~= wanted then
		player:SetAttribute("Stabilizer", wanted)
	end
end

local function done(player: Player, run: Run, now: number)
	local account = CourierService.accountOf(player)
	runs[player] = nil
	calm(player, now)
	if account == nil then
		return
	end
	local seconds = now - run.begunAt
	local medal = TrainingRules.medal(run.trial, seconds, run.slips)
	local isBest, isMastered = TrainingRules.note(account.flags, run.trial, seconds, medal)
	local wins = isMastered and run.trial == "FLIGHT" and (account.flags["orbit.mk1"] or 0) == 0
	if wins then
		account.flags["orbit.mk1"] = 1
	end
	ProfileService.changed(player, true)
	Training.equip(player)
	local record = TrainingRules.record(account.flags, run.trial)
	tell(player, "DONE", run, { seconds = seconds, medal = medal, best = isBest, clean = record.clean, mastered = isMastered })
	if wins then
		CourierService.tell(player, "REVEAL", { id = "ORBIT" })
	end
end

local function stop(player: Player, now: number, event: string)
	local run = runs[player]
	if run then
		runs[player] = nil
		settling[player] = true
		if chambers[player] then
			calm(player, now)
		end
		tell(player, event, run)
	end
end

local function fly(player: Player, run: Run, position: Vector3, standing: boolean, now: number)
	local flight = TrainingRules.Flight
	local ring = flight.rings[run.mark]
	if run.turnAt > 0 and now >= run.turnAt then
		run.up = not run.up
		run.ups += if run.up then 1 else 0
		run.slips = math.max(0, run.ups - 1)
		if ring == nil and not run.up then -- only the landing is left: nothing turns any more
			Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, run.turnAt)
			run.turnAt = 0
		else
			local pull, coming = if run.up then LocalField.UP else LocalField.DOWN, if run.up then LocalField.DOWN else LocalField.UP
			Fields.turn(player, OWNER, "VERTICAL", pull, coming, run.turnAt, run.turnAt + flight.phase, flight.pace)
			run.turnAt += flight.phase
		end
	end
	if ring then
		if now >= run.begunAt and (position - ring).Magnitude <= flight.ring then
			run.mark += 1
			if run.mark > #flight.rings then
				if run.up then
					run.turnAt = math.min(run.turnAt, now + flight.last)
					Fields.turn(player, OWNER, "VERTICAL", LocalField.UP, LocalField.DOWN, now, run.turnAt, flight.pace)
				else
					Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now)
					run.turnAt = 0
				end
			end
			tell(player, "MARK", run)
		end
		return
	end
	local offset = position - flight.landing
	if standing and Vector3.new(offset.X, 0, offset.Z).Magnitude <= flight.landingRadius and offset.Y > 0 and offset.Y < 5 then
		done(player, run, now)
	end
end

local function cross(player: Player, run: Run, position: Vector3, standing: boolean, now: number)
	local pads, warn = TrainingRules.Vectors.pads, TrainingRules.Vectors.warn
	if run.turnAt > 0 then
		if now >= run.turnAt then
			Fields.steady(player, OWNER, "VECTOR", pads[run.mark + 1].pull, run.turnAt)
			run.turnAt, run.beside = 0, 0
		end
		return
	end
	local target = pads[run.mark + 1]
	if not standing then
		run.beside = math.min(run.beside, 0)
	elseif TrainingRules.isOnPad(target, position) then
		run.mark += 1
		if run.mark == #pads then
			done(player, run, now)
		else
			run.turnAt = now + warn
			Fields.turn(player, OWNER, "VECTOR", target.pull, pads[run.mark + 1].pull, now, run.turnAt)
			tell(player, "MARK", run)
		end
	elseif run.beside == 0 then
		run.beside = now
	elseif run.beside > 0 and now - run.beside > BESIDE_SECONDS then
		run.beside = -1
		run.slips += 1
	end
end

local function begin(player: Player, trial: TrainingRules.Trial, now: number): boolean
	local run: Run = { trial = trial, begunAt = now, mark = 1, turnAt = 0, up = false, ups = 0, slips = 0, beside = 0 }
	if trial == "FLIGHT" then
		run.begunAt = now + TrainingRules.Flight.warn
		run.turnAt = run.begunAt
		if not Fields.turn(player, OWNER, "VERTICAL", LocalField.DOWN, LocalField.UP, now, run.turnAt, TrainingRules.Flight.pace) then
			return false
		end
	else
		local pads = TrainingRules.Vectors.pads
		run.begunAt = now + TrainingRules.Vectors.warn
		run.turnAt = run.begunAt
		if not Fields.turn(player, OWNER, "VECTOR", pads[1].pull, pads[2].pull, now, run.turnAt) then
			return false
		end
	end
	runs[player] = run
	tell(player, "START", run)
	return true
end

function Training.runOf(player: Player): Run?
	return runs[player]
end

local function step(player: Player, now: number)
	local avatar = CourierService.avatarOf(player)
	local root = if avatar then avatar.root else nil
	if root and roots[player] ~= root then
		roots[player] = root
		runs[player], settling[player] = nil, nil
		Training.equip(player)
	end
	local chamber: TrainingRules.Trial? = nil
	if root and CourierService.accountOf(player) then
		local position, going = root.Position, runs[player]
		local inside = TrainingRules.isInChamber(position)
		if settling[player] and (not inside or root:GetAttribute("GT_State") == "GROUNDED" or root:GetAttribute("GT_State") == "RECOVERING") then
			settling[player] = nil
		end
		if going then
			chamber = if inside then going.trial else nil
		else
			chamber = TrainingRules.startAt(position) or (if settling[player] then chambers[player] else nil)
		end
	end
	if chamber ~= chambers[player] then
		chambers[player] = chamber
		stop(player, now, "LEFT")
		if chamber then
			calm(player, now)
		else
			Fields.drop(player, OWNER)
		end
		if Training.onChamber then
			Training.onChamber(player, chamber)
		end
	end
	local run = runs[player]
	if run == nil or root == nil or chamber == nil then
		return
	elseif now - run.begunAt > TrainingRules.PATIENCE then
		stop(player, now, "LATE")
		return
	end
	local standing = root:GetAttribute("GT_State") == "GROUNDED"
	if run.trial == "FLIGHT" then
		fly(player, run, root.Position, standing, now)
	else
		cross(player, run, root.Position, standing, now)
	end
end

-- Replaced by whoever wants to know who is in which chamber.
Training.onChamber = nil :: ((player: Player, chamber: TrainingRules.Trial?) -> ())?

function Training.start()
	CourierService.register("TRAIN", function(player, avatar, id)
		local now, position = time(), avatar.root.Position
		if id == "STOP" then
			stop(player, now, "STOPPED")
			return nil
		elseif runs[player] then
			return "NOT_READY"
		elseif id == "FLIGHT" and TrainingRules.startAt(position) == "FLIGHT" then
			return if begin(player, "FLIGHT", now) then nil else "NOT_READY"
		elseif id == "VECTORS" and TrainingRules.isOnPad(TrainingRules.Vectors.pads[1], position) then
			return if begin(player, "VECTORS", now) then nil else "NOT_READY"
		end
		return "WRONG_PLACE"
	end)
	CourierService.hook("busy", function(player: Player): string?
		return if runs[player] then "IN_TRIAL" else nil
	end)
	CourierService.addState("training", function(player)
		local run = runs[player]
		return if run then { trial = run.trial, mark = run.mark, begunAt = run.begunAt, slips = run.slips } else nil
	end)
	Players.PlayerRemoving:Connect(function(player)
		runs[player], chambers[player], settling[player], roots[player] = nil, nil, nil, nil
	end)
	RunService.PostSimulation:Connect(function()
		local now = time()
		for _, player in Players:GetPlayers() do
			step(player, now)
		end
	end)
end

return Training

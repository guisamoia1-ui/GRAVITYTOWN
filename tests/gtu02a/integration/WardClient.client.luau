--!strict
-- Ward suite, client half. Waits for the folder that only the server half creates. The avatar moves by the stick and the
-- keys of a person; only where a role starts is set by the server.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local CollectionService = game:GetService("CollectionService")
local Stats = game:GetService("Stats")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("WardTest", 5)
if folder == nil then
	return
end

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CargoRules = require(GravityTown:WaitForChild("CargoRules"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Gear = require(GravityTown:WaitForChild("Gear"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Licenses = require(GravityTown:WaitForChild("Licenses"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local GravityState = require(GravityLab:WaitForChild("GravityState")) :: any
local Quests = require(GravityTown:WaitForChild("Quests"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local Wards = require(GravityTown:WaitForChild("Wards"))
local Wayfinder = require(GravityTown:WaitForChild("Wayfinder"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local ZoneRules = require(GravityLab:WaitForChild("ZoneRules"))
local request = GravityTown:WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local lab = scripts:WaitForChild("GravityLabClient")
local town = scripts:WaitForChild("GravityTownClient")
local SyncGate = require(lab:WaitForChild("SyncGate")) :: any
local DisplayClock = require(lab:WaitForChild("DisplayClock")) :: any
local Courier = require(town:WaitForChild("Courier")) :: any
local UptownArt = require(town:WaitForChild("UptownArt")) :: any
local ArtPost = require(town:WaitForChild("ArtPost")) :: any
local WardArt = require(town:WaitForChild("WardArt")) :: any

local wardId = folder:GetAttribute("Ward") :: string
local side = CityMap.regionOf(wardId) :: string -- the whole suite stays on one side of the city
local Region = Regions.List[side]
local Ladder = Licenses.of(side)
-- What to wear for all there is in each slot, and one contract of each kind to carry about
local KIT = if side == "DOWNTOWN" then { "DUAL_COIL", "RIVETLINE", "TETHER_CORE", HEAVY = "RAIL_HARNESS", FRAGILE = "SHOCK_CRATE" } else { "MK3", "LINEKEEPER", "WINDRUNNER", HEAVY = "FREIGHT_HARNESS", FRAGILE = "FRAGILE_CRADLE" }
local ward = Wards.byId[wardId]
local chart = Atlas.map.charts[wardId]
local HIP = Vector3.new(0, 3, 0)
local function homePad(): Vector3
	return (WorldRegistry.resolveCheckpoint(Region.checkpoint) :: any).part.Position
end

local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, detail or "")
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local refusals: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	end
end)

-- Pilot ----------------------------------------------------------------------------------------------------

local function scripted(action: Instance): any
	local binding = Instance.new("InputBinding")
	binding.Name = "TestBinding"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end

local moveBinding = scripted(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
local interactBinding = scripted(GravityTown:WaitForChild("CourierContext"):WaitForChild("InteractAction"))
local recoverBinding = scripted(player:WaitForChild("GravityLabContext"):WaitForChild("RecoverAction"))

local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end
local function stateOf(): string
	return tostring(root():GetAttribute("GT_State"))
end
local function clock(): any
	return GravityState.resolve(DisplayClock.now())
end
local function stop()
	moveBinding:Fire(Vector2.zero)
end
local function push(direction: Vector3)
	local camera = workspace.CurrentCamera.CFrame
	local flat = (direction * Vector3.new(1, 0, 1))
	if flat.Magnitude < 0.01 then
		stop()
		return
	end
	local forward = (camera.LookVector * Vector3.new(1, 0, 1)).Unit
	local right = (camera.RightVector * Vector3.new(1, 0, 1)).Unit
	moveBinding:Fire(Vector2.new(flat.Unit:Dot(right), flat.Unit:Dot(forward)))
end
local function press(binding: any)
	binding:Fire(true)
	task.wait(0.05)
	binding:Fire(false)
	task.wait(0.05)
end
local function waitUntil(seconds: number, ready: () -> any): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if ready() then
			return true
		end
		task.wait()
	end
	return false
end
local function place(point: Vector3)
	ask:InvokeServer("place", point)
	waitUntil(2, function()
		return (root().Position - point).Magnitude < 6
	end)
	task.wait(0.35)
end
-- How much longer an answer may take on a slow network. Nothing on a normal one: there the limits stay as they were.
local function slow(): number
	local ping = game:GetService("Players").LocalPlayer:GetNetworkPing()
	return if ping > 0.08 then 1.2 else 0
end

local function send(action: any, id: any): string
	local since = #refusals
	request:FireServer(action, id)
	waitUntil(0.8 + slow(), function()
		return #refusals > since
	end)
	return refusals[since + 1] or ""
end
local function contractOf(): any
	local snapshot = Courier.getSnapshot()
	return snapshot and snapshot.contract
end
-- What the open contract pays if it is handed over now, by the rules everybody can read.
local function worthNow(template: any): number
	local contract = contractOf()
	local inTime = contract ~= nil and contract.expressUntil ~= nil and workspace:GetServerTimeNow() < contract.expressUntil
	return (CargoRules.payout(template.credits, template.kind, contract and contract.condition or CargoRules.FULL, inTime))
end
local function waitStatus(status: string?): boolean
	return waitUntil(2.5 + slow(), function()
		local contract = contractOf()
		return (if contract then contract.status else nil) == status
	end)
end

-- Goes to a point of the city as a courier would: along the streets, by the quick ways of the running phase, waiting under
-- cover where the way on belongs to the other phase. Returns the seconds it took, or nil and where it got stuck.
local TURN_SECONDS = 6
local FLIGHT_SECONDS = 45 -- a quick way may end under a net, until gravity turns again
local function travel(target: Vector3, limit: number, streets: any): (number?, string, number)
	local map = streets or Atlas.map
	local startedAt = os.clock()
	local lastMoved, lastPosition = os.clock(), root().Position
	local way: any, planned = nil, ""
	local guideWorst, guideLast = 0, nil :: number?
	local phases, turns = "", -1
	local slowest, frames = 0, 0 -- the longest frame, and the frames since the avatar last moved
	while os.clock() - startedAt < limit do
		local slept = task.wait()
		slowest, frames = math.max(slowest, slept), frames + 1
		local at, now = root().Position, clock()
		if now == nil then
			continue
		end
		if ((at - target) * Vector3.new(1, 0, 1)).Magnitude < 2.4 and math.abs(at.Y - 3 - target.Y) < 3 then
			stop()
			return os.clock() - startedAt, string.format("marker never more than %.0f studs worse", guideWorst), turns
		end
		local phase = now.phase
		if now.phase ~= phases then
			phases, turns = now.phase, turns + 1
		end
		if now.remaining < TURN_SECONDS then
			phase = if phase == "UP" then "DOWN" else "UP"
		end
		if way == nil or planned ~= phase then
			way, planned = Wayfinder.to(map, target, phase), phase
			guideLast = nil
		end
		local step = Wayfinder.step(map, way, at)
		if step == nil then
			return nil, `no way from {at}`, turns
		end
		if guideLast and stateOf() == "GROUNDED" then
			guideWorst = math.max(guideWorst, step.left - guideLast)
		end
		guideLast = math.min(guideLast or math.huge, step.left)
		local goal = step.ahead
		if step.wait and ((step.point - at) * Vector3.new(1, 0, 1)).Magnitude < 2 then
			stop() -- the way on opens when gravity turns
			lastMoved = os.clock()
			continue
		end
		if step.leap and now.phase == step.leap and ((step.point - at) * Vector3.new(1, 0, 1)).Magnitude < 2.5 then
			-- Into the open, and towards where this quick way ends.
			for _, chart in Atlas.map.charts :: any do
				for _, shortcut in chart.shortcuts do
					if shortcut.phase == step.leap and (shortcut.a - step.point).Magnitude < 1 then
						goal = shortcut.b
						local flownAt = os.clock()
						while os.clock() - flownAt < FLIGHT_SECONDS do
							local here = root().Position
							local offset = goal + HIP - here
							if math.abs(offset.Y) < 2.5 and stateOf() == "GROUNDED" and os.clock() - flownAt > 0.8 then
								break
							end
							push(offset)
							task.wait()
						end
						way = nil
					end
				end
			end
			lastMoved = os.clock()
			continue
		elseif step.leap then
			if ((step.point - at) * Vector3.new(1, 0, 1)).Magnitude < 2 then
				stop()
				lastMoved = os.clock()
				continue
			end
		end
		push(goal - at)
		if (at - lastPosition).Magnitude > 2 then
			lastMoved, lastPosition, frames = os.clock(), at, 0
		elseif os.clock() - lastMoved > 5 and frames > 60 and stateOf() == "GROUNDED" then
			local humanoid = (player.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
			local told = string.format("%d frames, slowest %.1f s, told to go (%.1f, %.1f), speed %.1f, gate %s, truth %s", frames, slowest, humanoid.MoveDirection.X, humanoid.MoveDirection.Z, root().AssemblyLinearVelocity.Magnitude, tostring(SyncGate.isOpen()), tostring(ask:InvokeServer("truth").position))
			stop()
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = { player.Character :: any }
			local toward = (goal - at) * Vector3.new(1, 0, 1)
			local wall = workspace:Blockcast(CFrame.new(at), Vector3.new(2, 3, 1), if toward.Magnitude > 0.1 then toward.Unit * 4 else Vector3.zAxis, params)
			local corner = step.point
			return nil, string.format("stuck at (%.1f, %.1f, %.1f), next (%.1f, %.1f, %.1f) of the corner (%.0f, %.0f, %.0f), %s, before %s; %s", at.X, at.Y - 3, at.Z, goal.X, goal.Y, goal.Z, corner.X, corner.Y, corner.Z, phase, if wall then wall.Instance:GetFullName() else "nothing", told), turns
		end
	end
	stop()
	local at = root().Position
	return nil, string.format("still at (%.0f, %.0f, %.0f) %s after %.0f s", at.X, at.Y - 3, at.Z, stateOf(), limit), turns
end

-- Presses BACK TO SAFETY and says how far from `checkpoint` that ends.
local function backToSafety(checkpoint: Vector3): number
	press(recoverBinding)
	waitUntil(5, function()
		return ((root().Position - checkpoint) * Vector3.new(1, 0, 1)).Magnitude < 8 and stateOf() == "GROUNDED"
	end)
	return (root().Position - HIP - checkpoint).Magnitude
end

-- Roles ----------------------------------------------------------------------------------------------------

-- Visits every ward that is open, by the streets and by gravity's quick ways, and returns to where a courier begins.
local function tour()
	local places: { [string]: Vector3 } = {}
	for _, position in ask:InvokeServer("checkpoints") do
		local id = Atlas.wardAt(position + HIP)
		if id and id ~= Region.home and CityMap.regionOf(id) == side and places[id] == nil then
			places[id] = position
		end
	end
	local home = if side == "UPTOWN" then Vector3.new(0.5, 0, -5) else homePad()
	place(home + HIP)
	local before, visited, from = ask:InvokeServer("truth").recoverCount, 1, Region.home
	local slowest = 0 -- seconds that somebody who walks in had to wait for a ward's drawing
	-- What the trip costs this client in memory: at each ward, and at home again once the far wards are forgotten
	local memory: { string } = {}
	local function weigh(where: string)
		local cached, inCache = ArtPost.count()
		table.insert(memory, string.format("%s %.0f MB, %.1f MB received, %.1f MB in the cache", where, Stats:GetTotalMemoryUsageMb(), cached / 1e6, inCache / 1e6))
	end
	weigh("start")
	while next(places) do
		local nearest: string?, least = nil, math.huge
		for id, point in places do
			local step = Wayfinder.step(Atlas.map, Wayfinder.to(Atlas.map, point, "DOWN") :: any, root().Position)
			local left = if step then step.left else 1e6
			if left < least or (left == least and nearest and id < nearest) then
				nearest, least = id, left
			end
		end
		local id = nearest :: string
		local point = places[id]
		places[id] = nil
		local seconds, how = travel(point, 300)
		local count = ask:InvokeServer("truth").recoverCount
		check("T01", `{id} is reached from {from} without a recovery`, seconds ~= nil and count == before, if seconds then string.format("%.0f s for %.0f studs, %s", seconds, least, how) else how)
		if seconds == nil then
			place(point + HIP) -- the rest of the city still gets its turn
		else
			visited += 1
		end
		local arrived = os.clock()
		local drawn = waitUntil(10, function()
			return WardArt.isShown(id)
		end)
		local waited = os.clock() - arrived
		slowest = math.max(slowest, if seconds then waited else 0)
		check("T01", `{id}: that is where the map says one is, and it was drawn before the courier was there`, Atlas.wardAt(root().Position) == id and drawn and (seconds == nil or waited < 0.5), string.format("%s, %.1f s", tostring(Atlas.wardAt(root().Position)), waited))
		local gap = backToSafety(point)
		check("T02", `{id}: back to safety stays in the ward`, gap < 9 and Atlas.wardAt(root().Position) == id, string.format("%.0f studs from its checkpoint", gap))
		weigh(id)
		before, from = ask:InvokeServer("truth").recoverCount, id
	end
	local seconds, how = travel(home, 300)
	check("T01", `and back to {Region.home} from {from}`, seconds ~= nil and ask:InvokeServer("truth").recoverCount == before, if seconds then string.format("%.0f s, %s", seconds, how) else how)
	task.wait(8)
	weigh("home")
	report:FireServer("measure", "memory", table.concat(memory, "; "))
	report:FireServer("measure", "visited", visited)
	report:FireServer("measure", "slowestToShow", slowest)
	report:FireServer("done", "route")
end

-- A courier who starts with nothing and works up to the last licence as a person would: by the streets and gravity's quick
-- ways, only with the requests of the board and the counters. Nothing is given by the server here. It says when each
-- licence came, what was earned by then and, with `Gear`, when each piece of equipment could be paid.
local WALK = 16 -- studs/s, to compare the ways to the counters
local HANDLING = 6 -- seconds at both ends
local function journey()
	local map = Atlas.map
	local startedAt = os.clock()
	local gear = folder:GetAttribute("Gear")
	local buying = gear == true or (gear == "BOTH" and player:GetAttribute("TestRole") == "COURIER")
	local lastTry: { [string]: number } = {}
	local before = ask:InvokeServer("truth").recoverCount
	local function wayLength(from: Vector3, to: Vector3): number
		local now = clock()
		local step = Wayfinder.step(map, Wayfinder.to(map, to, if now then now.phase else "DOWN") :: any, from)
		return if step then step.left else 1e6
	end
	local function record(): any
		local snapshot = Courier.getSnapshot()
		return { reputation = snapshot.reputation, delivered = snapshot.delivered, licenses = snapshot.licenses }
	end
	local function say(text: string)
		local snapshot = Courier.getSnapshot()
		report:FireServer("journey", string.format("%.1f min | %d Cr | %d Rep | %d deliveries | %s", (os.clock() - startedAt) / 60, snapshot.credits, snapshot.reputation, snapshot.deliveries, text))
	end
	-- The job that brings the next licence soonest: the ones it asks for first, then whatever pays most Reputation a minute.
	local jobs = (folder:WaitForChild("Jobs") :: StringValue).Value
	local listed = if jobs == "" then nil else string.split(jobs, ",")
	local turn = 0
	if listed then
		ask:InvokeServer("everything", false) -- the licences: these jobs may be of any rank
	end
	local function choose(): string?
		if listed then
			turn += 1
			return listed[(turn - 1) % #listed + 1]
		end
		local best: string?, most = nil, -math.huge
		local snapshot, at = record(), root().Position
		local progress = Licenses.progress(snapshot, Ladder)
		for id, template in DeliveryConfig.Templates do
			if template.region ~= side then
				continue
			elseif template.license and snapshot.licenses[template.license] == nil then
				continue
			elseif lastTry[id] and os.clock() - lastTry[id] < 90 then
				continue
			end
			local from, to = (Terminals.getPart(template.origin) :: BasePart).Position, (Terminals.getPart(template.destination) :: BasePart).Position
			local seconds = (wayLength(at, from) + wayLength(from + HIP, to)) / WALK + HANDLING
			local worth = template.reputation / seconds
			if Licenses.wants(snapshot, id, Ladder) then
				worth += 3 / seconds
			elseif progress and progress.reputation >= progress.needed then
				worth *= 0.05 -- enough Reputation: only the different jobs count now
			end
			if worth > most then
				best, most = id, worth
			end
		end
		return best
	end
	local function go(terminalId: string, why: string): boolean
		local seconds, how = travel((Terminals.getPart(terminalId) :: BasePart).Position, 400)
		if seconds == nil then
			check("J01", `gets to {terminalId} {why}`, false, how)
			place((Terminals.getPart(terminalId) :: BasePart).Position + HIP) -- the rest still gets its turn; the check has failed
		end
		return seconds ~= nil
	end
	local function shop()
		for _, id in Gear.orderOf(side) do
			local item, snapshot = Gear.List[id], Courier.getSnapshot()
			if snapshot.upgrades[id] or snapshot.credits < item.price or (item.license and snapshot.licenses[item.license] == nil) then
				continue
			end
			go(DeliveryConfig.sellerOf(id) :: string, `to buy {id}`)
			waitUntil(2, function()
				return stateOf() == "GROUNDED"
			end)
			request:FireServer("BUY", id)
			local bought = waitUntil(2, function()
				return Courier.getSnapshot().upgrades[id]
			end)
			check("J03", `{id} is bought at its counter with earned Credits`, bought, refusals[#refusals])
			if not Gear.isWorn(Courier.getSnapshot().loadout, id) then
				check("J03", `{id} is put on`, send("EQUIP", id) == "" and Gear.isWorn(Courier.getSnapshot().loadout, id), refusals[#refusals])
			end
			say(`BOUGHT {id}`)
		end
	end
	place(if side == "UPTOWN" then Vector3.new(0.5, 3.2, -5) else homePad() + HIP)
	before = ask:InvokeServer("truth").recoverCount
	say("START")
	local held = Licenses.current(Courier.getSnapshot().licenses, Ladder)
	local last = Ladder.Order[#Ladder.Order]
	local after = 0 -- jobs done with the last licence in hand
	while os.clock() - startedAt < (folder:GetAttribute("Minutes") :: number) * 60 and (listed or held ~= last or after < 3) do
		local id = choose()
		if id == nil then
			task.wait(1)
			continue
		end
		local template = DeliveryConfig.Templates[id]
		lastTry[id] = os.clock()
		local from = os.clock()
		go(template.origin, `for {id}`)
		waitUntil(50, function() -- some orders come once in each phase
			request:FireServer("ACCEPT", id)
			return waitStatus("ACCEPTED")
		end)
		local contract = contractOf()
		if contract == nil then
			check("J02", `{id} is accepted`, false, refusals[#refusals])
			continue
		end
		request:FireServer("PICK_UP", contract.id)
		waitStatus("IN_TRANSIT")
		local carriedFrom, credits = os.clock(), Courier.getSnapshot().credits
		go(template.destination, `with {id}`)
		local left = contractOf()
		local condition = left and left.condition
		request:FireServer("DELIVER", contract.id)
		local paid = waitStatus(nil)
		task.wait(0.4)
		check("J02", `{id} is delivered and paid`, paid and Courier.getSnapshot().credits > credits, `{credits} -> {Courier.getSnapshot().credits}; {refusals[#refusals]}`)
		say(string.format("%s: %.0f s to it, %.0f s with it, +%d Cr%s", id, carriedFrom - from, os.clock() - carriedFrom, Courier.getSnapshot().credits - credits, if condition then ` (condition {condition})` else ""))
		after += if held == last then 1 else 0
		local now = Licenses.current(Courier.getSnapshot().licenses, Ladder)
		if now ~= held then
			held = now
			say(`LICENCE {now}`)
		end
		if buying then
			shop()
		end
	end
	if listed == nil then
		check("J01", "from nothing to the last licence, by work alone", held == last, held)
	end
	check("J01", "without falling out of the city once", ask:InvokeServer("truth").recoverCount == before, `{ask:InvokeServer("truth").recoverCount - before} recoveries`)
	check("J03", if buying then "and with equipment that was paid for" else "and without ever buying anything", (next(Courier.getSnapshot().upgrades) ~= nil) == buying, "")
	say("END")
	report:FireServer("done", "route")
end

-- The quests a ward's people give. The ways between their steps are walked by the contracts above, so the courier is put
-- beside whoever comes next; what counts here is that only the right step, at the right place, moves a quest.
-- The same streets without a single quick way or a street that only one phase holds.
local function covered(): any
	local charts = {}
	for id, whole in Atlas.map.charts :: any do
		local bare = table.clone(whole)
		bare.shortcuts, bare.phases, bare.edges = {}, nil, {}
		for index = 1, #whole.edges, 2 do
			if whole.phases == nil or (whole.phases[(index + 1) // 2] or "") == "" then
				table.insert(bare.edges, whole.edges[index])
				table.insert(bare.edges, whole.edges[index + 1])
			end
		end
		charts[id] = bare
	end
	return Wayfinder.new(charts)
end

-- Does the guide's way in this phase count on gravity turning? It does where walking round takes longer than half a minute.
local function countsOnTurn(from: Vector3, target: Vector3, phase: string): boolean
	local way = Wayfinder.to(Atlas.map, target, phase) :: any
	local at: number?, least = nil, math.huge
	for _, index in Atlas.map.byWard[Atlas.wardAt(from + HIP) or ""] or {} do
		local far = (Atlas.map.points[index] - from).Magnitude
		if far < least then
			at, least = index, far
		end
	end
	local edge = if at then way.by[at] else nil
	while edge do
		if edge.phase and edge.phase ~= phase then
			return true
		end
		edge = way.by[edge.to]
	end
	return false
end

-- What the special cargo costs in time, in each phase held still, with nothing bought and with all equipment. In the phase
-- that has no quick way the avatar walks the covered one, so the pair says what gravity is worth. Gravity never turns
-- here: where the guide would wait for it, the avatar takes the covered way too. The guide's own way is what cycle = true walks.
local ROUTES = if side == "DOWNTOWN" then { "GAUGE_GLASS", "MERCURY_VIALS", "RAIL_CHAIRS", "CRANE_CHAIN", "LAST_TRAIN", "NO_ADDRESS" } else { "SEEDLINGS", "POTTED_HERBS", "HARBOR_FLOUR", "SEALED_CRATE", "SKY_LETTER", "TRUE_HOUR" }
local function routes()
	local geared = player:GetAttribute("TestRole") == "WANDERER"
	ask:InvokeServer("everything", geared)
	task.wait(0.5)
	local only = (folder:WaitForChild("Only") :: StringValue).Value -- one contract, or all of this side
	local ids = if only ~= "" then { only } else ROUTES
	for _, phase in { "DOWN", "UP" } do
		waitUntil(700, function()
			local now = clock()
			return folder:GetAttribute("Phase") == phase and now and now.phase == phase
		end)
		for _, id in ids do
			local template = DeliveryConfig.Templates[id]
			place((Terminals.getPart(template.origin) :: BasePart).Position + HIP)
			waitUntil(3, function()
				return stateOf() == "GROUNDED"
			end)
			task.wait(0.3)
			if geared then
				for _, wanted in { KIT[1], KIT[2], KIT[3], if template.kind == "HEAVY" then KIT.HEAVY else KIT.FRAGILE } do
					if not Gear.isWorn(Courier.getSnapshot().loadout, wanted) then
						send("EQUIP", wanted)
					end
				end
			end
			request:FireServer("ACCEPT", id)
			waitStatus("ACCEPTED")
			local contract = contractOf()
			if contract == nil then
				check("R01", `{id} is accepted`, false, refusals[#refusals])
				continue
			end
			request:FireServer("PICK_UP", contract.id)
			waitStatus("IN_TRANSIT")
			local target = (Terminals.getPart(template.destination) :: BasePart).Position
			local round = countsOnTurn((Terminals.getPart(template.origin) :: BasePart).Position, target, phase)
			local seconds, how = travel(target, 300, if round then covered() else nil)
			local now = contractOf()
			check("R01", `{id} in {phase}{if round then ", covered all the way" else ""}, {if geared then "all equipment" else "nothing bought"}`, seconds ~= nil and now ~= nil, how)
			if seconds and now then
				report:FireServer("measure", `{id}.{phase}.{if geared then "geared" else "bare"}`, string.format("%.1f s, condition %d%s", seconds, now.condition or 100, if round then ", covered" else ""))
			end
			request:FireServer("DELIVER", contract.id)
			if not waitStatus(nil) then
				request:FireServer("CANCEL", contract.id)
				waitStatus(nil)
			end
		end
		report:FireServer("done", phase)
	end
end

-- ROUTES with cycle = true: the real clock, once as the guide says and once under cover all the way, from the start of each phase
local function cycle()
	local geared = player:GetAttribute("TestRole") == "WANDERER"
	ask:InvokeServer("everything", geared)
	task.wait(0.5)
	local id = (folder:WaitForChild("Only") :: StringValue).Value
	local template = DeliveryConfig.Templates[id]
	local from, to = (Terminals.getPart(template.origin) :: BasePart).Position, (Terminals.getPart(template.destination) :: BasePart).Position
	for _, plan in { { "DOWN", "guide" }, { "UP", "guide" }, { "DOWN", "covered" }, { "UP", "covered" } } do
		place(from + HIP)
		waitUntil(3, function()
			return stateOf() == "GROUNDED"
		end)
		if geared then
			for _, wanted in { KIT[1], KIT[2], KIT[3], if template.kind == "HEAVY" then KIT.HEAVY else KIT.FRAGILE } do
				if not Gear.isWorn(Courier.getSnapshot().loadout, wanted) then
					send("EQUIP", wanted)
				end
			end
		end
		request:FireServer("ACCEPT", id)
		waitStatus("ACCEPTED")
		local contract = contractOf()
		request:FireServer("PICK_UP", contract.id)
		waitStatus("IN_TRANSIT")
		waitUntil(130, function()
			local now = clock()
			return now and now.phase == plan[1] and now.remaining > 58
		end)
		local seconds, how, turns = travel(to, 300, if plan[2] == "covered" then covered() else nil)
		local now = contractOf()
		check("R02", `{id} from the start of {plan[1]}, {plan[2]}, {if geared then "all equipment" else "nothing bought"}`, seconds ~= nil and now ~= nil, how)
		if seconds and now then
			report:FireServer("measure", `{id}.{plan[1]}.{plan[2]}.{if geared then "geared" else "bare"}`, string.format("%.1f s through %d turns, condition %d", seconds, turns, now.condition or 100))
		end
		request:FireServer("DELIVER", contract.id)
		check("R02", "and is paid there", waitStatus(nil), refusals[#refusals])
	end
	report:FireServer("done", "route")
end

-- LINKS: over every gate between two wards with each kind of cargo in hand, while gravity turns every `half` seconds
local function links()
	local first = player:GetAttribute("TestRole") == "COURIER"
	ask:InvokeServer("everything", false)
	task.wait(0.5)
	local bare = covered()
	-- Of the points of a ward, the one about this far from the gate, under cover all the way.
	local function about(ward_: string, gate: Vector3, studs: number): Vector3
		local way = Wayfinder.to(bare, gate, "DOWN")
		local best, gap = gate, math.huge
		for _, index in bare.byWard[ward_] do
			local off = math.abs(way.left[index] - studs)
			if bare.roofed[index] and off < gap then
				best, gap = bare.points[index], off
			end
		end
		return best
	end
	-- One of each kind, as far as this side has it already
	local wanted = if first then { "LOCAL", "SEALED_CRATE" } else { "POTTED_HERBS", "SKY_LETTER" }
	if side == "DOWNTOWN" then
		local function of(test: (any) -> any): string
			local best = "FIRST_DROP"
			for id, template in DeliveryConfig.Templates do
				if template.region == side and test(template) and (best == "FIRST_DROP" or id < best) then
					best = id
				end
			end
			return best
		end
		local function kind(name: string): string
			return of(function(template)
				return template.kind == name
			end)
		end
		wanted = if first then { "FIRST_DROP", kind("HEAVY") } else { kind("FRAGILE"), of(function(template)
			return template.express
		end) }
	end
	local onlyGates = (folder:WaitForChild("Only") :: StringValue).Value -- LINKS: these gates alone, or all of this side
	for turn, id in wanted do
		local template = DeliveryConfig.Templates[id]
		place((Terminals.getPart(template.origin) :: BasePart).Position + HIP)
		waitUntil(3, function()
			return stateOf() == "GROUNDED"
		end)
		request:FireServer("ACCEPT", id)
		waitStatus("ACCEPTED")
		local contract = contractOf()
		request:FireServer("PICK_UP", contract and contract.id)
		check("L01", `{id} is carried`, waitStatus("IN_TRANSIT"), refusals[#refusals])
		for _, gate in Atlas.map.gates do
			if not Regions.mayVisit(side, CityMap.regionOf(gate.from)) or not Regions.mayVisit(side, CityMap.regionOf(gate.to)) or gate.id == "FREIGHT_LIFT" or (onlyGates ~= "" and not table.find(string.split(onlyGates, ","), gate.id)) then
				continue
			end
			local a, b = about(gate.from, gate.a, 45), about(gate.to, gate.b, 45)
			if turn == 2 then
				a, b = b, a
			end
			place(a + HIP + Vector3.new(0, 0.2, 0))
			local before = ask:InvokeServer("truth").recoverCount
			local seconds, how, turns = travel(b, 150)
			local truth, now = ask:InvokeServer("truth"), contractOf()
			local kept = now ~= nil and now.status == "IN_TRANSIT" and truth.recoverCount == before
			check("L02", `{gate.id} {if turn == 2 then "back" else "there"} with {template.kind or "NORMAL"}`, seconds ~= nil and kept, `{how}; cargo {now and now.status}, {truth.recoverCount - before} recoveries`)
			report:FireServer("measure", `{gate.id}.{template.kind or "NORMAL"}`, string.format("%.0f s, %d turns, condition %d, %s", seconds or -1, turns, now and now.condition or 100, how))
			if now == nil or now.status ~= "IN_TRANSIT" then
				check("L02", `{gate.id}: the cargo is still in hand`, false)
				break
			end
		end
		request:FireServer("CANCEL", contract and contract.id)
		waitStatus(nil)
	end
	report:FireServer("done", "route")
end

local function quests()
	local function stepOf(id: string): number
		request:FireServer("SYNC")
		task.wait(0.15)
		local _, index = Quests.step(Courier.getSnapshot(), id)
		return index
	end
	local function beside(person: string)
		for id, terminal in DeliveryConfig.Terminals do
			if terminal.host == person then
				place((Terminals.getPart(id) :: BasePart).Position + HIP)
				return
			end
		end
		for _, origin in CollectionService:GetTagged("UptownFolk") do
			if origin:IsA("BasePart") and origin.Parent and origin.Parent.Name == person then
				place((origin.CFrame * CFrame.new(0, 0, -4)).Position + HIP) -- face to face
				return
			end
		end
	end
	local ids = {}
	for _, id in Quests.Order do
		if Quests.List[id].ward == wardId then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a, b) -- one that asks for another of this ward comes after it, or its preparation would finish the other
		local first, second = #Quests.before(a), #Quests.before(b)
		return if first == second then a < b else first < second
	end)
	for _, id in ids do
		local quest = Quests.List[id]
		ask:InvokeServer("quest", id)
		request:FireServer("SYNC")
		place(if side == "UPTOWN" then Vector3.new(0.5, 3.2, -5) else homePad() + HIP)
		check("W09", `{id} cannot be taken from far away`, send("TALK", quest.giver) == "WRONG_PLACE" and stepOf(id) == 0, refusals[#refusals])
		local before = Courier.getSnapshot().credits
		beside(quest.giver)
		check("W09", `{id}: {quest.giver} offers to talk`, waitUntil(2, function()
			local view = Courier.view()
			return view and view.action == "TALK"
		end), "")
		press(interactBinding)
		check("W09", `{id} begins by talking to {quest.giver}`, waitUntil(2, function()
			return stepOf(id) == 1
		end), "")
		for index, step in quest.steps do
			if step.talk then
				local person = step.talk :: string
				if index == 1 then
					check("W09", `{id}: {person} has to be visited`, send("TALK", person) == "WRONG_PLACE" and stepOf(id) == 1, refusals[#refusals])
				end
				beside(person)
				if step.decide then
					check("W09", `{id}: {person} waits for an answer, not for a word`, send("TALK", person) == "DECIDE" and stepOf(id) == index, refusals[#refusals])
					check("W09", `{id}: an answer that is not on the list is refused`, send("DECIDE", "BURN") == "UNKNOWN" and stepOf(id) == index, refusals[#refusals])
				end
				for number = 1, 4 do
					request:FireServer(if step.decide then "DECIDE" else "TALK", if step.decide then step.decide[number] or step.decide[1] else person)
				end
				task.wait(0.4)
				if step.decide then
					check("W09", `{id}: the first answer stays`, Quests.answerOf(Courier.getSnapshot(), id) == step.decide[1], tostring(Quests.answerOf(Courier.getSnapshot(), id)))
				end
			else
				local contractId = step.deliver :: string
				local template = DeliveryConfig.Templates[contractId]
				local from, to = (Terminals.getPart(template.origin) :: BasePart).Position, (Terminals.getPart(template.destination) :: BasePart).Position
				place(from + HIP)
				waitUntil(45, function() -- the next order may have to wait for the turn
					request:FireServer("ACCEPT", contractId)
					task.wait(0.5)
					return contractOf() ~= nil
				end)
				request:FireServer("CANCEL", contractOf() and contractOf().id or "")
				waitStatus(nil)
				check("W09", `{id}: a cancelled contract moves nothing`, stepOf(id) == index, "")
				request:FireServer("ACCEPT", contractId)
				waitStatus("ACCEPTED")
				local held = contractOf()
				if held then
					request:FireServer("PICK_UP", held.id)
					waitStatus("IN_TRANSIT")
					task.wait(0.7)
					place(to + HIP)
					local worth = worthNow(template)
					for _ = 1, 3 do
						request:FireServer("DELIVER", held.id)
					end
					waitStatus(nil)
					before += worth
					report:FireServer("delivered", contractId, worth)
				end
			end
			check("W09", `{id}: step {index} counts once`, stepOf(id) == index + 1, tostring(stepOf(id)))
		end
		task.wait(0.3)
		check("W09", `{id} pays once, at its end`, Courier.getSnapshot().credits == before + quest.credits and Quests.isDone(Courier.getSnapshot(), id), `{before} -> {Courier.getSnapshot().credits}`)
		report:FireServer("delivered", id)
		check("W09", `{id} is over`, send("TALK", quest.giver) ~= "" and Courier.getSnapshot().credits == before + quest.credits, refusals[#refusals])
	end
end

local function courier()
	local ids = {}
	for id in ward.contracts do
		table.insert(ids, id)
	end
	table.sort(ids)
	local licensed = false
	for _, id in ids do
		local template = DeliveryConfig.Templates[id]
		local only = (folder:WaitForChild("Only") :: StringValue).Value
		if only ~= "" and only ~= id then
			continue
		end
		local from, to = (Terminals.getPart(template.origin) :: BasePart).Position, (Terminals.getPart(template.destination) :: BasePart).Position
		place(to + HIP) -- the work before this one may have ended at the very counter that offers it
		check("W01", `{id} is refused from far away`, send("ACCEPT", id) ~= "" and contractOf() == nil, refusals[#refusals])
		place(from + HIP)
		if template.license and not licensed then
			check("W01", `{id} is refused without its licence`, send("ACCEPT", id) == "NEEDS_LICENSE" and contractOf() == nil, `{refusals[#refusals]}, {math.round((ask:InvokeServer("truth").position - from - HIP).Magnitude)} studs from the counter`)
			ask:InvokeServer("license")
			request:FireServer("SYNC")
			licensed = true
		end
		local before = Courier.getSnapshot().credits
		request:FireServer("ACCEPT", id)
		check("W02", `{id} is accepted at {template.origin}`, waitStatus("ACCEPTED"), refusals[#refusals])
		press(interactBinding)
		if not waitStatus("IN_TRANSIT") then
			check("W02", `{id} is picked up`, false, refusals[#refusals])
			continue
		end
		task.wait(0.7)
		local contractId = contractOf().id
		check("W02", `{id} cannot be delivered where it was picked up`, send("DELIVER", contractId) ~= "", refusals[#refusals])
		local recovered = ask:InvokeServer("truth").recoverCount
		local seconds, how = travel(to, 200)
		check("W03", `{id}: gets from {template.origin} to {template.destination} along the streets`, seconds ~= nil, if seconds then string.format("%.0f s, %s", seconds, how) else how)
		report:FireServer("measure", id, seconds)
		check("W03", `{id}: without a recovery`, ask:InvokeServer("truth").recoverCount == recovered, "")
		if seconds == nil then
			request:FireServer("CANCEL", contractId)
			waitStatus(nil)
			continue
		end
		task.wait(0.2)
		local worth = worthNow(template)
		if contractOf().condition then
			report:FireServer("measure", `{id}.condition`, contractOf().condition)
		end
		local phaseId = ask:InvokeServer("phase") -- the server's, before the delivery: this clock runs a little ahead of it
		for _ = 1, 4 do -- impatient fingers
			request:FireServer("DELIVER", contractId)
		end
		local paid = waitStatus(nil)
		task.wait(0.4)
		check("W04", `{id} is paid once, whatever is sent`, paid and Courier.getSnapshot().credits == before + worth, `{before} -> {Courier.getSnapshot().credits}, worth {worth} of {template.credits}`)
		if paid then
			report:FireServer("delivered", id, worth)
		end
		if template.oncePerPhase then
			place(from + HIP)
			local reason = send("ACCEPT", id)
			if ask:InvokeServer("phase") == phaseId then -- else gravity has turned, and the next order is there already
				check("W04", `{id} waits for the next turn of gravity`, reason == "NOT_YET" and contractOf() == nil, `{reason} in phase {phaseId}`)
			elseif contractOf() then
				request:FireServer("CANCEL", contractOf().id)
				waitStatus(nil)
			end
		end
	end
	quests()
	report:FireServer("done", "route")
end

-- Pushes outwards from the floors of the ward, whatever gravity does meanwhile, and must always end on something.
local function wanderer()
	check("W01", "a contract that does not exist is refused", send("ACCEPT", "FREE_MONEY") == "UNKNOWN", refusals[#refusals])
	send("DELIVER", { 1, 2 })
	send(12, nil)
	local locked: string? = nil -- somebody whose errands all wait for a licence
	for id, quest in ward.quests or {} do
		if quest.needs and quest.needs.license then
			locked = quest.giver
		end
	end
	if locked then
		check("W09", "nobody has an errand for a courier without a licence", send("TALK", locked) == "UNKNOWN", refusals[#refusals])
	end
	send("TALK", { "Ada" })
	local nodes = chart.nodes
	local middle = Vector3.zero
	for _, node in nodes do
		middle += node / #nodes
	end
	local random = Random.new(#nodes)
	local count = math.min(26, #nodes)
	local lost, turned, broughtBack = {}, 0, 0
	-- Since GT-B02 no net hangs over Uptown: whoever rises into its sky is brought back to firm ground. Elsewhere nobody may need it.
	local openSky = CityMap.regionOf(ward.id) == "UPTOWN"
	local before = ask:InvokeServer("truth").recoverCount
	for index = 1, count do
		local node = nodes[math.floor((index - 0.5) * #nodes / count) + 1]
		place(node + HIP + Vector3.new(0, 0.3, 0))
		local outward = (node - middle) * Vector3.new(1, 0, 1)
		local direction = CFrame.Angles(0, random:NextNumber(-1.2, 1.2), 0) * (if outward.Magnitude > 1 then outward.Unit else Vector3.xAxis)
		local phaseId = clock().phaseId
		waitUntil(2.2, function()
			push(direction)
			return false
		end)
		stop()
		-- Down on a floor, or up against a roof or a net: at rest within a few seconds, or ten in the tallest shaft of the city.
		local rested = waitUntil(14, function()
			return math.abs(root().AssemblyLinearVelocity.Y) < 1.5 and not WorldRegistry.isOutside(root().Position)
		end)
		turned += if clock().phaseId ~= phaseId then 1 else 0
		local count_ = ask:InvokeServer("truth").recoverCount
		local back = openSky and rested and count_ == before + 1 and waitUntil(6, function()
			return root():GetAttribute("GT_State") == "GROUNDED"
		end)
		if back then
			broughtBack += 1
			before = count_
		elseif not rested or count_ ~= before then
			table.insert(lost, string.format("from (%.0f, %.0f, %.0f) towards (%.1f, %.1f): %s", node.X, node.Y, node.Z, direction.X, direction.Z, tostring(root().Position)))
			before = count_
		end
	end
	check("W06", `pushing outwards from {count} places always ends on something, in both phases and through {turned} turns`, #lost == 0, `{broughtBack} brought back from the sky; {table.concat(lost, "; ")}`)
	report:FireServer("measure", "broughtBackFromTheSky", broughtBack)
	report:FireServer("done", "route")
end

local function late()
	local target = nil :: Vector3?
	waitUntil(10, function() -- whoever has just joined may not have the whole world yet
		for _, checkpoint in WorldRegistry.getCheckpoints() do
			if Atlas.wardAt(checkpoint.part.Position + HIP) == wardId then
				target = checkpoint.part.Position
				break
			end
		end
		return target
	end)
	local point = target :: Vector3
	ask:InvokeServer("place", point + HIP + Vector3.new(0, 1, 0))
	local lowest, watched = math.huge, os.clock()
	waitUntil(3, function()
		if (root().Position - point).Magnitude < 12 then
			lowest = math.min(lowest, root().Position.Y - point.Y)
		end
		return false
	end)
	check("W07", "stands in the ward before it is drawn", lowest > 1.5 and lowest < 6, string.format("lowest %.1f, drawn: %s", lowest, tostring(WardArt.isShown(wardId))))
	local shown = waitUntil(45, function()
		return UptownArt.isReady() and WardArt.isShown(wardId)
	end)
	report:FireServer("measure", "secondsToShowForLate", os.clock() - watched)
	local dress = workspace:FindFirstChild("WardDress")
	local drawn = dress and dress:FindFirstChild(wardId)
	check("W07", "then sees it drawn", shown and drawn ~= nil and #(drawn :: Instance):GetChildren() > 20, `{drawn and #drawn:GetChildren()} meshes`)
	local people, missing = 0, {}
	for _, origin in CollectionService:GetTagged("UptownFolk") do
		if origin:GetAttribute("Ward") == wardId then
			people += 1
			if origin.Parent == nil or #origin.Parent:GetChildren() < 3 then
				table.insert(missing, tostring(origin.Parent))
			end
		end
	end
	check("W07", "and its people", #missing == 0, `{people} people; missing {table.concat(missing, ", ")}`)
	-- from its farthest corner, back to where one is safe
	local farthest, reach = point, 0
	for _, node in chart.nodes do
		if (node - point).Magnitude > reach then
			farthest, reach = node, (node - point).Magnitude
		end
	end
	place(point + HIP)
	place(farthest + HIP + Vector3.new(0, 0.3, 0))
	local taken = point -- another checkpoint of the ward may be under that corner: it counts for whoever stands on its pad, as in the game
	for _, checkpoint in WorldRegistry.getCheckpoints() do
		if ZoneRules.contains(checkpoint.zone, root().Position) then
			taken = checkpoint.part.Position
		end
	end
	local gap = backToSafety(taken)
	check("W07", `back to safety leads from {math.round(reach)} studs away to the ward's own checkpoint`, gap < 9, string.format("%.0f studs from it", gap))
	-- far away its drawing goes, its floors stay
	ask:InvokeServer("place", Vector3.new(0.5, 3.2, -5))
	task.wait(1.5)
	local gone = waitUntil(4, function()
		return dress == nil or dress:FindFirstChild(wardId) == nil
	end)
	local near = math.huge
	for _, volume in chart.limits do
		local at = volume.cframe:PointToObjectSpace(root().Position)
		near = math.min(near, (at - at:Max(-volume.size / 2):Min(volume.size / 2)).Magnitude)
	end
	check("W08", "far from the ward its drawing is put away", gone or near < 110, string.format("%.0f studs away", near))
	local solids = #workspace.UptownWards[wardId].Solid:GetChildren()
	check("W08", "but its floors, rings and counters stay", solids > 50 and Terminals.getPart(next(ward.counters) :: string) ~= nil, `{solids} solids`)
	ask:InvokeServer("place", point + HIP)
	local returned = os.clock() -- thrown here from the other end of the city: its drawing may have to be sent again, at a steady pace
	check("W08", "and it is drawn again for whoever returns", waitUntil(12, function()
		return dress ~= nil and dress:FindFirstChild(wardId) ~= nil and WardArt.isShown(wardId)
	end), "")
	waitUntil(40, function()
		return WardArt.isShown(wardId)
	end)
	report:FireServer("measure", "secondsToShowAgain", os.clock() - returned)
	report:FireServer("done", "route")
end

root()
while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole")
while not SyncGate.isOpen() or Courier.getSnapshot() == nil do
	task.wait()
end
if role ~= "LATE" then
	report:FireServer("done", "ready")
	while folder:GetAttribute("Started") == nil do
		task.wait()
	end
	task.wait(0.5)
end
local part = if folder:GetAttribute("Links") then links elseif folder:GetAttribute("Cycle") then cycle elseif folder:GetAttribute("Routes") then routes elseif folder:GetAttribute("Journey") then journey elseif folder:GetAttribute("Touring") then tour elseif role == "COURIER" then courier elseif role == "WANDERER" then wanderer else late
local ok, message = xpcall(part, debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
	report:FireServer("done", "route")
end
stop()

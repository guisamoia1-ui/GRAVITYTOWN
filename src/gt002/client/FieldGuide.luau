--!strict
-- FieldGuide: what the work in the field asks of this courier now, from the state the server sent and where the avatar is.
-- Everything it says is one of three things: a place to go to, what the action button does here, and a small panel with at
-- most two answers. It decides nothing; the server checks each request again.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local FieldConfig = require(GravityTown:WaitForChild("FieldConfig"))
local FieldMotion = require(GravityTown:WaitForChild("FieldMotion"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local Spots = require(GravityTown:WaitForChild("Spots"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))

export type Lead = {
	target: string,
	point: Vector3?,
	pointKey: string,
	titleKey: string,
	hintKey: string,
	words: { [string]: string }?,
	direct: boolean?, -- straight there, not along the streets
	soft: boolean?, -- only a suggestion: gives way to a place on the map and to an errand
}
export type Request = { action: string, id: string }
export type Button = { key: string, action: string, id: string }
export type Panel = { title: string, line: string, till: number?, yes: Button?, no: Button? }
export type Tools = { shieldReadyAt: number, tetherReadyAt: number }
export type Advice = {
	lead: Lead?,
	prompt: Request?,
	weak: boolean, -- the prompt gives way to a counter's board
	panel: Panel?,
	tools: Tools?,
}

local HAND = FieldConfig.HAND_STUDS
local LIFT = FieldConfig.Lift

local FieldGuide = {}

local function text(key: string, words: { [string]: string }?): string
	return UptownStrings.get(key, words)
end

local function nearestOf(ids: { string }, position: Vector3): (string?, Vector3?)
	local best, point, far = nil :: string?, nil :: Vector3?, math.huge
	for _, id in ids do
		local place = Spots.get(id)
		if place and (place - position).Magnitude < far then
			best, point, far = id, place, (place - position).Magnitude
		end
	end
	return best, point
end

local function crew(state: any, position: Vector3, advice: Advice)
	local names = { name = state.partner or "", count = tostring(state.post), total = tostring(#FieldConfig.Crew.Posts), drops = tostring(state.drops) }
	if state.state == "INVITED" then
		advice.panel = {
			title = text("field.crew.waiting"),
			line = text("field.crew.waiting.about"),
			till = state.till,
			yes = { key = "button.alone", action = "CREW_ALONE", id = "" },
			no = { key = "button.cancel", action = "CREW_LEAVE", id = "" },
		}
		advice.lead = { target = "spot/GREAT_BAY", point = Spots.get("GREAT_BAY"), pointKey = "spot.GREAT_BAY", titleKey = "crew.title", hintKey = "field.crew.waiting.about" }
		return
	end
	advice.panel = {
		title = text("crew.title"),
		line = text(`crew.role.{state.role}`, names) .. "\n" .. text("crew.progress", names),
		till = state.till,
		no = { key = "button.leave", action = "CREW_LEAVE", id = "" },
	}
	local carries = state.role ~= "STEADY"
	if state.state == "LOOSE" then
		advice.lead = { target = `rest/{state.post}`, point = state.rest, pointKey = "spot.great", titleKey = if carries then "crew.take" else "crew.follow", hintKey = if carries then "crew.take.hint" else "crew.follow.hint", words = names }
		if carries and Spots.isAt(position, state.rest, HAND) then
			advice.prompt = { action = "CREW_TAKE", id = "" }
		end
		return
	end
	if state.posts == nil then
		local part = Terminals.getPart(FieldConfig.Crew.End)
		advice.lead = { target = FieldConfig.Crew.End, point = if part then part.Position else nil, pointKey = `terminal.{FieldConfig.Crew.End}`, titleKey = "crew.deliver", hintKey = if carries then "crew.deliver.hint" else "crew.follow.hint", words = names }
		if carries and Terminals.at(position) == FieldConfig.Crew.End then
			advice.prompt = { action = "CREW_DELIVER", id = "" }
		end
		return
	end
	local id, point = nearestOf(state.posts, position)
	if id == nil then
		return
	end
	local holds = state.role ~= "CARRIER"
	local hint = if state.heldTill then "crew.hold.now" elseif state.role == "ALONE" then "crew.hold.alone" elseif holds then "crew.hold.hint" else "crew.carry.hint"
	advice.lead = { target = `spot/{id}`, point = point, pointKey = `spot.{id}`, titleKey = "crew.post", hintKey = hint, words = names }
	if holds and state.heldTill == nil and Spots.isAt(position, point, HAND) then
		advice.prompt = { action = "CREW_HOLD", id = id }
	end
end

-- Where somebody is who may be too far away to be here: the server writes it down while it matters.
local function whereabouts(userId: number): Vector3?
	local player = Players:GetPlayerByUserId(userId)
	local root = if player and player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root.Position
	end
	local at = if player then player:GetAttribute("FieldAt") else nil
	return if typeof(at) == "Vector3" then at else nil
end

local function helping(state: any, position: Vector3, advice: Advice)
	local words = { name = state.owner, cargo = text(`contract.{state.templateId}`) }
	advice.panel = {
		title = text("rescue.title", words),
		line = text(if state.carried then "rescue.bring.hint" else "rescue.find.hint", words),
		till = state.till,
		no = { key = "button.leave", action = "RESCUE_LEAVE", id = state.id },
	}
	if not state.carried then
		advice.lead = { target = `lost/{state.id}`, point = state.point, pointKey = "spot.lost", titleKey = "rescue.find", hintKey = "rescue.find.hint", words = words }
		if Spots.isAt(position, state.point, HAND) then
			advice.prompt = { action = "RESCUE_TAKE", id = state.id }
		end
		return
	end
	local owner = whereabouts(state.ownerId)
	local cell = if owner then `{owner.X // 12},{owner.Y // 12},{owner.Z // 12}` else "?"
	advice.lead = { target = `owner/{cell}`, point = owner, pointKey = "spot.owner", titleKey = "rescue.bring", hintKey = "rescue.bring.hint", words = words }
	if owner and (owner - position).Magnitude <= HAND then
		advice.prompt = { action = "RESCUE_HAND", id = state.id }
	end
end

local function lost(state: any, position: Vector3, advice: Advice)
	local words = { name = state.helper or "", cargo = text(`contract.{state.templateId}`) }
	if state.helper then
		advice.panel = { title = text("rescue.coming", words), line = text("rescue.wait.hint", words), till = state.till, no = { key = "button.give_up", action = "RESCUE_LEAVE", id = state.id } }
		return
	end
	advice.panel = {
		title = text("rescue.lost", words),
		line = text("rescue.lost.about", words),
		till = state.till,
		yes = { key = "button.ask", action = "RESCUE_ASK", id = state.id },
		no = { key = "button.give_up", action = "RESCUE_LEAVE", id = state.id },
	}
	if Spots.isAt(position, state.point, HAND) then
		advice.prompt = { action = "RESCUE_FETCH", id = state.id }
		advice.weak = true
	end
end

local function yard(state: any, position: Vector3, advice: Advice)
	advice.tools = { shieldReadyAt = state.shieldReadyAt, tetherReadyAt = state.tetherReadyAt }
	if state.closed then
		return
	end
	local words = { count = tostring(state.crates), total = tostring(FieldConfig.Yard.Crates) }
	advice.panel = { title = text("yard.title"), line = text(if state.load then "yard.bring.hint" elseif state.pays then "yard.take.hint" else "yard.take.unpaid", words) }
	if state.load == "CRATE" then
		local point = Spots.get("STAND_NEUTRAL")
		advice.lead = { target = "spot/STAND_NEUTRAL", point = point, pointKey = "spot.STAND_NEUTRAL", titleKey = "yard.bring", hintKey = "yard.bring.hint", words = words }
		if Spots.isAt(position, point, HAND) then
			advice.prompt = { action = "YARD_DROP", id = "" }
		end
		return
	end
	local id, point = nearestOf(FieldConfig.Yard.Racks, position)
	if id and state.crates > 0 then
		advice.lead = { target = `spot/{id}`, point = point, pointKey = "spot.rack", titleKey = "yard.take", hintKey = "yard.take.hint", words = words }
	end
	if id and Spots.isAt(position, point, HAND) then
		advice.prompt = { action = "YARD_TAKE", id = id }
	end
end

-- The loose page that is nearest, wherever gravity has it now.
local function nearestPage(position: Vector3): (BasePart?, Vector3?)
	local now = DisplayClock.now()
	local clock = GravityState.resolve(now)
	local best, point, far = nil :: BasePart?, nil :: Vector3?, math.huge
	for _, page in CollectionService:GetTagged(FieldConfig.PROP_TAG) do
		if page:IsA("BasePart") and page:GetAttribute("Motion") == "PAGE" and page:IsDescendantOf(workspace) then
			local at = FieldMotion.at(page, now, clock).Position
			if (at - position).Magnitude < far then
				best, point, far = page, at, (at - position).Magnitude
			end
		end
	end
	return best, point
end

-- The station a courier does best to go to now: near, waiting for them, and rather one that this phase of gravity helps with.
local AGAINST_STUDS = 26
local function bestStation(open: { [string]: number }, position: Vector3): (string?, Vector3?, boolean)
	local phase, now = GravityState.resolve(DisplayClock.now()).phase, workspace:GetServerTimeNow()
	local best, point, easy, least = nil :: string?, nil :: Vector3?, true, math.huge
	for id, from in open do
		local at, station = Spots.get(id), FieldConfig.Convergence.Stations[id]
		if at and station then
			local helps = FieldConfig.Convergence.Work[station.work].easy
			local against = helps ~= nil and helps ~= phase
			local cost = (at - position).Magnitude + math.max(0, from - now) * 12 + (if against then AGAINST_STUDS else 0)
			if cost < least then
				best, point, easy, least = id, at, not against, cost
			end
		end
	end
	return best, point, easy
end

local function convergence(state: any, position: Vector3, advice: Advice)
	local words = { up = tostring(state.up), down = tostring(state.down), both = tostring(state.up + state.down), needUp = tostring(state.needUp or 0), needDown = tostring(state.needDown or 0), count = tostring(state.count), mine = tostring(state.mine), least = tostring(FieldConfig.Convergence.MinWork) }
	local score = text(if state.mode == "CONTEST" then "cv.score" else "cv.score.together", words)
	local leave = if state.side then { key = "button.leave", action = "OP_LEAVE", id = "" } else nil
	if state.phase == "SIGNUP" then
		local joins = state.side == nil and Spots.isAt(position, Spots.get("YARD_DESK"), HAND + 6)
		advice.panel = {
			title = text("cv.signup"),
			line = text(if state.side then "cv.signup.in" else "cv.signup.about", words) .. (if state.pays then "" else " " .. text("op.signup.unpaid")),
			till = state.till,
			yes = if joins then { key = "button.join", action = "OP_JOIN", id = "" } else nil,
			no = leave,
		}
		return
	elseif state.phase ~= "ACTIVE" then
		advice.panel = { title = text("cv.title"), line = if state.phase == "RESULT" then text(`cv.result.{state.winner or "NOBODY"}`, words) .. "\n" .. score else text("op.reset"), till = state.till }
		return
	end
	advice.panel = { title = text("cv.title"), line = score .. "\n" .. text("op.watching"), till = state.till, no = leave }
	if state.side == nil then
		return
	end
	if state.heldTill then
		local work = FieldConfig.Convergence.Stations[state.station].work
		advice.panel.line = score .. "\n" .. text(`cv.hold.{work}.{state.side}`)
		advice.lead = { target = `spot/{state.station}`, point = Spots.get(state.station) or position, pointKey = `spot.{work}`, titleKey = `cv.{work}.{state.side}`, hintKey = `cv.hold.{work}.{state.side}`, words = words }
		return
	end
	local id, point, easy = bestStation(state.open or {}, position)
	if id == nil or point == nil then
		advice.panel.line = score .. "\n" .. text("cv.wait")
		return
	end
	local work = FieldConfig.Convergence.Stations[id].work
	local hint = if easy then `cv.{work}.hint` else `cv.{work}.against`
	advice.panel.line = score .. "\n" .. text(hint)
	advice.lead = { target = `spot/{id}`, point = point, pointKey = `spot.{work}`, titleKey = `cv.{work}.{state.side}`, hintKey = hint, words = words }
	-- Whatever is in reach may be worked at, not only the one that was suggested.
	for other, from in state.open do
		if Spots.isAt(position, Spots.get(other), HAND) and from <= workspace:GetServerTimeNow() then
			advice.prompt = { action = "OP_WORK", id = other }
		end
	end
end

local function operation(state: any, load: string?, position: Vector3, advice: Advice)
	if state.kind == "CONVERGENCE" then
		return convergence(state, position, advice)
	end
	local words = { up = tostring(state.up), down = tostring(state.down), both = tostring(state.up + state.down), target = tostring(state.target), mine = tostring(state.mine), count = tostring(state.count) }
	local score = text(if state.mode == "CONTEST" then "op.score" else "op.score.together", words)
	local leave = if state.side then { key = "button.leave", action = "OP_LEAVE", id = "" } else nil
	if state.phase == "SIGNUP" then
		local joins = state.side == nil and Spots.isAt(position, Spots.get("YARD_DESK"), HAND + 6)
		advice.panel = {
			title = text("op.signup"),
			line = text(if state.side then "op.signup.in" else "op.signup.about", words) .. (if state.pays then "" else " " .. text("op.signup.unpaid")),
			till = state.till,
			yes = if joins then { key = "button.join", action = "OP_JOIN", id = "" } else nil,
			no = leave,
		}
		return
	elseif state.phase ~= "ACTIVE" then
		advice.panel = { title = text("op.title"), line = if state.phase == "RESULT" then text(`op.result.{state.winner or "NOBODY"}`, words) .. "\n" .. score else text("op.reset"), till = state.till }
		return
	end
	advice.panel = {
		title = text("op.title"),
		line = score .. "\n" .. text(if state.side == nil then "op.watching" elseif state.heldTill then "op.hold" elseif load == "PAGE" then "op.bring.hint" else "op.find.hint", words),
		till = state.till,
		no = leave,
	}
	if state.side == nil then
		return
	end
	if load == "PAGE" then
		local id = FieldConfig.Operation.Stands[state.side]
		local point = Spots.get(id)
		advice.lead = { target = `spot/{id}`, point = point, pointKey = `spot.{id}`, titleKey = "op.bring", hintKey = "op.bring.hint", words = words }
		if state.heldTill == nil and Spots.isAt(position, point, HAND) then
			advice.prompt = { action = "OP_BRING", id = "" }
		end
		return
	end
	local page, point = nearestPage(position)
	if page and point then
		advice.lead = { target = `page/{point.X // 4},{point.Z // 4}`, point = point, pointKey = "spot.page", titleKey = "op.find", hintKey = "op.find.hint", words = words }
		if (point - position).Magnitude <= HAND then
			advice.prompt = { action = "OP_TAKE", id = "" }
		end
	end
end

-- The lift says how it stands with the attributes of its car.
local function lift(position: Vector3, advice: Advice)
	for _, car in CollectionService:GetTagged("GravityCarriage") do
		local state, dock = car:GetAttribute("State"), car:GetAttribute("Dock")
		if car:GetAttribute("Id") ~= LIFT.Id or state ~= "DOCKED" then
			continue
		end
		local offset = position - (if dock == "LOW" then LIFT.Low else LIFT.High)
		if math.abs(offset.X) <= LIFT.Half and math.abs(offset.Z) <= LIFT.Half and offset.Y > 0 and offset.Y < 11 then
			advice.prompt = { action = "LIFT_GO", id = "" }
			return
		end
		local other = if dock == "LOW" then "HIGH" else "LOW"
		if Spots.isAt(position, Spots.get(`LIFT_{other}`), LIFT.Button) then
			advice.prompt = { action = "LIFT_CALL", id = other }
		end
	end
end

function FieldGuide.read(snapshot: any, position: Vector3, ward: string?): Advice?
	local field = snapshot.field
	if field == nil or ward == nil then
		return nil
	end
	local advice: Advice = { weak = false }
	if CityMap.regionOf(ward) == Regions.NEUTRAL then
		lift(position, advice)
	end
	if field.crew then
		crew(field.crew, position, advice)
	elseif field.helping then
		helping(field.helping, position, advice)
	elseif field.invite then
		local words = { name = field.invite.from, ward = if field.invite.words.ward and field.invite.words.ward ~= "" then text(`ward.{field.invite.words.ward}`) else "" }
		advice.panel = {
			title = text(`invite.{field.invite.kind}`, words),
			line = text(`invite.{field.invite.kind}.about`, words),
			till = field.invite.till,
			yes = { key = "button.accept", action = "INVITE_YES", id = field.invite.id },
			no = { key = "button.no", action = "INVITE_NO", id = field.invite.id },
		}
	elseif field.lost and snapshot.contract == nil then
		lost(field.lost, position, advice)
	elseif field.operation then
		operation(field.operation, if field.yard then field.yard.load else nil, position, advice)
		if field.yard then
			advice.tools = { shieldReadyAt = field.yard.shieldReadyAt, tetherReadyAt = field.yard.tetherReadyAt }
		end
	elseif field.yard then
		yard(field.yard, position, advice)
		-- The desk in the lobby calls the operations.
		if snapshot.contract == nil and field.yard.load == nil and Spots.isAt(position, Spots.get("YARD_DESK"), HAND) then
			local both = FieldConfig.Convergence.Enabled
			advice.panel = {
				title = text("op.title"),
				line = text(if both then "op.offer.both" else "op.offer"),
				yes = { key = if both then "button.convergence" else "button.start", action = "OP_JOIN", id = if both then "CONVERGENCE" else "" },
				no = if both then { key = "button.manifest", action = "OP_JOIN", id = "MANIFEST" } else nil,
			}
		end
	elseif snapshot.contract == nil and Spots.isAt(position, Spots.get(FieldConfig.Crew.Start), HAND) then
		advice.panel = {
			title = text("crew.title"),
			line = text("crew.offer"),
			yes = { key = "button.together", action = "CREW_START", id = "TOGETHER" },
			no = { key = "button.alone", action = "CREW_START", id = "ALONE" },
		}
	end
	return advice
end

-- Where work that counts under this name is done, for quests and pages (FieldConfig.Places).
function FieldGuide.placeOf(kind: string): Lead?
	local place = FieldConfig.Places[kind]
	if place == nil or DeliveryConfig.Templates[kind] then
		return nil
	end
	return { target = `spot/{place.spot}`, point = Spots.get(place.spot), pointKey = `spot.{place.spot}`, titleKey = `contract.{kind}`, hintKey = `contract.{kind}.about` }
end

return FieldGuide

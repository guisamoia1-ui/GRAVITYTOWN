--!strict
-- PlayerTraversal: one avatar, one step. Reads state and input, decides the movement state, then applies at
-- most one vertical correction. The Humanoid keeps doing walking, jumping and balance.
--
--   GROUNDED    on a floor with gravity DOWN (a stable zone is always DOWN)
--   FREE        in the air, or pulled UP; with a HoldPoint, on the way over a low rail (VaultRules)
--   ANCHORED    held at an anchor until the player lets go
--   HOOKED      on the cable of the Gravity Hook, on the way to an edge (HookRules)
--   LEDGE       brought over that edge; in UP held there until the player lets go
--   GLIDING     under the trolley of a SkyLine, until it arrives or lets go (SkyLine)
--   RIDING      held at a seat of a carriage until it has arrived (Carriage)
--   RECOVERING  just returned to a checkpoint: held still for a moment, then control comes back

local Players = game:GetService("Players")

local AnchorRules = require(script.Parent.Parent.AnchorRules)
local Carriage = require(script.Parent.Parent.Carriage)
local DashRules = require(script.Parent.Parent.DashRules)
local GravityClock = require(script.Parent.Parent.GravityClock)
local GearStats = require(script.Parent.Parent.GearStats)
local GravityConfig = require(script.Parent.Parent.GravityConfig)
local GravityMotion = require(script.Parent.Parent.GravityMotion)
local GroundRun = require(script.Parent.Parent.GroundRun)
local HookRules = require(script.Parent.Parent.HookRules)
local LocalField = require(script.Parent.Parent.LocalField)
local SideGravity = require(script.Parent.Parent.SideGravity)
local SkyLine = require(script.Parent.Parent.SkyLine)
local VaultRules = require(script.Parent.Parent.VaultRules)
local WorldRegistry = require(script.Parent.Parent.WorldRegistry)
local ZoneRules = require(script.Parent.Parent.ZoneRules)
local HookWorld = require(script.Parent.HookWorld)
local PlayerInput = require(script.Parent.PlayerInput)
local TraversalState = require(script.Parent.TraversalState)

type State = TraversalState.State

local ANCHOR = GravityConfig.Anchor
local MOTION = GravityConfig.Motion
local RECOVERY = GravityConfig.Recovery
local VAULT = GravityConfig.Vault
local AIR_RESYNC_SPEED = 6
local FLAT = Vector3.new(1, 0, 1)
local BLOCKED_SPEED = 4 -- a vault that is slower than this has met something and is over
local FLOOR_REACH, HEAD_ROOM, KNEE = 5, 2.6, 1.2 -- studs: below and above the middle of an avatar, and above its floor
local BODY = Vector3.new(1.8, 1.6, 0.8) -- what must fit through above a rail
local FELT = 0.05 -- seconds after which a dash that meets something is over
local FLOOR_FEEL = 0.6 -- studs beyond the soles in which the floor of a side pull is felt
local LET_GO = 9 -- studs/s with which an avatar leaves the city's floor when the pull is another: standing, the engine holds it

local PlayerTraversal = {}

local function withoutAvatars(): RaycastParams
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	return params
end

-- Clear when the ray reaches the anchor or hits nothing. Avatars never block each other's anchors.
function PlayerTraversal.hasLineOfSight(origin: Vector3, candidate: AnchorRules.Candidate): boolean
	local params = withoutAvatars()
	local hit = workspace:Raycast(origin, candidate.position - origin, params)
	return hit == nil or hit.Instance == candidate.part
end

-- `range` is that of the avatar who asks (GearStats).
function PlayerTraversal.findAnchor(origin: Vector3, range: number?): (AnchorRules.Candidate?, AnchorRules.RejectReason?)
	return AnchorRules.select(origin, WorldRegistry.getAnchorsNear(origin), range or ANCHOR.Range, PlayerTraversal.hasLineOfSight)
end

local function release(state: State, now: number, cooldown: number)
	state.State = "FREE"
	state.AnchorId = ""
	state.HoldPoint = Vector3.zero
	state.AirVelocity = Vector3.zero
	state.SeekUntil = 0
	state.AnchorReadyAt = now + cooldown
end

-- The half of the city that is this player's own, written by the server (Arrival); nil in a world without sides.
local function sideOf(player: Player): string?
	local side = player:GetAttribute("Side")
	return if type(side) == "string" then side else nil
end

local function startRecovery(state: State, root: BasePart, now: number, cooldown: number, side: string?)
	local checkpoint = WorldRegistry.resolveCheckpoint(state.CheckpointId, side)
	if checkpoint == nil then
		return -- no checkpoint in the world: the engine's fall limit and respawn are the last resort
	end
	release(state, now, cooldown)
	state.State = "RECOVERING"
	state.RecoverUntil = now + RECOVERY.HoldSeconds
	state.RecoverReadyAt = now + RECOVERY.CooldownSeconds
	state.RecoverCount += 1
	-- Keep the facing direction, so the camera and the controls still agree after the move.
	local _, yaw = root.CFrame:ToOrientation()
	local pad = checkpoint.part
	root.CFrame = CFrame.new(pad.Position + Vector3.new(0, pad.Size.Y / 2 + 3.5, 0)) * CFrame.Angles(0, yaw, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

local function updateCheckpoint(state: State, position: Vector3)
	local best, least = nil :: string?, math.huge
	for _, checkpoint in WorldRegistry.getCheckpointsNear(position) do
		if ZoneRules.contains(checkpoint.zone, position) then
			local far = (checkpoint.zone.cframe.Position - position).Magnitude
			if far < least then
				best, least = checkpoint.id, far
			end
		end
	end
	if best and best ~= state.CheckpointId then
		state.CheckpointId = best
	end
end

local function updateAnchoring(state: State, position: Vector3, pressed: boolean, now: number, stats: GearStats.Stats)
	if state.State == "ANCHORED" then
		local anchor = WorldRegistry.getAnchor(state.AnchorId)
		local lost = anchor == nil or (anchor.position - position).Magnitude > ANCHOR.BreakDistance
		if pressed or lost then
			release(state, now, stats.AnchorCooldown)
		end
		return
	end

	if pressed and now >= state.AnchorReadyAt then
		state.SeekUntil = now + ANCHOR.SeekSeconds
	end
	if state.SeekUntil == 0 then
		return
	end

	local anchor, reason = PlayerTraversal.findAnchor(position, stats.AnchorRange)
	if anchor then
		state.State = "ANCHORED"
		state.AnchorId = anchor.id
		state.HoldPoint = AnchorRules.holdPoint(position, anchor.position, ANCHOR.HoldDistance)
		state.SeekUntil = 0
	elseif now >= state.SeekUntil then
		state.SeekUntil = 0
		state.AnchorReadyAt = now + stats.AnchorCooldown
		state.RejectReason = reason or "NO_TARGET"
		state.RejectAt = now
	end
end

-- Air steering with limited acceleration. The Humanoid alone would jump to full speed almost at once. It still
-- pulls towards the stick inside each step (measured: up to 3.4 studs/s right after a reversal). That does not
-- build up, because the next step continues from AirVelocity and not from the pulled speed.
-- A take-off from a fast run keeps its speed and loses the excess over AirSpeed slowly (RunConfig.AirBleed).
local function steerInAir(state: State, humanoid: Humanoid, root: BasePart, deltaTime: number, stats: GearStats.Stats, run: GravityConfig.RunConfig?)
	local velocity = root.AssemblyLinearVelocity
	local actual = velocity * FLAT
	-- After a take-off or a collision, continue from the real speed.
	local current = if (actual - state.AirVelocity).Magnitude > AIR_RESYNC_SPEED then actual else state.AirVelocity
	local wanted = GravityMotion.airWanted(current, humanoid.MoveDirection * FLAT, stats.AirSpeed, if run then run.AirBleed else nil, deltaTime)
	local acceleration = GravityMotion.airAcceleration(MOTION.AirAcceleration, stats.AirControl, stats.CargoControl)
	local steered = GravityMotion.approach(current, wanted, acceleration * deltaTime)
	state.AirVelocity = steered
	humanoid.WalkSpeed = steered.Magnitude
	root.AssemblyLinearVelocity = Vector3.new(steered.X, velocity.Y, steered.Z)
end

-- Running on a floor (GroundRun). Without a profile it is build S: one speed, at once.
local function run(state: State, humanoid: Humanoid, root: BasePart, deltaTime: number, stats: GearStats.Stats, config: GravityConfig.RunConfig?)
	if config == nil then
		state.AirVelocity = Vector3.zero
		humanoid.WalkSpeed = MOTION.WalkSpeed
		return
	end
	local stick = humanoid.MoveDirection
	state.AirVelocity = GroundRun.step(state.AirVelocity, root.AssemblyLinearVelocity, stick, stats.CargoControl, deltaTime, config)
	humanoid.WalkSpeed = GroundRun.walkSpeed(state.AirVelocity, stick, config)
end

-- Does this run go over a rail now? The rail is a marked part and the height is measured; then there must be nothing
-- between the avatar and the rail, room for a body above it, and a floor at about the same height behind it, inside the
-- world of this player. Otherwise the rail is what it always is: something one runs against.
local function startVault(state: State, root: BasePart, side: string?): boolean
	local velocity = state.AirVelocity
	if not VAULT.Enabled or velocity.Magnitude < VAULT.MinSpeed or (root.AssemblyLinearVelocity * FLAT).Magnitude < VAULT.MinSpeed then
		return false
	end
	local position, params = root.Position, nil :: RaycastParams?
	local floor: number? = nil
	for _, rail in WorldRegistry.getVaultsNear(position) do
		if not VaultRules.isNear(rail, position, VAULT) then
			continue
		end
		if params == nil then
			params = withoutAvatars()
			params.RespectCanCollide = true
			local under = workspace:Raycast(position, Vector3.new(0, -FLOOR_REACH, 0), params)
			if under == nil then
				return false
			end
			floor = under.Position.Y
		end
		local crossing = VaultRules.cross(rail, position, velocity, floor :: number, root.Size.Y / 2, VAULT)
		if crossing == nil then
			continue
		end
		local lift = Vector3.new(0, crossing.over.Y - position.Y, 0)
		local low = workspace:Raycast(Vector3.new(position.X, (floor :: number) + KNEE, position.Z), crossing.direction * (crossing.gap + 1), params)
		local behind = workspace:Raycast(crossing.landing, Vector3.new(0, -FLOOR_REACH - lift.Y, 0), params)
		local step = if behind and behind.Normal.Y > 0.9 then behind.Position.Y - (floor :: number) else math.huge
		if
			(low == nil or low.Instance == rail.part)
			and workspace:Raycast(position, lift + Vector3.new(0, HEAD_ROOM, 0), params) == nil
			and workspace:Blockcast(CFrame.lookAlong(position + lift, crossing.direction), BODY, crossing.landing - position - lift, params) == nil
			and step >= -VAULT.MaxDrop
			and step <= VAULT.MaxRise
			and not WorldRegistry.isOutside(crossing.landing, side)
		then
			state.HoldPoint = crossing.over
			return true
		end
	end
	return false
end

-- One step over the rail. False when it is over: behind the rail, or stopped by something that came in the way.
local function vault(state: State, humanoid: Humanoid, root: BasePart, deltaTime: number, begins: boolean): boolean
	local velocity = VaultRules.velocity(root.Position, state.HoldPoint, state.AirVelocity, deltaTime, workspace.Gravity, VAULT)
	if velocity == nil or (not begins and (root.AssemblyLinearVelocity * FLAT).Magnitude < BLOCKED_SPEED) then
		state.HoldPoint = VaultRules.wayDown(state.HoldPoint)
		return false
	end
	state.State = "FREE"
	humanoid.WalkSpeed, humanoid.JumpPower = state.AirVelocity.Magnitude, 0
	root.AssemblyLinearVelocity = velocity
	return true
end

-- Out of the hook, with what the momentum may keep.
local function letGo(state: State, root: BasePart, now: number, cooldown: number)
	local kept = HookRules.keep(root.AssemblyLinearVelocity, GravityConfig.Hook)
	release(state, now, cooldown)
	state.AirVelocity = kept * FLAT
	root.AssemblyLinearVelocity = kept
end

-- Fires at what the player looks at. A shot that finds nothing costs a moment too: holding the key down is no search.
local function fire(state: State, player: Player, root: BasePart, now: number, pulledUp: boolean, config: GravityConfig.HookConfig): HookRules.Refusal?
	local target, reason = HookWorld.find(root.Position, player:GetCameraState().CFrame, pulledUp, sideOf(player), config)
	if target == nil then
		state.AnchorReadyAt = now + config.CooldownSeconds
		return reason
	end
	state.State = "HOOKED"
	state.AnchorId = target.line or ""
	state.HoldPoint = target.lip
	state.AirVelocity = target.out * -config.LedgeSpeed
	state.SeekUntil = HookRules.deadline(now, config)
	return nil
end

-- --- SkyLines ---------------------------------------------------------------------------------------------------------------

local function keepRide(state: State, ride: SkyLine.Ride)
	state.State, state.AnchorId = "GLIDING", ride.line.id
	state.HoldPoint = Vector3.new(ride.s, ride.v, ride.code)
	state.SeekUntil = ride.wait
end

-- The ride that an avatar is on, read back from its state; nil when there is no such line.
function PlayerTraversal.rideOf(state: State): SkyLine.Ride?
	local net = WorldRegistry.getLines()
	local line = if net and state.State == "GLIDING" then net.byId[state.AnchorId] else nil
	return if line then { line = line, s = state.HoldPoint.X, v = state.HoldPoint.Y, code = state.HoldPoint.Z, wait = state.SeekUntil } else nil
end

-- The way somebody means on a dock where two lines leave: where their camera looks, as with the hook; without it, their face.
function PlayerTraversal.sight(player: Player, root: BasePart): Vector3
	local _, aim = HookRules.aim(player:GetCameraState().CFrame)
	return aim or root.CFrame.LookVector
end

-- The dock where a press of the key that latches on begins a ride now, or nil and whether that is because its line is closed.
function PlayerTraversal.findDock(position: Vector3, look: Vector3?): (SkyLine.Node?, boolean)
	local config, net = GravityConfig.line(), WorldRegistry.getLines()
	local dock = if config and net then SkyLine.dockAt(net, position, config) else nil
	if dock == nil or #dock.lines == 0 then
		return nil, false
	end
	local closed = WorldRegistry.isLineClosed(SkyLine.lineOf(dock, look).id)
	return if closed then nil else dock, closed
end

-- Off the line, with what the momentum may keep.
local function dropOff(state: State, root: BasePart, now: number, cooldown: number, config: GravityConfig.LineConfig)
	local kept = SkyLine.keep(root.AssemblyLinearVelocity, config)
	release(state, now, cooldown)
	state.AirVelocity = kept * FLAT
	root.AssemblyLinearVelocity = kept
end

-- One step under a trolley. False when it is over; then the step goes on as for any loose avatar. The body follows its place
-- on the cable by velocity alone: what stands in the way stops it, and then it lets go.
local function glide(state: State, humanoid: Humanoid, root: BasePart, now: number, deltaTime: number, stats: GearStats.Stats, config: GravityConfig.LineConfig): boolean
	local ride = PlayerTraversal.rideOf(state)
	if ride == nil then
		dropOff(state, root, now, config.CooldownSeconds, config)
		return false
	end
	local hang = Vector3.new(0, config.Hang, 0)
	local position = root.Position
	local behind = (SkyLine.place(ride.line, ride.s, ride.code, config) - hang - position).Magnitude
	local clipping = math.abs(ride.v) < 1 and now < ride.wait
	if behind > config.BreakStuds and not clipping then
		dropOff(state, root, now, config.CooldownSeconds, config)
		state.RejectReason, state.RejectAt = "LINE_BLOCKED", now
		return false
	elseif clipping and behind < config.ClipStuds then
		ride.wait = now -- it hangs
	end
	local arrived: SkyLine.Node? = nil
	if behind < (if clipping then config.ClipSlack else config.BreakStuds) then
		local load = 1 - (1 - math.clamp(stats.CargoControl, 0, 1)) * config.LoadShare
		arrived = SkyLine.advance(ride, humanoid.MoveDirection * FLAT, load, WorldRegistry.isLineClosed, now, deltaTime, config)
	end
	humanoid.WalkSpeed, humanoid.JumpPower = 0, 0
	local point = SkyLine.place(ride.line, ride.s, ride.code, config) - hang
	local wanted = (point - position) / deltaTime
	local most = math.abs(ride.v) + config.ClipSpeed
	if wanted.Magnitude > most then
		wanted = wanted.Unit * most
	end
	if arrived then -- down on the platform, and the run goes on
		release(state, now, config.CooldownSeconds)
		local _, way = SkyLine.sample(ride.line, ride.s)
		root.AssemblyLinearVelocity = (way * FLAT).Unit * (if ride.v < 0 then -config.EndSpeed else config.EndSpeed)
		state.AirVelocity = root.AssemblyLinearVelocity
		return false
	end
	if wanted.Y > 0.5 and humanoid.FloorMaterial ~= Enum.Material.Air then
		wanted = Vector3.new(wanted.X, math.max(wanted.Y, LET_GO), wanted.Z) -- off the platform
	end
	keepRide(state, ride)
	state.AirVelocity = wanted * FLAT
	root.AssemblyLinearVelocity = wanted + Vector3.new(0, workspace.Gravity * deltaTime * 0.5, 0)
	return true
end

-- One step on the hook. False when it is over; then the step goes on as for any loose avatar.
local function onCable(state: State, humanoid: Humanoid, root: BasePart, now: number, deltaTime: number, pulledUp: boolean, stats: GearStats.Stats, config: GravityConfig.HookConfig): boolean
	local position, velocity = root.Position, root.AssemblyLinearVelocity
	local balance = Vector3.new(0, workspace.Gravity * deltaTime * 0.5, 0) -- against the engine's own gravity (GravityMotion.holdVelocity)
	humanoid.WalkSpeed, humanoid.JumpPower = 0, 0

	if state.State == "HOOKED" then
		if HookRules.isCast(now, state.SeekUntil, config) then -- the hook flies; whoever runs goes on running
			humanoid.WalkSpeed = (velocity * FLAT).Magnitude
			root.AssemblyLinearVelocity = velocity * FLAT + balance
			return true
		end
		if not HookRules.hasArrived(position, state.HoldPoint, config) then
			local pulled = now - (state.SeekUntil - config.MaxSeconds)
			if now >= state.SeekUntil or (pulled > config.StallSeconds and velocity.Magnitude < config.StallSpeed) then
				letGo(state, root, now, config.CooldownSeconds)
				state.RejectReason, state.RejectAt = "HOOK_WALL", now
				return false
			end
			local wanted = HookRules.pull(position, velocity, state.HoldPoint, HookRules.speed(stats.CargoControl, config), deltaTime, config)
			if not pulledUp and humanoid.FloorMaterial ~= Enum.Material.Air then
				wanted = Vector3.new(wanted.X, math.max(wanted.Y, LET_GO), wanted.Z) -- feet on a floor hold on to it: a flat cable never got them off
			end
			root.AssemblyLinearVelocity = wanted + balance
			return true
		end
		if state.AnchorId ~= "" then -- it was the ring of a SkyLine: the trolley takes over
			local net, lines = WorldRegistry.getLines(), GravityConfig.line()
			local line = if net then net.byId[state.AnchorId] else nil
			if line == nil or lines == nil then
				letGo(state, root, now, config.CooldownSeconds)
				return false
			end
			local s = SkyLine.nearest(line, state.HoldPoint + Vector3.new(0, lines.Hang, 0))
			local push = humanoid.MoveDirection * FLAT -- the stick says which way; without it the trolley goes on with the pull
			keepRide(state, SkyLine.catch(line, s, velocity, if push.Magnitude > 0.1 then push else state.AirVelocity, now, lines))
			return glide(state, humanoid, root, now, deltaTime, stats, lines)
		end
		local landing = HookWorld.landing(state.HoldPoint, state.AirVelocity.Unit, config)
		if landing == nil then -- the edge is gone
			letGo(state, root, now, config.CooldownSeconds)
			return false
		end
		state.State, state.HoldPoint, state.SeekUntil = "LEDGE", landing, now + config.LedgeSeconds
	end

	local wanted, there = HookRules.ledge(position, state.HoldPoint, deltaTime, config)
	if (state.HoldPoint - position).Magnitude > config.BreakStuds then
		letGo(state, root, now, config.CooldownSeconds)
		return false
	elseif not pulledUp and (there or now >= state.SeekUntil) then
		local inwards = state.AirVelocity
		release(state, now, config.ChainSeconds)
		if humanoid.MoveDirection:Dot(inwards) > 0 then
			state.AirVelocity = inwards -- the run goes on
		end
		return false
	end
	root.AssemblyLinearVelocity = if there
		then GravityMotion.holdVelocity(position, state.HoldPoint, deltaTime, workspace.Gravity, ANCHOR)
		else wanted + balance
	return true
end

-- Begins a dash along `way`. Whatever held the avatar lets go of it.
local function startDash(state: State, way: Vector3, now: number, config: GravityConfig.DashConfig, grounded: boolean)
	state.DashWay = way
	state.DashUntil = now + config.Seconds
	state.DashReadyAt = now + config.CooldownSeconds
	state.DashSpent = if grounded then 0 else 1
	state.HoldPoint, state.AnchorId, state.SeekUntil = Vector3.zero, "", 0
end

local function endDash(state: State, now: number, speed: number, config: GravityConfig.DashConfig)
	state.DashUntil = math.min(state.DashUntil, now)
	state.AirVelocity = state.DashWay * math.min(speed, config.KeepSpeed)
end

-- One step of a dash in the city's pull. False when it is over; then the step goes on as for any loose avatar.
local function dash(state: State, humanoid: Humanoid, root: BasePart, now: number, deltaTime: number, stats: GearStats.Stats, config: GravityConfig.DashConfig): boolean
	local since = now - (state.DashUntil - config.Seconds)
	local real = root.AssemblyLinearVelocity:Dot(state.DashWay)
	if now >= state.DashUntil or (since > FELT and real < config.BlockedSpeed) then
		endDash(state, now, math.max(real, 0), config)
		return false
	end
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
	local speed = DashRules.speed(since, grounded, stats.CargoControl, config)
	state.State = if grounded then "GROUNDED" else "FREE"
	state.AirVelocity = state.DashWay * speed
	humanoid.WalkSpeed, humanoid.JumpPower = speed, MOTION.JumpPower
	local vertical = if grounded then root.AssemblyLinearVelocity.Y else config.Rise + workspace.Gravity * deltaTime * 0.5
	root.AssemblyLinearVelocity = Vector3.new(state.AirVelocity.X, vertical, state.AirVelocity.Z)
	return true
end

-- One step in a field whose pull may be any direction. It is the only pull on this avatar: the engine's own is balanced.
local function inVectorField(state: State, player: Player, humanoid: Humanoid, root: BasePart, field: LocalField.Field, now: number, deltaTime: number, stats: GearStats.Stats, dashPressed: boolean)
	local pull, position, velocity = field.pull, root.Position, root.AssemblyLinearVelocity
	local params = withoutAvatars()
	params.RespectCanCollide = true
	local reach = SideGravity.STAND + FLOOR_FEEL + math.max(velocity:Dot(pull), 0) * deltaTime * 1.5
	local floor = workspace:Raycast(position, pull * reach, params)
	local gap = if floor then (floor.Position - position).Magnitude else nil
	local camera = player:GetCameraState().CFrame
	local wish = SideGravity.steer(camera, humanoid.MoveDirection, pull)
	local balance = Vector3.new(0, workspace.Gravity * deltaTime * 0.5, 0)
	humanoid.WalkSpeed, humanoid.JumpPower = 0, 0
	state.HoldPoint, state.AnchorId, state.SeekUntil = Vector3.zero, "", 0
	state.State = if gap then "GROUNDED" else "FREE"
	if gap then
		state.DashSpent = 0
	end

	local config = GravityConfig.dash()
	if config and dashPressed then
		local refusal = DashRules.refusal(now, state.DashReadyAt, state.DashSpent == 1, gap ~= nil)
		if refusal then
			state.RejectReason, state.RejectAt = refusal, now
		else
			local ahead = SideGravity.axes(camera, pull)
			startDash(state, if wish.Magnitude > 0.15 then wish.Unit else ahead, now, config, gap ~= nil)
		end
	end
	if config and now < state.DashUntil then
		local since = now - (state.DashUntil - config.Seconds)
		if since <= FELT or velocity:Dot(state.DashWay) >= config.BlockedSpeed then
			local along = if gap then 0 else math.max(velocity:Dot(pull), 0) * 0.6
			root.AssemblyLinearVelocity = state.DashWay * DashRules.speed(since, gap ~= nil, 1, config) + pull * along + balance
			return
		end
		state.DashUntil = now
	end
	-- As in steerInAir: the humanoid brakes a little inside every step, so the last wish counts and not what is left of it.
	-- What is read here has fallen for one step since `wanted + balance` was written.
	local current = velocity + balance
	if (current * FLAT - state.AirVelocity * FLAT).Magnitude <= AIR_RESYNC_SPEED then
		current = Vector3.new(state.AirVelocity.X, current.Y, state.AirVelocity.Z)
	end
	local ramp = GravityMotion.ramp(field.elapsed, MOTION.TransitionRampSeconds)
	local acceleration = GravityMotion.airAcceleration(MOTION.AirAcceleration, stats.AirControl, stats.CargoControl)
	local wanted = SideGravity.velocity(current, pull, wish, gap, ramp, deltaTime, stats.AirSpeed, acceleration, stats.RiseSpeedCap, MOTION, GravityConfig.run())
	if pull.Y > -0.5 and humanoid.FloorMaterial ~= Enum.Material.Air then
		wanted = Vector3.new(wanted.X, math.max(wanted.Y, LET_GO), wanted.Z)
	end
	state.AirVelocity = wanted * FLAT
	humanoid.WalkSpeed = state.AirVelocity.Magnitude
	root.AssemblyLinearVelocity = wanted + balance
end

-- Whether the orbit stabilizer holds this avatar now: for a breath after a dash in the open air, once for every flight. How
-- long is an attribute of the player that only the server writes; without it there is none.
local function isHeldInOrbit(state: State, player: Player, now: number): boolean
	local seconds = player:GetAttribute("Stabilizer")
	return type(seconds) == "number" and state.DashSpent == 1 and now >= state.DashUntil and now < state.DashUntil + seconds
end

local function applyVertical(root: BasePart, target: number, deltaTime: number)
	local impulse = GravityMotion.verticalImpulse(
		root.AssemblyMass,
		root.AssemblyLinearVelocity.Y,
		target,
		deltaTime,
		workspace.Gravity
	)
	root:ApplyImpulse(Vector3.new(0, impulse, 0))
end

function PlayerTraversal.step(
	player: Player,
	humanoid: Humanoid,
	root: BasePart,
	clock: GravityClock.Resolved,
	now: number,
	deltaTime: number
)
	if humanoid.Health <= 0 then
		return -- a dead avatar gets no forces; its replacement starts with fresh state
	end

	local state = TraversalState.read(root)
	local stats = GearStats.read(root)

	local held = PlayerInput.heldBits(player)
	local function pressed(action: string): boolean
		local bit = PlayerInput.BITS[action]
		if not bit32.btest(held, bit) or bit32.btest(state.Held, bit) then
			return false
		end
		PlayerInput.confirm(player, action)
		return true
	end
	local anchorPressed = pressed(PlayerInput.ANCHOR_ACTION)
	local recoverPressed = pressed(PlayerInput.RECOVER_ACTION)
	local hookPressed = pressed(PlayerInput.HOOK_ACTION)
	local dashPressed = pressed(PlayerInput.DASH_ACTION)
	local jumpPressed = bit32.btest(held, PlayerInput.JUMP_BIT) and not bit32.btest(state.Held, PlayerInput.JUMP_BIT)
	state.Held = held
	if hookPressed and not PlayerInput.isAllowed(player, PlayerInput.HOOK_ACTION) then
		hookPressed = false
		state.RejectReason, state.RejectAt = "HOOK_LOCKED", now
	end
	if dashPressed and not PlayerInput.isAllowed(player, PlayerInput.DASH_ACTION) then
		dashPressed = false
		state.RejectReason, state.RejectAt = "DASH_LOCKED", now
	end

	-- 1. Recovery comes first: no other state may keep an avatar outside the world.
	if state.State ~= "RECOVERING" then
		local side = sideOf(player)
		local outside = WorldRegistry.isOutside(root.Position, side)
		if outside or (recoverPressed and now >= state.RecoverReadyAt) then
			startRecovery(state, root, now, stats.AnchorCooldown, side)
		end
	end
	if state.State == "RECOVERING" then
		if now < state.RecoverUntil then
			humanoid.WalkSpeed, humanoid.JumpPower = 0, 0
			TraversalState.write(root, state)
			return -- the checkpoint is inside a stable zone, so normal gravity settles the avatar
		end
		state.State = "FREE"
	end

	-- 2. A ride. Only the server gives a seat, and it ends by itself.
	local seat = Carriage.seatOf(root, now)
	if seat then
		release(state, now, 0)
		state.State = "RIDING"
		humanoid.WalkSpeed, humanoid.JumpPower = 0, 0
		root.AssemblyLinearVelocity = GravityMotion.holdVelocity(root.Position, seat, deltaTime, workspace.Gravity, ANCHOR)
		TraversalState.write(root, state)
		return
	end

	-- A training field takes the place of the city's pull for this avatar alone.
	local field = LocalField.of(player, now)
	if field and field.kind == "VECTOR" then
		inVectorField(state, player, humanoid, root, field, now, deltaTime, stats, dashPressed)
		TraversalState.write(root, state)
		return
	elseif field then
		clock = LocalField.asClock(field)
	end

	local stable = field == nil and WorldRegistry.isStable(root.Position)
	local pulledUp = clock.phase == "UP" and not stable
	local pace = if field then field.pace else nil -- a field of the flight trial breathes slowly, both ways

	-- The dash. It takes an avatar off a cable, a ledge or an anchor as well.
	local dashConfig = GravityConfig.dash()
	local floored = humanoid.FloorMaterial ~= Enum.Material.Air
	if (floored and not pulledUp and now >= state.DashUntil) or state.State == "ANCHORED" or state.State == "LEDGE" or state.State == "GLIDING" then
		state.DashSpent = 0
	elseif pulledUp and dashConfig and now >= state.DashReadyAt + dashConfig.RechargeUp then
		state.DashSpent = 0
	end
	if dashPressed and dashConfig then
		local holds = state.State == "ANCHORED" or state.State == "LEDGE" or state.State == "GLIDING" or (floored and not pulledUp)
		local refusal = DashRules.refusal(now, state.DashReadyAt, state.DashSpent == 1, holds)
		if refusal then
			state.RejectReason, state.RejectAt = refusal, now
		else
			local ahead = root.CFrame.LookVector
			if state.State == "GLIDING" and state.AirVelocity.Magnitude > 1 then
				ahead = state.AirVelocity -- along the line
			end
			if state.State ~= "GROUNDED" and state.State ~= "FREE" then
				release(state, now, stats.AnchorCooldown)
			end
			startDash(state, DashRules.way(humanoid.MoveDirection, ahead), now, dashConfig, floored and not pulledUp)
		end
	end
	if dashConfig and state.DashUntil > now then
		if hookPressed or anchorPressed then
			endDash(state, now, root.AssemblyLinearVelocity:Dot(state.DashWay), dashConfig) -- the hand is quicker than the burst
		elseif dash(state, humanoid, root, now, deltaTime, stats, dashConfig) then
			TraversalState.write(root, state)
			return
		end
	end

	-- 3. The hook. Its key fires, lets go on the way, and in UP takes the next edge or lets go of this one; the key of the
	-- anchors lets go as well, and takes a ring that is in reach.
	local hook = GravityConfig.hook()
	if state.State == "HOOKED" or state.State == "LEDGE" then
		if hook == nil or anchorPressed then
			letGo(state, root, now, 0)
		elseif hookPressed and (state.State == "HOOKED" or (pulledUp and fire(state, player, root, now, pulledUp, hook) ~= nil)) then
			letGo(state, root, now, hook.CooldownSeconds)
		end
	elseif hookPressed and hook and now >= state.AnchorReadyAt then
		local refusal = fire(state, player, root, now, pulledUp, hook)
		if refusal then
			state.RejectReason, state.RejectAt = refusal, now
		end
	end
	if hook and (state.State == "HOOKED" or state.State == "LEDGE") and onCable(state, humanoid, root, now, deltaTime, pulledUp, stats, hook) then
		TraversalState.write(root, state)
		return
	end

	-- A SkyLine. The key of the anchors begins a ride on the platform of a dock and ends one anywhere, as the jump does.
	local lines = GravityConfig.line()
	if state.State == "GLIDING" then
		if lines == nil then
			release(state, now, stats.AnchorCooldown)
		elseif anchorPressed or jumpPressed then
			dropOff(state, root, now, lines.CooldownSeconds, lines)
			anchorPressed = false
		elseif glide(state, humanoid, root, now, deltaTime, stats, lines) then
			TraversalState.write(root, state)
			return
		end
	elseif lines and anchorPressed and state.State ~= "ANCHORED" then
		local look = PlayerTraversal.sight(player, root)
		local dock, closed = PlayerTraversal.findDock(root.Position, look)
		if closed then
			state.RejectReason, state.RejectAt, anchorPressed = "LINE_CLOSED", now, false
		elseif dock and field then
			state.RejectReason, state.RejectAt, anchorPressed = "LINE_FIELD", now, false
		elseif dock and now >= state.AnchorReadyAt then
			keepRide(state, SkyLine.board(dock, now, lines, look))
			glide(state, humanoid, root, now, deltaTime, stats, lines)
			TraversalState.write(root, state)
			return
		end
	end

	-- 4. Anchoring.
	updateAnchoring(state, root.Position, anchorPressed, now, stats)
	if state.State == "ANCHORED" then
		humanoid.WalkSpeed, humanoid.JumpPower = 0, 0 -- a jump would tug at the hold for a step
		root.AssemblyLinearVelocity =
			GravityMotion.holdVelocity(root.Position, state.HoldPoint, deltaTime, workspace.Gravity, ANCHOR)
		TraversalState.write(root, state)
		return
	end

	-- 5. Loose or walking.
	local config = GravityConfig.run()
	humanoid.JumpPower = MOTION.JumpPower
	local ramp = GravityMotion.ramp(clock.elapsed, MOTION.TransitionRampSeconds)
	local speed = root.AssemblyLinearVelocity.Y
	local airborne = humanoid.FloorMaterial == Enum.Material.Air

	if state.HoldPoint ~= Vector3.zero then -- over a rail: only gravity's turn, a grab or a recovery ends it earlier
		if pulledUp or (VaultRules.isWayDown(state.HoldPoint) and (not airborne or VaultRules.isDown(root.Position, state.HoldPoint, VAULT))) then
			state.HoldPoint = Vector3.zero
		elseif not VaultRules.isWayDown(state.HoldPoint) then
			if vault(state, humanoid, root, deltaTime, false) then
				TraversalState.write(root, state)
				return
			end
			airborne = true -- the floor the humanoid still feels is the rail
		end
	end

	if pulledUp then
		state.State = "FREE"
		steerInAir(state, humanoid, root, deltaTime, stats, config)
		local target = GravityMotion.nextVerticalSpeed(speed, "UP", ramp, deltaTime, workspace.Gravity, MOTION, math.min(stats.RiseSpeedCap, pace or math.huge))
		if not airborne then
			target = math.max(target, MOTION.LiftOffSpeed)
		elseif isHeldInOrbit(state, player, now) then
			target = math.min(target, GravityConfig.Stabilizer.RiseSpeed)
		end
		applyVertical(root, target, deltaTime)
	elseif airborne then
		state.State = "FREE"
		steerInAir(state, humanoid, root, deltaTime, stats, config)
		-- Where the pull did not change at the flip (stable zone, first phase) there is nothing to fade in.
		local fallRamp = if stable or clock.phaseId == 1 then 1 else ramp
		local target = GravityMotion.nextVerticalSpeed(speed, "DOWN", fallRamp, deltaTime, workspace.Gravity, MOTION)
		if state.HoldPoint ~= Vector3.zero then
			-- Gently, and at once: over the rail the humanoid pushes itself up from it.
			target = math.clamp(target, -VAULT.DropSpeed, 0)
		elseif isHeldInOrbit(state, player, now) then
			target = math.max(target, -GravityConfig.Stabilizer.FallSpeed)
		elseif pace then
			target = math.max(target, math.min(-pace, speed + MOTION.BrakeAcceleration * deltaTime))
		end
		applyVertical(root, target, deltaTime)
	else
		state.State = "GROUNDED"
		run(state, humanoid, root, deltaTime, stats, config)
		updateCheckpoint(state, root.Position)
		if config and startVault(state, root, sideOf(player)) then
			vault(state, humanoid, root, deltaTime, true)
		end
	end

	TraversalState.write(root, state)
end

return PlayerTraversal

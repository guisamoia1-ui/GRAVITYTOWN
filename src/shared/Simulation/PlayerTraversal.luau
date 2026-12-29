--!strict
-- PlayerTraversal: one avatar, one step. Reads state and input, decides the movement state, then applies at
-- most one vertical correction. The Humanoid keeps doing walking, jumping and balance.
--
--   GROUNDED    on a floor with gravity DOWN (a stable zone is always DOWN)
--   FREE        in the air, or pulled UP; with a HoldPoint, on the way over a low rail (VaultRules)
--   ANCHORED    held at an anchor until the player lets go
--   RIDING      held at a seat of a carriage until it has arrived (Carriage)
--   RECOVERING  just returned to a checkpoint: held still for a moment, then control comes back

local Players = game:GetService("Players")

local AnchorRules = require(script.Parent.Parent.AnchorRules)
local Carriage = require(script.Parent.Parent.Carriage)
local GravityClock = require(script.Parent.Parent.GravityClock)
local GearStats = require(script.Parent.Parent.GearStats)
local GravityConfig = require(script.Parent.Parent.GravityConfig)
local GravityMotion = require(script.Parent.Parent.GravityMotion)
local GroundRun = require(script.Parent.Parent.GroundRun)
local VaultRules = require(script.Parent.Parent.VaultRules)
local WorldRegistry = require(script.Parent.Parent.WorldRegistry)
local ZoneRules = require(script.Parent.Parent.ZoneRules)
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
	for _, checkpoint in WorldRegistry.getCheckpointsNear(position) do
		if ZoneRules.contains(checkpoint.zone, position) then
			state.CheckpointId = checkpoint.id
			return
		end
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

	local anchorHeld = PlayerInput.isHeld(player, PlayerInput.ANCHOR_ACTION)
	local recoverHeld = PlayerInput.isHeld(player, PlayerInput.RECOVER_ACTION)
	local anchorPressed = anchorHeld and not state.AnchorHeld
	local recoverPressed = recoverHeld and not state.RecoverHeld
	state.AnchorHeld = anchorHeld
	state.RecoverHeld = recoverHeld
	if anchorPressed then
		PlayerInput.confirm(player, PlayerInput.ANCHOR_ACTION)
	end
	if recoverPressed then
		PlayerInput.confirm(player, PlayerInput.RECOVER_ACTION)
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

	-- 3. Anchoring.
	updateAnchoring(state, root.Position, anchorPressed, now, stats)
	if state.State == "ANCHORED" then
		humanoid.WalkSpeed, humanoid.JumpPower = 0, 0 -- a jump would tug at the hold for a step
		root.AssemblyLinearVelocity =
			GravityMotion.holdVelocity(root.Position, state.HoldPoint, deltaTime, workspace.Gravity, ANCHOR)
		TraversalState.write(root, state)
		return
	end

	-- 4. Loose or walking.
	local config = GravityConfig.run()
	humanoid.JumpPower = MOTION.JumpPower
	local ramp = GravityMotion.ramp(clock.elapsed, MOTION.TransitionRampSeconds)
	local speed = root.AssemblyLinearVelocity.Y
	local airborne = humanoid.FloorMaterial == Enum.Material.Air
	local stable = WorldRegistry.isStable(root.Position)
	local pulledUp = clock.phase == "UP" and not stable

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
		local target = GravityMotion.nextVerticalSpeed(speed, "UP", ramp, deltaTime, workspace.Gravity, MOTION, stats.RiseSpeedCap)
		if not airborne then
			target = math.max(target, MOTION.LiftOffSpeed)
		end
		applyVertical(root, target, deltaTime)
	elseif airborne then
		state.State = "FREE"
		steerInAir(state, humanoid, root, deltaTime, stats, config)
		-- Where the pull did not change at the flip (stable zone, first phase) there is nothing to fade in.
		local fallRamp = if stable or clock.phaseId == 1 then 1 else ramp
		local target = GravityMotion.nextVerticalSpeed(speed, "DOWN", fallRamp, deltaTime, workspace.Gravity, MOTION)
		if state.HoldPoint ~= Vector3.zero then
			-- As gentle as the way up, and at once: over the rail the humanoid pushes itself up from it.
			target = math.clamp(target, -VAULT.LiftSpeed, 0)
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

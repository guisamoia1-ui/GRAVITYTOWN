--!strict
-- FightMarks: what a creature draws on the floor before it does something (board GT-P03-BOSS-01, panels 02 and 05): the lane of
-- its leap, as wide and as long as the leap really reaches, and the circle with climbing arrows before a guardian turns the
-- field. Shape first and colour second: borders, arrows that fill one after the other, a bar at the end. Pictures only.

local Players = game:GetService("Players")

local ArtRig = require(script.Parent.ArtRig)

-- darker than they look: what glows comes out of the picture about a third brighter
local AMBER, SET, TEAL = Color3.fromRGB(206, 112, 16), Color3.fromRGB(222, 168, 92), Color3.fromRGB(62, 196, 178)
local LIFT = 0.13 -- studs above the floor
local STEP = 3.6 -- studs from one arrow to the next
local MOST = 7
local LEAN = math.rad(38) -- of the arms of an arrow
local CLIMBERS, RING = 8, 12 -- the arrows of a turning field, and studs from its middle

export type Marks = {
	parent: Instance,
	wild: boolean, -- it lives on a meadow, not on a floor: the lane follows the ground
	turned: boolean, -- the floor is a ceiling: the lane lies under it
	parts: { Part },
	isShown: boolean,
	ring: ArtRig.Rig?,
	arrows: { ArtRig.Rig },
}

local FightMarks = {}

function FightMarks.new(parent: Instance, wild: boolean, turned: boolean?): Marks
	return { parent = parent, wild = wild, turned = turned == true, parts = {}, isShown = false, ring = nil, arrows = {} }
end

local function part(marks: Marks, index: number): Part
	local found = marks.parts[index]
	if found == nil then
		found = Instance.new("Part")
		found.Name = "Lane"
		found.Anchored = true
		found.CanCollide, found.CanQuery, found.CanTouch, found.CastShadow = false, false, false, false
		found.Material = Enum.Material.Neon
		found.Transparency = 1
		found.Parent = marks.parent
		marks.parts[index] = found
	end
	return found
end

-- The ground under a point of a meadow; the floor of a terrace is where it is.
local function ground(marks: Marks, point: Vector3): Vector3
	if not marks.wild then
		return point
	end
	local params = RaycastParams.new()
	local avatars: { Instance } = { marks.parent }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(avatars, player.Character)
		end
	end
	params.FilterDescendantsInstances = avatars
	local hit = workspace:Raycast(point + Vector3.new(0, 5, 0), Vector3.new(0, -12, 0), params)
	return if hit then Vector3.new(point.X, hit.Position.Y, point.Z) else point
end

-- From and to on the floor; `half` to each side of the middle line is where the leap hits. share: how much of the warning has
-- gone by; isSet: it does not follow anybody any more; see: 1 as strong as it gets, 0 gone.
function FightMarks.lane(marks: Marks, from: Vector3, to: Vector3, half: number, share: number, isSet: boolean, see: number)
	local way = to - from
	if see <= 0 or way.Magnitude < 0.5 then
		FightMarks.noLane(marks)
		return
	end
	marks.isShown = true
	local head = to + way.Unit * half
	local lift = Vector3.new(0, if marks.turned then -LIFT else LIFT, 0)
	local a, b = ground(marks, from) + lift, ground(marks, head) + lift
	local long = (b - a).Magnitude
	local frame = CFrame.lookAt(a, b, if marks.turned then -Vector3.yAxis else Vector3.yAxis)
	local color = if isSet then SET else AMBER
	local veil = 1 - see

	local fill = part(marks, 1)
	fill.Size, fill.CFrame = Vector3.new(half * 2, 0.04, long), frame * CFrame.new(0, -0.05, -long / 2)
	fill.Color, fill.Transparency = color, 1 - (if isSet then 0.34 else 0.1 + 0.16 * share) * see
	for index, side in { -1, 1 } do
		local edge = part(marks, 1 + index)
		edge.Size, edge.CFrame = Vector3.new(if isSet then 0.42 else 0.26, 0.08, long), frame * CFrame.new(side * (half - 0.14), 0, -long / 2)
		edge.Color, edge.Transparency = color, veil
	end
	local stop = part(marks, 4)
	stop.Size, stop.CFrame = Vector3.new(half * 2, 0.08, if isSet then 0.5 else 0.3), frame * CFrame.new(0, 0, -long + 0.15)
	stop.Color, stop.Transparency = color, veil

	local count = math.clamp(math.floor(long / STEP), 2, MOST)
	local arm = half * 0.82
	for index = 1, MOST do
		local isFull = index <= count
		local lit = isSet or share * (count + 1) >= index
		for side = 1, 2 do
			local piece = part(marks, 4 + (index - 1) * 2 + side)
			if isFull then
				local turn = if side == 1 then 1 else -1
				piece.Size = Vector3.new(arm, 0.08, 0.5)
				piece.CFrame = frame * CFrame.new(0, 0, -(index - 0.35) * long / count) * CFrame.Angles(0, -turn * LEAN, 0) * CFrame.new(turn * arm / 2, 0, 0)
				piece.Color = color
			end
			piece.Transparency = if isFull then 1 - (if lit then 0.95 else 0.28) * see else 1
		end
	end
end

function FightMarks.noLane(marks: Marks)
	if marks.isShown then
		marks.isShown = false
		for _, each in marks.parts do
			each.Transparency = 1
		end
	end
end

-- The field around `middle` turns: nil takes the signs away. age: seconds since the warning began, turnsAt: seconds until it
-- turns, over: seconds until it is over.
function FightMarks.field(marks: Marks, middle: Vector3?, age: number, turnsAt: number, over: number, still: boolean)
	if middle == nil or age < 0 or age > over then
		if marks.ring then
			ArtRig.drop(marks.ring)
			marks.ring = nil
			for _, arrow in marks.arrows do
				ArtRig.drop(arrow)
			end
			table.clear(marks.arrows)
		end
		return
	end
	if marks.ring == nil then
		marks.ring = ArtRig.new("FieldRing", marks.parent)
		ArtRig.glow(marks.ring :: ArtRig.Rig, TEAL)
		for index = 1, CLIMBERS do
			marks.arrows[index] = ArtRig.new("FieldArrow", marks.parent)
			ArtRig.glow(marks.arrows[index], TEAL)
		end
	end
	local isUp = age >= turnsAt
	local grown = math.clamp(age / 0.35, 0, 1)
	local gone = math.clamp((age - over + 0.3) / 0.3, 0, 1)
	local ring = marks.ring :: ArtRig.Rig
	ArtRig.place(ring, CFrame.new(middle + Vector3.new(0, LIFT, 0)), 0.6 + 0.4 * grown)
	ArtRig.fade(ring, gone)
	for index, arrow in marks.arrows do
		local angle = index * 2 * math.pi / CLIMBERS
		-- while it warns they breathe close to the floor, when it turns they shoot up with everybody
		local climb = if isUp then 3 + (age - turnsAt) * 16 elseif still then 3 else 2.6 + 1.6 * ((age * 1.1 + index * 0.37) % 1)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local at = middle + out * RING + Vector3.new(0, climb, 0)
		ArtRig.place(arrow, CFrame.lookAt(at, at - out), 1)
		ArtRig.fade(arrow, math.max(gone, 1 - grown, if isUp then math.clamp((age - turnsAt) / 0.9 - 0.1, 0, 1) else 0))
	end
end

-- Around everybody who is down: the circle one has to stand in to help them up (panel 06). Everybody sees it.
local helps: { [Player]: ArtRig.Rig } = {}

function FightMarks.friends(studs: number, now: number, still: boolean)
	for _, player in Players:GetPlayers() do
		local root = if player:GetAttribute("Down") and player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
		local rig = helps[player]
		if root and root:IsA("BasePart") then
			if rig == nil then
				rig = ArtRig.new("FieldRing", workspace)
				helps[player] = rig
				ArtRig.glow(rig :: ArtRig.Rig, AMBER)
			end
			local hit = workspace:Raycast(root.Position, Vector3.new(0, -9, 0), RaycastParams.new())
			local floor = if hit and not hit.Instance:IsDescendantOf(player.Character :: Model) then hit.Position.Y else root.Position.Y - 2.9
			local breath = if still then 0 else 0.02 * math.sin(now * 4)
			ArtRig.place(rig :: ArtRig.Rig, CFrame.new(root.Position.X, floor + LIFT, root.Position.Z), (studs / RING) * (1 + breath))
		end
	end
	for player, rig in helps do
		if not player:GetAttribute("Down") or player.Parent == nil or player.Character == nil then
			ArtRig.drop(rig)
			helps[player] = nil
		end
	end
end

function FightMarks.drop(marks: Marks)
	FightMarks.field(marks, nil, 0, 0, 0, true)
	for _, each in marks.parts do
		each:Destroy()
	end
	table.clear(marks.parts)
end

return FightMarks

--!strict
-- PlanView: a piece of the ground plan on the screen: slate, pale streets with a dark line round them, houses, the dotted
-- way, the target and the courier. The round map of the HUD and the large plan are both made of it. Everything comes from
-- StreetPlan, so the map shows the streets that are really there; frames are used again and again, never made while walking.
--
-- The ground is laid once round a place and then only moved. It is laid again when the courier leaves that place, changes
-- the level or the scale.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local StreetPlan = require(GravityTown:WaitForChild("StreetPlan"))
local BrassKit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("BrassKit"))

local GROUND = 1000 -- px: the ground is this wide, and its pieces are placed in shares of it, finer than a pixel
local SPARE = 30 -- studs laid beyond the edge, so that a few steps need nothing new
local GRID = 40 -- studs
local LINE = 1.4 -- px round a street
local MOST_PIECES = 280
local LEVEL_STEP = 2 -- studs of height that are not worth laying it again

-- What lies over what.
local ORDER = { grid = 1, lowLine = 2, low = 3, line = 4, street = 5, stair = 6, track = 7, houseLine = 8, house = 9, dot = 10 }

export type PlanView = {
	root: CanvasGroup,
	resize: (self: PlanView, size: Vector2, scale: number, round: boolean) -> (),
	look: (self: PlanView, middle: Vector3, level: number) -> (),
	route: (self: PlanView, dots: { Vector3 }) -> (),
	mark: (self: PlanView, target: Vector3?) -> (),
	me: (self: PlanView, feet: Vector3, heading: number) -> (),
}

local PlanView = {}

local plan: StreetPlan.Plan? = nil

-- The streets of the whole city, read once by the first map.
function PlanView.plan(): StreetPlan.Plan
	local known = plan
	if known == nil then
		local module = GravityTown:FindFirstChild("CityStreets")
		known = StreetPlan.new(if module then (require(module) :: any) else {})
		plan = known
	end
	return known :: StreetPlan.Plan
end

type Pool = { frames: { Frame }, used: number }

function PlanView.new(parent: Instance): PlanView
	local root = Instance.new("CanvasGroup") -- it cuts turned streets at the edge, and round
	root.Name = "Plan"
	root.BorderSizePixel = 0
	root.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 0)
	corner.Parent = root
	local ground = Instance.new("Frame")
	ground.Name = "Ground"
	ground.BackgroundTransparency = 1
	ground.AnchorPoint = Vector2.new(0.5, 0.5)
	ground.Size = UDim2.fromOffset(GROUND, GROUND)
	ground.Parent = root
	local theme = BrassKit.theme()

	local pieces: Pool, lines: Pool = { frames = {}, used = 0 }, { frames = {}, used = 0 }
	local dots: Pool = { frames = {}, used = 0 }
	local function take(pool: Pool, round: boolean?): Frame
		pool.used += 1
		local frame = pool.frames[pool.used]
		if frame == nil then
			frame = Instance.new("Frame")
			frame.BorderSizePixel = 0
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			if round then
				BrassKit.round(frame)
			end
			frame.Parent = ground
			pool.frames[pool.used] = frame
		end
		frame.Visible = true
		return frame
	end
	local function rest(pool: Pool)
		for index = pool.used + 1, #pool.frames do
			pool.frames[index].Visible = false
		end
	end

	local target = BrassKit.disc(root, 0, 0, 6, theme.gold, 3)
	target.Name = "Target"
	target.AnchorPoint = Vector2.new(0.5, 0.5)
	target.Visible = false
	local targetEdge = Instance.new("UIStroke")
	targetEdge.Thickness = 2
	targetEdge.Color = theme.line
	targetEdge.Parent = target

	-- An arrowhead with a notch: two bars that meet at the tip, pale ones under darker ones.
	local arrow = BrassKit.layer(root, "Me", 4)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Size = UDim2.fromOffset(32, 32)
	local pale, dark = {}, {}
	for _, side in { -1, 1 } do
		table.insert(pale, BrassKit.bar(arrow, 16 + side * 3.6, 16, 8.4, 20, -side * 24, theme.cream, 1))
		table.insert(dark, BrassKit.bar(arrow, 16 + side * 3.3, 16.2, 4.6, 15.5, -side * 24, theme.wine, 2))
	end
	for _, bar in pale do
		BrassKit.round(bar, 2)
	end

	local size, scale, isRound = Vector2.new(100, 100), 1, true
	local origin: Vector3? = nil -- the place in the middle of what is laid
	local laidLevel, middle = 0, Vector3.zero
	local laidDots: { Vector3 } = {}
	local marked: Vector3? = nil

	local function put(frame: Frame, at: Vector3 | Vector2, width: number, height: number, turn: number, color: Color3, order: number)
		local from = origin or Vector3.zero
		local x, z = at.X, if typeof(at) == "Vector3" then at.Z else (at :: Vector2).Y
		frame.Position = UDim2.fromScale(0.5 + (x - from.X) * scale / GROUND, 0.5 + (z - from.Z) * scale / GROUND)
		frame.Size = UDim2.fromScale(width / GROUND, height / GROUND)
		frame.Rotation = turn
		frame.BackgroundColor3 = color
		frame.ZIndex = order
	end

	local function layDots()
		dots.used = 0
		local side = math.clamp(scale * 4.4, 3.4, 5.4)
		for index, place in laidDots do
			put(take(dots, true), place, side, side, 0, if index % 2 == 0 then theme.gold else theme.cream, ORDER.dot)
		end
		rest(dots)
	end

	local function lay()
		local from = origin
		if from == nil then
			return
		end
		pieces.used, lines.used = 0, 0
		local half = math.max(size.X, size.Y) / 2 / scale + SPARE
		for at = -math.floor(half / GRID), math.floor(half / GRID) do -- the squares of the paper
			local x, z = (from.X // GRID + at) * GRID, (from.Z // GRID + at) * GRID
			put(take(lines), Vector2.new(x, from.Z), 1, half * 2 * scale, 0, theme.slateLight, ORDER.grid)
			put(take(lines), Vector2.new(from.X, z), half * 2 * scale, 1, 0, theme.slateLight, ORDER.grid)
		end
		local city = PlanView.plan()
		for _, index in StreetPlan.near(city, from.X, from.Z, half) do
			if pieces.used >= MOST_PIECES then
				break
			end
			local piece = city.pieces[index]
			local shade = StreetPlan.shade(piece, laidLevel)
			if shade == nil then
				continue
			end
			local at = Vector2.new(piece.x, piece.z)
			local width, height = piece.halfX * 2 * scale + 0.4, piece.halfZ * 2 * scale + 0.4
			local kind = piece.kind
			if kind == StreetPlan.TRACK or kind == StreetPlan.RAIL then
				if shade == "HERE" then
					put(take(pieces), at, math.max(width, 1.5), math.max(height, 1.5), piece.turn, if kind == StreetPlan.TRACK then theme.metal else theme.line, ORDER.track)
				end
				continue
			end
			local here, house = shade == "HERE", kind == StreetPlan.HOUSE
			local color = if house then theme.house elseif not here then theme.streetLow elseif kind == StreetPlan.STAIR then theme.creamShade else theme.street
			put(take(lines), at, width + 2 * LINE, height + 2 * LINE, piece.turn, theme.line, if house then ORDER.houseLine elseif here then ORDER.line else ORDER.lowLine)
			put(take(pieces), at, width, height, piece.turn, color, if house then ORDER.house elseif not here then ORDER.low elseif kind == StreetPlan.STAIR then ORDER.stair else ORDER.street)
		end
		rest(pieces)
		rest(lines)
		layDots()
	end

	-- Where a place is on the screen of this map.
	local function screen(point: Vector3): Vector2
		return size / 2 + StreetPlan.project(point, middle, scale)
	end

	local function placeMark()
		local point = marked
		target.Visible = point ~= nil
		if point == nil then
			return
		end
		local at = StreetPlan.project(point, middle, scale)
		if isRound then
			at = StreetPlan.clip(at, size.X / 2 - 12)
		else
			local edge = size / 2 - Vector2.new(12, 12)
			at = at:Max(-edge):Min(edge)
		end
		target.Position = UDim2.fromOffset(math.round(size.X / 2 + at.X), math.round(size.Y / 2 + at.Y))
	end

	local view = { root = root } :: any

	function view:resize(newSize: Vector2, newScale: number, round: boolean)
		if newSize == size and newScale == scale and round == isRound and origin then
			return
		end
		size, scale, isRound = newSize, newScale, round
		root.Size = UDim2.fromOffset(size.X, size.Y)
		corner.CornerRadius = if round then UDim.new(0.5, 0) else UDim.new(0, 4)
		lay()
	end

	function view:look(newMiddle: Vector3, level: number)
		middle = newMiddle
		local from = origin
		if from == nil or math.abs(level - laidLevel) > LEVEL_STEP or math.max(math.abs(middle.X - from.X), math.abs(middle.Z - from.Z)) > SPARE - 4 then
			origin, laidLevel = middle, level
			lay()
		end
		local off = StreetPlan.project(origin :: Vector3, middle, scale)
		ground.Position = UDim2.new(0.5, math.round(off.X), 0.5, math.round(off.Y))
		placeMark()
	end

	function view:route(newDots: { Vector3 })
		laidDots = newDots
		layDots()
	end

	function view:mark(point: Vector3?)
		marked = point
		placeMark()
	end

	function view:me(feet: Vector3, heading: number)
		local at = screen(feet)
		arrow.Position = UDim2.fromOffset(math.round(at.X), math.round(at.Y))
		arrow.Rotation = heading
	end

	BrassKit.onTheme(function(now)
		theme = now
		root.BackgroundColor3 = now.slate
		target.BackgroundColor3, targetEdge.Color = now.gold, now.line
		for _, bar in pale do
			bar.BackgroundColor3 = now.cream
		end
		for _, bar in dark do
			bar.BackgroundColor3 = now.wineLight
		end
		lay()
	end)
	return view
end

return PlanView

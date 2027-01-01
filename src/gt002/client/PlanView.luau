--!strict
-- PlanView: a piece of the ground plan on the screen, coloured like an old city plan: the open air in blue, the islands with
-- their shore, pale streets, red houses, lawns, water, and in teal the covered ways, where one is safe when gravity turns.
-- On top the counters, the gates (with a lock where the licence is missing), the dotted way, the target and the courier.
-- The round map of the HUD and the large plan are both made of it. Everything comes from StreetPlan, so the map shows the
-- streets that are really there; frames are used again and again, never made while walking.
--
-- The ground is laid once round a place and then only moved. It is laid again when the courier leaves that place, changes
-- the level or the scale.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local StreetPlan = require(GravityTown:WaitForChild("StreetPlan"))
local BrassKit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("BrassKit"))
local Quality = require(script.Parent.Quality)

local GROUND = 1000 -- px: the ground is this wide, and its pieces are placed in shares of it, finer than a pixel
local SPARE = 30 -- studs laid beyond the edge, so that a few steps need nothing new
local GRID = 40 -- studs
local LINE = 1.2 -- px round a street
local MOST_PIECES, MOST_LAND = 420, 260
local LEVEL_STEP = 2 -- studs of height that are not worth laying it again
local SHORE, BEACH = 7, 1.6 -- studs of rock round everything that stands on it, and px of its edge
local COAST = 2.4 -- px of the edge of open country
local LEAST_LAND = 30 -- square studs of a quarter piece: smaller ones change no outline
local SIGN = 15 -- px of a counter or a gate
local FADED = 0.55 -- of a sign on another level

-- What lies over what.
local ORDER = { grid = 1, shore = 2, land = 3, lowLine = 4, low = 5, line = 6, street = 7, stair = 8, track = 9, cover = 10, houseLine = 11, house = 12, dot = 13 }

export type Sign = { at: Vector3, kind: "COUNTER" | "GATE" | "LOCKED" | "DOCK" }
export type PlanView = {
	root: CanvasGroup,
	resize: (self: PlanView, size: Vector2, scale: number, round: boolean) -> (),
	look: (self: PlanView, middle: Vector3, level: number) -> (),
	route: (self: PlanView, dots: { Vector3 }) -> (),
	mark: (self: PlanView, target: Vector3?) -> (),
	signs: (self: PlanView, places: { Sign }) -> (),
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
	local dots: Pool, land: Pool = { frames = {}, used = 0 }, { frames = {}, used = 0 }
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

	local target = BrassKit.disc(root, 0, 0, 6, theme.gold, 4)
	target.Name = "Target"
	target.AnchorPoint = Vector2.new(0.5, 0.5)
	target.Visible = false
	local targetEdge = Instance.new("UIStroke")
	targetEdge.Thickness = 2
	targetEdge.Color = theme.line
	targetEdge.Parent = target

	-- An arrowhead with a notch: two bars that meet at the tip, pale ones under darker ones.
	local arrow = BrassKit.layer(root, "Me", 5)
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
	local places: { Sign } = {}

	-- A counter is a brass disc with a parcel, a gate a small archway, a closed gate a padlock, the dock of a SkyLine a wheel
	-- on a cable.
	type Badge = { frame: CanvasGroup, kind: string }
	local badges: { Badge } = {}
	local function drawBadge(frame: CanvasGroup, kind: string)
		frame:ClearAllChildren()
		local half = SIGN / 2
		BrassKit.disc(frame, half, half, half, theme.line)
		if kind == "COUNTER" then
			BrassKit.disc(frame, half, half, half - 1, theme.metalLight, 2)
			BrassKit.box(frame, 4, 4.5, 7, 6, theme.wine, 3)
			BrassKit.box(frame, 7, 4.5, 1, 6, theme.cream, 4)
		elseif kind == "GATE" then
			BrassKit.disc(frame, half, half, half - 1, theme.cream, 2)
			BrassKit.round(BrassKit.box(frame, 4, 3.5, 7, 7, theme.teal, 3), 3)
			BrassKit.box(frame, 4, 7, 7, 4, theme.teal, 3)
			BrassKit.box(frame, 6, 6, 3, 5, theme.cream, 4)
		elseif kind == "DOCK" then
			BrassKit.disc(frame, half, half, half - 1, theme.teal, 2)
			BrassKit.bar(frame, half, 5, 10, 1.6, 16, theme.gold, 3)
			BrassKit.box(frame, half - 0.7, 5, 1.4, 4, theme.cream, 3)
			BrassKit.disc(frame, half, 9.6, 2.1, theme.cream, 4)
		else
			BrassKit.disc(frame, half, half, half - 1, theme.wine, 2)
			local shackle = BrassKit.box(frame, 5.5, 3.5, 4, 5, theme.wine, 3)
			BrassKit.round(shackle, 2)
			local bow = Instance.new("UIStroke")
			bow.Thickness, bow.Color = 1, theme.gold
			bow.Parent = shackle
			BrassKit.box(frame, 4, 7, 7, 4.5, theme.gold, 4)
		end
	end

	local function put(frame: Frame, at: Vector3 | Vector2, width: number, height: number, turn: number, color: Color3, order: number, fade: number?)
		local from = origin or Vector3.zero
		local x, z = at.X, if typeof(at) == "Vector3" then at.Z else (at :: Vector2).Y
		frame.Position = UDim2.fromScale(0.5 + (x - from.X) * scale / GROUND, 0.5 + (z - from.Z) * scale / GROUND)
		frame.Size = UDim2.fromScale(width / GROUND, height / GROUND)
		frame.Rotation = turn
		frame.BackgroundColor3, frame.BackgroundTransparency = color, fade or 0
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
		pieces.used, lines.used, land.used = 0, 0, 0
		local half = math.max(size.X, size.Y) / 2 / scale + SPARE
		local plain = Quality.getLevel() == "LOW"
		for at = -math.floor(half / GRID), math.floor(half / GRID) do -- the squares of the paper
			local x, z = (from.X // GRID + at) * GRID, (from.Z // GRID + at) * GRID
			put(take(lines), Vector2.new(x, from.Z), 1, half * 2 * scale, 0, theme.slateLight, ORDER.grid)
			put(take(lines), Vector2.new(from.X, z), half * 2 * scale, 1, 0, theme.slateLight, ORDER.grid)
		end
		local city = PlanView.plan()
		local near = StreetPlan.near(city, from.X, from.Z, half)
		for _, index in near do -- the islands: the rock under everything, whatever its level
			local piece = city.pieces[index]
			if land.used >= MOST_LAND then
				break
			elseif piece.kind == StreetPlan.GROUND then
				local at = Vector2.new(piece.x, piece.z)
				local width, height = piece.halfX * 2 * scale + 1, piece.halfZ * 2 * scale + 1
				put(take(land), at, width + 2 * COAST, height + 2 * COAST, 0, theme.shore, ORDER.shore)
				put(take(land), at, width, height, 0, theme.land:Lerp(theme.lawn, 0.55), ORDER.land)
			elseif city.country then
				continue -- the outline is that of the land itself
			elseif StreetPlan.isLand(piece) and piece.halfX * piece.halfZ > LEAST_LAND then
				local at = Vector2.new(piece.x, piece.z)
				local width, height = (piece.halfX + SHORE) * 2 * scale, (piece.halfZ + SHORE) * 2 * scale
				if not plain then
					put(take(land), at, width + 2 * BEACH, height + 2 * BEACH, piece.turn, theme.shore, ORDER.shore)
				end
				put(take(land), at, width, height, piece.turn, theme.land, ORDER.land)
			end
		end
		rest(land)
		for _, index in near do
			if pieces.used >= MOST_PIECES then
				break
			end
			local piece = city.pieces[index]
			local shade = StreetPlan.shade(piece, laidLevel)
			if shade == nil or piece.kind == StreetPlan.GROUND then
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
			if kind == StreetPlan.COVER then
				if here then
					put(take(pieces), at, width, height, piece.turn, theme.cover, ORDER.cover, 0.35) -- the street shows through
				end
				continue
			end
			local color = if house then theme.house
				elseif kind == StreetPlan.WATER then theme.water
				elseif kind == StreetPlan.LAWN then (if here then theme.lawn else theme.lawn:Lerp(theme.land, 0.5))
				elseif not here then theme.streetLow
				elseif kind == StreetPlan.STAIR then theme.stair
				else theme.street
			if kind == StreetPlan.WATER or kind == StreetPlan.LAWN then
				put(take(pieces), at, width, height, piece.turn, color, if here then ORDER.stair else ORDER.low)
				continue
			end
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

	local function placeSigns()
		for index, place in places do
			local badge = badges[index]
			local at = StreetPlan.project(place.at, middle, scale)
			badge.frame.Visible = if isRound then at.Magnitude < size.X / 2 - 14 else math.abs(at.X) < size.X / 2 - 8 and math.abs(at.Y) < size.Y / 2 - 8
			badge.frame.Position = UDim2.fromOffset(math.round(size.X / 2 + at.X), math.round(size.Y / 2 + at.Y))
			badge.frame.GroupTransparency = if math.abs(place.at.Y - laidLevel) > StreetPlan.SAME_LEVEL then FADED else 0
		end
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
		placeSigns()
		placeMark()
	end

	function view:signs(newPlaces: { Sign })
		places = newPlaces
		for index, place in places do
			local badge = badges[index]
			if badge == nil then
				local frame = Instance.new("CanvasGroup")
				frame.Name = "Sign"
				frame.BackgroundTransparency = 1
				frame.BorderSizePixel = 0
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				frame.Size = UDim2.fromOffset(SIGN, SIGN)
				frame.ZIndex = 3
				frame.Parent = root
				badge = { frame = frame, kind = "" }
				badges[index] = badge
			end
			if badge.kind ~= place.kind then
				badge.kind = place.kind
				drawBadge(badge.frame, place.kind)
			end
		end
		for index = #places + 1, #badges do
			badges[index].frame.Visible = false
		end
		placeSigns()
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
		for _, badge in badges do
			drawBadge(badge.frame, badge.kind)
		end
		lay()
	end)
	return view
end

return PlanView

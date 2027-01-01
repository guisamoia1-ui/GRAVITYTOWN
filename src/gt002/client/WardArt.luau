--!strict
-- WardArt: draws the wards beyond the founding block, each one only while somebody is near enough to see it. A ward is one
-- drawn shell (floors, roofs, walls, nets) and clones of a shared library of houses and street furniture, so a new ward
-- costs little memory and few draw calls. From afar there is a simple silhouette instead. Only the wards where this courier
-- may go are ever drawn: their own side and the neutral ground. The other side is a row of silhouettes, seen from that ground.
--
-- Floors, walls, nets, rings, counters, signs and lamps are ordinary parts of the place and exist all the time: whoever
-- arrives before the drawing is done stands on the same street, and leaving a ward never takes a floor away.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local Breeze = require(script.Parent.Breeze)
local LookControl = require(script.Parent.LookControl)
local PlainTown = require(script.Parent.PlainTown)
local Quality = require(script.Parent.Quality)
local Relief = require(script.Parent.Relief)
local Side = require(script.Parent.Side)
local UptownArt = require(script.Parent.UptownArt)

local CHECK_SECONDS = 0.25
local FETCH_STUDS = 420 -- from here on its data is asked for, so that it is here before it is needed
local NEUTRAL_STUDS = 190 -- the same two for a neutral ward: nobody who arrives in their own city waits for the drawings of another place
local PREPARE_STUDS = 300 -- from here on its models are built: more than four seconds of the quickest way in
local SHOW_STUDS = { LOW = 80, BALANCED = 115, HIGH = 145 } -- the terraces lie open to each other: one looks a long way across them
local LEAVE_STUDS = 25 -- so much further away it is a silhouette again
local OPPOSITE_STUDS = 24 -- from the neutral ground; on the way down to it one already looks out
local RELEASE_STUDS = 700 -- models that only a ward this far away uses are forgotten
local SMALL_STUDS = { LOW = 90, BALANCED = 135, HIGH = 170 } -- how far street furniture is drawn; houses always are
local HYSTERESIS_STUDS = 10
-- Houses and landmarks have the same outline in up to three weights: whole, without what is too fine to be seen from there,
-- and the simplest shape. From here on, from the eye to the box around them, the second and the third take over.
local MID_STUDS = { LOW = 55, BALANCED = 75, HIGH = 95 }
local END_STUDS = { LOW = 110, BALANCED = 155, HIGH = 200 }
local SWAP_SECONDS = 0.05 -- the old shape stays until the new one is on the screen
local SMALL_BUDGET = 0.0015 -- seconds of a frame for street furniture that comes or goes
local FITTED = { "^House", "^Shell" } -- what loses its shutters and rails with the distance; a lighthouse keeps its stripes
local HOUSES = { "^House", "^V[ABCDET]%d$" } -- drawn as long as their ward is
-- What of a house is painted in the colours of its own (the palettes of isle.json): one shape, many houses.
local VILLA = { "^V[ABCDET]%d" }
local WALLS, ROOFS = { Plasters = true }, { HouseRoofs = true, RoofPaint = true }
local TILES = 1.42
local PLAIN_TINT: Tint = { wall = Color3.new(1, 1, 1), roof = Color3.fromRGB(58, 128, 132) } -- FarArt.OwnRoof
local GRAND_STUDS = 24 -- a thing this large belongs to the view of the city: drawn as long as its ward is, like the houses
local NO_SHADOW = { Lights = true, DomeGlass = true, Metals = true, Bronzes = true, Glazing = true, Foliage = true, DetailStreet = true, Boughs = true, BoughsB = true, FarBoughs = true, Shade = true }
local TREES = { "^Tree", "^Wild[^RFG]", "^WildRose" } -- small, but a street without the shade of its trees looks like a table with models on it
local SIMPLE = "Far" -- after the name of a tree: the shape it has beyond the reach of small things; of a house: at the far end of a ward
local MID = "Mid" -- after the name of a house or a landmark
local TREE_SHADOW = { Paint = true, Woods = true, Boughs = true, BoughsB = true } -- its leaves and its wood: the sun falls through between the masses

type Pack = { ward: string, modules: { string }, place: { { number } }, tints: { { { number } } }? }
type Tint = { wall: Color3, roof: Color3 }
type Small = { parts: { BasePart }, simple: { BasePart }?, groups: { [string]: any }, position: Vector3, shown: boolean, sway: Breeze.Sway? }
type Large = { levels: { { BasePart } }, limits: { { [string]: number } }, frame: CFrame, half: Vector3, level: number }
type State = {
	id: string,
	pack: Pack,
	stage: "FAR" | "PREPARING" | "READY" | "PLACING" | "SHOWN" | "LEAVING" | "PLAIN",
	folder: Folder?,
	far: { MeshPart },
	small: { Small },
	large: { Large },
	asked: boolean, -- its data is here or on its way
	neutral: boolean,
	gone: boolean, -- its courier has left for the other side of the city
}

local WardArt = {}

local states: { State } = {}
local era = 0 -- counts the sides that were drawn: whoever played the trial may leave Uptown for the other one
local shownHandlers: { (wardId: string, shown: boolean) -> () } = {}

-- Is this ward drawn in full now?
function WardArt.isShown(wardId: string): boolean
	for _, state in states do
		if state.id == wardId then
			return state.stage == "SHOWN" or state.stage == "PLAIN"
		end
	end
	return false
end

-- Is the place where couriers of this side arrive drawn by now?
function WardArt.isHomeShown(): boolean
	local home = Regions.of(Side.world()).home
	return UptownArt.isReady() and WardArt.isShown(home)
end

-- Is it drawn with its models, and not as plain boxes?
function WardArt.isDrawn(wardId: string): boolean
	for _, state in states do
		if state.id == wardId then
			return state.stage == "SHOWN"
		end
	end
	return false
end

function WardArt.onShown(handler: (wardId: string, shown: boolean) -> ())
	table.insert(shownHandlers, handler)
end

local function setFar(state: State, visible: boolean)
	for _, part in state.far do
		part.LocalTransparencyModifier = if visible then 0 else 1
	end
end

local function goPlain(state: State, message: any)
	warn(`[WardArt] {state.id} is shown in plain boxes: {message}`)
	state.stage = "PLAIN"
	setFar(state, false)
	PlainTown.showWard(state.id)
end

local function shellOf(state: State): string
	return `Shell{state.id}`
end

-- People and other single things that stand in this ward. Asked for each time: more of the place may have arrived since.
local function originsOf(state: State): { BasePart }
	local origins = {}
	for _, origin in CollectionService:GetTagged("UptownArtOrigin") do
		if origin:IsA("BasePart") and origin:GetAttribute("Ward") == state.id and origin:IsDescendantOf(workspace) then
			table.insert(origins, origin)
		end
	end
	return origins
end

-- Everything that this ward is drawn with.
local function namesOf(state: State): { string }
	local names = table.clone(state.pack.modules)
	table.insert(names, 1, shellOf(state))
	for _, origin in originsOf(state) do
		local asset = origin:GetAttribute("Asset")
		if type(asset) == "string" and not table.find(names, asset) then
			table.insert(names, asset)
		end
	end
	return names
end

-- Asks for its data early. A ward whose data does not come keeps its silhouette and is asked for again.
local function fetch(state: State)
	state.asked = true
	if not UptownArt.bring(namesOf(state)) then
		state.asked = false
	end
end

local function prepare(state: State)
	state.stage = "PREPARING"
	local names = namesOf(state)
	if not UptownArt.bring(names) then
		state.stage = "FAR"
		return
	end
	local waiting, failure = 0, nil :: any
	for _, name in names do
		waiting += 1
		task.spawn(function()
			local ok, message = pcall(UptownArt.getMeshes, name)
			failure = if ok then failure else message
			waiting -= 1
		end)
	end
	while waiting > 0 do
		task.wait()
	end
	if failure then
		goPlain(state, failure)
	else
		state.stage = "READY"
	end
end

local function isOne(name: string, patterns: { string }): boolean
	for _, pattern in patterns do
		if string.find(name, pattern) then
			return true
		end
	end
	return false
end

-- Street furniture and trees, as opposed to houses and monuments.
local function isSmall(name: string): boolean
	if isOne(name, HOUSES) then
		return false
	elseif isOne(name, TREES) then
		return true
	end
	for _, mesh in UptownArt.getMeshes(name) do
		if math.max(mesh.Size.X, mesh.Size.Y, mesh.Size.Z) > GRAND_STUDS then
			return false
		end
	end
	return true
end

-- The tiles of a roof take light away: up close its colour is painted brighter, so that it looks as it does from afar.
local function brighter(color: Color3): Color3
	return Color3.new(math.min(1, color.R * TILES), math.min(1, color.G * TILES), math.min(1, color.B * TILES))
end

-- Puts clones of a model at `frame`, stretched by `size`. Returns them. Small things cast no shadow, and of a house only
-- its big surfaces do: the rest would cost a draw call each for a shadow nobody can tell apart.
local function put(name: string, frame: CFrame, size: Vector3, parent: Instance?, small: boolean, tint: Tint?): { BasePart }
	local parts, tree = {}, isOne(name, TREES) and string.sub(name, -#SIMPLE) ~= SIMPLE
	local whole = small or not isOne(name, FITTED)
	local groups = (UptownArt.info(name) :: any).groups
	local own, distant = if isOne(name, VILLA) then tint or PLAIN_TINT else nil, string.sub(name, -#SIMPLE) == SIMPLE
	for _, mesh in UptownArt.getMeshes(name) do
		local part = mesh:Clone()
		if own then
			local group = string.gsub(part.Name, "%d+$", "")
			if ROOFS[group] then
				UptownArt.paint(part, if distant then own.roof else brighter(own.roof))
			elseif WALLS[group] or (distant and group == "Paint") then
				UptownArt.paint(part, own.wall)
			end
		end
		part.Size *= size
		part.CFrame = frame * CFrame.new(mesh.Position * size)
		if (small and not (tree and TREE_SHADOW[part.Name])) or NO_SHADOW[part.Name] then
			part.CastShadow = false
		end
		part.Parent = parent
		UptownArt.announce(part, groups[part.Name], whole)
		table.insert(parts, part)
	end
	return parts
end

-- Takes a ward out of the view, a little in every frame: a thousand parts at once are a jolt. Yields.
local function remove(state: State)
	state.stage = "LEAVING"
	setFar(state, true)
	local folder, small, large = state.folder, table.clone(state.small), table.clone(state.large)
	state.folder = nil
	table.clear(state.small)
	table.clear(state.large)
	for _, handler in shownHandlers do
		handler(state.id, false)
	end
	for _, origin in originsOf(state) do
		UptownArt.undress(origin)
		UptownArt.breathe()
	end
	for _, entry in small do -- also those that were hidden just now
		for _, part in entry.parts do
			part:Destroy()
		end
		for _, part in entry.simple or {} do
			part:Destroy()
		end
		UptownArt.breathe()
	end
	for _, entry in large do
		for _, parts in entry.levels do
			for _, part in parts do
				part:SetAttribute(LookControl.AWAY, nil)
				part:Destroy()
			end
		end
		UptownArt.breathe()
	end
	if folder then
		for _, part in folder:GetChildren() do
			part:Destroy()
			UptownArt.breathe()
		end
		folder:Destroy()
	end
	state.stage = "READY"
end

-- The other shapes of a house or a landmark that already stands, out of the world until somebody is far enough away.
local function addShapes(state: State, name: string, frame: CFrame, size: Vector3, parts: { BasePart }, tint: Tint?)
	local levels, limits = { parts }, {}
	for _, other in { { MID, MID_STUDS }, { SIMPLE, END_STUDS } } :: { { any } } do
		if table.find(state.pack.modules, name .. other[1]) then
			local shape = put(name .. other[1], frame, size, nil, false, tint)
			for _, part in shape do
				part:SetAttribute(LookControl.AWAY, true)
			end
			table.insert(levels, shape)
			table.insert(limits, other[2])
		end
	end
	if #levels > 1 then
		local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, mesh in UptownArt.getMeshes(name) do
			low, high = low:Min((mesh.Position - mesh.Size / 2) * size), high:Max((mesh.Position + mesh.Size / 2) * size)
		end
		table.insert(state.large, { levels = levels, limits = limits, frame = frame * CFrame.new((low + high) / 2), half = (high - low) / 2, level = 1 })
	end
end

-- Which shape somebody sees at this distance. The one that is shown keeps its place a little longer. Pure.
function WardArt.levelAt(distance: number, limits: { number }, now: number): number
	local level = 1
	for i, limit in limits do
		if distance >= limit + (if now <= i then HYSTERESIS_STUDS else 0) then
			level = i + 1
		end
	end
	return level
end

local function place(state: State)
	state.stage = "PLACING"
	local folder = Instance.new("Folder")
	folder.Name = state.id
	folder.Parent = workspace:WaitForChild("WardDress")
	state.folder = folder
	local ok, message = pcall(function()
		local tints: { Tint } = {}
		for _, both in state.pack.tints or {} do
			local w, r = both[1], both[2]
			table.insert(tints, { wall = Color3.fromRGB(w[1], w[2], w[3]), roof = Color3.fromRGB(r[1], r[2], r[3]) })
		end
		put(shellOf(state), CFrame.identity, Vector3.one, folder, false)
		for _, entry in state.pack.place do
			local name = state.pack.modules[entry[1]]
			local frame = CFrame.new(entry[2], entry[3], entry[4]) * CFrame.Angles(0, math.rad(entry[5]), math.rad(entry[10] or 0))
			local size = if entry[7] then Vector3.new(entry[7], entry[8], entry[9]) else Vector3.one
			local small = isSmall(name)
			local tint = tints[entry[11] or 0]
			local parts = put(name, frame, size, folder, small, tint)
			if small then
				local other = name .. SIMPLE
				local simple = if table.find(state.pack.modules, other) then put(other, frame, size, nil, true) else nil
				table.insert(state.small, { parts = parts, simple = simple, groups = (UptownArt.info(name) :: any).groups, position = frame.Position, shown = true, sway = Breeze.of(name, parts, frame, size) })
			else
				addShapes(state, name, frame, size, parts, tint)
			end
			UptownArt.breathe()
		end
		for _, origin in originsOf(state) do
			UptownArt.dress(origin)
			UptownArt.breathe()
		end
	end)
	if not ok then
		folder:Destroy()
		state.folder = nil
		table.clear(state.small)
		table.clear(state.large)
		goPlain(state, message)
		return
	end
	state.stage = "SHOWN"
	setFar(state, false)
	for _, handler in shownHandlers do
		handler(state.id, true)
	end
	if state.gone then
		remove(state)
	end
end

-- Forgets the models of a ward that is far away, unless a nearer ward uses them too.
local function release(state: State)
	state.stage = "FAR"
	state.asked = false
	local kept: { [string]: boolean } = {}
	for _, other in states do
		if other.stage ~= "FAR" and other.stage ~= "PLAIN" then
			for _, name in other.pack.modules do
				kept[name] = true
			end
		end
	end
	UptownArt.release(shellOf(state))
	for _, name in state.pack.modules do
		if not kept[name] then
			UptownArt.release(name)
		end
	end
end

local smallUntil, unfinished = 0, false

local function updateSmall(state: State, eye: Vector3, abroad: boolean)
	local full = SMALL_STUDS[Quality.getLevel()]
	local reach = full
	if abroad then
		reach = math.min(reach, LookControl.ABROAD_STUDS)
	end
	for _, entry in state.small do
		local shown = (entry.position - eye).Magnitude < (if entry.simple then full else reach) + (if entry.shown then HYSTERESIS_STUDS else 0)
		if shown ~= entry.shown then
			if os.clock() > smallUntil then
				unfinished = true -- the rest in the next frame
				return
			end
			entry.shown = shown
			for _, part in entry.simple or {} do
				part.Parent = if shown then nil else state.folder
			end
			for _, part in entry.parts do
				part.Parent = if shown then state.folder else nil
				if shown then
					Relief.refresh(part) -- its family may have come meanwhile
				end
				if shown and entry.groups[part.Name].near then -- who hides goods seen from afar forgot it meanwhile
					part.LocalTransparencyModifier = 0
					UptownArt.announce(part, entry.groups[part.Name], true)
				end
			end
		end
	end
end

-- The same for houses and landmarks: one of their shapes at a time, and never none.
local function updateLarge(state: State, eye: Vector3)
	local quality = Quality.getLevel()
	for _, entry in state.large do
		local at = entry.frame:PointToObjectSpace(eye)
		local limits = table.create(#entry.limits)
		for i, limit in entry.limits do
			limits[i] = limit[quality]
		end
		local level = WardArt.levelAt(LookControl.distance(at, -entry.half, entry.half), limits, entry.level)
		if level ~= entry.level then
			if os.clock() > smallUntil then
				unfinished = true
				return
			end
			local old = entry.levels[entry.level]
			entry.level = level
			for _, part in entry.levels[level] do
				part.Parent = state.folder
				part:SetAttribute(LookControl.AWAY, nil)
				Relief.refresh(part)
			end
			task.delay(SWAP_SECONDS, function()
				if entry.levels[entry.level] ~= old then
					for _, part in old do
						if part.Parent then -- its ward may be gone by now
							part:SetAttribute(LookControl.AWAY, true)
							part.Parent = nil
						end
					end
				end
			end)
		end
	end
end

-- For tests and measurements: how many houses and landmarks are drawn in each of their shapes now.
function WardArt.census(): { number }
	local count = { 0, 0, 0 }
	for _, state in states do
		for _, entry in state.large do
			count[entry.level] += 1
		end
	end
	return count
end

-- What the wind moves now: the plants within `reach` studs that are drawn in full.
local function swaying(eye: Vector3, reach: number): { Breeze.Sway }
	local found = {}
	for _, state in states do
		for _, entry in if state.stage == "SHOWN" then state.small else {} do
			local sway = entry.sway
			if sway and entry.shown then
				local far = (entry.position - eye).Magnitude
				if far < reach then
					sway.far = far
					table.insert(found, sway)
				end
			end
		end
	end
	return found
end

local function update(eye: Vector3, avatar: Vector3)
	local here = Atlas.wardAt(avatar)
	local show = SHOW_STUDS[Quality.getLevel()]
	local far: { [State]: number } = {}
	for _, state in states do
		far[state] = math.min(Atlas.distanceTo(state.id, eye), Atlas.distanceTo(state.id, avatar))
	end
	local nearest = table.clone(states) -- the data comes in the order in which it was asked for
	table.sort(nearest, function(a, b)
		return far[a] < far[b]
	end)
	for _, state in nearest do
		local distance = far[state]
		local reach = if state.neutral then NEUTRAL_STUDS else FETCH_STUDS
		if state.stage == "FAR" and distance < math.min(PREPARE_STUDS, reach) then
			task.spawn(prepare, state)
		elseif state.stage == "FAR" and distance < reach and not state.asked then
			task.spawn(fetch, state)
		elseif state.stage == "READY" and distance < show then
			task.spawn(place, state)
		elseif state.stage == "READY" and distance > RELEASE_STUDS then
			release(state)
		elseif state.stage == "SHOWN" then
			if distance > show + LEAVE_STUDS then
				task.spawn(remove, state)
			else
				updateSmall(state, eye, here ~= state.id)
				updateLarge(state, eye)
			end
		end
	end
end

-- What is only seen from the neutral ground: the other half of the city, as silhouettes, and for a courier of Uptown the rock
-- around it. Asked for when they first come near; out of the world while they are not there.
local function showOpposite(side: string, dress: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "OppositeSide"
	local names: { string } = if side == "DOWNTOWN" then {} else { "Chasm" }
	for _, id in UptownArt.wards() do
		if not Regions.mayVisit(side, CityMap.regionOf(id)) then
			table.insert(names, `Far{id}`)
		end
	end
	local asked = false
	local mine = era
	while era == mine do
		local camera = workspace.CurrentCamera
		local near = math.huge
		for _, state in if camera then states else {} do
			if state.neutral then
				near = math.min(near, Atlas.distanceTo(state.id, camera.CFrame.Position))
			end
		end
		if near < OPPOSITE_STUDS and not asked then
			asked = true
			for _, name in names do -- each of them stands there as soon as it has arrived: a horizon that fills, not an empty one
				task.spawn(function()
					UptownArt.bring({ name })
					local ok, meshes = pcall(UptownArt.getMeshes, name)
					for _, mesh in if ok and era == mine then meshes else {} do
						local part = mesh:Clone()
						part.CastShadow = false
						part.Parent = folder
						UptownArt.breathe()
					end
				end)
			end
		end
		folder.Parent = if near < OPPOSITE_STUDS then dress else nil
		task.wait(CHECK_SECONDS)
	end
	folder:Destroy()
end

-- Starts to draw the wards of a side, once the block where everybody arrives is there.
local function open(side: string, dress: Instance, eye: Vector3)
	era += 1
	local mine = era
	for _, id in UptownArt.wards() do
		if Regions.mayVisit(side, CityMap.regionOf(id)) then
			table.insert(states, {
				id = id,
				pack = UptownArt.pack(id),
				stage = "FAR" :: any,
				folder = nil,
				far = {},
				small = {},
				large = {},
				asked = false,
				neutral = CityMap.regionOf(id) == Regions.NEUTRAL,
				gone = false,
			})
		end
	end
	while not UptownArt.isReady() do
		task.wait(0.25)
	end
	if PlainTown.isShown() then
		for _, state in states do
			state.stage = "PLAIN"
			PlainTown.showWard(state.id)
		end
		return
	end
	if side == "DOWNTOWN" then
		task.spawn(function() -- the rock that its four districts hang between
			local ok, meshes = pcall(function()
				return if UptownArt.bring({ "Chasm" }) then UptownArt.getMeshes("Chasm") else {}
			end)
			for _, mesh in if ok then meshes else {} do
				local part = mesh:Clone()
				part.CastShadow = false
				part.Parent = dress
			end
		end)
	end
	local eager = os.clock()
	local nearest = table.clone(states)
	table.sort(nearest, function(a, b)
		return Atlas.distanceTo(a.id, eye) < Atlas.distanceTo(b.id, eye)
	end)
	local waiting = #nearest
	for _, state in nearest do -- each appears as soon as it is here, the nearest first
		local name = `Far{state.id}`
		task.spawn(function()
			local ok, meshes = pcall(function()
				return if UptownArt.bring({ name }) then UptownArt.getMeshes(name) else {}
			end)
			for _, mesh in if ok and not state.gone then meshes else {} do -- one that does not come is missing from the view, and nothing else
				local part = mesh:Clone()
				part.CastShadow = false
				part.LocalTransparencyModifier = if state.stage == "SHOWN" then 1 else 0
				part.Parent = dress
				table.insert(state.far, part)
			end
			waiting -= 1
		end)
	end
	while waiting > 0 do
		task.wait()
	end
	if era ~= mine then
		return
	end
	task.spawn(showOpposite, side, dress)
	if RunService:IsStudio() then
		print(string.format("[WardArt] %d silhouettes in %.2f s", #states, os.clock() - eager))
	end
end

-- Whoever played the trial in Uptown and goes down: everything of the first city leaves the world and the memory.
local function leave(old: { State })
	for _, state in old do
		state.gone = true
		if state.stage == "SHOWN" then
			remove(state)
		end
		for _, part in state.far do
			part:Destroy()
		end
		table.clear(state.far)
		release(state)
		UptownArt.breathe()
	end
	UptownArt.leaveHome()
end

function WardArt.start()
	Breeze.start(swaying)
	local dress = Instance.new("Folder")
	dress.Name = "WardDress"
	dress.Parent = workspace
	task.spawn(function()
		local world = Side.awaitWorld()
		local camera = workspace.CurrentCamera
		task.spawn(open, world, dress, if camera then camera.CFrame.Position else Vector3.zero)
		local side = Side.await()
		if side ~= world then
			local old = table.clone(states)
			table.clear(states)
			local pad = Atlas.map.charts[Regions.of(side).home]
			task.spawn(open, side, dress, if pad then pad.nodes[1] else Vector3.zero)
			leave(old)
		end
	end)
	local since = CHECK_SECONDS
	RunService.PreRender:Connect(function(deltaTime)
		since += deltaTime
		local camera = workspace.CurrentCamera
		if since < CHECK_SECONDS or camera == nil or not UptownArt.isReady() or PlainTown.isShown() then
			return
		end
		since, smallUntil, unfinished = 0, os.clock() + SMALL_BUDGET, false
		update(if UptownArt.watched then UptownArt.watched else camera.CFrame.Position, UptownArt.focus())
		if unfinished then
			since = CHECK_SECONDS
		end
	end)
end

return WardArt

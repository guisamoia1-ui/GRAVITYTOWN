--!strict
-- Q / GT-W01: the ground between the cities, with a courier of each side.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))

local HOMES = { UPTOWN = "DISPATCH_GROUND", DOWNTOWN = "UNDERCOUNTER" }

local function padOf(side: string): Vector3
	return (WorldRegistry.resolveCheckpoint(Regions.List[side].checkpoint) :: any).part.Position
end
local function otherPlayer(T: any): Player?
	for _, player in Players:GetPlayers() do
		if player ~= T.player and player:GetAttribute("TestRole") == T.other then
			return player
		end
	end
	return nil
end

local function both(T: any)
	local rival = if T.side == "UPTOWN" then "DOWNTOWN" else "UPTOWN"
	local WardArt = require(T.town:WaitForChild("WardArt")) :: any
	T.fire("CHOOSE", "NEUTRAL")
	T.fire("CHOOSE", rival)
	task.wait(0.4)
	local truth = T.ask("truth")
	T.check("Q01", "neutral is no side, and a side is for good", truth.faction == T.side and truth.side == T.side, truth.faction)

	-- Both on the market street
	T.place(T.at("ARBITERS_DESK"))
	T.meet("market", 60)
	local other = otherPlayer(T)
	T.check("Q02", "the two meet: each sees the other's avatar a few steps away", T.until_(8, function()
		local character = other and other.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		return root and (root.Position - T.root().Position).Magnitude < 20
	end), other and other.Name)
	T.check("Q02", "the market is drawn", T.until_(40, function()
		return WardArt.isDrawn("BRIDGE_MARKET")
	end), "")
	local far, first, asked = 0, nil :: number?, os.clock()
	local function silhouettes(): boolean
		local dress = workspace:FindFirstChild("WardDress")
		local opposite = dress and dress:FindFirstChild("OppositeSide")
		far = if opposite then #opposite:GetChildren() else 0
		first = first or if far > 0 then os.clock() - asked else nil
		return far >= 12
	end
	T.until_(20, silhouettes)
	local box = T.player.PlayerGui:FindFirstChild("ArtShelf")
	local onTheWay = if box then #box:GetChildren() else -1
	T.check("Q02", "the other half of the city is there as silhouettes", far >= 12, `{far}, the first after {first} s, {onTheWay} models still on their way`)
	if far < 12 then -- how long it does take
		T.until_(60, silhouettes)
	end
	T.measure(`divide.{T.role}.silhouettes`, string.format("the first after %.1f s, %d after %.1f s", first or -1, far, os.clock() - asked))
	local wrong = {}
	for id, ward in CityMap.Wards do
		if ward.region == rival and WardArt.isShown(id) then
			table.insert(wrong, id)
		end
	end
	T.check("Q02", "and none of its wards is drawn", #wrong == 0, table.concat(wrong, " "))
	T.check("Q02", "the map leads there and not into the other city", (function()
		T.Courier.setLead(if rival == "UPTOWN" then "TRAMSHED" else "DROPGATE")
		local refused = T.Courier.getLead() == nil
		T.Courier.setLead("INSPECTION_BRIDGE")
		local taken = T.Courier.getLead() == "INSPECTION_BRIDGE"
		T.Courier.setLead(nil)
		return refused and taken
	end)(), T.Courier.getLead())
	T.meet("seen", 60)

	-- The same neutral contract for both at the same time
	T.check("Q03", "MARKET_RATES is carried and paid once, while the other one does it too", T.work("MARKET_RATES"), T.refusals[#T.refusals])
	truth = T.ask("truth")
	local stored = nil
	T.until_(4, function()
		stored = T.ask("stored")
		return stored and stored.credits == truth.credits
	end)
	T.check("Q03", "the Reputation is one's own side's, and no third one exists", stored and stored.reputation[T.side] == truth.reputation and stored.reputation.NEUTRAL == nil and stored.reputation[rival] == nil, stored and stored.reputation[T.side])
	T.check("Q03", "WEIGHT_SLIPS goes down to the bridge", T.work("WEIGHT_SLIPS"), T.refusals[#T.refusals])
	T.check("Q03", "a contract is refused away from its counter", T.send("ACCEPT", "RISING_POST") == "WRONG_PLACE", T.refusals[#T.refusals])

	-- The other city: its work, its shop, its ground
	local terminal = HOMES[rival]
	T.ask("place", T.at(terminal))
	local away = T.until_(3, function()
		return (T.root().Position - T.at(terminal)).Magnitude < 8
	end)
	local offers = DeliveryConfig.Terminals[terminal].offers
	T.fire("ACCEPT", offers[1])
	T.check("Q04", "whoever is put on the other city's ground is brought back to their own or the neutral one", T.until_(5, function()
		local position = T.root().Position
		return (position - T.at(terminal)).Magnitude > 60 and Regions.mayVisit(T.side, CityMap.regionOf(Atlas.wardAt(position)))
	end), `was there: {away}, is in {Atlas.wardAt(T.root().Position)}`)
	T.until_(3, function()
		return T.motion() == "GROUNDED"
	end)
	T.check("Q04", "and has no work of that city", T.contract() == nil, "")

	-- The border: its own opens, the other's does not
	for _, border in CollectionService:GetTagged("SideBorder") do
		local side = border:GetAttribute("Side")
		if math.abs(border.Position.X - 252) < 2 then
			continue -- the shaft has no floor to walk on
		end
		-- The thin axis is the way through: north into Uptown, east into Downtown.
		local out = if border.Size.X < border.Size.Z then Vector3.xAxis else -Vector3.zAxis
		local floor = border.Position * Vector3.new(1, 0, 1) + Vector3.new(0, border.Position.Y - border.Size.Y / 2 + 1, 0)
		T.place(floor - out * 5 + T.HIP)
		local through = T.walk(floor + out * 8, 3, 2.5)
		T.check("Q05", `the border of {side} is {if side == T.side then "open" else "closed"} for {T.side}`, through == (side == T.side), `{T.root().Position}`)
	end

	-- Loose in the open: caught, brought back to the last safe place on neutral ground
	T.place(Vector3.new(322, -86.8, 12))
	task.wait(0.4)
	T.ask("place", Vector3.new(322, -130, 60))
	T.check("Q06", "a fall past the nets ends at the checkpoint of the plaza", T.until_(6, function()
		return (T.root().Position - Vector3.new(322, -86.5, 12)).Magnitude < 9
	end), T.root().Position)
	local old = T.player.Character
	T.ask("die")
	T.check("Q06", "a new avatar starts at home, on its own side", T.until_(15, function()
		return T.player.Character and T.player.Character ~= old and T.player.Character:FindFirstChild("HumanoidRootPart") and (T.root().Position - padOf(T.side)).Magnitude < 12
	end), T.player.Character and T.root().Position)
	T.meet("home", 60)

	-- The two shafts of the crossing, each in the phase that carries: one of us falls, the other rises
	local shafts = { { "Span Drop", Vector3.new(261, -90, 13), Vector3.new(261, -190, 31), 22 }, { "Exchange Drop", Vector3.new(177, -190, 47), Vector3.new(177, -300, 47), 57 } }
	local falls = T.role == "ABOVE"
	for _, shaft in shafts do
		local name, top, foot, middle = table.unpack(shaft)
		local from, to = if falls then top else foot, if falls then foot else top
		T.place(from + T.HIP)
		T.awaitPhase(if falls then "DOWN" else "UP", 32, 9)
		local since = os.clock()
		T.walk(Vector3.new(from.X, from.Y, middle), 3, 2)
		local came = T.until_(9, function()
			return math.abs(T.root().Position.Y - to.Y) < 12
		end)
		T.check("Q09", `{name}: {if falls then "DOWN carries to its foot" else "UP carries to its head"}`, came, string.format("%.1f s, at %s", os.clock() - since, tostring(T.root().Position)))
	end

	-- The limit of neutral work in one phase
	T.meet("shafts", 90)
	T.ask("clock", { down = 60, up = 60 })
	T.awaitPhase("DOWN", 40, 45)
	local done = {}
	for _, id in { "MARKET_RATES", "WEIGHT_SLIPS", "GREASE_AND_CHAIN", "RISING_POST" } do
		if T.work(id) then
			table.insert(done, id)
		end
	end
	T.check("Q07", "four neutral contracts in one phase", #done == 4, table.concat(done, " "))
	T.place(T.at("SPAN_GAUGE"))
	T.check("Q07", "a fifth waits for the turn", T.send("ACCEPT", "SPAN_LENSES") == "NOT_YET", T.refusals[#T.refusals])
	T.ask("clock", { down = 14, up = 14 })
	T.meet("limit", 90)
	T.place(T.at("PLAZA_POST"))
end

return {
	ABOVE = function(T: any)
		both(T)
		T.ask("late")
		T.until_(50, function()
			return T.heard("LATE_DIVIDE.there") ~= nil
		end)
		T.check("Q08", "somebody new meets the others on the plaza", T.heard("LATE_DIVIDE.there") ~= nil, "")
	end,
	BELOW = both,
	LATE = function(T: any)
		T.place(T.at("PLAZA_POST"))
		T.check("Q08", "who comes late sees both of them there", T.until_(12, function()
			local near = 0
			for _, player in Players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				near += if player ~= T.player and root and (root.Position - T.root().Position).Magnitude < 25 then 1 else 0
			end
			return near == 2
		end), "")
		T.check("Q08", "and can work at once", T.work("RISING_POST") or T.work("MARKET_RATES"), T.refusals[#T.refusals])
		T.mark("there")
	end,
}

--!strict
-- StoneLook: the orbits that the stones of the island project (ExplorationRules.Stones), and the hoops that fill around the old
-- map as they are read. What was read comes from the snapshot of the account; nothing is decided here, nothing is solid, and a
-- stone far away is not drawn at all.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))

local ArtRig = require(script.Parent.ArtRig)
local Courier = require(script.Parent.Courier)

local PALE, GOLD = Color3.fromRGB(48, 138, 232), Color3.fromRGB(246, 168, 44) -- deep, because light makes them paler
local NEAR, MAP_NEAR = 170, 120 -- studs of the camera
local LIFT = 6.3 -- of the orbit over the foot of its stone
local WAKES = 16 -- studs from which it turns faster and grows
local BETWEEN = 0.25 -- seconds between two looks while there is none near
local MAP_HEART = Vector3.new(0, 2.6, 0) -- of the globe over its foot

type Shown = { rig: ArtRig.Rig, turn: number, wide: number }

local StoneLook = {}

-- The hoops around the map: one for each stone, in the order of the list.
function StoneLook.hoop(index: number): (CFrame, number)
	return CFrame.Angles(math.rad(18 + index * 23), math.rad(index * 61), 0), 2.45 + index * 0.16
end

function StoneLook.start()
	local shelf = Instance.new("Folder")
	shelf.Name = "OrbitStones"
	shelf.Parent = workspace
	local shown: { [string]: Shown } = {}
	local hoops: { ArtRig.Rig } = {}
	local waits = 0

	local function drop(id: string)
		local entry = shown[id]
		if entry then
			ArtRig.drop(entry.rig)
			shown[id] = nil
		end
	end

	RunService.PreRender:Connect(function(deltaTime)
		waits += deltaTime
		if next(shown) == nil and #hoops == 0 and waits < BETWEEN then
			return
		end
		local step = waits
		waits = 0
		local camera, snapshot = workspace.CurrentCamera, Courier.getSnapshot()
		if camera == nil then
			return
		end
		local eye, still = camera.CFrame.Position, GuiService.ReducedMotionEnabled
		local flags: { [string]: number } = if snapshot and snapshot.flags then snapshot.flags else {}
		for _, stone in ExplorationRules.Stones do
			local heart = stone.at + Vector3.new(0, if stone.up then -LIFT else LIFT, 0)
			local away = (eye - heart).Magnitude
			if away > NEAR then
				drop(stone.id)
				continue
			end
			local entry = shown[stone.id]
			if entry == nil then
				entry = { rig = ArtRig.new("OrbitEcho", shelf), turn = 0, wide = 0.9 }
				shown[stone.id] = entry
			end
			local item = entry :: Shown
			local isRead = (flags[ExplorationRules.key(stone.id)] or 0) > 0
			local wakes = away < WAKES + 12
			item.turn += if still then 0 else step * (if wakes then 1.1 else 0.45)
			item.wide += ((if wakes then 1.2 else 0.95) - item.wide) * (1 - math.exp(-4 * step))
			ArtRig.glow(item.rig, if isRead then GOLD else PALE)
			ArtRig.fade(item.rig, if isRead or wakes then 0 else 0.25)
			ArtRig.place(item.rig, CFrame.new(heart) * CFrame.Angles(if stone.up then math.pi else 0, item.turn, 0), item.wide)
		end
		local nearMap = (eye - ExplorationRules.StarMap.at).Magnitude < MAP_NEAR
		local count = 0
		if nearMap then
			for index, stone in ExplorationRules.Stones do
				if (flags[ExplorationRules.key(stone.id)] or 0) > 0 then
					count += 1
					local hoop = hoops[count]
					if hoop == nil then
						hoop = ArtRig.new("OrbitHoop", shelf)
						hoops[count] = hoop
					end
					local lean, wide = StoneLook.hoop(index)
					ArtRig.glow(hoop, GOLD)
					ArtRig.place(hoop, CFrame.new(ExplorationRules.StarMap.at + MAP_HEART) * CFrame.Angles(0, if still then 0 else os.clock() * 0.25, 0) * lean, wide)
				end
			end
		end
		for index = #hoops, count + 1, -1 do
			ArtRig.drop(hoops[index])
			hoops[index] = nil
		end
	end)
end

return StoneLook

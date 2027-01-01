--!strict
-- Lift: what the gravity pulse of a site does to a test dummy, and to this player if (and only if) they asked for it in the
-- panel. A controlled arc from the snow to a safe ledge of the lab: no damage, no change of Workspace.Gravity, the camera
-- stays with the player and a jump lets go at any time. The dummy is drawn from the clip time, like the creatures, so
-- somebody who joins late sees it in the right place.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Lift = {}
Lift.__index = Lift

local AVATAR = 3 -- studs from the ground to the root of an avatar

export type Lift = typeof(setmetatable({} :: { site: any, puppet: any, dummy: Model, start: number }, Lift))

-- 0 on the snow, 1 on the ledge: slow to leave the ground, slow to touch down.
local function share(t: number, start: number, seconds: number): number
	local k = math.clamp((t - start) / seconds, 0, 1)
	return k * k * k * (k * (k * 6 - 15) + 10)
end

local function arc(from: Vector3, to: Vector3, peak: number, k: number): Vector3
	return from:Lerp(to, k) + Vector3.new(0, peak * math.sin(math.pi * k), 0)
end

local function mannequin(): Model
	local model = Instance.new("Model")
	model.Name = "PulseDummy"
	local function block(name: string, size: Vector3, at: Vector3, color: Color3): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = name, size, CFrame.new(at), color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		part.Parent = model
		return part
	end
	local body, band = Color3.fromRGB(222, 168, 92), Color3.fromRGB(64, 58, 66)
	local torso = block("Torso", Vector3.new(2, 2, 1), Vector3.zero, body)
	block("Band", Vector3.new(2.04, 0.35, 1.04), Vector3.new(0, 0.3, 0), band)
	block("Head", Vector3.new(1.1, 1.1, 1.1), Vector3.new(0, 1.55, 0), body)
	for s = -1, 1, 2 do
		block("Arm", Vector3.new(0.95, 2, 0.95), Vector3.new(1.5 * s, 0, 0), band)
		block("Leg", Vector3.new(0.95, 2, 0.95), Vector3.new(0.5 * s, -2, 0), body)
	end
	model.PrimaryPart = torso
	return model
end

function Lift.new(site: any, puppet: any): Lift?
	if not site.lift then
		return nil
	end
	local start = 0
	for _, mark in puppet.info.clips.Reveal.marks do
		if mark[2] == "PULSE_START" then
			start = mark[1]
		end
	end
	local dummy = mannequin()
	dummy.Parent = puppet.board
	return setmetatable({ site = site, puppet = puppet, dummy = dummy, start = start }, Lift) :: any
end

function Lift.update(self: Lift)
	local site, puppet, lift = self.site, self.puppet, self.site.lift
	local reveal = puppet.info.clips.Reveal.seconds
	local t = reveal
	if puppet.clip == "Dormant" then
		t = 0
	elseif puppet.clip == "Reveal" then
		t = puppet.time
	elseif puppet.clip == "Reset" then
		t = reveal * (1 - math.clamp(puppet.time / puppet.info.clips.Reset.seconds, 0, 1))
	end
	local k = share(t, self.start, lift.seconds)
	local place = site.at + arc(lift.from, lift.to, lift.peak, k) + Vector3.new(0, AVATAR, 0)
	local float = math.sin(math.pi * k)
	self.dummy:PivotTo(CFrame.lookAt(place, Vector3.new(site.at.X, place.Y, site.at.Z)) * CFrame.Angles(-2 * math.pi * k, 0, math.rad(12) * float * math.sin(4 * t)))
end

function Lift.destroy(self: Lift)
	self.dummy:Destroy()
end

-- The server said yes: this player asked for it, stands inside the pulse, and the pulse has just started.
function Lift.carry(site: any, rate: number, slot: number)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character.PrimaryPart
	if not humanoid or not root or root:FindFirstChild("CF_Lift") then
		return
	end
	local lift = site.lift
	local at = Instance.new("Attachment")
	at.Name = "CF_Lift"
	at.Parent = root
	local hold = Instance.new("AlignPosition")
	hold.Mode = Enum.PositionAlignmentMode.OneAttachment
	hold.Attachment0 = at
	hold.ApplyAtCenterOfMass = true
	hold.MaxForce, hold.MaxVelocity, hold.Responsiveness = root.AssemblyMass * 900, 70, 30
	local from = root.Position
	local goal = site.at + lift.to + Vector3.new(6 * slot, AVATAR, 5)
	hold.Position = from
	hold.Parent = at
	local began = workspace:GetServerTimeNow()
	local links: { RBXScriptConnection } = {}
	local function letGo()
		for _, link in links do
			link:Disconnect()
		end
		at:Destroy()
	end
	table.insert(links, UserInputService.JumpRequest:Connect(function()
		if workspace:GetServerTimeNow() - began > 0.4 then
			letGo()
		end
	end))
	table.insert(links, humanoid.Died:Connect(letGo))
	table.insert(links, RunService.PreSimulation:Connect(function()
		local k = share((workspace:GetServerTimeNow() - began) * rate, 0, lift.seconds)
		hold.Position = arc(from, goal, lift.peak, k)
		if k >= 1 or not root.Parent then
			letGo()
		end
	end))
end

return Lift

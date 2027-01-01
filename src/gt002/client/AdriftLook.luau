--!strict
-- AdriftLook: the three crates of the floating cargo as this player has them (AdriftRules, server/Adventure/Adrift): one floats and
-- turns where it drifted to, with a small sign over it; one that was brought back lies still in its socket on the dock. The one
-- on somebody's back is made by the server, for everybody to see.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AdriftRules = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("AdriftRules"))

local ArtRig = require(script.Parent.ArtRig)
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local SHOWN = 340 -- studs of the camera from the dock
local SIGN_STUDS = 150
local REST = 1.3 -- of the middle of a crate in its socket over the plate
local BETWEEN = 0.3 -- seconds between two looks from afar

local AdriftLook = {}

function AdriftLook.start()
	local shelf = Instance.new("Folder")
	shelf.Name = "AdriftLook"
	shelf.Parent = workspace
	local rigs: { [number]: ArtRig.Rig } = {}
	local signs: { [number]: BillboardGui } = {}
	local waits = 0

	local function drop(index: number)
		if rigs[index] then
			ArtRig.drop(rigs[index])
			signs[index].Parent:Destroy()
			rigs[index], signs[index] = nil :: any, nil :: any
		end
	end

	local function newSign(at: Vector3): BillboardGui
		local post = Instance.new("Part")
		post.Anchored, post.Transparency, post.Size = true, 1, Vector3.one
		post.CanCollide, post.CanQuery, post.CanTouch, post.CastShadow = false, false, false, false
		post.Position = at
		local sign = Instance.new("BillboardGui")
		sign.Size, sign.StudsOffsetWorldSpace = UDim2.fromOffset(26, 26), Vector3.new(0, 3.4, 0)
		sign.MaxDistance, sign.LightInfluence, sign.AlwaysOnTop = SIGN_STUDS, 0, false
		sign.Adornee = post
		local mark = UiKit.text(sign, "Mark", 24, true, UiKit.Colors.gold)
		mark.Size, mark.TextXAlignment, mark.Text = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, "◆"
		sign.Parent = post
		post.Parent = shelf
		return sign
	end

	RunService.PreRender:Connect(function(deltaTime)
		waits += deltaTime
		if next(rigs) == nil and waits < BETWEEN then
			return
		end
		waits = 0
		local camera, snapshot = workspace.CurrentCamera, Courier.getSnapshot() :: any
		if camera == nil then
			return
		end
		local near = (camera.CFrame.Position - AdriftRules.Dock).Magnitude < SHOWN
		local state = if snapshot and snapshot.field then snapshot.field.adrift else nil
		local clock = if GuiService.ReducedMotionEnabled then 0 else os.clock()
		for index, crate in AdriftRules.Crates do
			if not near or (state and state.carrying == index) then
				drop(index)
				continue
			end
			local middle = AdriftRules.middle(crate)
			if rigs[index] == nil then
				rigs[index], signs[index] = ArtRig.new("FloatCrate", shelf), newSign(middle)
			end
			local isBack = state ~= nil and state.done[index] == true
			signs[index].Enabled = not isBack
			if isBack then
				ArtRig.place(rigs[index], CFrame.new(AdriftRules.Sockets[index] + Vector3.new(0, REST, 0)) * CFrame.Angles(0, index * 0.7, 0))
			else
				local sway = Vector3.new(0, 0.35 * math.sin(clock * 1.3 + index * 2), 0)
				ArtRig.place(rigs[index], CFrame.new(middle + sway) * CFrame.Angles(0.12 * math.sin(clock * 0.8 + index), clock * 0.4 + index, 0.1 * math.sin(clock * 0.7)))
			end
		end
	end)
end

return AdriftLook

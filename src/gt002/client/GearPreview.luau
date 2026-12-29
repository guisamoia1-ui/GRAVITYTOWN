--!strict
-- GearPreview: a piece of equipment, turning slowly on a stand, drawn from the very model an avatar wears (UptownArt), or
-- from its plain parts on a client that cannot build models.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local Gear = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Gear"))
local PlainGear = require(script.Parent.PlainGear)
local PlainTown = require(script.Parent.PlainTown)
local UptownArt = require(script.Parent.UptownArt)

local FIELD_OF_VIEW = 26
local TURN = 0.45 -- radians a second
local WITH: { [string]: { asset: string, at: Vector3 } } = { -- what belongs to a model and is one of its own
	WINDRUNNER = { asset = "GearWindrunnerRings", at = Vector3.new(-0.4, 0.3, -0.78) },
	FREIGHT_HARNESS = { asset = "GearFreightPack", at = Vector3.zero },
	FRAGILE_CRADLE = { asset = "ParcelFragile", at = Vector3.new(0, -0.27, 1) },
	TETHER_CORE = { asset = "GearTetherRings", at = Vector3.new(-0.4, 0.3, -0.78) },
	RAIL_HARNESS = { asset = "GearRailPack", at = Vector3.zero },
	SHOCK_CRATE = { asset = "ParcelFragile", at = Vector3.new(0, -0.27, 1) },
}
-- The part of the body it sits on, and from where one looks first: yaw 0 is the courier's back.
local STANDS: { [string]: { body: Vector3, yaw: number, middle: Vector3?, span: number? } } = {
	CONTROL = { body = Vector3.new(1, 1.3, 1), yaw = 1.2, middle = Vector3.new(0.15, 0, 0), span = 1.75 },
	ANCHOR = { body = Vector3.new(1.98, 0.5, 0.98), yaw = -0.5, span = 2.5 },
	CARGO = { body = Vector3.new(1.98, 1.58, 0.98), yaw = 0.6, middle = Vector3.new(0, 0.08, 0.4), span = 2.7 },
	CORE = { body = Vector3.new(1.98, 1.58, 0.98), yaw = math.pi - 0.45, middle = Vector3.new(-0.15, 0.1, -0.2), span = 2.3 },
}

local GearPreview = {}

local function piecesOf(assetName: string): { BasePart }
	local pieces: { BasePart } = {}
	local ok, meshes = false, nil :: any
	if not PlainTown.isShown() then
		ok, meshes = pcall(UptownArt.getMeshes, assetName)
	end
	if ok then
		for _, mesh in meshes do
			table.insert(pieces, mesh:Clone())
		end
		return pieces
	end
	return PlainGear.parts(assetName) :: any
end

-- Returns the function that shows a piece, or nothing for nil.
function GearPreview.create(parent: GuiObject): (gearId: string?) -> ()
	local view = Instance.new("ViewportFrame")
	view.Name = "Preview"
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(170, 160, 150)
	view.LightColor = Color3.fromRGB(255, 244, 225)
	view.LightDirection = Vector3.new(-0.6, -1, -0.7)
	view.Parent = parent
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	camera.Parent = view
	view.CurrentCamera = camera

	local shown: string? = nil
	local model: Model? = nil
	local angle = 0

	local function fill(gearId: string)
		local item = Gear.List[gearId]
		local stand = STANDS[item.slot]
		local holder = Instance.new("Model")
		local body = Instance.new("Part")
		body.Name = "Body"
		body.Size = stand.body
		body.Color = Color3.fromRGB(196, 186, 174)
		body.Material = Enum.Material.SmoothPlastic
		body.Anchored = true
		body.Parent = holder
		local extra = WITH[gearId]
		for _, piece in piecesOf(item.asset) do
			piece.Parent = holder
		end
		for _, piece in if extra then piecesOf(extra.asset) else {} do
			piece.Position += extra.at
			piece.Parent = holder
		end
		if shown ~= gearId then -- another one was chosen while the model was being built
			holder:Destroy()
			return
		end
		model = holder
		holder.Parent = view
	end

	RunService.PreRender:Connect(function(deltaTime)
		if shown == nil or model == nil then
			return
		end
		local stand = STANDS[Gear.List[shown].slot]
		if not GuiService.ReducedMotionEnabled then
			angle += deltaTime * TURN
		end
		-- It swings to and fro rather than round: the side worth seeing stays in sight.
		local yaw = stand.yaw + math.sin(angle) * 0.75
		local middle = stand.middle or Vector3.zero
		local distance = (stand.span or 2.5) / 2 / math.tan(math.rad(FIELD_OF_VIEW / 2)) * 1.12
		local from = middle + (CFrame.Angles(0, yaw, 0) * CFrame.Angles(-0.28, 0, 0)).LookVector * -distance
		camera.CFrame = CFrame.lookAt(from, middle)
	end)

	return function(gearId)
		if gearId == shown then
			return
		end
		shown = gearId
		if model then
			model:Destroy()
			model = nil
		end
		angle = 0
		if gearId then
			task.spawn(fill, gearId)
		end
	end
end

return GearPreview

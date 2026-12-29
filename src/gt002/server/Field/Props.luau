--!strict
-- Props: the things of the field that stand or move in the world: a lost parcel, a great cargo, the machine, loose pages.
-- The server only makes a small invisible part that says what it is and how it moves; every client draws it (FieldArt),
-- and where it is follows from the shared time on both sides (FieldMotion). None of them is solid or can be touched.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local FieldConfig = require(GravityTown.FieldConfig)
local UptownStrings = require(GravityTown.UptownStrings)
local CargoArt = require(script.Parent.Parent.CargoArt)

local Props = {}

local folder: Folder? = nil

local function home(): Folder
	if folder == nil then
		folder = Instance.new("Folder");
		(folder :: Folder).Name = "Field";
		(folder :: Folder).Parent = workspace
	end
	return folder :: Folder
end

Props.home = home

-- `size` and `color` are for a client that cannot draw the model.
function Props.new(asset: string, at: CFrame, size: Vector3, color: Color3, attributes: { [string]: any }?): Part
	local part = Instance.new("Part")
	part.Name = asset
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Transparency = 1
	part.Size, part.Color = size, color
	part.CFrame = at
	part:SetAttribute("Asset", asset)
	for name, value in attributes or {} do
		part:SetAttribute(name, value)
	end
	CollectionService:AddTag(part, FieldConfig.PROP_TAG)
	part.Parent = home()
	return part
end

local BACK = CFrame.new(0, 0.1, 0) * CFrame.Angles(0, math.pi, 0)

-- Something on an avatar: welded, without weight, gone with the avatar or when the model is destroyed.
function Props.hang(character: Model, asset: string, limbName: string, offset: CFrame, scale: number): Model?
	local limb = character:FindFirstChild(limbName) or character:FindFirstChild("HumanoidRootPart")
	if not (limb and limb:IsA("BasePart")) then
		return nil
	end
	local rig = CargoArt.newHung(asset, scale)
	CargoArt.attach(limb, rig, offset)
	return rig
end

-- The box of a contract on somebody's back, as its owner would carry it.
function Props.carry(character: Model, asset: string, labelKey: string?, kind: string?): Model?
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not (torso and torso:IsA("BasePart")) then
		return nil
	end
	local rig = CargoArt.newCarry(asset, torso.Size, if labelKey then UptownStrings.get(labelKey) else nil, kind, nil)
	CargoArt.attach(torso, rig)
	CargoArt.setLockState(rig, "LOCKED")
	return rig
end

function Props.great(character: Model): Model?
	return Props.hang(character, "GreatCargo", "UpperTorso", CFrame.new(0, 0.3, 2.1) * BACK, 0.55)
end

return Props

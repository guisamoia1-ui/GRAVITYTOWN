--!strict
-- ArtRig: one model of the town's art that is moved by hand every frame: a ring of a trial, a shard of a creature. It is
-- built when somebody asks for it (UptownArt keeps the meshes); until then, or where it cannot be built, it is empty and
-- everything else goes on. Pictures only: nothing here is solid.

local UptownArt = require(script.Parent.UptownArt)

type Piece = { part: BasePart, offset: CFrame, size: Vector3, see: number, isLamp: boolean }
export type Rig = { folder: Folder, pieces: { Piece }, scale: number, see: number, color: Color3?, gone: boolean }

local ArtRig = {}

function ArtRig.new(asset: string, parent: Instance): Rig
	local folder = Instance.new("Folder")
	folder.Name = asset
	folder.Parent = parent
	local rig: Rig = { folder = folder, pieces = {}, scale = 1, see = 0, color = nil, gone = false }
	task.spawn(function()
		local ok, meshes = pcall(UptownArt.getMeshes, asset)
		if not ok or rig.gone then
			return
		end
		for _, mesh in meshes do
			local part = mesh:Clone() :: BasePart
			part.Anchored = true
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			part.CastShadow = false
			local piece: Piece = { part = part, offset = mesh.CFrame, size = part.Size, see = part.Transparency, isLamp = part.Material == Enum.Material.Neon }
			if piece.isLamp and rig.color then
				part.Color = rig.color
			end
			part.Transparency = piece.see + (1 - piece.see) * rig.see
			part.Size = piece.size * rig.scale
			part.CFrame = CFrame.new(0, -4000, 0) -- until it is placed
			part.Parent = folder
			table.insert(rig.pieces, piece)
		end
	end)
	return rig
end

function ArtRig.place(rig: Rig, at: CFrame, scale: number?)
	local size = scale or rig.scale
	local resized = math.abs(size - rig.scale) > 1e-3
	rig.scale = if resized then size else rig.scale
	for _, piece in rig.pieces do
		if resized then
			piece.part.Size = piece.size * size
		end
		piece.part.CFrame = at * CFrame.new(piece.offset.Position * rig.scale) * piece.offset.Rotation
	end
end

-- The colour of whatever glows on it.
function ArtRig.glow(rig: Rig, color: Color3)
	if rig.color ~= color then
		rig.color = color
		for _, piece in rig.pieces do
			if piece.isLamp then
				piece.part.Color = color
			end
		end
	end
end

-- How much one looks through it: 0 as it was made, 1 gone.
function ArtRig.fade(rig: Rig, see: number)
	if math.abs(rig.see - see) > 0.01 or (see == 0 or see == 1) and rig.see ~= see then
		rig.see = see
		for _, piece in rig.pieces do
			piece.part.Transparency = piece.see + (1 - piece.see) * see
		end
	end
end

function ArtRig.drop(rig: Rig)
	rig.gone = true
	rig.folder:Destroy()
end

return ArtRig

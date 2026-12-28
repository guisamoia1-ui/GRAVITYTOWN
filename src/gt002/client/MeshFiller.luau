--!strict
--!native
--!optimize 2
-- MeshFiller: puts a decoded mesh into an EditableMesh, a few hundred vertices or triangles at a time. A ward's largest
-- mesh in one go took 33 ms of a single frame (GT-U07-E1), which is two frames lost with the player already walking.

local ArtDecoder = require(script.Parent.ArtDecoder)

local MeshFiller = {}

MeshFiller.AT_ONCE = 512

local function part<T>(list: { T }, from: number, to: number): { T }
	return table.move(list, from, to, 1, table.create(to - from + 1))
end

-- The ids of the corners of triangles `from` to `to`.
local function corners(ids: { number }, triangles: { { number } }, from: number, to: number): { { number } }
	local result = table.create(to - from + 1)
	for i = from, to do
		local triangle = triangles[i]
		result[i - from + 1] = { ids[triangle[1]], ids[triangle[2]], ids[triangle[3]] }
	end
	return result
end

-- `breathe` is called between the portions and may yield. `mesh` is an EditableMesh, or a stand-in for the tests.
function MeshFiller.fill(mesh: any, source: ArtDecoder.Mesh, breathe: () -> ())
	local count = #source.positions
	local function add(attribute: Enum.MeshAttribute, values: { any }, alphas: { number }?): { number }
		local ids = table.create(count)
		for from = 1, count, MeshFiller.AT_ONCE do
			local to = math.min(count, from + MeshFiller.AT_ONCE - 1)
			local added = if alphas then mesh:BatchAdd(attribute, part(values, from, to), part(alphas, from, to)) else mesh:BatchAdd(attribute, part(values, from, to))
			table.move(added, 1, #added, from, ids)
			breathe()
		end
		return ids
	end
	local vertexIds = add(Enum.MeshAttribute.Vertex, source.positions)
	local others = { add(Enum.MeshAttribute.Normal, source.normals), add(Enum.MeshAttribute.UV, source.uvs) }
	if source.colors then
		table.insert(others, add(Enum.MeshAttribute.Color, source.colors, source.alphas))
	end
	for from = 1, #source.triangles, MeshFiller.AT_ONCE do
		local to = math.min(#source.triangles, from + MeshFiller.AT_ONCE - 1)
		local faceIds = mesh:BatchAdd(Enum.MeshAttribute.Face, corners(vertexIds, source.triangles, from, to))
		breathe()
		for _, ids in others do
			mesh:BatchSetFaceAttributes(faceIds, corners(ids, source.triangles, from, to))
			breathe()
		end
	end
end

return MeshFiller

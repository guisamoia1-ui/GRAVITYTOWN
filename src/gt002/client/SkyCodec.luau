--!strict
--!native
--!optimize 2
-- SkyCodec: reads the pictures of the sky and of its clouds as tools/blender/sky.py writes them (GTS1: the format is described there,
-- and its function `decode` does the same in the same steps). Blocks of 8 x 8 as waves, colour at half the size, a grain at the end that
-- hides the steps between two shades of blue. A picture of 1024 x 1024 is a few hundred kB, without the blocks that BC1 leaves in a sky.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local RunService = game:GetService("RunService")

export type Picture = { pixels: buffer, width: number, height: number, notes: string? }

local HEADER_BYTES, PLANE_BYTES = 12, 92
local BLOCKS_AT_ONCE, ROWS_AT_ONCE = 64, 4 -- between two calls of `breathe`: a few tenths of a millisecond
local MANY = 15 * 16 + 8 -- fifteen zeros and no value

-- The waves of a block from slow to fast: where each one belongs (row * 8 + column + 1), and which of the four streams its token is in.
local ORDER, PART = table.create(64, 0), table.create(64, 0)
do
	local k = 1
	for sum = 0, 14 do
		for i = math.max(0, sum - 7), math.min(7, sum) do
			local row = if sum % 2 == 1 then i else sum - i
			ORDER[k] = row * 8 + (sum - row) + 1
			PART[k] = if k <= 3 then 1 elseif k <= 10 then 2 elseif k <= 28 then 3 else 4
			k += 1
		end
	end
end

local COLUMN, ROW = table.create(64, 0), table.create(64, 0) -- of a place in a block, as a bit
for place = 0, 63 do
	COLUMN[place + 1] = bit32.lshift(1, place % 8)
	ROW[place + 1] = bit32.lshift(1, place // 8)
end

local GRAIN_SIDE = 64
local GRAIN = table.create(GRAIN_SIDE * GRAIN_SIDE, 0)
for y = 0, GRAIN_SIDE - 1 do
	for x = 0, GRAIN_SIDE - 1 do
		GRAIN[y * GRAIN_SIDE + x + 1] = (52.9829189 * ((0.06711056 * x + 0.00583715 * y) % 1)) % 1
	end
end

-- Half of cos(k * pi / 16)
local C1, C2, C3, C4, C5, C6, C7 = 0.4903926402016152, 0.46193976625564337, 0.4157348061512726, 0.35355339059327373, 0.2777851165098011, 0.1913417161825449, 0.09754516100806417

local HASTE_SECONDS = 6 -- so long the painting hurries: somebody is looking at the small sky
local SLICE_HASTE, SLICE_CALM = 0.004, 0.002 -- of a frame, for all the painting of the sky together
local PATIENCE_SECONDS = 20 -- a client has little memory for pictures in work: somebody else may be using it

local SkyCodec = {}

-- Lets the frame go when the painting has had its share of it. SkyPaint and CloudSea share this one.
local frame, sliceFrame, sliceStartedAt, slice = 0, -1, 0, SLICE_HASTE
local spent = false
local startedAt: number? = nil
local worked = 0
RunService.Heartbeat:Connect(function()
	frame += 1
end)
function SkyCodec.breathe()
	while true do
		local now = os.clock()
		if sliceFrame ~= frame then
			local since = startedAt or now
			startedAt = since
			sliceFrame, sliceStartedAt, spent = frame, now, false
			slice = if now - since < HASTE_SECONDS then SLICE_HASTE else SLICE_CALM
		end
		if not spent then
			if now - sliceStartedAt < slice then
				return
			end
			worked += now - sliceStartedAt
			spent = true -- the rest of this frame belongs to the others
		end
		task.wait()
	end
end

-- Seconds of work until now, for the report in Studio.
function SkyCodec.worked(): number
	return worked
end

-- One plane of the picture as f32. Returns it with its width, its height and where the next plane begins.
local function readPlane(raw: buffer, at: number, pictureWidth: number, pictureHeight: number, breathe: () -> ()): (buffer, number, number, number)
	local halvings = buffer.readu8(raw, at)
	local width, height = pictureWidth // 2 ^ halvings, pictureHeight // 2 ^ halvings
	local steps = table.create(64, 0)
	for k = 1, 64 do
		steps[k] = buffer.readu8(raw, at + 3 + k) / 4
	end
	local means = at + PLANE_BYTES
	local cursors = table.create(4, 0)
	local cursor = means + buffer.readu32(raw, at + 68)
	for part = 1, 4 do
		cursors[part] = cursor
		cursor += buffer.readu32(raw, at + 68 + part * 4)
	end
	local large = cursor
	local finish = large + buffer.readu32(raw, at + 88)

	local out = buffer.create(width * height * 4)
	local c, half = table.create(64, 0), table.create(64, 0)
	local meanStep = steps[1]
	local stride = width * 4
	local before, above = 0, 0
	local sinceBreath = 0
	for blockY = 0, height - 8, 8 do
		for blockX = 0, width - 8, 8 do
			local gap = buffer.readu8(raw, means) - 128
			means += 1
			if gap == 127 then
				gap = buffer.readi16(raw, large)
				large += 2
			end
			if blockX == 0 then
				above += gap
				before = above
			else
				before += gap
			end
			local mean = before * meanStep + 1024 -- 128, eight times: that is how much a mean weighs

			local columns, rows, k = 0, 0, 2 -- which columns and which rows have something, as bits
			while k <= 64 do
				local part = PART[k]
				local token = buffer.readu8(raw, cursors[part])
				cursors[part] += 1
				if token == 0 then
					break
				elseif token == MANY then
					k += 15
					continue
				end
				k += token // 16
				local value = token % 16 - 8
				if value == 0 then
					value = buffer.readi16(raw, large)
					large += 2
				end
				local place = ORDER[k]
				c[place] = value * steps[k]
				columns = bit32.bor(columns, COLUMN[place])
				rows = bit32.bor(rows, ROW[place])
				k += 1
			end

			local to = (blockY * width + blockX) * 4
			if columns == 0 then
				local level = mean / 8
				for _ = 1, 8 do
					buffer.writef32(out, to, level)
					buffer.writef32(out, to + 4, level)
					buffer.writef32(out, to + 8, level)
					buffer.writef32(out, to + 12, level)
					buffer.writef32(out, to + 16, level)
					buffer.writef32(out, to + 20, level)
					buffer.writef32(out, to + 24, level)
					buffer.writef32(out, to + 28, level)
					to += stride
				end
			else
				c[1] = mean
				columns = bit32.bor(columns, 1)
				local slowRows, slowColumns = rows < 16, columns < 16
				for u = 1, 8 do -- down every column that has something
					if not bit32.btest(columns, COLUMN[u]) then
						if u <= 4 or not slowColumns then
							half[u], half[u + 8], half[u + 16], half[u + 24] = 0, 0, 0, 0
							half[u + 32], half[u + 40], half[u + 48], half[u + 56] = 0, 0, 0, 0
						end
					elseif slowRows then
						local x0, x1, x2, x3 = c[u] * C4, c[u + 8], c[u + 16], c[u + 24]
						c[u], c[u + 8], c[u + 16], c[u + 24] = 0, 0, 0, 0
						local d, e = x2 * C2, x2 * C6
						local o0, o1, o2, o3 = C1 * x1 + C3 * x3, C3 * x1 - C7 * x3, C5 * x1 - C1 * x3, C7 * x1 - C5 * x3
						half[u], half[u + 8], half[u + 16], half[u + 24] = x0 + d + o0, x0 + e + o1, x0 - e + o2, x0 - d + o3
						half[u + 32], half[u + 40], half[u + 48], half[u + 56] = x0 - d - o3, x0 - e - o2, x0 + e - o1, x0 + d - o0
					else
						local x0, x1, x2, x3 = c[u], c[u + 8], c[u + 16], c[u + 24]
						local x4, x5, x6, x7 = c[u + 32], c[u + 40], c[u + 48], c[u + 56]
						c[u], c[u + 8], c[u + 16], c[u + 24] = 0, 0, 0, 0
						c[u + 32], c[u + 40], c[u + 48], c[u + 56] = 0, 0, 0, 0
						local a, b = (x0 + x4) * C4, (x0 - x4) * C4
						local d, e = x2 * C2 + x6 * C6, x2 * C6 - x6 * C2
						local e0, e1, e2, e3 = a + d, b + e, b - e, a - d
						local o0 = C1 * x1 + C3 * x3 + C5 * x5 + C7 * x7
						local o1 = C3 * x1 - C7 * x3 - C1 * x5 - C5 * x7
						local o2 = C5 * x1 - C1 * x3 + C7 * x5 + C3 * x7
						local o3 = C7 * x1 - C5 * x3 + C3 * x5 - C1 * x7
						half[u], half[u + 8], half[u + 16], half[u + 24] = e0 + o0, e1 + o1, e2 + o2, e3 + o3
						half[u + 32], half[u + 40], half[u + 48], half[u + 56] = e3 - o3, e2 - o2, e1 - o1, e0 - o0
					end
				end
				for v = 1, 57, 8 do -- then along every row
					local e0, e1, e2, e3, o0, o1, o2, o3
					if slowColumns then
						local x0, x1, x2, x3 = half[v] * C4, half[v + 1], half[v + 2], half[v + 3]
						local d, e = x2 * C2, x2 * C6
						e0, e1, e2, e3 = x0 + d, x0 + e, x0 - e, x0 - d
						o0, o1, o2, o3 = C1 * x1 + C3 * x3, C3 * x1 - C7 * x3, C5 * x1 - C1 * x3, C7 * x1 - C5 * x3
					else
						local x0, x1, x2, x3 = half[v], half[v + 1], half[v + 2], half[v + 3]
						local x4, x5, x6, x7 = half[v + 4], half[v + 5], half[v + 6], half[v + 7]
						local a, b = (x0 + x4) * C4, (x0 - x4) * C4
						local d, e = x2 * C2 + x6 * C6, x2 * C6 - x6 * C2
						e0, e1, e2, e3 = a + d, b + e, b - e, a - d
						o0 = C1 * x1 + C3 * x3 + C5 * x5 + C7 * x7
						o1 = C3 * x1 - C7 * x3 - C1 * x5 - C5 * x7
						o2 = C5 * x1 - C1 * x3 + C7 * x5 + C3 * x7
						o3 = C7 * x1 - C5 * x3 + C3 * x5 - C1 * x7
					end
					buffer.writef32(out, to, e0 + o0)
					buffer.writef32(out, to + 4, e1 + o1)
					buffer.writef32(out, to + 8, e2 + o2)
					buffer.writef32(out, to + 12, e3 + o3)
					buffer.writef32(out, to + 16, e3 - o3)
					buffer.writef32(out, to + 20, e2 - o2)
					buffer.writef32(out, to + 24, e1 - o1)
					buffer.writef32(out, to + 28, e0 - o0)
					to += stride
				end
			end
			sinceBreath += 1
			if sinceBreath == BLOCKS_AT_ONCE then
				sinceBreath = 0
				breathe()
			end
		end
	end
	return out, width, height, finish
end

-- What one row of colour at half the size adds to red, green and blue, a quarter of it, already mixed with the nearer one of the
-- rows beside it. A point too many at each end.
local function readRow(blue: buffer, red: buffer, width: number, height: number, y: number, r: { number }, g: { number }, b: { number })
	local near = y // 2
	local far = math.clamp(if y % 2 == 0 then near - 1 else near + 1, 0, height - 1)
	local from, other = near * width * 4, far * width * 4
	for x = 2, width + 1 do
		local cb = 0.1875 * buffer.readf32(blue, from) + 0.0625 * buffer.readf32(blue, other) - 32
		local cr = 0.1875 * buffer.readf32(red, from) + 0.0625 * buffer.readf32(red, other) - 32
		r[x], g[x], b[x] = 1.402 * cr, -0.344136 * cb - 0.714136 * cr, 1.772 * cb
		from += 4
		other += 4
	end
	r[1], g[1], b[1] = r[2], g[2], b[2]
	r[width + 2], g[width + 2], b[width + 2] = r[width + 1], g[width + 1], b[width + 1]
end

-- The bytes of a file, unpacked: what `decode` reads.
function SkyCodec.unpack(data: buffer): buffer
	return EncodingService:DecompressBuffer(data, Enum.CompressionAlgorithm.Zstd)
end

-- RGBA8 pixels, ready for EditableImage:WritePixelsBuffer. `breathe` is called every few tenths of a millisecond and may yield.
function SkyCodec.decode(raw: buffer, breathe: () -> ()): Picture
	assert(buffer.readstring(raw, 0, 4) == "GTS1", "not a GTS1 picture")
	local width, height = buffer.readu16(raw, 4), buffer.readu16(raw, 6)
	local count, words = buffer.readu8(raw, 8), buffer.readu16(raw, 10)
	local notes = if words > 0 then buffer.readstring(raw, HEADER_BYTES, words) else nil
	local light, _, _, second = readPlane(raw, HEADER_BYTES + words, width, height, breathe)
	local blue, small, low, third = readPlane(raw, second, width, height, breathe)
	local red, _, _, fourth = readPlane(raw, third, width, height, breathe)
	local cover: buffer? = if count == 4 then (readPlane(raw, fourth, width, height, breathe)) else nil

	local pixels = buffer.create(width * height * 4)
	local reds, greens, blues = table.create(small + 2, 0), table.create(small + 2, 0), table.create(small + 2, 0)
	for y = 0, height - 1 do
		readRow(blue, red, small, low, y, reds, greens, blues)
		local grains = (y % GRAIN_SIDE) * GRAIN_SIDE + 1
		local x, to = 0, y * width * 4
		local r0, g0, b0 = reds[1], greens[1], blues[1]
		local r1, g1, b1 = reds[2], greens[2], blues[2]
		for i = 3, small + 2 do -- two points at a time: they share the middle one of three points of colour
			local r2, g2, b2 = reds[i], greens[i], blues[i]
			local r, g, b = 3 * r1, 3 * g1, 3 * b1
			local bright = buffer.readf32(light, to) + GRAIN[grains + x]
			buffer.writeu32(pixels, to, math.floor(math.clamp(bright + r + r0, 0, 255)) + math.floor(math.clamp(bright + g + g0, 0, 255)) * 0x100 + math.floor(math.clamp(bright + b + b0, 0, 255)) * 0x10000 + 0xFF000000)
			bright = buffer.readf32(light, to + 4) + GRAIN[grains + x + 1]
			buffer.writeu32(pixels, to + 4, math.floor(math.clamp(bright + r + r2, 0, 255)) + math.floor(math.clamp(bright + g + g2, 0, 255)) * 0x100 + math.floor(math.clamp(bright + b + b2, 0, 255)) * 0x10000 + 0xFF000000)
			r0, g0, b0, r1, g1, b1 = r1, g1, b1, r2, g2, b2
			to += 8
			x = (x + 2) % GRAIN_SIDE
		end
		if cover then
			for at = y * width * 4, to - 4, 4 do
				buffer.writeu8(pixels, at + 3, math.floor(math.clamp((buffer.readf32(cover, at) - 6) * (255 / 243) + 0.5, 0, 255)))
			end
		end
		if y % ROWS_AT_ONCE == ROWS_AT_ONCE - 1 then
			breathe()
		end
	end
	return { pixels = pixels, width = width, height = height, notes = notes }
end

-- Gives an editable object to the engine and keeps only what it made of it. Yields.
function SkyCodec.keep(create: () -> any, fill: (any) -> ()): Content
	local deadline = os.clock() + PATIENCE_SECONDS
	local object = create()
	while object == nil and os.clock() < deadline do
		task.wait(0.25)
		object = create()
	end
	assert(object, "no memory for an editable object")
	local ok, result = pcall(function()
		fill(object)
		local status, content = AssetService:CreateDataModelContentAsync(Content.fromObject(object))
		assert(status == Enum.CreateContentResult.Success and content, `the engine refused it: {status.Name}`)
		return content
	end)
	object:Destroy()
	assert(ok, result)
	return result :: Content
end

-- Pixels to a picture that a Sky or a MeshPart can show. Yields.
function SkyCodec.picture(pixels: buffer, width: number, height: number): Content
	local size = Vector2.new(width, height)
	return SkyCodec.keep(function()
		return AssetService:CreateEditableImage({ Size = size })
	end, function(image: EditableImage)
		image:WritePixelsBuffer(Vector2.zero, size, pixels)
	end)
end

return SkyCodec

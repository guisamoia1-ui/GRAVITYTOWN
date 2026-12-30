--!strict
-- CargoPlate: the load in hand, in the lower left corner (board GT-B01-HUD-03): the parcel, CARGO and 1 / 1, and under the
-- word what is worth knowing about it: an open lock, its condition, the time of an express. Only there while carrying.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local BrassKit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("BrassKit"))

local LARGE, SMALL = Vector2.new(236, 60), Vector2.new(168, 42)

local JOLT_SECONDS = 0.55

local CargoPlate = {}
local joltedAt = -10

-- The load took a hard landing: the plate shakes once and its line burns red for a moment.
function CargoPlate.jolt()
	joltedAt = os.clock()
end

-- Returns the function that shows it: `detail` is the small line ("" for none), nil when nothing is carried. On a phone it
-- hangs under the card at `under`, because the lower left corner is the thumb's. It says where it ends.
function CargoPlate.create(gui: ScreenGui): (detail: string?, alarm: boolean, under: Vector2?) -> number
	local plate = Instance.new("Frame")
	plate.Name = "CargoPlate"
	plate.BackgroundTransparency = 1
	plate.Visible = false
	plate.Parent = gui
	local theme = BrassKit.theme()
	local word = BrassKit.text(plate, "Word", 18, theme.ink)
	word.Text = UptownStrings.get("hud.cargo")
	local line = BrassKit.text(plate, "Detail", 12, theme.wine)
	local count = BrassKit.text(plate, "Count", 20, theme.cream)
	count.Text = UptownStrings.get("hud.cargo.count")
	line.TextTruncate = Enum.TextTruncate.AtEnd
	for _, label in { word, line, count } do
		label.ZIndex = 6
	end
	local fieldLeft, fieldRight = 0, 0 -- of the cream field, at half height

	BrassKit.skin(plate, function(layer, size, now)
		theme = now
		local width, height = size.X, size.Y
		local large = height > 50
		local rim, middle = if large then 4 else 3, height / 2
		BrassKit.plate(layer, 1, 1, width - 2, height - 2, now.wine, now, { cut = "SLANT", corner = if large then 12 else 8, thickness = if large then 2.5 else 2, plain = true })
		local top, foot = math.round(width * 0.735), math.round(width * 0.655) -- the slanted end of the field
		BrassKit.shape(layer, { Vector2.new(middle, rim), Vector2.new(top, rim), Vector2.new(foot, height - rim), Vector2.new(middle, height - rim) }, now.cream)
		BrassKit.line(layer, { Vector2.new(top, rim - 1), Vector2.new(foot, height - rim + 1) }, 2, now.metal, 2)
		BrassKit.disc(layer, middle, middle, middle, now.line, 3)
		BrassKit.gradient(BrassKit.disc(layer, middle, middle, middle - 1, Color3.new(1, 1, 1), 4), BrassKit.metalOf(now), 55)
		BrassKit.gradient(BrassKit.disc(layer, middle, middle, middle - rim, Color3.new(1, 1, 1), 5), ColorSequence.new(now.wineLight, now.wineDeep), 70)
		BrassKit.parcel(layer, middle, middle, height * 0.5, now, 6)
		fieldLeft, fieldRight = height + 3, (top + foot) / 2 - 5
		word.TextColor3, count.TextColor3 = now.ink, now.cream
		word.TextSize, line.TextSize, count.TextSize = if large then 18 else 13, if large then 12 else 10, if large then 20 else 14
		count.Position, count.Size = UDim2.fromOffset((top + foot) / 2 + 2, 0), UDim2.fromOffset(width - (top + foot) / 2 - 6, height)
	end)

	return function(detail, alarm, under)
		plate.Visible = detail ~= nil
		if detail == nil then
			return 0
		end
		local size = if under then SMALL else LARGE
		plate.Size = UDim2.fromOffset(size.X, size.Y)
		if under then
			plate.AnchorPoint = Vector2.zero
			plate.Position = UDim2.fromOffset(under.X, under.Y)
		else
			plate.AnchorPoint = Vector2.new(0, 1)
			plate.Position = UDim2.new(0, 14, 1, -14)
		end
		local jolt = math.clamp(1 - (os.clock() - joltedAt) / JOLT_SECONDS, 0, 1)
		plate.Rotation = if GuiService.ReducedMotionEnabled then 0 else 5 * jolt * math.sin(os.clock() * 48)
		line.Text = detail
		line.Visible = detail ~= ""
		line.TextColor3 = if alarm or jolt > 0 then theme.alarm else theme.wine
		local room = fieldRight - fieldLeft
		local share = if line.Visible then 0.56 else 1
		word.Position, word.Size = UDim2.fromOffset(fieldLeft, if line.Visible then 3 else 0), UDim2.new(0, room, share, 0)
		line.Position, line.Size = UDim2.new(0, fieldLeft, 0.52, 0), UDim2.new(0, room, 0.36, 0)
		return if under then under.Y + size.Y else 0
	end
end

return CargoPlate

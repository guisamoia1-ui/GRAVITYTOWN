--!strict
-- Toasts: short messages, one at a time, under the gauge. A delivery is a cream receipt that gets its red stamp; anything
-- else is a small plate, and a place that was found is a card with its picture (board GT-P03-UI-01, panel 5). Good news queue
-- up, because one delivery can bring a receipt, a licence and the end of the shift at once. A refusal answers what was just
-- pressed, so it goes first.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local BrassKit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("BrassKit"))
local BoardKit = require(script.Parent.BoardKit)
local Engravings = require(script.Parent.Engravings)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local SECONDS = { good = 3.5, bad = 2.5, long = 6 }
local SHARED_SECONDS = 2.2 -- of a good message while another one waits behind it
local STAMP_AFTER, STAMP_SECONDS = 0.25, 0.16 -- the receipt lies there for a moment, then the stamp comes down
local STAMP_FROM = 1.7 -- times its size

type Toast = { heading: string, text: string, good: boolean, left: number, shown: boolean, receipt: boolean, age: number, kind: string?, found: { id: string, group: string }? }

export type Toasts = {
	say: (heading: string, text: string, good: boolean, seconds: number?) -> (),
	receipt: (id: string?, reward: string, detail: string, kind: string?) -> (),
	found: (id: string, group: string, name: string, tally: string) -> (),
	show: (deltaTime: number, at: Vector2, width: number, compact: boolean) -> (),
	isShown: () -> boolean,
}

local Toasts = {}

Toasts.SECONDS = SECONDS

function Toasts.create(gui: ScreenGui): Toasts
	local toast = UiKit.plate(gui, "Toast")
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.AutomaticSize = Enum.AutomaticSize.XY
	toast.Visible = false
	toast.ZIndex = 4
	UiKit.pad(toast, 18, 7)
	UiKit.stack(toast, 1).HorizontalAlignment = Enum.HorizontalAlignment.Center
	local limits: { UISizeConstraint } = {} -- a long message breaks into lines instead of leaving its place
	local toastTitle = UiKit.text(toast, "Title", 14, true)
	local toastText = UiKit.text(toast, "Text", 20, true, C.gold)
	for order, label in { toastTitle, toastText } do
		label.LayoutOrder = order
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.Size = UDim2.fromOffset(0, 0)
		label.AutomaticSize = Enum.AutomaticSize.XY
		local limit = Instance.new("UISizeConstraint")
		limit.Parent = label
		table.insert(limits, limit)
	end

	local slip = Instance.new("Frame")
	slip.Name = "Receipt"
	slip.AnchorPoint = Vector2.new(0.5, 0)
	slip.BackgroundTransparency = 1
	slip.Visible = false
	slip.ZIndex = 4
	slip.Parent = gui
	local theme = BrassKit.theme()
	local slipTitle = BrassKit.text(slip, "Title", 13, theme.ink)
	slipTitle.Text = UptownStrings.get("hud.receipt")
	local slipReward = BrassKit.text(slip, "Reward", 19, theme.ink)
	local slipDetail = BrassKit.text(slip, "Detail", 12, theme.ink, true)
	for _, label in { slipTitle, slipReward, slipDetail } do
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.ZIndex = 3
	end
	BrassKit.skin(slip, function(layer, size, now)
		BrassKit.plate(layer, 1, 1, size.X - 2, size.Y - 2, now.cream, now, { corner = 7, thickness = 2 })
		for row = 1, 3 do -- the ruled lines of the form
			BrassKit.box(layer, 14, math.round(size.Y * (0.12 + row * 0.24)), size.X - 28, 1, now.creamShade, 2)
		end
	end)
	local stamp = Instance.new("TextLabel")
	stamp.Name = "Stamp"
	stamp.AnchorPoint = Vector2.new(0.5, 0.5)
	stamp.BackgroundTransparency = 1
	stamp.FontFace = BrassKit.Bold
	stamp.Text = UptownStrings.get("toast.receipt")
	stamp.Rotation = -13
	stamp.ZIndex = 5
	stamp.Parent = slip
	BrassKit.round(stamp, 5)
	local stampEdge = Instance.new("UIStroke")
	stampEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stampEdge.Thickness = 3
	stampEdge.Parent = stamp
	BrassKit.onTheme(function(now)
		theme = now
		slipTitle.TextColor3, slipReward.TextColor3, slipDetail.TextColor3 = now.wine, now.ink, now.ink
		stamp.TextColor3, stampEdge.Color = now.alarm, now.alarm
	end)

	-- What was found: its picture engraved in gold, a tick, its name, and the line of the log.
	local card = Instance.new("Frame")
	card.Name = "Found"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.BackgroundTransparency = 1
	card.Visible = false
	card.ZIndex = 4
	card.Parent = gui
	local drawnId = "ORBIT"
	local redrawCard = BrassKit.skin(card, function(layer, size, now)
		BrassKit.plate(layer, 0, 0, size.X, size.Y, BoardKit.NAVY, now, { cut = "SLANT", corner = 10, thickness = 2 })
		local picture = size.Y * 1.3
		BrassKit.plate(layer, 9, 9, picture, size.Y - 18, BoardKit.NAVY_LIGHT, now, { cut = "SLANT", corner = 7, thickness = 1, plain = true, order = 2 })
		Engravings.draw(layer, drawnId, 15, 14, picture - 12, size.Y - 28, BrassKit.metalOf(now), 4)
		BoardKit.badge(layer, "CHECK", picture + 7, 11, size.Y * 0.12, BoardKit.GLOW, now, 5)
		BoardKit.sign(layer, "BOOK", picture + 9 + size.Y * 0.24, size.Y * 0.76, size.Y * 0.26, now.cream, 4)
		BrassKit.box(layer, picture + 22, math.round(size.Y * 0.56), size.X - picture - 36, 1, now.metalDark, 3)
	end)
	local foundKind = UiKit.text(card, "Kind", 12, true, C.gold)
	local foundName = UiKit.text(card, "Name", 19, true)
	local foundLog = UiKit.text(card, "Log", 12, true)
	local foundTally = UiKit.text(card, "Tally", 12, false, C.muted)
	for _, label in { foundKind, foundName, foundLog, foundTally } do
		label.TextWrapped, label.TextTruncate, label.ZIndex = false, Enum.TextTruncate.AtEnd, 3
	end

	local waiting: { Toast } = {}
	local paid: { [string]: boolean } = {} -- one delivery is one receipt, whatever the network does

	local function say(heading: string, text: string, good: boolean, seconds: number?)
		local entry: Toast = { heading = heading, text = text, good = good, left = seconds or (if good then SECONDS.good else SECONDS.bad), shown = false, receipt = false, age = 0 }
		if good then
			table.insert(waiting, entry)
			return
		end
		if waiting[1] and not waiting[1].good then
			table.remove(waiting, 1)
		end
		table.insert(waiting, 1, entry)
	end

	local function receipt(id: string?, reward: string, detail: string, kind: string?)
		if id then
			if paid[id] then
				return
			end
			paid[id] = true
		end
		table.insert(waiting, { heading = detail, text = reward, good = true, left = SECONDS.good, shown = false, receipt = true, age = 0, kind = kind })
	end

	local function found(id: string, group: string, name: string, tally: string)
		table.insert(waiting, { heading = name, text = tally, good = true, left = SECONDS.good + 1, shown = false, receipt = false, age = 0, found = { id = id, group = group } })
	end

	local function showFound(now: Toast, place: { id: string, group: string }, width: number, compact: boolean)
		local high = if compact then 82 else 104
		local wide = math.min(width, if compact then 300 else 388)
		card.Size = UDim2.fromOffset(wide, high)
		if drawnId ~= place.id then
			drawnId = place.id
			redrawCard()
		end
		local left = high * 1.3 + 22
		foundKind.TextSize, foundName.TextSize, foundLog.TextSize, foundTally.TextSize = if compact then 11 else 13, if compact then 15 else 20, if compact then 10 else 12, if compact then 11 else 13
		foundKind.Position, foundKind.Size = UDim2.new(0, left + 8, 0.1, 0), UDim2.new(1, -left - 18, 0.16, 0)
		foundName.Position, foundName.Size = UDim2.new(0, left, 0.27, 0), UDim2.new(1, -left - 12, 0.26, 0)
		local beside = left + high * 0.27
		foundLog.Position, foundLog.Size = UDim2.new(0, beside, 0.6, 0), UDim2.new(1, -beside - 12, 0.15, 0)
		foundTally.Position, foundTally.Size = UDim2.new(0, beside, 0.76, 0), UDim2.new(1, -beside - 12, 0.16, 0)
		foundKind.Text = UptownStrings.get(`found.{place.group}`)
		foundName.Text, foundTally.Text = now.heading, now.text
		foundLog.Text = UptownStrings.get("found.log")
	end

	local function showSlip(now: Toast, width: number, compact: boolean)
		local wide = math.min(width, if compact then 270 else 344)
		local high = if compact then 70 else 86
		slip.Size = UDim2.fromOffset(wide, high)
		local mark = if compact then 88 else 118 -- the corner of the stamp
		slipTitle.TextSize, slipReward.TextSize, slipDetail.TextSize = if compact then 11 else 15, if compact then 14 else 20, if compact then 11 else 14
		slipTitle.Position, slipTitle.Size = UDim2.new(0, 14, 0.1, 0), UDim2.new(1, -28, 0.24, 0)
		slipReward.Position, slipReward.Size = UDim2.new(0, 14, 0.36, 0), UDim2.new(1, -mark - 22, 0.28, 0)
		slipDetail.Position, slipDetail.Size = UDim2.new(0, 14, 0.66, 0), UDim2.new(1, -mark - 22, 0.22, 0)
		slipReward.Text, slipDetail.Text = now.text, now.heading
		-- What is not a delivery has a heading and a stamp of its own.
		local own = now.kind ~= nil and UptownStrings.has(`stamp.{now.kind}`)
		slipTitle.Text = UptownStrings.get(if own then `slip.{now.kind}` else "hud.receipt")
		stamp.Text = UptownStrings.get(if own then `stamp.{now.kind}` else "toast.receipt")
		local share = if GuiService.ReducedMotionEnabled then 1 else math.clamp((now.age - STAMP_AFTER) / STAMP_SECONDS, 0, 1)
		local scale = STAMP_FROM + (1 - STAMP_FROM) * share
		stamp.Position = UDim2.new(1, -mark / 2 - 10, 0.56, 0)
		stamp.Size = UDim2.fromOffset(mark * scale, (if compact then 25 else 32) * scale)
		stamp.TextSize = math.round((if compact then 12 else 16) * scale)
		stamp.TextTransparency = 1 - share * 0.94
		stampEdge.Transparency = stamp.TextTransparency
	end

	local function show(deltaTime: number, at: Vector2, width: number, compact: boolean)
		local now = waiting[1]
		toast.Visible = now ~= nil and not now.receipt and now.found == nil
		slip.Visible = now ~= nil and now.receipt
		card.Visible = now ~= nil and now.found ~= nil
		if now == nil then
			return
		end
		now.age += deltaTime
		if now.receipt then
			slip.Position = UDim2.fromOffset(at.X, at.Y)
			showSlip(now, width, compact)
		elseif now.found then
			card.Position = UDim2.fromOffset(at.X, at.Y)
			showFound(now, now.found, width, compact)
		else
			toast.Position = UDim2.fromOffset(at.X, at.Y)
			for _, limit in limits do
				limit.MaxSize = Vector2.new(math.max(width - 36, 60), math.huge)
			end
			toastTitle.Text = now.heading
			toastTitle.Visible = now.heading ~= ""
			toastText.Text = now.text
			toastText.TextSize = if now.good and not compact then 21 elseif compact then 15 else 17
			toastText.TextColor3 = if now.good then C.gold else C.cream
			toastTitle.TextColor3 = C.cream
			toast.BackgroundColor3 = if now.good then C.plate else C.red
		end
		-- A receipt that a refusal pushed aside was already read: its time keeps running, so the two never add up and whoever
		-- received the box still gets to say thank you.
		local behind = waiting[2]
		if not now.good and behind and behind.shown then
			behind.left -= deltaTime
			if behind.left <= 0 then
				table.remove(waiting, 2)
			end
		end
		now.shown = true
		now.left = math.min(now.left - deltaTime, if waiting[2] then SHARED_SECONDS else math.huge)
		if now.left <= 0 then
			table.remove(waiting, 1)
		end
	end

	return {
		say = say,
		receipt = receipt,
		found = found,
		show = show,
		isShown = function()
			return toast.Visible or slip.Visible or card.Visible
		end,
	}
end

return Toasts

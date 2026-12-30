--!strict
-- ChoiceScreen: what somebody sees before they have an avatar: a word while their courier file is being found, and for a new
-- courier the one choice of this game, Uptown or Downtown. Each side shows a picture taken in the place itself, with this
-- player's own avatar in front of it.
--
-- A new courier plays the Courier's Trial first: the screen opens for it, and comes back afterwards with what their answers
-- lean to. That is advice: both doors are open, and nothing is taken before somebody has said yes to it by name.
--
-- It only asks. The server takes one of two names, once, and the screen goes away when it has put the courier in the world.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Regions = require(GravityTown:WaitForChild("Regions"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local Descent = require(script.Parent.Descent)
local Side = require(script.Parent.Side)
local UiKit = require(script.Parent.UiKit)
local UptownArt = require(script.Parent.UptownArt)
local WardArt = require(script.Parent.WardArt)

local C = UiKit.Colors
local LOOKS: { [string]: { picture: string, plate: Color3, edge: Color3, button: Color3 } } = {
	UPTOWN = { picture = "ViewUptown", plate = Color3.fromRGB(24, 62, 66), edge = Color3.fromRGB(226, 190, 112), button = Color3.fromRGB(31, 115, 108) },
	DOWNTOWN = { picture = "ViewDowntown", plate = Color3.fromRGB(48, 28, 30), edge = Color3.fromRGB(181, 113, 60), button = Color3.fromRGB(122, 36, 48) },
}
local LINES = 3
local FADE_SECONDS = 0.5
local AVATAR_PATIENCE_SECONDS = 6 -- the screen does not wait longer than this for an avatar that is on its way
local TOWN_PATIENCE_SECONDS = 9 -- nor longer than this for the place of arrival to be drawn: the first thing seen is the town, not its boxes
local QUIET_SECONDS = 1 -- a file found sooner than this needs no word
local LAST_WORDS_SECONDS = 3.6 -- after the last answer of the trial somebody still replies
local VEIL = 0.22 -- how much of the city shows behind the cards after the trial
-- The cards are drawn for one of three shapes of screen and scaled to it.
local WIDE = { size = Vector2.new(880, 540), card = Vector2.new(424, 380), picture = 204, stacked = false, lines = 3 }
local LOW = { size = Vector2.new(720, 336), card = Vector2.new(348, 272), picture = 108, stacked = false, lines = 3 } -- a phone on its side
local TALL = { size = Vector2.new(360, 660), card = Vector2.new(344, 232), picture = 112, stacked = true, lines = 1 }

local ChoiceScreen = {}

type Card = { ribbon: TextLabel, frame: Frame, picture: ImageLabel, view: ViewportFrame, name: TextLabel, tag: TextLabel, lines: { TextLabel }, button: TextButton }

local cards: { [string]: Card } = {}
local chosen: string? = nil

function ChoiceScreen.getChosen(): string?
	return chosen
end

-- Which side the player is looking at; nil goes back to both.
function ChoiceScreen.pick(side: string?)
	chosen = side
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = nil -- `update` puts it on what can be pressed now
	end
end

function ChoiceScreen.join()
	if chosen then
		Courier.request("CHOOSE", chosen)
	end
end

local function makeCard(parent: Instance, side: string): Card
	local look = LOOKS[side]
	local frame = UiKit.plate(parent, side)
	frame.BackgroundColor3, frame.BackgroundTransparency = look.plate, 0;
	(frame:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = look.edge
	local picture = Instance.new("ImageLabel")
	picture.Name = "Picture"
	picture.BackgroundColor3 = look.edge:Lerp(look.plate, 0.6)
	picture.BorderSizePixel = 0
	picture.ScaleType = Enum.ScaleType.Crop
	UiKit.round(picture, 10)
	picture.Parent = frame
	local view = Instance.new("ViewportFrame")
	view.Name = "Avatar"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient, view.LightColor = Color3.fromRGB(150, 140, 135), if side == "UPTOWN" then Color3.fromRGB(255, 244, 225) else Color3.fromRGB(255, 200, 140)
	view.LightDirection = Vector3.new(-0.5, -0.8, 0.6)
	view.Parent = picture
	local ribbon = UiKit.text(picture, "Leaning", 14, true, Color3.fromRGB(44, 30, 18))
	ribbon.BackgroundTransparency, ribbon.BackgroundColor3 = 0, Color3.fromRGB(236, 200, 122)
	ribbon.AnchorPoint, ribbon.Position = Vector2.new(0, 1), UDim2.fromScale(0, 1)
	ribbon.Size, ribbon.TextXAlignment, ribbon.ZIndex = UDim2.new(1, 0, 0, 24), Enum.TextXAlignment.Center, 3
	ribbon.Text = UptownStrings.get("choice.leaning")
	ribbon.Visible = false
	local name = UiKit.text(frame, "Name", 21, true, C.gold)
	name.Text = UptownStrings.get(`choice.{side}`)
	local tag = UiKit.text(frame, "Tag", 14, true)
	tag.Text = UptownStrings.get(`choice.{side}.tag`)
	local lines = {}
	for index = 1, LINES do
		local line = UiKit.text(frame, `Line{index}`, 13, false, Color3.fromRGB(226, 216, 200))
		line.Text = UptownStrings.get(`choice.{side}.{index}`)
		table.insert(lines, line)
	end
	local button = UiKit.button(frame, "Button", 16)
	button.BackgroundColor3 = look.button
	button.Text = UptownStrings.get(`choice.{side}.take`)
	button.Activated:Connect(function()
		ChoiceScreen.pick(side)
	end)
	task.spawn(function()
		local content = UptownArt.picture(look.picture)
		if content then
			picture.ImageContent = content
		end
	end)
	return { ribbon = ribbon, frame = frame, picture = picture, view = view, name = name, tag = tag, lines = lines, button = button }
end

-- This player's own avatar on both cards. Without it (a test client, or the service does not answer) the pictures are enough.
local function showAvatar()
	local ok, model = pcall(function(): any
		return (Players :: any):CreateHumanoidModelFromUserIdAsync(math.max(1, Players.LocalPlayer.UserId))
	end)
	if not ok or model == nil then
		return
	end
	for _, card in cards do
		local copy = model:Clone()
		copy:PivotTo(CFrame.new())
		local world = Instance.new("WorldModel")
		copy.Parent = world
		world.Parent = card.view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 24
		local middle, size = copy:GetBoundingBox()
		local far = size.Y / 2 / math.tan(math.rad(12)) * 1.18
		camera.CFrame = CFrame.lookAt(middle.Position + Vector3.new(-0.35, 0.1, -1).Unit * far, middle.Position)
		camera.Parent = card.view
		card.view.CurrentCamera = camera
	end
	model:Destroy()
end

local function lay(shape: typeof(WIDE), sheet: Frame)
	sheet.Size = UDim2.fromOffset(shape.size.X, shape.size.Y)
	local top = if shape == WIDE then 84 else 58
	for index, side in Regions.Order do
		local card = cards[side]
		card.frame.Size = UDim2.fromOffset(shape.card.X, shape.card.Y)
		card.frame.Position = if shape.stacked
			then UDim2.fromOffset((shape.size.X - shape.card.X) / 2, top + (index - 1) * (shape.card.Y + 12))
			else UDim2.fromOffset(if index == 1 then 0 else shape.size.X - shape.card.X, top)
		card.picture.Size = UDim2.new(1, 0, 0, shape.picture)
		local y = shape.picture + 8
		card.name.Position, card.name.Size = UDim2.fromOffset(14, y), UDim2.new(1, -28, 0, 24)
		card.tag.Position, card.tag.Size = UDim2.fromOffset(14, y + 25), UDim2.new(1, -28, 0, 18)
		for number, line in card.lines do
			line.Visible = number <= shape.lines
			line.Position, line.Size = UDim2.fromOffset(14, y + 28 + number * 18), UDim2.new(1, -28, 0, 18)
		end
		card.button.AnchorPoint = Vector2.new(0.5, 1)
		card.button.Position, card.button.Size = UDim2.new(0.5, 0, 1, -8), UDim2.new(1, -28, 0, 40)
	end
end

function ChoiceScreen.start()
	if Side.get() then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ChoiceScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ClipToDeviceSafeArea = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	local cover = Instance.new("CanvasGroup")
	cover.Name = "Cover"
	-- Out to the edges of the glass, beside the camera of a phone as well; what it holds is laid out in its middle.
	cover.AnchorPoint, cover.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	cover.Size = UDim2.new(1, 240, 1, 160)
	cover.BackgroundColor3 = Color3.fromRGB(14, 20, 23)
	cover.BorderSizePixel = 0
	cover.Active = true -- nothing behind it can be pressed
	cover.Parent = gui

	-- While the town behind it is being drawn, the screen shows a picture of it.
	local scene = Instance.new("ImageLabel")
	scene.Name = "Scene"
	scene.Size, scene.BackgroundTransparency, scene.ScaleType = UDim2.fromScale(1, 1), 1, Enum.ScaleType.Crop
	scene.ImageColor3 = Color3.fromRGB(150, 145, 140)
	scene.Visible = false
	scene.Parent = cover

	local waiting = UiKit.text(cover, "Waiting", 20, true, C.gold)
	waiting.AnchorPoint = Vector2.new(0.5, 0.5)
	waiting.Position, waiting.Size = UDim2.fromScale(0.5, 0.5), UDim2.new(1, -280, 0, 60)
	waiting.TextXAlignment = Enum.TextXAlignment.Center

	local sheet = Instance.new("Frame")
	sheet.Name = "Sheet"
	sheet.AnchorPoint = Vector2.new(0.5, 0.5)
	sheet.Position = UDim2.fromScale(0.5, 0.5)
	sheet.BackgroundTransparency = 1
	sheet.Visible = false
	sheet.Parent = cover
	local scale = Instance.new("UIScale")
	scale.Parent = sheet
	local title = UiKit.text(sheet, "Title", 26, true, C.gold)
	title.Size, title.TextXAlignment = UDim2.new(1, 0, 0, 32), Enum.TextXAlignment.Center
	title.Text = UptownStrings.get("choice.title")
	local about = UiKit.text(sheet, "About", 15, false)
	about.Position, about.Size, about.TextXAlignment = UDim2.fromOffset(0, 32), UDim2.new(1, 0, 0, 22), Enum.TextXAlignment.Center
	for _, side in Regions.Order do
		cards[side] = makeCard(sheet, side)
	end
	local picked = UiKit.text(sheet, "Picks", 13, false, C.muted) -- what was answered, under the cards
	picked.AnchorPoint, picked.Position, picked.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 62)
	picked.TextXAlignment, picked.TextYAlignment = Enum.TextXAlignment.Center, Enum.TextYAlignment.Center

	-- The second step: once more, by name, because it is for good.
	local veil = Instance.new("Frame")
	veil.Name = "Veil"
	veil.Size, veil.BackgroundColor3, veil.BackgroundTransparency = UDim2.fromScale(1, 1), cover.BackgroundColor3, 0.35
	veil.BorderSizePixel, veil.ZIndex, veil.Active, veil.Visible = 0, 2, true, false
	veil.Parent = cover
	local sure = UiKit.plate(cover, "Sure")
	sure.AnchorPoint, sure.Position, sure.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(400, 190)
	sure.BackgroundTransparency = 0
	sure.ZIndex = 3
	sure.Visible = false
	UiKit.pad(sure, 18, 14)
	local sureScale = Instance.new("UIScale")
	sureScale.Parent = sure
	local question = UiKit.text(sure, "Question", 20, true, C.gold)
	question.Size = UDim2.new(1, 0, 0, 50)
	local forGood = UiKit.text(sure, "ForGood", 14, false)
	forGood.Position, forGood.Size = UDim2.fromOffset(0, 54), UDim2.new(1, 0, 0, 40)
	local join = UiKit.button(sure, "Join", 17)
	join.AnchorPoint, join.Position, join.Size = Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.new(0.6, -6, 0, 50)
	join.Activated:Connect(ChoiceScreen.join)
	local back = UiKit.button(sure, "Back", 15)
	back.AnchorPoint, back.Position, back.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(0.4, -6, 0, 50)
	back.Text = UptownStrings.get("choice.back")
	back.Activated:Connect(function()
		ChoiceScreen.pick(nil)
	end)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	UptownArt.setCovered(true)

	local startedAt, knownAt = os.clock(), nil :: number?
	local asked, shape = false, nil :: any
	local tried = false -- the trial was played on this visit
	local guest: Model? = nil -- the avatar that played it; after the choice another one arrives
	local askAt: number? = nil
	local fallen = false -- the way down has begun
	local connection: RBXScriptConnection

	-- Opens the screen once the courier stands in the city of this side. Returns true when it is open.
	local function reveal(side: string, deltaTime: number): boolean
		if knownAt == nil then
			knownAt = os.clock()
			task.spawn(function()
				local picture = UptownArt.picture(LOOKS[side].picture)
				if picture then
					scene.ImageContent = picture
					scene.Visible = true
				end
			end)
		end
		local since = os.clock() - (knownAt :: number)
		local character = Players.LocalPlayer.Character
		local stands = character ~= nil and character ~= guest and character:FindFirstChild("HumanoidRootPart") ~= nil
		sheet.Visible, sure.Visible, veil.Visible = false, false, false
		waiting.Visible = since > QUIET_SECONDS
		waiting.Text = UptownStrings.get(if stands then `choice.opening.{side}` else "choice.arriving")
		if if stands then WardArt.isHomeShown() or since > TOWN_PATIENCE_SECONDS else since > AVATAR_PATIENCE_SECONDS then
			cover.GroupTransparency = math.min(1, cover.GroupTransparency + deltaTime / (if GuiService.ReducedMotionEnabled then 0.01 else FADE_SECONDS))
			cover.Active = false
			UptownArt.setCovered(false)
		end
		return cover.GroupTransparency >= 1
	end

	connection = RunService.PreRender:Connect(function(deltaTime)
		local size = gui.AbsoluteSize
		local save = Courier.getSave()
		local side = Side.get()
		if side then
			-- Chosen, or known all the time: the screen opens when the courier stands in the world. Whoever has just chosen the
			-- Undertow goes down to it.
			if side == "DOWNTOWN" and chosen ~= nil and not fallen then
				fallen = true
				UptownArt.setCovered(true)
				Descent.play(function()
					UptownArt.setCovered(false)
				end)
			elseif not fallen then
				Descent.discard()
			end
			if fallen then
				cover.GroupTransparency += deltaTime / 0.35
				if cover.GroupTransparency >= 1 then
					connection:Disconnect()
					gui:Destroy()
				end
				return
			end
			cover.BackgroundTransparency = math.max(0, cover.BackgroundTransparency - deltaTime)
			if reveal(side, deltaTime) then
				connection:Disconnect()
				gui:Destroy()
			end
			return
		end
		if save.choice == "TRIAL" then
			tried = true
			if cover.Visible and reveal("UPTOWN", deltaTime) then
				cover.Visible, scene.Visible = false, false
				cover.BackgroundTransparency = VEIL
			end
			return
		elseif tried and save.choice ~= nil then
			if askAt == nil then
				guest, knownAt = Players.LocalPlayer.Character, nil
				askAt = os.clock() + (if #(save.picks or {}) > 0 and (save.picks :: any)[3] ~= "" then LAST_WORDS_SECONDS else 0)
				task.spawn(Descent.prepare)
			end
			if os.clock() < (askAt :: number) then
				return
			end
			cover.Visible, cover.Active = true, true
			cover.GroupTransparency = math.max(0, cover.GroupTransparency - deltaTime / FADE_SECONDS)
		end
		local choosing = save.choice ~= nil
		waiting.Visible = not choosing and os.clock() - startedAt > QUIET_SECONDS
		waiting.Text = UptownStrings.get(if save.status == "WAITING" then "save.WAITING" else "save.LOADING")
		sheet.Visible = choosing
		if not choosing then
			return
		end
		if not asked then
			asked = true
			task.spawn(showAvatar)
		end
		local now = if size.X < size.Y then TALL elseif size.Y < 460 then LOW else WIDE
		if now ~= shape then
			shape = now
			lay(shape, sheet)
		end
		scale.Scale = math.min(1.35, (size.X - 24) / shape.size.X, (size.Y - 24) / shape.size.Y)
		sureScale.Scale = math.clamp(math.min((size.X - 24) / 400, (size.Y - 24) / 190), 0.5, 1.2)
		about.Text = UptownStrings.get(
			if save.status == "GUEST"
				then "choice.guest"
				elseif save.choice == "FAILED" then "choice.failed"
				elseif save.leaning then `choice.about.{save.leaning}`
				elseif tried then "choice.about.free"
				else "choice.about"
		)
		for name, card in cards do
			card.ribbon.Visible = save.leaning == name
		end
		local list = {}
		for act, pick in save.picks or {} do
			if pick ~= "" then
				table.insert(list, UptownStrings.get("choice.pick", { trial = UptownStrings.get(`trial.{act}`), answer = UptownStrings.get(`trial.{act}.{pick}`) }))
			end
		end
		picked.Text = table.concat(list, "\n")
		picked.Visible = shape == WIDE
		about.TextColor3 = if save.status == "GUEST" or save.choice == "FAILED" then C.redText else C.cream
		sure.Visible, veil.Visible = chosen ~= nil, chosen ~= nil
		if chosen then
			local saving = save.choice == "SAVING"
			question.Text = UptownStrings.get("choice.sure", { side = UptownStrings.get(`choice.{chosen}`) })
			forGood.Text = UptownStrings.get(if saving then "choice.saving" elseif save.choice == "FAILED" then "choice.failed" else "choice.forgood")
			forGood.TextColor3 = if save.choice == "FAILED" then C.redText else C.cream
			join.Text = UptownStrings.get(if save.choice == "FAILED" then "choice.again" else "choice.join")
			join.BackgroundColor3 = if saving then C.disabled else LOOKS[chosen].button
			join.Active, back.Active = not saving, not saving
		end
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and GuiService.SelectedObject == nil then
			GuiService.SelectedObject = if chosen then join else cards[Regions.Order[1]].button
		end
		for _, card in cards do
			card.button.Active, card.button.Selectable = chosen == nil, chosen == nil
		end
	end)
end

return ChoiceScreen

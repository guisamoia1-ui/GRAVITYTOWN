--!strict
-- TrialGuide: leads a new courier through the Courier's Trial (TrialRules): who says what, the crate that lies on the
-- footbridge, the card with the two answers, and the way past all of it. Card, map, marker and action button follow the same
-- view as any other work (Courier.view). It decides nothing: the server checks every step, and the answers lie there.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("WorldRegistry"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Regions = require(GravityTown:WaitForChild("Regions"))
local TrialRules = require(GravityTown:WaitForChild("TrialRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local SyncGate = require(lab:WaitForChild("SyncGate"))
local Chimes = require(script.Parent.Chimes)
local Courier = require(script.Parent.Courier)
local Dialogue = require(script.Parent.Dialogue)
local ShiftGuide = require(script.Parent.ShiftGuide)
local Townsfolk = require(script.Parent.Townsfolk)
local UiKit = require(script.Parent.UiKit)
local UptownArt = require(script.Parent.UptownArt)
local Vista = require(script.Parent.Vista)
local WardArt = require(script.Parent.WardArt)

-- Said when this beat begins; the answers have words of their own, and what a question is about stands on its card.
local LINES: { [number]: { speaker: string, key: string } } = {
	[1] = { speaker = "Clerk", key = "say.trial.1" },
	[2] = { speaker = "Clerk", key = "say.trial.2" },
	[4] = { speaker = "Hand10", key = "say.trial.4" },
	[5] = { speaker = "", key = "say.trial.5" },
	[8] = { speaker = "Warden", key = "say.trial.8" },
	[9] = { speaker = "Warden", key = "say.trial.9" },
}
-- Who answers to an answer.
local REPLIES: { [number]: { [string]: string } } = {
	[1] = { UNION = "Hand10", UNDERTOW = "Hand10" },
	[2] = { UNION = "Inspector", UNDERTOW = "Neighbour" },
	[3] = { UNION = "Sealkeeper", UNDERTOW = "Sealkeeper" },
}
local LOOKS: { [string]: { plate: Color3, edge: Color3, up: boolean } } = {
	UNION = { plate = Color3.fromRGB(31, 95, 99), edge = Color3.fromRGB(226, 190, 112), up = true },
	UNDERTOW = { plate = Color3.fromRGB(106, 36, 46), edge = Color3.fromRGB(196, 128, 72), up = false },
}
local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2 }
local SIZE = Vector2.new(600, 312)
local ASK_AFTER_SECONDS = 0.7 -- the hand is still out
local LEAVE_STUDS = 13
local SURE_SECONDS = 3
local SKIP_WIDTH = 118
local SKIP_COMPACT = 36 -- its height on a phone
local ARRIVAL_PATIENCE_SECONDS = 20

local TrialGuide = {}

local card: ScreenGui? = nil
local cardAct = 0
local crate: Folder? = nil
local askedAt = -math.huge
local quietUntil = -math.huge -- the answer is on its way: the same card does not open again

function TrialGuide.isAsking(): boolean
	return card ~= nil
end

local function closeCard()
	if card then
		card:Destroy()
		card = nil
	end
end

function TrialGuide.answer(index: number)
	local pick = TrialRules.Answers[index]
	if card and pick then
		Courier.request("TRIAL", pick)
		Chimes.play("STAMP")
		quietUntil = os.clock() + 2
		closeCard()
	end
end

-- One of the two answers: a plate in the colours of whoever would give it, with the way they look at the city.
local function answerPlate(parent: Instance, act: number, index: number): TextButton
	local pick = TrialRules.Answers[index]
	local look = LOOKS[pick]
	local button = UiKit.button(parent, pick, 16)
	button.BackgroundColor3 = look.plate
	local edge = button:FindFirstChildOfClass("UIStroke")
	if edge then
		edge.Color = look.edge
	end
	local mark = Instance.new("Frame")
	mark.Name = "Mark"
	mark.BackgroundTransparency = 1
	mark.Size, mark.Position = UDim2.fromOffset(34, 34), UDim2.fromOffset(10, 10)
	mark.Parent = button
	BrassKit.skin(mark, function(layer, size)
		local middle = size.X / 2
		BrassKit.disc(layer, middle, middle, middle, look.edge)
		BrassKit.disc(layer, middle, middle, middle - 2, look.plate:Lerp(Color3.new(), 0.35), 2)
		BrassKit.arrow(layer, middle, middle, 17, look.up, look.edge, 3)
	end)
	local short = UiKit.text(button, "Short", 17, true, Color3.fromRGB(248, 236, 208))
	short.Position, short.Size = UDim2.fromOffset(60, 8), UDim2.new(1, -68, 0, 40)
	short.TextYAlignment = Enum.TextYAlignment.Center
	short.Text = `{index}  {UptownStrings.get(`trial.{act}.{pick}`)}`
	local why = UiKit.text(button, "Why", 14, false, Color3.fromRGB(233, 220, 196))
	why.Position, why.Size = UDim2.fromOffset(12, 54), UDim2.new(1, -24, 1, -60)
	why.TextYAlignment = Enum.TextYAlignment.Top
	why.Text = UptownStrings.get(`trial.{act}.{pick}.why`)
	button.Activated:Connect(function()
		TrialGuide.answer(index)
	end)
	return button
end

local function openCard(act: number, at: Vector3)
	local new = Instance.new("ScreenGui")
	new.Name = "TrialCard"
	new.ResetOnSpawn = true
	new.DisplayOrder = 8
	new.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local sheet = UiKit.plate(new, "Sheet")
	sheet.BackgroundTransparency = 0
	sheet.AnchorPoint, sheet.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.58)
	sheet.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	UiKit.pad(sheet, 18, 14)
	local scale = Instance.new("UIScale")
	scale.Parent = sheet
	local speaker = UiKit.text(sheet, "Speaker", 13, true, UiKit.Colors.gold)
	speaker.Text = UptownStrings.get(`trial.{act}.speaker`)
	local story = UiKit.text(sheet, "Story", 15, false)
	story.Position, story.Size, story.TextYAlignment = UDim2.fromOffset(0, 20), UDim2.new(1, 0, 0, 62), Enum.TextYAlignment.Top
	story.Text = UptownStrings.get(`trial.{act}.story`)
	local question = UiKit.text(sheet, "Question", 19, true, UiKit.Colors.gold)
	question.Position, question.Size = UDim2.fromOffset(0, 86), UDim2.new(1, 0, 0, 26)
	question.Text = UptownStrings.get(`trial.{act}.ask`)
	local buttons = {}
	for index = 1, 2 do
		local button = answerPlate(sheet, act, index)
		button.Size = UDim2.new(0.5, -6, 0, 128)
		button.Position = UDim2.new(if index == 1 then 0 else 0.5, if index == 1 then 0 else 6, 0, 120)
		table.insert(buttons, button)
	end
	local note = UiKit.text(sheet, "Note", 13, false, UiKit.Colors.muted)
	note.Position, note.Size, note.TextXAlignment = UDim2.fromOffset(0, 256), UDim2.new(1, 0, 0, 18), Enum.TextXAlignment.Center
	note.Text = UptownStrings.get("trial.ask.note")
	new.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	card, cardAct = new, act
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = buttons[1]
	end
	local keys = UserInputService.InputBegan:Connect(function(input, taken)
		if not taken and KEYS[input.KeyCode] then
			TrialGuide.answer(KEYS[input.KeyCode])
		end
	end)
	local watch: RBXScriptConnection
	watch = RunService.PreRender:Connect(function()
		if card ~= new or new.Parent == nil then
			watch:Disconnect()
			keys:Disconnect()
			if card == new then
				card = nil
			end
			return
		end
		local size = new.AbsoluteSize
		scale.Scale = math.clamp(math.min((size.X - 24) / SIZE.X, (size.Y - 40) / SIZE.Y), 0.5, 1.2)
		-- Below the clock where there is room for it, and never over the edge of a phone.
		sheet.Position = UDim2.new(0.5, 0, 0, math.min(size.Y * 0.58, size.Y - 10 - sheet.AbsoluteSize.Y / 2))
		local view = Courier.view()
		local trial = if view then view.trial else nil
		if view == nil or trial == nil or trial.kind ~= "ASK" or trial.act ~= cardAct or (view.position - at).Magnitude > LEAVE_STUDS then
			closeCard()
		end
	end)
end

-- The crate that shook loose: it lies where it is picked up, on a ring of light, until somebody has it.
local function showCrate(beat: TrialRules.Beat?)
	local wanted = beat ~= nil and beat.kind == "TAKE" and beat.person == nil
	if wanted == (crate ~= nil) then
		return
	elseif not wanted then
		if crate then
			crate:Destroy()
			crate = nil
		end
		return
	end
	local at = (beat :: TrialRules.Beat).at :: Vector3
	local folder = Instance.new("Folder")
	folder.Name = "LooseParcel"
	crate = folder
	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow = true, false, false, false, false
	ring.Size = Vector3.new(0.08, 5.4, 5.4)
	ring.CFrame = CFrame.new(at + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Material, ring.Color, ring.Transparency = Enum.Material.Neon, Color3.fromRGB(255, 190, 96), 0.55
	ring.Parent = folder
	if not GuiService.ReducedMotionEnabled then
		TweenService:Create(ring, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.82 }):Play()
	end
	folder.Parent = workspace
	task.spawn(function()
		local ok, meshes = pcall(UptownArt.getMeshes, "CrateMedium")
		if crate ~= folder then
			return
		end
		local low, frame = math.huge, CFrame.new(at) * CFrame.Angles(0, math.rad(24), 0)
		for _, mesh in if ok then meshes else {} do
			low = math.min(low, mesh.Position.Y - mesh.Size.Y / 2)
		end
		for _, mesh in if ok then meshes else {} do
			local part = mesh:Clone()
			part.Size *= 1.7
			part.CFrame = frame * CFrame.new((mesh.Position - Vector3.new(0, low, 0)) * 1.7 + Vector3.new(0, 0.1, 0))
			part.Parent = folder
		end
	end)
end

-- What the action button does at a question: it opens the card again.
function TrialGuide.act(view: Courier.View): boolean
	local trial = view.trial
	if trial and trial.kind == "ASK" and card == nil and view.point then
		openCard(trial.act, view.point)
		return true
	end
	return false
end

function TrialGuide.skip()
	if Courier.getSave().choice ~= "TRIAL" then
		return
	elseif os.clock() - askedAt < SURE_SECONDS then
		askedAt = -math.huge
		Dialogue.clear()
		Courier.request("TRIAL", "SKIP")
	else
		askedAt = os.clock()
	end
end

-- The small button beside the card. Returns the function that places it: nil hides it.
function TrialGuide.create(gui: ScreenGui): (at: Vector2?, compact: boolean) -> ()
	local button = UiKit.button(gui, "SkipTrial", 13)
	button.Visible = false
	button.Activated:Connect(TrialGuide.skip)
	return function(at, compact)
		button.Visible = at ~= nil
		if at then
			button.Position, button.Size = UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(SKIP_WIDTH, if compact then SKIP_COMPACT else 36)
			button.Text = UptownStrings.get(if os.clock() - askedAt < SURE_SECONDS then "trial.skip.sure" else "trial.skip")
		end
	end
end
TrialGuide.SKIP_WIDTH, TrialGuide.SKIP_COMPACT = SKIP_WIDTH, SKIP_COMPACT

local arrived = false

-- The first look at the city: along the engine up to the great clock and back to the courier, as every arrival.
local function arrive(first: boolean)
	local startedAt = os.clock()
	while not (WardArt.isHomeShown() and SyncGate.isOpen() and Courier.view()) do
		if os.clock() - startedAt > ARRIVAL_PATIENCE_SECONDS then
			break
		end
		task.wait()
	end
	local root, camera = LocalAvatar.getRoot(), workspace.CurrentCamera
	local pad = WorldRegistry.resolveCheckpoint(Regions.of(nil).checkpoint)
	if root and camera and pad and (root.Position - pad.part.Position).Magnitude < 8 then
		local eye = root.Position + Vector3.new(0, 1.5, 0)
		camera.CFrame = CFrame.lookAt(eye + Vector3.new(0, 2.6, -12.5), eye)
	end
	arrived = true
	if first then
		Dialogue.sayOnce("", "say.trial.welcome")
		Vista.play(ShiftGuide.ARRIVAL)
	else
		Dialogue.sayOnce("", "say.trial.back")
	end
end

function TrialGuide.start()
	local last = -1
	local thereSince: number? = nil
	Courier.onNotice(function(kind, data)
		if kind ~= "TRIAL" then
			return
		end
		local beat = TrialRules.Beats[data.beat]
		if data.step == "FELL" then
			Dialogue.clear()
			Dialogue.say("", "say.trial.fell")
		elseif beat and table.find(TrialRules.Answers, data.step) then
			local speaker = REPLIES[beat.act][data.step]
			Dialogue.clear()
			Dialogue.say(speaker, `say.trial.{beat.act}.{data.step}`)
			Townsfolk.gesture(speaker)
		elseif beat and beat.kind == "GIVE" and beat.person then
			Townsfolk.receive(beat.person)
			Chimes.play("PASS")
		elseif beat and beat.kind == "TAKE" then
			Chimes.play("LOCK")
		elseif data.step == "GRIP" then
			Dialogue.clear() -- what Willa said about it is done; the click comes from the harness itself
		end
	end)
	RunService.Heartbeat:Connect(function()
		local save = Courier.getSave()
		local trial = if save.choice == "TRIAL" then save.trial else nil
		if trial == nil then
			showCrate(nil)
			return
		end
		if last == -1 then
			last = -2
			task.spawn(arrive, trial.beat == 0)
		end
		if not arrived then
			return
		end
		local index = trial.beat + 1
		showCrate(TrialRules.Beats[index])
		if index ~= last then
			last, thereSince = index, nil
			local line = LINES[index]
			if line then
				Dialogue.sayOnce(line.speaker, line.key)
			end
		end
		-- A question opens its card by itself, for whoever stands there.
		local view = Courier.view()
		local here = view ~= nil and view.trial ~= nil and view.trial.kind == "ASK" and view.action ~= nil and not Vista.isPlaying()
		thereSince = if here then thereSince or os.clock() else nil
		if here and view and card == nil and os.clock() > quietUntil and os.clock() - (thereSince :: number) > ASK_AFTER_SECONDS then
			TrialGuide.act(view)
		end
	end)
end

return TrialGuide

--!strict
-- Panel: the title card of a discovery and the buttons of the lab. All words in one table, ready for translation.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Panel = {}

local WORDS = {
	play = "Play reveal", commit = "Cross threshold", reset = "Reset", fast = "FAST", full = "FULL", field = "Field", walk = "Walk", action = "Attack preview", look = "Look around", stagger = "Stagger", core = "Core",
	attack = "Voluntary attack (F)", index = "Index", far = "Visit (out of range)", near = "Visit (in range)", nextSite = "Next creature", proxies = "Proxies", pulseOff = "Gravity pulse: dummy only", pulseOn = "Gravity pulse: lifts me", hide = "Hide (H)",
	PREPARED = "PREPARED", NOT_YET = "NOT YET", UNKNOWN = "UNKNOWN",
	level = "Recommended level: to be defined", mock = "LAB MOCK · no damage, no AI",
	refused_NOT_READY = "It is not ready: nothing happens.", refused_NO_TARGET = "You did not aim at it.", refused_NOT_YET = "Not yet: your index is not ready. It ignores you.", refused_UNKNOWN = "Unknown creature: discover it first. It ignores you.",
	accepted = "ACTIVE DEMO: a valid voluntary attack was accepted.",
}

local INK, PAPER, GOLD, TEAL = Color3.fromRGB(18, 24, 33), Color3.fromRGB(240, 235, 224), Color3.fromRGB(214, 174, 96), Color3.fromRGB(96, 214, 208)

local function make(class: string, props: { [string]: any }, children: { Instance }?): any
	local object = Instance.new(class)
	for key, value in props do
		if key ~= "Parent" then
			(object :: any)[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = object
	end
	object.Parent = props.Parent
	return object
end

local function font(weight: Enum.FontWeight): Font
	return Font.fromName("Montserrat", weight)
end

function Panel.new(send: (string, any?, any?) -> ())
	local gui = make("ScreenGui", { Name = "CreatureForgeLab", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local card = make("CanvasGroup", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 18), Size = UDim2.fromOffset(430, 104), BackgroundColor3 = INK, BackgroundTransparency = 0.22, GroupTransparency = 1, Parent = gui }, {
		make("UICorner", { CornerRadius = UDim.new(0, 12) }),
		make("Frame", { Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), BackgroundTransparency = 1 }, { make("UICorner", { CornerRadius = UDim.new(0, 10) }), make("UIStroke", { Color = GOLD, Thickness = 1.5, Transparency = 0.35 }) }),
	})
	local function line(name: string, y: number, size: number, color: Color3, weight: Enum.FontWeight): TextLabel
		return make("TextLabel", { Name = name, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, size + 6), BackgroundTransparency = 1, TextColor3 = color, TextSize = size, FontFace = font(weight), Text = "", Parent = card })
	end
	local region = line("Region", 8, 13, GOLD, Enum.FontWeight.Medium)
	local title = line("Title", 24, 25, PAPER, Enum.FontWeight.Bold)
	local status = line("Status", 55, 13, TEAL, Enum.FontWeight.SemiBold)
	local hint = line("Hint", 75, 13, PAPER, Enum.FontWeight.Medium)
	local toast = make("TextLabel", { Name = "Toast", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -96), Size = UDim2.fromOffset(520, 30), BackgroundColor3 = INK, BackgroundTransparency = 1, TextTransparency = 1, TextColor3 = PAPER, TextSize = 15, FontFace = font(Enum.FontWeight.SemiBold), Text = "", Parent = gui }, { make("UICorner", { CornerRadius = UDim.new(0, 8) }) })

	local box = make("Frame", { Name = "Tools", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(190, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = INK, BackgroundTransparency = 0.25, Parent = gui }, {
		make("UICorner", { CornerRadius = UDim.new(0, 10) }),
		make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local order = 0
	local function label(size: number, color: Color3): TextLabel
		order += 1
		return make("TextLabel", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, size + 4), BackgroundTransparency = 1, TextColor3 = color, TextSize = size, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, FontFace = font(Enum.FontWeight.SemiBold), Text = "", Parent = box })
	end
	local name, state, detail = label(14, PAPER), label(12, TEAL), label(11, Color3.fromRGB(170, 180, 190))
	local function button(text: string, press: () -> ()): TextButton
		order += 1
		local b = make("TextButton", { Name = text, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 25), BackgroundColor3 = Color3.fromRGB(44, 56, 72), TextColor3 = PAPER, TextSize = 13, FontFace = font(Enum.FontWeight.Medium), Text = text, AutoButtonColor = true, Parent = box }, { make("UICorner", { CornerRadius = UDim.new(0, 6) }) })
		b.Activated:Connect(press)
		return b
	end
	local site: any = nil
	local function act(action: string, extra: any?): () -> ()
		return function()
			if site then
				send(action, site.id, extra)
			end
		end
	end
	local self = { gui = gui, shownCycle = "", index = 3 }
	button(WORDS.nextSite, function()
		send("Next")
	end)
	button(WORDS.far, act("Visit", "Far"))
	button(WORDS.near, act("Visit", "Near"))
	button(WORDS.play, act("Play"))
	local commit = button(WORDS.commit, act("Commit"))
	button(WORDS.reset, act("Reset"))
	local fast = button(WORDS.full, act("Fast"))
	button(WORDS.look, act("Demo", "LookAt"))
	button(WORDS.walk, act("Demo", "Walk"))
	button(WORDS.action, act("Demo", "Action"))
	button(WORDS.stagger, act("Demo", "Stagger"))
	local core = button(WORDS.core, act("Demo", "Core"))
	local field = button(WORDS.field, act("Field"))
	local pulse = button(WORDS.pulseOff, function()
		send("Pulse")
	end)
	button(WORDS.proxies, act("Proxies"))
	local index = button(WORDS.index, function()
		self.index = self.index % 3 + 1
		send("Index", ({ "PREPARED", "NOT_YET", "UNKNOWN" })[self.index])
	end)
	button(WORDS.attack, function()
		send("Aim")
	end)
	button(WORDS.hide, function()
		gui.Enabled = false
	end)

	function self.update(current: any, board: Instance?, puppet: any, distance: number)
		site = current
		if not current or not board then
			return
		end
		name.Text = current.title
		local s = board:GetAttribute("State") or "?"
		state.Text = `{s} · {string.format("%.0f", distance)} / {current.range} studs`
		detail.Text = if puppet and puppet.shown >= 0 then `LOD{puppet.shown} · {puppet.info.lods[puppet.shown + 1].tris} tris · {#puppet.parts} parts` else "building..."
		fast.Text = if board:GetAttribute("Fast") then WORDS.fast else WORDS.full
		field.Text = `{WORDS.field}: {board:GetAttribute("Field")}`
		commit.Visible = s == "WATCHING"
		pulse.Visible = current.lift ~= nil
		pulse.Text = if Players.LocalPlayer:GetAttribute("CF_Pulse") then WORDS.pulseOn else WORDS.pulseOff
		core.Visible = puppet ~= nil and puppet.info.clips.CoreOpen ~= nil
		local mine = Players.LocalPlayer:GetAttribute("CF_Index") or "UNKNOWN"
		index.Text = `{WORDS.index}: {(WORDS :: any)[mine]}`
		local key = `{current.id}{board:GetAttribute("Cycle")}`
		if s == "READY" and distance < current.range * 1.5 and self.shownCycle ~= key then
			self.shownCycle = key
			region.Text, title.Text = string.upper(current.home), current.title
			status.Text = `{(WORDS :: any)[mine]}  ·  {WORDS.level}`
			hint.Text = current.hint
			TweenService:Create(card, TweenInfo.new(0.9, Enum.EasingStyle.Sine), { GroupTransparency = 0 }):Play()
			task.delay(6.5, function()
				TweenService:Create(card, TweenInfo.new(1.2, Enum.EasingStyle.Sine), { GroupTransparency = 1 }):Play()
			end)
		end
	end

	function self.answer(ok: boolean, why: string)
		toast.Text = if ok then WORDS.accepted else (WORDS :: any)["refused_" .. why] or why
		toast.BackgroundTransparency, toast.TextTransparency = 0.25, 0
		TweenService:Create(toast, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 2.6), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
	end
	return self
end

return Panel

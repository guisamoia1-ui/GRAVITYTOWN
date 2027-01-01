--!strict
-- SoundBook: every sound of the town by name. Which group it belongs to, how far it carries, how often it may be heard, and
-- of what it is made. Pure data and a few rules; Audio on each client plays it.
--
-- asset is the recorded sound of the final production and is empty until one exists with a licence and an upload that the
-- creators have allowed (assets/audio/MANIFEST.json holds the queue with its prompts). Until then a cue is made here, out of
-- the short sounds that every Roblox client carries (rbxasset://sounds): cut, played quicker or slower, filtered, and rung
-- through a very short echo, which gives a dull knock the pitch of wood or brass. Nothing is uploaded for it.

export type Group = "MUSIC" | "AMBIENCE" | "NPC_VOICE" | "FOLEY" | "ACTION" | "UI_ALERT" | "CINEMATIC"
export type Layer = {
	file: string,
	speed: number,
	volume: number,
	after: number?, -- seconds
	cut: { number }?, -- from and to, in seconds of the file
	low: number?, -- keeps what is below this many Hz
	high: number?, -- or what is above
	ring: { number }?, -- Hz, and how much of it comes back (0 to 0.97)
	fade: number?, -- seconds until it is gone, for what has no end of its own
	glide: number?, -- the speed it moves to while it fades
}
export type Cue = {
	group: Group,
	takes: { { Layer } }, -- one of them each time, never the same twice in a row where there is more than one
	asset: { string }?, -- of the final recording; nil: still to be made
	near: number?, -- studs of full loudness
	far: number?, -- studs after which it is silent
	pause: number?, -- seconds before it may be heard again
	loose: number?, -- how much its speed wanders, 0.06 is six per cent
}

local SoundBook = {}

SoundBook.Groups = { "MUSIC", "AMBIENCE", "NPC_VOICE", "FOLEY", "ACTION", "UI_ALERT", "CINEMATIC" } :: { Group }
-- What the sliders start with. Quiet: the hands and the warnings come first, music last.
SoundBook.Defaults = { MASTER = 0.8, MUSIC = 0.45, AMBIENCE = 0.6, NPC_VOICE = 0.7, FOLEY = 0.7, ACTION = 0.8, UI_ALERT = 0.8, CINEMATIC = 0.7 } :: { [string]: number }
-- What a player can move, in the order it is shown.
SoundBook.Sliders = {
	{ id = "MASTER", groups = { "MASTER" } },
	{ id = "MUSIC", groups = { "MUSIC" } },
	{ id = "AMBIENCE", groups = { "AMBIENCE" } },
	{ id = "VOICES", groups = { "NPC_VOICE" } },
	{ id = "EFFECTS", groups = { "ACTION", "FOLEY", "CINEMATIC" } },
	{ id = "UI_ALERT", groups = { "UI_ALERT" } },
} :: { { id: string, groups: { string } } }
-- Voices that may sound at the same time in one group.
SoundBook.Caps = { FOLEY = 10, ACTION = 14, UI_ALERT = 16, CINEMATIC = 8, AMBIENCE = 4, NPC_VOICE = 2, MUSIC = 0 } :: { [string]: number }

local STEPS = "action_footsteps_plastic.mp3" -- four steps, each a heel and a sole
local KNOCK, SPRING, RUSTLE = "action_jump_land.mp3", "action_jump.mp3", "action_get_up.mp3"
local BELL, WIND, WATER, SPLASH, RUMBLE = "volume_slider.ogg", "action_falling.ogg", "action_swim.mp3", "impact_water.mp3", "impact_explosion_03.mp3"
SoundBook.Files = { STEPS, KNOCK, SPRING, RUSTLE, BELL, WIND, WATER, SPLASH, RUMBLE }
-- The files are not equally loud; with this, a volume means about the same for each of them.
SoundBook.Gain = { [STEPS] = 1.6, [KNOCK] = 2.4, [SPRING] = 2, [RUSTLE] = 2.8, [BELL] = 0.9, [WIND] = 3, [WATER] = 3, [SPLASH] = 0.6, [RUMBLE] = 0.5 } :: { [string]: number }
SoundBook.BELL_HZ = 390.2 -- the pitch of the bell when it is played as it is
SoundBook.BELL, SoundBook.WIND, SoundBook.WATER = BELL, WIND, WATER

local FEET = { { 0.045, 0.17 }, { 0.638, 0.795 }, { 1.236, 1.38 }, { 1.836, 1.975 } }

-- The great bell of the belfry on Archive Hill, once: the clapper, the hum, the minor third that makes a bell a bell, the
-- fifth and the octave. It is heard twice at the same instant, from the tower and softly at the ear (clockPlays), and is
-- one bell because both are made of the same. The file is over in a second; what rings on for three is an echo at a quarter
-- of its pitch, which keeps the bronze humming (measured: 2.9 s until it is gone, and nothing of it left at the turn).
local TOLL: { Layer } = {
	{ file = STEPS, cut = FEET[2], speed = 0.9, volume = 0.3, low = 2400, ring = { 492, 0.82 }, fade = 0.5 },
	{ file = BELL, speed = 0.42, volume = 0.36 },
	{ file = BELL, speed = 0.502, volume = 0.2 },
	{ file = BELL, speed = 0.84, volume = 0.2 },
	{ file = BELL, speed = 0.42, volume = 0.085, low = 1200, ring = { 41, 0.97 }, fade = 3.2 },
	{ file = BELL, speed = 0.84, volume = 0.05, low = 2400, ring = { 82, 0.97 }, fade = 2.4 }, -- this one a telephone can play too
}
local TOLL_NEAR: { Layer } = { TOLL[1], TOLL[4], TOLL[5], TOLL[6] }
-- And its second word, three seconds before the turn: the same bell, struck shorter and higher on the rim.
local CONFIRM: { Layer } = {
	{ file = STEPS, cut = FEET[1], speed = 1.3, volume = 0.34, low = 3200, ring = { 738, 0.78 }, fade = 0.35 },
	{ file = BELL, speed = 0.63, volume = 0.3 },
	{ file = BELL, speed = 0.753, volume = 0.13 },
	{ file = BELL, speed = 1.26, volume = 0.18 },
	{ file = BELL, speed = 0.63, volume = 0.05, low = 1800, ring = { 61.5, 0.955 }, fade = 1.6 },
	{ file = BELL, speed = 1.26, volume = 0.035, low = 3200, ring = { 123, 0.96 }, fade = 1.2 },
}
local CONFIRM_NEAR: { Layer } = { CONFIRM[1], CONFIRM[4], CONFIRM[5], CONFIRM[6] }

-- One take for each of the four recorded steps.
local function steps(make: (cut: { number }, index: number) -> { Layer }): { { Layer } }
	local takes = {}
	for index, cut in FEET do
		table.insert(takes, make(cut, index))
	end
	return takes
end

SoundBook.Cues = {
	-- the Gravity Lock Harness
	GLH_LOCK = {
		group = "ACTION", near = 6, far = 46, pause = 0.18, loose = 0.03,
		takes = {
			{
				{ file = STEPS, cut = FEET[3], speed = 2.1, volume = 0.975, high = 700, ring = { 1000, 0.72 } },
				{ file = KNOCK, speed = 2.5, volume = 0.546, after = 0.012, cut = { 0, 0.12 } },
				{ file = STEPS, cut = FEET[1], speed = 1.55, volume = 0.78, after = 0.048, high = 400 },
				{ file = BELL, speed = 3.9, volume = 0.0585, after = 0.05, fade = 0.2 },
			},
			{
				{ file = STEPS, cut = FEET[2], speed = 2.25, volume = 0.975, high = 700, ring = { 960, 0.7 } },
				{ file = KNOCK, speed = 2.7, volume = 0.52, after = 0.014, cut = { 0, 0.12 } },
				{ file = STEPS, cut = FEET[4], speed = 1.6, volume = 0.78, after = 0.052, high = 400 },
				{ file = BELL, speed = 4.1, volume = 0.052, after = 0.05, fade = 0.2 },
			},
			{
				{ file = STEPS, cut = FEET[1], speed = 2.2, volume = 0.975, high = 700, ring = { 1000, 0.74 } },
				{ file = KNOCK, speed = 2.4, volume = 0.546, after = 0.01, cut = { 0, 0.12 } },
				{ file = STEPS, cut = FEET[2], speed = 1.5, volume = 0.78, after = 0.044, high = 400 },
				{ file = BELL, speed = 3.7, volume = 0.0585, after = 0.05, fade = 0.2 },
			},
		},
	},
	GLH_RELEASE = {
		group = "ACTION", near = 6, far = 38, pause = 0.18, loose = 0.04,
		takes = {
			{
				{ file = STEPS, cut = FEET[4], speed = 2.9, volume = 1, high = 1500, ring = { 1000, 0.6 } },
				{ file = SPRING, speed = 2.3, volume = 0.32, after = 0.03, high = 900 },
				{ file = STEPS, cut = FEET[1], speed = 3.3, volume = 0.26, after = 0.09, high = 1500 },
				{ file = STEPS, cut = FEET[2], speed = 3.3, volume = 0.22, after = 0.135, high = 1500 },
				{ file = STEPS, cut = FEET[3], speed = 3.4, volume = 0.18, after = 0.185, high = 1500 },
			},
			{
				{ file = STEPS, cut = FEET[2], speed = 3, volume = 1, high = 1500, ring = { 980, 0.62 } },
				{ file = SPRING, speed = 2.45, volume = 0.32, after = 0.028, high = 900 },
				{ file = STEPS, cut = FEET[3], speed = 3.2, volume = 0.26, after = 0.085, high = 1500 },
				{ file = STEPS, cut = FEET[4], speed = 3.3, volume = 0.2, after = 0.14, high = 1500 },
			},
		},
	},
	GLH_TENSION = { -- a strap that slips a hair at a time
		group = "FOLEY", near = 5, far = 24, pause = 3, loose = 0.08,
		takes = {
			{
				{ file = STEPS, cut = FEET[4], speed = 1.2, volume = 0.3, low = 1500, ring = { 196, 0.9 }, fade = 0.3 },
				{ file = STEPS, cut = FEET[3], speed = 1.1, volume = 0.22, after = 0.16, low = 1500, ring = { 207, 0.9 }, fade = 0.3 },
				{ file = STEPS, cut = FEET[1], speed = 1.25, volume = 0.26, after = 0.27, low = 1500, ring = { 221, 0.9 }, fade = 0.35 },
			},
			{
				{ file = STEPS, cut = FEET[2], speed = 1.15, volume = 0.28, low = 1500, ring = { 233, 0.9 }, fade = 0.3 },
				{ file = STEPS, cut = FEET[4], speed = 1.2, volume = 0.24, after = 0.12, low = 1500, ring = { 214, 0.9 }, fade = 0.35 },
			},
		},
	},
	GLH_DENY = { group = "FOLEY", pause = 0.9, takes = { { { file = STEPS, cut = FEET[1], speed = 0.72, volume = 0.3, low = 900 } } } },

	-- feet; one of them for every step that is drawn
	FOOT_STONE = {
		group = "FOLEY", near = 5, far = 34, loose = 0.06,
		takes = steps(function(cut)
			return { { file = STEPS, cut = cut, speed = 0.94, volume = 0.5, low = 5200 }, { file = KNOCK, cut = { 0, 0.09 }, speed = 1.5, volume = 0.05, low = 700 } }
		end),
	},
	FOOT_WOOD = {
		group = "FOLEY", near = 5, far = 36, loose = 0.06,
		takes = steps(function(cut, index)
			return { { file = STEPS, cut = cut, speed = 0.8, volume = 0.55, low = 2600, ring = { 128 + 9 * index, 0.62 }, fade = 0.24 }, { file = KNOCK, cut = { 0, 0.1 }, speed = 1.05, volume = 0.09, low = 600 } }
		end),
	},
	FOOT_METAL = {
		group = "FOLEY", near = 5, far = 40, loose = 0.05,
		takes = steps(function(cut, index)
			return { { file = STEPS, cut = cut, speed = 1.12, volume = 0.36, high = 350, ring = { 505 + 37 * index, 0.9 }, fade = 0.3 }, { file = STEPS, cut = cut, speed = 0.85, volume = 0.24, low = 1800 } }
		end),
	},
	FOOT_GRASS = {
		group = "FOLEY", near = 5, far = 26, loose = 0.1,
		takes = {
			{ { file = WATER, cut = { 0.42, 0.7 }, speed = 1.7, volume = 0.432, high = 1700, fade = 0.13 }, { file = KNOCK, cut = { 0, 0.09 }, speed = 0.9, volume = 0.108, low = 420 } },
			{ { file = WATER, cut = { 1.6, 1.9 }, speed = 1.6, volume = 0.432, high = 1700, fade = 0.14 }, { file = KNOCK, cut = { 0, 0.09 }, speed = 0.96, volume = 0.108, low = 420 } },
			{ { file = WATER, cut = { 3.1, 3.4 }, speed = 1.8, volume = 0.432, high = 1700, fade = 0.13 }, { file = KNOCK, cut = { 0, 0.09 }, speed = 0.86, volume = 0.108, low = 420 } },
		},
	},
	LAND_SOFT = {
		group = "FOLEY", near = 6, far = 40, pause = 0.15, loose = 0.06,
		takes = { { { file = KNOCK, speed = 1.15, volume = 0.28, low = 2600 }, { file = STEPS, cut = FEET[2], speed = 0.8, volume = 0.476, after = 0.02, low = 4000 } } },
	},
	LAND_HARD = {
		group = "FOLEY", near = 8, far = 60, pause = 0.2, loose = 0.05,
		takes = {
			{
				{ file = KNOCK, speed = 0.78, volume = 0.72, low = 2200 },
				{ file = RUMBLE, cut = { 0, 0.4 }, speed = 1.1, volume = 0.075, low = 160, fade = 0.28 },
				{ file = STEPS, cut = FEET[3], speed = 2.4, volume = 0.24, after = 0.07, high = 1200, ring = { 940, 0.6 } },
				{ file = STEPS, cut = FEET[1], speed = 2.7, volume = 0.15, after = 0.13, high = 1200, ring = { 1000, 0.6 } },
			},
		},
	},
	SKID = { group = "FOLEY", near = 5, far = 30, pause = 0.5, loose = 0.08, takes = { { { file = WATER, cut = { 0.9, 1.4 }, speed = 0.9, volume = 0.24, high = 700, fade = 0.24 } } } },

	-- the hook
	HOOK_CAST = {
		group = "ACTION", pause = 0.1, loose = 0.03,
		takes = {
			{
				{ file = SPRING, speed = 1.9, volume = 0.612, high = 300 },
				{ file = STEPS, cut = FEET[2], speed = 2.6, volume = 0.612, high = 1200 },
				{ file = WIND, cut = { 2, 2.6 }, speed = 2.4, volume = 0.54, high = 1500, fade = 0.3, glide = 3.4 },
				{ file = STEPS, cut = FEET[3], speed = 3, volume = 0.18, after = 0.06, high = 1500 },
				{ file = STEPS, cut = FEET[4], speed = 3.1, volume = 0.18, after = 0.1, high = 1500 },
			},
		},
	},
	-- SkyLines. The trolley closes over the cable, its wheels run over the lay of the rope, and it lets go again.
	LINE_CLIP = {
		group = "ACTION", pause = 0.2, loose = 0.03,
		takes = {
			{
				{ file = STEPS, cut = FEET[1], speed = 1.5, volume = 0.5, high = 400, ring = { 620, 0.8 }, fade = 0.3 },
				{ file = KNOCK, speed = 1.7, volume = 0.42, cut = { 0, 0.14 }, after = 0.05 },
				{ file = STEPS, cut = FEET[2], speed = 2.2, volume = 0.3, after = 0.11, high = 900, ring = { 960, 0.72 }, fade = 0.25 },
			},
		},
	},
	LINE_ROLL = {
		group = "ACTION", pause = 0.08, loose = 0.05, near = 14, far = 90,
		takes = {
			{ { file = WIND, cut = { 1.2, 2 }, speed = 1.9, volume = 0.2, high = 700, fade = 0.42 }, { file = STEPS, cut = FEET[3], speed = 2.4, volume = 0.1, high = 1400, ring = { 940, 0.6 }, fade = 0.12 } },
			{ { file = WIND, cut = { 2.2, 3 }, speed = 2, volume = 0.2, high = 700, fade = 0.42 }, { file = STEPS, cut = FEET[4], speed = 2.5, volume = 0.1, high = 1400, ring = { 980, 0.6 }, fade = 0.12 } },
		},
	},
	LINE_FREE = {
		group = "ACTION", pause = 0.2, loose = 0.04,
		takes = {
			{
				{ file = STEPS, cut = FEET[4], speed = 1.9, volume = 0.42, high = 700, ring = { 880, 0.74 }, fade = 0.25 },
				{ file = SPRING, speed = 1.6, volume = 0.3, high = 300, after = 0.03 },
			},
		},
	},
	HOOK_ATTACH = {
		group = "ACTION", pause = 0.1, loose = 0.04,
		takes = {
			{
				{ file = KNOCK, speed = 2.1, volume = 0.55, cut = { 0, 0.14 } },
				{ file = STEPS, cut = FEET[1], speed = 1.7, volume = 0.55, high = 500, ring = { 780, 0.8 }, fade = 0.25 },
				{ file = STEPS, cut = FEET[4], speed = 1.3, volume = 0.22, after = 0.05, low = 1200, ring = { 130, 0.93 }, fade = 0.5 },
			},
		},
	},
	HOOK_OVER = { group = "ACTION", pause = 0.1, loose = 0.05, takes = { { { file = KNOCK, speed = 1.15, volume = 0.26, after = 0.05 }, { file = RUSTLE, speed = 1.3, volume = 0.16 } } } },
	VAULT = { group = "FOLEY", pause = 0.2, loose = 0.06, takes = { { { file = RUSTLE, speed = 1.45, volume = 0.396 }, { file = STEPS, cut = FEET[2], speed = 1, volume = 0.54, low = 2600, ring = { 150, 0.5 }, fade = 0.2 } } } },

	-- parcels and paper
	CARGO_TAKE = {
		group = "ACTION", pause = 0.2, loose = 0.03,
		takes = { { { file = KNOCK, speed = 1.5, volume = 0.312, ring = { 170, 0.5 }, fade = 0.22 }, { file = RUSTLE, speed = 1.25, volume = 0.264, after = 0.06 }, { file = STEPS, cut = FEET[3], speed = 2, volume = 0.24, after = 0.2, high = 900 } } },
	},
	CARGO_DROP = {
		group = "ACTION", pause = 0.2, loose = 0.03,
		takes = { { { file = KNOCK, speed = 0.95, volume = 0.4, low = 2400, ring = { 140, 0.55 }, fade = 0.26 }, { file = STEPS, cut = FEET[1], speed = 2.1, volume = 0.18, after = 0.11, high = 900 } } },
	},
	STAMP = {
		group = "ACTION", pause = 0.1,
		takes = { { { file = KNOCK, speed = 0.72, volume = 0.55, low = 3000 }, { file = STEPS, cut = FEET[2], speed = 1.9, volume = 0.35, high = 700 }, { file = RUSTLE, cut = { 0, 0.14 }, speed = 1.9, volume = 0.1, after = 0.08, high = 1500 } } },
	},
	PAID = {
		group = "ACTION", pause = 0.2,
		takes = { { { file = BELL, speed = 1.341, volume = 0.2, after = 0.06 }, { file = BELL, speed = 1.69, volume = 0.2, after = 0.15 }, { file = BELL, speed = 2.009, volume = 0.22, after = 0.24 }, { file = BELL, speed = 2.682, volume = 0.1, after = 0.34 } } },
	},
	REFUSED = { group = "UI_ALERT", pause = 0.25, takes = { { { file = BELL, speed = 0.62, volume = 0.22 }, { file = BELL, speed = 0.52, volume = 0.22, after = 0.13 } } } },
	THUD = { -- something in the box has moved
		group = "ACTION", pause = 0.2, loose = 0.05,
		takes = { { { file = KNOCK, speed = 0.6, volume = 0.42, ring = { 120, 0.5 }, fade = 0.3 }, { file = KNOCK, speed = 2.6, volume = 0.18, after = 0.06 }, { file = KNOCK, speed = 3, volume = 0.12, after = 0.13 } } },
	},
	DIAL_LOCK = { group = "ACTION", takes = { { { file = KNOCK, speed = 1.9, volume = 0.18 }, { file = KNOCK, speed = 1.35, volume = 0.228, after = 0.07 }, { file = BELL, speed = 1.9, volume = 0.06, after = 0.09 } } } },
	PASS = { group = "ACTION", takes = { { { file = RUSTLE, speed = 1.5, volume = 0.16 } } } },
	PAGE = { group = "UI_ALERT", pause = 0.05, loose = 0.05, takes = { { { file = STEPS, cut = FEET[3], speed = 2.4, volume = 0.156, high = 900 } } } },

	-- the clock of the town; once for every turn, whoever asks
	CLOCK_WARN = { group = "UI_ALERT", pause = 4, takes = { TOLL_NEAR } },
	BELL_TOLL = { group = "UI_ALERT", near = 90, far = 1300, pause = 4, takes = { TOLL } },
	BELL_CONFIRM = { group = "UI_ALERT", near = 90, far = 1300, pause = 4, takes = { CONFIRM } },
	CLOCK_BEAT = { group = "UI_ALERT", pause = 0.7, takes = { { { file = STEPS, cut = FEET[1], speed = 1.5, volume = 0.44, low = 3200, ring = { 330, 0.6 }, fade = 0.2 }, { file = BELL, speed = 0.503, volume = 0.11, fade = 0.4 } } } },
	FLIP_UP = {
		group = "CINEMATIC", pause = 5,
		takes = {
			{
				-- the air is drawn in, then it opens upwards
				{ file = RUMBLE, cut = { 0.1, 1.2 }, speed = 0.7, volume = 0.16, low = 130, fade = 0.7 },
				{ file = WIND, cut = { 0, 4 }, speed = 0.6, volume = 1, low = 2600, fade = 1.45, glide = 2.3 },
				{ file = BELL, speed = 0.754, volume = 0.3, fade = 1.15, glide = 1.129 },
				{ file = BELL, speed = 1.129, volume = 0.2, after = 0.14, fade = 1.2, glide = 1.69 },
				{ file = RUSTLE, speed = 0.9, volume = 0.4, after = 0.1 },
			},
		},
	},
	FLIP_DOWN = {
		group = "CINEMATIC", pause = 5,
		takes = {
			{
				-- the same way back, and it settles on something
				{ file = WIND, cut = { 4, 8 }, speed = 1.9, volume = 1, low = 2200, fade = 1.35, glide = 0.5 },
				{ file = BELL, speed = 1.129, volume = 0.24, fade = 1, glide = 0.754 },
				{ file = BELL, speed = 0.754, volume = 0.32, after = 0.14, fade = 1.2, glide = 0.503 },
				{ file = KNOCK, speed = 0.55, volume = 0.3, after = 0.9, low = 420 },
				{ file = RUMBLE, cut = { 0.1, 1 }, speed = 0.62, volume = 0.16, after = 0.86, low = 120, fade = 0.5 },
			},
		},
	},

	CLOCK_THREE = { group = "UI_ALERT", pause = 0.7, takes = { CONFIRM_NEAR } },
	-- The same turn for somebody it does not carry off: whoever stands where gravity never turns, or is held by a field.
	TURN_AFAR = {
		group = "CINEMATIC", pause = 5,
		takes = { { { file = WIND, cut = { 1, 3 }, speed = 0.9, volume = 0.5, low = 700, fade = 1.1, glide = 1.2 }, { file = BELL, speed = 0.503, volume = 0.1, fade = 1.2 } } },
	},

	-- the body itself: what lifts it, and the module on the belt
	ASCEND = {
		group = "ACTION", near = 6, far = 40, pause = 0.6, loose = 0.04,
		takes = {
			{ { file = RUSTLE, speed = 1.1, volume = 0.34 }, { file = WIND, cut = { 1, 2.4 }, speed = 1.3, volume = 0.6, high = 350, fade = 0.75, glide = 2.1 }, { file = KNOCK, cut = { 0, 0.14 }, speed = 0.7, volume = 0.16, low = 300 } },
			{ { file = RUSTLE, speed = 1.2, volume = 0.32 }, { file = WIND, cut = { 5, 6.4 }, speed = 1.25, volume = 0.6, high = 350, fade = 0.8, glide = 2 }, { file = KNOCK, cut = { 0, 0.14 }, speed = 0.74, volume = 0.16, low = 300 } },
		},
	},
	TUMBLE = { -- over the head: cloth and air, nothing that breaks
		group = "ACTION", near = 6, far = 40, pause = 1,
		takes = { { { file = WIND, cut = { 2, 4 }, speed = 1, volume = 0.7, low = 1800, fade = 1.1, glide = 2.2 }, { file = RUSTLE, speed = 0.8, volume = 0.3, after = 0.1 }, { file = RUSTLE, speed = 0.95, volume = 0.24, after = 0.55 } } },
	},
	STABILIZER_ON = {
		group = "ACTION", near = 6, far = 34, pause = 0.3,
		takes = {
			{
				{ file = STEPS, cut = FEET[3], speed = 2.2, volume = 0.8, high = 800, ring = { 1000, 0.7 } },
				{ file = KNOCK, cut = { 0, 0.1 }, speed = 2.6, volume = 0.34, after = 0.014 },
				{ file = BELL, speed = 2.52, volume = 0.1, after = 0.07, fade = 0.6, glide = 3.36 }, -- the gyroscope comes up to speed
				{ file = WIND, cut = { 3, 4 }, speed = 2.4, volume = 0.26, after = 0.1, high = 1200, fade = 0.55, glide = 3.4 },
			},
		},
	},
	STABILIZER_OFF = {
		group = "ACTION", near = 6, far = 34, pause = 0.3,
		takes = {
			{
				{ file = STEPS, cut = FEET[1], speed = 2, volume = 0.6, high = 700, ring = { 880, 0.66 } },
				{ file = BELL, speed = 2.52, volume = 0.1, after = 0.04, fade = 0.6, glide = 1.26 }, -- and runs down
				{ file = WIND, cut = { 3, 4 }, speed = 2.6, volume = 0.2, after = 0.05, high = 900, fade = 0.5, glide = 1.1 },
			},
		},
	},

	-- the dash, the fist and what they meet
	DASH = {
		group = "ACTION", near = 6, far = 60, pause = 0.2, loose = 0.05,
		takes = {
			{
				{ file = RUMBLE, cut = { 0, 0.35 }, speed = 1.7, volume = 0.11, low = 260, fade = 0.22 },
				{ file = WIND, cut = { 1, 1.7 }, speed = 3.1, volume = 0.85, high = 700, fade = 0.4, glide = 0.42 },
				{ file = SPRING, speed = 2.6, volume = 0.3, high = 500 },
				{ file = BELL, speed = 2.4, volume = 0.05, after = 0.02, fade = 0.25 },
			},
			{
				{ file = RUMBLE, cut = { 0, 0.35 }, speed = 1.8, volume = 0.11, low = 260, fade = 0.22 },
				{ file = WIND, cut = { 4.4, 5.1 }, speed = 3.3, volume = 0.85, high = 700, fade = 0.4, glide = 0.4 },
				{ file = SPRING, speed = 2.8, volume = 0.28, high = 500 },
				{ file = BELL, speed = 2.7, volume = 0.05, after = 0.02, fade = 0.25 },
			},
		},
	},
	STRIKE = {
		group = "ACTION", near = 6, far = 40, pause = 0.12, loose = 0.08,
		takes = { { { file = WIND, cut = { 2, 2.4 }, speed = 3.6, volume = 0.55, high = 900, fade = 0.2, glide = 0.6 }, { file = KNOCK, speed = 1.7, volume = 0.16, after = 0.05, low = 1200 }, { file = BELL, speed = 0.9, volume = 0.04, after = 0.03, fade = 0.2 } } },
	},
	DODGE = { group = "ACTION", pause = 0.4, takes = { { { file = WIND, cut = { 5, 5.5 }, speed = 3.4, volume = 0.5, high = 1200, fade = 0.3, glide = 1.8 }, { file = BELL, speed = 2.25, volume = 0.13, after = 0.04 }, { file = BELL, speed = 3.0, volume = 0.1, after = 0.11 } } } },
	HURT = {
		group = "ACTION", pause = 0.2, loose = 0.05,
		takes = { { { file = KNOCK, speed = 0.62, volume = 0.75, low = 1500 }, { file = RUMBLE, cut = { 0, 0.4 }, speed = 1.2, volume = 0.1, low = 180, fade = 0.3 }, { file = RUSTLE, speed = 1.1, volume = 0.24, after = 0.05 } } },
	},

	-- the trials: a ring that is passed, a run that begins, something that was done
	RING = {
		group = "ACTION", pause = 0.08, loose = 0.01,
		takes = { { { file = BELL, speed = 2.009, volume = 0.2 }, { file = BELL, speed = 3.013, volume = 0.13, after = 0.05 }, { file = WIND, cut = { 3, 3.4 }, speed = 3, volume = 0.24, high = 1500, fade = 0.25, glide = 1.6 } } },
	},
	TRIAL_GO = { group = "UI_ALERT", pause = 0.5, takes = { { { file = KNOCK, speed = 1.35, volume = 0.24 }, { file = BELL, speed = 0.894, volume = 0.2, after = 0.05 }, { file = BELL, speed = 1.341, volume = 0.16, after = 0.2 } } } },
	STEP_DONE = {
		group = "ACTION", pause = 0.3,
		takes = {
			{
				{ file = BELL, speed = 1.005, volume = 0.22 },
				{ file = BELL, speed = 1.266, volume = 0.2, after = 0.1 },
				{ file = BELL, speed = 1.507, volume = 0.2, after = 0.2 },
				{ file = BELL, speed = 2.009, volume = 0.22, after = 0.32 },
				{ file = KNOCK, speed = 1.2, volume = 0.2, low = 1200 },
			},
		},
	},
	MASTERY = {
		group = "ACTION", pause = 0.5,
		takes = {
			{
				{ file = RUMBLE, cut = { 0, 1 }, speed = 0.8, volume = 0.08, low = 150, fade = 0.8 },
				{ file = BELL, speed = 0.671, volume = 0.28 },
				{ file = BELL, speed = 1.005, volume = 0.24, after = 0.14 },
				{ file = BELL, speed = 1.341, volume = 0.24, after = 0.28 },
				{ file = BELL, speed = 1.69, volume = 0.22, after = 0.42 },
				{ file = BELL, speed = 2.009, volume = 0.28, after = 0.58 },
			},
		},
	},
	REVEAL = {
		group = "CINEMATIC", pause = 1,
		takes = {
			{
				{ file = WIND, cut = { 0, 2.4 }, speed = 1.1, volume = 0.6, high = 400, fade = 1.4, glide = 2.2 },
				{ file = BELL, speed = 0.503, volume = 0.24 },
				{ file = BELL, speed = 1.005, volume = 0.2, after = 0.35 },
				{ file = BELL, speed = 1.507, volume = 0.2, after = 0.5 },
				{ file = BELL, speed = 2.009, volume = 0.22, after = 0.65 },
				{ file = STEPS, cut = FEET[3], speed = 2.1, volume = 0.5, after = 1.95, high = 700, ring = { 1000, 0.72 } },
			},
		},
	},
	FIELD_WARN = { group = "UI_ALERT", pause = 1, takes = { { { file = BELL, speed = 1.005, volume = 0.24 }, { file = BELL, speed = 1.507, volume = 0.12, after = 0.01 } } } },
	-- a field of one's own turns: smaller and brighter than the city's, so the two are never taken for each other
	FIELD_UP = {
		group = "CINEMATIC", pause = 0.8,
		takes = { { { file = WIND, cut = { 1, 2.6 }, speed = 1.5, volume = 0.6, high = 250, fade = 0.75, glide = 2.7 }, { file = BELL, speed = 1.341, volume = 0.16, fade = 0.7, glide = 1.69 }, { file = BELL, speed = 2.009, volume = 0.1, after = 0.1, fade = 0.6 } } },
	},
	FIELD_DOWN = {
		group = "CINEMATIC", pause = 0.8,
		takes = { { { file = WIND, cut = { 4, 5.6 }, speed = 2.5, volume = 0.6, high = 250, fade = 0.75, glide = 1.1 }, { file = BELL, speed = 1.69, volume = 0.16, fade = 0.7, glide = 1.341 }, { file = BELL, speed = 1.005, volume = 0.1, after = 0.1, fade = 0.6 } } },
	},
	FIELD_TURN = {
		group = "CINEMATIC", pause = 0.8,
		takes = { { { file = WIND, cut = { 1, 2.6 }, speed = 1.5, volume = 0.8, low = 2600, fade = 0.8, glide = 0.7 }, { file = RUMBLE, cut = { 0.1, 0.8 }, speed = 0.8, volume = 0.13, low = 140, fade = 0.6 }, { file = BELL, speed = 0.754, volume = 0.24 }, { file = BELL, speed = 1.129, volume = 0.2, after = 0.12 } } },
	},

	-- the doves of the squares, all at once
	WINGS = {
		group = "FOLEY", near = 8, far = 55, pause = 1.5, loose = 0.08,
		takes = {
			{
				{ file = RUSTLE, speed = 2.3, volume = 0.3, high = 900 },
				{ file = RUSTLE, speed = 2.6, volume = 0.26, high = 900, after = 0.09 },
				{ file = RUSTLE, speed = 2.2, volume = 0.22, high = 900, after = 0.2 },
				{ file = RUSTLE, speed = 2.7, volume = 0.16, high = 1100, after = 0.33 },
				{ file = RUSTLE, speed = 2.4, volume = 0.1, high = 1100, after = 0.5 },
			},
		},
	},

	-- the creatures: stone that hums, never an animal
	CREATURE_WAKES = { group = "ACTION", near = 10, far = 90, pause = 0.5, loose = 0.06, takes = { { { file = BELL, speed = 1.42, volume = 0.24, ring = { 420, 0.8 }, fade = 0.5 }, { file = BELL, speed = 1.9, volume = 0.2, after = 0.12 }, { file = STEPS, cut = FEET[4], speed = 1.6, volume = 0.3, high = 900, ring = { 620, 0.85 }, fade = 0.4 } } } },
	CREATURE_GATHERS = { group = "ACTION", near = 12, far = 90, pause = 0.3, loose = 0.04, takes = { { { file = WIND, cut = { 0, 1 }, speed = 1.2, volume = 0.9, high = 300, low = 2400, fade = 0.5, glide = 3 }, { file = STEPS, cut = FEET[2], speed = 1.3, volume = 0.3, ring = { 300, 0.92 }, fade = 0.6 }, { file = BELL, speed = 0.6, volume = 0.14, after = 0.1 } } } },
	CREATURE_LEAPS = { group = "ACTION", near = 12, far = 90, pause = 0.2, loose = 0.05, takes = { { { file = WIND, cut = { 4, 4.6 }, speed = 2.8, volume = 1, high = 400, fade = 0.4, glide = 0.4 }, { file = RUMBLE, cut = { 0, 0.4 }, speed = 1.5, volume = 0.14, low = 300, fade = 0.3 } } } },
	CREATURE_OPEN = { group = "ACTION", near = 10, far = 70, pause = 0.4, loose = 0.05, takes = { { { file = BELL, speed = 0.9, volume = 0.2, glide = 0.6, fade = 0.7 }, { file = STEPS, cut = FEET[1], speed = 1.9, volume = 0.24, high = 1200, after = 0.06 }, { file = STEPS, cut = FEET[3], speed = 2.1, volume = 0.2, high = 1200, after = 0.16 } } } },
	CREATURE_HIT = { group = "ACTION", near = 10, far = 80, pause = 0.06, loose = 0.08, takes = { { { file = KNOCK, speed = 1.4, volume = 0.6, low = 3000 }, { file = STEPS, cut = FEET[2], speed = 1.5, volume = 0.6, high = 500, ring = { 560, 0.82 }, fade = 0.3 }, { file = BELL, speed = 2.9, volume = 0.05, after = 0.01, fade = 0.2 } } } },
	CREATURE_FALLS = {
		group = "ACTION", near = 14, far = 110, pause = 0.5, loose = 0.03,
		takes = {
			{
				{ file = RUMBLE, cut = { 0, 0.8 }, speed = 1, volume = 0.2, low = 400, fade = 0.6 },
				{ file = STEPS, cut = FEET[1], speed = 1.8, volume = 0.5, high = 700, ring = { 700, 0.8 }, after = 0.05 },
				{ file = STEPS, cut = FEET[2], speed = 2, volume = 0.4, high = 900, ring = { 840, 0.8 }, after = 0.17 },
				{ file = STEPS, cut = FEET[4], speed = 2.3, volume = 0.3, high = 900, ring = { 980, 0.8 }, after = 0.31 },
				{ file = BELL, speed = 1.341, volume = 0.18, glide = 0.7, fade = 1 },
			},
		},
	},
	CREATURE_PULSE = { group = "ACTION", near = 16, far = 120, pause = 0.6, takes = { { { file = BELL, speed = 0.503, volume = 0.4 }, { file = RUMBLE, cut = { 0.1, 1.2 }, speed = 0.7, volume = 0.22, low = 160, fade = 1 }, { file = WIND, cut = { 0, 2 }, speed = 0.9, volume = 0.8, low = 2000, fade = 1, glide = 1.8 } } } },

	-- what stands in the town
	MILL_TURN = {
		group = "AMBIENCE", near = 12, far = 70, pause = 0.5, loose = 0.1,
		takes = {
			{ { file = STEPS, cut = FEET[1], speed = 0.62, volume = 0.5, low = 900, ring = { 92, 0.86 }, fade = 0.6 }, { file = WIND, cut = { 1, 2 }, speed = 0.8, volume = 0.5, low = 900, fade = 0.7 } },
			{ { file = STEPS, cut = FEET[3], speed = 0.55, volume = 0.5, low = 900, ring = { 104, 0.88 }, fade = 0.7 }, { file = WIND, cut = { 5, 6 }, speed = 0.7, volume = 0.5, low = 900, fade = 0.8 } },
		},
	},
	HAMMER = { group = "AMBIENCE", near = 7, far = 44, pause = 0.3, loose = 0.05, takes = { { { file = STEPS, cut = FEET[2], speed = 1.5, volume = 0.95, high = 400, ring = { 890, 0.88 }, fade = 0.4 }, { file = KNOCK, speed = 1.8, volume = 0.38 } } } },
} :: { [string]: Cue }

-- Rules ---------------------------------------------------------------------------------------------------------------

-- Which step sounds on a floor: `walk` is what the ground says about itself, `material` the one of terrain.
function SoundBook.footOn(walk: string?, material: Enum.Material?): string
	if walk == "WOOD" or walk == "METAL" or walk == "GRASS" then
		return "FOOT_" .. walk
	elseif material == Enum.Material.Grass or material == Enum.Material.LeafyGrass or material == Enum.Material.Ground or material == Enum.Material.Mud then
		return "FOOT_GRASS"
	end
	return "FOOT_STONE"
end

-- The take after `last`: any other one, `dice` from 0 to 1.
function SoundBook.nextTake(count: number, last: number, dice: number): number
	if count <= 1 then
		return 1
	end
	local step = 1 + math.min(count - 2, math.floor(dice * (count - 1)))
	return (last - 1 + step) % count + 1
end

-- What the clock says at this moment, once each: `said` is what it has said about the phase with this id.
-- Ten seconds before the turn the bell tolls, three before it strikes once more, and at the turn it tells which way. With
-- `beats` it also ticks in the last five, as it did until GT-M03 S00: the two bells say it, and the screen counts.
-- A bell that is more than a moment late is left out: nobody who joins, or comes back from another window, hears it then.
SoundBook.BEATS = false
local WARN_AT, LATE = 10, 1.5
export type Said = { phaseId: number, warned: boolean, beat: number }
function SoundBook.clockSays(said: Said, phaseId: number, remaining: number, isUp: boolean, beats: boolean?): (Said, string?)
	if phaseId ~= said.phaseId then
		local first = said.phaseId < 0 -- somebody who has just come in did not see it turn
		local follows = phaseId == said.phaseId + 1
		local fresh = { phaseId = phaseId, warned = remaining < WARN_AT - LATE, beat = if remaining <= 5 then math.ceil(remaining) else 6 }
		return fresh, if first or not follows then nil elseif isUp then "FLIP_UP" else "FLIP_DOWN"
	end
	if remaining <= 5 and remaining > 0 then
		local beat = math.ceil(remaining)
		if beat < said.beat then
			return { phaseId = phaseId, warned = true, beat = beat }, if beat == 3 then "CLOCK_THREE" elseif beats then "CLOCK_BEAT" else nil
		end
	elseif remaining <= WARN_AT and not said.warned then
		return { phaseId = phaseId, warned = true, beat = said.beat }, if remaining >= WARN_AT - LATE then "CLOCK_WARN" else nil
	end
	return said, nil
end

-- How a word of the clock reaches a player. OPEN: the city's pull is theirs. STILL: gravity never turns where they stand.
-- FIELD: a field of their own holds them, with a bell of its own. `tower` is what the belfry sounds, `ear` the same bell
-- close by, for whoever is far away from it or plays on a small speaker; `yields`: music and air step back for it.
export type Ear = "OPEN" | "STILL" | "FIELD"
export type Word = { ear: string, loud: number, tower: string?, yields: boolean }
function SoundBook.clockPlays(cue: string, who: Ear): Word
	local tower = if cue == "CLOCK_WARN" then "BELL_TOLL" elseif cue == "CLOCK_THREE" then "BELL_CONFIRM" else nil
	if tower then
		return { ear = cue, loud = if who == "OPEN" then 0.75 elseif who == "STILL" then 0.5 else 0.3, tower = tower, yields = who ~= "FIELD" }
	elseif cue == "CLOCK_BEAT" then
		return { ear = cue, loud = if who == "OPEN" then 1 else 0.4, tower = nil, yields = false }
	end
	return { ear = if who == "OPEN" then cue else "TURN_AFAR", loud = 1, tower = nil, yields = who == "OPEN" }
end

-- Which piece of music fits: only after the wish has lasted, so that a hop over a rail changes nothing.
export type Mood = { now: string, wish: string, since: number }
function SoundBook.mood(mood: Mood, wish: string, deltaTime: number, patience: number): Mood
	if wish == mood.now then
		return { now = mood.now, wish = wish, since = 0 }
	elseif wish ~= mood.wish then
		return { now = mood.now, wish = wish, since = 0 }
	end
	local since = mood.since + deltaTime
	return if since >= patience then { now = wish, wish = wish, since = 0 } else { now = mood.now, wish = wish, since = since }
end

-- Loudness at a distance: full within `near`, then falling, silent at `far`.
function SoundBook.curve(near: number, far: number): { [number]: number }
	local curve: { [number]: number } = {}
	for step = 0, 8 do
		local share = step / 8
		curve[near + (far - near) * share] = (1 - share) ^ 2.2
	end
	return curve
end

return SoundBook

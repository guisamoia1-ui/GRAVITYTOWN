--!strict
-- Strings: every player-facing text, by key. English first; other locales add a table.
-- Gameplay and UI code must use keys and never hardcode text.

local en: { [string]: string } = {
	["hud.phase.down"] = "GRAVITY DOWN ↓",
	["hud.phase.up"] = "GRAVITY UP ↑",
	["hud.next.up"] = "UP IN",
	["hud.next.down"] = "DOWN IN",
	["hud.warning.up"] = "UP in {seconds}s — Grab an anchor or prepare to launch",
	["hud.warning.down"] = "DOWN in {seconds}s — Prepare to land",
	["hud.warning.sheltered"] = "UP in {seconds}s — You are under cover",
	["hud.short.up"] = "GRAB AN ANCHOR!",
	["hud.short.down"] = "PREPARE TO LAND!",
	["hud.now.up"] = "GRAVITY UP — ASCENDING",
	["hud.now.down"] = "GRAVITY DOWN — FALLING",
	["hud.sheltered"] = "SHELTERED",
	["hud.syncing"] = "Syncing gravity…",

	["action.hold"] = "Latch on",
	["action.unlatch"] = "Unclip",
	["action.release"] = "Let go",
	["action.ride"] = "Ride",
	["action.recover"] = "Back to safety",
	["action.hook"] = "Hook",
	["action.dash"] = "Dash",

	["state.anchored"] = "Holding on",
	["state.free"] = "Loose",
	["state.grounded"] = "Grounded",
	["state.hooked"] = "On the cable",
	["state.ledge"] = "Hanging on",
	["state.recovering"] = "Back to safety...",
	["state.riding"] = "Riding the lift",
	["state.gliding"] = "On the SkyLine",
	["state.syncing"] = "Getting ready...",

	["reject.NO_TARGET"] = "No anchor in reach",
	["reject.BLOCKED"] = "Something is in the way",
	["reject.HOOK_NONE"] = "Nothing to hook there. Look at a roof or a wall",
	["reject.HOOK_FAR"] = "Too far for the cable",
	["reject.HOOK_WALL"] = "The cable has no free way",
	["reject.HOOK_AREA"] = "Nothing to hook around here",
	["reject.HOOK_LOCKED"] = "The hook is earned at the Institute",
	["reject.LINE_BLOCKED"] = "Something stands in the way of the line",
	["reject.LINE_CLOSED"] = "This SkyLine is closed for now",
	["reject.LINE_FIELD"] = "Leave the training field first",
	["reject.DASH_LOCKED"] = "The dash is learned at the Institute",
	["reject.DASH_WAIT"] = "",
	["reject.DASH_SPENT"] = "One dash in each flight. Touch down first",

	["field.title"] = "TRAINING FIELD",
	["field.turns"] = "TURNS IN",
	["field.steady"] = "STEADY",
	["field.DOWN"] = "PULL DOWN",
	["field.UP"] = "PULL UP",
	["field.SIDE"] = "SIDE PULL",

	["label.spawn"] = "SAFE ZONE\nGravity stays DOWN in here",
	["label.launch"] = "LAUNCH\nLet go here when gravity flips UP",
	["label.shaft"] = "SHAFT\nDrop here while gravity is DOWN",
	["label.upper"] = "UPPER DOCK\nSafe landing",
	["label.lower"] = "LOWER DOCK\nSafe landing",
	["label.crates"] = "LOOSE   /   TIED   /   FIXED",
	["label.blocked"] = "TEST: anchor behind glass",
}

local Language = require(script.Parent.Language)
local pt = require(script.Parent.StringsPortuguese)

local Strings = {}

-- Every text in both languages, for who wrote one only once (UptownStrings.swap).
function Strings.both(): ({ [string]: string }, { [string]: string })
	return en, pt
end

function Strings.get(key: string, args: { [string]: string }?): string
	local text = (if Language.isPortuguese() then pt[key] else nil) or en[key]
	if text == nil then
		return key -- a missing key shows itself instead of failing silently
	end
	if args then
		for name, value in args do
			text = string.gsub(text, "{" .. name .. "}", (string.gsub(value, "%%", "%%%%")))
		end
	end
	return text
end

function Strings.has(key: string): boolean
	return en[key] ~= nil
end

return Strings

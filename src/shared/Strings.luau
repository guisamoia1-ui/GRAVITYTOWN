--!strict
-- Strings: every player-facing text, by key. English first; other locales add a table.
-- Gameplay and UI code must use keys and never hardcode text.

local en: { [string]: string } = {
	["hud.phase.down"] = "GRAVITY DOWN",
	["hud.phase.up"] = "GRAVITY UP",
	["hud.next.up"] = "Gravity UP in {time}",
	["hud.next.down"] = "Gravity DOWN in {time}",
	["hud.warning.up"] = "Gravity is about to flip UP. Hold on to an anchor!",
	["hud.warning.down"] = "Gravity is about to come back DOWN. Pick your landing!",
	["hud.short.up"] = "HOLD ON TO A RING!",
	["hud.short.down"] = "PICK YOUR LANDING!",
	["hud.gravity"] = "GRAVITY",
	["hud.shift"] = "SHIFT IN",

	["action.hold"] = "Grip",
	["action.release"] = "Let go",
	["action.recover"] = "Back to safety",
	["action.hook"] = "Hook",

	["state.anchored"] = "Holding on",
	["state.free"] = "Loose",
	["state.grounded"] = "Grounded",
	["state.hooked"] = "On the cable",
	["state.ledge"] = "Hanging on",
	["state.recovering"] = "Back to safety...",
	["state.riding"] = "Riding the lift",
	["state.syncing"] = "Getting ready...",

	["reject.NO_TARGET"] = "No anchor in reach",
	["reject.BLOCKED"] = "Something is in the way",
	["reject.HOOK_NONE"] = "Nothing to hook there. Look at a roof or a wall",
	["reject.HOOK_FAR"] = "Too far for the cable",
	["reject.HOOK_WALL"] = "The cable has no free way",
	["reject.HOOK_AREA"] = "The hook is only licensed in Clockgate",

	["label.spawn"] = "SAFE ZONE\nGravity stays DOWN in here",
	["label.launch"] = "LAUNCH\nLet go here when gravity flips UP",
	["label.shaft"] = "SHAFT\nDrop here while gravity is DOWN",
	["label.upper"] = "UPPER DOCK\nSafe landing",
	["label.lower"] = "LOWER DOCK\nSafe landing",
	["label.crates"] = "LOOSE   /   TIED   /   FIXED",
	["label.blocked"] = "TEST: anchor behind glass",
}

local Strings = {}

function Strings.get(key: string, args: { [string]: string }?): string
	local text = en[key]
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

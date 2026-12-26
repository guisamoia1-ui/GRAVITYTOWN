--!strict
-- UptownStrings: the GT-002 texts players read, by key. Same rules as GravityLab.Strings: English first, never
-- hardcode text elsewhere. Kept apart so that the approved GT-001 build does not change.

local en: { [string]: string } = {
	["board.next.up"] = "GRAVITY UP IN",
	["board.next.down"] = "GRAVITY DOWN IN",
	["board.seconds"] = "{seconds} SECONDS",
	["board.syncing"] = "GRAVITY CLOCK",
	["sign.dispatch"] = "DISPATCH",
	["sign.mara"] = "MARA'S\nLOCAL DELIVERY",
}

local UptownStrings = {}

function UptownStrings.get(key: string, args: { [string]: string }?): string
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

return UptownStrings

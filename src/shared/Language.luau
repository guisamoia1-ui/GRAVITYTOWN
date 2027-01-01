--!strict
-- Language: which language the words of this screen are in, English or Brazilian Portuguese. It begins with the language of
-- the player's Roblox, can be changed in the menu and lasts for the visit: nothing of it is kept in the profile. The server
-- always speaks English, because it has players of every language and never sends a sentence, only keys.

local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

export type Code = "en" | "pt"

local Language = {}

Language.List = { "en", "pt" } :: { Code }

-- The language for a locale like "pt-br" or "en_us". Pure.
function Language.of(locale: string?): Code
	return if locale and string.sub(string.lower(locale), 1, 2) == "pt" then "pt" else "en"
end

local function locale(): string?
	local ok, id = pcall(function()
		return LocalizationService.RobloxLocaleId
	end)
	return if ok then id else nil
end

local current: Code = if RunService:IsClient() and RunService:IsRunning() then Language.of(locale()) else "en"
local listeners: { (now: Code, before: Code) -> () } = {}

function Language.get(): Code
	return current
end

function Language.isPortuguese(): boolean
	return current == "pt"
end

function Language.set(code: Code)
	if code == current then
		return
	end
	local before = current
	current = code
	for _, listener in listeners do
		task.spawn(listener, code, before)
	end
end

function Language.toggle()
	Language.set(if current == "pt" then "en" else "pt")
end

-- `listener` runs after every change: whoever wrote a text only once writes it again.
function Language.onChanged(listener: (now: Code, before: Code) -> ())
	table.insert(listeners, listener)
end

return Language

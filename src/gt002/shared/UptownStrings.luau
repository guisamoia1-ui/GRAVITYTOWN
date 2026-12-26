--!strict
-- UptownStrings: the GT-002 texts players read, by key. Same rules as GravityLab.Strings: English first, never
-- hardcode text elsewhere.

local en: { [string]: string } = {
	["board.next.up"] = "GRAVITY UP IN",
	["board.next.down"] = "GRAVITY DOWN IN",
	["board.seconds"] = "{seconds} SECONDS",
	["board.syncing"] = "GRAVITY CLOCK",

	["sign.safe"] = "SAFE ZONE  ·  GRAVITY STAYS DOWN",
	["sign.launch"] = "LAUNCH  ·  HOLD THE RAIL UNTIL UP",
	["sign.gate"] = "LOWER PLATFORM",
	["sign.bakery"] = "BAKERY",
	["sign.outfitter"] = "OUTFITTER",
	["sign.clocks"] = "CLOCKMAKER",
	["sign.grocer"] = "GROCER",
	["sign.fruit"] = "FRUIT MARKET",
	["sign.flowers"] = "FLOWERS",
	["sign.town"] = "OLD UPTOWN",
	["sign.dispatch"] = "DISPATCH",
	["sign.mara"] = "MARA'S\nLOCAL DELIVERY",
	["cargo.mara"] = "MARA'S",
	["cargo.dispatch"] = "DISPATCH",

	["terminal.DISPATCH_GROUND"] = "Dispatch",
	["terminal.MARA_GROUND"] = "Mara's",
	["terminal.ROOF7_UPPER"] = "Roof 7",

	["contract.LOCAL"] = "Local Dispatch",
	["contract.UPPER"] = "Upper Courier",
	["contract.RETURN"] = "Return Courier",
	["contract.LOCAL.about"] = "To Mara's, across the street. Any gravity.",
	["contract.UPPER.about"] = "To Roof 7. Ride gravity UP from Launch.",
	["contract.RETURN.about"] = "To Dispatch. Drop back when gravity is DOWN.",

	["upgrade.MK2"] = "Gravity Controller Mk II",
	["upgrade.MK2.about"] = "You steer 15% harder in the air.",

	["wallet.credits"] = "{credits} Credits",
	["wallet.reputation"] = "{reputation} Rep",
	["reward"] = "{credits} Credits  +{reputation} Rep",

	["objective.first"] = "Collect your first delivery",
	["objective.next.DISPATCH_GROUND"] = "Take a contract at Dispatch",
	["objective.next.ROOF7_UPPER"] = "Take a contract at Roof 7",
	["objective.pickup.DISPATCH_GROUND"] = "Pick up the cargo at Dispatch",
	["objective.pickup.ROOF7_UPPER"] = "Pick up the cargo at Roof 7",
	["objective.deliver.MARA_GROUND"] = "Deliver to Mara",
	["objective.deliver.ROOF7_UPPER"] = "Deliver to Roof 7",
	["objective.deliver.DISPATCH_GROUND"] = "Deliver to Dispatch",

	["hint.first"] = "The Dispatch counter is right here.",
	["hint.next"] = "Every delivery pays Credits and Reputation.",
	["hint.pickup"] = "The lock closes once it is on your back.",
	["hint.level"] = "Across the street. Works in any gravity.",
	["hint.up.wait"] = "Hold on to the anchor at Launch. UP in {time}.",
	["hint.up.release"] = "Let go and rise through the opening.",
	["hint.up.fly"] = "Rise through the opening over Launch.",
	["hint.up.land"] = "Steer to the deck in front of Roof 7.",
	["hint.down.wait"] = "Wait on the deck. DOWN in {time}.",
	["hint.down.drop"] = "Drop through the opening to the street.",
	["hint.down.street"] = "Bring it to the Dispatch counter.",

	["cargo.none"] = "NO CARGO",
	["cargo.waiting"] = "CARGO WAITING",
	["cargo.OPEN"] = "LOCK OPEN",
	["cargo.LOCKED"] = "LOCKED",

	["action.OPEN_BOARD"] = "CONTRACTS",
	["action.PICK_UP"] = "PICK UP",
	["action.DELIVER"] = "DELIVER",

	["menu.title"] = "{terminal} board",
	["menu.accept"] = "ACCEPT",
	["menu.not_yet"] = "AFTER THE FLIP",
	["menu.busy"] = "ONE AT A TIME",
	["menu.active"] = "ACTIVE",
	["menu.cancel"] = "CANCEL",
	["menu.cancel.sure"] = "SURE?",
	["menu.buy"] = "BUY  {price}",
	["menu.short"] = "NEED {missing} MORE",
	["menu.owned"] = "EQUIPPED",
	["menu.close"] = "CLOSE",

	["toast.receipt"] = "DELIVERED",
	["toast.bought"] = "{upgrade} equipped",
	["toast.locked"] = "Cargo locked",
	["ended.RECOVERED"] = "Back to safety: the cargo returned to its counter. No pay.",
	["ended.RESET"] = "The cargo returned to its counter. No pay.",
	["ended.CANCELLED"] = "Contract cancelled.",

	["refused.UNKNOWN"] = "That is not on offer.",
	["refused.BUSY"] = "Finish or cancel your contract first.",
	["refused.WRONG_PLACE"] = "Go to the right counter for that.",
	["refused.NOT_YET"] = "Mara's next order comes when gravity flips.",
	["refused.NOT_READY"] = "Not yet.",
	["refused.NO_CONTRACT"] = "You have no contract.",
	["refused.WRONG_CONTRACT"] = "That is not your contract.",
	["refused.ALREADY_DONE"] = "Already delivered.",
	["refused.OWNED"] = "You already have it.",
	["refused.NOT_ENOUGH"] = "Not enough Credits yet.",
}

local UptownStrings = {}

function UptownStrings.has(key: string): boolean
	return en[key] ~= nil
end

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

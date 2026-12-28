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
	["sign.square"] = "CLOCK TOWER",
	["sign.keeper"] = "CLOCK KEEPER",
	["sign.market"] = "UPTOWN MARKET",
	["sign.pip"] = "PIP'S PRODUCE",
	["sign.knots"] = "KNOTS & HOOKS",
	["sign.bread"] = "CORNER BREAD",
	["sign.gardens"] = "ROOF GARDENS",
	["sign.watches"] = "WATCHES",
	["sign.tea"] = "TEA & CAKES",
	["sign.store"] = "GENERAL STORE",
	["sign.cider"] = "ORCHARD CIDER",
	["sign.pies"] = "HOT PIES",
	["sign.arcade"] = "GLASS ARCADE",
	["sign.yard"] = "CARGO YARD",
	["sign.lookout"] = "TOWER LOOKOUT",
	["sign.tinker"] = "TINKER & SONS",
	["sign.lamps"] = "LAMP WORKS",
	["sign.ropes"] = "ROPES & NETS",
	["sign.brass"] = "BRASS FITTINGS",
	["cargo.mara"] = "MARA'S",
	["cargo.tower"] = "CLOCK TOWER",
	["cargo.dispatch"] = "DISPATCH",

	["terminal.DISPATCH_GROUND"] = "Dispatch",
	["terminal.MARA_GROUND"] = "Mara's",
	["terminal.ROOF7_UPPER"] = "Roof 7",
	["terminal.TOWER_CLOCK"] = "Clock Tower",
	["terminal.MARKET_PIP"] = "Pip's Produce",

	["contract.LOCAL"] = "Local Dispatch",
	["contract.UPPER"] = "Upper Courier",
	["contract.RETURN"] = "Return Courier",
	["contract.TOWER"] = "Clock Parts",
	["contract.PRODUCE"] = "Fresh Fruit",
	["contract.TOWER.about"] = "To the Clock Tower, on the square.",
	["contract.PRODUCE.about"] = "To Mara's kitchen, up the main street.",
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
	["objective.next.MARKET_PIP"] = "Take a contract at Pip's",
	["objective.pickup.MARKET_PIP"] = "Pick up the fruit at Pip's",
	["objective.deliver.TOWER_CLOCK"] = "Deliver to the Clock Tower",
	["objective.pickup.DISPATCH_GROUND"] = "Pick up the cargo at Dispatch",
	["objective.pickup.ROOF7_UPPER"] = "Pick up the cargo at Roof 7",
	["objective.deliver.MARA_GROUND"] = "Deliver to Mara",
	["objective.deliver.ROOF7_UPPER"] = "Deliver to Roof 7",
	["objective.deliver.DISPATCH_GROUND"] = "Deliver to Dispatch",

	["hint.first"] = "The Dispatch counter is right here.",
	["hint.first.far"] = "The Dispatch counter is on the main street.",
	["hint.next"] = "Every delivery pays Credits and Reputation.",
	["hint.pickup"] = "The lock closes once it is on your back.",
	["hint.level"] = "Across the street. Works in any gravity.",
	["hint.tower.down"] = "Straight down the main street, on the square.",
	["hint.tower.up"] = "The Glass Arcade behind Dispatch is covered all the way.",
	["hint.produce.down"] = "Across the square and up the main street.",
	["hint.produce.up"] = "Stay under the roofs: garden walk, tower, Glass Arcade.",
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
	["refused.NOT_YET"] = "The next order for them comes when gravity flips.",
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

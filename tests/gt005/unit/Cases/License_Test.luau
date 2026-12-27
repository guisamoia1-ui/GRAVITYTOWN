--!strict
-- The courier's licence, the city map, a returning courier's first shift and the two overlaps on small screens.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local CityMap = require(Town.CityMap)
	local DeliveryConfig = require(Town.DeliveryConfig)
	local FirstShift = require(Town.FirstShift)
	local Licenses = require(Town.Licenses)
	local Strings = require(Town.UptownStrings)
	local client = game.StarterPlayer.StarterPlayerScripts
	local ScreenFit = require(client.GravityLabClient.ScreenFit) :: any
	local test, expect = t.test, t.expect

	local function record(reputation: number, delivered: { [string]: number }, licenses: { [string]: number }?): any
		return { reputation = reputation, delivered = delivered, licenses = licenses or {} }
	end

	test("the whole first shift earns the Certified licence, without any purchase", function()
		local reputation, delivered = 0, {}
		for _, step in FirstShift.Steps do
			local template = DeliveryConfig.Templates[step]
			if template then
				expect.equal(#Licenses.earned(record(reputation, delivered)), 0)
				reputation += template.reputation
				delivered[step] = 1
			end
		end
		expect.equal(reputation, Licenses.List.CERTIFIED.reputation)
		expect.equal(table.concat(Licenses.earned(record(reputation, delivered)), " "), "CERTIFIED")
	end)

	test("reputation alone is not enough: the way up and the way back must have been made", function()
		expect.equal(#Licenses.earned(record(500, { LOCAL = 500 })), 0)
		expect.equal(#Licenses.earned(record(6, { LOCAL = 1, UPPER = 1, RETURN = 1 })), 0)
		expect.equal(#Licenses.earned(record(7, { LOCAL = 1, UPPER = 1, RETURN = 1 })), 1)
	end)

	test("a licence is granted once and kept", function()
		local held = { CERTIFIED = 5 }
		expect.equal(#Licenses.earned(record(7, { LOCAL = 1, UPPER = 1, RETURN = 1 }, held)), 0)
		expect.equal(Licenses.current(held), "CERTIFIED")
		expect.equal(Licenses.current({}), "ROOKIE")
		expect.equal((Licenses.progress(record(0, {}, held)) :: any).id, "GARDEN_RUNNER") -- GT-U06; the whole ladder is tested there
	end)

	test("the next licence says exactly what is missing", function()
		local progress = Licenses.progress(record(3, { LOCAL = 2 })) :: any
		expect.equal(progress.id, "CERTIFIED")
		expect.equal(progress.reputation, 3)
		expect.equal(progress.needed, 7)
		expect.equal(progress.contracts[1].done, true)
		expect.equal(progress.contracts[2].done, false)
	end)

	test("no licence opens a place that does not exist yet", function()
		for _, id in Licenses.Order do
			local license = Licenses.List[id]
			expect.truthy(Strings.has(`license.{id}`))
			for _, templateId in license.contracts do
				expect.truthy(DeliveryConfig.Templates[templateId])
			end
			if license.opens then
				expect.truthy(CityMap.Wards[license.opens])
				expect.truthy(Strings.has(`license.{id}.{if CityMap.isOpen(license.opens) then "open" else "soon"}`)) -- the words follow the map
			end
		end
		for id, ward in CityMap.Wards do
			expect.equal(ward.id, id)
			expect.truthy(table.find(CityMap.Districts, ward.district))
		end
		expect.equal(CityMap.isOpen("CLOCKGATE"), true)
	end)

	test("every state of a save that matters has its words", function()
		for _, status in { "LOADING", "WAITING", "RETRYING", "GUEST", "LOST" } do
			expect.truthy(Strings.has(`save.{status}.menu`))
		end
		for _, status in { "RETRYING", "GUEST", "LOST" } do
			expect.truthy(Strings.has(`save.{status}.card`))
		end
		expect.equal(Strings.has("save.READY.card"), false)
		expect.truthy(Strings.has("refused.LOADING") and Strings.has("refused.ELSEWHERE"))
	end)

	test("a returning courier goes on with the shift where it was", function()
		local snapshot: any = { credits = 220, reputation = 2, deliveries = 2, upgrades = {}, deliveredInPhase = {}, delivered = { LOCAL = 1, TOWER = 1 }, lessons = { CLIP = true }, licenses = {}, contract = nil }
		local situation: any = { terminalId = nil, nearestBoard = "DISPATCH_GROUND", height = 3, heights = {}, phase = "DOWN", phaseId = 9, anchored = false, remaining = 50 }
		local memory = FirstShift.newMemory()
		expect.equal(FirstShift.countDone(snapshot, memory), 4)
		expect.equal(FirstShift.step(snapshot, situation, memory), "PRODUCE")
		snapshot.lessons = {}
		expect.equal(FirstShift.step(snapshot, situation, memory), "CLOCK")
	end)

	-- Sizes of the area below the top bar, and where HOLD ON and BACK TO SAFETY are there.
	local PHONES = {
		{ size = Vector2.new(568, 262), touch = true },
		{ size = Vector2.new(667, 317), touch = true },
		{ size = Vector2.new(844, 332), touch = true },
		{ size = Vector2.new(320, 510), touch = true },
		{ size = Vector2.new(390, 786), touch = true },
		{ size = Vector2.new(768, 966), touch = true },
		{ size = Vector2.new(1024, 710), touch = true },
	}
	local BOARD = Vector2.new(460, 386)
	local function buttons(size: Vector2): (Rect, Rect)
		local hold = Rect.new(size.X - 262, size.Y - 92, size.X - 130, size.Y - 20)
		local safe = Rect.new(size.X - 152, size.Y - 172, size.X - 12, size.Y - 128)
		return hold, safe
	end

	test("GT-004U-V1 an open board leaves HOLD ON and BACK TO SAFETY free on every screen", function()
		for _, phone in PHONES do
			local size = phone.size
			local hold, safe = buttons(size)
			local compact = ScreenFit.isCompact(size)
			local offset = if compact then 0 else 33
			local scale, shift = ScreenFit.board(size, compact, BOARD, offset, Rect.new(Vector2.new(hold.Min.X, safe.Min.Y), size))
			local half = BOARD * scale / 2
			local centre = Vector2.new(size.X / 2 + shift.X, size.Y / 2 + shift.Y + offset)
			local from, to = centre - half, centre + half
			for name, area in { hold = hold, safe = safe } do
				if to.X > area.Min.X and from.X < area.Max.X and to.Y > area.Min.Y and from.Y < area.Max.Y then
					error(`the board covers {name} on {size}`)
				end
			end
			if from.X < 0 or to.X > size.X or from.Y < -1 then
				error(`the board leaves the screen on {size}: {from} to {to}`)
			end
		end
	end)

	test("the open menu leaves the buttons, its own button and the clock free on every screen", function()
		local TALLEST = 200
		for _, phone in PHONES do
			local size = phone.size
			local hold, safe = buttons(size)
			local compact = ScreenFit.isCompact(size)
			local card = if compact then ScreenFit.CARD.WIDTH else math.clamp(size.X / 2 - 150 - 24 - ScreenFit.MENU, 180, 292)
			local own = Vector2.new(ScreenFit.CARD.X + card + ScreenFit.GAP, if compact then ScreenFit.CARD.Y else 8)
			local at, width = ScreenFit.menu(size, compact, 250, own, ScreenFit.MENU, Vector2.new(150, 72))
			local to = at + Vector2.new(width, TALLEST)
			local areas = {
				hold = hold,
				safe = safe,
				interact = Rect.new(math.min(hold.Min.X, safe.Min.X - 140), hold.Min.Y - 94, hold.Max.X, hold.Min.Y - 34),
				button = Rect.new(own, own + Vector2.one * ScreenFit.MENU),
				clock = if compact then nil else Rect.new(size.X / 2 - 150, 8, size.X / 2 + 150, 72),
			}
			for name, area in areas do
				if to.X > area.Min.X and at.X < area.Max.X and to.Y > area.Min.Y and at.Y < area.Max.Y then
					error(`the menu covers {name} on {size}`)
				end
			end
			if at.X < 0 or to.X > size.X or to.Y > size.Y then
				error(`the menu leaves the screen on {size}`)
			end
		end
	end)

	test("without touch the board stays in the middle, as before", function()
		local scale, shift = ScreenFit.board(Vector2.new(1466, 760), false, BOARD, 33, nil)
		expect.equal(shift, Vector2.zero)
		expect.equal(scale, 1)
	end)

	test("GT-004U-V2 the destination never covers a button of the thumb", function()
		local half = Vector2.new(74, 40)
		for _, phone in PHONES do
			local size = phone.size
			local hold, safe = buttons(size)
			local action = Rect.new(math.min(hold.Min.X, safe.Min.X - 146), hold.Min.Y - 94, math.min(hold.Min.X, safe.Min.X - 146) + 132, hold.Min.Y - 34)
			local areas = { hold, safe, action }
			for x = 0, size.X, 20 do
				for y = 0, size.Y, 20 do
					local at = ScreenFit.clearOf(Vector2.new(x, y), half, areas)
					for _, area in areas do
						if at.X + half.X > area.Min.X and at.X - half.X < area.Max.X and at.Y + half.Y > area.Min.Y and at.Y - half.Y < area.Max.Y then
							error(`({x}, {y}) went to {at}, over {area} on {size}`)
						end
					end
				end
			end
		end
	end)
end

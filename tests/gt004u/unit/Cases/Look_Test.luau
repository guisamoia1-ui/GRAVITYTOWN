--!strict
-- What a device draws and where the displays go: levels of quality, small screens, signals and the flying newspaper.

return function(t: any)
	local client = game.StarterPlayer.StarterPlayerScripts
	local Quality = require(client.GravityTownClient.Quality)
	local ScreenFit = require(client.GravityLabClient.ScreenFit)
	local LookControl = require(client.GravityTownClient.LookControl)
	local UptownSignals = require(client.GravityTownClient.UptownSignals)
	local UptownLife = require(client.GravityTownClient.UptownLife)
	local DeliveryConfig = require(game.ReplicatedStorage.GravityTown.DeliveryConfig)
	local test, expect = t.test, t.expect

	local function run(state: any, mean: number, p95: number, windows: number): any
		for _ = 1, windows do
			state = Quality.adapt(state, mean, p95)
		end
		return state
	end
	local function start(): any
		return { level = "BALANCED", slow = 0, fast = 0, ceiling = "HIGH" }
	end

	test("AUTO goes down when frames are slow and does not try that level again", function()
		expect.equal(run(start(), 0.034, 0.05, 1).level, "BALANCED")
		local low = run(start(), 0.034, 0.05, 2)
		expect.equal(low.level, "LOW")
		expect.equal(run(low, 0.034, 0.05, 20).level, "LOW")
		expect.equal(run(low, 0.012, 0.017, 20).level, "LOW")
	end)

	test("AUTO goes up only after a calm time, and one bad window is forgiven", function()
		expect.equal(run(start(), 0.0165, 0.018, 3).level, "BALANCED")
		expect.equal(run(start(), 0.0165, 0.018, 4).level, "HIGH")
		local spike = Quality.adapt(run(start(), 0.0165, 0.018, 3), 0.034, 0.05)
		expect.equal(spike.level, "BALANCED")
		expect.equal(Quality.adapt(spike, 0.0165, 0.018).slow, 0)
	end)

	test("a steady 30 frames a second is not punished for ever: LOW is the floor", function()
		local state = run(start(), 1 / 30, 0.0334, 40)
		expect.equal(state.level, "LOW")
	end)

	test("every level draws less than the one above it", function()
		local low, balanced, high = Quality.Looks.LOW, Quality.Looks.BALANCED, Quality.Looks.HIGH
		expect.truthy(low.detail < balanced.detail and balanced.detail < high.detail)
		expect.truthy(low.lights < balanced.lights and balanced.lights < high.lights)
		expect.truthy(not low.shadows and high.shadows)
	end)

	test("the nearest lamps are chosen, and never more than asked", function()
		local chosen = LookControl.nearest({ 30, 5, 12, 5, 90 }, 3)
		expect.equal(`{chosen[1]} {chosen[2]} {chosen[3]} {chosen[4]} {chosen[5]}`, "false true true true false")
		local all = LookControl.nearest({ 3, 1 }, 43)
		expect.truthy(all[1] and all[2])
		expect.near(LookControl.distance(Vector3.new(10, 0, 0), Vector3.new(-1, -1, -1), Vector3.new(2, 1, 1)), 8)
		expect.near(LookControl.distance(Vector3.zero, -Vector3.one, Vector3.one), 0)
	end)

	test("small is about the screen: phones are, tablets and windows are not", function()
		for _, size in { Vector2.new(640, 360), Vector2.new(360, 640), Vector2.new(545, 338), Vector2.new(359, 558), Vector2.new(844, 390) } do
			expect.equal(ScreenFit.isCompact(size), true)
		end
		for _, size in { Vector2.new(1024, 768), Vector2.new(768, 1024), Vector2.new(1480, 774), Vector2.new(800, 600) } do
			expect.equal(ScreenFit.isCompact(size), false)
		end
	end)

	test("the countdown fits its plate on every phone, down to 320 px wide", function()
		for _, width in { 148, 187, 214 } do
			local size = ScreenFit.clockText(width)
			local text = game:GetService("TextService"):GetTextSize("Gravity DOWN in 00:44", size, Enum.Font.GothamBold, Vector2.new(1000, 100))
			expect.truthy(size >= 10 and text.X <= width - ScreenFit.CLOCK_ICON - 4)
		end
	end)

	test("messages never lie over the courier's card or outside the screen", function()
		for _, size in { Vector2.new(545, 338), Vector2.new(640, 300), Vector2.new(359, 558), Vector2.new(320, 560), Vector2.new(844, 332) } do
			local fit = { compact = true, portrait = size.Y > size.X, size = size, bar = nil }
			local area = ScreenFit.messageArea(fit, 90)
			local clear = if fit.portrait then area.Min.Y >= 90 else area.Min.X >= ScreenFit.CARD.X + ScreenFit.CARD.WIDTH + ScreenFit.MENU
			expect.truthy(clear)
			expect.truthy(area.Max.X <= size.X and area.Max.Y <= size.Y and area.Width >= 180)
		end
	end)

	test("the signal's flag is up through the whole warning and comes down after the turn", function()
		expect.near(UptownSignals.flag(30, 30, 1), 0)
		expect.near(UptownSignals.flag(51, 9, 1), 1)
		expect.near(UptownSignals.flag(59.9, 0.1, 1), 1)
		expect.near(UptownSignals.flag(0.1, 59.9, 2), 1)
		expect.near(UptownSignals.flag(10, 50, 2), 0)
		expect.near(UptownSignals.flag(0.1, 59.9, 1), 0) -- nothing has turned when the server starts
	end)

	test("the hammer strikes only at the end", function()
		expect.near(UptownSignals.hammer(20), 0)
		local highest = 0
		for i = 1, 50 do
			highest = math.max(highest, UptownSignals.hammer(i / 10))
		end
		expect.truthy(highest > 0.9 and highest <= 1)
	end)

	test("the newspaper rises to the net in UP, comes back in DOWN and never jumps", function()
		expect.near(UptownLife.paperHeight("DOWN", 5, 1), 0)
		expect.near(UptownLife.paperHeight("UP", 0, 2), 0)
		local top = UptownLife.paperHeight("UP", 60, 2)
		expect.near(UptownLife.paperHeight("DOWN", 0, 3), top)
		expect.near(UptownLife.paperHeight("DOWN", 60, 3), 0)
		local last = 0
		for i = 0, 600 do
			local height = UptownLife.paperHeight("UP", i / 10, 2)
			expect.truthy(height >= last and height - last < 1.5)
			last = height
		end
	end)

	test("payments, price and rates are those of GT-U01", function()
		local pay = {}
		for _, id in { "LOCAL", "UPPER", "RETURN", "TOWER", "PRODUCE" } do
			local template = DeliveryConfig.Templates[id]
			table.insert(pay, `{template.credits}/{template.reputation}`)
		end
		expect.equal(table.concat(pay, " "), "100/1 140/2 140/2 120/1 120/1")
		expect.equal(DeliveryConfig.Upgrades.MK2.price, 300)
	end)
end

--!strict
-- RunUnitTest: runs every case module in Cases and returns the totals. Run it on the server during Play:
--   require(game.ServerStorage.UnitTest.RunUnitTest)()        all cases
--   require(game.ServerStorage.UnitTest.RunUnitTest)("Clock") only modules whose name contains "Clock"

local Cases = script.Parent.Cases

local expect = {}

function expect.equal(actual: any, expected: any)
	if actual ~= expected then
		error(`expected {expected}, got {actual}`, 2)
	end
end

function expect.near(actual: number, expected: number, tolerance: number?)
	if type(actual) ~= "number" or not (math.abs(actual - expected) <= (tolerance or 1e-6)) then
		error(`expected about {expected}, got {actual}`, 2)
	end
end

function expect.truthy(value: any)
	if not value then
		error(`expected a truthy value, got {value}`, 2)
	end
end

function expect.throws(callback: () -> ())
	if pcall(callback) then
		error("expected an error", 2)
	end
end

-- `skipped` are cases about a part of the world that this build does not hold: they did not run, and are no pass.
return function(filter: string?): { run: number, passed: number, failed: number, failures: { string }, skipped: { string } }
	local totals = { run = 0, passed = 0, failed = 0, failures = {} :: { string }, skipped = {} :: { string } }
	for _, module in Cases:GetChildren() do
		if not module:IsA("ModuleScript") or (filter and not string.find(module.Name, filter, 1, true)) then
			continue
		end
		local function test(name: string, callback: () -> ())
			totals.run += 1
			local ok, message = pcall(callback)
			if ok then
				totals.passed += 1
				print(`[PASS] {module.Name} > {name}`)
			else
				totals.failed += 1
				table.insert(totals.failures, `{module.Name} > {name}: {message}`)
				warn(`[FAIL] {module.Name} > {name}: {message}`)
			end
		end
		-- The test function for cases about one part of the world, which are left out where the build has no such part.
		local function part(isHere: boolean, what: string): (name: string, callback: () -> ()) -> ()
			return if isHere
				then test
				else function(name)
					table.insert(totals.skipped, `{module.Name} > {name}: without {what}`)
					print(`[SKIP] {module.Name} > {name}: this build is without {what}`)
				end
		end
		local ok, message = pcall(function()
			(require(module) :: any)({ test = test, expect = expect, part = part })
		end)
		if not ok then
			totals.run += 1
			totals.failed += 1
			table.insert(totals.failures, `{module.Name}: {message}`)
			warn(`[FAIL] {module.Name}: {message}`)
		end
	end
	print(`[SUMMARY] {totals.run} run, {totals.passed} passed, {totals.failed} failed, {#totals.skipped} skipped`)
	return totals
end

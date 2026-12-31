--!strict
-- WorldHands: what the scenes of builds R and S ask of the server, beyond WorldServer. It looks and never helps: work is
-- done by the requests of the game, and only a clock that would take minutes is set forward here.

local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local field = town:WaitForChild("Field")
local FreightLift = require(field:WaitForChild("FreightLift")) :: any
local SalvageYard = require(field:WaitForChild("SalvageYard")) :: any
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local Operation = require(field:WaitForChild("Operation")) :: any
local CourierService = require(town:WaitForChild("CourierService")) :: any
local Ledger = require(town:WaitForChild("Ledger")) :: any
local shared = game:GetService("ReplicatedStorage"):WaitForChild("GravityTown")
local lab = game:GetService("ReplicatedStorage"):WaitForChild("GravityLab") :: any
local FieldConfig = require(shared.FieldConfig)
local Licenses = require(shared.Licenses)
local OperationRules = require(shared.OperationRules)
local Quests = require(shared.Quests)

return function(answers: { [string]: (player: Player, value: any) -> any }, _: any, byRole: { [string]: Player })
	function answers.lift()
		local state, dock = FreightLift.state()
		return { state = state, dock = dock }
	end
	function answers.machine()
		local at, mode = SalvageYard.machineAt()
		return { at = at, mode = mode }
	end
	-- What is left in the world of the work in the field: things, and what hangs on avatars.
	function answers.leftovers()
		local things, hung = {}, 0
		for _, part in CollectionService:GetTagged(FieldConfig.PROP_TAG) do
			table.insert(things, tostring(part:GetAttribute("Asset")))
		end
		table.sort(things)
		for _, player in byRole do
			for _, thing in if player.Character then player.Character:GetChildren() else {} do
				hung += if thing:IsA("Model") then 1 else 0
			end
		end
		return { things = table.concat(things, " "), hung = hung }
	end
	-- As if the time since the last payment of this kind had passed.
	function answers.rested(player, kind)
		local account = ProfileService.getAccount(player)
		if account then
			for _, name in FieldConfig.Awards[kind].counts do
				account.lastPaid[name] = nil
			end
		end
	end
	function answers.counts(player)
		local account = ProfileService.getAccount(player)
		return account and account.delivered
	end
	-- Every licence there is.
	function answers.licensed(player)
		local account = ProfileService.getAccount(player)
		for _, id in Licenses.Order do
			account.licenses[id] = os.time()
		end
		CourierService.refresh(player)
	end
	-- A piece of gear that was bought long ago, worn since then.
	function answers.wear(player, gearId)
		local account = ProfileService.getAccount(player)
		account.upgrades[gearId] = true
		Ledger.equip(account, gearId)
		CourierService.dress(player)
		CourierService.refresh(player)
	end
	function answers.gear(player)
		local account = ProfileService.getAccount(player)
		return { loadout = account.loadout, upgrades = account.upgrades }
	end
	-- Everything a quest waits for, done long ago.
	function answers.before(player, questId)
		local account = ProfileService.getAccount(player)
		for _, other in Quests.before(questId) do
			account.flags[Quests.List[other].key] = #Quests.List[other].steps + 1
		end
		CourierService.refresh(player)
	end
	-- How many couriers have a page in hand, as the server knows it.
	function answers.pages_held()
		local held = 0
		for _, courier in game:GetService("Players"):GetPlayers() do
			held += if SalvageYard.loadOf(courier) == "PAGE" then 1 else 0
		end
		return held
	end
	function answers.round()
		local round = Operation.round()
		return { id = round.id, phase = round.phase, mode = round.mode, winner = round.winner, count = OperationRules.count(round), score = round.score }
	end
	-- Bytes of attributes that the root of this avatar could still take: what is predicted may hold 1024.
	function answers.room(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local low, high = 0, 1100
		while root and low < high do
			local middle = (low + high + 1) // 2
			if pcall(root.SetAttribute, root, "TestRoom", string.rep("a", middle)) then
				low = middle
			else
				high = middle - 1
			end
			root:SetAttribute("TestRoom", nil)
		end
		return low
	end
	-- A rail across a lane that runs along X: `at` is the floor under its middle. A second call takes the first one away, a
	-- call without a value only does that. `wall` is a second, high box so many studs behind it, `tagged` the mark of a rail.
	local rails: { [Player]: Folder } = {}
	function answers.rail(player, value)
		if rails[player] then
			rails[player]:Destroy()
			rails[player] = nil :: any
		end
		if value == nil then
			return
		end
		local folder = Instance.new("Folder")
		folder.Name = "TestRail"
		local function box(x: number, height: number, thick: number): Part
			local part = Instance.new("Part")
			part.Anchored = true
			part.Size = Vector3.new(thick, height, 4)
			part.Position = value.at + Vector3.new(x, height / 2, 0)
			part.Color = Color3.fromRGB(199, 154, 75)
			part.Parent = folder
			return part
		end
		local rail = box(0, value.height, 0.5)
		if value.tagged ~= false then
			CollectionService:AddTag(rail, "GravityVault")
		end
		if value.wall then
			box(value.wall, 9, 1)
		end
		folder.Parent = workspace
		rails[player] = folder
	end
	-- The weight of a cargo, as the motion of its courier feels it (GearStats).
	function answers.weigh(player, control)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			root.Parent:SetAttribute("GT_CargoControl", control)
		end
	end
	-- The two switches of build T1, on this side; a client sets the second one for its own prediction.
	function answers.tune(_, value)
		lab:SetAttribute("MotionProfile", value.profile)
		if value.hook ~= nil then
			lab:SetAttribute("HookEnabled", value.hook)
		end
		require(lab.GravityConfig).Vault.Enabled = value.vault
	end
	function answers.control(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		return root and root.Parent:GetAttributes()
	end
end

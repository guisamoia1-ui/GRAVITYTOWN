--!strict
-- Adventure: what one does on Gravity Town besides walking and carrying parcels (GT-RESET-01): the First Ascension, the
-- chambers of the Institute, the creatures and the people to bring home. Each module is one kind of it and reaches players,
-- accounts and requests only through CourierService. A world without the Institute has none of it.

local Realm = require(game:GetService("ReplicatedStorage"):WaitForChild("GravityTown").Realm)

local Adventure = {}

function Adventure.start()
	if not Realm.Institute then
		return
	end
	require(script.Creatures).start()
	require(script.Carry).start()
	require(script.Training).start()
	require(script.Ascension).start()
	require(script.Party).start()
	require(script.Encounters).start()
	require(script.OrbitalPulse).start()
	require(script.OrbitalRay).start()
	require(script.Discovery).start()
	require(script.Adrift).start()
	require(script.Undercroft).start()
end

return Adventure

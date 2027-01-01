--!strict
-- GravityTownServer: the GT-002 gameplay on top of the Gravity Lab. It reads the clock and the avatars' movement state;
-- gravity, anchoring and recovery stay in the Lab's own services.

require(game:GetService("ReplicatedStorage"):WaitForChild("GravityTown").Atlas).applyLimits() -- where a player may be: the union of the wards
require(script.ArtShelf).start()
require(script.Crowd).start()
require(script.LineWatch).start()
require(script.Latch).start()
require(script.CourierService).start()
require(script.Field).start()
require(script.Adventure).start()

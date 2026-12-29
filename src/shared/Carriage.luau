--!strict
-- Carriage: a floor that travels between two docks, and whoever stands on it (the freight lift of The Divide).
--
-- Nothing is pushed by the floor: a moving part would crush, throw or lose avatars whenever two machines disagree. The
-- car is a picture whose place follows from the shared time alone, and a rider is held at a seat of it, like an avatar at
-- an anchor: the server writes the seat when the doors are shut, server and prediction hold the avatar by the same
-- numbers, and the seat ends by itself when the car has arrived. Dying, leaving and Back to Safety end it at any moment.

local CollectionService = game:GetService("CollectionService")

export type Trip = { trip: number, from: Vector3, to: Vector3, startAt: number, duration: number }

local Carriage = {}

Carriage.TAG = "GravityCarriage"
Carriage.SETTLE_SECONDS = 0.4 -- held on after the arrival, until the floor of the dock is there on every machine
Carriage.RIDE, Carriage.RIDE_TRIP, Carriage.SEAT = "GT_Ride", "GT_RideTrip", "GT_RideSeat"
local LEAD_SECONDS = 0.1 -- the hold follows its point with 1 / PullGain seconds of delay (GravityConfig.Anchor)

-- The way of a trip that is `elapsed` seconds old, from 0 to 1, gently at both ends. Pure.
function Carriage.progress(elapsed: number, duration: number): number
	if duration <= 0 or elapsed >= duration then
		return 1
	end
	return 0.5 - 0.5 * math.cos(math.pi * math.max(0, elapsed) / duration)
end

-- The middle of the car's floor. Pure.
function Carriage.floorAt(trip: Trip, now: number): Vector3
	return trip.from:Lerp(trip.to, Carriage.progress(now - trip.startAt, trip.duration))
end

function Carriage.read(part: Instance): Trip?
	local trip, from, to = part:GetAttribute("Trip"), part:GetAttribute("From"), part:GetAttribute("To")
	local startAt, duration = part:GetAttribute("StartAt"), part:GetAttribute("Duration")
	if type(trip) == "number" and typeof(from) == "Vector3" and typeof(to) == "Vector3" and type(startAt) == "number" and type(duration) == "number" then
		return { trip = trip, from = from, to = to, startAt = startAt, duration = duration }
	end
	return nil
end

-- Where the ride of an avatar is written: on its Humanoid. What is predicted may hold 1024 bytes of attributes, and those of
-- the root are nearly full with the state of its motion and its gear.
function Carriage.ticketOf(root: Instance): Instance
	return root.Parent and root.Parent:FindFirstChildOfClass("Humanoid") or root
end

function Carriage.board(root: Instance, id: string, trip: number, seat: Vector3)
	local ticket = Carriage.ticketOf(root)
	ticket:SetAttribute(Carriage.SEAT, seat)
	ticket:SetAttribute(Carriage.RIDE_TRIP, trip)
	ticket:SetAttribute(Carriage.RIDE, id)
end

-- The point where this avatar is held now, or nil when it rides nothing.
function Carriage.seatOf(root: Instance, now: number): Vector3?
	local ticket = Carriage.ticketOf(root)
	local id = ticket:GetAttribute(Carriage.RIDE)
	if type(id) ~= "string" or id == "" then
		return nil
	end
	local seat = ticket:GetAttribute(Carriage.SEAT)
	for _, part in CollectionService:GetTagged(Carriage.TAG) do
		if part:GetAttribute("Id") == id then
			local trip = Carriage.read(part)
			if trip == nil or typeof(seat) ~= "Vector3" or trip.trip ~= ticket:GetAttribute(Carriage.RIDE_TRIP) or now >= trip.startAt + trip.duration + Carriage.SETTLE_SECONDS then
				return nil
			end
			return Carriage.floorAt(trip, now + LEAD_SECONDS) + seat
		end
	end
	return nil
end

return Carriage

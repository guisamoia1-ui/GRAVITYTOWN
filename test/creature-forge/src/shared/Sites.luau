--!strict
-- Sites: one test ground for each creature. Places are those of this lab only; the definitive ones come after the islands
-- are finished. `id` is the proposed name of the discovery site. Ranges start from the dossiers (lab range in studs).

local Sites = {}

-- Studs from the middle of the site. The ledge is a prop of this lab, with a ramp down: the way out is always open.
export type Lift = { from: Vector3, to: Vector3, ledge: Vector3, peak: number, seconds: number, radius: number }
export type Site = {
	id: string, creature: string, region: number, boss: boolean, title: string, home: string, hint: string,
	at: Vector3, range: number, start: number, commit: { at: Vector3, size: Vector3 }?, walk: number, field: string, mood: string,
	gaze: Vector3?, -- where the first thing to see appears, from the middle of the site
	turn: number, -- degrees about the vertical: which side of the creature the visitor meets
	side: number, -- studs: how far the creature stands to the right of the line that the visitor walks
	lens: number?, -- degrees of view that the film of this site needs
	lift: Lift?, -- where the pulse of this creature puts a dummy, and a player who asked for it
}

Sites.REGIONS = { "Gravity Town", "Verdant Crown", "Azure Sanctum", "Sunfall", "Tempest Veil", "Frostveil" }
Sites.SPACING = 900

local list: { Site } = {}
local function add(region: number, boss: boolean, creature: string, id: string, title: string, hint: string, x: number, z: number, range: number, start: number, walk: number, field: string?, commit: any?, gaze: Vector3?, turn: number?, side: number?, lens: number?)
	table.insert(list, {
		id = id, creature = creature, region = region, boss = boss, title = title, home = Sites.REGIONS[region], hint = hint,
		at = Vector3.new((region - 1) * Sites.SPACING + x, 0, z), range = range, start = start, commit = commit, walk = walk,
		field = field or "UP", mood = Sites.REGIONS[region], gaze = gaze, turn = turn or 0, side = side or 0, lens = lens,
	})
end

add(1, true, "GT_B01_ORBITAL_COLOSSUS", "GT_CF_B01_RUIN_TWIN_TOWERS", "Orbital Colossus", "Its pull points UP: watch the rings, they lean before it does.", 0, 0, 95, 150, 70)
add(1, false, "GT_M01_ORBITAL_RAY", "GT_CF_M01_RAY_ORRERY", "Orbital Ray", "It glides on UP pulses.", -230, 120, 30, 46, 16)
add(1, false, "GT_M01_ANCHOR_GARGOYLE", "GT_CF_M01_ANCHOR_PLINTH", "Anchor Gargoyle", "Its tail is the anchor: where it hooks, it stays.", 230, 120, 28, 44, 14)
add(2, true, "GT_B02_ROOT_TITAN", "GT_CF_B02_WATCHING_GROVE", "Root Titan", "Roots pull sideways: every trunk is a floor.", 0, 0, 140, 175, 60, "UP", { at = Vector3.new(14, 10, 72), size = Vector3.new(66, 24, 40) }, Vector3.new(-16, 46, 70))
add(2, false, "GT_M02_ROOT_BOAR", "GT_CF_M02_BREATHING_MOUND", "Root Boar", "It charges along the field, never across it.", -230, 120, 28, 44, 15)
add(2, false, "GT_M02_HOLLOW_LYNX", "GT_CF_M02_HOLLOW_TRUNK", "Hollow Lynx", "It leaps from wall to wall.", 230, 120, 30, 46, 14, nil, nil, Vector3.new(0, 7, -7))
add(3, true, "GT_B03_REEF_LEVIATHAN", "GT_CF_B03_BREATHING_REEF", "Reef Leviathan", "All flows meet where it floats.", 0, -20, 130, 185, 90)
add(3, false, "GT_M03_REEF_MANTA", "GT_CF_M03_CORAL_LEAF", "Reef Manta", "It rides the converging flow.", -230, 120, 30, 46, 16)
add(3, false, "GT_M03_SHELL_CRAB", "GT_CF_M03_TURNING_SHELL", "Shell Crab", "Sideways is its forward.", 230, 120, 26, 42, 10)
add(4, true, "GT_B04_DUNE_BASTION", "GT_CF_B04_UNFOLDING_CANYON", "Dune Bastion", "Two walls, two downs: its shields choose one.", 0, 0, 110, 165, 80, nil, nil, Vector3.new(112, 62, -66), -90, 125)
add(4, false, "GT_M04_DUNE_SCARAB", "GT_CF_M04_SAND_CIRCLE", "Dune Scarab", "The sand falls toward its shell.", -230, 120, 26, 42, 11)
add(4, false, "GT_M04_SOLAR_LIZARD", "GT_CF_M04_GLASS_VEIN", "Solar Glass Lizard", "It warms its glass, then runs.", 230, 120, 28, 44, 14)
add(5, true, "GT_B05_STORM_RAKER", "GT_CF_B05_FOUR_FINS_PERCH", "Storm Raker", "The wind turns around it: lean with the flow.", 0, -30, 150, 210, 120)
add(5, false, "GT_M05_RIFT_HAWK", "GT_CF_M05_WINGED_STONE", "Rift Hawk", "It falls upward from its rock.", -230, 120, 30, 46, 18, nil, nil, Vector3.new(4, 10, 0), nil, nil, 52)
add(5, false, "GT_M05_CRAG_CRAWLER", "GT_CF_M05_LILAC_RIDGE", "Crag Crawler", "Its hooks hold on any normal.", 230, 120, 26, 42, 12)
add(6, true, "GT_B06_GLACIAL_BEHEMOTH", "GT_CF_B06_SLEEPING_GLACIER", "Glacial Behemoth", "Its pulse turns the world upside down.", 0, -70, 180, 245, 85)
list[#list].lift = { from = Vector3.new(-30, 2.4, 152), to = Vector3.new(-96, 26, 168), ledge = Vector3.new(34, 2, 26), peak = 34, seconds = 5.6, radius = 200 }
add(6, false, "GT_M06_PRISM_WOLF", "GT_CF_M06_PRISM_DRIFT", "Prism Wolf", "It steps where the mirror steps.", -230, 120, 30, 46, 15)
add(6, false, "GT_M06_FROST_BORER", "GT_CF_M06_FROST_HEAVE", "Frost Borer", "It digs toward either ground.", 230, 120, 26, 42, 11)

Sites.list = list
Sites.FIELDS = { "UP", "LATERAL", "RADIAL", "FLOW" }

-- The frame of a creature on its ground: root at the contact, +Y along the local normal, +Z where it looks. The preview
-- of a local field only turns this frame; Workspace.Gravity is never touched.
function Sites.root(site: Site, field: string, size: number): CFrame
	local home = CFrame.new(site.at + Vector3.new(site.side, 0, 0)) * CFrame.Angles(0, math.rad(site.turn), 0)
	if field == "LATERAL" then
		return home * CFrame.new(-size * 0.7, size * 0.75, 0) * CFrame.Angles(0, 0, math.rad(-90))
	elseif field == "RADIAL" then
		local r = size * 1.1
		return home * CFrame.Angles(0, 0, math.rad(-38)) * CFrame.new(0, r * 0.25, 0)
	elseif field == "FLOW" then
		return home * CFrame.new(0, size * 0.55, -size * 0.35) * CFrame.Angles(math.rad(62), 0, 0)
	end
	return home
end

return Sites

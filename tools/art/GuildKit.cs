// GuildKit: the things of the work that couriers do together in The Divide: great cargo, the posts that steady it, the
// automaton of the salvage yard, the shield and the tether, and what the operations are about.
// References: REF-005 B (iron strongbox), REF-009 B and C (cargo shield, ring wand), REF-007 A and C (the colours of the two
// sides), REF-006 A (winch). C# 5, .NET Framework only.
using System;

public static partial class OldUptown
{
    static bool ThingGuild(CityKit k, string name)
    {
        switch (name)
        {
            case "GreatCargo": GreatCargo(k); return true; // origin in its middle, 5.4 by 4.4 by 4.4
            case "SteadyPost":
                k.Box(Hazard, -2.6, 0.02, -2.6, 2.6, 0.06, -2.2, "d"); k.Box(Hazard, -2.6, 0.02, 2.2, 2.6, 0.06, 2.6, "d"); k.Box(CityKit.Iron, -0.9, 0, -0.9, 0.9, 0.5, 0.9, "d"); k.Tube(CityKit.Petrol, V(0, 0.5, 0), V(0, 3, 0), 0.55, 0.42, 12, true); k.Tube(CityKit.Brass, V(0, 2.4, 0), V(0, 2.7, 0), 0.62, 0.62, 12, true);
                k.Ring(CityKit.Brass, 0, 4, 0.75, 1.05, -0.16, 0.16, 0, 360, 18, 1); k.Ball(CityKit.Glow, 0, 4, 0, 0.45, 0.45, 0.45, 10, 8); foreach (double u in new double[] { -0.8, 0.8 }) k.Bar(CityKit.Copper, V(u, 0.4, 0), V(u * 0.6, 2.6, 0), 0.16); return true;
            case "Reclaimer": Reclaimer(k); return true;
            case "ShieldDisc": // REF-009 B, facing +z
                k.Tube(CityKit.Petrol, V(0, 0, 0), V(0, 0, 0.35), 2.3, 2.1, 24, true); k.Ring(CityKit.Brass, 0, 0, 2.2, 2.55, -0.1, 0.45, 0, 360, 24, 1); for (int i = 0; i < 4; i++) { double g = i * Math.PI / 2, c = Math.Cos(g), s = Math.Sin(g); k.Bar(CityKit.Brass, V(c * 0.8, s * 0.8, 0.42), V(c * 2.3, s * 2.3, 0.3), 0.34); }
                k.Tube(CityKit.Copper, V(0, 0, 0.3), V(0, 0, 0.8), 0.95, 0.7, 16, true); k.Ball(CityKit.Glow, 0, 0, 0.75, 0.55, 0.55, 0.3, 12, 8); foreach (double u in new double[] { -0.3, 0, 0.3 }) k.Bar(CityKit.Copper, V(u, -0.55, 0.98), V(u, 0.55, 0.98), 0.08); return true;
            case "TetherWand": // REF-009 C, along +z
                k.Tube("WoodDark", V(0, 0, -1.4), V(0, 0, 0.4), 0.16, 0.18, 10, true); k.Tube(CityKit.Iron, V(0, 0, 0.4), V(0, 0, 1.2), 0.26, 0.22, 10, true); k.Ball(CityKit.Glow, 0, 0, 0.8, 0.3, 0.2, 0.3, 8, 6); k.Colour("#7a2f33"); k.Box(CityKit.Paint, -0.05, -0.9, -0.2, 0.05, -0.1, 0.25);
                { KitFrame f = k.F; double[] o = f.Point(V(0, 0, 2)); k.F = new KitFrame(o[0], o[1], o[2], f.W, f.U); k.Ring(CityKit.Iron, 0, 0, 0.6, 0.85, -0.12, 0.12, 0, 360, 18, 1); k.Ring(CityKit.Glow, 0, 0, 0.53, 0.6, -0.07, 0.07, 0, 360, 18, 1); k.F = f; } return true;
            case "Manifest": // one tube, half brass and green, half iron and wine: what both sides look for
                k.Tube(CityKit.Petrol, V(-1.5, 0, 0), V(0, 0, 0), 0.62, 0.62, 14, true); k.Tube(CityKit.Brass, V(-1.75, 0, 0), V(-1.4, 0, 0), 0.75, 0.75, 14, true); k.Colour("#6a2730"); k.Tube(CityKit.Paint, V(0, 0, 0), V(1.5, 0, 0), 0.62, 0.62, 14, true); k.Tube(CityKit.Iron, V(1.4, 0, 0), V(1.75, 0, 0), 0.75, 0.75, 14, true);
                k.Tube(CityKit.Glow, V(-0.12, 0, 0), V(0.12, 0, 0), 0.7, 0.7, 14, true); foreach (double u in new double[] { -0.8, 0.8 }) k.Tube(CityKit.Copper, V(u - 0.1, 0, 0), V(u + 0.1, 0, 0), 0.68, 0.68, 14, true); return true;
            case "ManifestStand":
                k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.8, 0), 2.4, 2.2, 8, true); k.Tube(CityKit.Petrol, V(0, 0.8, 0), V(0, 1.3, 0), 1.7, 1.5, 16, true); Hoop(k, CityKit.Brass, 0, 1.32, 0, 1.3, 0.14); Hoop(k, CityKit.Glow, 0, 0.84, 0, 1.95, 0.1); return true;
            case "StandUptown": SideStand(k, "#1f5f55", CityKit.Brass, CityKit.Petrol, false); return true;
            case "StandDowntown": SideStand(k, "#6a2730", CityKit.Copper, CityKit.Iron, true); return true;
        }
        return false;
    }

    static void GreatCargo(CityKit k)
    {
        const double x = 2.7, y = 2.2, z = 2.2; k.Colour("#7c3430"); k.Box(CityKit.Paint, -x + 0.2, -y + 0.2, -z + 0.2, x - 0.2, y - 0.2, z - 0.2);
        foreach (double v in new double[] { -y, y - 0.55 }) foreach (double w in new double[] { -z, z - 0.55 }) k.Box(CityKit.Iron, -x, v, w, x, v + 0.55, w + 0.55); foreach (double u in new double[] { -x, x - 0.55 }) foreach (double w in new double[] { -z, z - 0.55 }) k.Box(CityKit.Iron, u, -y, w, u + 0.55, y, w + 0.55, "td"); foreach (double u in new double[] { -x, x - 0.55 }) foreach (double v in new double[] { -y, y - 0.55 }) k.Box(CityKit.Iron, u, v, -z, u + 0.55, v + 0.55, z, "bf");
        foreach (double u in new double[] { -x, x }) foreach (double v in new double[] { -y, y }) foreach (double w in new double[] { -z, z }) k.Box(CityKit.Brass, u - 0.36, v - 0.36, w - 0.36, u + 0.36, v + 0.36, w + 0.36);
        foreach (double w in new double[] { -z + 0.05, z - 0.05 }) { k.Bar(CityKit.Iron, V(-x + 0.5, -y + 0.5, w), V(x - 0.5, y - 0.5, w), 0.34); k.Bar(CityKit.Iron, V(-x + 0.5, y - 0.5, w), V(x - 0.5, -y + 0.5, w), 0.34); }
        foreach (double u in new double[] { -1.7, 1.7 }) k.Ring(CityKit.Iron, u, y + 0.45, 0.32, 0.55, -0.12, 0.12, 0, 360, 12, 1); k.Box(CityKit.Brass, -0.75, -0.75, z - 0.05, 0.75, 0.75, z + 0.18); k.Ball(CityKit.Glow, 0, 0, z + 0.18, 0.3, 0.3, 0.12, 10, 6);
    }

    // The automaton of the salvage yard: a barrel of rivets on two skids, a lamp for an eye and two hooks. 9 studs, looks along +z.
    static void Reclaimer(CityKit k)
    {
        foreach (double u in new double[] { -1.9, 1.9 }) { k.Box(CityKit.Iron, u - 0.65, 0, -2.4, u + 0.65, 1.1, 2.4); k.Box(CityKit.Copper, u - 0.75, 0.4, -2.55, u + 0.75, 0.7, 2.55); k.Bar(CityKit.Iron, V(u, 1, 0), V(u * 0.62, 3.2, 0), 0.8); k.Ball(CityKit.Brass, u * 0.8, 2.2, 0, 0.55, 0.55, 0.55, 8, 6); }
        k.Tube(CityKit.Petrol, V(0, 2.8, 0), V(0, 6.6, 0), 1.9, 2.3, 16, true); foreach (double v in new double[] { 2.9, 4.6, 6.4 }) k.Tube(CityKit.Brass, V(0, v, 0), V(0, v + 0.35, 0), 2.35, 2.35, 16, true); k.Colour("#b5673a"); k.Box(CityKit.Paint, -1.0, 3.5, 1.7, 1.0, 4.4, 2.35);
        k.Tube(CityKit.Iron, V(0, 6.7, 0), V(0, 7.2, 0), 1.2, 1.2, 14, true); k.Ball(CityKit.Petrol, 0, 8, 0, 1.45, 1.2, 1.45, 14, 10); k.Tube(CityKit.Brass, V(0, 8, 0.9), V(0, 8, 1.9), 0.95, 0.85, 16, true); k.Ball(CityKit.Glow, 0, 8, 1.85, 0.72, 0.72, 0.35, 12, 8); foreach (double u in new double[] { -0.45, 0, 0.45 }) k.Bar(CityKit.Iron, V(u, 7.2, 2.05), V(u, 8.8, 2.05), 0.1);
        k.Tube(CityKit.Copper, V(0.9, 9, -0.3), V(0.9, 10.2, -0.3), 0.3, 0.4, 10, true);
        foreach (double u in new double[] { -1, 1 }) { k.Ball(CityKit.Brass, u * 2.5, 5.9, 0, 0.7, 0.7, 0.7, 10, 8); k.Bar(CityKit.Iron, V(u * 2.6, 5.9, 0), V(u * 3.3, 4, 1.2), 0.5); k.Bar(CityKit.Iron, V(u * 3.3, 4, 1.2), V(u * 3.1, 3.4, 3), 0.42); k.Ring(CityKit.Copper, u * 3.1, 3.1, 0.45, 0.75, 2.8, 3.1, 200, 500, 12, 1); }
    }

    static void SideStand(CityKit k, string cloth, string metal, string frame, bool torn)
    {
        k.Box(CityKit.Stone, -2.6, 0, -2.6, 2.6, 0.7, 2.6, "d"); k.Box(frame, -2.1, 0.7, -2.1, 2.1, 1.4, 2.1, "d"); Hoop(k, metal, 0, 1.46, 0, 1.6, 0.2); k.Box(frame, -0.3, 0.7, -2.9, 0.3, 11, -2.3, "d"); k.Box(metal, -2, 10.4, -2.85, 2, 10.8, -2.35); k.Ball(metal, 0, 11.4, -2.6, 0.5, 0.5, 0.5, 10, 8);
        k.Colour(cloth); const double w = -2.2; if (!torn) { k.Box(CityKit.Paint, -1.6, 4.2, w - 0.1, 1.6, 10.4, w); k.Face(CityKit.Paint, V(-1.6, 4.2, w), V(0, 2.8, w), V(1.6, 4.2, w)); k.Face(CityKit.Paint, V(1.6, 4.2, w - 0.1), V(0, 2.8, w - 0.1), V(-1.6, 4.2, w - 0.1)); }
        else { k.Box(CityKit.Paint, -1.6, 5, w - 0.1, 1.6, 10.4, w); foreach (double u in new double[] { -1.1, 0, 1.1 }) { k.Face(CityKit.Paint, V(u - 0.5, 5, w), V(u + 0.1, 3 + Math.Abs(u), w), V(u + 0.5, 5, w)); k.Face(CityKit.Paint, V(u + 0.5, 5, w - 0.1), V(u + 0.1, 3 + Math.Abs(u), w - 0.1), V(u - 0.5, 5, w - 0.1)); } }
        k.Ring(metal, 0, 7.4, 0.62, 0.9, w - 0.02, w + 0.1, 0, 360, 18, 1); k.Bar(metal, V(0, torn ? 6.6 : 8.2, w + 0.06), V(-0.5, 7.4, w + 0.06), 0.16); k.Bar(metal, V(0, torn ? 6.6 : 8.2, w + 0.06), V(0.5, 7.4, w + 0.06), 0.16);
    }
}

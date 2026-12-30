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
            // A Gravity Convergence (GT-B02): the weight that broke loose, the six stations that tame it, and the colours of whoever did.
            case "RupturedWeight": RupturedWeight(k); return true;
            case "Regulator": Regulator(k); return true;
            case "TurbineBrake": TurbineBrake(k); return true;
            case "SafetyValve": SafetyValve(k); return true;
            case "StationRing": // origin in its middle, facing +z
                k.Ring(CityKit.Brass, 0, 0, 1.55, 1.85, -0.2, 0.2, 0, 360, 24, 1); k.Ring(CityKit.Glow, 0, 0, 1.2, 1.5, -0.12, 0.12, 0, 360, 24, 1); foreach (int s in new int[] { 1, -1 }) { k.Bar(CityKit.Glow, V(-0.6, s * 0.1, 0), V(0, s * 0.75, 0), 0.24); k.Bar(CityKit.Glow, V(0.6, s * 0.1, 0), V(0, s * 0.75, 0), 0.24); }
                return true;
            case "AlarmLamp": // hangs from its origin
                k.Box(CityKit.Iron, -0.7, -0.3, -0.7, 0.7, 0, 0.7); k.Tube(CityKit.Brass, V(0, -0.6, 0), V(0, -0.3, 0), 0.75, 0.6, 14, true); k.Ball(CityKit.Glow, 0, -1.05, 0, 0.6, 0.7, 0.6, 12, 8); for (int i = 0; i < 4; i++) { double g = i * Math.PI / 2 + 0.4, c = Math.Cos(g) * 0.72, s = Math.Sin(g) * 0.72; k.Bar(CityKit.Iron, V(c, -0.5, s), V(c * 0.6, -1.85, s * 0.6), 0.1); } k.Ball(CityKit.Iron, 0, -1.85, 0, 0.42, 0.16, 0.42, 10, 6);
                return true;
            case "FlagUptown": VictoryFlag(k, "#1f5f55", "#e6d3a8", CityKit.Brass, false); return true;
            case "FlagDowntown": VictoryFlag(k, "#6a2730", "#d8a07a", CityKit.Copper, true); return true;
        }
        return false;
    }

    // The old balance of the two cities: a plumb bob as big as a house, on two chains where there were four. The origin is
    // where it hangs from, 141 studs above its crown.
    static void RupturedWeight(CityKit k)
    {
        const double S = 1.7, tip = -175, low = tip + 8 * S, top = low + 12 * S; const int n = 24;
        k.Tube(CityKit.Iron, V(0, low, 0), V(0, top, 0), 7 * S, 6.2 * S, n, true); k.Tube(CityKit.Petrol, V(0, tip + 1.2 * S, 0), V(0, low, 0), 1.1 * S, 6.6 * S, n, true); k.Tube(CityKit.Brass, V(0, tip, 0), V(0, tip + 1.6 * S, 0), 0.25 * S, 1.5 * S, 12, true);
        foreach (double v in new double[] { low - 0.4 * S, low + 5 * S, top - 0.9 * S }) k.Tube(CityKit.Brass, V(0, v, 0), V(0, v + 1.1 * S, 0), 7.35 * S, 7.25 * S, n, true);
        for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6, c = Math.Cos(g), s = Math.Sin(g); foreach (double v in new double[] { 2.4, 8.4 }) k.Ball(CityKit.Copper, c * 7 * S, low + v * S, s * 7 * S, 0.4 * S, 0.4 * S, 0.4 * S, 6, 4); k.Bar(CityKit.Copper, V(c * 6.5 * S, low - 0.6 * S, s * 6.5 * S), V(c * 1.5 * S, tip + 1.6 * S, s * 1.5 * S), 0.42 * S); }
        // what breaks out of it: cracks that glow, down three of its sides
        double[][] crack = { new double[] { 0, 11.4, 5, 9.2 }, new double[] { 5, 9.2, -4, 6.7 }, new double[] { -4, 6.7, 6, 4.2 }, new double[] { 6, 4.2, 1, 1.4 }, new double[] { -4, 6.7, -13, 5.6 }, new double[] { 6, 4.2, 15, 3.1 } };
        foreach (double turn in new double[] { 20, 140, 260 }) foreach (double[] c in crack) { double a = (turn + c[0]) * Math.PI / 180, b = (turn + c[2]) * Math.PI / 180, r0 = (7.04 - 0.066 * c[1]) * S, r1 = (7.04 - 0.066 * c[3]) * S; k.Bar(CityKit.Glow, V(Math.Cos(a) * r0, low + c[1] * S, Math.Sin(a) * r0), V(Math.Cos(b) * r1, low + c[3] * S, Math.Sin(b) * r1), 0.66 * S); }
        k.Tube(CityKit.Glow, V(0, low - 1.3 * S, 0), V(0, low - 0.4 * S, 0), 6.5 * S, 6.9 * S, n, true); k.Tube(CityKit.Glow, V(0, top - 2.6 * S, 0), V(0, top - 2.1 * S, 0), 6.5 * S, 6.5 * S, n, true);
        k.Tube(CityKit.Iron, V(0, top, 0), V(0, top + 2.6 * S, 0), 3.4 * S, 2.2 * S, 14, true); foreach (int side in new int[] { 1, -1 }) { k.Ring(CityKit.Brass, side * 7.4, top + 2.6, 1.6, 2.8, -0.6, 0.6, 0, 360, 14, 1); LongChain(k, V(side * 7.4, top + 4, 0), V(side * 7.4, 0, 0)); }
        // the two that tore
        foreach (int side in new int[] { 1, -1 }) { double[] a = V(0, top + 1.2, side * 7.4), b = V(side * 2.6, top + 10, side * 12), c = V(side * 6, top + 5, side * 15); k.Bar(CityKit.Iron, a, b, 1); k.Bar(CityKit.Iron, b, c, 1); k.Ball(CityKit.Glow, c[0], c[1], c[2], 1, 1, 1, 8, 6); }
    }
    static void LongChain(CityKit k, double[] from, double[] to)
    {
        double rise = to[1] - from[1]; k.Bar(CityKit.Iron, from, to, 0.36); for (double v = 1; v < rise - 2; v += 5.2) { double y = from[1] + v; bool across = ((int)(v / 5.2)) % 2 == 0; k.Box(CityKit.Iron, from[0] - (across ? 0.75 : 0.28), y, from[2] - (across ? 0.28 : 0.75), from[0] + (across ? 0.75 : 0.28), y + 2.6, from[2] + (across ? 0.28 : 0.75)); }
    }

    // On the ground: a wheel to turn, a dial that says how far (REF-006 A). Works from any side.
    static void Regulator(CityKit k)
    {
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.5, 0), 2.1, 1.95, 8, true); k.Tube(CityKit.Petrol, V(0, 0.5, 0), V(0, 2.7, 0), 1.2, 0.95, 14, true); foreach (double v in new double[] { 0.6, 2.5 }) k.Tube(CityKit.Brass, V(0, v, 0), V(0, v + 0.3, 0), 1.35, 1.3, 14, true);
        Hoop(k, CityKit.Brass, 0, 3.3, 0, 1.7, 0.2); for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3; k.Bar(CityKit.Copper, V(0, 3.2, 0), V(Math.Cos(g) * 1.7, 3.3, Math.Sin(g) * 1.7), 0.18); } k.Ball(CityKit.Brass, 0, 3.4, 0, 0.45, 0.35, 0.45, 10, 6); k.Tube(CityKit.Glow, V(0, 2.82, 0), V(0, 2.98, 0), 1.02, 1.02, 14, true);
        foreach (int s in new int[] { 1, -1 }) { k.Ring(CityKit.Brass, 0, 1.6, 0.55, 0.72, s > 0 ? 1.02 : -1.32, s > 0 ? 1.32 : -1.02, 0, 360, 16, 1); k.Box(CityKit.Glow, -0.07, 1.6, s > 0 ? 1.2 : -1.26, 0.07, 2.1, s > 0 ? 1.26 : -1.2); }
        foreach (int s in new int[] { 1, -1 }) { k.Bar(CityKit.Copper, V(s * 1.1, 1.2, 0), V(s * 1.8, 1.2, 0), 0.4); k.Bar(CityKit.Copper, V(s * 1.8, 1.3, 0), V(s * 1.8, 0, 0), 0.4); }
    }

    // On a gantry under the net: the fan that the loose force drives, its brake, and the four chains the gantry hangs by.
    static void TurbineBrake(CityKit k)
    {
        k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 0.4, 0), 1.7, 1.5, 12, true); k.Tube(CityKit.Petrol, V(0, 0.4, 0), V(0, 10.6, 0), 0.42, 0.42, 10, true); k.Tube(CityKit.Brass, V(0, 2.6, 0), V(0, 3.4, 0), 0.9, 0.9, 14, true); k.Tube(CityKit.Glow, V(0, 3.4, 0), V(0, 3.65, 0), 0.8, 0.8, 14, true);
        for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3, c = Math.Cos(g), s = Math.Sin(g), t = Math.Cos(g + 0.42), u = Math.Sin(g + 0.42); double[] a = V(c * 0.5, 7.1, s * 0.5), b = V(c * 2.7, 7.4, s * 2.7), d = V(t * 2.7, 6.6, u * 2.7), e = V(t * 0.5, 6.8, u * 0.5); k.Face(CityKit.Copper, a, b, d, e); k.Face(CityKit.Copper, e, d, b, a); }
        k.Tube(CityKit.Brass, V(0, 6.5, 0), V(0, 7.5, 0), 0.75, 0.75, 12, true); k.Bar(CityKit.Iron, V(0.6, 3, 0), V(2.1, 4.2, 0), 0.26); k.Ball(CityKit.Brass, 2.1, 4.2, 0, 0.36, 0.36, 0.36, 8, 6);
        foreach (int u in new int[] { 1, -1 }) foreach (int w in new int[] { 1, -1 }) { k.Bar(CityKit.Iron, V(u * 5.6, 0, w * 4.6), V(u * 5.6, 11, w * 4.6), 0.18); k.Tube(CityKit.Brass, V(u * 5.6, 0, w * 4.6), V(u * 5.6, 0.5, w * 4.6), 0.4, 0.3, 8, true); }
        k.Box(CityKit.Brass, -5.95, -0.55, -4.95, 5.95, 0.03, -4.7); k.Box(CityKit.Brass, -5.95, -0.55, 4.7, 5.95, 0.03, 4.95); k.Box(CityKit.Brass, -5.95, -0.55, -4.95, -5.7, 0.03, 4.95); k.Box(CityKit.Brass, 5.7, -0.55, -4.95, 5.95, 0.03, 4.95);
    }

    // At the wall under the roof: two pipes and a red wheel that wants four hands. Its back is -z.
    static void SafetyValve(CityKit k)
    {
        k.Box(CityKit.Iron, -2.2, 0, -1.5, 2.2, 0.4, 0.4); foreach (double u in new double[] { -1.3, 1.3 }) { k.Tube(CityKit.Copper, V(u, 0.4, -0.8), V(u, 8.6, -0.8), 0.5, 0.5, 12, true); foreach (double v in new double[] { 1, 5.6, 7.8 }) k.Tube(CityKit.Brass, V(u, v, -0.8), V(u, v + 0.45, -0.8), 0.68, 0.68, 12, true); }
        k.Bar(CityKit.Copper, V(-1.3, 3.4, -0.8), V(1.3, 3.4, -0.8), 0.8); k.Tube(CityKit.Petrol, V(0, 3.4, -1), V(0, 3.4, 0.3), 0.85, 0.7, 14, true); k.Colour("#9c2f28"); k.Ring(CityKit.Paint, 0, 3.4, 1.15, 1.45, 0.35, 0.62, 0, 360, 20, 1); foreach (double g in new double[] { 0, Math.PI / 3, Math.PI * 2 / 3 }) k.Bar(CityKit.Paint, V(Math.Cos(g) * 1.2, 3.4 + Math.Sin(g) * 1.2, 0.48), V(-Math.Cos(g) * 1.2, 3.4 - Math.Sin(g) * 1.2, 0.48), 0.17);
        k.Tube(CityKit.Brass, V(0, 6.4, -0.8), V(0, 6.4, 0), 0.95, 0.95, 16, true); k.Ball(CityKit.Glow, 0, 6.4, 0, 0.7, 0.7, 0.14, 14, 6); k.Bar(CityKit.Copper, V(-1.3, 6.4, -0.8), V(1.3, 6.4, -0.8), 0.4);
    }

    // Hangs from its origin, 8 wide and 11 long, the same from both sides.
    static void VictoryFlag(CityKit k, string cloth, string edge, string metal, bool torn)
    {
        k.Tube(metal, V(-4.2, 0, 0), V(4.2, 0, 0), 0.22, 0.22, 10, true); foreach (int s in new int[] { 1, -1 }) { k.Ball(metal, s * 4.4, 0, 0, 0.42, 0.42, 0.42, 10, 6); k.Bar(CityKit.Iron, V(s * 2.6, 0, 0), V(s * 2.6, 1.2, 0), 0.14); }
        foreach (int s in new int[] { 1, -1 })
        {
            double w = s * 0.08; Action<string, double[], double[], double[]> tri = delegate(string m, double[] a, double[] b, double[] c) { if (s > 0) k.Face(m, a, b, c); else k.Face(m, c, b, a); }; Action<double, double, double, double, double> quad = delegate(double x0, double y0, double x1, double y1, double z) { tri(CityKit.Paint, V(x0, y0, z), V(x1, y0, z), V(x1, y1, z)); tri(CityKit.Paint, V(x0, y0, z), V(x1, y1, z), V(x0, y1, z)); };
            k.Colour(cloth); quad(-3.6, -8.4, 3.6, -0.1, w); if (torn) foreach (double u in new double[] { -2.4, 0, 2.4 }) tri(CityKit.Paint, V(u - 1.2, -8.4, w), V(u + 0.2, -11 + Math.Abs(u) * 0.4, w), V(u + 1.2, -8.4, w)); else { tri(CityKit.Paint, V(-3.6, -8.4, w), V(-3.6, -11, w), V(0, -8.4, w)); tri(CityKit.Paint, V(0, -8.4, w), V(3.6, -11, w), V(3.6, -8.4, w)); }
            k.Colour(edge); quad(-3.6, -1, 3.6, -0.7, w * 1.3); foreach (int e in new int[] { 1, -1 }) quad(e * 3.2 - 0.12, -8.4, e * 3.2 + 0.12, -1, w * 1.3);
            k.Ring(CityKit.Paint, 0, -4.7, 1.7, 2.1, Math.Min(w, w * 2), Math.Max(w, w * 2), 0, 360, 24, 1); double tipY = torn ? -6.1 : -3.3, wide = torn ? -4.6 : -4.8; tri(CityKit.Paint, V(-1, wide, w * 1.5), V(1, wide, w * 1.5), V(0, tipY, w * 1.5)); tri(CityKit.Paint, V(0, tipY, w * 1.5), V(1, wide, w * 1.5), V(-1, wide, w * 1.5)); quad(-0.28, torn ? -4.6 : -6, 0.28, torn ? -3.4 : -4.8, w * 1.5);
        }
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

// Monuments: the large things of the districts beyond the first square. One can walk into or through every one that stands
// on a street. Their solid boxes are in ward-kit.json. References opened for them: WORLD-04 A (teal station vault on a stone
// viaduct, glass domes on the garden island, white capital with arcades, airship with a blue banner, bronze disc with a
// turquoise core under the rock), WORLD-04 B (crane on a ledge), WORLD-04 C (hydrangeas). C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    static bool Monument(CityKit k, string name)
    {
        switch (name)
        {
            case "GlassDome": GlassDome(k); return true;
            case "GreatGlasshouse": Vaulted(k, 17, 80, 13, 15, "Ashlar", true); PalmsIn(k, 80); return true;
            case "RailStation": Vaulted(k, 22, 96, 17, 17, "Ashlar", false); return true;
            case "Hangar": Hangar(k); return true;
            case "WhitePalace": WhitePalace(k); return true;
            case "Observatory": Observatory(k); return true;
            case "Rotunda": Rotunda(k); return true;
            case "TriumphArch": TriumphArch(k); return true;
            case "BellTower": BellTower(k, "BrickRed", CityKit.Stone, "RoofTeal"); return true;
            case "WhiteTower": BellTower(k, "PlasterCream", "WhiteStone", "RoofBlue"); return true;
            case "Lighthouse": Lighthouse(k); return true;
            case "HarborCrane": HarborCrane(k); return true;
            case "SkyShip": SkyShip(k); return true;
            case "StabiliserRing": StabiliserRing(k); return true;
            case "Hydrangea": Hydrangea(k); return true;
        }
        return false;
    }

    // Points of half an ellipse from +w over the top to -w.
    static double[][] Arc(double w, double foot, double rise, int parts) { double[][] a = new double[parts + 1][]; for (int i = 0; i <= parts; i++) { double g = Math.PI * i / parts; a[i] = V(Math.Cos(g) * w, foot + Math.Sin(g) * rise, 0); } return a; }
    static double[] In(double[] p, double z) { return V(p[0], p[1], z); }

    // A long hall of glass on iron ribs over a low stone arcade, open at both ends (along z). w: half its width.
    static void Vaulted(CityKit k, double w, double length, double eave, double rise, string stone, bool plants)
    {
        const int parts = 14; double half = length / 2; double[][] arc = Arc(w, eave, rise, parts); int bays = (int)Math.Round(length / 8); double bay = length / bays;
        for (int n = 0; n < bays; n++) for (int i = 0; i < parts; i++)
            {
                double z0 = half - n * bay, z1 = z0 - bay; bool solid = !plants && (i == 0 || i == parts - 1); k.Face(solid ? "RoofTeal" : "Glass", V(arc[i][0], arc[i][1] + 0.15, z0), V(arc[i][0], arc[i][1] + 0.15, z1), V(arc[i + 1][0], arc[i + 1][1] + 0.15, z1), V(arc[i + 1][0], arc[i + 1][1] + 0.15, z0)); k.Face("GlassBelow", In(arc[i + 1], z0), In(arc[i + 1], z1), In(arc[i], z1), In(arc[i], z0));
            }
        for (int n = 0; n <= bays; n++) { double z = half - n * bay, thick = n == 0 || n == bays ? 1.1 : n % 2 == 0 ? 0.6 : 0.3; for (int i = 0; i < parts; i++) k.Bar(CityKit.Petrol, In(arc[i], z), In(arc[i + 1], z), thick); if (n % 2 == 0) { k.Bar(CityKit.Petrol, V(-w, eave, z), V(w, eave, z), 0.32); for (int i = 3; i < parts - 1; i += 2) k.Bar(CityKit.Petrol, V(arc[i][0], eave, z), In(arc[i], z), 0.18); } }
        for (int i = 1; i < parts; i += 2) k.Bar(CityKit.Petrol, In(arc[i], -half), In(arc[i], half), 0.26); double top = eave + rise; k.Box(CityKit.Copper, -2.4, top + 0.1, -half, 2.4, top + 1.3, half); for (double z = -half + 4; z < half; z += 12) Finial(k, 0, top + 1.2, z, 0.8);
        KitFrame home = k.F; foreach (double e in new double[] { -1, 1 }) // the arcades along both sides
        {
            k.F = Side(home, e * w, 0, 0, e * 90); List<Opening> holes = new List<Opening>(); int arches = (int)Math.Round(length / 12); double step = length / arches; for (int i = 0; i < arches; i++) { double c = -half + step * (i + 0.5); holes.Add(new Opening(c - step / 2 + 1.5, c + step / 2 - 1.5, 0, eave - 1.6, 3.6)); }
            foreach (double side in new double[] { 0, 180 }) { KitFrame f = k.F; if (side > 0) k.F = Side(f, 0, 0, -1.6, 180); k.Wall(stone, -half, 0, half, eave, 0, holes); k.F = f; } foreach (Opening o in holes) { k.Reveal(CityKit.Stone, o, 0, 1.6, false); double c = (o.U0 + o.U1) / 2; k.Ring(CityKit.Stone, c, o.Spring, (o.U1 - o.U0) / 2, (o.U1 - o.U0) / 2 + 0.7, 0, 0.3, 0, 180, 10, o.Rise / ((o.U1 - o.U0) / 2)); if (plants) k.FlowerBox(o.U0, o.U1, 1, 0.3, "#c98fd0"); }
            for (int i = 0; i <= arches; i++) { double c = Math.Max(-half + 0.8, Math.Min(half - 0.8, -half + step * i)); k.Box(stone, c - 0.8, 0, 0, c + 0.8, eave, 0.7, "bd"); k.Box(CityKit.Stone, c - 1, 0, 0, c + 1, 1.4, 1, "bd"); } k.Cornice(-half, half, eave - 0.2, 0, 1.3, false); k.F = home;
        }
        foreach (double e in new double[] { -1, 1 }) // the ends: a fan of glass over the open gate
        {
            k.F = Side(home, 0, 0, e * half, e > 0 ? 0 : 180); double low = eave + 1.4; double[][] fan = Arc(w - 0.4, eave, rise, parts); List<double[]> glass = new List<double[]>(); foreach (double[] p in fan) if (p[1] >= low) glass.Add(V(p[0], p[1], -0.3)); double gw = glass[0][0]; k.Face("GlassBelow", glass.ToArray()); double[][] back = glass.ToArray(); Array.Reverse(back); k.Face("GlassBelow", back);
            k.Bar(CityKit.Petrol, V(-gw, low, 0), V(gw, low, 0), 0.9); for (int i = 2; i < parts - 1; i++) k.Bar(CityKit.Petrol, V(0, low, 0), V(fan[i][0], fan[i][1], 0), 0.24); k.Ring(CityKit.Petrol, 0, low, rise * 0.45, rise * 0.45 + 0.4, -0.2, 0.2, 0, 180, 14, 1); if (rise > 16) k.Clock(0, low + rise * 0.42, 0.4, 3.8, 10.2, 0.6);
            foreach (double u in new double[] { -w, w }) { k.Box(stone, u - 2.2, 0, -2.6, u + 2.2, eave + 4, 0.8, "d"); k.Box(CityKit.Stone, u - 2.6, 0, -3, u + 2.6, 2.4, 1.2, "d"); k.Box(CityKit.Stone, u - 2.7, eave + 4, -3.1, u + 2.7, eave + 5.4, 1.3); Finial(k, u, eave + 5.4, -0.9, 1.3); } k.F = home;
        }
        for (double z = -half + 12; z < half - 8; z += 16) k.Lantern(0, eave + rise - 1, z, rise * 0.7, 1.6);
    }
    static void PalmsIn(CityKit k, double length) { foreach (double e in new double[] { -1, 1 }) for (double z = -length / 2 + 8; z < length / 2 - 6; z += 10) { double x = e * 11.4; k.Box(CityKit.Stone, x - 2.2, 0, z - 3.6, x + 2.2, 1.6, z + 3.6, "d"); for (int i = 0; i < 3; i++) k.Bush(x, 1.4, z - 2.4 + i * 2.4, k.Between(1.2, 1.7), i % 2 == 0 ? "#c98fd0" : "#e9c46a"); if ((int)Math.Abs(z) % 20 < 10) { double h = k.Between(8, 11); k.Tube(CityKit.Wood, V(x, 1.4, z), V(x + 0.5, h, z), 0.5, 0.34, 7, false); for (int i = 0; i < 8; i++) { double a = i * Math.PI / 4; double[] m = V(x + 0.5 + Math.Cos(a) * 2.2, h + 0.9, z + Math.Sin(a) * 2.2), t = V(x + 0.5 + Math.Cos(a) * 4.2, h - 0.9, z + Math.Sin(a) * 4.2), c = V(x + 0.5, h, z); double px = -Math.Sin(a) * 0.7, pz = Math.Cos(a) * 0.7; k.Face(CityKit.Leaf, c, V(m[0] - px, m[1], m[2] - pz), t, V(m[0] + px, m[1], m[2] + pz)); k.Face(CityKit.Leaf, V(m[0] + px, m[1], m[2] + pz), t, V(m[0] - px, m[1], m[2] - pz), c); } } } }

    // A round glasshouse, 44 across and 47 high: eight stone piers, arches between them, a ribbed dome with a lantern on top.
    static void GlassDome(CityKit k)
    {
        const double r = 21, eave = 14; const int sides = 24; KitFrame home = k.F;
        for (int i = 0; i < 8; i++)
        {
            double a = i * 45; k.F = Side(home, 0, 0, 0, a + 22.5); k.Box("Ashlar", -2, 0, r - 1.4, 2, eave, r + 1.4, "d"); k.Box(CityKit.Stone, -2.5, 0, r - 1.8, 2.5, 2, r + 1.9, "d"); k.Box(CityKit.Stone, -2.5, eave - 1, r - 1.7, 2.5, eave, r + 1.9); Finial(k, 0, eave + 2.4, r + 0.4, 1);
            k.F = Side(home, 0, 0, 0, a); for (int j = 0; j < 8; j++) { double g0 = Math.PI * j / 8, g1 = Math.PI * (j + 1) / 8, d = r * 0.93; k.Bar(CityKit.Petrol, V(Math.Cos(g0) * 6, 7.6 + Math.Sin(g0) * 5.4, d), V(Math.Cos(g1) * 6, 7.6 + Math.Sin(g1) * 5.4, d), 0.6); } foreach (double e in new double[] { -6, 6 }) k.Bar(CityKit.Petrol, V(e, 0, r * 0.93), V(e, 7.6, r * 0.93), 0.6);
        }
        k.F = home; k.Lathe(CityKit.Stone, V(0, eave, 0), V(0, 1, 0), 32, new double[] { r - 1.8, 0 }, new double[] { r + 2, 0 }, new double[] { r + 2, 1.2 }, new double[] { r + 0.6, 2.4 }, new double[] { r - 1.8, 2.4 }, new double[] { r - 1.8, 0 });
        Func<double, double, double[]> at = delegate(double t, double a) { return V(Math.Cos(t) * r * Math.Cos(a), eave + 2.4 + Math.Sin(t) * 22, Math.Cos(t) * r * Math.Sin(a)); };
        for (int j = 0; j < 7; j++) for (int i = 0; i < sides; i++) { double t0 = j * 1.36 / 7, t1 = (j + 1) * 1.36 / 7, a0 = i * 2 * Math.PI / sides, a1 = (i + 1) * 2 * Math.PI / sides; k.Face("Glass", at(t0, a1), at(t0, a0), at(t1, a0), at(t1, a1)); k.Face("GlassBelow", at(t0, a0), at(t0, a1), at(t1, a1), at(t1, a0)); if (i % 2 == 0) k.Bar(CityKit.Petrol, at(t0, a0), at(t1, a0), i % 6 == 0 ? 0.55 : 0.28); if (j == 2 || j == 4) k.Bar(CityKit.Petrol, at(t0, a0), at(t0, a1), 0.3); }
        k.Lathe(CityKit.Copper, V(0, eave + 23.4, 0), V(0, 1, 0), 16, new double[] { 5, 0 }, new double[] { 5, 1.2 }, new double[] { 3.2, 1.6 }, new double[] { 3.2, 5.4 }, new double[] { 3.9, 5.8 }, new double[] { 1.6, 8.4 }, new double[] { 0, 9.4 }); Finial(k, 0, eave + 32.4, 0, 1.2);
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 1.8, 0), 7, 7, 24, true); k.Tube("Lawn", V(0, 1.8, 0), V(0, 1.9, 0), 6.4, 6.4, 24, true); k.Tube(CityKit.Wood, V(0, 1.8, 0), V(0.6, 11, 0), 0.9, 0.5, 8, false); for (int i = 0; i < 7; i++) { double a = i * Math.PI * 2 / 7; k.Ball(CityKit.Leaf, Math.Cos(a) * 3.4, 12 + (i % 3), Math.Sin(a) * 3.4, 3.4, 2.4, 3.4, 8, 5); k.Bush(Math.Cos(a) * 5, 1.8, Math.Sin(a) * 5, 1.3, i % 2 == 0 ? "#7f8fd8" : "#c98fd0"); } k.Ball(CityKit.Leaf, 0.6, 15.4, 0, 3.6, 2.8, 3.6, 8, 5);
    }

    // The hangar of the airships: a round shed of dark iron, 64 wide and 60 deep, open to +z, with a skylight and a crane rail.
    static void Hangar(CityKit k)
    {
        const double w = 32, d = 30, foot = 6, rise = 30; const int parts = 16; double[][] arc = Arc(w, foot, rise, parts); KitFrame home = k.F;
        for (int n = 0; n < 6; n++) for (int i = 0; i < parts; i++) { double z0 = d - n * 10, z1 = z0 - 10; bool sky = i >= 6 && i <= 9; k.Face(sky ? "Glass" : "RoofTeal", V(arc[i][0], arc[i][1] + 0.3, z0), V(arc[i][0], arc[i][1] + 0.3, z1), V(arc[i + 1][0], arc[i + 1][1] + 0.3, z1), V(arc[i + 1][0], arc[i + 1][1] + 0.3, z0)); k.Face(sky ? "GlassBelow" : "WoodDark", In(arc[i + 1], z0), In(arc[i + 1], z1), In(arc[i], z1), In(arc[i], z0)); }
        for (int n = 0; n <= 6; n++) { double z = d - n * 10; for (int i = 0; i < parts; i++) k.Bar(CityKit.Petrol, In(arc[i], z), In(arc[i + 1], z), n == 0 ? 1.8 : 0.8); } foreach (double e in new double[] { -1, 1 }) { k.Box("Ashlar", Math.Min(e * w, e * (w - 2.4)), 0, -d, Math.Max(e * w, e * (w - 2.4)), foot + 0.6, d, "d"); k.Box(CityKit.Stone, e * w - 2.8, 0, d - 3, e * w + 2.8, foot + 5, d + 2.4, "d"); k.Box(CityKit.Stone, e * w - 3.3, foot + 5, d - 3.5, e * w + 3.3, foot + 6.4, d + 2.9); k.Ball("LampLit", e * w, foot + 8, d, 1.4, 1.4, 1.4, 10, 7); for (int n = 0; n < 6; n++) k.Bar(CityKit.Iron, V(e * 22, 27, d - n * 10), V(e * 22, 27, d - n * 10 - 10), 0.8); }
        List<double[]> back = new List<double[]>(); for (int i = parts; i >= 0; i--) back.Add(In(arc[i], -d)); back.Add(V(w, 0, -d)); back.Add(V(-w, 0, -d)); k.Face("BrickRed", back.ToArray()); double[][] rear = back.ToArray(); Array.Reverse(rear); k.Face("WoodDark", In(rear[0], -d + 0.4), In(rear[1], -d + 0.4), In(rear[2], -d + 0.4), In(rear[3], -d + 0.4)); for (int i = 0; i < rear.Length; i++) rear[i] = In(rear[i], -d + 0.4); k.Face("BrickRed", rear);
        k.F = Side(home, 0, 0, -d + 0.45, 0); foreach (double u in new double[] { -20, -10, 0, 10, 20 }) LancetWindow(k, u, 12, 4.4, 11 + (u == 0 ? 6 : Math.Abs(u) < 11 ? 4 : 0), "WindowLit_A"); k.F = home; foreach (double u in new double[] { -14, 14 }) for (double z = -20; z < 26; z += 15) k.Lantern(u, 30, z, 7, 1.8);
        k.F = Side(home, 0, foot + rise + 1, d + 0.4, 0); k.Box(CityKit.Petrol, -11, -5.4, 0, 11, -0.8, 1, "b"); k.Box(CityKit.Brass, -11.3, -5.7, 0, 11.3, -5.3, 1.2, "b"); k.Box(CityKit.Brass, -11.3, -0.8, 0, 11.3, -0.4, 1.2, "b"); Finial(k, 0, 0.4, 0, 1.6); k.F = home;
    }

    static void Shaft(CityKit k, string m, double x, double y, double z, double tall, double r) { k.Lathe(m, V(x, y, z), V(0, 1, 0), 14, new double[] { r * 1.45, 0 }, new double[] { r * 1.45, 0.7 }, new double[] { r * 1.15, 1.2 }, new double[] { r, 1.5 }, new double[] { r * 0.86, tall - 1.8 }, new double[] { r * 1.25, tall - 1.1 }, new double[] { r * 1.5, tall - 0.9 }, new double[] { r * 1.5, tall }); }
    static void DomeOf(CityKit k, string m, double y, double r, double tall, int ribs) { double[][] p = new double[10][]; for (int i = 0; i < 10; i++) { double t = i * Math.PI / 18; p[i] = new double[] { Math.Cos(t) * r, Math.Sin(t) * tall }; } k.Lathe(m, V(0, y, 0), V(0, 1, 0), 28, p); for (int i = 0; i < ribs; i++) { double a = i * 2 * Math.PI / ribs; for (int j = 0; j < 9; j++) k.Bar(CityKit.Brass, V(Math.Cos(a) * p[j][0] * 1.01, y + p[j][1], Math.Sin(a) * p[j][0] * 1.01), V(Math.Cos(a) * p[j + 1][0] * 1.01, y + p[j + 1][1], Math.Sin(a) * p[j + 1][0] * 1.01), 0.4); } }

    // The palace of the capital, front at +z: 108 wide, 44 deep, 116 to the tip. A portico of eight columns one can stand in,
    // two wings with arcades, a drum with windows and a golden dome.
    static void WhitePalace(CityKit k)
    {
        const string white = "WhiteStone"; KitFrame home = k.F;
        foreach (double e in new double[] { -1, 1 }) // the wings
        {
            double x0 = e < 0 ? -54 : 22, x1 = e < 0 ? -22 : 54, mid = (x0 + x1) / 2; k.Box("PlasterCream", x0, 0, -22, x1, 34, 12, "dt"); foreach (double turn in new double[] { 0, 90, 180 })
            {
                double half = turn == 90 ? 17 : 16; k.F = turn == 0 ? Side(home, mid, 0, 12, 0) : turn == 180 ? Side(home, mid, 0, -22, 180) : Side(home, e * 54, 0, -5, e * 90); int n = 5; for (int i = 0; i < n; i++) { double c = -half + half * 2 * (i + 0.5) / n; k.Ring(white, c, 9, 2.4, 3.1, 0, 0.5, 0, 180, 10, 1); LancetWindow(k, c, 1.6, 3.6, 10, i % 2 == 0 ? "WindowLit_A" : "GlassDark"); LancetWindow(k, c, 18, 3.2, 10, i % 2 == 0 ? "GlassDark" : "WindowLit_B"); }
                for (int i = 0; i <= n; i++) k.Box(white, -half + half * 2 * i / n - 0.8, 0, 0, -half + half * 2 * i / n + 0.8, 34, 0.9, "bd"); k.Cornice(-half - 0.6, half + 0.6, 15, 0, 1, false); k.Cornice(-half - 0.8, half + 0.8, 34, 0, 1.8, true); k.Railing(-half, half, 35.8, -0.6, 3, 2.4);
            }
            k.F = home; k.Box(CityKit.Copper, x0 + 3, 34, -19, x1 - 3, 37.4, 9, "d"); k.F = Side(home, mid, 37.4, -5, 0); DomeOf(k, CityKit.Copper, 2, 7, 7, 8); k.Lathe(white, V(0, 0, 0), V(0, 1, 0), 20, new double[] { 7.8, 0 }, new double[] { 7.8, 2.2 }, new double[] { 6.6, 2.2 }); Finial(k, 0, 9, 0, 1.4); k.F = home;
        }
        k.Box("PlasterCream", -22, 0, -22, 22, 42, 8, "dt"); k.Box(white, -23, 42, -23, 23, 44, 9); foreach (double u in new double[] { -16, -8, 8, 16 }) { k.F = Side(home, u, 0, 8, 0); LancetWindow(k, 0, 4, 4, 13, "WindowLit_B"); LancetWindow(k, 0, 22, 4, 12, "WindowLit_A"); k.F = home; } k.F = Side(home, 0, 0, 8, 0); k.Box(CityKit.Petrol, -3.4, 0, 0, 3.4, 15, 0.4, "b"); k.Box(CityKit.Brass, -0.2, 0, 0.3, 0.2, 15, 0.6, "b"); k.Ring(white, 0, 15, 3.4, 4.6, 0, 0.7, 0, 180, 12, 1); k.F = home;
        for (int i = 0; i < 8; i++) Shaft(k, white, -19.6 + i * 5.6, 0.4, 22, 29.6, 1.5); foreach (double e in new double[] { -19.6, 19.6 }) Shaft(k, white, e, 0.4, 14, 29.6, 1.5); k.Box(white, -23, 30, 7, 23, 35, 24.4); k.Box("MarblePaving", -23, 0, 8, 23, 0.4, 24.6, "d"); k.F = Side(home, 0, 0, 24.4, 0); k.Cornice(-23.6, 23.6, 35, 0, 1.4, true); k.Face(white, V(-23, 36.4, 0.3), V(23, 36.4, 0.3), V(0, 46, 0.3)); k.Banner(-19.6, 27, -1.8, 2.2, 14); k.Banner(19.6, 27, -1.8, 2.2, 14); k.Ring(CityKit.Brass, 0, 40, 2.2, 2.8, 0.3, 0.8, 0, 360, 18, 1); k.Ball("GlowTeal", 0, 40, 0.6, 1.5, 1.5, 0.6, 12, 8); k.F = home;
        foreach (double s in new double[] { -1, 1 }) { double[] a = V(s * 24.4, 36, 25.4), b = V(0, 46.6, 25.4), c = V(0, 46.6, 7), d = V(s * 24.4, 36, 7); if (s < 0) k.Face("RoofBlue", a, b, c, d); else k.Face("RoofBlue", d, c, b, a); }
        k.F = Side(home, 0, 0, -7, 0); k.Lathe(white, V(0, 44, 0), V(0, 1, 0), 28, new double[] { 18, 0 }, new double[] { 18, 3 }, new double[] { 15.4, 3 }, new double[] { 15.4, 19 }, new double[] { 17.4, 20 }, new double[] { 17.4, 22 }, new double[] { 15.6, 22 }); for (int i = 0; i < 14; i++) { double a = i * 360.0 / 14; KitFrame f = k.F; k.F = Side(f, 0, 47, 0, a); k.F = Side(k.F, 0, 0, 15.5, 0); LancetWindow(k, 0, 3, 2.6, 11, i % 3 == 0 ? "GlassDark" : "WindowLit_A"); k.F = f; Shaft(k, white, Math.Cos((i + 0.5) * Math.PI / 7) * 16.6, 47, Math.Sin((i + 0.5) * Math.PI / 7) * 16.6, 16.6, 0.8); }
        DomeOf(k, CityKit.Brass, 66, 15.6, 21, 14); k.Lathe(white, V(0, 86.4, 0), V(0, 1, 0), 14, new double[] { 5, 0 }, new double[] { 4, 1.2 }, new double[] { 3.4, 1.4 }, new double[] { 3.4, 9 }, new double[] { 4.4, 9.8 }, new double[] { 4.4, 10.6 }); k.Lathe(CityKit.Brass, V(0, 97, 0), V(0, 1, 0), 14, new double[] { 3.8, 0 }, new double[] { 3.2, 2.4 }, new double[] { 0.6, 6 }); Finial(k, 0, 102, 0, 2.6); k.F = home;
    }

    // The observatory: a round house with a door to +z, a turning dome of copper with its slit open, and the great telescope.
    static void Observatory(CityKit k)
    {
        const double r = 19; const string white = "WhiteStone"; KitFrame home = k.F; k.Lathe("PlasterCream", V(0, 0, 0), V(0, 1, 0), 32, new double[] { r, 2.6 }, new double[] { r, 26 }); k.Lathe(white, V(0, 0, 0), V(0, 1, 0), 32, new double[] { r + 1.4, 0 }, new double[] { r + 1.4, 2 }, new double[] { r, 2.8 }); k.Lathe(white, V(0, 25, 0), V(0, 1, 0), 32, new double[] { r, 0 }, new double[] { r + 1.8, 1.2 }, new double[] { r + 1.8, 2.6 }, new double[] { r - 1, 2.6 });
        for (int i = 0; i < 12; i++) { k.F = Side(home, 0, 0, 0, i * 30); k.F = Side(k.F, 0, 0, r + 0.1, 0); if (i > 0) LancetWindow(k, 0, 8, 3.4, 12, i % 3 == 0 ? "GlassDark" : "WindowLit_A"); else { k.Box(CityKit.Petrol, -4, 0, 0, 4, 12, 0.6, "b"); k.Ring(white, 0, 12, 4, 5.4, 0, 1.2, 0, 180, 14, 1); k.Box(white, -5.4, 0, 0, -4, 12, 1.4, "b"); k.Box(white, 4, 0, 0, 5.4, 12, 1.4, "b"); k.Box(CityKit.Brass, -0.2, 0, 0.5, 0.2, 12, 0.8, "b"); } k.F = Side(home, 0, 0, 0, i * 30 + 15); k.Box(white, -1, 2, r - 0.6, 1, 25, r + 1.1, "b"); } k.F = home;
        const int sides = 28; Func<double, double, double[]> at = delegate(double t, double a) { return V(Math.Cos(t) * (r - 0.6) * Math.Sin(a), 29 + Math.Sin(t) * 19, Math.Cos(t) * (r - 0.6) * Math.Cos(a)); }; k.Lathe(CityKit.Brass, V(0, 27.6, 0), V(0, 1, 0), 32, new double[] { r, 0 }, new double[] { r, 1.6 }, new double[] { r - 1.4, 1.6 });
        for (int i = 0; i < sides; i++) for (int j = 0; j < 9; j++) { double a0 = i * 2 * Math.PI / sides, a1 = (i + 1) * 2 * Math.PI / sides, t0 = j * Math.PI / 18, t1 = (j + 1) * Math.PI / 18; bool slit = (i == 0 || i == sides - 1) && j >= 1; if (!slit) { k.Face(CityKit.Copper, at(t0, a0), at(t0, a1), at(t1, a1), at(t1, a0)); k.Face("WoodDark", at(t1, a0), at(t1, a1), at(t0, a1), at(t0, a0)); } if (i % 4 == 1 || i == 1 || i == sides - 1) k.Bar(CityKit.Brass, at(t0, a0), at(t1, a0), 0.5); }
        double[] tail = V(0, 27, -7), nose = V(0, 52, 25); k.Tube(CityKit.Brass, tail, nose, 2.6, 3, 16, true); double[] n0 = V(0, 50, 22.4), n1 = V(0, 54, 27.6); k.Tube(CityKit.Petrol, n0, n1, 3.5, 3.9, 16, true); k.Tube("GlassDark", n1, V(0, 54.1, 27.7), 3.3, 3.3, 16, true); foreach (double t in new double[] { 0.3, 0.6 }) { double[] p = V(0, 27 + 25 * t, -7 + 32 * t), q = V(0, 27 + 25 * (t + 0.05), -7 + 32 * (t + 0.05)); k.Tube(CityKit.Petrol, p, q, 3.1, 3.1, 16, true); }
    }

    // A round temple of ten columns under a copper dome: shade on a square, 26 across.
    static void Rotunda(CityKit k)
    {
        k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 28, new double[] { 13, 0 }, new double[] { 13, 0.4 }, new double[] { 0, 0.4 }); for (int i = 0; i < 10; i++) { double a = i * Math.PI / 5 + 0.314; Shaft(k, "WhiteStone", Math.Cos(a) * 10.6, 0.4, Math.Sin(a) * 10.6, 13.6, 0.9); }
        k.Lathe("WhiteStone", V(0, 14, 0), V(0, 1, 0), 28, new double[] { 9.2, 0 }, new double[] { 12.4, 0 }, new double[] { 12.4, 2 }, new double[] { 13, 2.4 }, new double[] { 13, 3 }, new double[] { 11, 3 }); k.Lathe("PlasterCream", V(0, 14, 0), V(0, -1, 0), 28, new double[] { 9.4, -0.1 }, new double[] { 0, -0.1 }); DomeOf(k, CityKit.Copper, 17, 11.2, 8, 10); Finial(k, 0, 24.6, 0, 1.6); k.Lantern(0, 14, 0, 3, 1.6);
    }

    // The gate of the capital: three arches, 64 wide, 54 high, 14 deep.
    static void TriumphArch(CityKit k)
    {
        const string white = "WhiteStone"; KitFrame home = k.F; List<Opening> holes = new List<Opening>(); holes.Add(new Opening(-9, 9, 0, 34, 9)); holes.Add(new Opening(-25, -16, 0, 20, 4.5)); holes.Add(new Opening(16, 25, 0, 20, 4.5));
        foreach (double turn in new double[] { 0, 180 })
        {
            k.F = Side(home, 0, 0, turn == 0 ? 7 : -7, turn); k.Wall(white, -32, 0, 32, 44, 0, holes); foreach (Opening o in holes) { if (turn == 0) k.Reveal("PlasterCream", o, 0, 14, false); double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; k.Ring(CityKit.Stone, c, o.Spring, r, r + 1.6, 0, 0.7, 0, 180, 18, 1); k.Box(CityKit.Brass, c - 0.9, o.V1 - 0.4, 0, c + 0.9, o.V1 + 2.6, 1.1, "b"); }
            foreach (double u in new double[] { -28.6, -12.4, 12.4, 28.6 }) { k.Box(white, u - 2.6, 0, 0, u + 2.6, 4, 3.2, "bd"); Shaft(k, white, u, 4, 1.7, 30, 1.5); k.Box(white, u - 2.4, 34, 0, u + 2.4, 38, 3.2, "b"); } k.Cornice(-32.6, 32.6, 38, 0, 1.6, true); k.Cornice(-33, 33, 44, 0, 2, true); k.Box(white, -24, 46, -4, 24, 54, -0.6, "db"); k.Cornice(-24.5, 24.5, 53.4, -0.6, 1.2, false); k.Box(CityKit.Brass, -17, 47.6, -0.6, 17, 52, -0.3, "b"); foreach (double u in new double[] { -20.5, 20.5 }) { k.Banner(u, 33, 0.3, 4, 11); }
        }
        k.F = home; foreach (double e in new double[] { -1, 1 }) { k.Box(white, Math.Min(e * 32, e * 31), 0, -7, Math.Max(e * 32, e * 31), 44, 7, "dt"); Finial(k, e * 28, 46, 0, 2.2); } k.Box(white, -32, 44, -7, 32, 46, 7); k.Box(white, -24, 46, -6.4, 24, 54.6, 6.4, "d"); k.Tube(CityKit.Brass, V(0, 54.6, 0), V(0, 58, 0), 2, 1.2, 12, false); k.Ring(CityKit.Brass, 0, 63, 4.4, 5.2, -0.5, 0.5, 0, 360, 26, 1); k.Ball("GlowTeal", 0, 63, 0, 2.6, 2.6, 2.6, 14, 9);
    }

    // A slender tower, 104 high, 12 across, with an arch through its foot.
    static void BellTower(CityKit k, string body, string trim, string roof)
    {
        foreach (double x in new double[] { -1, 1 }) foreach (double z in new double[] { -1, 1 }) k.Box(trim == "WhiteStone" ? trim : "Ashlar", Math.Min(x * 6.5, x * 3), 0, Math.Min(z * 6.5, z * 3), Math.Max(x * 6.5, x * 3), 13, Math.Max(z * 6.5, z * 3), "td");
        Four(k, 6.5, 0, delegate(int i)
        {
            List<Opening> door = new List<Opening>(); door.Add(new Opening(-3, 3, 0, 10.4, 3)); k.Wall(trim == "WhiteStone" ? trim : "Ashlar", -6.5, 0, 6.5, 13, 0, door); k.Reveal(trim, door[0], 0, 3.5, false); k.Cornice(-7, 7, 13, 0, 1.3, false); k.F = Side(k.F, 0, 0, -0.7, 0); k.Face(body, V(-5.8, 14, 0), V(5.8, 14, 0), V(5.8, 62, 0), V(-5.8, 62, 0)); k.Quoins(-5.8, 14, 62, 0, 1); k.Quoins(5.8, 14, 62, 0, -1); foreach (double v in new double[] { 20, 36, 50 }) LancetWindow(k, 0, v, 2.8, 8.6, v < 30 ? "WindowLit_A" : "GlassDark"); foreach (double v in new double[] { 32, 47 }) k.Box(trim, -6.1, v, 0, 6.1, v + 0.8, 0.4, "b");
            k.F = Side(k.F, 0, 0, 0.9, 0); k.Cornice(-7, 7, 62, -0.6, 1.8, true); foreach (double u in new double[] { -5.4, 5.4 }) k.Box(trim, u - 1, 64, -2, u + 1, 76, 0, "td"); k.Ring(trim, 0, 71.6, 4.4, 6, -1.8, -0.2, 0, 180, 12, 1); k.Box(trim, -6.6, 76, -2.2, 6.6, 79, 0.2, "d"); k.Cornice(-7.2, 7.2, 78.6, 0, 1.3, false); k.Railing(-4.2, 4.2, 64, -0.4, 2.8, 1); k.Clock(0, 57, -0.1, 3, 10.2, 0.5);
        });
        k.Tube(CityKit.Brass, V(0, 66, 0), V(0, 70, 0), 2.2, 1, 12, true); Pyramid(k, roof, 79.8, 7, 4, 6); Pyramid(k, roof, 85.8, 4, 0.4, 17); Four(k, 0, 0, delegate(int i) { k.Bar(CityKit.Copper, V(7, 79.8, 7), V(4, 85.8, 4), 0.4); k.Bar(CityKit.Copper, V(4, 85.8, 4), V(0.4, 102.8, 0.4), 0.3); Finial(k, 6.6, 79.8, 6.6, 0.9); }); Finial(k, 0, 102.4, 0, 1.7);
    }

    // The light of the harbour: a white round tower with teal bands and a lit lantern, 84 high.
    static void Lighthouse(CityKit k)
    {
        k.Lathe("Ashlar", V(0, 0, 0), V(0, 1, 0), 24, new double[] { 11, 0 }, new double[] { 10, 9 }, new double[] { 11, 9.6 }, new double[] { 11, 11 }, new double[] { 8, 11 }); double[][] bands = { new double[] { 11, 24 }, new double[] { 24, 34 }, new double[] { 34, 48 }, new double[] { 48, 58 }, new double[] { 58, 66 } }; Func<double, double> r = delegate(double y) { return 8 - (y - 11) * 0.055; };
        for (int i = 0; i < 5; i++) k.Lathe(i % 2 == 0 ? "PlasterCream" : CityKit.Petrol, V(0, 0, 0), V(0, 1, 0), 24, new double[] { r(bands[i][0]), bands[i][0] }, new double[] { r(bands[i][1]), bands[i][1] }); KitFrame home = k.F; for (int i = 0; i < 6; i++) { double y = 16 + i * 8; k.F = Side(home, 0, y, 0, i * 75); k.F = Side(k.F, 0, 0, r(y + 2), 0); LancetWindow(k, 0, 0, 1.8, 5, "WindowLit_A"); } k.F = Side(home, 0, 0, 10.6, 0); k.Box(CityKit.Petrol, -2.2, 0, -0.6, 2.2, 7.4, 0.5, "b"); k.Ring(CityKit.Stone, 0, 7.4, 2.2, 3.2, -0.4, 0.8, 0, 180, 10, 1); k.F = home;
        k.Lathe(CityKit.Stone, V(0, 66, 0), V(0, 1, 0), 24, new double[] { 5, -1.6 }, new double[] { 8, 0 }, new double[] { 8, 1 }, new double[] { 3.8, 1 }); for (int i = 0; i < 16; i++) { double a = i * Math.PI / 8, b = a + Math.PI / 8; k.Bar(CityKit.Petrol, V(Math.Cos(a) * 7.6, 67, Math.Sin(a) * 7.6), V(Math.Cos(a) * 7.6, 70, Math.Sin(a) * 7.6), 0.2); k.Bar(CityKit.Brass, V(Math.Cos(a) * 7.6, 70, Math.Sin(a) * 7.6), V(Math.Cos(b) * 7.6, 70, Math.Sin(b) * 7.6), 0.3); }
        k.Lathe("LampLit", V(0, 67, 0), V(0, 1, 0), 16, new double[] { 2, 0.6 }, new double[] { 2.6, 3.6 }, new double[] { 2, 6.6 }); for (int i = 0; i < 8; i++) { double a = i * Math.PI / 4; k.Bar(CityKit.Petrol, V(Math.Cos(a) * 4.2, 67, Math.Sin(a) * 4.2), V(Math.Cos(a) * 4.2, 75, Math.Sin(a) * 4.2), 0.34); } k.Lathe("GlassBelow", V(0, 67, 0), V(0, 1, 0), 16, new double[] { 4.1, 0 }, new double[] { 4.1, 8 }); k.Lathe(CityKit.Copper, V(0, 75, 0), V(0, 1, 0), 20, new double[] { 0, 0 }, new double[] { 5.4, 0 }, new double[] { 5, 1 }, new double[] { 2.6, 4 }, new double[] { 0.4, 6 }); Finial(k, 0, 80.6, 0, 1.2);
    }

    // A crane of the quays: a gate of four legs over a road, a house that turns, a long arm with a box on the hook. The arm
    // reaches to +z.
    static void HarborCrane(CityKit k)
    {
        foreach (double x in new double[] { -9, 9 }) foreach (double z in new double[] { -7, 7 }) { k.Box("Ashlar", x - 1.8, 0, z - 1.8, x + 1.8, 2.4, z + 1.8, "d"); k.Bar(CityKit.Petrol, V(x, 2.4, z), V(x * 0.62, 30, z * 0.62), 1.3); } foreach (double y in new double[] { 14, 30 }) { double t = 1 - 0.38 * y / 30, a = 9 * t, b = 7 * t; k.Bar(CityKit.Petrol, V(-a, y, -b), V(a, y, -b), 0.9); k.Bar(CityKit.Petrol, V(-a, y, b), V(a, y, b), 0.9); k.Bar(CityKit.Petrol, V(-a, y, -b), V(-a, y, b), 0.9); k.Bar(CityKit.Petrol, V(a, y, -b), V(a, y, b), 0.9); }
        foreach (double z in new double[] { -1, 1 }) { k.Bar(CityKit.Petrol, V(-7.4, 14, z * 5.8), V(5.6, 30, z * 4.4), 0.5); k.Bar(CityKit.Petrol, V(7.4, 14, z * 5.8), V(-5.6, 30, z * 4.4), 0.5); } k.Tube(CityKit.Brass, V(0, 30.4, 0), V(0, 32, 0), 6.4, 6.4, 20, true); k.Box(CityKit.Copper, -5, 32, -8, 5, 41, 4); k.Box(CityKit.Petrol, -5.4, 41, -8.4, 5.4, 42, 4.4); k.F = Side(k.F, 0, 0, 0, 0); foreach (double x in new double[] { -5.1, 5.1 }) k.Box("WindowLit_A", Math.Min(x, x * 1.02), 35, -3, Math.Max(x, x * 1.02), 39, 2); k.Box(CityKit.Iron, -4, 33, -15, 4, 38, -8);
        double[][] foot = { V(-2.4, 40, 4), V(2.4, 40, 4), V(2.4, 36, 4), V(-2.4, 36, 4) }, head = { V(-0.8, 65, 48), V(0.8, 65, 48), V(0.8, 63.6, 48), V(-0.8, 63.6, 48) }; for (int i = 0; i < 4; i++) k.Bar(CityKit.Petrol, foot[i], head[i], 0.7); const int n = 10; Func<int, int, double[]> on = delegate(int i, int j) { double t = j / (double)n; return V(foot[i][0] + (head[i][0] - foot[i][0]) * t, foot[i][1] + (head[i][1] - foot[i][1]) * t, foot[i][2] + (head[i][2] - foot[i][2]) * t); };
        for (int j = 0; j < n; j++) for (int i = 0; i < 4; i++) k.Bar(CityKit.Petrol, on(i, j), on((i + 1) % 4, j + 1), 0.3); k.Bar(CityKit.Iron, V(0, 42, -6), V(0, 54, -4), 0.8); k.Bar(CityKit.Iron, V(0, 54, -4), V(0, 65, 48), 0.24); k.Tube(CityKit.Brass, V(-0.6, 64, 48.6), V(0.6, 64, 48.6), 1.4, 1.4, 14, true); k.Bar(CityKit.Iron, V(0, 63, 49.4), V(0, 34, 49.4), 0.2); foreach (double x in new double[] { -3, 3 }) foreach (double z in new double[] { 46.4, 52.4 }) k.Bar(CityKit.Iron, V(0, 34, 49.4), V(x, 28, z), 0.14); k.Box("WoodLight", -3.4, 22, 46, 3.4, 28, 52.8); foreach (double y in new double[] { 22.4, 27 }) k.Box(CityKit.Iron, -3.6, y, 45.8, 3.6, y + 0.6, 53);
    }

    // An airship, 92 long, along x: canvas with ribs, fins, a gondola with lit windows and a blue banner. Its keel is at y 0.
    static void SkyShip(CityKit k)
    {
        const double mid = 25, r = 13.5, half = 46; double[][] p = new double[15][]; for (int i = 0; i < 15; i++) { double t = -1 + i / 7.0, w = Math.Pow(Math.Max(0, 1 - Math.Pow(Math.Abs(t), 2.4)), 0.62); p[i] = new double[] { r * w, t * half }; } k.Colour("#e6d6b4"); k.Lathe(CityKit.Paint, V(0, mid, 0), V(1, 0, 0), 22, p);
        for (int i = 2; i < 13; i++) { double x = p[i][1], q = p[i][0] + 0.06; int n = 22; for (int j = 0; j < n; j++) { double a = j * 2 * Math.PI / n, b = (j + 1) * 2 * Math.PI / n; k.Bar(i % 4 == 0 ? CityKit.Petrol : CityKit.Brass, V(x, mid + Math.Sin(a) * q, Math.Cos(a) * q), V(x, mid + Math.Sin(b) * q, Math.Cos(b) * q), i % 4 == 0 ? 0.7 : 0.2); } }
        foreach (double g in new double[] { 0, 90, 180, 270 }) { double c = Math.Cos(g * Math.PI / 180), s = Math.Sin(g * Math.PI / 180); double[] a = V(-27, mid + s * 11, c * 11), b = V(-45, mid + s * 3, c * 3), d = V(-49, mid + s * 17, c * 17), e = V(-36, mid + s * 19, c * 19); k.Face(CityKit.Petrol, a, b, d, e); k.Face(CityKit.Petrol, e, d, b, a); k.Bar(CityKit.Brass, d, e, 0.5); k.Bar(CityKit.Brass, b, d, 0.5); }
        k.Box(CityKit.Wood, -15, 1.6, -3.4, 15, 8.4, 3.4); k.Box(CityKit.Petrol, -16, 0.6, -2.6, 16, 1.6, 2.6); k.Box(CityKit.Copper, -15.6, 8.4, -4, 15.6, 9.2, 4); foreach (double turn in new double[] { 0, 180 }) { KitFrame f = k.F; k.F = Side(f, 0, 0, turn == 0 ? 3.45 : -3.45, turn); for (int i = 0; i < 9; i++) { double u = -13 + i * 3.25; k.Picture("WindowLit_" + "ABC"[i % 3], V(u - 1, 4.2, 0), V(u + 1, 4.2, 0), V(u + 1, 7.4, 0), V(u - 1, 7.4, 0)); } k.Box(CityKit.Brass, -15, 3.6, 0, 15, 3.9, 0.2, "b"); k.F = Side(f, 0, mid, turn == 0 ? 13.4 : -13.4, turn); k.Banner(0, 3.6, 0.3, 7, 11); k.F = f; }
        foreach (double x in new double[] { -11, 11 }) foreach (double z in new double[] { -2.6, 2.6 }) k.Bar(CityKit.Iron, V(x, 9, z), V(x * 1.3, mid - 11, z * 1.8), 0.24); foreach (double z in new double[] { -1, 1 }) { k.Bar(CityKit.Petrol, V(-8, 5, z * 3), V(-8, 6, z * 9), 0.6); k.Tube(CityKit.Copper, V(-11.6, 6, z * 9.6), V(-5, 6, z * 9.6), 1.2, 1.7, 12, true); for (int i = 0; i < 4; i++) { double a = i * Math.PI / 2 + 0.4; k.Bar(CityKit.Wood, V(-12.2, 6, z * 9.6), V(-12.2, 6 + Math.Sin(a) * 4, z * 9.6 + Math.Cos(a) * 4), 0.5); } }
    }

    // What holds the island up: a bronze ring of 120 studs around the root of the rock, held by chains, with cores that glow.
    static void StabiliserRing(CityKit k)
    {
        k.Lathe(CityKit.Copper, V(0, 0, 0), V(0, 1, 0), 48, new double[] { 60, -4 }, new double[] { 66, -3 }, new double[] { 68, 0 }, new double[] { 66, 3 }, new double[] { 60, 4 }, new double[] { 56, 2.4 }, new double[] { 56, -2.4 }, new double[] { 60, -4 }); k.Lathe(CityKit.Brass, V(0, 0, 0), V(0, 1, 0), 48, new double[] { 68.2, -0.8 }, new double[] { 68.8, 0 }, new double[] { 68.2, 0.8 }); k.Lathe(CityKit.Brass, V(0, 4, 0), V(0, 1, 0), 48, new double[] { 61, 0 }, new double[] { 61, 1 }, new double[] { 58, 1 }, new double[] { 58, 0 });
        for (int i = 0; i < 8; i++) { double a = i * Math.PI / 4, c = Math.Cos(a), s = Math.Sin(a); k.Ball("GlowTeal", c * 62, 0, s * 62, 5.2, 5.2, 5.2, 14, 9); KitFrame f = k.F; k.F = Side(f, c * 62, 0, s * 62, 90 - i * 45); k.Ring(CityKit.Brass, 0, 0, 5.4, 6.8, -1.2, 1.2, 0, 360, 18, 1); k.F = f; k.Bar(CityKit.Petrol, V(c * 57, 2, s * 57), V(c * 34, 46, s * 34), 1.6); k.Bar(CityKit.Brass, V(c * 58, -2, s * 58), V(c * 14, -16, s * 14), 1); }
        k.Lathe(CityKit.Brass, V(0, -16, 0), V(0, 1, 0), 20, new double[] { 0, -9 }, new double[] { 8, -5 }, new double[] { 15, 0 }, new double[] { 15, 2 }, new double[] { 9, 5 }, new double[] { 0, 5 }); k.Ball("GlowTeal", 0, -26, 0, 6, 8, 6, 16, 10);
    }

    static void Hydrangea(CityKit k) { k.Box(CityKit.Stone, -2.6, 0, -1.3, 2.6, 1.5, 1.3, "d"); k.Box(CityKit.Stone, -2.8, 1.3, -1.5, 2.8, 1.7, 1.5); string[] c = { "#6f8fe0", "#b58be0", "#8fb0f0" }; for (int i = 0; i < 3; i++) k.Bush(-1.6 + i * 1.6, 1.7, k.Between(-0.2, 0.2), k.Between(1, 1.4), c[i]); }
}

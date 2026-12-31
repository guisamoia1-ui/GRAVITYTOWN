// Orbit: the monuments and small things that give Gravity Town its sign, a body in tilted orbits (GT-DPLAY08: fountain of the
// great plaza, banners, lamps; GT-DPLAY04: ring gate on the lookout; GT-DPLAY10: suspended sphere), and what grows wild on the
// hills. One model each, set many times. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    static bool OrbitThing(CityKit k, string name)
    {
        if (name == "Armillary") { k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 16, new double[] { 3.6, 0 }, new double[] { 3.6, 0.6 }, new double[] { 3, 0.9 }, new double[] { 3, 1.6 }, new double[] { 1.4, 2.2 }, new double[] { 1.1, 4.2 }, new double[] { 1.9, 4.8 }, new double[] { 0, 4.8 }); k.Ball("RoofTeal", 0, 8.6, 0, 1.2, 1.2, 1.2, 14, 9); Orbit(k, CityKit.Brass, 0, 8.6, 0, 4, 0.4, 0.3, 40, 0.3, 0.2, null); Orbit(k, CityKit.Brass, 0, 8.6, 0, 3.4, 0.35, 0.28, 36, Math.PI / 2, 0.8, null); Orbit(k, CityKit.Brass, 0, 8.6, 0, 2.7, 0.3, 0.25, 32, -0.8, 1.6, "LampLit"); k.Bar(CityKit.Brass, V(-1.6, 4.6, 0), V(1.6, 12.6, 0), 0.2); return true; }
        if (name.StartsWith("Wild")) { WildThing(k, name.Substring(4)); return true; }
        switch (name)
        {
            case "OrbitLamp": OrbitLamp(k); return true; case "OrbitFountain": OrbitFountain(k); return true; case "OrbitPool": OrbitPool(k); return true;
            case "RuinRing": RuinRing(k); return true; case "DuelRing": DuelRing(k); return true;
            case "TreeRing": TreeRing(k); return true; case "OrbStand": OrbStand(k); return true; case "CrossingRing": CrossingRing(k); return true;
        }
        return false;
    }
    static double[] Ap(double g, double r, double y) { double a = g * Math.PI / 180; return V(Math.Sin(a) * r, y, Math.Cos(a) * r); } // around the frame's own axis, g from w towards u
    // A curved slab with its edges; the top may climb. Materials: top, under, edge.
    static void Bow(CityKit k, string top, string under, string edge, double g0, double g1, double r0, double r1, double y0, double y1, double thick, double step)
    {
        if (g1 < g0) { double t = g0; g0 = g1; g1 = t; t = y0; y0 = y1; y1 = t; } int n = Math.Max(1, (int)Math.Round((g1 - g0) / step)); for (int i = 0; i < n; i++)
        {
            double a = g0 + (g1 - g0) * i / n, b = g0 + (g1 - g0) * (i + 1) / n, ya = y0 + (y1 - y0) * i / n, yb = y0 + (y1 - y0) * (i + 1) / n; k.Face(top, Ap(a, r1, ya), Ap(b, r1, yb), Ap(b, r0, yb), Ap(a, r0, ya)); k.Face(under, Ap(a, r0, ya - thick), Ap(b, r0, yb - thick), Ap(b, r1, yb - thick), Ap(a, r1, ya - thick)); k.Face(edge, Ap(b, r0, yb - thick), Ap(a, r0, ya - thick), Ap(a, r0, ya), Ap(b, r0, yb)); k.Face(edge, Ap(a, r1, ya - thick), Ap(b, r1, yb - thick), Ap(b, r1, yb), Ap(a, r1, ya));
        }
        if (g1 - g0 > 359) return; k.Face(edge, Ap(g0, r0, y0 - thick), Ap(g0, r1, y0 - thick), Ap(g0, r1, y0), Ap(g0, r0, y0)); k.Face(edge, Ap(g1, r1, y1 - thick), Ap(g1, r0, y1 - thick), Ap(g1, r0, y1), Ap(g1, r1, y1));
    }
    // A band standing on a circle, seen from its inner (or outer) side.
    static void Hoop0(CityKit k, string m, double g0, double g1, double r, double y0, double y1, double climb, double step, bool inside) { int n = Math.Max(1, (int)Math.Round((g1 - g0) / step)); for (int i = 0; i < n; i++) { double a = g0 + (g1 - g0) * i / n, b = g0 + (g1 - g0) * (i + 1) / n, ya = climb * i / n, yb = climb * (i + 1) / n; if (inside) k.Face(m, Ap(b, r, y0 + yb), Ap(a, r, y0 + ya), Ap(a, r, y1 + ya), Ap(b, r, y1 + yb)); else k.Face(m, Ap(a, r, y0 + ya), Ap(b, r, y0 + yb), Ap(b, r, y1 + yb), Ap(a, r, y1 + ya)); } }
    static void Around(CityKit k, int n, double r, double y, double start, Action<int> draw) { KitFrame f = k.F; for (int i = 0; i < n; i++) { double g = start + i * 360.0 / n, a = g * Math.PI / 180; k.F = Side(f, Math.Sin(a) * r, y, Math.Cos(a) * r, g); draw(i); } k.F = f; }
    // A ring of a flat band (outside r, high h, thick t) whose plane is tilted: brass outside, a line of light inside.
    static void Orbit(CityKit k, string m, double x, double y, double z, double r, double high, double thick, int steps, double tilt, double turn, string light)
    {
        double ct = Math.Cos(tilt), st = Math.Sin(tilt), cu = Math.Cos(turn), su = Math.Sin(turn); double[] e0 = V(cu, 0, -su), e1 = V(ct * su, st, ct * cu), up = V(-st * su, ct, -st * cu); Func<double, double, double, double[]> at = delegate(double g, double q, double h) { double c = Math.Cos(g) * q, s = Math.Sin(g) * q; return V(x + e0[0] * c + e1[0] * s + up[0] * h, y + e0[1] * c + e1[1] * s + up[1] * h, z + e0[2] * c + e1[2] * s + up[2] * h); }; double h2 = high / 2, i0 = r - thick;
        for (int i = 0; i < steps; i++) { double a = i * 2 * Math.PI / steps, b = (i + 1) * 2 * Math.PI / steps; k.Face(m, at(b, r, -h2), at(a, r, -h2), at(a, r, h2), at(b, r, h2)); k.Face(light ?? m, at(a, i0, -h2), at(b, i0, -h2), at(b, i0, h2), at(a, i0, h2)); k.Face(m, at(a, i0, h2), at(b, i0, h2), at(b, r, h2), at(a, r, h2)); k.Face(m, at(b, i0, -h2), at(a, i0, -h2), at(a, r, -h2), at(b, r, -h2)); }
    }

    static void OrbitLamp(CityKit k)
    {
        k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 8, new double[] { 0.95, 0 }, new double[] { 0.95, 0.5 }, new double[] { 0.6, 0.9 }, new double[] { 0.5, 1.7 }, new double[] { 0.62, 1.9 }, new double[] { 0, 1.95 }); k.Tube(CityKit.Petrol, V(0, 1.9, 0), V(0, 7.3, 0), 0.24, 0.17, 7, false); foreach (double y in new double[] { 3.2, 6.7 }) k.Tube(CityKit.Brass, V(0, y, 0), V(0, y + 0.22, 0), 0.33, 0.33, 7, true);
        k.Tube(CityKit.Brass, V(0, 7.3, 0), V(0, 7.9, 0), 0.2, 0.6, 8, false); k.Ball("LampLit", 0, 8.75, 0, 0.95, 0.95, 0.95, 10, 7); Orbit(k, CityKit.Brass, 0, 8.75, 0, 1.65, 0.16, 0.12, 20, 0.45, 0.4, null); Orbit(k, CityKit.Brass, 0, 8.75, 0, 1.35, 0.12, 0.1, 18, -0.8, 1.7, null); k.Ball(CityKit.Petrol, 1.5, 9.2, 0.5, 0.2, 0.2, 0.2, 6, 4); k.Tube(CityKit.Brass, V(0, 9.65, 0), V(0, 10.3, 0), 0.12, 0.03, 6, false);
    }

    // The fountain in the middle of the great plaza, 30 across and 29 high: three basins and the first body with its three orbits.
    static void OrbitFountain(CityKit k)
    {
        k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 40, new double[] { 15.6, 0 }, new double[] { 15.6, 0.5 }, new double[] { 15, 0.7 }, new double[] { 14.8, 2 }, new double[] { 15.2, 2.3 }, new double[] { 15.2, 2.7 }, new double[] { 14, 2.7 }, new double[] { 14, 1.4 }); Pool(k, 0, 2.2, 0, 14, 40); Around(k, 20, 14.95, 0, 9, delegate(int i) { k.Box("IvoryStone", -0.55, 0.7, 0, 0.55, 2.1, 0.35, "bdt"); if (i % 2 == 0) k.Ball(CityKit.Brass, 0, 1.45, 0.4, 0.3, 0.3, 0.12, 8, 4); });
        k.Lathe("IvoryStone", V(0, 0, 0), V(0, 1, 0), 24, new double[] { 6.2, 1.4 }, new double[] { 5.6, 3 }, new double[] { 3.2, 5.4 }, new double[] { 3.4, 6 }, new double[] { 8, 8 }, new double[] { 8.7, 8.4 }, new double[] { 8.7, 9 }, new double[] { 8, 9 }, new double[] { 7.8, 8.3 }); Pool(k, 0, 8.7, 0, 8, 28); k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 18, new double[] { 2.6, 8.2 }, new double[] { 1.7, 10 }, new double[] { 1.5, 12.4 }, new double[] { 3.6, 14 }, new double[] { 4, 14.3 }, new double[] { 4, 14.7 }, new double[] { 3.5, 14.7 }, new double[] { 3.4, 14.2 }); Pool(k, 0, 14.5, 0, 3.5, 18);
        k.Lathe(CityKit.Brass, V(0, 0, 0), V(0, 1, 0), 12, new double[] { 1.2, 14.2 }, new double[] { 0.7, 15.4 }, new double[] { 1.6, 17.2 }, new double[] { 1.5, 17.5 }, new double[] { 0, 17.5 }); k.Ball("GlowTeal", 0, 20.4, 0, 2.7, 2.7, 2.7, 20, 14); k.Ball("Glass", 0, 20.4, 0, 3.3, 3.3, 3.3, 20, 12);
        Orbit(k, CityKit.Brass, 0, 20.4, 0, 8.6, 0.7, 0.5, 56, 0.32, 0.3, "LampLit"); Orbit(k, CityKit.Brass, 0, 20.4, 0, 6.9, 0.55, 0.42, 48, -0.62, 1.5, null); Orbit(k, "WhiteStone", 0, 20.4, 0, 5.3, 0.5, 0.4, 40, 1.05, 2.6, null); k.Ball(CityKit.Petrol, 7.9, 22.6, -2.4, 0.85, 0.85, 0.85, 12, 8); k.Ball("RoofTeal", -5.6, 17.6, 3.4, 0.62, 0.62, 0.62, 10, 7); k.Ball(CityKit.Copper, 1.6, 25.2, 0.9, 0.5, 0.5, 0.5, 9, 6);
        Around(k, 8, 8.5, 0, 0, delegate(int i) { Cascade(k, -1.5, 1.5, 8.95, 0, 6.6, 1.5); }); Around(k, 6, 3.85, 0, 15, delegate(int i) { Cascade(k, -0.7, 0.7, 14.65, 0, 5.8, 0.9); }); Around(k, 8, 11.4, 2.2, 22.5, delegate(int i) { k.Lathe(CityKit.Brass, V(0, 0, 0), V(0, 1, 0), 8, new double[] { 0.5, 0 }, new double[] { 0.25, 0.7 }, new double[] { 0.35, 0.9 }, new double[] { 0, 0.95 }); Spout(k, V(0, 0.9, 0), 0, -1, 3.4, 3.2, 0.35); });
    }

    // A round mirror of water with a sphere that floats in one ring, before the Institute.
    static void OrbitPool(CityKit k)
    {
        k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 36, new double[] { 11.4, 0 }, new double[] { 11.4, 0.9 }, new double[] { 11, 1.25 }, new double[] { 9.8, 1.25 }, new double[] { 9.8, 0.4 }); Pool(k, 0, 0.95, 0, 9.8, 36); k.Lathe("IvoryStone", V(0, 0, 0), V(0, 1, 0), 16, new double[] { 2.4, 0.3 }, new double[] { 2.2, 1.6 }, new double[] { 1.3, 2.2 }, new double[] { 1.1, 3.4 }, new double[] { 1.7, 3.9 }, new double[] { 0, 3.9 });
        k.Ball("GlowTeal", 0, 8.4, 0, 1.9, 1.9, 1.9, 18, 12); k.Ball("Glass", 0, 8.4, 0, 2.5, 2.5, 2.5, 18, 12); Orbit(k, CityKit.Brass, 0, 8.4, 0, 5.4, 0.5, 0.36, 48, 0.3, 0.7, "LampLit"); Orbit(k, "WhiteStone", 0, 8.4, 0, 4.1, 0.4, 0.3, 40, -0.75, 2.2, null); k.Ball(CityKit.Petrol, 5, 9.6, -1, 0.5, 0.5, 0.5, 10, 7); Around(k, 12, 10.4, 1.25, 0, delegate(int i) { if (i % 3 == 0) { k.Lathe(CityKit.Brass, V(0, 0, 0), V(0, 1, 0), 8, new double[] { 0.4, 0 }, new double[] { 0.2, 0.6 }, new double[] { 0, 0.7 }); Spout(k, V(0, 0.6, 0), 0, -1, 4.2, 2.6, 0.3); } });
    }

    static void TreeRing(CityKit k)
    {
        k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 24, new double[] { 5.4, 0 }, new double[] { 5.4, 0.3 }, new double[] { 5, 0.4 }, new double[] { 5, 1.25 }, new double[] { 5.5, 1.35 }, new double[] { 5.5, 1.7 }, new double[] { 3.9, 1.7 }, new double[] { 3.9, 2.5 }, new double[] { 3.4, 2.5 }, new double[] { 3.4, 2 }); double[][] soil = new double[16][]; for (int i = 0; i < 16; i++) { double g = -i * Math.PI / 8; soil[i] = V(Math.Cos(g) * 3.5, 2.15, Math.Sin(g) * 3.5); } k.Face("Foliage", soil); Around(k, 12, 4.7, 1.7, 0, delegate(int i) { k.Box("WoodLight", -1.05, 0, -0.6, 1.05, 0.16, 0.6, "d"); });
        TreeOf(k, "TreeRose", 0, 2, 0, 1.35); Little(k, delegate { for (int i = 0; i < 11; i++) { double g = i * 2 * Math.PI / 11; k.Bush(Math.Cos(g) * 2.5, 2.2, Math.Sin(g) * 2.5, 0.7, new string[] { "#f3ead6", "#a9b6e6", "#e9a0b4" }[i % 3]); } });
    }

    static void OrbStand(CityKit k)
    {
        k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 8, new double[] { 3.4, 0 }, new double[] { 3.4, 0.6 }, new double[] { 2.9, 0.8 }, new double[] { 2.9, 1.4 }, new double[] { 2, 1.7 }, new double[] { 1.7, 5 }, new double[] { 2.3, 5.5 }, new double[] { 2.3, 6 }, new double[] { 0, 6 }); Around(k, 4, 1.62, 0, 22.5, delegate(int i) { k.Box(CityKit.Brass, -0.5, 2.6, 0, 0.5, 4.2, 0.18, "b"); }); k.Lathe(CityKit.Brass, V(0, 0, 0), V(0, 1, 0), 10, new double[] { 0.9, 6 }, new double[] { 0.4, 7 }, new double[] { 0.8, 8 }, new double[] { 0, 8 }); k.Ball("RoofTeal", 0, 9.7, 0, 1.75, 1.75, 1.75, 16, 11);
        Orbit(k, CityKit.Brass, 0, 9.7, 0, 3.4, 0.32, 0.24, 36, 0.4, 0.2, "LampLit"); Orbit(k, CityKit.Brass, 0, 9.7, 0, 2.6, 0.24, 0.2, 30, -0.7, 1.8, null); k.Ball(CityKit.Copper, 3.1, 10.8, 0.7, 0.34, 0.34, 0.34, 8, 6);
    }

    // What is left of an older ring on the western cliff: three standing pieces of its band, a fallen one, stumps of columns, ivy.
    // The middle stays free: the first creature lives here.
    static void RuinRing(CityKit k)
    {
        KitFrame f = k.F; k.F = new KitFrame(f.O[0], f.O[1] + 0.04, f.O[2], V(-f.W[0], -f.W[1], -f.W[2]), f.U); k.Disc("StonePaving", 0, 0, 0, 13.6, 40); k.Ring(CityKit.Brass, 0, 0, 12.4, 12.8, 0, 0.05, 10, 128, 16, 1); k.Ring(CityKit.Brass, 0, 0, 12.4, 12.8, 0, 0.05, 160, 316, 20, 1); k.Ring("GlowTeal", 0, 0, 5.6, 5.9, 0, 0.05, 40, 210, 20, 1); k.Ring(CityKit.Brass, 0, 0, 8.6, 8.9, 0, 0.05, 200, 372, 20, 0.44); k.F = f;
        double[][] arcs = { new double[] { 24, 74, 13.5 }, new double[] { 142, 184, 9.5 }, new double[] { 262, 318, 16 } }; foreach (double[] a in arcs) { const int n = 7; for (int i = 0; i < n; i++) { double g0 = a[0] + (a[1] - a[0]) * i / n, g1 = a[0] + (a[1] - a[0]) * (i + 0.97) / n, s = Math.Sin(Math.PI * (i + 0.5) / n), h = a[2] * (0.35 + 0.65 * s) * k.Lot(0.86, 1.08); Bow(k, "WhiteStone", "IvoryStone", "IvoryStone", g0, g1, 15.2, 18.4, h, h, h + 1, 20); if (i % 2 == 0) Hoop0(k, CityKit.Brass, g0, g1, 15.14, h * 0.62, h * 0.62 + 0.5, 0, 20, true); if (i % 3 == 1) Hoop0(k, "GlowTeal", g0 + 1, g1 - 1, 15.12, h * 0.36, h * 0.36 + 0.35, 0, 20, true); } }
        k.F = Side(f, -15.4, 0, 8.6, 38); k.Box("IvoryStone", -4.4, -0.6, -1.6, 4, 2.4, 1.6); k.Box(CityKit.Brass, -4.42, 1.2, -1.64, 4.02, 1.6, 1.64); k.F = Side(f, 11, 0, -13.4, -24); k.Box("IvoryStone", -2.6, -0.4, -1.5, 2.8, 2, 1.5); foreach (double[] c in new double[][] { V(-6, 0, -16.4), V(17.2, 0, 4.4), V(4.8, 0, 16.8) }) { k.F = Side(f, c[0], 0, c[2], 0); double h = c[0] < 0 ? 7.6 : c[2] > 10 ? 3.2 : 5.4; k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 12, new double[] { 1.9, 0 }, new double[] { 1.9, 0.8 }, new double[] { 1.35, 1.3 }, new double[] { 1.25, h }, new double[] { 0.7, h + 0.5 }, new double[] { 0, h + 0.2 }); }
        k.F = f; Little(k, delegate { for (int i = 0; i < 26; i++) { double g = i * 2.4, r = 13.8 + i % 5 * 1.3; k.Grass(Math.Cos(g) * r, 0, Math.Sin(g) * r, k.Lot(0.7, 1.3), i % 2 == 0 ? CityKit.Olive : CityKit.Fresh); } foreach (double g in new double[] { 46, 164, 290, 300 }) { double[] p = Ap(g, 15.0, 0); KitFrame q = k.F; k.F = Side(q, p[0], 0, p[2], g + 180); k.Ivy(0, g > 200 ? 12 : 7.5, 0.1, g > 200 ? 9 : 6, 4); k.F = q; } });
    }

    // Where the training guardian hangs, behind the Institute: nothing stands on it, everything is let into the floor. The circle
    // it keeps to, the two orbits of the sign, four arrows that say which way gravity may turn here.
    static void DuelRing(CityKit k)
    {
        KitFrame f = k.F; k.F = new KitFrame(f.O[0], f.O[1] + 0.04, f.O[2], V(-f.W[0], -f.W[1], -f.W[2]), f.U); k.Disc("MarblePaving", 0, 0, 0, 10.6, 48); k.Ring("WhiteStone", 0, 0, 10.6, 11.4, 0, 0.03, 0, 360, 48, 1); k.Ring("GlowTeal", 0, 0, 9.8, 10.1, 0, 0.05, 0, 360, 48, 1); k.Ring(CityKit.Brass, 0, 0, 14.2, 14.7, 0, 0.05, 0, 360, 56, 1); k.Ring(CityKit.Brass, 0, 0, 8.4, 8.8, 0, 0.05, 0, 360, 48, 0.42); k.Ring(CityKit.Brass, 0, 0, 5.2, 5.5, 0, 0.05, 0, 360, 40, 1); k.Disc("RoofTeal", 0, 0, 0.05, 3, 28); k.Ring(CityKit.Brass, 0, 0, 3, 3.4, 0, 0.06, 0, 360, 28, 1); k.Disc(CityKit.Brass, 0, 0, 0.07, 1.3, 20); k.Disc(CityKit.Brass, 8.2, 1.2, 0.06, 0.8, 14); k.Disc(CityKit.Brass, -4.6, 2.6, 0.06, 0.6, 14);
        for (int i = 0; i < 24; i++) { double g = i * Math.PI / 12, c = Math.Cos(g), d = Math.Sin(g), r1 = i % 6 == 0 ? 17.4 : 13.4, w = i % 6 == 0 ? 1.1 : 0.28; k.Face(i % 6 == 0 ? "GlowTeal" : CityKit.Brass, V(c * r1, d * r1, 0.05), V(-d * w + c * 12, c * w + d * 12, 0.05), V(d * w + c * 12, -c * w + d * 12, 0.05)); } k.F = f;
    }

    // The ring on the northern lookout: 30 high, broken at its crown, its pieces still in place. It looks at the next island.
    static void CrossingRing(CityKit k)
    {
        const double r = 13, y = 13.4; k.Box("IvoryStone", -8, -2, -3.4, 8, 1.3, 3.4, "d"); k.Box("WhiteStone", -8.4, 1.3, -3.8, 8.4, 1.8, 3.8); k.Box("WhiteStone", -9.6, -1, -4.8, 9.6, 0.5, 4.8, "d"); KitFrame f = k.F;
        for (int i = 0; i < 44; i++)
        {
            double g0 = -Math.PI / 2 + i * 2 * Math.PI / 44, g1 = g0 + 2 * Math.PI / 44, mid = (g0 + g1) / 2, up = Math.Abs(((mid + Math.PI * 2.5) % (2 * Math.PI)) - Math.PI), loose = up < 0.42 ? (0.42 - up) * 5 : 0; if (up < 0.42 && i % 3 == 0) continue; double shift = loose > 0 ? 0.6 + loose * k.Lot(0.6, 1.2) : 0; Func<double, double, double, double[]> at = delegate(double g, double q, double w) { return V(Math.Cos(g) * q + Math.Cos(mid) * shift, y + Math.Sin(g) * q + Math.Sin(mid) * shift, w); };
            string m = i % 11 == 5 ? CityKit.Brass : "IvoryStone"; const double w0 = 1.5; double q0 = r - 1.5, q1 = r + 1.5; k.Face(m, at(g0, q1, w0), at(g1, q1, w0), at(g1, q1, -w0), at(g0, q1, -w0)); k.Face("GlowTeal", at(g1, q0, 0.35), at(g0, q0, 0.35), at(g0, q0, -0.35), at(g1, q0, -0.35)); k.Face(m, at(g1, q0, w0), at(g0, q0, w0), at(g0, q0, 0.35), at(g1, q0, 0.35)); k.Face(m, at(g1, q0, -0.35), at(g0, q0, -0.35), at(g0, q0, -w0), at(g1, q0, -w0)); k.Face(m, at(g0, q0, w0), at(g1, q0, w0), at(g1, q1, w0), at(g0, q1, w0)); k.Face(m, at(g1, q0, -w0), at(g0, q0, -w0), at(g0, q1, -w0), at(g1, q1, -w0));
            if (loose > 0 || i % 11 == 5) { k.Face(m, at(g0, q0, -w0), at(g0, q0, w0), at(g0, q1, w0), at(g0, q1, -w0)); k.Face(m, at(g1, q0, w0), at(g1, q0, -w0), at(g1, q1, -w0), at(g1, q1, w0)); } else foreach (double w in new double[] { w0 + 0.03, -w0 - 0.03 }) { double[] a = at(g0, r - 0.2, w), b = at(g1, r - 0.2, w), c = at(g1, r + 0.2, w), d = at(g0, r + 0.2, w); if (w > 0) k.Face(CityKit.Brass, a, b, c, d); else k.Face(CityKit.Brass, b, a, d, c); }
        }
        foreach (double e in new double[] { -1, 1 }) { k.F = Side(f, e * 8.6, 0, 0, 0); k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 10, new double[] { 1.5, 0 }, new double[] { 1.5, 0.6 }, new double[] { 1, 1 }, new double[] { 0.9, 4.4 }, new double[] { 1.3, 4.8 }, new double[] { 0, 4.8 }); k.Ball("LampLit", 0, 5.6, 0, 0.8, 0.8, 0.8, 10, 7); } k.F = f;
    }

    // --- what grows and lies wild -------------------------------------------------------------------------------------------------

    static void WildThing(CityKit k, string kind)
    {
        if (kind == "Rock" || kind == "Rock2") { Boulder(k, 0, 0, 0, kind == "Rock" ? 3.4 : 2.6, kind == "Rock" ? 2.7 : 3.6, kind.Length * 5); Boulder(k, kind == "Rock" ? 2.9 : -2.4, -0.4, 1.7, 1.7, 1.4, 9); Little(k, delegate { for (int i = 0; i < 7; i++) { double g = i * 0.9; k.Grass(Math.Cos(g) * 3.7, 0.3, Math.Sin(g) * 3.4, 0.8, i % 2 == 0 ? CityKit.Olive : CityKit.Fresh); } }); return; }
        if (kind == "Flowers") { Little(k, delegate { string[] c = { "#e9a0b4", "#f3ead6", "#f0c35a", "#a9b6e6" }; for (int i = 0; i < 9; i++) { double g = i * 2.4, r = 0.9 + i * 0.42; k.Bush(Math.Cos(g) * r, 0.1, Math.Sin(g) * r, k.Lot(0.5, 0.85), c[i % 4]); } for (int i = 0; i < 12; i++) { double g = i * 2.4 + 1, r = 0.6 + i * 0.4; k.Grass(Math.Cos(g) * r, 0, Math.Sin(g) * r, k.Lot(0.7, 1.2), CityKit.Fresh); } }); return; }
        TreeOf(k, kind == "Leaf" ? "Tree" : "Tree" + kind, 0, 0, 0, 1);
    }
    // A boulder: a ball whose points were pushed in and out, faces kept flat, moss on what looks up.
    static void Boulder(CityKit k, double x, double y, double z, double r, double tall, int seed)
    {
        const int sides = 9, rings = 6; double[,][] p = new double[rings + 1, sides][]; for (int j = 0; j <= rings; j++) for (int i = 0; i < sides; i++) { double a = Math.PI * j / rings, g = (i + (j % 2) * 0.5) * 2 * Math.PI / sides, n = j == 0 || j == rings ? 0.9 : 0.86 + 0.3 * global::Rock.Noise(Math.Cos(g) * 1.7 + seed, Math.Cos(a) * 1.9, Math.Sin(g) * 1.7 + seed); p[j, i] = V(x + Math.Sin(a) * Math.Cos(g) * r * n, y + tall * 0.45 - Math.Cos(a) * tall * 0.62 * n, z + Math.Sin(a) * Math.Sin(g) * r * n * 0.86); }
        for (int j = 0; j < rings; j++) for (int i = 0; i < sides; i++) { int e = (i + 1) % sides; double[] a = p[j, i], b = p[j, e], c = p[j + 1, e], d = p[j + 1, i]; string m = j >= rings - 2 ? "Lawn" : (i + j + seed) % 4 == 0 ? "CliffLight" : "Cliff"; if (j % 2 == 0) { if (j > 0) k.Face(m, b, a, d); k.Face(m, b, d, c); } else { k.Face(m, b, a, c); if (j < rings - 1) k.Face(m, a, d, c); } }
    }
}

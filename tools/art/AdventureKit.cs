// AdventureKit: what the First Ascension and the chambers of the Institute put before a player (GT-RESET-01, after the boards
// GT-DPLAY09 and GT-DPLAY10): the ring one flies through, the mark one lands on, the driftling (shards of the island's own rock
// around a small light with one eye), the guardian the Institute built after it (ivory shell, brass orbits), and the lectern of
// the trials. Every moving part is a model of its own, around its own middle, front along -z; client/CreatureLook puts them
// together. Neon faces are recoloured by the game to say what a creature is about to do. Original work.
// C# 5, .NET Framework only.
using System;

public static partial class OldUptown
{
    static string Shard = "#8d8373", ShardLight = "#c9bda6", ShardDark = "#554e47", Husk = "#efe6d3", HuskLight = "#fff9ea", HuskDark = "#b9ad97";

    static bool DrawAdventure(CityKit k, string name)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.OwnLight = true;
        switch (name)
        {
            case "TrialRing": TrialRing(k); return true;
            case "TrialDisc": TrialDisc(k); return true;
            case "DriftlingCore": DriftlingCore(k); return true;
            case "DriftlingShard": Splinter(k, 1.0, 2.7, 6, 5); return true;
            case "DriftlingChip": Splinter(k, 0.46, 1.25, 5, 11); return true;
            case "GuardianCore": GuardianCore(k); return true;
            case "GuardianRing": GuardianRing(k); return true;
            case "GuardianPlate": GuardianPlate(k); return true;
            case "TrialsLectern": TrialsLectern(k); return true;
            default: return false;
        }
    }

    // The ring of a flight: a brass band with a line of light on its inner side, held by four bodies. Its hole looks along z.
    static void TrialRing(CityKit k)
    {
        const double r = 4.8; const int n = 40;
        k.Colour(Gold); k.Ring(P, 0, 0, r, r + 0.34, -0.3, 0.3, 0, 360, n, 1);
        k.Colour(GoldLight); foreach (double s in new double[] { -1, 1 }) k.Ring(P, 0, 0, r + 0.08, r + 0.42, s * 0.3 - 0.07, s * 0.3 + 0.07, 0, 360, n, 1);
        k.Ring("GlowTeal", 0, 0, r - 0.13, r, -0.17, 0.17, 0, 360, n, 1);
        for (int i = 0; i < 4; i++)
        {
            double a = (45 + i * 90) * Math.PI / 180, x = Math.Cos(a) * (r + 0.42), y = Math.Sin(a) * (r + 0.42);
            k.Colour(GoldDark); k.Lathe(P, V(x, y, -0.42), V(0, 0, 1), 12, V(0, 0, 0), V(0.5, 0, 0), V(0.62, 0.12, 0), V(0.62, 0.72, 0), V(0.5, 0.84, 0), V(0, 0.84, 0));
            k.Ball("GlowTeal", x, y, 0, 0.36, 0.36, 0.56, 10, 6);
        }
        // small wings, so that the way through is read from far
        foreach (double s in new double[] { -1, 1 }) for (int i = 0; i < 3; i++) { double x = s * (r + 0.75 + i * 0.62), h = 0.95 - i * 0.24; k.Colour(i == 1 ? GoldLight : Gold); k.Face(P, V(x, h, 0.08), V(x + s * 0.34, h * 0.4, 0), V(x + s * 0.34, -h * 0.4, 0), V(x, -h, 0.08)); k.Face(P, V(x, -h, 0.08), V(x + s * 0.34, -h * 0.4, 0), V(x + s * 0.34, h * 0.4, 0), V(x, h, 0.08)); }
    }

    // A mark on the floor, 5.5 studs around its middle: two circles of light, four arrows that point to where one lands.
    static void TrialDisc(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0.05, 0, 0, false);
        Action<string, double, double, double, double> band = delegate(string m, double inner, double outer, double y0, double y1)
        {
            k.Lathe(m, V(0, 0, 0), V(0, 1, 0), 40, V(outer, y0, 0), V(outer, y1, 0), V(inner, y1, 0), V(inner, y0, 0));
        };
        k.Colour(Gold); band(P, 5.05, 5.5, 0, 0.12); band("GlowTeal", 4.82, 5.02, 0, 0.08);
        k.Colour(Gold); band(P, 1.75, 1.95, 0, 0.08); band("GlowTeal", 1.5, 1.72, 0, 0.06);
        for (int i = 0; i < 4; i++)
        {
            double a = i * Math.PI / 2, c = Math.Cos(a), s = Math.Sin(a); Func<double, double, double[]> at = delegate(double u, double v) { return V(u * c - v * s, 0.07, u * s + v * c); };
            for (int j = 0; j < 2; j++) { double v = 2.55 + j * 0.95; Toward(k, "GlowTeal", at(-0.95, v + 0.95), at(-0.6, v + 0.95), at(0, v + 0.38), at(0, v)); Toward(k, "GlowTeal", at(0.95, v + 0.95), at(0.6, v + 0.95), at(0, v + 0.38), at(0, v)); }
        }
    }

    static void Toward(CityKit k, string m, params double[][] c)
    {
        double[] n = Cross(Plus(c[1], c[0], -1), Plus(c[2], c[1], -1)); if (n[1] < 0) Array.Reverse(c); k.Face(m, c);
    }

    // The heart of a driftling: a dark stone with one eye of light in a brass-coloured socket, and glowing cracks.
    static void DriftlingCore(CityKit k)
    {
        k.Colour(ShardDark); k.Ball(P, 0, 0, 0, 1.02, 0.98, 1.0, 9, 6);
        k.Colour(Shard); k.Lathe(P, V(0, 0, -0.72), V(0, 0, -1), 14, V(0.78, 0, 0), V(0.8, 0.2, 0), V(0.6, 0.36, 0), V(0.5, 0.28, 0));
        k.Ball("GlowTeal", 0, 0, -0.78, 0.5, 0.5, 0.36, 14, 8);
        k.Colour("#101a1c"); k.Ball(P, 0, 0, -1.03, 0.17, 0.3, 0.13, 10, 6);
        Random random = new Random(7);
        for (int i = 0; i < 7; i++) // cracks
        {
            double a = i * Math.PI * 2 / 7 + 0.3, b = -0.2 + random.NextDouble() * 0.9; double[] from = V(Math.Cos(a) * 0.9, Math.Sin(a) * 0.9, -0.3), mid = V(Math.Cos(a + 0.2) * 1.0, Math.Sin(a + 0.2) * 0.97, b * 0.3), to = V(Math.Cos(a + 0.05) * 0.72, Math.Sin(a + 0.05) * 0.72, 0.72);
            k.Bar("GlowTeal", from, mid, 0.075); k.Bar("GlowTeal", mid, to, 0.06);
        }
    }

    // A long shard of rock, thicker in the middle, its point along +y; every side has its own shade.
    static void Splinter(CityKit k, double wide, double high, int sides, int seed)
    {
        Random random = new Random(seed); double[] heights = { -0.5, -0.12, 0.2 }, widths = { 0.34, 1.0, 0.72 }; double[][][] rings = new double[3][][];
        for (int j = 0; j < 3; j++) { rings[j] = new double[sides][]; for (int i = 0; i < sides; i++) { double a = (i + random.NextDouble() * 0.5) * 2 * Math.PI / sides, r = wide * widths[j] * (0.78 + random.NextDouble() * 0.34); rings[j][i] = V(Math.Sin(a) * r, high * heights[j] + (random.NextDouble() - 0.5) * high * 0.1, Math.Cos(a) * r * 0.62); } }
        double[] tip = V(wide * 0.16, high * 0.5, 0), foot = V(-wide * 0.1, -high * 0.56, 0);
        for (int i = 0; i < sides; i++)
        {
            int n = (i + 1) % sides; double shade = random.NextDouble();
            k.Mix(Shard, ShardLight, shade * 0.7); k.Face(P, rings[2][i], rings[2][n], tip);
            k.Mix(Shard, ShardDark, shade * 0.45); k.Face(P, rings[1][i], rings[1][n], rings[2][n], rings[2][i]);
            k.Mix(ShardDark, Shard, shade * 0.6); k.Face(P, rings[0][i], rings[0][n], rings[1][n], rings[1][i]);
            k.Mix(ShardDark, "#2f2b28", shade * 0.6); k.Face(P, rings[0][n], rings[0][i], foot);
        }
        double[] a0 = rings[1][0], a1 = rings[2][0]; k.Bar("GlowTeal", Plus(a0, foot, 0.02), Plus(a1, tip, 0.12), 0.08); // the light of the heart in one crack
    }

    // The guardian: a sphere of white stone in brass bands, one large lens in front.
    static void GuardianCore(CityKit k)
    {
        k.Colour(HuskDark); k.Ball(P, 0, 0, 0, 1.72, 1.72, 1.72, 20, 12);
        foreach (double z in new double[] { -0.9, 0.0, 0.9 }) { double r = Math.Sqrt(1.72 * 1.72 - z * z); k.Colour(z == 0 ? Gold : GoldDark); k.Lathe(P, V(0, 0, z - 0.09), V(0, 0, 1), 24, V(r - 0.05, 0, 0), V(r + 0.09, 0.02, 0), V(r + 0.09, 0.16, 0), V(r - 0.05, 0.18, 0)); }
        k.Colour(Gold); k.Lathe(P, V(0, 0, -1.32), V(0, 0, -1), 22, V(1.16, 0, 0), V(1.2, 0.3, 0), V(1.02, 0.52, 0), V(0.86, 0.42, 0));
        k.Colour(GoldLight); k.Lathe(P, V(0, 0, -1.32), V(0, 0, -1), 22, V(1.2, 0.3, 0), V(1.12, 0.42, 0), V(1.02, 0.52, 0));
        k.Ball("GlowTeal", 0, 0, -1.4, 0.88, 0.88, 0.42, 20, 10);
        k.Colour("#14262a"); k.Lathe(P, V(0, 0, -1.8), V(0, 0, -1), 16, V(0.34, 0, 0), V(0.3, 0.06, 0), V(0, 0.07, 0));
        for (int i = 0; i < 8; i++) { double a = i * Math.PI / 4 + 0.39; k.Colour(GoldLight); k.Ball(P, Math.Cos(a) * 1.13, Math.Sin(a) * 1.13, -1.62, 0.08, 0.08, 0.06, 6, 4); }
        k.Colour(Gold); k.Lathe(P, V(0, 0, 1.6), V(0, 0, 1), 14, V(0.5, 0, 0), V(0.42, 0.3, 0), V(0.18, 0.5, 0), V(0, 0.52, 0));
    }

    // One of its orbits, 3.35 studs around the middle, lying in the plane of x and z, with two bodies on it.
    static void GuardianRing(CityKit k)
    {
        const double r = 3.35;
        k.Colour(Gold); k.Lathe(P, V(0, -0.2, 0), V(0, 1, 0), 40, V(r, 0, 0), V(r + 0.24, 0.04, 0), V(r + 0.24, 0.36, 0), V(r, 0.4, 0));
        k.Lathe("GlowTeal", V(0, -0.2, 0), V(0, 1, 0), 40, V(r, 0.4, 0), V(r - 0.07, 0.3, 0), V(r - 0.07, 0.1, 0), V(r, 0, 0));
        foreach (double s in new double[] { -1, 1 }) { k.Colour(GoldLight); k.Ball(P, s * (r + 0.12), 0, 0, 0.52, 0.52, 0.52, 12, 8); k.Colour(HuskLight); k.Ball(P, s * (r + 0.12), 0, 0, 0.36, 0.6, 0.6, 12, 8); }
    }

    // One of eight plates of its shell: a piece of a sphere of 2.45 studs around the point 2.45 studs behind it, looking to -z.
    static void GuardianPlate(CityKit k)
    {
        const double r = 2.45, half = 0.62, high = 0.72; const int n = 6;
        Func<double, double, double, double[]> at = delegate(double g, double e, double q) { return V(Math.Sin(g) * Math.Cos(e) * q, Math.Sin(e) * q, r - Math.Cos(g) * Math.Cos(e) * q); };
        for (int pass = 0; pass < 2; pass++)
        {
            double a = pass == 0 ? half : half * 0.8, b = pass == 0 ? high : high * 0.82, q = pass == 0 ? r : r + 0.1; k.Colour(pass == 0 ? Gold : Husk);
            for (int i = 0; i < n; i++) for (int j = 0; j < n; j++)
                {
                    double g0 = -a + 2 * a * i / n, g1 = -a + 2 * a * (i + 1) / n, e0 = -b + 2 * b * j / n, e1 = -b + 2 * b * (j + 1) / n; if (pass == 1) k.Mix(Husk, HuskLight, (j + 1.0) / n);
                    k.Face(P, at(g1, e0, q), at(g0, e0, q), at(g0, e1, q), at(g1, e1, q)); if (pass == 0) { k.Colour(HuskDark); k.Face(P, at(g0, e0, q - 0.22), at(g1, e0, q - 0.22), at(g1, e1, q - 0.22), at(g0, e1, q - 0.22)); k.Colour(Gold); }
                }
            double lower = pass == 0 ? q - 0.22 : r; k.Colour(pass == 0 ? GoldDark : GoldLight);
            for (int i = 0; i < n; i++)
            {
                double g0 = -a + 2 * a * i / n, g1 = -a + 2 * a * (i + 1) / n, e0 = -b + 2 * b * i / n, e1 = -b + 2 * b * (i + 1) / n;
                k.Face(P, at(g0, b, q), at(g0, b, lower), at(g1, b, lower), at(g1, b, q)); k.Face(P, at(g1, -b, q), at(g1, -b, lower), at(g0, -b, lower), at(g0, -b, q));
                k.Face(P, at(a, e1, q), at(a, e1, lower), at(a, e0, lower), at(a, e0, q)); k.Face(P, at(-a, e0, q), at(-a, e0, lower), at(-a, e1, lower), at(-a, e1, q));
            }
        }
        k.Bar("GlowTeal", at(0, -0.36, r + 0.12), at(0, 0.36, r + 0.12), 0.09);
    }

    // The lectern of the trials: a white foot, a brass bowl, an armillary over a slanting table of light. Front along -z.
    static void TrialsLectern(CityKit k)
    {
        k.Colour(HuskDark); k.Lathe(P, V(0, 0, 0), V(0, 1, 0), 8, V(1.9, 0, 0), V(1.9, 0.32, 0), V(1.55, 0.5, 0), V(0, 0.5, 0));
        k.Colour(Husk); k.Lathe(P, V(0, 0.5, 0), V(0, 1, 0), 8, V(1.15, 0, 0), V(0.8, 0.5, 0), V(0.68, 1.7, 0), V(1.0, 2.3, 0), V(0, 2.3, 0));
        k.Colour(Gold); foreach (double y in new double[] { 0.98, 2.62 }) k.Lathe(P, V(0, y, 0), V(0, 1, 0), 16, V(0.7, 0, 0), V(0.92, 0.05, 0), V(0.92, 0.19, 0), V(0.7, 0.24, 0));
        Func<double, double, double, double[]> on = delegate(double u, double v, double w) { return V(u, 3.1 + v * 0.62 + w * 0.79, v * 0.79 - w * 0.62); };
        k.Colour(Gold); k.Face(P, on(1.75, -1.15, 0.1), on(-1.75, -1.15, 0.1), on(-1.75, 1.15, 0.1), on(1.75, 1.15, 0.1)); k.Colour(GoldDark); k.Face(P, on(-1.75, -1.15, -0.14), on(1.75, -1.15, -0.14), on(1.75, 1.15, -0.14), on(-1.75, 1.15, -0.14));
        k.Colour(GoldLight); foreach (double s in new double[] { -1, 1 }) { k.Bar(P, on(s * 1.75, -1.15, 0), on(s * 1.75, 1.15, 0), 0.26); k.Bar(P, on(-1.75, s * 1.15, 0), on(1.75, s * 1.15, 0), 0.26); }
        k.Face("GlowTeal", on(1.5, -0.92, 0.14), on(-1.5, -0.92, 0.14), on(-1.5, 0.92, 0.14), on(1.5, 0.92, 0.14));
        k.Colour("#123b40"); for (int i = 0; i < 3; i++) { double u = -0.95 + i * 0.95; k.Face(P, on(u + 0.36, -0.62, 0.17), on(u - 0.36, -0.62, 0.17), on(u - 0.36, 0.62, 0.17), on(u + 0.36, 0.62, 0.17)); }
        Orbit(k, CityKit.Brass, 0, 5.35, 0.9, 0.95, 0.14, 0.09, 26, 0.5, 0.3, null); Orbit(k, CityKit.Brass, 0, 5.35, 0.9, 0.78, 0.12, 0.09, 26, -0.7, 1.6, null); k.Ball("GlowTeal", 0, 5.35, 0.9, 0.36, 0.36, 0.36, 12, 8);
        k.Colour(Gold); k.Bar(P, V(0, 3.3, 0.85), V(0, 4.5, 0.9), 0.12);
    }
}

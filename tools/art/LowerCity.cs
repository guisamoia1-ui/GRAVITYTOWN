// LowerCity: how Downtown looks. The same plans, rules and pieces as above (WardPlan.cs, WardArt.cs), in burnt brick, dark
// iron, rust and wine canvas, hung in a chasm. Things of the street that both sides know are drawn once by WardArt.Thing
// and get the materials of this side here ("Low" before their name); what only Downtown has is drawn in this file.
// References: REF-002 A-D (chasm, bazaar, rail, counter), REF-005 B/D, REF-006 A/C, REF-008 C/D. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    const string Iron2 = "LowIron", Rust = "LowRust", Copper2 = "LowCopper", Sheet = "LowSheet", SheetWine = "LowSheetWine", SheetTeal = "LowSheetTeal", BrickLow = "LowBrick", BrickDark = "LowBrickDark", Wine = "LowWine", Tarp = "LowTarp", Cream = "LowCream", Rock = "LowRock", RockDark = "LowRockDark", Paving = "LowPaving", Trim2 = "LowTrim", Wood2 = "LowWood", Hazard = "Hazard";
    static readonly string[][] Skins =
    {
        new string[] { "EnamelTeal", Iron2 }, new string[] { "IronDark", Iron2 }, new string[] { "Stone", Trim2 }, new string[] { "WhiteStone", Trim2 }, new string[] { "BrickRed", BrickLow }, new string[] { "BrickCream", BrickDark },
        new string[] { "PlasterCream", "LowPlaster" }, new string[] { "PlasterTeal", SheetTeal }, new string[] { "PlasterOchre", Sheet }, new string[] { "RoofMetal", Sheet }, new string[] { "StonePaving", Paving }, new string[] { "MarblePaving", Paving },
        new string[] { "CanvasStripeTeal", Wine }, new string[] { "CanvasStripeCopper", Tarp }, new string[] { "CopperMetal", Copper2 }, new string[] { "WoodLight", Wood2 }
    };

    // The materials of this side instead of those above.
    static CityKit Skin(CityKit k)
    {
        foreach (string[] pair in Skins)
        {
            GltfMesh from, into; if (!k.Meshes.TryGetValue(pair[0], out from)) continue; k.Meshes.Remove(pair[0]);
            if (!k.Meshes.TryGetValue(pair[1], out into)) { k.Meshes[pair[1]] = from; continue; }
            int first = into.Positions.Count; into.Positions.AddRange(from.Positions); into.Normals.AddRange(from.Normals); into.Uvs.AddRange(from.Uvs); into.Colors.AddRange(from.Colors);
            foreach (int[] t in from.Triangles) into.Triangles.Add(new int[] { t[0] + first, t[1] + first, t[2] + first });
        }
        return k;
    }

    // --- houses: one storey of brick, the others of whatever sheet was at hand, on beams, with pipes and a tank ------------

    static void DrawLow(CityKit k, House h)
    {
        k.Seed(h.Seed); double ground = h.Shop == null ? 0.8 : 9.4, top = Height(h), edge = 0.7, bay = (h.Wide - 2 * edge) / h.Bays; string[] skins = { h.Wall, Sheet, SheetWine, BrickDark, SheetTeal, Sheet };
        k.Box(BrickDark, 0, 0, -3, h.Wide, h.Shop == null ? ground + h.FloorHeight : ground - 0.7, h.Shop == null ? 0 : -1.4, "bkd");
        for (int f = 0; f < h.Floors; f++)
        {
            double v0 = ground + f * h.FloorHeight, v1 = v0 + h.FloorHeight, push = f == 0 ? 0 : h.Balcony == f + 1 ? 1.5 : k.Next() < 0.35 ? 0.7 : 0; if (f == h.Floors - 1) v1 = top; string skin = f == 0 ? h.Wall : skins[(h.Seed + f * 5) % skins.Length];
            List<Opening> holes = new List<Opening>(); for (int b = 0; b < h.Bays; b++) { if (h.Shop == null && f == 0 && b == h.Bays / 2) continue; if (k.Next() < 0.16) continue; double c = edge + bay * (b + 0.5), half = Math.Min(1.35, bay * 0.34); holes.Add(new Opening(c - half, c + half, v0 + 1.5, v0 + 4.5, h.Arched && f == 0 ? half : 0)); }
            k.F = Pushed(k.F, push); k.Wall(skin, 0, v0, h.Wide, v1, 0, holes); foreach (Opening o in holes) { k.Window(o, 0, Iron2, 2, 2, false); k.Box(Iron2, o.U0 - 0.25, o.V0 - 0.3, 0, o.U1 + 0.25, o.V0, 0.45, "b"); k.Box(Rust, o.U0 - 0.3, o.V1 + 0.1, 0, o.U1 + 0.3, o.V1 + 0.3, 0.8, "b"); }
            if (push > 0) { k.Box(skin, 0, v0, -push - 0.05, 0.05, v1, 0, "rb"); k.Box(skin, h.Wide - 0.05, v0, -push - 0.05, h.Wide, v1, 0, "lb"); k.Box(Wood2, 0, v0 - 0.02, -push, h.Wide, v0 + 0.02, 0, "tblr"); k.Box(Sheet, -0.1, v1 - 0.05, -push - 0.05, h.Wide + 0.1, v1 + 0.1, 0.15, "b"); for (double u = 1; u < h.Wide; u += 3.6) k.Bar(Iron2, V(u, v0 - 1.8, -push), V(u, v0, -0.15), 0.26); }
            // a beam with rivets under every storey
            k.Box(Iron2, -0.05, v0 - 0.45, 0, h.Wide + 0.05, v0 + 0.05, 0.32, "b"); k.Colour("#8a5a3c"); for (double u = 0.8; u < h.Wide; u += 1.7) k.Box(CityKit.Paint, u - 0.1, v0 - 0.3, 0.32, u + 0.1, v0 - 0.1, 0.4, "b");
            // plates nailed over holes
            if (f > 0) for (int i = 0; i < 2; i++) { double u = k.Between(0.6, h.Wide - 3), v = v0 + k.Between(0.3, 1.0), w = k.Between(1.2, 2.4); k.Box(k.Next() < 0.5 ? Rust : Iron2, u, v, 0, u + w, v + k.Between(0.7, 1.1), 0.12, "b"); }
            k.F = Pushed(k.F, -push);
        }
        if (h.Balcony > 0) { double v = ground + (h.Balcony - 1) * h.FloorHeight; k.F = Pushed(k.F, 1.5); k.Box(Iron2, 0.4, v - 0.1, 0, h.Wide - 0.4, v + 0.12, 1.5); foreach (double w in new double[] { 1.45 }) { k.Bar(Rust, V(0.4, v + 3, w), V(h.Wide - 0.4, v + 3, w), 0.2); k.Bar(Iron2, V(0.4, v + 1.6, w), V(h.Wide - 0.4, v + 1.6, w), 0.12); for (double u = 0.4; u <= h.Wide - 0.3; u += (h.Wide - 0.8) / 5) k.Bar(Iron2, V(u, v, w), V(u, v + 3, w), 0.16); } k.F = Pushed(k.F, -1.5); }
        if (h.Shop != null)
        {
            k.Box(Iron2, 0, 0, 0, edge, ground - 0.2, 0.45, "bd"); k.Box(Iron2, h.Wide - edge, 0, 0, h.Wide, ground - 0.2, 0.45, "bd"); k.Shop(edge, h.Wide - edge, ground - 0.7, 0, h.Shop, h.DoorLeft); if (h.Canvas != null) Patched(k, 0.2, h.Wide - 0.2, 7.4, 0.35, 3.1, 1.5, h.Canvas);
            double lamp = h.DoorLeft ? h.Wide - 0.45 : 0.45; k.Lantern(lamp, 8.4, 1.2, 0.4, 1.0); k.Bar(Iron2, V(lamp, 8.4, 0.3), V(lamp, 8.4, 1.3), 0.14);
        }
        // pipes: one thick, down the side and round the corner of the beam; one thin across
        double pu = h.Seed % 2 == 0 ? 0.9 : h.Wide - 0.9, bend = ground + h.FloorHeight * Math.Max(1, h.Floors - 1) + 3; Pipework(k, h.Seed % 3 == 0 ? Copper2 : Rust, 0.5, V(pu, 0.2, 1.0), V(pu, bend, 1.0), V(h.Wide - pu, bend, 1.0), V(h.Wide - pu, top + 1.5, 1.0));
        if (h.Seed % 3 == 1) Hanging2(k, h.Wide / 2, top - 1.4, 1.1, 2.6, 7);
        // the roof: a parapet, and on it what the house runs on
        k.Box(Iron2, -0.15, top - 0.5, -0.6, h.Wide + 0.15, top + 0.35, 0.4, "d"); k.Box(Sheet, 0, top, -0.4, h.Wide, top + 1.7, -0.1, "d"); k.Box(Rust, -0.05, top + 1.6, -0.5, h.Wide + 0.05, top + 1.85, 0, "");
        double a = h.Wide * (h.Seed % 2 == 0 ? 0.3 : 0.7), z = -5.5; k.F = Pushed(k.F, 0);
        if (h.Roof == "tank") Tank(k, a, top, z, 2.7, 5.4); else if (h.Roof == "stack") { k.Box(BrickDark, a - 1.3, top, z - 1.3, a + 1.3, top + 7, z + 1.3, "d"); k.Box(Iron2, a - 1.6, top + 6.6, z - 1.6, a + 1.6, top + 7.2, z + 1.6); k.Tube(Rust, V(a, top + 7.2, z), V(a, top + 10.5, z), 0.8, 0.7, 10, false); }
        else { k.Box(Sheet, a - 2.6, top, z - 2, a + 2.6, top + 4.4, z + 2, "d"); k.Box(Rust, a - 3, top + 4.2, z - 2.5, a + 3, top + 4.7, z + 2.5); k.Box(CityKit.Glow, a - 1, top + 1.6, z + 2, a + 1, top + 3.4, z + 2.06, "b"); }
        k.Tube(Rust, V(h.Wide - a, top, -3.4), V(h.Wide - a, top + 3.6, -3.4), 0.55, 0.55, 9, true); k.Tube(Iron2, V(h.Wide - a, top + 3.6, -3.4), V(h.Wide - a, top + 4.3, -3.4), 0.95, 0.3, 9, true);
    }
    // wheels of a carriage, with the beam that joins those of a side
    static void Bogies(CityKit k, double half, double[] at)
    {
        foreach (double u in at) foreach (double w in new double[] { -2.4, 2.4 }) { k.Tube(Iron2, V(u, 1.9, w - 0.3), V(u, 1.9, w + 0.3), 1.45, 1.45, 14, true); k.Tube(Rust, V(u, 1.9, w - 0.42), V(u, 1.9, w + 0.42), 0.5, 0.5, 9, true); }
        foreach (double w in new double[] { -2.95, 2.95 }) k.Box(Rust, at[0] - 0.5, 1.6, w - 0.16, at[at.Length - 1] + 0.5, 2.2, w + 0.16); foreach (double e in new double[] { -1, 1 }) { k.Box(Iron2, e * half - 0.2, 2.3, -1.6, e * (half + 0.9) + 0.2, 3.1, -1.0); k.Box(Iron2, e * half - 0.2, 2.3, 1.0, e * (half + 0.9) + 0.2, 3.1, 1.6); }
    }
    static KitFrame Slid(KitFrame f, double u, double v, double w) { double[] o = f.Point(V(u, v, w)); return new KitFrame(o[0], o[1], o[2], f.U, f.W); }
    static KitFrame Spun(KitFrame f, double degrees) { double a = degrees * Math.PI / 180; return new KitFrame(f.O[0], f.O[1], f.O[2], f.U, f.Turn(V(Math.Sin(a), 0, Math.Cos(a)))); }
    static KitFrame Pushed(KitFrame f, double w) { double[] o = f.Point(V(0, 0, w)); return new KitFrame(o[0], o[1], o[2], f.U, f.W); }

    // A canopy sewn from what there was: strips of three cloths that hang a little between the bars.
    static void Patched(CityKit k, double u0, double u1, double v, double w, double deep, double drop, string first)
    {
        string[] cloth = { first, Tarp, Wine, first, Cream, Wine }; int n = Math.Max(3, (int)((u1 - u0) / 1.6));
        for (int i = 0; i < n; i++)
        {
            double a = u0 + (u1 - u0) * i / n, b = u0 + (u1 - u0) * (i + 1) / n; string c = cloth[(i * 5 + n) % cloth.Length]; double mid = w + deep / 2, sag = v - drop / 2 - 0.35, end = v - drop;
            foreach (double[] s in new double[][] { new double[] { w, v, mid, sag }, new double[] { mid, sag, w + deep, end } }) { k.Face(c, V(a, s[3], s[2]), V(b, s[3], s[2]), V(b, s[1], s[0]), V(a, s[1], s[0])); k.Face(c, V(a, s[1] - 0.05, s[0]), V(b, s[1] - 0.05, s[0]), V(b, s[3] - 0.05, s[2]), V(a, s[3] - 0.05, s[2])); }
            double f = end - 0.5 - 0.35 * ((i * 7) % 3) / 2.0; k.Face(c, V(a, f, w + deep + 0.04), V(b, f, w + deep + 0.04), V(b, end, w + deep), V(a, end, w + deep)); k.Face(c, V(b, f, w + deep), V(a, f, w + deep), V(a, end, w + deep - 0.04), V(b, end, w + deep - 0.04));
        }
        k.Bar(Wood2, V(u0, v - drop, w + deep), V(u1, v - drop, w + deep), 0.18); foreach (double u in new double[] { u0 + 0.1, u1 - 0.1 }) k.Bar(Iron2, V(u, v - 2.6, w - 0.3), V(u, v - drop, w + deep), 0.14);
    }

    static void Pipework(CityKit k, string m, double r, params double[][] way)
    {
        for (int i = 0; i + 1 < way.Length; i++)
        {
            k.Tube(m, way[i], way[i + 1], r, r, 10, true); if (i > 0) k.Ball(m, way[i][0], way[i][1], way[i][2], r * 1.12, r * 1.12, r * 1.12, 10, 6);
            double[] d = V(way[i + 1][0] - way[i][0], way[i + 1][1] - way[i][1], way[i + 1][2] - way[i][2]); double l = Math.Sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]); int n = Math.Max(1, (int)(l / 7));
            for (int j = 0; j <= n; j++) { double t = Math.Max(0.4, Math.Min(l - 0.4, l * j / n)) / l, s = 0.16 / l; k.Tube(Iron2, V(way[i][0] + d[0] * (t - s), way[i][1] + d[1] * (t - s), way[i][2] + d[2] * (t - s)), V(way[i][0] + d[0] * (t + s), way[i][1] + d[1] * (t + s), way[i][2] + d[2] * (t + s)), r * 1.3, r * 1.3, 10, true); }
        }
    }

    // The banner of the Undertow: wine cloth, a copper drop pointing down in a ring.
    static void Hanging2(CityKit k, double u, double v, double w, double wide, double tall)
    {
        double a = wide / 2; k.Bar(Iron2, V(u - a - 0.3, v, w), V(u + a + 0.3, v, w), 0.2); foreach (int s in new int[] { -1, 1 }) k.Bar(Iron2, V(u + s * a, v, w), V(u + s * a, v, 0), 0.12);
        for (int side = 0; side < 2; side++) { double z = w + (side == 0 ? 0.03 : -0.03); double[][] p = { V(u - a, v - tall + 1, z), V(u, v - tall, z), V(u + a, v - tall + 1, z), V(u + a, v, z), V(u - a, v, z) }; if (side == 1) Array.Reverse(p); k.Face(Wine, p); }
        k.Ring(CityKit.Brass, u, v - tall * 0.42, wide * 0.24, wide * 0.29, w + 0.04, w + 0.1, 0, 360, 18, 1); k.Face(CityKit.Brass, V(u, v - tall * 0.42 - wide * 0.17, w + 0.1), V(u + wide * 0.1, v - tall * 0.42 + wide * 0.08, w + 0.1), V(u - wide * 0.1, v - tall * 0.42 + wide * 0.08, w + 0.1)); k.Bar(CityKit.Brass, V(u - a + 0.15, v - tall + 1.3, w + 0.06), V(u + a - 0.15, v - tall + 1.3, w + 0.06), 0.08);
    }

    // A closed wagon of the Undertow: ribs, a rounded roof, brass lines, and on each side the parcel in its ring.
    static void BoxWagon(CityKit k)
    {
        Bogies(k, 9, new double[] { -6.2, 6.2 }); k.Box(Iron2, -9, 2.4, -3.3, 9, 3.3, 3.3); k.Box(SheetWine, -8.8, 3.3, -3.1, 8.8, 10.2, 3.1);
        double[] roofW = { -3.4, -2.7, -1.5, 0, 1.5, 2.7, 3.4 }, roofV = { 10.1, 11, 11.7, 12, 11.7, 11, 10.1 };
        for (int i = 0; i + 1 < roofW.Length; i++) k.Face(SheetWine, V(-9.1, roofV[i], roofW[i]), V(-9.1, roofV[i + 1], roofW[i + 1]), V(9.1, roofV[i + 1], roofW[i + 1]), V(9.1, roofV[i], roofW[i]));
        foreach (double u in new double[] { -9.1, 9.1 }) { double[][] end = new double[roofW.Length][]; for (int i = 0; i < roofW.Length; i++) { int j = u > 0 ? i : roofW.Length - 1 - i; end[i] = V(u, roofV[j], roofW[j]); } Array.Reverse(end); k.Face(SheetWine, end); }
        foreach (double u in new double[] { -8.9, -4.6, 4.6, 8.9 }) { foreach (double w in new double[] { -3.2, 3.2 }) k.Box(Iron2, u - 0.2, 3.3, w - 0.12, u + 0.2, 10.2, w + 0.12); for (int i = 0; i + 1 < roofW.Length; i++) k.Bar(Iron2, V(u, roofV[i] + 0.06, roofW[i]), V(u, roofV[i + 1] + 0.06, roofW[i + 1]), 0.26); }
        foreach (double w in new double[] { -3.24, 3.24 }) { foreach (double v in new double[] { 3.7, 9.8 }) k.Bar(CityKit.Brass, V(-8.8, v, w), V(8.8, v, w), 0.16); foreach (double u in new double[] { -7.8, -7 }) k.Bar(CityKit.Brass, V(u, 2.6, w * 1.04), V(u, 10.6, w * 1.04), 0.1); for (double v = 3.2; v < 10.4; v += 0.9) k.Bar(CityKit.Brass, V(-7.8, v, w * 1.04), V(-7, v, w * 1.04), 0.09); }
        KitFrame f0 = k.F;
        foreach (double side in new double[] { 0, 180 })
        {
            k.F = Spun(f0, side); double w = 3.16, c = 6.8, r = 1.35, h = r * 0.5, s = r * 0.866; k.Ring(CityKit.Brass, 0, c, 2.1, 2.4, w, w + 0.12, 0, 360, 24, 1);
            double[][] hex = { V(0, c + r, w + 0.1), V(s, c + h, w + 0.1), V(s, c - h, w + 0.1), V(0, c - r, w + 0.1), V(-s, c - h, w + 0.1), V(-s, c + h, w + 0.1) }; double[] mid = V(0, c, w + 0.1);
            for (int i = 0; i < 6; i++) k.Bar(CityKit.Brass, hex[i], hex[(i + 1) % 6], 0.16); foreach (int i in new int[] { 1, 3, 5 }) k.Bar(CityKit.Brass, mid, hex[i], 0.16);
        }
        k.F = f0;
    }

    static void Siding(CityKit k)
    {
        for (double u = -27; u <= 27; u += 3) k.Box(Wood2, u - 0.55, -0.4, -4, u + 0.55, 0, 4, "d"); foreach (double w in new double[] { -2.4, 2.4 }) k.Box(Iron2, -28, 0, w - 0.16, 28, 0.45, w + 0.16);
        foreach (double w in new double[] { -3.4, 3.4 }) { k.Box(Iron2, -28, -3.2, w - 0.35, 28, -0.4, w + 0.35); for (double u = -28; u < 28; u += 7) { k.Bar(CityKit.Brass, V(u, -3, w * 1.12), V(u + 3.5, -0.7, w * 1.12), 0.16); k.Bar(CityKit.Brass, V(u + 3.5, -0.7, w * 1.12), V(u + 7, -3, w * 1.12), 0.16); } }
        foreach (double u in new double[] { -21, 0, 21 }) { foreach (double w in new double[] { -3, 3 }) k.Bar(Iron2, V(u, -3, w), V(u, -58, w * 2.1), 1.1); for (int i = 0; i < 4; i++) { double a = 3 + i * 13, b = a + 13, wa = 3 + (a - 3) / 55 * 3.3, wb = 3 + (b - 3) / 55 * 3.3; k.Bar(Iron2, V(u, -a, -wa), V(u, -b, wb), 0.4); k.Bar(Iron2, V(u, -a, wa), V(u, -b, -wb), 0.4); } }
        KitFrame f0 = k.F; foreach (double u in new double[] { -11.4, 9.4 }) { k.F = Slid(f0, u, 0.45, 0); BoxWagon(k); } k.F = f0; foreach (double u in new double[] { -24, -1, 21.5 }) k.Lantern(u, -4.2, -3.9, 0.3, 1.1);
    }

    static void Tank(CityKit k, double x, double y, double z, double r, double tall)
    {
        for (int i = 0; i < 4; i++) { double g = (i + 0.5) * Math.PI / 2; k.Bar(Iron2, V(x + Math.Cos(g) * r * 0.9, y, z + Math.Sin(g) * r * 0.9), V(x + Math.Cos(g) * r * 0.8, y + 2.4, z + Math.Sin(g) * r * 0.8), 0.32); }
        k.Tube(Rust, V(x, y + 2.4, z), V(x, y + 2.4 + tall, z), r, r, 14, true); foreach (double t in new double[] { 0.1, 0.5, 0.92 }) k.Tube(Iron2, V(x, y + 2.4 + tall * t - 0.14, z), V(x, y + 2.4 + tall * t + 0.14, z), r * 1.05, r * 1.05, 14, true); k.Tube(Sheet, V(x, y + 2.4 + tall, z), V(x, y + 3.9 + tall, z), r * 1.1, 0.2, 14, false); k.Ball(Iron2, x, y + 4 + tall, z, 0.3, 0.3, 0.3, 7, 5);
    }

    static void Gear2(CityKit k, string m, double u, double v, double w, double r, double thick, int teeth)
    {
        k.Ring(m, u, v, r * 0.74, r, w - thick / 2, w + thick / 2, 0, 360, teeth * 2, 1);
        for (int i = 0; i < teeth * 2; i++) { double a = i * Math.PI / teeth, b = a + Math.PI / teeth, z = w - thick / 2; k.Face(m, V(u + Math.Cos(b) * r * 0.74, v + Math.Sin(b) * r * 0.74, z), V(u + Math.Cos(b) * r, v + Math.Sin(b) * r, z), V(u + Math.Cos(a) * r, v + Math.Sin(a) * r, z), V(u + Math.Cos(a) * r * 0.74, v + Math.Sin(a) * r * 0.74, z)); }
        k.Tube(m, V(u, v, w - thick * 0.8), V(u, v, w + thick * 0.8), r * 0.18, r * 0.18, 10, true); for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3; k.Bar(m, V(u, v, w), V(u + Math.Cos(g) * r * 0.8, v + Math.Sin(g) * r * 0.8, w), r * 0.11); }
        for (int i = 0; i < teeth; i++) { double g = i * Math.PI * 2 / teeth, c = Math.Cos(g), s = Math.Sin(g); k.Bar(m, V(u + c * r * 0.97, v + s * r * 0.97, w), V(u + c * r * 1.13, v + s * r * 1.13, w), thick * 0.8); }
    }

    // --- rock ------------------------------------------------------------------------------------------------------------

    // The wall of the chasm: a block with a broken face on each side, darker in its cracks, here and there a lit window.
    static void Cliff(CityKit k, double x, double y, double z, double lights)
    {
        KitFrame f0 = k.F; k.Face(Rock, V(-x + 3, y, z - 3), V(x - 3, y, z - 3), V(x - 3, y, -z + 3), V(-x + 3, y, -z + 3));
        for (int side = 0; side < 4; side++)
        {
            double half = side % 2 == 0 ? x : z, away = side % 2 == 0 ? z : x, a = side * Math.PI / 2; double[] w = f0.Turn(V(Math.Sin(a), 0, Math.Cos(a))), at = f0.Point(V(Math.Sin(a) * away, -y, Math.Cos(a) * away)); k.F = new KitFrame(at[0], at[1], at[2], f0.U, w);
            int nu = Math.Max(2, (int)Math.Round(half * 2 / 9)), nv = Math.Max(2, (int)Math.Round(y * 2 / 11)); double[,] deep = new double[nu + 1, nv + 1]; double[,] slip = new double[nu + 1, nv + 1];
            for (int i = 0; i <= nu; i++) for (int j = 0; j <= nv; j++) { deep[i, j] = i == 0 || i == nu ? -3 : -k.Between(0, 5.5) - (j % 3 == 0 ? 1.4 : 0); slip[i, j] = i == 0 || i == nu ? 0 : k.Between(-1.6, 1.6); if (i == 0) slip[i, j] = 3; if (i == nu) slip[i, j] = -3; }
            for (int i = 0; i < nu; i++) for (int j = 0; j < nv; j++)
                {
                    double u0 = -half + half * 2 * i / nu, u1 = -half + half * 2 * (i + 1) / nu, v0 = y * 2 * j / nv, v1 = y * 2 * (j + 1) / nv; double[] p = V(u0 + slip[i, j], v0, deep[i, j]), q = V(u1 + slip[i + 1, j], v0, deep[i + 1, j]), r = V(u1 + slip[i + 1, j + 1], v1, deep[i + 1, j + 1]), s = V(u0 + slip[i, j + 1], v1, deep[i, j + 1]); string m = k.Next() < 0.36 ? RockDark : Rock;
                    if ((i + j) % 2 == 0) { k.Face(m, p, q, r); k.Face(m, p, r, s); } else { k.Face(m, p, q, s); k.Face(m, q, r, s); }
                    if (k.Next() < lights) { double u = (u0 + u1) / 2, v = (v0 + v1) / 2; k.Box(Iron2, u - 1.5, v - 1.6, -5, u + 1.5, v + 1.8, 0.4); k.Box(CityKit.Glow, u - 0.9, v - 0.9, 0.4, u + 0.9, v + 1.1, 0.46, "b"); k.Box(Rust, u - 1.9, v + 1.8, -5, u + 1.9, v + 2.1, 1.1); }
                }
        }
        k.F = f0;
    }

    // Everything around the four districts, drawn once from far: two walls of rock that lose themselves in the haze, ledges
    // with lights and three old bridges. City axes. REF-002 A.
    static void Chasm(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Seed(907); const double cx = 640, cz = 45; const int n = 48, rows = 12; const string air = "#4a5058"; double[,] r = new double[n + 1, rows + 1];
        for (int i = 0; i <= n; i++) for (int j = 0; j <= rows; j++) r[i, j] = i == n ? r[0, j] : 1 + k.Between(-0.05, 0.07) + (i % 7 < 2 ? 0.08 : 0) - (j < 3 ? 0.03 * (3 - j) : 0) - (j < 9 ? 0 : j == 9 ? 0.04 : j == 10 ? 0.16 : j == 11 ? 0.34 : 0.46); // above, the rock leans in and leaves little sky
        Func<int, int, double[]> at = delegate(int i, int j) { double g = i * Math.PI * 2 / n; return V(cx + Math.Cos(g) * 590 * r[i, j], j < 10 ? -1060 + j * 110 : -70 + (j - 9) * 42, cz + Math.Sin(g) * 430 * r[i, j]); };
        k.Mix("#3a3130", air, 0.55); for (int i = 0; i < n; i++) k.Face(CityKit.Paint, V(cx, -1050, cz), at(i + 1, 0), at(i, 0)); // the mist at the bottom
        for (int i = 0; i < n; i++) for (int j = 0; j < rows; j++)
            {
                double[] a = at(i, j), b = at(i + 1, j), c = at(i + 1, j + 1), d = at(i, j + 1); double low = Math.Max(0, Math.Min(1, (-560 - a[1]) / 420)), far = 0.42 + 0.3 * low; string tone = new string[] { "#3b3637", "#45403f", "#322e31" }[k.Pick(3)];
                k.Mix(tone, air, far); if ((i + j) % 2 == 0) { k.Face(CityKit.Paint, a, b, d); k.Face(CityKit.Paint, d, b, c); } else { k.Face(CityKit.Paint, a, b, c); k.Face(CityKit.Paint, a, c, d); }
                if (j > 2 && j < 8 && k.Next() < 0.26)
                {
                    double g = (i + 0.5) * Math.PI * 2 / n, x = cx + Math.Cos(g) * 566 * r[i, j], z = cz + Math.Sin(g) * 410 * r[i, j], y = a[1] + 30, yaw = Math.Atan2(cx - x, cz - z) * 180 / Math.PI; k.F = KitFrame.Facing(x, y, z, yaw, false); double wide = k.Between(16, 34);
                    k.Mix("#3a2f2c", air, 0.3); k.Box(CityKit.Paint, -wide, -3, -26, wide, 0, 8); int houses = 2 + k.Pick(3);
                    for (int m = 0; m < houses; m++) { double u = -wide + 4 + m * (wide * 2 - 8) / houses, tall = k.Between(14, 34), w = k.Between(9, 14); k.Mix(k.Pick(2) == 0 ? "#5a3732" : "#4a3a34", air, 0.3); k.Box(CityKit.Paint, u, 0, -24, u + w, tall, -2, "d"); for (double v = 4; v < tall - 4; v += 7) for (double e = u + 2; e < u + w - 2; e += 4) if (k.Next() < 0.4) k.Face("SkyGlow", V(e, v, -1.8), V(e + 2, v, -1.8), V(e + 2, v + 3, -1.8), V(e, v + 3, -1.8)); }
                    k.F = KitFrame.Facing(0, 0, 0, 0, false);
                }
            }
        // bridges from wall to wall, far from every street
        foreach (double[] b in new double[][] { new double[] { 1130, -300, -255, 1130, 345 }, new double[] { 420, -560, 440, 1010, 440 }, new double[] { 330, -640, -345, 930, -345 } })
        {
            bool alongZ = b[0] == b[3]; double y = b[1], from = alongZ ? b[2] : b[0], to = alongZ ? b[4] : b[3], line = alongZ ? b[0] : b[2]; Func<double, double, double, double[]> p = delegate(double u, double v, double w) { return alongZ ? V(line + w, v, u) : V(u, v, line + w); };
            k.Mix("#3a3230", air, 0.34); double[] lo = p(from, y - 5, -7), hi = p(to, y, 7); k.Box(CityKit.Paint, Math.Min(lo[0], hi[0]), lo[1], Math.Min(lo[2], hi[2]), Math.Max(lo[0], hi[0]), hi[1], Math.Max(lo[2], hi[2]));
            for (double u = from; u < to - 20; u += 100) for (int s = 0; s < 8; s++) { double t0 = s / 8.0, t1 = (s + 1) / 8.0, v0 = y - 5 - 46 * Math.Pow(2 * t0 - 1, 2), v1 = y - 5 - 46 * Math.Pow(2 * t1 - 1, 2); k.Bar(CityKit.Paint, p(u + 100 * t0, v0, 0), p(u + 100 * t1, v1, 0), 5); k.Bar(CityKit.Paint, p(u + 100 * t0, v0, 0), p(u + 100 * t0, y - 3, 0), 2.6); }
            for (double u = from + 25; u < to; u += 50) { double[] q = p(u, y + 6, 7); k.Box("SkyGlow", q[0] - 1.2, q[1] - 1.5, q[2] - 1.2, q[0] + 1.2, q[1] + 1.5, q[2] + 1.2); }
        }
    }

    // --- things that only Downtown has -----------------------------------------------------------------------------------

    static bool ThingLow(CityKit k, string name)
    {
        switch (name)
        {
            // Dropgate: the bell that rings before the flip, in its iron gallows over the net
            case "GreatBell":
                foreach (double x in new double[] { -13.6, 13.6 }) foreach (double z in new double[] { -11.6, 11.6 }) { k.Box(Trim2, x - 1.1, 0, z - 1.1, x + 1.1, 1.3, z + 1.1, "d"); k.Bar(Iron2, V(x, 1.2, z), V(x * 0.42, 19, z * 0.3), 1.0); k.Box(Hazard, x - 0.75, 1.3, z - 0.75, x + 0.75, 2.6, z + 0.75, "d"); }
                foreach (double z in new double[] { -3.4, 3.4 }) k.Box(Iron2, -7, 18.4, z - 0.5, 7, 20, z + 0.5); foreach (double x in new double[] { -6, 6 }) k.Box(Iron2, x - 0.5, 18.4, -4, x + 0.5, 20, 4); foreach (double z in new double[] { -7.5, 7.5 }) k.Bar(Rust, V(-9.7, 9.5, z), V(9.7, 9.5, z), 0.5);
                k.Tube(Wood2, V(-6.4, 17.6, 0), V(6.4, 17.6, 0), 0.75, 0.75, 10, true); double[][] bell = { V(1.0, 17.2, 0), V(2.2, 16.4, 0), V(2.7, 14.4, 0), V(3.1, 12.2, 0), V(3.9, 10.6, 0), V(4.5, 9.8, 0) }; for (int i = 0; i + 1 < bell.Length; i++) k.Tube(Copper2, V(0, bell[i + 1][1], 0), V(0, bell[i][1], 0), bell[i + 1][0], bell[i][0], 20, false);
                k.Tube(Copper2, V(0, 17.1, 0), V(0, 17.3, 0), 1.0, 1.0, 14, true); foreach (double v in new double[] { 10.3, 13.0, 15.9 }) k.Tube(CityKit.Brass, V(0, v - 0.12, 0), V(0, v + 0.12, 0), v < 11 ? 4.25 : v < 14 ? 3.05 : 2.5, v < 11 ? 4.15 : v < 14 ? 3.0 : 2.45, 20, true); k.Colour("#2b211c"); k.Tube(CityKit.Paint, V(0, 9.9, 0), V(0, 10.0, 0), 4.2, 4.2, 20, true); k.Bar(Iron2, V(0, 14, 0), V(0, 9.2, 0), 0.3); k.Ball(Iron2, 0, 9.0, 0, 0.8, 0.9, 0.8, 9, 6);
                k.Colour("#c9a05a"); k.Bar(CityKit.Paint, V(5.6, 17.6, 0), V(5.6, 5, 0), 0.14); k.Lantern(-5.2, 17, 0, 1.2, 1.3); return true;
            case "Banner2": Hanging2(k, 0, 0, 0.9, 3.4, 9); return true;
            case "PipeRun": Pipework(k, Rust, 0.9, V(-10, 0, 0), V(10, 0, 0)); Pipework(k, Copper2, 0.45, V(-10, -1.9, 0.5), V(10, -1.9, 0.5)); foreach (double u in new double[] { -7, 0, 7 }) { k.Box(Iron2, u - 0.25, -2.6, -1.4, u + 0.25, 1.3, 0.2); k.Box(Iron2, u - 0.25, -2.7, -1.4, u + 0.25, -2.3, 1.2); } return true;
            case "SteamPipe": Pipework(k, Rust, 0.8, V(0, 0, 0), V(0, 9, 0), V(0, 9, -2.6)); k.Ring(CityKit.Brass, 0, 5, 0.75, 0.95, 0.85, 1.05, 0, 360, 14, 1); for (int i = 0; i < 4; i++) { double g = i * Math.PI / 4; k.Bar(CityKit.Brass, V(-Math.Cos(g) * 0.8, 5 - Math.Sin(g) * 0.8, 0.95), V(Math.Cos(g) * 0.8, 5 + Math.Sin(g) * 0.8, 0.95), 0.1); } return true;
            case "FlyWheel": Gear2(k, Rust, 0, 8, 0, 6.6, 1.1, 22); Gear2(k, Iron2, 8.1, 3.8, 0, 2.6, 1.0, 10); foreach (double u in new double[] { -1, 1 }) { k.Bar(Iron2, V(u * 4, 0, -1.6), V(0, 8, -1.6), 0.7); k.Bar(Iron2, V(u * 4, 0, 1.6), V(0, 8, 1.6), 0.7); } k.Tube(CityKit.Brass, V(0, 8, -2.1), V(0, 8, 2.1), 0.6, 0.6, 10, true); k.Box(Trim2, -6, 0, -2.6, 10.6, 0.8, 2.6, "d"); k.Box(Iron2, 7.6, 0.8, -1.2, 8.6, 3.8, -0.8, "d"); return true;
            case "ScrapHeap": k.Seed(61); for (int i = 0; i < 26; i++) { double g = k.Between(0, 6.28), d = k.Between(0, 2.7), y = Math.Max(0, 2.4 - d) * k.Between(0.4, 0.9), s = k.Between(0.5, 1.4); double c = Math.Cos(g) * d, w = Math.Sin(g) * d; string m = new string[] { Rust, Iron2, Copper2, Sheet }[k.Pick(4)]; if (i % 5 == 0) Gear2(k, m, c, y + 0.9, w, 0.95, 0.3, 9); else if (i % 3 == 0) k.Tube(m, V(c - s, y + 0.2, w), V(c + s, y + 0.9, w + 0.5), 0.24, 0.24, 7, true); else k.Box(m, c - s, y, w - s * 0.4, c + s, y + 0.5, w + s * 0.5); } return true;
            case "StallScrap": case "StallCloth": case "StallLamp":
                k.Box(Wood2, -4, 0, -1.2, 4, 2.6, 0.9, "d"); k.Box(CityKit.Wood, -4.2, 2.6, -1.4, 4.2, 2.85, 1.2); k.Box(Iron2, -4.05, 0.3, 0.9, 4.05, 0.6, 1.0, "b"); foreach (double u in new double[] { -4, 4 }) { k.Bar(CityKit.Wood, V(u, 0, -3.4), V(u, 9.4, -3.4), 0.3); k.Bar(CityKit.Wood, V(u, 0, 1.3), V(u, 8.2, 1.3), 0.3); }
                Patched(k, -4.5, 4.5, 9.5, -3.5, 6.3, 1.7, name == "StallCloth" ? Cream : Wine); k.Lantern(-3.1, 7.4, 1.0, 0.5, 1.0); k.Seed(name.Length * 9 + name[5]);
                if (name == "StallScrap") for (int i = 0; i < 8; i++) { double u = -3.4 + i * 0.95; if (i % 3 == 0) Gear2(k, i % 2 == 0 ? CityKit.Brass : Rust, u, 3.55, -0.1, 0.62, 0.2, 9); else if (i % 3 == 1) k.Tube(Copper2, V(u, 2.85, 0), V(u, 3.7, 0), 0.3, 0.22, 8, true); else k.Box(Iron2, u - 0.35, 2.85, -0.5, u + 0.35, 3.3, 0.4, "d"); }
                else if (name == "StallCloth") for (int i = 0; i < 7; i++) { string[] c = { Wine, Cream, Tarp }; k.Tube(c[i % 3], V(-3.4 + i * 1.1, 3.2, -1.1), V(-3.4 + i * 1.1, 3.2, 0.9), 0.38, 0.38, 9, true); }
                else for (int i = 0; i < 5; i++) { double u = -2.9 + i * 1.45; k.Tube(CityKit.Brass, V(u, 2.85, 0), V(u, 3.1, 0), 0.34, 0.34, 9, true); k.Tube(CityKit.Glow, V(u, 3.1, 0), V(u, 3.75, 0), 0.24, 0.24, 8, true); k.Tube(CityKit.Brass, V(u, 3.75, 0), V(u, 4.0, 0), 0.34, 0.12, 9, true); }
                k.Box(CityKit.Wood, -4, 4.4, -3.4, 4, 4.6, -2.4); for (int i = 0; i < 5; i++) { k.Colour(new string[] { "#7a5c40", "#5c2a30", "#8d7a66" }[i % 3]); k.Box(CityKit.Paint, -3.5 + i * 1.5, 4.6, -3.2, -2.5 + i * 1.5, 5.3 + (i % 2) * 0.4, -2.5, "d"); } return true;
            // cloths and nets hung across a street, 20 wide
            case "Drapes": for (int i = 0; i < 3; i++) { double w = -4 + i * 4; string c = i == 1 ? Tarp : Wine; for (int s = 0; s < 8; s++) { double a = -10 + s * 2.5, y0 = -3.2 * Math.Sin(Math.PI * s / 8.0), y1 = -3.2 * Math.Sin(Math.PI * (s + 1) / 8.0); k.Face(c, V(a, y0, w + 1.5), V(a + 2.5, y1, w + 1.5), V(a + 2.5, y1 + 0.3, w - 1.3), V(a, y0 + 0.3, w - 1.3)); k.Face(c, V(a, y0 + 0.24, w - 1.3), V(a + 2.5, y1 + 0.24, w - 1.3), V(a + 2.5, y1 - 0.06, w + 1.5), V(a, y0 - 0.06, w + 1.5)); } } return true;
            case "BeltDrive": Gear2(k, Iron2, -7, 0, 0, 2.2, 0.9, 14); Gear2(k, Rust, 7, 0, 0, 1.4, 0.9, 10); k.Colour("#3a2a20"); k.Bar(CityKit.Paint, V(-7, 2.4, 0), V(7, 1.55, 0), 0.24); k.Bar(CityKit.Paint, V(-7, -2.4, 0), V(7, -1.55, 0), 0.24); foreach (double u in new double[] { -7, 7 }) k.Bar(Iron2, V(u, 0, -1.4), V(u, 0, 1), 0.4); return true;
            case "Press": k.Box(Iron2, -2, 0, -1.6, 2, 1.6, 1.6, "d"); foreach (double u in new double[] { -1.8, 1.8 }) k.Tube(CityKit.Brass, V(u, 1.6, 0), V(u, 7, 0), 0.3, 0.3, 9, false); k.Box(Rust, -2.4, 6.6, -1.4, 2.4, 8.4, 1.4); k.Tube(Iron2, V(0, 6.6, 0), V(0, 4.2, 0), 0.7, 0.7, 10, false); k.Box(Iron2, -1.4, 3.4, -1.1, 1.4, 4.2, 1.1); k.Box(Hazard, -2.42, 7.0, 1.4, 2.42, 7.7, 1.46, "b"); Gear2(k, Copper2, 0, 9.0, 1.0, 1.4, 0.3, 12); return true;
            case "Belts": for (int i = 0; i < 6; i++) { k.Colour(i % 2 == 0 ? "#4a3322" : "#6b4a30"); k.Ring(CityKit.Paint, -3 + i * 1.2, 5.2 - (i % 2) * 0.5, 0.95, 1.15, -0.25, 0.25, 0, 360, 14, 1.9); } k.Bar(Iron2, V(-4.2, 7.4, 0), V(4.2, 7.4, 0), 0.25); foreach (double u in new double[] { -4.2, 4.2 }) k.Bar(Iron2, V(u, 0, 0), V(u, 7.4, 0), 0.3); return true;
            // the yellow and black of an open shaft, 14 wide, and the lit frames that show how deep it is
            case "HazardEdge": k.Box(Hazard, -7, 0.02, -0.7, 7, 0.07, 0.7, "d"); foreach (double u in new double[] { -7.2, 7.2 }) { k.Box(Hazard, u - 0.35, 0, -0.35, u + 0.35, 9.6, 0.35, "d"); k.Box(CityKit.Glow, u - 0.42, 7.4, -0.42, u + 0.42, 8.4, 0.42); } k.Box(Iron2, -7.6, 9.4, -0.4, 7.6, 10.2, 0.4); return true;
            case "ShaftRing": foreach (double e in new double[] { -6.7, 6.7 }) { k.Box(Iron2, -7, -0.4, e - 0.3, 7, 0.4, e + 0.3); k.Box(Iron2, e - 0.3, -0.4, -7, e + 0.3, 0.4, 7); double i = e * 0.95; k.Box(CityKit.Glow, -6.2, -0.14, i - 0.08, 6.2, 0.14, i + 0.08); k.Box(CityKit.Glow, i - 0.08, -0.14, -6.2, i + 0.08, 0.14, 6.2); } return true;
            // Rust District: the furnace that is never let out, and what is carried to and from it
            case "BlastFurnace":
                k.Box(BrickDark, -11, 0, -11, 11, 9, 11, "d"); k.Box(Trim2, -11.5, 0, -11.5, 11.5, 1.6, 11.5, "d"); k.Box(Iron2, -11.3, 8.6, -11.3, 11.3, 9.6, 11.3); k.Tube(BrickLow, V(0, 9.6, 0), V(0, 26, 0), 10.4, 8.4, 20, false); k.Tube(Rust, V(0, 26, 0), V(0, 44, 0), 8.4, 5.6, 20, false); k.Tube(Iron2, V(0, 44, 0), V(0, 47, 0), 7.0, 7.4, 20, true); k.Tube(Rust, V(0, 47, 0), V(0, 58, 0), 3.6, 3.2, 14, true);
                foreach (double v in new double[] { 14, 20, 26, 32, 38 }) { double r = v <= 26 ? 10.4 - (v - 9.6) * 2 / 16.4 : 8.4 - (v - 26) * 2.8 / 18; k.Tube(Iron2, V(0, v - 0.5, 0), V(0, v + 0.5, 0), r + 0.35, r + 0.3, 20, true); }
                k.Tube(CityKit.Glow, V(0, 47, 0), V(0, 47.3, 0), 6.4, 6.4, 18, true); k.Tube(CityKit.Glow, V(0, 58, 0), V(0, 58.4, 0), 2.8, 2.8, 12, true); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4; k.Bar(Iron2, V(Math.Cos(g) * 7, 47, Math.Sin(g) * 7), V(Math.Cos(g) * 7, 50, Math.Sin(g) * 7), 0.3); } k.Tube(Iron2, V(0, 49.8, 0), V(0, 50.2, 0), 7.3, 7.3, 18, false);
                // the mouth, seen from the street
                k.Face(CityKit.Glow, V(-3, 1.8, 11.06), V(3, 1.8, 11.06), V(3, 6, 11.06), V(2, 7.2, 11.06), V(-2, 7.2, 11.06), V(-3, 6, 11.06)); for (int i = -2; i <= 2; i++) k.Bar(Iron2, V(i * 1.2, 1.6, 11.2), V(i * 1.2, 7.2, 11.2), 0.22); foreach (double u in new double[] { -3.5, 3.5 }) k.Box(Iron2, u - 0.5, 1.6, 11, u + 0.5, 7.6, 11.6); k.Box(Iron2, -4, 7.4, 11, 4, 8.3, 11.8); k.Box(Hazard, -5, 1.6, 11, -4.1, 7.6, 11.1, "b"); k.Box(Hazard, 4.1, 1.6, 11, 5, 7.6, 11.1, "b");
                Pipework(k, Copper2, 1.1, V(11, 5, 4), V(13.4, 5, 4), V(13.4, 34, 4), V(7, 40, 2)); Pipework(k, Rust, 0.8, V(-11, 4, 6), V(-13, 4, 6), V(-13, 30, 6), V(-8, 33, 3)); k.Lantern(-8, 9, 11.8, 1.2, 1.2); k.Lantern(8, 9, 11.8, 1.2, 1.2); return true;
            case "SlagLadle": foreach (double u in new double[] { -3, 3 }) { k.Bar(Iron2, V(u, 0, -1.6), V(u, 7, 0), 0.5); k.Bar(Iron2, V(u, 0, 1.6), V(u, 7, 0), 0.5); } k.Bar(Iron2, V(-3.4, 7, 0), V(3.4, 7, 0), 0.55); k.Tube(Rust, V(0, 1.6, 0), V(0, 4.8, 0), 1.5, 2.1, 14, true); k.Tube(CityKit.Glow, V(0, 4.8, 0), V(0, 4.86, 0), 1.85, 1.85, 14, true); foreach (double u in new double[] { -2.2, 2.2 }) k.Bar(Iron2, V(u, 3.4, 0), V(u * 0.6, 7, 0), 0.24); k.Tube(Iron2, V(0, 3.2, 0), V(0, 3.6, 0), 2.15, 2.2, 14, true); return true;
            case "CoalHeap": k.Seed(83); for (int i = 0; i < 24; i++) { double g = k.Between(0, 6.28), d = k.Between(0, 2.9), y = Math.Max(0, 2.6 - d) * k.Between(0.3, 0.9), s = k.Between(0.5, 1.1); k.Colour(new string[] { "#26211f", "#332c2a", "#1d1a19" }[k.Pick(3)]); double c = Math.Cos(g) * d, w = Math.Sin(g) * d; k.Box(CityKit.Paint, c - s, y, w - s * 0.8, c + s, y + s, w + s * 0.8, "d"); } k.Bar(CityKit.Wood, V(2.4, 0.4, 1.6), V(3.4, 4.6, 2.2), 0.2); return true;
            // Copper Sump: a cistern that empties upwards every other minute
            case "Cistern":
                k.Tube(Trim2, V(0, 0, 0), V(0, 1.2, 0), 9.6, 9.6, 24, true); k.Tube(Copper2, V(0, 1.2, 0), V(0, 7, 0), 8.8, 8.8, 24, false); k.Tube(Iron2, V(0, 6.6, 0), V(0, 7.3, 0), 9.2, 9.2, 24, false); k.Tube(Iron2, V(0, 3.6, 0), V(0, 4.1, 0), 9.0, 9.0, 24, false); k.Colour("#2f5f62"); k.Tube(CityKit.Paint, V(0, 6.3, 0), V(0, 6.5, 0), 8.8, 8.8, 24, true);
                for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4 + 0.39, c = Math.Cos(g), s = Math.Sin(g); k.Bar(Iron2, V(c * 9, 7, s * 9), V(c * 9, 13.4, s * 9), 0.5); k.Bar(Iron2, V(c * 9, 13.4, s * 9), V(0, 17, 0), 0.4); for (int j = 0; j < 6; j++) { double h = g + j * 0.131; k.Ball(CityKit.Brass, Math.Cos(h) * 9.05, 6.95, Math.Sin(h) * 9.05, 0.16, 0.16, 0.16, 5, 3); } }
                k.Tube(Copper2, V(0, 13.2, 0), V(0, 14, 0), 9.3, 9.1, 24, true); k.Tube(Copper2, V(0, 14, 0), V(0, 17.6, 0), 9.1, 2.2, 24, true); k.Tube(CityKit.Brass, V(0, 17.6, 0), V(0, 18.6, 0), 1.2, 0.5, 10, true); k.Tube(Copper2, V(0, 7, 0), V(0, 13.2, 0), 0.9, 0.9, 12, false);
                foreach (int a in new int[] { 0, 1, 2, 3 }) { KitFrame f0 = k.F; k.F = Spun(f0, a * 90); k.Tube(CityKit.Brass, V(0, 4, 8.7), V(0, 4, 9.5), 1.5, 1.5, 16, true); k.Colour("#efe2c4"); k.Tube(CityKit.Paint, V(0, 4, 9.5), V(0, 4, 9.56), 1.25, 1.25, 16, true); k.Colour("#7a2430"); k.Bar(CityKit.Paint, V(0, 4, 9.62), V(0.7 - a * 0.35, 4.8, 9.62), 0.12); k.F = f0; } return true;
            case "GaugeWall": k.Box(Wood2, -4.6, 1.4, -0.4, 4.6, 9.4, 0, "d"); k.Box(Iron2, -4.9, 1.1, -0.5, 4.9, 1.5, 0.3); k.Box(Iron2, -4.9, 9.3, -0.5, 4.9, 9.7, 0.3); for (int i = 0; i < 6; i++) { double u = -3 + (i % 3) * 3, v = i < 3 ? 7.4 : 4.2, r = i == 1 ? 1.35 : 1.05; k.Tube(CityKit.Brass, V(u, v, 0), V(u, v, 0.35), r, r, 14, true); k.Colour("#efe2c4"); k.Tube(CityKit.Paint, V(u, v, 0.35), V(u, v, 0.4), r * 0.82, r * 0.82, 14, true); double g = 0.6 + i * 0.7; k.Colour("#7a2430"); k.Bar(CityKit.Paint, V(u, v, 0.45), V(u + Math.Cos(g) * r * 0.7, v + Math.Sin(g) * r * 0.7, 0.45), 0.09); } Pipework(k, Copper2, 0.22, V(-3, 3, 0.1), V(-3, 2.2, 0.1), V(3, 2.2, 0.1), V(3, 3, 0.1)); return true;
            case "Pump": k.Box(Iron2, -2.2, 0, -1.4, 2.2, 0.9, 1.4, "d"); k.Tube(Copper2, V(-0.9, 0.9, 0), V(-0.9, 5, 0), 0.8, 0.8, 12, true); k.Tube(CityKit.Brass, V(-0.9, 5, 0), V(-0.9, 5.5, 0), 1.0, 0.6, 12, true); k.Bar(Iron2, V(-0.9, 5.4, 0), V(-0.9, 6.8, 0), 0.22); k.Bar(Iron2, V(-2.6, 6.3, 0), V(2.9, 7.4, 0), 0.32); k.Bar(Iron2, V(1.2, 0.9, 0), V(1.2, 7, 0), 0.4); Pipework(k, Copper2, 0.4, V(-0.9, 3.4, 0.7), V(-0.9, 3.4, 2), V(-0.9, 0, 2)); return true;
            // Ropeworks: the long machine that turns three strands into one
            case "RopeWalk":
                foreach (int e in new int[] { -1, 1 }) { double u = e * 15; k.Box(Wood2, u - 1.2, 0, -2.4, u + 1.2, 0.8, 2.4, "d"); foreach (double w in new double[] { -1.9, 1.9 }) k.Bar(CityKit.Wood, V(u, 0.8, w), V(u, 7.4, w), 0.5); k.Bar(CityKit.Wood, V(u, 7.2, -2.3), V(u, 7.2, 2.3), 0.5); KitFrame f0 = k.F; k.F = Spun(Slid(f0, u, 0, 0), 90); Gear2(k, e < 0 ? Rust : Iron2, 0, 4.2, 0, 2.2, 0.5, 16); k.Tube(CityKit.Brass, V(0, 4.2, -0.8), V(0, 4.2, 0.8), 0.35, 0.35, 9, true); k.F = f0; }
                for (int s = 0; s < 3; s++) { double g = s * 2.094; k.Colour(new string[] { "#c9a05a", "#b58a48", "#d8b676" }[s]); k.Bar(CityKit.Paint, V(-14.4, 4.2 + Math.Sin(g) * 1.3, Math.Cos(g) * 1.3), V(4, 4.2, 0), 0.24); } k.Colour("#c9a05a"); k.Bar(CityKit.Paint, V(4, 4.2, 0), V(14.4, 4.2, 0), 0.5); k.Box(CityKit.Wood, 3, 2.6, -1, 5, 5.4, 1, "d"); k.Box(Iron2, 2.6, 0, -1.2, 5.4, 2.6, 1.2, "d"); for (double u = -10; u < 13; u += 7) if (Math.Abs(u - 4) > 2) { k.Bar(CityKit.Wood, V(u, 0, -0.8), V(u, 3.3, 0), 0.25); k.Bar(CityKit.Wood, V(u, 0, 0.8), V(u, 3.3, 0), 0.25); } return true;
            case "RopeDrum": foreach (double u in new double[] { -2.4, 2.4 }) { k.Tube(Rust, V(u - 0.2, 3, 0), V(u + 0.2, 3, 0), 2.8, 2.8, 18, true); k.Bar(Iron2, V(u * 1.25, 0, -1.8), V(u * 1.25, 3, 0), 0.4); k.Bar(Iron2, V(u * 1.25, 0, 1.8), V(u * 1.25, 3, 0), 0.4); } for (int i = 0; i < 6; i++) { k.Colour(i % 2 == 0 ? "#c9a05a" : "#b58a48"); double a = -2.2 + i * 0.735; k.Tube(CityKit.Paint, V(a, 3, 0), V(a + 0.73, 3, 0), 2.1, 2.1, 16, false); } k.Tube(Iron2, V(-3.4, 3, 0), V(3.4, 3, 0), 0.35, 0.35, 9, true); return true;
            case "Winch": k.Box(Iron2, -2.2, 0, -1.4, 2.2, 0.6, 1.4, "d"); foreach (double u in new double[] { -1.7, 1.7 }) k.Box(Iron2, u - 0.2, 0.6, -0.9, u + 0.2, 4, 0.9); k.Colour("#b58a48"); k.Tube(CityKit.Paint, V(-1.5, 3, 0), V(1.5, 3, 0), 0.85, 0.85, 12, false); k.Tube(CityKit.Brass, V(-2.4, 3, 0), V(2.6, 3, 0), 0.2, 0.2, 8, true); k.Bar(Iron2, V(2.5, 3, 0), V(2.5, 4.5, 0.6), 0.22); k.Bar(CityKit.Wood, V(2.4, 4.5, 0.6), V(3.5, 4.5, 0.6), 0.32); { KitFrame f0 = k.F; k.F = Spun(Slid(f0, -2.1, 0, 0), 90); Gear2(k, Rust, 0, 3, 0, 1.3, 0.24, 12); k.F = f0; } return true;
            case "NetRack": foreach (double u in new double[] { -4, 4 }) { k.Bar(CityKit.Wood, V(u, 0, -0.9), V(u, 8.6, 0), 0.35); k.Bar(CityKit.Wood, V(u, 0, 0.9), V(u, 8.6, 0), 0.35); } k.Bar(CityKit.Wood, V(-4.4, 8.6, 0), V(4.4, 8.6, 0), 0.35); k.Colour("#c9a05a"); for (int i = -4; i <= 4; i++) { k.Bar(CityKit.Paint, V(i * 0.9, 8.4, 0.15), V(i * 0.9 + 0.5, 1.6, 0.5), 0.1); k.Bar(CityKit.Paint, V(i * 0.9, 8.4, 0.2), V(i * 0.9 - 0.5, 1.6, 0.5), 0.1); } for (int j = 1; j < 6; j++) k.Bar(CityKit.Paint, V(-3.8, 8.4 - j * 1.2, 0.2 + j * 0.06), V(3.8, 8.4 - j * 1.2, 0.2 + j * 0.06), 0.1); return true;
            // Black Rail: a train that arrived once, and everything that still waits for it (REF-006 C, REF-002 C)
            case "Track": for (double u = -21; u <= 21; u += 3) k.Box(Wood2, u - 0.55, 0, -3.8, u + 0.55, 0.28, 3.8, "d"); foreach (double w in new double[] { -2.4, 2.4 }) { k.Box(Iron2, -22, 0.2, w - 0.4, 22, 0.32, w + 0.4, "d"); k.Box(Iron2, -22, 0.3, w - 0.16, 22, 0.75, w + 0.16, "d"); } return true;
            case "Locomotive":
                Bogies(k, 11, new double[] { -7.6, -3.6, 1.6, 5.6 }); k.Box(Iron2, -11, 2.4, -3.3, 11, 3.6, 3.3); k.Box(SheetWine, 0, 3.6, -2.7, 9.4, 7.6, 2.7, "d"); k.Tube(SheetWine, V(0, 7.2, 0), V(9.4, 7.2, 0), 2.3, 2.3, 14, true); foreach (double u in new double[] { 0.4, 3.4, 6.4, 9.2 }) k.Tube(Iron2, V(u - 0.2, 7.2, 0), V(u + 0.2, 7.2, 0), 2.42, 2.42, 14, true);
                k.Tube(Iron2, V(9.3, 6.4, 0), V(10.5, 6.4, 0), 1.75, 1.6, 16, true); k.Tube(CityKit.Glow, V(10.5, 6.4, 0), V(10.62, 6.4, 0), 1.35, 1.35, 16, true); foreach (double w in new double[] { -2.4, 2.4 }) { k.Box(Iron2, 9.6, 3.9, w - 0.5, 10.6, 5.1, w + 0.5); k.Box(CityKit.Glow, 10.6, 4.1, w - 0.36, 10.68, 4.9, w + 0.36); }
                k.Box(SheetWine, -9.6, 3.6, -3.1, 0, 7.4, 3.1, "d"); foreach (double u in new double[] { -9.4, -5, -0.3 }) foreach (double w in new double[] { -2.9, 2.9 }) k.Box(Iron2, u - 0.25, 7.4, w - 0.25, u + 0.25, 10.8, w + 0.25); k.Box(CityKit.Glow, -9.2, 7.5, -2.6, -0.4, 10.6, 2.6, "d"); foreach (double w in new double[] { -2.75, 2.75 }) k.Box(Iron2, -9.4, 8.9, w - 0.12, -0.3, 9.15, w + 0.12); k.Box(Iron2, -10.4, 10.8, -3.6, 0.8, 11.5, 3.6); k.Tube(Rust, V(-9.8, 11.4, 0), V(0.2, 11.4, 0), 1.9, 1.9, 12, true); k.Tube(CityKit.Brass, V(-5, 13, 0), V(-5, 14, 0), 0.9, 0.9, 12, true); k.Tube(CityKit.Glow, V(-5, 14, 0), V(-5, 14.9, 0), 0.75, 0.75, 12, false); k.Tube(Iron2, V(-5, 14.9, 0), V(-5, 15.6, 0), 1.1, 0.2, 12, true);
                k.Tube(Iron2, V(6.8, 9.3, 0), V(6.8, 12.4, 0), 0.55, 0.8, 12, true); k.Tube(CityKit.Brass, V(3.4, 9.3, 0), V(3.4, 10.4, 0), 0.6, 0.35, 10, true); for (int i = -3; i <= 3; i++) k.Bar(Iron2, V(10.8, 3.2, i * 0.8), V(12.8, 0.6, i * 1.05), 0.28); k.Bar(Iron2, V(12.8, 0.6, -3.3), V(12.8, 0.6, 3.3), 0.34); Pipework(k, Copper2, 0.22, V(9, 5.6, 2.9), V(1, 5.6, 2.9), V(1, 3.8, 2.9)); Pipework(k, Copper2, 0.22, V(9, 5.6, -2.9), V(1, 5.6, -2.9), V(1, 3.8, -2.9));
                foreach (double w in new double[] { -3.12, 3.12 }) { k.Box(CityKit.Brass, -8.6, 5, w - 0.05, -1, 5.3, w + 0.05); k.Box(Hazard, 9.42, 2.5, w - 0.8 * Math.Sign(w) - 0.8, 9.6, 3.6, w - 0.8 * Math.Sign(w) + 0.8); } return true;
            // the freight of GT-B01-WORLD-01 C: closed wine wagons with the box in the ring, on a trestle over the chasm; only seen
            case "FreightSiding": Siding(k); return true;
            case "FingerBoard": k.Tube(Iron2, V(0, 0, 0), V(0, 0.8, 0), 0.7, 0.5, 10, true); k.Tube(Iron2, V(0, 0.8, 0), V(0, 11.4, 0), 0.26, 0.26, 10, true); k.Ball(CityKit.Brass, 0, 11.7, 0, 0.42, 0.42, 0.42, 10, 7);
                foreach (double v in new double[] { 9.8, 7.9, 6 }) { k.Colour("#14181a"); k.Box(CityKit.Paint, -4.2, v - 0.8, -0.2, 4.2, v + 0.8, 0.2); foreach (double w in new double[] { -0.24, 0.24 }) { foreach (double e in new double[] { -0.74, 0.74 }) k.Bar(CityKit.Brass, V(-4.2, v + e, w), V(4.2, v + e, w), 0.12); foreach (double u in new double[] { -4.14, 4.14 }) k.Bar(CityKit.Brass, V(u, v - 0.74, w), V(u, v + 0.74, w), 0.12); } } return true;
            case "WagonCage": Bogies(k, 7, new double[] { -4.6, 4.6 }); k.Box(Iron2, -7, 2.4, -3.2, 7, 3.3, 3.2); k.Box(SheetWine, -7, 3.3, -3.2, 7, 4.6, -2.9); k.Box(SheetWine, -7, 3.3, 2.9, 7, 4.6, 3.2); foreach (double u in new double[] { -6.7, -2.3, 2.3, 6.7 }) foreach (double w in new double[] { -3, 3 }) k.Box(Iron2, u - 0.22, 3.3, w - 0.22, u + 0.22, 10.2, w + 0.22); foreach (double w in new double[] { -3, 3 }) { k.Box(Iron2, -7, 10, w - 0.25, 7, 10.5, w + 0.25); for (int i = 0; i < 9; i++) { double u = -6.4 + i * 1.6; k.Bar(Iron2, V(u - 0.8, 4.6, w), V(u + 0.8, 10, w), 0.1); k.Bar(Iron2, V(u + 0.8, 4.6, w), V(u - 0.8, 10, w), 0.1); } }
                foreach (double u in new double[] { -6.7, 0, 6.7 }) k.Box(Iron2, u - 0.2, 10, -3, u + 0.2, 10.4, 3); foreach (double[] b in new double[][] { new double[] { -5, -1, 2.2, 3.4 }, new double[] { -1.4, 0.8, 2.6, 2.6 }, new double[] { 3.2, -0.6, 2.4, 4 }, new double[] { 5.4, 1.4, 1.2, 2.4 } }) k.Box(Wood2, b[0] - b[2] / 2, 3.3, b[1] - 1.4, b[0] + b[2] / 2, 3.3 + b[3], b[1] + 1.4, "d"); return true;
            case "WagonFlat": Bogies(k, 7, new double[] { -4.6, 4.6 }); k.Box(Iron2, -7, 2.4, -3.2, 7, 3.3, 3.2); k.Box(Rust, -7, 3.3, -3.2, 7, 4.4, -2.9); k.Box(Rust, -7, 3.3, 2.9, 7, 4.4, 3.2); foreach (double[] b in new double[][] { new double[] { -4, 0, 5, 4.2 }, new double[] { 2.6, 0, 6.4, 3 } }) { k.Box(Tarp, b[0] - b[2] / 2, 3.3, -2.6, b[0] + b[2] / 2, 3.3 + b[3], 2.6, "d"); k.Box(Wood2, b[0] - b[2] / 2 - 0.05, 3.3, -0.12, b[0] + b[2] / 2 + 0.05, 3.36 + b[3], 0.12, "d"); k.Box(Wood2, b[0] - 0.12, 3.3, -2.65, b[0] + 0.12, 3.36 + b[3], 2.65, "d"); } return true;
            case "Signal": k.Box(Iron2, -0.9, 0, -0.9, 0.9, 0.7, 0.9, "d"); k.Tube(Iron2, V(0, 0.7, 0), V(0, 15, 0), 0.32, 0.24, 9, true); foreach (double v in new double[] { 13.6, 10.4 }) { k.Colour(v > 12 ? "#8e2a34" : "#c9a55a"); k.Bar(CityKit.Paint, V(0, v, 0.4), V(4.2, v + (v > 12 ? 0 : -1.6), 0.4), 0.7); k.Colour("#efe2c4"); k.Bar(CityKit.Paint, V(3, v + (v > 12 ? 0 : -1.14), 0.46), V(3.5, v + (v > 12 ? 0 : -1.33), 0.46), 0.74); k.Tube(CityKit.Brass, V(-0.8, v, 0.1), V(-0.8, v, 0.9), 0.55, 0.55, 12, true); k.Tube(CityKit.Glow, V(-0.8, v, 0.9), V(-0.8, v, 0.96), 0.4, 0.4, 12, true); } for (double v = 1.4; v < 9.6; v += 1.1) k.Bar(Iron2, V(-0.5, v, -0.36), V(0.5, v, -0.36), 0.1); return true;
            case "WaterTower": foreach (double u in new double[] { -4, 4 }) foreach (double w in new double[] { -4, 4 }) { k.Bar(Iron2, V(u * 1.15, 0, w * 1.15), V(u * 0.9, 13, w * 0.9), 0.6); k.Bar(Iron2, V(u * 1.1, 1.2, w * 1.1), V(-u * 0.95, 11.6, w * 0.95), 0.2); k.Bar(Iron2, V(u * 1.1, 1.2, w * 1.1), V(u * 0.95, 11.6, -w * 0.95), 0.2); } k.Box(Iron2, -5.4, 12.8, -5.4, 5.4, 13.6, 5.4); k.Tube(Rust, V(0, 13.6, 0), V(0, 22, 0), 4.9, 4.9, 20, false); foreach (double v in new double[] { 14.2, 17.8, 21.6 }) k.Tube(Iron2, V(0, v - 0.2, 0), V(0, v + 0.2, 0), 5.05, 5.05, 20, true); k.Tube(Iron2, V(0, 22, 0), V(0, 24.6, 0), 5.3, 0.8, 20, true); Pipework(k, Copper2, 0.45, V(4.4, 14.6, 0), V(7, 14.6, 0), V(7, 9.6, 0)); k.Tube(Wine, V(7, 9.8, 0), V(7, 6.8, 0), 0.42, 0.36, 9, false); return true;
            case "RailCrane": k.Box(Iron2, -2.8, 0, -2.8, 2.8, 1.4, 2.8, "d"); foreach (double u in new double[] { -1.6, 1.6 }) foreach (double w in new double[] { -1.6, 1.6 }) k.Bar(Iron2, V(u, 1.4, w), V(u * 0.7, 22, w * 0.7), 0.42); for (int i = 0; i < 6; i++) { double v = 1.6 + i * 3.4, r = 1.6 - i * 0.08, r1 = r - 0.08; foreach (double s in new double[] { -1, 1 }) { k.Bar(Iron2, V(-r, v, r * s), V(r1, v + 3.4, r1 * s), 0.18); k.Bar(Iron2, V(r * s, v, r), V(r1 * s, v + 3.4, -r1), 0.18); } }
                k.Box(SheetWine, -1.9, 17, -1.9, 1.9, 20.6, 1.9); k.Box(CityKit.Glow, -1.2, 18.2, 1.9, 1.2, 19.8, 1.96); foreach (double w in new double[] { -1, 1 }) { k.Bar(Iron2, V(-5, 22.4, w), V(17, 25, w * 0.5), 0.36); k.Bar(Iron2, V(-1, 21, w), V(12, 24, w * 0.5), 0.26); } for (int i = 0; i < 7; i++) k.Bar(Iron2, V(-3 + i * 2.8, 22.6 + i * 0.33, -0.9 + i * 0.06), V(-0.2 + i * 2.8, 22.9 + i * 0.33, 0.9 - i * 0.06), 0.15); k.Box(Rust, -7, 20.4, -1.7, -4, 23.4, 1.7); k.Bar(Iron2, V(16.4, 24.8, 0), V(16.4, 13, 0), 0.14); k.Bar(Iron2, V(16.4, 13, 0), V(14.6, 10.6, 0), 0.12); k.Bar(Iron2, V(16.4, 13, 0), V(18.2, 10.6, 0), 0.12); k.Box(Wood2, 14.2, 7.2, -2, 18.6, 10.6, 2); k.Box(Iron2, 14.1, 7.1, -0.2, 18.7, 10.7, 0.2); return true;
            case "Truss": foreach (double e in new double[] { -1, 1 }) { k.Box(Iron2, -0.8, -8, e * 21 - 0.8, 0.8, 27, e * 21 + 0.8); k.Bar(Iron2, V(0, 18, e * 21), V(0, 27, e * 12), 0.6); k.Lantern(0, 14, e * 21 - e * 1.4, 1.1, 1.0); } k.Box(Iron2, -0.8, 26, -21.8, 0.8, 27.4, 21.8); k.Box(Iron2, -0.6, 30.6, -14, 0.6, 31.6, 14); for (int i = 0; i < 7; i++) { double w = -14 + i * 4; k.Bar(Iron2, V(0, 27, w), V(0, 31, w + 4), 0.32); k.Bar(Iron2, V(0, 31, w), V(0, 27, w + 4), 0.32); } k.Bar(Iron2, V(0, 27, -20), V(0, 31, -14), 0.5); k.Bar(Iron2, V(0, 27, 20), V(0, 31, 14), 0.5); return true;
            case "VaultDoor": k.Box(BrickDark, -19, 0, -4, 19, 23, -1, "bd"); k.Box(Trim2, -19.4, 22.4, -4, 19.4, 24, -0.4); k.Ring(Iron2, 0, 10.6, 9, 11, -1, 0.6, 0, 360, 32, 1); k.Tube(Rust, V(0, 10.6, -1), V(0, 10.6, 0.3), 9, 9, 32, true); k.Tube(Iron2, V(0, 10.6, 0.3), V(0, 10.6, 0.8), 6.6, 6.2, 28, true); k.Tube(SheetWine, V(0, 10.6, 0.8), V(0, 10.6, 1.1), 4.6, 4.4, 24, true);
                for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6, c = Math.Cos(g), s = Math.Sin(g); k.Tube(CityKit.Brass, V(c * 7.8, 10.6 + s * 7.8, 0.3), V(c * 7.8, 10.6 + s * 7.8, 1.0), 0.5, 0.42, 9, true); k.Bar(Iron2, V(c * 8.4, 10.6 + s * 8.4, 0.5), V(c * 10.4, 10.6 + s * 10.4, 0.5), 0.6); } for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3; k.Bar(CityKit.Brass, V(0, 10.6, 1.9), V(Math.Cos(g) * 3.2, 10.6 + Math.Sin(g) * 3.2, 1.9), 0.3); } k.Ring(CityKit.Brass, 0, 10.6, 3, 3.4, 1.7, 2.1, 0, 360, 24, 1); k.Tube(CityKit.Brass, V(0, 10.6, 1.1), V(0, 10.6, 2.3), 0.6, 0.6, 12, true); foreach (double v in new double[] { 5, 10.6, 16.2 }) k.Box(Iron2, -13, v - 0.9, -1, -9.6, v + 0.9, 0.9); foreach (double u in new double[] { -15.6, 15.6 }) k.Lantern(u, 14, 0.4, 1.3, 1.2); k.Box(Hazard, -11, 0, -0.98, 11, 0.7, -0.2, "d"); return true;
            case "Safe": k.Box(Iron2, -1.9, 0, -1.7, 1.9, 0.5, 1.7, "d"); k.Box(SheetWine, -1.8, 0.5, -1.6, 1.8, 4.6, 1.5); k.Box(Iron2, -1.95, 4.4, -1.75, 1.95, 4.8, 1.65); k.Box(Iron2, -1.4, 0.9, 1.5, 1.4, 4.1, 1.75); k.Tube(CityKit.Brass, V(0.4, 2.7, 1.75), V(0.4, 2.7, 2.1), 0.45, 0.45, 12, true); k.Bar(CityKit.Brass, V(-0.8, 2.2, 1.9), V(-0.8, 3.2, 1.9), 0.18); return true;
            // The Hollows: lamps with names, a bell that is still sand, and letters nobody got (REF-003 A and C, REF-002 A)
            case "LanternTree":
                k.Box(Trim2, -3, 0, -3, 3, 0.7, 3, "d"); k.Box(Trim2, -2.1, 0.7, -2.1, 2.1, 1.4, 2.1); k.Tube(Iron2, V(0, 1.4, 0), V(0, 21, 0), 0.62, 0.36, 12, true); foreach (double v in new double[] { 2.2, 10.6, 14.6, 18.2 }) k.Tube(CityKit.Brass, V(0, v - 0.25, 0), V(0, v + 0.25, 0), 0.85, 0.85, 12, true);
                foreach (double[] ring in new double[][] { new double[] { 13.4, 6.2, 6, 0 }, new double[] { 17.2, 4.4, 4, 45 }, new double[] { 20.4, 2.6, 2, 0 } }) for (int i = 0; i < ring[2]; i++) { double g = ring[3] * Math.PI / 180 + i * Math.PI * 2 / ring[2], c = Math.Cos(g), s = Math.Sin(g), v = ring[0], r = ring[1]; k.Bar(Iron2, V(0, v - 2.4, 0), V(c * r * 0.6, v - 0.5, s * r * 0.6), 0.24); k.Bar(Iron2, V(c * r * 0.6, v - 0.5, s * r * 0.6), V(c * r, v, s * r), 0.24); k.Lantern(c * r, v, s * r, 0.7, 1.15); }
                for (int i = 0; i < 6; i++) { double g = (i + 0.5) * Math.PI / 3; k.Colour(i % 2 == 0 ? "#d9c9a6" : "#8e2a34"); k.Bar(CityKit.Paint, V(Math.Cos(g) * 1.1, 6.6 + i * 0.35, Math.Sin(g) * 1.1), V(Math.Cos(g) * 1.1, 5.4 + i * 0.35, Math.Sin(g) * 1.1), 0.5); } return true;
            case "Waterfall":
                for (int i = 0; i < 9; i++) { double u = -8 + i * 2, w = (i % 3) * 0.5; k.Colour(i % 3 == 0 ? "#86a3a8" : i % 3 == 1 ? "#a9c0c1" : "#6f8b92"); k.Box(CityKit.Paint, u, -70, w - 0.3, u + 1.8, 34 - (i % 2) * 1.4, w + 0.3); } k.Colour("#d3dedc"); for (int i = 0; i < 7; i++) { double u = -7.4 + i * 2.4; k.Box(CityKit.Paint, u, -66 + i % 3 * 9, 1.4, u + 0.5, 22 - i % 4 * 8, 1.7); }
                k.Box(Rock, -11, 32, -9, 11, 40, 0.6); k.Box(RockDark, -13, 26, -9, -8.4, 36, 1.4); k.Box(RockDark, 8.4, 24, -9, 13, 36, 1.4); return true;
            case "Crucible": foreach (double u in new double[] { -4.4, 4.4 }) { foreach (double w in new double[] { -2.4, 2.4 }) k.Bar(Iron2, V(u, 0, w), V(u, 7.4, 0), 0.5); k.Box(Iron2, u - 0.6, 0, -2.8, u + 0.6, 0.5, 2.8, "d"); k.Tube(Rust, V(u - 0.5, 7.2, 0), V(u + 0.5, 7.2, 0), 0.8, 0.8, 12, true); }
                k.Bar(Iron2, V(-4.4, 7.2, 0), V(4.4, 7.2, 0), 0.5); k.Tube(Iron2, V(0, 3, 0), V(0, 8, 0), 2.5, 3.3, 18, false); k.Tube(Iron2, V(0, 2.8, 0), V(0, 3, 0), 2.5, 2.5, 18, true); foreach (double v in new double[] { 4.2, 7.4 }) k.Tube(Rust, V(0, v - 0.2, 0), V(0, v + 0.2, 0), v < 5 ? 2.82 : 3.32, v < 5 ? 2.88 : 3.38, 18, false); k.Tube(CityKit.Glow, V(0, 7.3, 0), V(0, 7.4, 0), 3.1, 3.1, 18, true); k.Box(Iron2, -0.8, 7.2, 2.9, 0.8, 8, 4.2); k.Tube(CityKit.Brass, V(5.2, 7.2, 0), V(5.5, 7.2, 0), 1.6, 1.6, 14, true); return true;
            case "BellMould":
                k.Box(BrickDark, -7, 0, -7, 7, 1.4, 7, "d"); k.Tube(Rust, V(0, 1.4, 0), V(0, 7.6, 0), 5.8, 5.4, 22, true); foreach (double v in new double[] { 2, 4.6, 7.2 }) k.Tube(Iron2, V(0, v - 0.25, 0), V(0, v + 0.25, 0), 6.05, 6.0, 22, true); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4; k.Bar(Iron2, V(Math.Cos(g) * 6.1, 1.4, Math.Sin(g) * 6.1), V(Math.Cos(g) * 5.8, 7.8, Math.Sin(g) * 5.8), 0.4); }
                double[][] cast = { V(4.6, 7.6, 0), V(4.0, 9.0, 0), V(3.2, 11.4, 0), V(2.8, 14, 0), V(2.2, 16, 0), V(0.9, 16.8, 0) }; for (int i = 0; i + 1 < cast.Length; i++) k.Tube(Copper2, V(0, cast[i][1], 0), V(0, cast[i + 1][1], 0), cast[i][0], cast[i + 1][0], 22, false); k.Tube(CityKit.Glow, V(0, 7.62, 0), V(0, 7.7, 0), 5.2, 5.2, 22, true); k.Tube(Copper2, V(0, 16.8, 0), V(0, 18, 0), 0.7, 0.9, 12, true); foreach (double v in new double[] { 9.4, 13.2 }) k.Tube(CityKit.Brass, V(0, v - 0.12, 0), V(0, v + 0.12, 0), v < 10 ? 4.0 : 3.05, v < 10 ? 3.95 : 3.0, 22, true);
                foreach (double u in new double[] { -7.6, 7.6 }) { foreach (double w in new double[] { -5, 5 }) k.Box(Wood2, u - 0.35, 0, w - 0.35, u + 0.35, 20.4, w + 0.35, "d"); k.Box(Wood2, u - 0.45, 19.6, -6, u + 0.45, 20.6, 6); k.Bar(Wood2, V(u, 3, -5), V(u, 17, 5), 0.4); } k.Box(Iron2, -8.4, 20.4, -0.6, 8.4, 21.6, 0.6); k.Bar(Iron2, V(0, 20.4, 0), V(0, 18, 0), 0.24); return true;
            case "MailShelf":
                k.Box(Wood2, -6.2, 0, -1.3, 6.2, 0.6, 1.3, "d"); k.Box(Wood2, -6.2, 9, -1.3, 6.2, 9.6, 1.3); k.Box(Wood2, -6.2, 0.6, -1.3, 6.2, 9, -1.0); for (int i = 0; i <= 7; i++) { double u = -6.2 + i * 1.72; k.Box(Wood2, u, 0.6, -1.0, u + 0.34, 9, 1.2); } for (int j = 1; j < 6; j++) k.Box(Wood2, -6, 0.6 + j * 1.4 - 0.1, -1.0, 6, 0.6 + j * 1.4 + 0.1, 1.15);
                for (int i = 0; i < 7; i++) for (int j = 0; j < 6; j++) { int n = (i * 7 + j * 5 + i * j) % 6; if (n == 0) continue; double u = -5.7 + i * 1.72, v = 0.72 + j * 1.4; k.Colour(n == 1 ? "#b98f5a" : n == 2 ? "#8e2a34" : "#dccba4"); k.Box(CityKit.Paint, u, v, -0.7, u + 0.2 * n, v + 0.95, 0.9 - n * 0.06, "d"); } return true;
            case "LetterPile":
                for (int i = 0; i < 26; i++) { double g = i * 2.4, r = 3.0 * Math.Sqrt((26 - i) / 26.0) * (0.4 + 0.6 * ((i * 7) % 10) / 10.0), u = Math.Cos(g) * r, w = Math.Sin(g) * r, v = i * 0.075; k.Colour(i % 5 == 0 ? "#b98f5a" : i % 7 == 0 ? "#c9b48a" : "#e2d3af"); KitFrame f0 = k.F; k.F = Slid(f0, u, v, w); k.F = Spun(k.F, i * 47 % 360); k.Box(CityKit.Paint, -1.0, 0, -0.65, 1.0, 0.16, 0.65); k.Colour("#8e2a34"); k.Box(CityKit.Paint, -0.18, 0.16, -0.18, 0.18, 0.2, 0.18, "d"); k.F = f0; } return true;
            case "Puddle": k.Colour("#5a6a72"); k.Tube(CityKit.Paint, V(0, 0.01, 0), V(0, 0.04, 0), 2.2, 2.1, 14, true); k.Colour("#7d8d92"); k.Tube(CityKit.Paint, V(0.3, 0.04, 0.2), V(0.3, 0.05, 0.2), 1.3, 1.2, 12, true); return true;
        }
        return false;
    }
}

// The equipment of Downtown: the same places on the body as the pieces above, out of dark iron, copper and wine canvas, with
// the patches and bolts left in sight (REF-K01 for the silhouettes, REF-004 and REF-007 D for the finish).
public static partial class OldUptown
{
    static string[] Colours() { return new string[] { Teal, TealWorn, TealDark, Gold, GoldLight, GoldDark, Leather, LeatherEdge, LeatherDark, Thread, Canvas, CanvasDark, Steel, SteelLight, SteelDark, Ivory }; }
    static readonly string[] LowPalette = { "#4a4340", "#8a6a55", "#2c2826", "#a5663a", "#d79a63", "#6b3f25", "#4a2c26", "#7a4a36", "#2c1a17", "#c9a27a", "#6e2832", "#4d1c24", "#6f6966", "#a39c96", "#3b3735", "#e2cfa4" };
    static void Palette(string[] p)
    {
        Teal = p[0]; TealWorn = p[1]; TealDark = p[2]; Gold = p[3]; GoldLight = p[4]; GoldDark = p[5]; Leather = p[6]; LeatherEdge = p[7]; LeatherDark = p[8]; Thread = p[9]; Canvas = p[10]; CanvasDark = p[11]; Steel = p[12]; SteelLight = p[13]; SteelDark = p[14]; Ivory = p[15];
    }

    // A piece of sheet screwed over a hole.
    static void Patch(CityKit k, double u, double v, double w, double wide, double high)
    {
        Block(k, "#7a4a34", "#a9704f", u - wide / 2, v - high / 2, w, u + wide / 2, v + high / 2, w + 0.03); foreach (int a in new int[] { -1, 1 }) foreach (int b in new int[] { -1, 1 }) Screw(k, u + a * wide * 0.36, v + b * high * 0.32, w + 0.03, 0.02);
    }

    static bool DrawLowEquipment(CityKit k, string name)
    {
        string[] bright = Colours(); // read here: the fields of the other files are not set yet when this one starts
        Palette(LowPalette);
        try
        {
            switch (name)
            {
                case "GearScrapDial": Controller(k, false); Patch(k, 0.2, -0.3, 0.7, 0.2, 0.12); k.Colour(Coil); k.Tube(P, V(-0.3, 0.4, 0.66), V(0.3, 0.4, 0.66), 0.045, 0.045, 7, true); return true;
                case "GearDualCoil": Controller(k, true); k.Colour(Coil); for (int i = 0; i < 5; i++) k.Tube(P, V(-0.38, -0.32 + i * 0.12, 0.72), V(-0.38, -0.26 + i * 0.12, 0.72), 0.085, 0.07, 9, true); return true;
                case "GearRivetline": Linekeeper(k); k.F = KitFrame.Facing(0, 0, 0, 180, false); for (int i = 0; i < 5; i++) { double u = -0.9 + i * 0.45; Screw(k, u, 0.19, 0.62, 0.028); Screw(k, u, -0.19, 0.62, 0.028); } return true;
                case "GearShockCrate": Cradle(k); return true;
                case "GearRailHarness": Freight(k); return true;
                case "GearRailPack": FreightPack(k); return true;
                // A weight on a chain where the other side carries a sphere of cloud.
                case "GearTether": Windrunner(k); k.F = KitFrame.Facing(0, 0, 0, 180, false); k.Colour(Steel); for (int i = 0; i < 6; i++) k.Bar(P, V(0.4, -0.42 - i * 0.07, 0.72), V(0.4, -0.47 - i * 0.07, 0.72), i % 2 == 0 ? 0.05 : 0.075); k.Colour(Gold); k.Tube(P, V(0.4, -1.12, 0.72), V(0.4, -0.86, 0.72), 0.02, 0.11, 8, true); return true;
                case "GearTetherRings": WindrunnerRings(k); return true;
            }
            return false;
        }
        finally { Palette(bright); }
    }
}

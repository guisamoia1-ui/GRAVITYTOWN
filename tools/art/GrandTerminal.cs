// GrandTerminal: the Grand Dispatch Terminal, the first thing a courier of UPtown sees (GT-B01-WORLD-01 A, HUD-03, FLOW-02 A).
// It stands south of the first street: three platforms and the trains on the left of who arrives, the parcel belt in the middle,
// the iron stairs on the right, the clock tower at the far end, and a glass vault over it all. Everything under the glass is
// safe ground. Names that start with "Hall" are drawn at the origin and placed many times; "Terminal..." are drawn where they are.
//   x east, z south, y up. Hall: x -46..48, z 22..130. Gallery at y 22. Vault: springs at y 46, crown at y 82.
// Details also follow REF-001 D (sorting machine), REF-006 C (steam engine), REF-U01 and the UPtown films (enamel, brass, bulbs).
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    const string Gilt = "HallBrass", Coachwork = "HallTeal", Green = "HallGreen", Dark = "HallDark", Oxblood = "HallWine", Ashlar = "Ashlar", Trim = "HallTrim", Band = "HallBand", Slab = "HallSlab", Clear = "HallGlass", Card = "Cardboard";
    const double Gallery = 22, Spring = 46, VaultA = 47, VaultB = 36, HallWest = -46, HallEast = 48, HallSouth = 130, Rows = 24;

    static bool Terminal(CityKit k, string name)
    {
        switch (name)
        {
            case "TerminalFloor": TerminalFloor(k); return true;
            case "TerminalGate": TerminalGate(k); return true;
            case "TerminalFront": TerminalFront(k); return true;
            case "TerminalHouse": DispatchHouse(k); return true;
            case "TerminalEnd": TerminalEnd(k); return true;
            case "TerminalTower": TerminalTower(k); return true;
            case "TerminalStair": TerminalStair(k); return true;
            case "TerminalBelt": TerminalBelt(k); return true;
            case "TerminalCounter": TerminalCounter(k); return true;
            case "TerminalBridge": TerminalBridge(k); return true;
            case "TerminalLife": TerminalLife(k); return true;
            case "TerminalBase": TerminalBase(k); return true;
            case "HallColumn": HallColumn(k, 78); return true;
            case "HallColumnSide": HallColumn(k, 63); return true;
            case "HallColumnGate": HallColumn(k, 69.4); return true; // placed at 0.62: the slim columns of the canopy in the street
            case "HallColumnLow": HallColumn(k, 20.4); return true;
            case "HallRib": HallRib(k); return true;
            case "HallVault": HallVault(k); return true;
            case "HallLunette": HallLunette(k); return true;
            case "HallWall": HallWall(k, false); return true;
            case "HallWallDoor": HallWall(k, true); return true;
            case "HallArch": HallArch(k); return true;
            case "HallGalleryEast": GalleryEast(k, 0); return true;
            case "HallGalleryEastBridge": GalleryEast(k, 8); return true;
            case "HallGalleryWest": GalleryWest(k, 0, 0); return true;
            case "HallGalleryWestStair": GalleryWest(k, 6, 14); return true;
            case "HallGalleryWestBridge": GalleryWest(k, 0, 8); return true;
            case "HallGalleryEnd": GalleryEnd(k); return true;
            case "HallLoco": Loco(k); return true;
            case "HallCoach": Coach(k); return true;
            case "HallPlaque": Plaque(k, 9, 4.6); return true;
            case "HallPlaqueSmall": Plaque(k, 7, 2.6); return true;
            case "HallParcel": Parcel(k, 0, 0, 0, 1.9, 1.5, 1.6, 0); return true;
            case "HallParcelTall": Parcel(k, 0, 0, 0, 1.4, 2.0, 1.4, 0); return true;
            case "HallCrate": Crate(k, 0, 0, 0, 1.0, 0); return true;
            case "HallVaultRail": VaultRail(k); return true;
            case "HallPorterA": Porter(k, 0); return true;
            case "HallPorterB": Porter(k, 1); return true;
            case "HallPorterC": Porter(k, 2); return true;
            case "HallPorterD": Porter(k, 3); return true;
            case "HallPorterE": Porter(k, 4); return true;
            case "HallCarousel": Carousel(k); return true;
        }
        return false;
    }

    // --- helpers ----------------------------------------------------------------------------------------------------

    // Both sides of a flat ring that is seen from both.
    static void RingBoth(CityKit k, string m, double cu, double cv, double inner, double outer, double half, double from, double to, int steps, double squash)
    {
        k.Ring(m, cu, cv, inner, outer, -half, half, from, to, steps, squash);
        KitFrame f = k.F; k.F = new KitFrame(f.O[0], f.O[1], f.O[2], f.U, f.Turn(V(0, 0, -1)));
        k.Ring(m, -cu, cv, inner, outer, half - 0.01, half, 180 - to, 180 - from, steps, squash); k.F = f;
    }

    static void Rivets(CityKit k, double u0, double u1, double v, double w, int count)
    {
        bool before = k.Small; k.Small = true;
        for (int i = 0; i < count; i++) k.Ball(Gilt, count == 1 ? (u0 + u1) / 2 : u0 + (u1 - u0) * i / (count - 1), v, w, 0.13, 0.13, 0.09, 5, 4);
        k.Small = before;
    }

    static void RivetsUp(CityKit k, double u, double v0, double v1, double w, int count)
    {
        bool before = k.Small; k.Small = true;
        for (int i = 0; i < count; i++) k.Ball(Gilt, u, v0 + (v1 - v0) * i / Math.Max(1, count - 1), w, 0.13, 0.13, 0.09, 5, 4);
        k.Small = before;
    }

    // A thin raised frame.
    static void Frame(CityKit k, string m, double u0, double v0, double u1, double v1, double w, double wide, double deep)
    {
        k.Box(m, u0, v0, w, u1, v0 + wide, w + deep, "b"); k.Box(m, u0, v1 - wide, w, u1, v1, w + deep, "b");
        k.Box(m, u0, v0 + wide, w, u0 + wide, v1 - wide, w + deep, "bdt"); k.Box(m, u1 - wide, v0 + wide, w, u1, v1 - wide, w + deep, "bdt");
    }

    // Iron balustrade with a brass hand rail, seen from both sides.
    static void Balustrade(CityKit k, double u0, double u1, double v, double w)
    {
        int posts = Math.Max(1, (int)Math.Round((u1 - u0) / 4)), pickets = Math.Max(1, (int)Math.Round((u1 - u0) / 0.8));
        for (int i = 0; i <= posts; i++)
        {
            double u = u0 + (u1 - u0) * i / posts; k.Box(Green, u - 0.2, v, w - 0.2, u + 0.2, v + 3.3, w + 0.2, "d"); k.Ball(Gilt, u, v + 3.6, w, 0.3, 0.32, 0.3, 8, 5);
            k.Box(Gilt, u - 0.28, v + 0.5, w - 0.28, u + 0.28, v + 0.68, w + 0.28);
        }
        for (int i = 0; i < pickets; i++) { double u = u0 + (u1 - u0) * (i + 0.5) / pickets; k.Box(Green, u - 0.05, v + 0.4, w - 0.05, u + 0.05, v + 2.9, w + 0.05, "dt"); }
        k.Box(Green, u0, v + 0.3, w - 0.09, u1, v + 0.46, w + 0.09, "lr"); k.Box(Green, u0, v + 2.35, w - 0.08, u1, v + 2.47, w + 0.08, "lr");
        k.Tube(Gilt, V(u0, v + 3.05, w), V(u1, v + 3.05, w), 0.19, 0.19, 8, false);
    }

    // The couriers' banner: cloth on a brass rod with a winged gear.
    static void Standard(CityKit k, double u, double v, double w, double wide, double tall, string cloth)
    {
        double h = wide / 2; k.Tube(Gilt, V(u - h - 0.4, v, w), V(u + h + 0.4, v, w), 0.13, 0.13, 8, true); foreach (double s in new double[] { -1, 1 }) k.Ball(Gilt, u + s * (h + 0.45), v, w, 0.24, 0.24, 0.24, 7, 5);
        foreach (double s in new double[] { 1, -1 })
        {
            double f = w + s * 0.03; k.Colour(cloth);
            double[][] edge = { V(u - s * h, v - tall, f), V(u, v - tall - h * 0.8, f), V(u + s * h, v - tall, f), V(u + s * h, v, f), V(u - s * h, v, f) }; k.Face(CityKit.Paint, edge);
            k.Colour("#c9a14f"); double g = f + s * 0.02, t = wide * 0.05;
            k.Face(CityKit.Paint, V(u - s * h, v - tall + t, g), V(u - s * h, v - tall, g), V(u, v - tall - h * 0.8, g), V(u, v - tall - h * 0.8 + t * 1.4, g)); k.Face(CityKit.Paint, V(u, v - tall - h * 0.8 + t * 1.4, g), V(u, v - tall - h * 0.8, g), V(u + s * h, v - tall, g), V(u + s * h, v - tall + t, g));
            k.Face(CityKit.Paint, V(u - s * h, v - t * 2.4, g), V(u + s * h, v - t * 2.4, g), V(u + s * h, v - t * 1.4, g), V(u - s * h, v - t * 1.4, g));
        }
        double c = v - tall * 0.52, r = wide * 0.17;
        KitFrame before = k.F; double[] at = before.Point(V(u, c, w)); k.F = new KitFrame(at[0], at[1], at[2], before.U, before.W);
        RingBoth(k, Gilt, 0, 0, r * 0.45, r, 0.1, 0, 360, 14, 1); for (int i = 0; i < 8; i++) { double a = i * Math.PI / 4; k.Bar(Gilt, V(Math.Cos(a) * r * 0.9, Math.Sin(a) * r * 0.9, 0), V(Math.Cos(a) * r * 1.28, Math.Sin(a) * r * 1.28, 0), 0.17); }
        foreach (double s in new double[] { -1, 1 }) for (int i = 0; i < 3; i++) k.Bar(Gilt, V(s * r * 1.15, r * (0.4 - i * 0.42), 0), V(s * (h * 0.86 - i * h * 0.12), r * (1.15 - i * 0.5), 0), 0.15);
        k.F = before;
    }

    static void Parcel(CityKit k, double x, double y, double z, double wide, double high, double deep, double yaw)
    {
        KitFrame before = k.F; double[] at = before.Point(V(x, y, z)); double a = yaw * Math.PI / 180; k.F = new KitFrame(at[0], at[1], at[2], before.U, before.Turn(V(Math.Sin(a), 0, Math.Cos(a))));
        double u = wide / 2, w = deep / 2; k.Box(Card, -u, 0, -w, u, high, w, "d"); k.Colour("#8a4a2c");
        k.Box(CityKit.Paint, -0.09, 0, -w - 0.03, 0.09, high + 0.03, w + 0.03, "d"); k.Box(CityKit.Paint, -u - 0.03, 0, -0.09, u + 0.03, high + 0.03, 0.09, "d");
        k.Colour("#efe3c6"); k.Face(CityKit.Paint, V(u * 0.2, high * 0.42, w + 0.04), V(u * 0.86, high * 0.42, w + 0.04), V(u * 0.86, high * 0.82, w + 0.04), V(u * 0.2, high * 0.82, w + 0.04));
        k.Face(CityKit.Paint, V(-u * 0.2, high * 0.42, -w - 0.04), V(-u * 0.86, high * 0.42, -w - 0.04), V(-u * 0.86, high * 0.82, -w - 0.04), V(-u * 0.2, high * 0.82, -w - 0.04)); k.F = before;
    }

    // --- iron -------------------------------------------------------------------------------------------------------

    // A square iron column: stone foot, four corner bars around a core, brass collars, and at the gallery a capital.
    static void HallColumn(CityKit k, double high)
    {
        const double s = 1.2; k.Box(Trim, -2.1, 0, -2.1, 2.1, 1.1, 2.1, "d"); k.Box(Green, -1.75, 1.1, -1.75, 1.75, 3.3, 1.75, "d"); k.Box(Gilt, -1.9, 3.3, -1.9, 1.9, 3.6, 1.9);
        k.Box(Dark, -0.78, 3.6, -0.78, 0.78, high, 0.78, "dt"); foreach (double u in new double[] { -s, s - 0.5 }) foreach (double w in new double[] { -s, s - 0.5 }) k.Box(Green, u, 3.6, w, u + 0.5, high, w + 0.5, "dt");
        KitFrame f = k.F; List<double> bands = new List<double> { 8.6, 13.8, 19.2 }; for (double v = 28; v < high - 6; v += 9) bands.Add(v);
        foreach (double v in bands) { k.Box(Green, -s - 0.08, v, -s - 0.08, s + 0.08, v + 0.9, s + 0.08); k.Box(Gilt, -s - 0.16, v + 0.34, -s - 0.16, s + 0.16, v + 0.56, s + 0.16); }
        for (int side = 0; side < 4; side++)
        {
            k.F = KitFrame.Facing(0, 0, 0, side * 90, false);
            Frame(k, Gilt, -1.35, 1.45, 1.35, 2.95, 1.75, 0.1, 0.06); k.Box(Gilt, -0.12, 4.2, 0.78, 0.12, 8.2, 0.9, "bdt"); k.Box(Gilt, -0.12, 9.9, 0.78, 0.12, 13.4, 0.9, "bdt"); k.Box(Gilt, -0.12, 15.1, 0.78, 0.12, 18.8, 0.9, "bdt");
            foreach (double u in new double[] { -0.95, 0.95 }) RivetsUp(k, u, 4.4, 18.6, s, 9);
            if (high > 24) for (double v = 23; v + 5 < high - 6; v += 4.5) { k.Bar(Green, V(-0.8, v, 0.95), V(0.8, v + 4.5, 0.95), 0.16); k.Bar(Green, V(0.8, v, 0.95), V(-0.8, v + 4.5, 0.95), 0.16); }
        }
        k.F = f;
        if (high < 24) { k.Box(Gilt, -1.5, high - 1.1, -1.5, 1.5, high - 0.8, 1.5); k.Box(Green, -1.8, high - 0.8, -1.8, 1.8, high, 1.8); return; }
        // the capital under the gallery, and the brackets that spread under the roof
        k.Box(Gilt, -1.5, 20.6, -1.5, 1.5, 20.9, 1.5); k.Box(Green, -1.7, 20.9, -1.7, 1.7, 21.9, 1.7); k.Box(Gilt, -1.85, 21.9, -1.85, 1.85, 22.15, 1.85);
        for (int side = 0; side < 2; side++)
        {
            k.F = KitFrame.Facing(0, 0, 0, side * 90, false); double r = 7;
            foreach (double e in new double[] { -1, 1 })
            {
                RingBoth(k, Green, e * (s + r), high - r, r - 0.7, r, 0.35, e > 0 ? 90 : 0, e > 0 ? 180 : 90, 8, 1); RingBoth(k, Gilt, e * (s + 2.1), high - 2.1, 0.75, 1.05, 0.3, 0, 360, 12, 1);
                k.Bar(Green, V(e * s, high - 0.4, 0), V(e * (s + r), high - 0.4, 0), 0.7);
            }
        }
        k.F = f; foreach (double e in new double[] { -1, 1 }) // lanterns on both sides, along the platform
        {
            k.Bar(Dark, V(0, 15.6, e * s), V(0, 15.6, e * 3.4), 0.2); k.Bar(Dark, V(0, 14.0, e * s), V(0, 15.5, e * 2.7), 0.14); k.Lantern(0, 15.6, e * 3.2, 0.35, 1.35);
        }
    }

    static double[] Vault(double t, double less) { double a = Math.PI * t; return V(-Math.Cos(a) * (VaultA - less), Math.Sin(a) * (VaultB - less), 0); }

    // One truss of the roof, in the plane w = 0 around the middle of its springing line.
    static void HallRib(CityKit k)
    {
        const int n = 26; const double deep = 3.4;
        for (int i = 0; i < n; i++)
        {
            double t = (double)i / n, q = (double)(i + 1) / n; double[] a = Vault(t, 0.6), b = Vault(q, 0.6), c = Vault(t, deep), d = Vault(q, deep);
            foreach (double w in new double[] { -0.42, 0.42 }) { k.Bar(Green, V(a[0], a[1], w), V(b[0], b[1], w), 0.62); k.Bar(Green, V(c[0], c[1], w), V(d[0], d[1], w), 0.62); }
            k.Bar(Dark, V(c[0], c[1], 0), V(b[0], b[1], 0), 0.3); k.Bar(Dark, V(a[0], a[1], 0), V(d[0], d[1], 0), 0.3); if (i > 0) k.Bar(Green, a, c, 0.42);
        }
        for (int i = 1; i < n; i += 2) { double[] c = Vault((double)i / n, deep); foreach (double w in new double[] { -1, 1 }) { double[] p = V(c[0], c[1], w * 0.62), q = V(c[0], c[1], w * 0.86); k.Tube(Gilt, p, q, 0.62, 0.5, 10, true); } }
        foreach (double e in new double[] { -1, 1 }) { k.Box(Green, e * 45 - 1.9, -2.6, -1.5, e * 45 + 1.9, 0, 1.5); k.Box(Gilt, e * 45 - 2.05, -0.5, -1.65, e * 45 + 2.05, -0.2, 1.65); }
    }

    // The glass between two trusses: purlins along the hall, thin bars across.
    static void HallVault(CityKit k)
    {
        const int n = 14; const double length = Rows;
        for (int i = 0; i <= n; i++) { double[] a = Vault((double)i / n, 0); k.Bar(Green, V(a[0], a[1], 0), V(a[0], a[1], length), i % 2 == 0 ? 0.62 : 0.4); }
        for (int i = 0; i < n; i++)
        {
            double[] a = Vault((double)i / n, 0), b = Vault((double)(i + 1) / n, 0); GlassRoof(k, Clear, V(a[0], a[1], length), V(b[0], b[1], length), V(b[0], b[1], 0), V(a[0], a[1], 0));
            for (int j = 1; j < 6; j++) { double w = length * j / 6; k.Bar(Green, V(a[0], a[1], w), V(b[0], b[1], w), 0.15); }
        }
        // the ridge: a raised lantern that lets the smoke out
        double top = VaultB; foreach (double e in new double[] { -1, 1 }) { k.Box(Green, e * 3.6 - 0.2, top - 0.9, 0, e * 3.6 + 0.2, top + 1.3, length, "d"); }
        k.Face("RoofMetal", V(-4.4, top + 1.2, length), V(0, top + 2.6, length), V(0, top + 2.6, 0), V(-4.4, top + 1.2, 0)); k.Face("RoofMetal", V(0, top + 2.6, length), V(4.4, top + 1.2, length), V(4.4, top + 1.2, 0), V(0, top + 2.6, 0));
        k.Face("RoofMetal", V(-4.4, top + 1.15, 0), V(0, top + 2.5, 0), V(0, top + 2.5, length), V(-4.4, top + 1.15, length)); k.Face("RoofMetal", V(0, top + 2.5, 0), V(4.4, top + 1.15, 0), V(4.4, top + 1.15, length), V(0, top + 2.5, length));
        k.Tube(Gilt, V(0, top + 2.6, 0), V(0, top + 2.6, length), 0.22, 0.22, 6, false);
    }

    static void GlassRoof(CityKit k, string glass, double[] a, double[] b, double[] c, double[] d) { k.Face(glass, a, b, c, d); k.Face(glass, d, c, b, a); }

    // The half round window that closes the vault at both ends.
    static void HallLunette(CityKit k)
    {
        const int n = 18; double[] o = V(0, 0, 0);
        for (int i = 0; i < n; i++) { double[] a = Vault((double)i / n, 1.4), b = Vault((double)(i + 1) / n, 1.4); k.Face(Clear, o, b, a); k.Face(Clear, o, a, b); }
        foreach (double p in new double[] { 0.36, 0.68 }) for (int i = 0; i < n; i++) { double[] a = Vault((double)i / n, 0), b = Vault((double)(i + 1) / n, 0); k.Bar(Green, V(a[0] * p, a[1] * p, 0), V(b[0] * p, b[1] * p, 0), 0.55); }
        for (int i = 1; i < n; i++) { double[] a = Vault((double)i / n, 1.4); double from = i % 2 == 0 ? 0.36 : 0.68; k.Bar(Green, V(a[0] * from, a[1] * from, 0), a, i % 2 == 0 ? 0.5 : 0.26); }
        for (int i = 1; i < 9; i++) { double[] a = Vault(i / 9.0, 0); k.Bar(Gilt, V(0, 0.6, 0), V(a[0] * 0.36, a[1] * 0.36, 0), 0.3); }
        RingBoth(k, Gilt, 0, 0, 3.2, 4.0, 0.5, 0, 180, 16, 1); k.Box(Green, -47, -1.2, -0.7, 47, 0.2, 0.7); k.Box(Gilt, -47, -0.55, -0.8, 47, -0.3, 0.8);
    }

    // --- stone ------------------------------------------------------------------------------------------------------

    // A bay of the long walls, 24 studs, drawn from inside; the outside is plain. A pier stands on its first edge.
    static void HallWall(CityKit k, bool door)
    {
        const double wide = Rows; List<Opening> holes = new List<Opening>(); Opening window = new Opening(5.4, 18.6, 25.5, 42.6, 6.6); holes.Add(window); if (door) holes.Add(new Opening(7.5, 16.5, 0, 13.5, 4.5));
        k.Wall(Ashlar, 0, 0, wide, Spring, 0, holes); foreach (Opening o in holes) k.Reveal(Trim, o, 0, 1.7, true);
        KitFrame f = k.F; double[] at = f.Point(V(wide, 0, -1.7)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.Turn(V(0, 0, -1))); List<Opening> back = new List<Opening>(); foreach (Opening o in holes) back.Add(new Opening(wide - o.U1, wide - o.U0, o.V0, o.V1, o.Rise));
        k.Wall(Ashlar, 0, -2, wide, Spring, 0, back); foreach (Opening o in back) RingBothArch(k, o); k.Box(Trim, 0, Spring - 1.4, 0, wide, Spring, 0.8, "b"); k.Box(Trim, -1.6, -2, 0, 1.6, Spring - 1.4, 1.1, "bd"); k.F = f;
        // glazing
        double g = -0.95; GlazedArch(k, window, g, 6);
        foreach (Opening o in holes) { RingBothArch(k, o); }
        // below the gallery: three blind arches with a warm lamp each, or the way out
        if (!door) foreach (double u in new double[] { 6.2, 17.8 })
            {
                Opening o = new Opening(u - 3.4, u + 3.4, 3.4, 14.6, 3.4); k.Ring(Trim, u, o.Spring, 3.4, 4.0, 0, 0.3, 0, 180, 12, 1); k.Box(Trim, o.U0 - 0.6, 3.4, 0, o.U0, o.Spring, 0.3, "b"); k.Box(Trim, o.U1, 3.4, 0, o.U1 + 0.6, o.Spring, 0.3, "b");
                k.Picture("WindowLit_" + "ABC"[k.Pick(3)], V(o.U0, 3.4, 0.05), V(o.U1, 3.4, 0.05), V(o.U1, o.Spring, 0.05), V(o.U0, o.Spring, 0.05)); double[][] fan = new double[13][]; for (int i = 0; i < 13; i++) { double a = Math.PI * i / 12; fan[i] = V(u + Math.Cos(a) * 3.4, o.Spring + Math.Sin(a) * 3.4, 0.05); } k.Colour("#f1cf93"); k.Face("SkyGlow", fan);
                for (int i = -1; i <= 1; i++) k.Box(Green, u + i * 1.7 - 0.09, 3.4, 0.05, u + i * 1.7 + 0.09, i == 0 ? 14.6 : o.Spring + 2.9, 0.22, "b"); foreach (double v in new double[] { 6, 8.6, 11.2 }) k.Box(Green, o.U0, v - 0.09, 0.05, o.U1, v + 0.09, 0.2, "b"); k.Box(Trim, o.U0 - 0.8, 2.9, 0, o.U1 + 0.8, 3.4, 0.7, "b");
            }
        else { k.Box(Gilt, 6.4, 14.6, 0, 17.6, 14.8, 0.4, "b"); foreach (double u in new double[] { 5.6, 18.4 }) { k.Bar(Dark, V(u, 11.5, 0), V(u, 11.5, 1.6), 0.2); k.Lantern(u, 11.5, 1.5, 0.3, 1.3); } }
        k.Box(Trim, 0, 0, 0, door ? 7.0 : wide, 2.2, 0.55, "bd"); if (door) k.Box(Trim, 17.0, 0, 0, wide, 2.2, 0.55, "bd");
        // pier, cornice
        foreach (double u in new double[] { 0, wide }) { double e = u == 0 ? 0 : -1.7; k.Box(Ashlar, u + e, 0, 0, u + e + 1.7, Spring - 3, 1.0, "bdt"); k.Box(Trim, u + e - (u == 0 ? 0 : 0.25), 0, 0, u + e + 1.7 + (u == 0 ? 0.25 : 0), 3, 1.35, "bd"); k.Box(Trim, u + e - (u == 0 ? 0 : 0.25), Spring - 3, 0, u + e + 1.7 + (u == 0 ? 0.25 : 0), Spring - 1.8, 1.4, "b"); }
        k.Box(Trim, 0, 24.0, 0, wide, 24.7, 0.45, "b"); k.Box(Trim, 0, Spring - 1.8, 0, wide, Spring - 0.8, 0.9, "b"); k.Box(Trim, 0, Spring - 0.8, 0, wide, Spring, 1.5, "b"); for (int i = 0; i < 12; i++) k.Box(Trim, i * 2 + 0.7, Spring - 2.6, 0, i * 2 + 1.3, Spring - 1.8, 0.8, "bt");
    }

    // The same wall with a great open arch below the gallery: the way to Station Square (D-ART-04).
    static void HallArch(CityKit k)
    {
        const double wide = Rows; List<Opening> holes = new List<Opening>(); Opening window = new Opening(5.4, 18.6, 25.5, 42.6, 6.6), arch = new Opening(3, 21, 0, 18.4, 9); holes.Add(window); holes.Add(arch); k.Wall(Ashlar, 0, 0, wide, Spring, 0, holes); foreach (Opening o in holes) k.Reveal(Trim, o, 0, 1.7, true);
        KitFrame f = k.F; double[] at = f.Point(V(wide, 0, -1.7)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.Turn(V(0, 0, -1))); List<Opening> back = new List<Opening>(); foreach (Opening o in holes) back.Add(new Opening(wide - o.U1, wide - o.U0, o.V0, o.V1, o.Rise)); k.Wall(Ashlar, 0, -2, wide, Spring, 0, back); foreach (Opening o in back) RingBothArch(k, o); k.Box(Trim, 0, Spring - 1.4, 0, wide, Spring, 0.8, "b"); k.Box(Trim, -1.6, -2, 0, 1.6, Spring - 1.4, 1.1, "bd"); k.Box(Trim, 0, 20.4, 0, wide, 21.6, 0.7, "b"); k.F = f;
        GlazedArch(k, window, -0.95, 6); foreach (Opening o in holes) RingBothArch(k, o); foreach (double u in new double[] { 1.5, 22.5 }) { k.Bar(Dark, V(u, 10.5, 0), V(u, 10.5, 1.6), 0.2); k.Lantern(u, 10.5, 1.5, 0.3, 1.3); } foreach (double a in new double[] { 0, 21.2 }) k.Box(Trim, a, 0, 0, a + 2.8, 2.2, 0.55, "bd");
        foreach (double u in new double[] { 0, wide }) { double e = u == 0 ? 0 : -1.7; k.Box(Ashlar, u + e, 0, 0, u + e + 1.7, Spring - 3, 1.0, "bdt"); k.Box(Trim, u + e, 0, 0, u + e + 1.7, 3, 1.35, "bd"); k.Box(Trim, u + e, Spring - 3, 0, u + e + 1.7, Spring - 1.8, 1.4, "b"); } k.Box(Trim, 0, 24.0, 0, wide, 24.7, 0.45, "b"); k.Box(Trim, 0, Spring - 1.8, 0, wide, Spring - 0.8, 0.9, "b"); k.Box(Trim, 0, Spring - 0.8, 0, wide, Spring, 1.5, "b"); for (int i = 0; i < 12; i++) k.Box(Trim, i * 2 + 0.7, Spring - 2.6, 0, i * 2 + 1.3, Spring - 1.8, 0.8, "bt");
    }

    static void RingBothArch(CityKit k, Opening o)
    {
        double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; k.Ring(Trim, c, o.Spring, r, r + 0.75, -0.02, 0.3, 0, 180, 14, o.Rise / r); k.Box(Trim, c - 0.5, o.V1 - 0.2, 0, c + 0.5, o.V1 + 1.5, 0.55, "b");
        k.Box(Trim, o.U0 - 0.75, o.V0, 0, o.U0, o.Spring, 0.3, "b"); k.Box(Trim, o.U1, o.V0, 0, o.U1 + 0.75, o.Spring, 0.3, "b"); if (o.V0 > 0.1) k.Box(Trim, o.U0 - 1.1, o.V0 - 0.6, 0, o.U1 + 1.1, o.V0, 0.75, "b");
    }

    // Iron tracery with clear glass in an arched hole.
    static void GlazedArch(CityKit k, Opening o, double w, int columns)
    {
        double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; List<double[]> edge = new List<double[]>(); edge.Add(V(o.U0, o.V0, w)); edge.Add(V(o.U1, o.V0, w)); for (int i = 0; i <= 12; i++) { double a = Math.PI * i / 12; edge.Add(V(c + Math.Cos(a) * r, o.Spring + Math.Sin(a) * o.Rise, w)); }
        double[][] pane = edge.ToArray(); k.Face(Clear, pane); Array.Reverse(pane); k.Face(Clear, pane);
        for (int i = 0; i <= columns; i++) { double u = o.U0 + (o.U1 - o.U0) * i / columns, top = o.Spring + o.Rise * Math.Sqrt(Math.Max(0, 1 - (u - c) * (u - c) / (r * r))); double t = i % 3 == 0 ? 0.2 : 0.1; if (top > o.V0 + 0.1) k.Box(Green, u - t, o.V0, w - 0.18, u + t, top, w + 0.18, "dt"); }
        for (double v = o.V0; v < o.Spring + 0.1; v += (o.Spring - o.V0) / 3) k.Box(Green, o.U0, v - 0.12, w - 0.16, o.U1, v + 0.12, w + 0.16, "lr");
        KitFrame f = k.F; double[] at = f.Point(V(c, o.Spring, w)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.W); RingBoth(k, Green, 0, 0, r - 0.35, r, 0.2, 0, 180, 14, o.Rise / r); RingBoth(k, Green, 0, 0, r * 0.5, r * 0.5 + 0.22, 0.14, 0, 180, 10, o.Rise / r); k.F = f;
    }

    // --- galleries --------------------------------------------------------------------------------------------------

    // An arched iron plate between two columns; u 0..wide, its top is the floor of the gallery.
    static void Arcade(CityKit k, double wide, double low)
    {
        double e = 1.3; Opening o = new Opening(e, wide - e, low - 0.01, Gallery - 2.4, Math.Min((wide - 2 * e) / 2 * 0.72, Gallery - 2.4 - low)); List<Opening> one = new List<Opening>(); one.Add(o);
        foreach (double s in new double[] { 1, -1 })
        {
            KitFrame f = k.F; if (s < 0) { double[] at = f.Point(V(wide, 0, 0)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.Turn(V(0, 0, -1))); }
            k.Wall(Green, e, low, wide - e, Gallery - 1.6, 0.22, one); double c = wide / 2, r = c - e; k.Ring(Gilt, c, o.Spring, r - 0.18, r + 0.12, 0.05, 0.36, 0, 180, 18, o.Rise / r);
            foreach (double u in new double[] { e + 1.5, wide - e - 1.5 }) { k.Ring(Gilt, u, Gallery - 3.3, 0.62, 0.88, 0.2, 0.36, 0, 360, 12, 1); } k.Box(Gilt, e, Gallery - 1.75, 0.2, wide - e, Gallery - 1.55, 0.42, "b"); k.F = f;
        }
    }

    static void GalleryFloor(CityKit k, double x0, double z0, double x1, double z1)
    {
        k.Box(Green, x0, Gallery - 1.6, z0, x1, Gallery - 0.1, z1); Flat(k, Slab, x0, z0, x1, z1, Gallery + 0.02); for (double z = z0 + 3; z < z1; z += 6) k.Box(Dark, x0 + 0.4, Gallery - 2.3, z - 0.3, x1 - 0.4, Gallery - 1.6, z + 0.3, "t");
        foreach (double x in new double[] { x0, x1 }) { k.Box(Gilt, x - 0.1, Gallery - 0.45, z0, x + 0.1, Gallery - 0.15, z1); }
    }

    // One bay over the platforms: x 0..34.5 (from the columns to the east wall), z 0..24.
    static void GalleryEast(CityKit k, double open)
    {
        const double wide = 34.5; GalleryFloor(k, 0, 0, wide, Rows);
        k.F = KitFrame.Facing(0, 0, 0, -90, false); Arcade(k, Rows, 11.5); World(k); k.F = KitFrame.Facing(0.1, 0, 0, -90, false); Balustrade(k, open == 0 ? 0.6 : open + 0.2, Rows - 0.6, Gallery, 0); World(k);
        k.Seed(911); foreach (double z in new double[] { 5, 12, 19 }) { if (z < open + 2) continue; k.Box(CityKit.Wood, 0.7, Gallery, z - 1.9, 2.1, Gallery + 1.6, z + 1.9, "d"); k.Box(Gilt, 0.62, Gallery + 1.3, z - 2, 2.2, Gallery + 1.5, z + 2); for (int i = 0; i < 4; i++) k.Bush(1.4, Gallery + 1.5, z - 1.4 + i * 0.95, 0.85, i % 2 == 0 ? "#f1e6d2" : null); }
        k.F = KitFrame.Facing(0, 0, 0, -90, false); foreach (double u in new double[] { 3.2, 9.6, 13.4, 20.4 }) k.Ivy(u, Gallery - 0.2, 0.5, k.Between(2.5, 6.5), 1.4); World(k);
        foreach (double x in new double[] { 8.0, 18.5, 29.0 }) k.Lantern(x, Gallery - 1.7, 12, 0.6, 1.3);
    }

    // The north face of that gallery, over the engine: one arch for each track. x 0..34.5.
    static void GalleryEnd(CityKit k)
    {
        k.F = KitFrame.Facing(14.6, 0, 0, 180, false); Arcade(k, 14.6, 12.5); k.F = KitFrame.Facing(34.5, 0, 0, 180, false); Arcade(k, 14, 12.5); k.F = KitFrame.Facing(20.5, 0, 0, 180, false); Arcade(k, 5.9, 15);
        World(k); k.F = KitFrame.Facing(34.4, 0, 0, 180, false); Balustrade(k, 0.6, 33.9, Gallery, 0); World(k); k.Seed(917);
        foreach (double x in new double[] { 4, 10, 25, 31 }) { k.Box(CityKit.Wood, x - 1.9, Gallery, 0.6, x + 1.9, Gallery + 1.6, 2.0, "d"); k.Box(Gilt, x - 2, Gallery + 1.3, 0.5, x + 2, Gallery + 1.5, 2.1); for (int i = 0; i < 4; i++) k.Bush(x - 1.4 + i * 0.95, Gallery + 1.5, 1.3, 0.9, i % 2 == 1 ? "#e9a6b4" : null); }
        k.F = KitFrame.Facing(34.5, 0, 0, 180, false); foreach (double u in new double[] { 3, 8, 12.4, 19, 24, 31 }) k.Ivy(u, Gallery - 0.2, 0.5, k.Between(2.5, 7.5), 1.5); World(k);
        Standard(k, 17.3, Gallery - 0.6, -0.6, 3.6, 8.5, "#1d4f4c");
    }

    // One bay along the west wall: x 0..8, z 0..24; open to the east.
    static void GalleryWest(CityKit k, double from, double to)
    {
        const double wide = 8; GalleryFloor(k, 0, 0, wide, Rows);
        k.F = KitFrame.Facing(wide, 0, Rows, 90, false); Arcade(k, Rows, 11.5); if (to == 0) Balustrade(k, 0.6, Rows - 0.6, Gallery, 0); else { Balustrade(k, 0.6, Rows - to - 0.2, Gallery, 0); if (from > 0) Balustrade(k, Rows - from + 0.2, Rows - 0.6, Gallery, 0); } k.Seed(923); foreach (double u in new double[] { 2.8, 8.4, 15.4, 21 }) k.Ivy(u, Gallery - 0.2, 0.5, k.Between(2, 5.5), 1.3); World(k);
        foreach (double z in new double[] { 6, 18 }) { k.Lantern(4, Gallery - 1.7, z, 0.5, 1.2); if (z < to) continue; k.Box(CityKit.Wood, wide - 2, Gallery, z - 1.9, wide - 0.6, Gallery + 1.6, z + 1.9, "d"); for (int i = 0; i < 4; i++) k.Bush(wide - 1.3, Gallery + 1.5, z - 1.4 + i * 0.95, 0.85, i % 2 == 0 ? "#e9a6b4" : null); }
    }

    // The arched footbridge before the clock tower, from gallery to gallery.
    static void TerminalBridge(CityKit k)
    {
        const double x0 = -38, x1 = 13.5, z0 = 106, z1 = 114; GalleryFloor(k, x0, z0, x1, z1); double half = (x1 - x0) / 2, c = (x0 + x1) / 2;
        foreach (double z in new double[] { z0, z1 })
        {
            k.F = KitFrame.Facing(c, 0, z, z == z0 ? 180 : 0, false); const int n = 14; Func<int, double[]> at = delegate(int i) { double t = 2.0 * i / n - 1; return V(t * half, Gallery - 2.2 - 8.5 * t * t, 0); };
            for (int i = 0; i < n; i++) { double[] a = at(i), b = at(i + 1); k.Bar(Green, a, b, 0.9); k.Bar(Gilt, V(a[0], a[1] - 0.5, 0), V(b[0], b[1] - 0.5, 0), 0.22); if (i > 0) k.Bar(Green, a, V(a[0], Gallery - 1.5, 0), 0.36); if (i < n / 2) k.Bar(Dark, V(a[0], Gallery - 1.6, 0), b, 0.2); else k.Bar(Dark, a, V(b[0], Gallery - 1.6, 0), 0.2); }
            Balustrade(k, -half + 0.4, half - 0.4, Gallery, -0.2); foreach (double u in new double[] { -14, 0, 14 }) { k.Lantern(u, Gallery - 2.2 - 8.5 * u * u / half / half - 0.4, 0, 0.4, 1.2); }
        }
        World(k);
    }

    // The iron stairs from the hall to the west gallery: x -12 (floor) to -38 (gallery), z 40..48.
    static void TerminalStair(CityKit k)
    {
        const int n = 22; const double x0 = -12, x1 = -38, z0 = 40, z1 = 48; double run = (x0 - x1) / n;
        for (int i = 0; i < n; i++)
        {
            double a = x0 - run * i, b = a - run, h = i + 1; k.Box("CheckerPlate", b - 0.15, h - 0.22, z0 + 0.35, a, h, z1 - 0.35); k.Box(Gilt, a - 0.16, h - 0.24, z0 + 0.35, a + 0.03, h + 0.03, z1 - 0.35, "l"); for (int j = 0; j < 9; j++) { double z = z0 + 0.9 + j * 0.78; k.Box(Dark, a - 0.14, h - 1, z - 0.07, a - 0.06, h - 0.2, z + 0.07, "dt"); }
        }
        foreach (double z in new double[] { z0, z1 })
        {
            double s = z == z0 ? -1 : 1; Func<double, double, double[]> at = delegate(double t, double up) { return V(x0 + (x1 - x0) * t, Gallery * t + up, z); };
            for (int part = 0; part < 1; part++) { double[] a = at(0, 0), b = at(1, 0); k.F = KitFrame.Facing(0, 0, z, s > 0 ? 0 : 180, false); double m = s > 0 ? 1 : -1; double[][] face = s > 0 ? new double[][] { V(b[0], b[1] - 1.6, 0.35), V(a[0] + 0.6, a[1] - 0.5, 0.35), V(a[0] + 0.6, a[1] + 1.1, 0.35), V(b[0], b[1] + 0.7, 0.35) } : new double[][] { V(-a[0] - 0.6, a[1] - 0.5, 0.35), V(-b[0], b[1] - 1.6, 0.35), V(-b[0], b[1] + 0.7, 0.35), V(-a[0] - 0.6, a[1] + 1.1, 0.35) }; k.Face(Green, face); World(k); }
            k.Bar(Green, at(0, 0.1), at(1, 0.1), 0.7); k.Bar(Gilt, V(x0, 1.15, z + s * 0.4), V(x1, Gallery + 0.75, z + s * 0.4), 0.16); k.Tube(Gilt, at(0, 3.6), at(1, 3.6), 0.2, 0.2, 8, false); k.Bar(Green, at(0, 2.2), at(1, 2.2), 0.13);
            for (int i = 0; i <= 11; i++) { double t = i / 11.0; double[] p = at(t, 0.3), q = at(t, 3.7); k.Bar(Green, p, q, 0.32); k.Ball(Gilt, q[0], q[1] + 0.2, q[2], 0.3, 0.32, 0.3, 8, 5); if (i < 11) for (int j = 1; j < 4; j++) { double g = t + j / 44.0; k.Bar(Green, at(g, 0.4), at(g, 3.5), 0.1); } }
            // the newel at the foot carries a lamp
            k.Box(Green, x0 + 0.1, 0, z - 0.6, x0 + 1.3, 5.2, z + 0.6, "d"); k.Box(Gilt, x0, 5.2, z - 0.7, x0 + 1.4, 5.45, z + 0.7); k.Box(Gilt, x0, 0.6, z - 0.7, x0 + 1.4, 0.8, z + 0.7); k.Tube(Dark, V(x0 + 0.7, 5.4, z), V(x0 + 0.7, 6.6, z), 0.16, 0.16, 6, false); k.Lantern(x0 + 0.7, 8.5, z, 0.1, 1.35);
            foreach (double t in new double[] { 0.45, 0.78 }) { double[] p = at(t, 0); k.Box(Green, p[0] - 0.4, 0, z - 0.4, p[0] + 0.4, p[1] - 0.4, z + 0.4, "dt"); k.Box(Gilt, p[0] - 0.55, 0.0, z - 0.55, p[0] + 0.55, 0.7, z + 0.55, "d"); }
        }
        k.F = KitFrame.Facing(-38, 0, 34.2, 180, false); Balustrade(k, 0.6, 7.6, Gallery, 0); World(k); // the end of the gallery, over the porch
        // the post with the sign of the gallery
        k.Box(Trim, -10.9, 0, 48.4, -9.7, 0.7, 49.6, "d"); k.Tube(Green, V(-10.3, 0.7, 49), V(-10.3, 13.4, 49), 0.26, 0.2, 10, false); k.Ball(Gilt, -10.3, 13.7, 49, 0.36, 0.42, 0.36, 9, 6); foreach (double y in new double[] { 1.2, 6, 12.2 }) k.Tube(Gilt, V(-10.3, y, 49), V(-10.3, y + 0.3, 49), 0.36, 0.36, 10, true); k.Bar(Green, V(-10.3, 12.8, 49), V(-18.4, 12.8, 49), 0.26); k.Bar(Green, V(-10.3, 10.6, 49), V(-12.4, 12.7, 49), 0.18);
    }

    // --- the ends of the hall ---------------------------------------------------------------------------------------

    // The south wall behind the tower: an arch for each track, windows on the other side.
    static void TerminalEnd(CityKit k)
    {
        k.F = KitFrame.Facing(HallEast, 0, HallSouth, 180, false); double wide = HallEast - HallWest; List<Opening> holes = new List<Opening>(); // u = 48 - x
        holes.Add(new Opening(0.7, 10.3, 0, 17, 4.8)); holes.Add(new Opening(20.7, 32.3, 0, 18.5, 5.8)); holes.Add(new Opening(66.4, 77.4, 25.5, 42, 5.5)); holes.Add(new Opening(80.2, 91.2, 25.5, 42, 5.5)); holes.Add(new Opening(16, 27, 25.5, 42, 5.5)); holes.Add(new Opening(2, 13, 25.5, 42, 5.5));
        k.Wall(Ashlar, 0, -2, wide, Spring, 0, holes); foreach (Opening o in holes) { k.Reveal(Trim, o, 0, 2, o.V0 > 1); RingBothArch(k, o); if (o.V0 > 1) GlazedArch(k, o, -1, 4); }
        k.Box(Trim, 0, 24, 0, wide, 24.7, 0.45, "b"); k.Box(Trim, 0, Spring - 1.8, 0, wide, Spring - 0.8, 0.9, "b"); k.Box(Trim, 0, Spring - 0.8, 0, wide, Spring, 1.5, "b"); foreach (double u in new double[] { 11.2, 19.8, 33.2 }) k.Box(Trim, u - 0.5, 0, 0, u + 0.5, 3, 0.5, "bd"); k.Box(Trim, 62, 0, 0, wide, 2.2, 0.55, "bd");
        foreach (double u in new double[] { 69.4, 78.9, 88.4 }) { k.Picture("WindowLit_B", V(u - 3, 3.4, 0.05), V(u + 3, 3.4, 0.05), V(u + 3, 11, 0.05), V(u - 3, 11, 0.05)); k.Ring(Trim, u, 11, 3, 3.6, 0, 0.3, 0, 180, 12, 1); k.Box(Trim, u - 3.6, 3.0, 0, u + 3.6, 3.4, 0.6, "b"); k.Box(Green, u - 0.1, 3.4, 0.05, u + 0.1, 11, 0.2, "b"); foreach (double v in new double[] { 6, 8.5 }) k.Box(Green, u - 3, v - 0.1, 0.05, u + 3, v + 0.1, 0.2, "b"); foreach (double s in new double[] { -3.3, 3.3 }) k.Box(Trim, u + s - 0.3, 3.4, 0, u + s + 0.3, 11, 0.3, "b"); }
        k.F = KitFrame.Facing(HallWest, 0, HallSouth + 2, 0, false); List<Opening> back = new List<Opening>(); foreach (Opening o in holes) back.Add(new Opening(wide - o.U1, wide - o.U0, o.V0, o.V1, o.Rise)); k.Wall(Ashlar, 0, -6, wide, Spring + 1, 0, back); foreach (Opening o in back) RingBothArch(k, o); k.Box(Trim, 0, Spring - 0.6, 0, wide, Spring + 1, 1, "b"); World(k);
    }

    // Strokes of the roman numbers, in a box one high; the width follows.
    static void Roman(CityKit k, string text, double u, double v, double w, double turn, double high)
    {
        double step = 0; foreach (char c in text) step += c == 'I' ? 0.3 : 0.72; double x = -step / 2; List<double[]> lines = new List<double[]>();
        foreach (char c in text)
        {
            if (c == 'I') { lines.Add(new double[] { x + 0.15, -0.5, x + 0.15, 0.5, 0.1 }); x += 0.3; }
            else if (c == 'V') { lines.Add(new double[] { x + 0.08, 0.5, x + 0.36, -0.5, 0.11 }); lines.Add(new double[] { x + 0.64, 0.5, x + 0.36, -0.5, 0.05 }); x += 0.72; }
            else { lines.Add(new double[] { x + 0.08, 0.5, x + 0.64, -0.5, 0.11 }); lines.Add(new double[] { x + 0.64, 0.5, x + 0.08, -0.5, 0.05 }); x += 0.72; }
        }
        lines.Add(new double[] { -step / 2, 0.5, step / 2, 0.5, 0.03 }); lines.Add(new double[] { -step / 2, -0.5, step / 2, -0.5, 0.03 }); double co = Math.Cos(turn), si = Math.Sin(turn);
        foreach (double[] l in lines)
        {
            double dx = l[2] - l[0], dy = l[3] - l[1], len = Math.Sqrt(dx * dx + dy * dy), nx = -dy / len * l[4], ny = dx / len * l[4]; double[][] p = { V(l[0] - nx, l[1] - ny, 0), V(l[2] - nx, l[3] - ny, 0), V(l[2] + nx, l[3] + ny, 0), V(l[0] + nx, l[1] + ny, 0) };
            for (int i = 0; i < 4; i++) { double a = p[i][0] * high, b = p[i][1] * high; p[i] = V(u + a * co + b * si, v - a * si + b * co, w); } k.Face(CityKit.Paint, p);
        }
    }

    static readonly string[] Numbers = { "XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI" };

    // A dial of stone, brass and milk glass. The hand is drawn by the game: it shows the gravity (TowerClock.luau).
    static void Dial(CityKit k, double u, double v, double w, double r)
    {
        double[] at = V(u, v, w); k.Lathe(Trim, at, V(0, 0, 1), 40, new double[] { r + 1.6, -1 }, new double[] { r + 1.6, 0.7 }, new double[] { r + 1.25, 1.1 }, new double[] { r + 0.9, 1.1 }); k.Lathe(Gilt, at, V(0, 0, 1), 40, new double[] { r + 0.9, 0.4 }, new double[] { r + 0.85, 1.5 }, new double[] { r + 0.35, 1.5 }, new double[] { r + 0.1, 0.7 });
        k.Colour("#f3e6c6"); k.Disc(CityKit.Paint, u, v, w + 0.7, r + 0.12, 40); double f = w + 0.73; k.Colour("#e4d1a4"); k.Ring(CityKit.Paint, u, v, r * 0.55, r * 0.6, f, f + 0.005, 0, 360, 40, 1); k.Ring(CityKit.Paint, u, v, 0, r * 0.3, f, f + 0.005, 0, 360, 24, 1);
        k.Colour("#c9853a"); k.Ring(CityKit.Paint, u, v, r * 0.9, r * 0.97, f, f + 0.01, 90, 150, 10, 1); k.Colour("#8d2f28"); k.Ring(CityKit.Paint, u, v, r * 0.9, r * 0.97, f, f + 0.02, 90, 120, 6, 1);
        for (int i = 0; i < 60; i++) { double g = i * Math.PI / 30, x = Math.Sin(g), y = Math.Cos(g), t = i % 5 == 0 ? 0.13 : 0.045, a = r * 0.88, b = r * 0.98; k.Colour("#2a2621"); k.Face(CityKit.Paint, V(u + x * a - y * t, v + y * a + x * t, f + 0.04), V(u + x * a + y * t, v + y * a - x * t, f + 0.04), V(u + x * b + y * t, v + y * b - x * t, f + 0.04), V(u + x * b - y * t, v + y * b + x * t, f + 0.04)); }
        k.Colour("#2a2621"); for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6; Roman(k, Numbers[i], u + Math.Sin(g) * r * 0.74, v + Math.Cos(g) * r * 0.74, f + 0.04, g, r * 0.215); }
    }

    static void Pinnacle(CityKit k, double x, double y, double z, double r, double tall)
    {
        k.Box(Trim, x - r, y, z - r, x + r, y + r * 2.6, z + r, "d"); k.Box(Trim, x - r * 1.25, y + r * 2.6, z - r * 1.25, x + r * 1.25, y + r * 3.1, z + r * 1.25); double b = y + r * 3.1; double[] tip = V(x, b + tall, z); double e = r;
        k.Face(Trim, V(x - e, b, z + e), V(x + e, b, z + e), tip); k.Face(Trim, V(x + e, b, z + e), V(x + e, b, z - e), tip); k.Face(Trim, V(x + e, b, z - e), V(x - e, b, z - e), tip); k.Face(Trim, V(x - e, b, z - e), V(x - e, b, z + e), tip); k.Ball(Gilt, x, b + tall, z, 0.35, 0.5, 0.35, 7, 5);
    }

    // A pointed window with a stone frame, lit from inside.
    static void Lancet(CityKit k, double u, double v0, double v1, double half, double w)
    {
        double spring = v1 - half * 1.7; double[] tip = V(u, v1, w + 0.06); List<double[]> p = new List<double[]>(); p.Add(V(u - half, v0, w + 0.06)); p.Add(V(u + half, v0, w + 0.06)); p.Add(V(u + half, spring, w + 0.06)); p.Add(V(u + half * 0.62, spring + (v1 - spring) * 0.6, w + 0.06)); p.Add(tip); p.Add(V(u - half * 0.62, spring + (v1 - spring) * 0.6, w + 0.06)); p.Add(V(u - half, spring, w + 0.06));
        k.Picture("WindowLit_" + "ABC"[k.Pick(3)], V(u - half, v0, w + 0.05), V(u + half, v0, w + 0.05), V(u + half, spring, w + 0.05), V(u - half, spring, w + 0.05)); k.Face("SkyGlow", V(u - half, spring, w + 0.05), V(u + half, spring, w + 0.05), V(u + half * 0.62, spring + (v1 - spring) * 0.6, w + 0.05), V(u, v1, w + 0.05), V(u - half * 0.62, spring + (v1 - spring) * 0.6, w + 0.05));
        for (int i = 0; i < p.Count; i++) { if (i == 0) continue; double[] a = p[i], b = p[(i + 1) % p.Count]; k.Bar(Trim, V(a[0], a[1], w + 0.15), V(b[0], b[1], w + 0.15), 0.62); }
        k.Box(Trim, u - half - 0.7, v0 - 0.7, w, u + half + 0.7, v0, w + 0.8, "b"); k.Box(Green, u - 0.09, v0, w + 0.05, u + 0.09, v1 - 0.4, w + 0.25, "b"); for (double v = v0 + 2.4; v < spring; v += 2.4) k.Box(Green, u - half, v - 0.08, w + 0.05, u + half, v + 0.08, w + 0.2, "b");
    }

    // The clock tower, 29 wide, front at z = 122. It carries the end of the roof and rises through it.
    static void TerminalTower(CityKit k)
    {
        const double cx = 0, front = 122, half = 14.4, dial = 50.8; double[] tops = { 19.5, 37.4, 64.2, 84, 108 }; double cz = front + half; k.Seed(1201);
        for (int side = 0; side < 4; side++) // 0 looks south, 1 east, 2 north into the hall, 3 west
        {
            double yaw = side * 90, a = yaw * Math.PI / 180; k.F = KitFrame.Facing(cx + Math.Sin(a) * half, 0, cz + Math.Cos(a) * half, yaw, false); bool hall = side == 2; List<Opening> holes = new List<Opening>(); if (hall) holes.Add(new Opening(-6, 6, 0, 16.5, 6));
            k.Wall(Ashlar, -half, -4, half, 108, 0, holes);
            foreach (double v in tops) { k.Box(Trim, -half - 0.4, v, 0, half + 0.4, v + 0.7, 0.7, "b"); k.Box(Trim, -half - 0.6, v + 0.7, 0, half + 0.6, v + 1.5, 1.2, "b"); }
            foreach (double u in new double[] { -half, half - 3.2 }) { k.Box(Ashlar, u, -4, 0, u + 3.2, 104, 1.0, "bd"); k.Box(Trim, u - 0.2, -4, 0, u + 3.4, 3.2, 1.5, "bd"); foreach (double v in new double[] { 18, 36, 61, 82 }) k.Box(Trim, u - 0.2, v, 0, u + 3.4, v + 1.5, 1.35, "b"); }
            if (hall)
            {
                Opening arch = holes[0]; k.Reveal(Trim, arch, 0, 4, false); for (int ring = 0; ring < 3; ring++) k.Ring(Trim, 0, arch.Spring, 6 + ring * 0.75, 6.7 + ring * 0.75, 0, 0.9 - ring * 0.28, 0, 180, 18, 1); foreach (double s in new double[] { -1, 1 }) for (int c = 0; c < 2; c++) k.Tube(Trim, V(s * (6.6 + c * 0.9), 0, 0.5 - c * 0.2), V(s * (6.6 + c * 0.9), arch.Spring, 0.5 - c * 0.2), 0.4, 0.4, 8, false);
                // the warm booking hall behind the arch, closed by iron gates
                k.Picture("WindowLit_C", V(-6, 0, -3.9), V(6, 0, -3.9), V(6, 10.5, -3.9), V(-6, 10.5, -3.9)); double[][] fan = new double[13][]; for (int i = 0; i < 13; i++) { double g = Math.PI * i / 12; fan[i] = V(Math.Cos(g) * 6, 10.5 + Math.Sin(g) * 6, -3.9); } k.Face("SkyGlow", fan); for (int i = -5; i <= 5; i++) k.Box(Green, i * 1.05 - 0.09, 0, -1.2, i * 1.05 + 0.09, 9.6, -1.02, "dt"); foreach (double v in new double[] { 0.3, 4.6, 9.4 }) k.Box(Gilt, -6, v, -1.25, 6, v + 0.28, -0.98, "lr");
            }
            else k.Box(Trim, -half, -4, 0, half, 2.4, 0.5, "bd");
            for (int i = -1; i <= 1; i++) Lancet(k, i * 5.2, 23.2, 35, 1.7, 0); k.Box(Trim, -9.6, 21.6, 0, 9.6, 22.4, 0.9, "b");
            Dial(k, 0, dial, 1.0, 12);
            foreach (double u in new double[] { -5.2, 0, 5.2 }) { Lancet(k, u, 66.5, 81, 1.6, 0); Lancet(k, u, 88.5, 105, 1.7, 0); }
            for (int i = 0; i < 9; i++) k.Box(Trim, -half + i * 3.45 + 0.2, 106.4, 0, -half + i * 3.45 + 0.9, 108, 1.1, "bt"); for (int i = 0; i < 8; i++) k.Box(Trim, -half + 0.4 + i * 3.7, 109.5, -0.9, -half + 2.4 + i * 3.7, 112.2, 0.6, "d"); k.Box(Trim, -half - 0.3, 109, -1, half + 0.3, 109.8, 0.8, "d");
            // a gable with a small rose before the spire
            k.Face(Ashlar, V(-5.5, 110, 0.4), V(5.5, 110, 0.4), V(0, 122, 0.4)); k.Bar(Trim, V(-5.9, 110, 0.4), V(0, 122.6, 0.4), 0.9); k.Bar(Trim, V(5.9, 110, 0.4), V(0, 122.6, 0.4), 0.9); k.Ring(Trim, 0, 113.8, 1.7, 2.3, 0.4, 0.8, 0, 360, 16, 1); k.Disc("SkyGlow", 0, 113.8, 0.45, 1.75, 16); k.Ball(Gilt, 0, 123.4, 0.4, 0.5, 0.7, 0.5, 8, 6);
        }
        World(k); foreach (double x in new double[] { cx - half, cx + half }) foreach (double z in new double[] { front, front + 2 * half })
        {
            for (int i = 0; i < 4; i++) { double[] from = { 0, 38, 63, 85 }, to = { 38, 63, 85, 114 }, r = { 2.6, 2.45, 2.3, 2.15 }; k.Tube(Ashlar, V(x, from[i] - (i == 0 ? 4 : 0), z), V(x, to[i], z), r[i], r[i], 8, false); k.Tube(Trim, V(x, to[i] - 1.2, z), V(x, to[i], z), r[i] + 0.4, r[i] + 0.7, 8, true); }
            k.Tube("RoofMetal", V(x, 114, z), V(x, 129, z), 2.7, 0.06, 8, true); k.Ball(Gilt, x, 129.4, z, 0.42, 0.7, 0.42, 7, 5);
        }
        double e = 12.4; double[] peak = V(cx, 154, cz); double[][] q = { V(cx - e, 109.6, cz + e), V(cx + e, 109.6, cz + e), V(cx + e, 109.6, cz - e), V(cx - e, 109.6, cz - e) }; for (int i = 0; i < 4; i++) { k.Face("RoofMetal", q[i], q[(i + 1) % 4], peak); k.Bar(Gilt, q[i], peak, 0.34); }
        k.Tube(Gilt, V(cx, 153, cz), V(cx, 162, cz), 0.35, 0.06, 8, false); k.Ball(Gilt, cx, 156, cz, 1, 1, 1, 10, 8);
    }

    // --- the front --------------------------------------------------------------------------------------------------

    // The iron arch from the dispatch house to the town gate, the wall behind the crates, and the low glass roof before the vault.
    // The way from the street to the shaft: two stone piers, an iron arch with the clock over it, and open railings, so the whole
    // terminal is seen from the first step.
    static void TerminalGate(CityKit k)
    {
        World(k); foreach (double s in new double[] { -1, 1 })
        {
            double a = Math.Min(s * 5.6, s * 8.2), b = Math.Max(s * 5.6, s * 8.2); k.Box(Ashlar, 15.2, 0, a, 20.8, 12.4, b, "d"); k.Box(Trim, 14.9, 0, a - 0.3, 21.1, 2.2, b + 0.3, "d"); k.Box(Trim, 15.0, 7.2, a - 0.2, 21.0, 7.9, b + 0.2); k.Box(Trim, 14.9, 12.4, a - 0.3, 21.1, 13.2, b + 0.3); k.Box(Trim, 15.3, 13.2, a, 20.7, 13.7, b); k.Ball(Trim, 18, 14.7, s * 6.9, 1.15, 1.15, 1.15, 14, 9);
            foreach (double x in new double[] { 15.2, 20.8 }) { k.F = KitFrame.Facing(x, 0, s * 6.9, x < 18 ? -90 : 90, false); k.Bar(Dark, V(0, 9.4, 0), V(0, 9.4, 1.5), 0.16); k.Lantern(0, 9.4, 1.4, 0.25, 1.2); } World(k);
            k.F = KitFrame.Facing(15, 0, s < 0 ? -14.6 : 8.2, -90, false); Balustrade(k, 0.2, 6.2, 0, 0); World(k);
        }
        foreach (double s in new double[] { -1, 1 })
        {
            k.F = KitFrame.Facing(18 + s * 2.7, 0, s * 5.6, s * 90, false); List<Opening> way = new List<Opening>(); way.Add(new Opening(0.5, 10.7, 0, 6.2, 2.9)); k.Wall(Green, 0, 0, 11.2, 13.6, 0, way); if (s < 0) k.Reveal(Green, way[0], 0, 5.4, false);
            KitFrame f = k.F; double[] at = f.Point(V(5.6, 6.2, 0)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.W); k.Ring(Gilt, 0, 0, 5.1, 5.6, 0, 0.3, 0, 180, 18, 2.9 / 5.1); k.F = f; foreach (double u in new double[] { 0.05, 10.7 }) k.Box(Gilt, u, 0, 0, u + 0.45, 6.2, 0.2, "bd");
            k.Box("CheckerPlate", 0.9, 11.2, 0, 10.3, 13.0, 0.28, "b"); k.Box(Dark, 1.0, 11.3, 0.28, 10.2, 12.9, 0.4, "b"); Frame(k, Gilt, 0.9, 11.2, 10.3, 13.0, 0.38, 0.14, 0.1); Rivets(k, 0.7, 10.5, 10.4, 0.05, 14); k.Box(Gilt, -0.1, 13.6, -0.4, 11.3, 13.9, 0.45, "");
            Tooth(k, 5.6, 16.5, 0.35); World(k);
        }
        k.Tube(Green, V(15.6, 16.5, 0), V(20.4, 16.5, 0), 2.35, 2.35, 28, true); foreach (double x in new double[] { 15.4, 17.8, 20.2 }) k.Tube(Gilt, V(x, 16.5, 0), V(x + 0.4, 16.5, 0), 2.6, 2.6, 28, true); k.Box(Green, 16.2, 13.6, -3.2, 19.8, 14.6, 3.2, "d"); k.Tube(Gilt, V(18, 18.8, 0), V(18, 20.4, 0), 0.2, 0.05, 8, false); k.Ball(Gilt, 18, 19.2, 0, 0.4, 0.4, 0.4, 10, 7);
    }

    static void Tooth(CityKit k, double u, double v, double w) { k.Clock(u, v, w, 1.9, 10.15, 0.2); }

    static void TerminalFront(CityKit k)
    {
        k.F = KitFrame.Facing(12, 0, 14.6, 180, false); double wide = 38.6, c = wide / 2, r = c; // u runs west
        foreach (double s in new double[] { 1, -1 })
        {
            KitFrame f = k.F; if (s < 0) { double[] at = f.Point(V(wide, 0, -0.8)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.Turn(V(0, 0, -1))); }
            k.Ring(Green, c, 17, r - 1.4, r, -0.4, 0.1, 0, 180, 30, 0.8); k.Ring(Gilt, c, 17, r - 1.62, r - 1.36, -0.4, 0.22, 0, 180, 30, 0.8); k.Box(Green, 0, 33.4, -0.4, wide, 34.6, 0.1, "b"); k.Box(Gilt, 0, 34.6, -0.4, wide, 34.85, 0.3, "b"); k.Box(Gilt, 0, 40.2, -0.4, wide, 40.5, 0.3, "b");
            k.Box(Green, 0, 34.85, -0.4, wide, 40.2, 0.1, "b"); Frame(k, Gilt, 5.4, 35.3, wide - 5.4, 39.8, 0.1, 0.16, 0.12); Rivets(k, 0.8, wide - 0.8, 34.0, 0.12, 24);
            for (int i = 0; i < 6; i++) foreach (double e in new double[] { -1, 1 }) { double u = c + e * (r - 0.8 - i * 2.2), x = (u - c) / r, v = 17 + 0.8 * r * Math.Sqrt(Math.Max(0, 1 - x * x)); if (v < 33) { k.Bar(Green, V(u, v, -0.15), V(u, 33.6, -0.15), 0.34); if (i < 5) k.Bar(Dark, V(u, 33.4, -0.15), V(u - e * 2.2, 17 + 0.8 * r * Math.Sqrt(Math.Max(0, 1 - (x - e * 2.2 / r) * (x - e * 2.2 / r))), -0.15), 0.2); } }
            foreach (double e in new double[] { -1, 1 }) { k.Ring(Gilt, c + e * (r - 3.4), 29.6, 1.15, 1.55, -0.3, 0.2, 0, 360, 16, 1); } k.F = f;
        }
        World(k); // its east end hangs on the tall column of the canopy, so nothing stands before the engine
        k.Box(Green, 10.5, 15.6, 10.6, 12.1, 17.2, 15.2); k.Box(Gilt, 10.4, 17.2, 10.6, 12.2, 17.45, 15.3); k.Box(Green, 10.5, 33.4, 10.6, 12.1, 40.2, 15.0); k.Box(Gilt, 10.4, 40.2, 10.6, 12.2, 40.5, 15.1); k.Bar(Green, V(11.3, 11.8, 11.4), V(11.3, 15.6, 14.6), 0.4); k.Bar(Green, V(11.3, 28.4, 11.4), V(11.3, 33.4, 14.6), 0.4);
        // the wall towards the shaft: x 21.5..48 at z 22
        foreach (double s in new double[] { 1, -1 })
        {
            k.F = s > 0 ? KitFrame.Facing(HallEast, 0, 22, 180, false) : KitFrame.Facing(21.5, 0, 23.4, 0, false); double w = 26.5; List<Opening> holes = new List<Opening>(); holes.Add(new Opening(2.4, 11.6, 6, 38, 4.6)); holes.Add(new Opening(14.9, 24.1, 6, 38, 4.6));
            k.Wall(Ashlar, 0, 0, w, Spring, 0, holes); foreach (Opening o in holes) { k.Reveal(Trim, o, 0, 0.7, true); RingBothArch(k, o); if (s > 0) GlazedArch(k, o, -0.7, 4); }
            k.Box(Trim, 0, 0, 0, w, 2.4, 0.6, "bd"); k.Box(Trim, 0, Spring - 1.8, 0, w, Spring - 0.8, 0.9, "b"); k.Box(Trim, 0, Spring - 0.8, 0, w, Spring + 0.6, 1.4, "b"); k.Box(Ashlar, s > 0 ? w - 1.6 : 0, 0, 0, s > 0 ? w : 1.6, Spring - 1.8, 0.8, "bd");
        }
        World(k); k.Box(Ashlar, 21.3, 0, 21.2, 23.0, Spring, 24.2, "d"); k.Box(Trim, 21.0, 0, 20.9, 23.3, 3, 24.5, "d");
        // the flat glass between the upper street and the vault
        double y = Spring + 0.6; foreach (double[] part in new double[][] { V(-46, 27, 10), V(10, 14.8, 21.5), V(21.5, 22, 48) }) { double x0 = part[0], z0 = part[1], x1 = part[2]; GlassRoof(k, Clear, V(x0, y, 34), V(x1, y, 34), V(x1, y, z0), V(x0, y, z0)); for (double x = x0; x <= x1 + 0.1; x += (x1 - x0) / Math.Round((x1 - x0) / 3.6)) k.Bar(Green, V(x, y, z0), V(x, y, 34), 0.24); k.Bar(Green, V(x0, y, z0), V(x1, y, z0), 0.7); k.Bar(Gilt, V(x0, y - 0.5, z0), V(x1, y - 0.5, z0), 0.18); }
        k.Bar(Green, V(-46, y - 0.6, 30.5), V(48, y - 0.6, 30.5), 0.6);
        // the ends of the long walls before the first truss: closed on the east, a porch to the market on the west
        k.Box(Ashlar, 48, 0, 22, 49.7, Spring, 34, "d"); k.Box(Trim, 47.6, Spring - 1.8, 22, 49.9, Spring + 0.6, 34); k.Box(Trim, 47.5, 0, 23.4, 48, 2.2, 34, "d");
        List<Opening> porch = new List<Opening>(); porch.Add(new Opening(0.7, 5.3, 0, 12.4, 2.3)); k.F = KitFrame.Facing(-46, 0, 34, 90, false); k.Wall(Ashlar, 0, 0, 6, Spring, 0, porch); k.Reveal(Trim, porch[0], 0, 1.7, false); RingBothArch(k, porch[0]); k.F = KitFrame.Facing(-47.7, 0, 28, -90, false); k.Wall(Ashlar, 0, 0, 6, Spring, 0, porch); RingBothArch(k, porch[0]); k.Box(Trim, 0, Spring - 1.8, 0, 6, Spring + 0.6, 0.4, "b"); World(k); k.Box(Trim, -47.7, Spring, 28, -46, Spring + 0.6, 34, "d");
        GlassRoof(k, Clear, V(-52.2, 10.6, 35), V(-47.7, 13.2, 35), V(-47.7, 13.2, 27), V(-52.2, 10.6, 27)); for (double z = 27; z < 35.1; z += 2) k.Bar(Green, V(-52.2, 10.6, z), V(-47.7, 13.2, z), 0.2); k.Bar(Green, V(-52.2, 10.6, 27), V(-52.2, 10.6, 35), 0.35); k.Bar(Gilt, V(-52.2, 10.25, 27), V(-52.2, 10.25, 35), 0.14);
        // the gantry that carries the plaques of the platforms
        foreach (double g in new double[] { 20.3, 22 }) foreach (double z in new double[] { 33.6, 34.4 }) k.Bar(Green, V(13.5, g, z), V(48, g, z), 0.42); for (int i = 0; i < 18; i++) { double a = 13.5 + i * 34.5 / 18, b = a + 34.5 / 18; foreach (double z in new double[] { 33.6, 34.4 }) k.Bar(Dark, V(a, i % 2 == 0 ? 20.3 : 22, z), V(b, i % 2 == 0 ? 22 : 20.3, z), 0.2); } k.Bar(Gilt, V(13.5, 22.3, 34), V(48, 22.3, 34), 0.2);
    }

    // A riveted plate wall with brass bands and arched, lit windows. u 0..wide.
    static void PlateWall(CityKit k, double wide, double high, int bays, double[] sign)
    {
        k.Box(Trim, -0.2, 0, 0, wide + 0.2, 1.8, 0.7, "bd"); List<Opening> holes = new List<Opening>(); double bay = wide / bays;
        for (int i = 0; i < bays; i++) { double c = bay * (i + 0.5), h = Math.Min(1.9, bay / 2 - 1.1); holes.Add(new Opening(c - h, c + h, 3.4, 11.4, h)); holes.Add(new Opening(c - h * 0.85, c + h * 0.85, high - 10.2, high - 4.4, h * 0.85)); }
        k.Wall(Green, 0, 0, wide, high, 0, holes);
        foreach (Opening o in holes) { k.Window(o, 0, Dark, 2, 3, false); double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; k.Ring(Gilt, c, o.Spring, r, r + 0.3, -0.02, 0.2, 0, 180, 12, 1); k.Box(Gilt, o.U0 - 0.3, o.V0, 0, o.U0, o.Spring, 0.2, "b"); k.Box(Gilt, o.U1, o.V0, 0, o.U1 + 0.3, o.Spring, 0.2, "b"); }
        for (int i = 0; i <= bays; i++) { double u = Math.Max(0.5, Math.Min(wide - 0.5, bay * i)); k.Box(Green, u - 0.5, 1.8, 0, u + 0.5, high - 1.6, 0.45, "bdt"); RivetsUp(k, u, 2.8, high - 2.6, 0.46, 14); }
        foreach (double v in new double[] { 13.2, 18.9 }) { k.Box(Green, 0, v, 0, wide, v + 0.9, 0.62, "b"); k.Box(Gilt, 0, v + 0.9, 0, wide, v + 1.1, 0.72, "b"); Rivets(k, 0.6, wide - 0.6, v + 0.45, 0.62, (int)(wide / 1.1)); }
        k.Box(Green, -0.3, high - 1.6, 0, wide + 0.3, high - 0.4, 0.9, "b"); k.Box(Gilt, -0.4, high - 0.4, 0, wide + 0.4, high, 1.3, "b"); for (int i = 0; i < (int)(wide / 1.2); i++) k.Box(Green, 0.4 + i * 1.2, high - 2.3, 0, 0.8 + i * 1.2, high - 1.6, 0.7, "bt");
        if (sign == null) return;
        k.Box(Dark, sign[0], 13.0, 0.5, sign[1], 19.9, 1.1, "b"); Frame(k, Gilt, sign[0], 13.0, sign[1], 19.9, 1.1, 0.24, 0.2); foreach (double u in new double[] { sign[0] + 0.8, sign[1] - 0.8 }) { k.Bar(Dark, V(u, 21.6, 0), V(u, 21.6, 2.4), 0.16); k.Lantern(u, 21.6, 2.3, 0.2, 0.9); }
    }

    static void DispatchHouse(CityKit k)
    {
        const double x0 = -46, x1 = -27, z0 = 14, z1 = 28, high = 31; k.Seed(1301);
        k.F = KitFrame.Facing(x1, 0, z0, 180, false); PlateWall(k, x1 - x0, high, 3, new double[] { 1.6, 17.4 }); foreach (double u in new double[] { 6.33, 12.67 }) Standard(k, u, 12.6, 1.0, 2.4, 6.2, "#6b2028");
        k.F = KitFrame.Facing(x1, 0, z1, 90, false); PlateWall(k, z1 - z0, high, 2, null); Standard(k, 7, 12.6, 0.9, 2.6, 6.4, "#6b2028"); k.F = KitFrame.Facing(x0, 0, z1, 0, false); PlateWall(k, x1 - x0, high, 3, null); k.F = KitFrame.Facing(x0, 0, z0, -90, false); PlateWall(k, z1 - z0, high, 2, null);
        World(k); k.Box("RoofMetal", x0, high - 0.2, z0, x1, high + 0.3, z1, "d"); foreach (double x in new double[] { x0, x1 }) foreach (double z in new double[] { z0, z1 }) { k.Box(Gilt, x - 0.6, high, z - 0.6, x + 0.6, high + 0.6, z + 0.6, "d"); k.Tube(Gilt, V(x, high + 0.6, z), V(x, high + 3, z), 0.4, 0.06, 8, false); }
        k.Tube(CityKit.Copper, V(-41, high, 23), V(-41, high + 6, 23), 0.8, 0.8, 12, false); k.Tube(Gilt, V(-41, high + 5.6, 23), V(-41, high + 6.6, 23), 1.1, 1.2, 12, true);
    }

    // --- floor and belt ---------------------------------------------------------------------------------------------

    static void Track(CityKit k, double x, double z0, double z1)
    {
        Flat(k, "Ballast", x - 4.2, z0, x + 4.2, z1, 0.05); for (double z = z0 + 0.8; z < z1 - 0.5; z += 2.4) k.Box(CityKit.Wood, x - 3.7, 0.02, z - 0.45, x + 3.7, 0.22, z + 0.45, "d");
        foreach (double s in new double[] { -2.4, 2.4 }) { k.Box("SteelRail", x + s - 0.2, 0.05, z0, x + s + 0.2, 0.55, z1, "d"); k.Box(Dark, x + s - 0.42, 0.05, z0, x + s + 0.42, 0.26, z1, "d"); }
    }

    static void TerminalFloor(CityKit k)
    {
        const double y = 0.085, z0 = 14, east = 15.6; // the platform edge
        Flat(k, Slab, -50, 27.9, -46, 44, y); Flat(k, Slab, -46, 27.9, east, HallSouth, y); Flat(k, Slab, -27, z0, 21.5, 27.9, y); Flat(k, Slab, 21.5, 22, 48, 27.9, y); Flat(k, Slab, east, 27.9, 48, 28, y);
        Track(k, 21.5, 28, HallSouth); Track(k, 42.4, 28, HallSouth); Flat(k, Slab, 27.4, 28, 36.5, HallSouth, y);
        // edges of the platforms: dark stone, then the yellow line of WORLD-01 A
        foreach (double[] e in new double[][] { V(east, 0, 1), V(27.4, 0, -1), V(36.5, 0, 1) }) { double a = e[0], s = e[2]; k.Box(Band, Math.Min(a, a - s * 1.3), 0, 28, Math.Max(a, a - s * 1.3), 0.16, HallSouth, "d"); k.Colour("#d9a92f"); k.Box(CityKit.Paint, Math.Min(a - s * 1.75, a - s * 2.45), 0, 28, Math.Max(a - s * 1.75, a - s * 2.45), 0.09, HallSouth, "d"); }
        foreach (double[] e in new double[][] { V(15.6, 0, 27.4), V(36.5, 0, 48) }) { k.Box(Band, e[0], 0, 27, e[2], 0.16, 28.2, "d"); k.Colour("#d9a92f"); k.Box(CityKit.Paint, e[0], 0, 26, e[2], 0.09, 26.6, "d"); }
        // darker bands that cross the hall at every truss, and a border along the middle
        foreach (double z in new double[] { 34, 58, 82, 106 }) Flat(k, Band, -38, z - 0.9, 13, z + 0.9, y + 0.015); foreach (double x in new double[] { -37.5, 12.2 }) Flat(k, Band, x - 0.5, 28, x + 0.5, HallSouth, y + 0.02); foreach (double x in new double[] { -26.6, 10.6 }) Flat(k, Band, x - 0.4, z0, x + 0.4, 28, y + 0.02); Flat(k, Band, -27, 14, 14.4, 15.4, y + 0.02);
        foreach (double z in new double[] { 58, 82, 106 }) foreach (double x in new double[] { -20, -5 }) { k.Face(Gilt, V(x - 1.6, y + 0.03, z), V(x, y + 0.03, z + 1.6), V(x + 1.6, y + 0.03, z), V(x, y + 0.03, z - 1.6)); }
        Medallion(k, -15, y, 96, 7.5); Medallion(k, 1, y, 21, 4.6);
        // brass lines that lead from the street to the platforms
        foreach (double x in new double[] { 2.4, 5.4 }) { Flat(k, CityKit.Iron, x - 0.26, z0, x + 0.26, 27, y + 0.025); Flat(k, Gilt, x - 0.12, z0, x + 0.12, 27, y + 0.04); }
        foreach (double x in new double[] { -44, 18 }) for (double z = 30; z < 128 && x < 0; z += 24) Flat(k, CityKit.Iron, x - 0.8, z - 0.8, x + 0.8, z + 0.8, y + 0.02);
    }

    // What carries the floor beyond the old block: stone piers and arches that go down into the mist.
    static void TerminalBase(CityKit k)
    {
        k.Box(Ashlar, HallWest - 2, -9, 44, HallEast + 2, -0.1, 150, "tb"); k.Box(Trim, HallWest - 2.6, -2, 44, HallEast + 2.6, -0.6, 150.6, "b"); Flat(k, Ashlar, HallWest - 2, 130, HallEast + 2, 150, 0.02);
        k.F = KitFrame.Facing(HallEast + 2, 0, 150, 0, false); World(k); k.F = KitFrame.Facing(HallWest - 2, -62, 150, 0, false); List<Opening> arches = new List<Opening>(); for (int i = 0; i < 4; i++) arches.Add(new Opening(3 + i * 24.5, 22 + i * 24.5, 0, 48, 9.5)); k.Wall(Ashlar, 0, 0, 98, 53, 0, arches); foreach (Opening o in arches) { k.Reveal(Ashlar, o, 0, 6, false); k.Ring(Trim, (o.U0 + o.U1) / 2, o.Spring, 9.5, 10.6, 0, 0.6, 0, 180, 16, 1); } World(k);
        foreach (double x in new double[] { HallWest - 2, HallEast + 2 }) { k.F = KitFrame.Facing(x, -62, x < 0 ? 44 : 150, x < 0 ? -90 : 90, false); List<Opening> four = new List<Opening>(); for (int i = 0; i < 4; i++) four.Add(new Opening(4 + i * 25.6, 25 + i * 25.6, 0, 48, 10.5)); k.Wall(Ashlar, 0, 0, 106, 53, 0, four); foreach (Opening o in four) { k.Reveal(Ashlar, o, 0, 6, false); k.Ring(Trim, (o.U0 + o.U1) / 2, o.Spring, 10.5, 11.6, 0, 0.6, 0, 180, 16, 1); } World(k); }
        // the viaducts of the two tracks
        foreach (double x in new double[] { 21.5, 42.4 }) { k.Box(Ashlar, x - 5.2, -7, 150, x + 5.2, -0.05, 300, "b"); Track(k, x, 130, 300); foreach (double s in new double[] { -5, 5 }) { k.Box(Trim, x + s - 0.5, -0.1, 132, x + s + 0.5, 2.6, 300, "d"); } }
        for (double z = 162; z < 300; z += 26) k.Box(Ashlar, 15, -48, z - 2.6, 49, -7, z + 2.6, "td"); for (double z = 152; z < 298; z += 26) foreach (double x in new double[] { 15.5, 48.5 }) { k.F = KitFrame.Facing(x, -7, x < 30 ? z : z + 20, x < 30 ? -90 : 90, false); RingBoth(k, Trim, 10, -10, 9, 10.4, 0.5, 0, 180, 12, 1); World(k); }
        // and the mouth of the tunnel in which they leave the city (WORLD-04 A: the line goes on into the next rock)
        k.F = KitFrame.Facing(57, -9, 299, 180, false); List<Opening> mouths = new List<Opening> { new Opening(9.2, 20, 9, 25, 5.4), new Opening(30.1, 40.9, 9, 25, 5.4) }; k.Wall(Ashlar, 0, 0, 50, 36, 0, mouths); foreach (Opening o in mouths) { k.Reveal(Ashlar, o, 0, 4, false); k.Ring(Trim, (o.U0 + o.U1) / 2, o.Spring, 5.4, 7, 0, 0.5, 0, 180, 12, 1); }
        World(k); k.Box(Dark, 10, -1, 304, 54, 20, 305, ""); k.Box(Ashlar, 6, -9, 299.2, 58, -7, 304, ""); k.Box(Trim, 6, 26.6, 298, 58, 28.4, 305, ""); foreach (double x in new double[] { 8, 32, 56 }) { k.Box(Trim, x - 1.6, -9, 297.6, x + 1.6, 30, 304, ""); k.Ball(Gilt, x, 31.4, 300.6, 1.5, 1.5, 1.5, 10, 7); }
    }

    static List<double[]> BeltPath()
    {
        List<double[]> p = new List<double[]>(); for (double z = 12.6; z < 34; z += 3.05) p.Add(V(-7, 0, z)); for (int i = 0; i <= 10; i++) { double a = Math.PI / 2 * i / 10; p.Add(V(-1 - 6 * Math.Cos(a), 0, 34 + 6 * Math.Sin(a))); }
        for (int i = 1; i <= 10; i++) { double a = Math.PI / 2 * i / 10; p.Add(V(-1 + 6 * Math.Sin(a), 0, 46 - 6 * Math.Cos(a))); } for (double z = 49; z < 66; z += 3) p.Add(V(5, 0, z)); return p;
    }

    // The parcel belt: from the sorting machine through the hall to the counter in the street.
    static void TerminalBelt(CityKit k)
    {
        List<double[]> p = BeltPath(); const double half = 1.75, top = 2.9; int n = p.Count; double[][] side = new double[n][]; for (int i = 0; i < n; i++) { double[] a = p[Math.Max(0, i - 1)], b = p[Math.Min(n - 1, i + 1)]; double dx = b[0] - a[0], dz = b[2] - a[2], l = Math.Sqrt(dx * dx + dz * dz); side[i] = V(dz / l, 0, -dx / l); }
        Func<int, double, double, double[]> at = delegate(int i, double off, double y) { return V(p[i][0] + side[i][0] * off, y, p[i][2] + side[i][2] * off); }; double run = 0;
        for (int i = 0; i + 1 < n; i++)
        {
            k.Face("BeltRubber", at(i, half, top), at(i, -half, top), at(i + 1, -half, top), at(i + 1, half, top)); double dx = p[i + 1][0] - p[i][0], dz = p[i + 1][2] - p[i][2]; run += Math.Sqrt(dx * dx + dz * dz);
            foreach (double s in new double[] { 1, -1 })
            {
                double o = half * s, e = (half + 0.45) * s; double[] a = at(i, e, 0), b = at(i + 1, e, 0), c = at(i, o, 0), d = at(i + 1, o, 0); // the cheek of the belt, its top and its inside
                if (s < 0) { double[] q = a; a = b; b = q; q = c; c = d; d = q; }
                k.Face(Green, V(b[0], 1.3, b[2]), V(a[0], 1.3, a[2]), V(a[0], 3.3, a[2]), V(b[0], 3.3, b[2])); k.Face(Green, V(a[0], 3.3, a[2]), V(c[0], 3.3, c[2]), V(d[0], 3.3, d[2]), V(b[0], 3.3, b[2])); k.Face(Dark, V(c[0], 2.6, c[2]), V(d[0], 2.6, d[2]), V(d[0], 3.3, d[2]), V(c[0], 3.3, c[2]));
                k.Bar(Gilt, at(i, (half + 0.44) * s, 3.28), at(i + 1, (half + 0.44) * s, 3.28), 0.17); k.Bar(Gilt, at(i, (half + 0.46) * s, 1.4), at(i + 1, (half + 0.46) * s, 1.4), 0.2);
                foreach (double h in new double[] { 0.25, 0.75 }) { double[] u = at(i, (half + 0.47) * s, 2.4), v = at(i + 1, (half + 0.47) * s, 2.4); k.Ball(Gilt, u[0] + (v[0] - u[0]) * h, 2.4, u[2] + (v[2] - u[2]) * h, 0.17, 0.17, 0.17, 7, 5); }
            }
            for (int r = 0; r < 3; r++) { double h = (r + 0.5) / 3; double[] u = at(i, -half, top + 0.02), v = at(i + 1, -half, top + 0.02), x = at(i, half, top + 0.02), y = at(i + 1, half, top + 0.02); k.Bar("SteelRail", V(u[0] + (v[0] - u[0]) * h, u[1], u[2] + (v[2] - u[2]) * h), V(x[0] + (y[0] - x[0]) * h, x[1], x[2] + (y[2] - x[2]) * h), 0.3); } // rollers
            if (i % 2 == 0) foreach (double s in new double[] { 1, -1 }) { double[] q = at(i, (half + 0.2) * s, 0); k.Box(Green, q[0] - 0.24, 0, q[2] - 0.24, q[0] + 0.24, 1.6, q[2] + 0.24, "dt"); k.Box(Gilt, q[0] - 0.36, 0, q[2] - 0.36, q[0] + 0.36, 0.28, q[2] + 0.36, "d"); }
            if (i % 2 == 1) { double[] a = at(i, -half, 1.3), b = at(i, half, 1.3); k.Bar(Dark, a, b, 0.22); }
        }
        k.Tube("SteelRail", V(-7 - half, 2.55, 12.6), V(-7 + half, 2.55, 12.6), 0.42, 0.42, 12, true);
        // the sorting machine (REF-001 D): enamel arch, clock, gears, chutes
        const double mx = 5, mz = 65; k.F = KitFrame.Facing(mx, 0, mz, 180, false); List<Opening> mouth = new List<Opening>(); mouth.Add(new Opening(-2.6, 2.6, 2.2, 7.4, 2.4)); k.Wall(Green, -5.6, 0, 5.6, 13, 0, mouth); k.Reveal(Dark, mouth[0], 0, 4, true); k.Face(Dark, V(-2.6, 2.2, -4), V(2.6, 2.2, -4), V(2.6, 7.4, -4), V(-2.6, 7.4, -4));
        k.Ring(Gilt, 0, 5.0, 2.6, 3.3, 0, 0.45, 0, 180, 16, 1); k.Box(Gilt, -3.3, 2.2, 0, -2.6, 5, 0.45, "b"); k.Box(Gilt, 2.6, 2.2, 0, 3.3, 5, 0.45, "b"); Frame(k, Gilt, -5.6, 0, 5.6, 13, 0, 0.35, 0.3); Rivets(k, -4.8, 4.8, 12.2, 0.05, 12); foreach (double u in new double[] { -4.9, 4.9 }) RivetsUp(k, u, 1, 11.4, 0.05, 10);
        k.Clock(0, 10.2, 0.05, 1.35, 9.2, 0.3); Gear(k, -3.9, 9.4, 0.1, 1.15, 12, Gilt); Gear(k, 3.9, 9.4, 0.1, 1.15, 12, CityKit.Copper); foreach (double u in new double[] { -4.6, 4.6 }) { k.Bar(Dark, V(u, 7, 0), V(u, 7, 1.5), 0.16); k.Lantern(u, 7, 1.4, 0.2, 0.9); }
        World(k); k.Box(Green, mx - 5.6, 0, mz, mx + 5.6, 13, mz + 11, "db"); foreach (double s in new double[] { -5.65, 5.65 }) { k.Box(Gilt, mx + s - 0.1, 6, mz + 0.4, mx + s + 0.1, 6.4, mz + 10.6); k.Box(Gilt, mx + s - 0.1, 12.4, mz, mx + s + 0.1, 13, mz + 11); }
        k.F = KitFrame.Facing(mx - 5.6, 0, mz, -90, false); foreach (double u in new double[] { 3.2, 7.8 }) { k.Picture("WindowLit_A", V(u - 1.2, 7.4, 0.05), V(u + 1.2, 7.4, 0.05), V(u + 1.2, 11, 0.05), V(u - 1.2, 11, 0.05)); Frame(k, Gilt, u - 1.4, 7.2, u + 1.4, 11.2, 0, 0.2, 0.15); } Gear(k, 5.5, 3.4, 0.05, 1.9, 16, Gilt); World(k);
        k.Tube(CityKit.Copper, V(mx - 3, 13, mz + 7), V(mx - 3, 19, mz + 7), 0.7, 0.7, 12, false); k.Tube(Gilt, V(mx - 3, 18.4, mz + 7), V(mx - 3, 19.4, mz + 7), 1.0, 1.1, 12, true); k.Tube(CityKit.Copper, V(mx + 3, 13, mz + 4), V(mx + 3, 15, mz + 4), 1.6, 1.2, 14, true); k.Tube(Gilt, V(mx + 3, 15, mz + 4), V(mx + 3, 15.5, mz + 4), 0.6, 0.6, 10, true);
        // the chute from the machine to the round sorter
        for (int i = 0; i < 8; i++) { double t = i / 8.0, u = (i + 1) / 8.0; Func<double, double[]> c = delegate(double q) { return V(mx - 5.6 - 6 * q, 6.4 - 2.6 * q, mz + 5.5); }; double[] a = c(t), b = c(u); k.Face("SteelRail", V(a[0], a[1], a[2] - 1.3), V(b[0], b[1], b[2] - 1.3), V(b[0], b[1], b[2] + 1.3), V(a[0], a[1], a[2] + 1.3)); foreach (double s in new double[] { -1.4, 1.4 }) k.Bar(Gilt, V(a[0], a[1] + 0.3, a[2] + s), V(b[0], b[1] + 0.3, b[2] + s), 0.36); }
        foreach (double s in new double[] { -1.2, 1.2 }) k.Box(Green, mx - 9.2, 0, mz + 5.5 + s - 0.2, mx - 8.8, 4.6, mz + 5.5 + s + 0.2, "dt");
    }

    // The round sorter: a turning table with parcels, brass rims and a lamp post in the middle.
    static void Carousel(CityKit k)
    {
        double[] o = V(0, 0, 0), up = V(0, 1, 0); k.Lathe(Green, o, up, 36, new double[] { 8.0, 0 }, new double[] { 8.0, 2.6 }, new double[] { 7.6, 2.6 }); k.Lathe("BeltRubber", o, up, 36, new double[] { 7.6, 2.5 }, new double[] { 3.4, 2.7 }); k.Lathe(Gilt, o, up, 36, new double[] { 8.15, 2.5 }, new double[] { 8.15, 3.1 }, new double[] { 7.6, 3.1 }, new double[] { 7.6, 2.5 }); k.Lathe(Gilt, o, up, 36, new double[] { 8.1, 0 }, new double[] { 8.1, 0.4 }, new double[] { 7.9, 0.5 });
        k.Lathe(Green, o, up, 20, new double[] { 3.4, 2.6 }, new double[] { 3.2, 4.4 }, new double[] { 1.2, 5.4 }, new double[] { 0.8, 9.6 }); k.Lathe(Gilt, o, up, 20, new double[] { 3.5, 2.6 }, new double[] { 3.5, 3.0 }, new double[] { 3.2, 3.1 }); k.Lathe(Gilt, o, up, 16, new double[] { 1.3, 5.3 }, new double[] { 1.35, 5.8 }, new double[] { 0.9, 6 });
        for (int i = 0; i < 12; i++) { double a = i * Math.PI / 6; k.F = KitFrame.Facing(Math.Sin(a) * 7.98, 0, Math.Cos(a) * 7.98, i * 30, false); Frame(k, Gilt, -1.7, 0.7, 1.7, 2.2, 0, 0.12, 0.1); } World(k);
        for (int i = 0; i < 4; i++) { double a = i * Math.PI / 2 + 0.4; k.Bar(Dark, V(0, 9, 0), V(Math.Cos(a) * 2.6, 9.4, Math.Sin(a) * 2.6), 0.2); k.Lantern(Math.Cos(a) * 2.6, 9.4, Math.Sin(a) * 2.6, 0.25, 1.1); } k.Ball(Gilt, 0, 9.9, 0, 0.6, 0.7, 0.6, 10, 8);
        k.Seed(77); for (int i = 0; i < 9; i++) { double a = i * 0.7 + 0.2, r = 5.6; Parcel(k, Math.Cos(a) * r, 2.62, Math.Sin(a) * r, k.Between(1.3, 2.0), k.Between(1.0, 1.9), k.Between(1.2, 1.7), k.Between(0, 180)); }
    }

    // The counter of the dispatch in the street hall (FLOW-02 D): timber, a brass edge, bell, stamp, ledger. The courier stands north of it.
    static void TerminalCounter(CityKit k)
    {
        k.F = KitFrame.Facing(-6, 0, 9.4, 180, false); const double h = 3.3, w = 5.6; // u runs west; the front looks at the courier
        k.Box(CityKit.Wood, -w, 0, -2.2, w, h - 0.3, 0, "d"); k.Box(Gilt, -w - 0.3, h - 0.3, -2.5, w + 0.3, h - 0.12, 0.35); k.Box(CityKit.Wood, -w - 0.2, h - 0.12, -2.4, w + 0.2, h, 0.25); k.Tube(Gilt, V(-w - 0.3, h - 0.06, 0.3), V(w + 0.3, h - 0.06, 0.3), 0.14, 0.14, 8, true); k.Box(Gilt, -w - 0.05, 0, -2.25, w + 0.05, 0.4, 0.08, "d");
        for (int i = 0; i < 5; i++) { double u = -w + 0.3 + i * 2.2; k.Box("WoodLight", u, 0.7, 0, u + 2.0, h - 0.6, 0.08, "b"); Frame(k, Gilt, u + 0.15, 0.85, u + 1.85, h - 0.75, 0.08, 0.07, 0.05); }
        k.Lathe(Gilt, V(-3.6, h, -0.7), V(0, 1, 0), 14, new double[] { 0.5, 0 }, new double[] { 0.5, 0.12 }, new double[] { 0.42, 0.14 }, new double[] { 0.34, 0.42 }, new double[] { 0.08, 0.56 }, new double[] { 0.08, 0.7 }, new double[] { 0, 0.72 }); // the bell
        k.Tube(CityKit.Wood, V(3.4, h, -0.7), V(3.4, h + 0.35, -0.7), 0.42, 0.42, 12, true); k.Tube(Gilt, V(3.4, h + 0.35, -0.7), V(3.4, h + 0.8, -0.7), 0.14, 0.12, 8, false); k.Ball(CityKit.Wood, 3.4, h + 0.98, -0.7, 0.26, 0.26, 0.26, 9, 7); // the stamp
        k.Colour("#5c1f24"); k.Box(CityKit.Paint, 1.0, h, -1.5, 2.7, h + 0.16, -0.3, "d"); k.Colour("#f0e6cd"); k.Box(CityKit.Paint, 1.08, h + 0.16, -1.44, 2.62, h + 0.24, -0.36, "d"); k.Box(CityKit.Paint, -2.6, h, -1.2, -1.7, h + 0.03, -0.4, "d");
        foreach (double u in new double[] { -w + 0.2, w - 0.2 }) { k.Tube(Gilt, V(u, h, -1.9), V(u, h + 7.4, -1.9), 0.13, 0.13, 8, false); k.Lantern(u, h + 5.6, -1.1, 0.2, 0.85); k.Bar(Gilt, V(u, h + 5.6, -1.9), V(u, h + 5.6, -1.1), 0.1); }
        k.Box(Dark, -w, h + 6.3, -2.05, w, h + 8.3, -1.75); foreach (double s in new double[] { 1, -1 }) { KitFrame f = k.F; double[] at = f.Point(V(0, 0, -1.9)); k.F = new KitFrame(at[0], at[1], at[2], f.U, f.Turn(V(0, 0, s))); Frame(k, Gilt, -w, h + 6.3, w, h + 8.3, 0.15, 0.16, 0.1); k.F = f; }
        World(k); // the glass awning between the counter and the mouth of the hall: a dry way that both phases hold
        const double x0 = -20.4, x1 = -12, z0 = 4.2, z1 = 12.7, low = 11.4, high = 12.7; GlassRoof(k, Clear, V(x0, low, z0), V(x1, low, z0), V(x1, high, z1), V(x0, high, z1));
        for (int i = 0; i <= 4; i++) { double x = x0 + (x1 - x0) * i / 4; k.Bar(Green, V(x, low, z0), V(x, high, z1), i % 4 == 0 ? 0.42 : 0.2); }
        k.Bar(Green, V(x0, low, z0), V(x1, low, z0), 0.5); k.Bar(Gilt, V(x0 - 0.1, low + 0.34, z0 - 0.1), V(x1, low + 0.34, z0 - 0.1), 0.16); k.Bar(Green, V(x0, high, z1), V(x1, high, z1), 0.42); k.Bar(Gilt, V(x0 - 0.1, low + 0.34, z0), V(x0 - 0.1, high + 0.34, z1), 0.16);
        for (int i = 0; i < 9; i++) { double x = x0 + 0.5 + i * 0.93; k.Bar(Gilt, V(x, low - 0.2, z0), V(x, low - 0.85, z0), 0.1); }
        foreach (double z in new double[] { z0 + 0.3, z1 - 0.3 }) { double y = z < 8 ? low : high; k.Box(Trim, x0 - 0.5, 0, z - 0.7, x0 + 0.9, 0.8, z + 0.7, "d"); k.Tube(Green, V(x0 + 0.2, 0.8, z), V(x0 + 0.2, y, z), 0.27, 0.22, 10, false); foreach (double c in new double[] { 1.3, 6.2, y - 1 }) k.Tube(Gilt, V(x0 + 0.2, c, z), V(x0 + 0.2, c + 0.3, z), 0.38, 0.38, 10, true); k.Bar(Green, V(x0 + 0.2, y - 2.6, z), V(x0 + 2.4, y - 0.1, z), 0.2); }
        k.Lantern(-16.2, low - 0.4, z0 + 3.4, 0.35, 1.3);
        World(k);
    }

    // --- trains -----------------------------------------------------------------------------------------------------

    static void Wheel(CityKit k, double x, double y, double z, double r, int spokes, double yaw)
    {
        k.F = KitFrame.Facing(x, y, z, yaw, false); k.Ring(Dark, 0, 0, r * 0.82, r, -0.3, 0.32, 0, 360, 22, 1); k.Ring(Gilt, 0, 0, r * 0.76, r * 0.84, 0.1, 0.36, 0, 360, 22, 1); k.Ring(Gilt, 0, 0, 0, r * 0.2, 0, 0.5, 0, 360, 10, 1); for (int i = 0; i < spokes; i++) { double a = i * 2 * Math.PI / spokes; k.Bar(Oxblood, V(Math.Cos(a) * r * 0.15, Math.Sin(a) * r * 0.15, 0.1), V(Math.Cos(a) * r * 0.8, Math.Sin(a) * r * 0.8, 0.1), 0.2); } World(k);
    }

    static void CarRoof(CityKit k, double half, double y, double rise, double z0, double z1, string m)
    {
        const int n = 10; for (int i = 0; i < n; i++) { double a = Math.PI * i / n, b = Math.PI * (i + 1) / n; double[] p = V(Math.Cos(a) * half, y + Math.Sin(a) * rise, 0), q = V(Math.Cos(b) * half, y + Math.Sin(b) * rise, 0); k.Face(m, V(p[0], p[1], z1), V(p[0], p[1], z0), V(q[0], q[1], z0), V(q[0], q[1], z1)); }
        foreach (double z in new double[] { z0, z1 }) { double[][] f = new double[n + 1][]; for (int i = 0; i <= n; i++) { double a = Math.PI * (z == z1 ? i : n - i) / n; f[i] = V(Math.Cos(a) * half, y + Math.Sin(a) * rise, z); } k.Face(Green, f); k.F = KitFrame.Facing(0, 0, z, z == z1 ? 0 : 180, false); k.Ring(Gilt, 0, y, half - 0.12, half + 0.06, -0.12, 0.12, 0, 180, n, rise / half); World(k); }
    }

    // The engine, front towards +z, 33 long with its tender: green and black, brass bands, a big lamp (WORLD-01 A, REF-006 C).
    static void Loco(CityKit k)
    {
        const double bv = 7.4, br = 3.15; double[] ax = V(0, 0, 1);
        k.Lathe(Dark, V(0, bv, -18), ax, 28, new double[] { br, 0 }, new double[] { br, 11 }); k.Lathe(Dark, V(0, bv, -7), ax, 28, new double[] { br + 0.08, 0 }, new double[] { br + 0.08, 4.2 }, new double[] { br - 0.3, 4.6 }, new double[] { 0, 4.6 });
        foreach (double z in new double[] { -17.6, -14.8, -12, -9.4, -7.1, -3.0 }) k.Lathe(Gilt, V(0, bv, z), ax, 28, new double[] { br + 0.02, 0 }, new double[] { br + 0.2, 0.06 }, new double[] { br + 0.2, 0.46 }, new double[] { br + 0.02, 0.5 });
        // the smokebox door
        k.Lathe(Gilt, V(0, bv, -2.42), ax, 26, new double[] { 2.55, 0 }, new double[] { 2.55, 0.2 }, new double[] { 2.25, 0.24 }); k.Lathe(Dark, V(0, bv, -2.4), ax, 26, new double[] { 2.25, 0.1 }, new double[] { 1.6, 0.55 }, new double[] { 0, 0.75 }); k.Lathe(Gilt, V(0, bv, -1.7), ax, 12, new double[] { 0.55, 0 }, new double[] { 0.5, 0.25 }, new double[] { 0, 0.4 }); for (int i = 0; i < 4; i++) { double a = i * Math.PI / 4; k.Bar(Gilt, V(Math.Cos(a) * 1.3, bv + Math.Sin(a) * 1.3, -1.55), V(-Math.Cos(a) * 1.3, bv - Math.Sin(a) * 1.3, -1.55), 0.12); } for (int i = 0; i < 12; i++) { double a = i * Math.PI / 6; k.Ball(Gilt, Math.Cos(a) * 2.8, bv + Math.Sin(a) * 2.8, -2.38, 0.13, 0.13, 0.1, 6, 4); }
        // the lamp
        k.Box(Dark, -0.9, bv + br - 0.1, -4.2, 0.9, bv + br + 0.5, -2.6); k.Lathe(Gilt, V(0, bv + br + 1.5, -4.3), ax, 20, new double[] { 0, 0 }, new double[] { 0.9, 0.2 }, new double[] { 1.15, 1.2 }, new double[] { 1.4, 2.2 }, new double[] { 1.4, 2.5 }, new double[] { 1.15, 2.5 }, new double[] { 1.05, 2.1 }); k.F = KitFrame.Facing(0, 0, -2.1, 0, false); k.Disc("LampLit", 0, bv + br + 1.5, 0, 1.12, 20); World(k);
        foreach (double u in new double[] { -3.2, 3.2 }) { k.Lathe(Gilt, V(u, 4.7, -1.4), ax, 14, new double[] { 0, 0 }, new double[] { 0.55, 0.15 }, new double[] { 0.75, 1.2 }, new double[] { 0.75, 1.4 }, new double[] { 0.6, 1.4 }); k.F = KitFrame.Facing(0, 0, -0.15, 0, false); k.Disc("LampLit", u, 4.7, 0, 0.62, 14); World(k); }
        // chimney, domes, whistle
        double[] up = V(0, 1, 0); double t = bv + br - 0.3; k.Lathe(Dark, V(0, t, -5.4), up, 20, new double[] { 1.5, 0 }, new double[] { 1.0, 0.7 }, new double[] { 1.05, 3.0 }, new double[] { 1.55, 3.9 }, new double[] { 1.55, 4.3 }, new double[] { 1.1, 4.3 }, new double[] { 1.0, 3.6 }, new double[] { 0, 3.6 }); k.Lathe(Gilt, V(0, t, -5.4), up, 20, new double[] { 1.62, 3.85 }, new double[] { 1.66, 4.35 }, new double[] { 1.5, 4.45 });
        k.Lathe(Gilt, V(0, t, -10.6), up, 20, new double[] { 1.5, 0 }, new double[] { 1.25, 0.5 }, new double[] { 1.2, 1.6 }, new double[] { 0.8, 2.3 }, new double[] { 0, 2.6 }); k.Lathe(Green, V(0, t, -13.6), up, 18, new double[] { 1.4, 0 }, new double[] { 1.1, 0.5 }, new double[] { 1.1, 1.3 }, new double[] { 0, 1.9 }); k.Lathe(Gilt, V(0, t, -13.6), up, 18, new double[] { 1.16, 0.9 }, new double[] { 1.2, 1.2 }, new double[] { 1.1, 1.3 }); k.Tube(Gilt, V(1, t, -16), V(1, t + 1.7, -16), 0.2, 0.26, 8, true);
        foreach (double u in new double[] { -1, 1 }) { k.Tube(Gilt, V(u * 3.35, bv + 1.5, -18), V(u * 3.35, bv + 1.5, -3.4), 0.12, 0.12, 6, true); foreach (double z in new double[] { -16, -12, -8, -4 }) k.Ball(Gilt, u * 3.3, bv + 1.5, z, 0.22, 0.22, 0.22, 6, 5); k.Tube(CityKit.Copper, V(u * 2.6, bv - 2.4, -17), V(u * 2.9, bv - 2.4, -6), 0.22, 0.22, 7, false); }
        // frame, running board, buffer beam, cow catcher
        k.Box(Dark, -2.9, 2.6, -19, 2.9, 4.2, -1.6); foreach (double u in new double[] { -1, 1 }) { double a = Math.Min(u * 2.8, u * 4.5), b = Math.Max(u * 2.8, u * 4.5); k.Box(Green, a, 4.1, -18.6, b, 4.5, -2.2); k.Box(Gilt, u * 4.5 - 0.1, 4.05, -18.6, u * 4.5 + 0.1, 4.55, -2.2); k.Box(Green, a, 1.5, -6.9, b, 3.9, -2.9); Frame3(k, u, 4.52); }
        k.Box(Oxblood, -4.5, 2.4, -1.9, 4.5, 4.3, -1.1); k.F = KitFrame.Facing(0, 0, -1.1, 0, false); Frame(k, Gilt, -4.5, 2.4, 4.5, 4.3, 0, 0.16, 0.1); World(k); foreach (double u in new double[] { -2.6, 2.6 }) { k.Tube(Dark, V(u, 3.3, -1.1), V(u, 3.3, 0.1), 0.35, 0.35, 10, false); k.Tube(Gilt, V(u, 3.3, 0.1), V(u, 3.3, 0.4), 0.8, 0.8, 14, true); }
        for (int i = -4; i <= 4; i++) { double s = 1 - Math.Abs(i) / 5.0; k.Bar(Dark, V(i * 0.98, 2.4, -1.4), V(i * 0.86, 0.5, -1.0 + s * 2.6), 0.3); } k.Bar(Gilt, V(-3.5, 0.55, -0.5), V(0, 0.55, 1.7), 0.34); k.Bar(Gilt, V(3.5, 0.55, -0.5), V(0, 0.55, 1.7), 0.34);
        // wheels and rods
        foreach (double s in new double[] { -1, 1 })
        {
            double yaw = s * 90; Wheel(k, s * 2.55, 1.65, -4.9, 1.5, 8, yaw); foreach (double z in new double[] { -9.3, -13.6, -17.6 }) Wheel(k, s * 2.55, 2.35, z, 2.05, 12, yaw); k.Bar("SteelRail", V(s * 3.2, 1.7, -17.6), V(s * 3.2, 1.7, -9.3), 0.42); k.Bar(Gilt, V(s * 3.45, 2.7, -6.6), V(s * 3.45, 1.7, -13.6), 0.3); foreach (double z in new double[] { -9.3, -13.6, -17.6 }) k.Tube(Gilt, V(s * 2.9, 1.7, z), V(s * 3.55, 1.7, z), 0.36, 0.36, 9, true);
        }
        // the cab
        const double c0 = -24.4, c1 = -18, ch = 11.4; k.Box(Dark, -4.2, 2.6, c0, 4.2, 4.2, c1); foreach (double s in new double[] { -1, 1 })
        {
            k.F = KitFrame.Facing(s * 4.4, 0, s > 0 ? c1 : c0, s * 90, false); double w = c1 - c0; List<Opening> holes = new List<Opening>(); holes.Add(new Opening(1.2, w - 1.2, 7.6, 10.4, 0.6)); k.Wall(Coachwork, 0, 3.6, w, ch, 0, holes); k.Picture("WindowLit_A", V(1.2, 7.6, -0.3), V(w - 1.2, 7.6, -0.3), V(w - 1.2, 10.4, -0.3), V(1.2, 10.4, -0.3)); Frame(k, Gilt, 1.0, 7.4, w - 1.0, 10.6, 0, 0.2, 0.14); k.Box(Gilt, w / 2 - 0.08, 7.6, -0.1, w / 2 + 0.08, 10.4, 0.1, "b"); Frame(k, Gilt, 0.4, 4.2, w - 0.4, 6.9, 0, 0.14, 0.08); k.Ring(Gilt, w / 2, 5.55, 0.55, 0.9, 0, 0.14, 0, 360, 14, 1); World(k);
        }
        foreach (double z in new double[] { c0, c1 }) { k.F = KitFrame.Facing(0, 0, z, z == c1 ? 0 : 180, false); k.Wall(Coachwork, -4.4, 3.6, 4.4, ch, 0, new List<Opening>()); if (z == c1) foreach (double u in new double[] { -3.7, 3.7 }) { k.Picture("WindowLit_B", V(u - 0.55, 8, 0.04), V(u + 0.55, 8, 0.04), V(u + 0.55, 10.4, 0.04), V(u - 0.55, 10.4, 0.04)); Frame(k, Gilt, u - 0.65, 7.9, u + 0.65, 10.5, 0, 0.1, 0.1); } World(k); }
        CarRoof(k, 4.9, ch, 1.9, c0 - 0.7, c1 + 0.9, Dark);
        // the tender
        const double d0 = -33.4, d1 = -25.2; k.Box(Coachwork, -4.1, 3.4, d0, 4.1, 8.6, d1, "t"); k.Box(Dark, -3.6, 2.2, d0 + 0.4, 3.6, 3.4, d1 - 0.3); foreach (double s in new double[] { -1, 1 }) { k.F = KitFrame.Facing(s * 4.1, 0, s > 0 ? d1 : d0, s * 90, false); Frame(k, Gilt, 0.4, 4.0, 7.8, 8.0, 0, 0.16, 0.1); World(k); foreach (double z in new double[] { -27.6, -31.4 }) Wheel(k, s * 2.55, 1.65, z, 1.5, 8, s * 90); k.Box(Gilt, s * 4.1 - 0.15, 8.5, d0, s * 4.1 + 0.15, 8.85, d1); }
        k.Box(Gilt, -4.1, 8.5, d0 - 0.1, 4.1, 8.85, d0 + 0.2); k.Seed(31); k.Colour("#22211f"); k.Box(CityKit.Paint, -3.9, 7.6, d0 + 0.2, 3.9, 8.0, d1); for (int i = 0; i < 16; i++) { k.Colour(i % 3 == 0 ? "#35322f" : "#232120"); double r = k.Between(0.7, 1.3); k.Ball(CityKit.Paint, k.Between(-2.9, 2.9), 8.0 + r * 0.3, k.Between(d0 + 1.2, d1 - 1), r, r * 0.8, r, 6, 4); }
    }

    static void Frame3(CityKit k, double s, double x) { k.F = KitFrame.Facing(s * x, 0, s > 0 ? -2.9 : -6.9, s * 90, false); Frame(k, Gilt, 0.2, 1.7, 3.8, 3.7, 0, 0.14, 0.1); World(k); }

    // A coach of 28 studs, middle at z = 0.
    static void Coach(CityKit k)
    {
        const double half = 4.25, l = 13.6, low = 3.2, high = 11; k.Box(Dark, -half + 0.4, 2.2, -l, half - 0.4, low, l); k.Box(Coachwork, -half, low, -l, half, high, l, "lr"); k.Seed(41);
        foreach (double s in new double[] { -1, 1 })
        {
            k.F = KitFrame.Facing(s * half, 0, s > 0 ? l : -l, s * 90, false); double w = 2 * l; List<Opening> holes = new List<Opening>(); double[] at = { 5.2, 8.4, 11.6, 15.6, 18.8, 22.0 }; foreach (double u in at) holes.Add(new Opening(u - 1.15, u + 1.15, 6.5, 9.9, 0.7)); k.Wall(Coachwork, 0, low, w, high, 0, holes);
            foreach (Opening o in holes) { k.Reveal(Dark, o, 0, 0.25, true); k.Picture("WindowLit_" + "ABC"[k.Pick(3)], V(o.U0, o.V0, -0.22), V(o.U1, o.V0, -0.22), V(o.U1, o.V1, -0.22), V(o.U0, o.V1, -0.22)); Frame(k, Gilt, o.U0 - 0.16, o.V0 - 0.16, o.U1 + 0.16, o.V1 + 0.16, 0, 0.16, 0.1); k.Box(Gilt, o.U0, 8.9, -0.2, o.U1, 9.02, 0.02, "b"); }
            foreach (double u in new double[] { 2.0, w - 2.0 }) { k.Box(Dark, u - 1.2, low + 0.1, 0, u + 1.2, 10.4, 0.12, "b"); Frame(k, Gilt, u - 1.2, low + 0.1, u + 1.2, 10.4, 0.1, 0.12, 0.1); k.Picture("WindowLit_B", V(u - 0.7, 6.9, 0.14), V(u + 0.7, 6.9, 0.14), V(u + 0.7, 9.8, 0.14), V(u - 0.7, 9.8, 0.14)); k.Ball(Gilt, u + 0.85, 6.0, 0.25, 0.14, 0.14, 0.14, 6, 4); k.Box(Dark, u - 1.3, 1.7, 0, u + 1.3, 1.95, 0.9); }
            k.Box(Gilt, 0, 5.75, 0, w, 5.9, 0.1, "b"); k.Box(Gilt, 0, 10.35, 0, w, 10.5, 0.1, "b"); k.Box(Gilt, 0, low, 0, w, low + 0.2, 0.14, "b"); Frame(k, Gilt, 3.8, 3.7, 12.3, 5.5, 0, 0.09, 0.07); Frame(k, Gilt, 14.9, 3.7, 23.4, 5.5, 0, 0.09, 0.07);
            // the emblem: a gold parcel in a ring
            k.Colour("#c9a14f"); k.Box(CityKit.Paint, w / 2 - 0.42, 7.75, 0, w / 2 + 0.42, 8.55, 0.14, "b"); k.Ring(Gilt, w / 2, 8.15, 0.72, 0.95, 0, 0.14, 0, 360, 16, 1); World(k); foreach (double z in new double[] { -10.6, -7.4, 7.4, 10.6 }) Wheel(k, s * 2.5, 1.65, z, 1.4, 8, s * 90); foreach (double z in new double[] { -9, 9 }) k.Box(Dark, s * 3.1 - 0.2, 1.2, z - 2.9, s * 3.1 + 0.2, 2.3, z + 2.9);
        }
        CarRoof(k, half + 0.35, high, 2.0, -l - 0.3, l + 0.3, Dark); for (int i = 0; i < 4; i++) { double z = -9 + i * 6; k.Tube(Gilt, V(0, high + 1.9, z), V(0, high + 2.7, z), 0.5, 0.42, 10, true); } foreach (double z in new double[] { -l - 0.5, l + 0.5 }) { k.Box(Dark, -1.4, 3.4, Math.Min(z, z > 0 ? l : -l), 1.4, 9.8, Math.Max(z, z > 0 ? l : -l)); foreach (double u in new double[] { -2.4, 2.4 }) k.Tube(Gilt, V(u, 3, z > 0 ? l : -l), V(u, 3, z), 0.4, 0.6, 10, true); }
    }

    // --- small things -----------------------------------------------------------------------------------------------

    // A black plaque with a gold border, hung from two rods; the words are a sign of the game. Middle of the board at the origin.
    static void Plaque(CityKit k, double wide, double high)
    {
        double u = wide / 2, v = high / 2; k.Colour("#14181a"); k.Box(CityKit.Paint, -u, -v, -0.2, u, v, 0.2); foreach (double yaw in new double[] { 0, 180 }) { k.F = KitFrame.Facing(0, 0, 0, yaw, false); Frame(k, Gilt, -u, -v, u, v, 0.2, 0.2, 0.14); Frame(k, Gilt, -u + 0.34, -v + 0.34, u - 0.34, v - 0.34, 0.2, 0.06, 0.04); } World(k);
        foreach (double x in new double[] { -u + 0.7, u - 0.7 }) { k.Tube(Dark, V(x, v, 0), V(x, v + 2.2, 0), 0.09, 0.09, 6, false); k.Ball(Gilt, x, v + 0.15, 0, 0.2, 0.2, 0.2, 7, 5); } k.Bar(Dark, V(-u, v + 2.2, 0), V(u, v + 2.2, 0), 0.22);
    }

    // The low brass rail that couriers vault over (FLOW-02 B): 8 wide, 2.6 high.
    static void VaultRail(CityKit k)
    {
        foreach (double u in new double[] { -3.9, 0, 3.9 }) { k.Box(Trim, u - 0.5, 0, -0.5, u + 0.5, 0.35, 0.5, "d"); k.Box(Green, u - 0.24, 0.35, -0.24, u + 0.24, 2.3, 0.24, "d"); k.Box(Gilt, u - 0.34, 1.2, -0.34, u + 0.34, 1.4, 0.34); if (u != 0) k.Ball(Gilt, u, 2.75, 0, 0.36, 0.36, 0.36, 9, 6); }
        k.Tube(Gilt, V(-3.9, 2.45, 0), V(3.9, 2.45, 0), 0.24, 0.24, 10, true); k.Bar(Green, V(-3.9, 1.3, 0), V(3.9, 1.3, 0), 0.14); k.Colour("#d9a92f"); k.Box(CityKit.Paint, -3.9, 0.06, -1.9, 3.9, 0.09, -1.5, "d"); k.Box(CityKit.Paint, -3.9, 0.06, 1.5, 3.9, 0.09, 1.9, "d");
    }

    static void HallLamp(CityKit k, double x, double z)
    {
        k.Lathe(Trim, V(x, 0, z), V(0, 1, 0), 10, new double[] { 0.95, 0 }, new double[] { 0.95, 0.5 }, new double[] { 0, 0.5 }); k.Lathe(Green, V(x, 0, z), V(0, 1, 0), 10, new double[] { 0.7, 0.5 }, new double[] { 0.55, 1.3 }, new double[] { 0.24, 1.7 }, new double[] { 0.19, 9.6 }); foreach (double y in new double[] { 1.5, 5.2, 8.8 }) k.Lathe(Gilt, V(x, y, z), V(0, 1, 0), 10, new double[] { 0.36, 0 }, new double[] { 0.36, 0.24 }, new double[] { 0.2, 0.3 });
        k.Bar(Green, V(x - 1.5, 9.4, z), V(x + 1.5, 9.4, z), 0.18); foreach (double s in new double[] { -1.4, 1.4 }) k.Lantern(x + s, 9.35, z, 0.2, 1.05); k.Ball(Gilt, x, 9.9, z, 0.28, 0.42, 0.28, 8, 6);
    }

    // Crates, parcels, trolleys, benches and plants, where they do not stand in the way.
    // A courier of the house, in the shape every player knows: blocky limbs, flat cap, goggles, teal waistcoat, satchel strap. One
    // mesh, coloured by its vertices. Front towards -z, feet at the origin.
    static void Porter(CityKit k, int kind)
    {
        string skin = new string[] { "#d9a06b", "#8a5a3a", "#e8bd93", "#6b4430", "#c98d5c" }[kind], vest = new string[] { "#27504d", "#2d4b40", "#27504d", "#5f2227", "#1f3f49" }[kind], shirt = new string[] { "#e9dfc8", "#d8cbb0", "#f1e9d6", "#e9dfc8", "#cfc3a8" }[kind], legs = new string[] { "#3a3430", "#4a3b2d", "#2f3337", "#3a3430", "#4b4032" }[kind], cap = new string[] { "#24433f", "#4b3a2a", "#24433f", "#3b1d20", "#22343c" }[kind];
        Action<string, double, double, double, double, double, double> b = delegate(string c, double x0, double y0, double z0, double x1, double y1, double z1) { k.Colour(c); k.Box(CityKit.Paint, x0, y0, z0, x1, y1, z1); };
        foreach (double s in new double[] { -1, 1 }) { double x0 = s < 0 ? -1 : 0.03, x1 = s < 0 ? -0.03 : 1; b(legs, x0, 0.5, -0.5, x1, 2, 0.5); b("#2a211b", x0 - 0.03, 0, -0.62, x1 + 0.03, 0.55, 0.54); b("#8a6a34", x0 - 0.04, 0.5, -0.56, x1 + 0.04, 0.6, 0.56); }
        b(shirt, -1, 2, -0.5, 1, 4, 0.5); b(vest, -1.04, 2.05, -0.56, -0.32, 3.95, 0.55); b(vest, 0.32, 2.05, -0.56, 1.04, 3.95, 0.55); b(vest, -0.4, 2.05, 0.2, 0.4, 3.95, 0.55); b(vest, -0.34, 2.05, -0.56, 0.34, 3.1, -0.3); b("#3a2a1c", -1.06, 2.0, -0.6, 1.06, 2.26, 0.6); b("#b08a45", -0.2, 1.98, -0.66, 0.2, 2.3, -0.58);
        foreach (double y in new double[] { 2.5, 2.8 }) b("#b08a45", -0.05, y, -0.62, 0.05, y + 0.1, -0.54); b("#7a2028", -0.16, 3.25, -0.6, 0.16, 3.85, -0.5); // buttons and a tie
        k.Colour("#6b4a2c"); k.Bar(CityKit.Paint, V(-0.9, 4.02, -0.58), V(0.95, 2.3, -0.62), 0.2); k.Bar(CityKit.Paint, V(-0.9, 4.02, 0.58), V(0.95, 2.3, 0.62), 0.2); b("#7a5633", 0.95, 1.5, -0.55, 1.35, 2.5, 0.55); b("#5e4025", 0.98, 2.1, -0.6, 1.4, 2.55, 0.6);
        // arms: carrying a parcel, holding a list, one hand on the cap, at rest
        bool carries = kind == 0 || kind == 3;
        foreach (double s in new double[] { -1, 1 })
        {
            double x0 = s < 0 ? -2 : 1.04, x1 = s < 0 ? -1.04 : 2;
            if (carries) { b(shirt, x0, 3.05, -1.3, x1, 4, 0.5); b(shirt, x0, 3.05, -1.75, x1, 3.95, -1.25); b(skin, x0 + 0.03, 3.08, -2.1, x1 - 0.03, 3.9, -1.7); }
            else if (kind == 1 && s > 0) { b(shirt, x0, 2.95, -0.5, x1, 4, 0.5); b(shirt, x0, 2.5, -1.3, x1, 3.3, 0.3); b(skin, x0 + 0.03, 2.54, -1.7, x1 - 0.03, 3.26, -1.25); b("#6b4a2c", 0.5, 3.2, -2.1, 1.75, 3.3, -0.9); b("#f2ead6", 0.58, 3.29, -2.0, 1.67, 3.34, -1.0); }
            else if (kind == 2 && s < 0) { b(shirt, x0, 3.1, -0.5, x1, 4.6, 0.5); b(shirt, x0 + 0.1, 4.5, -0.6, x1 + 0.2, 5.5, 0.3); b(skin, x0 + 0.25, 5.4, -0.65, x1 + 0.4, 5.95, 0.2); }
            else { b(shirt, x0, 2.6, -0.5, x1, 4, 0.5); b(skin, x0 + 0.02, 2, -0.48, x1 - 0.02, 2.62, 0.48); b("#3a2a1c", x0 - 0.02, 2.55, -0.52, x1 + 0.02, 2.75, 0.52); }
        }
        // the head: smooth, with a face that reads from afar
        k.Colour(skin); k.Lathe(CityKit.Paint, V(0, 4, 0), V(0, 1, 0), 18, new double[] { 0, 0 }, new double[] { 0.48, 0 }, new double[] { 0.6, 0.12 }, new double[] { 0.62, 1.0 }, new double[] { 0.5, 1.16 }, new double[] { 0, 1.2 });
        foreach (double s in new double[] { -1, 1 }) b("#1d1a18", s * 0.21 - 0.06, 4.52, -0.63, s * 0.21 + 0.06, 4.74, -0.55); b("#1d1a18", -0.17, 4.27, -0.6, 0.17, 4.32, -0.53); b("#1d1a18", -0.22, 4.31, -0.59, -0.16, 4.37, -0.52); b("#1d1a18", 0.16, 4.31, -0.59, 0.22, 4.37, -0.52);
        string hair = new string[] { "#4a2f1c", "#1d1714", "#8b4d22", "#1d1714", "#c9a14f" }[kind]; k.Colour(hair); k.Lathe(CityKit.Paint, V(0, 4.55, 0.07), V(0, 1, 0), 16, new double[] { 0.6, 0 }, new double[] { 0.66, 0.1 }, new double[] { 0.64, 0.5 }); if (kind == 3) k.Ball(CityKit.Paint, 0, 4.75, 0.75, 0.34, 0.36, 0.3, 10, 7);
        // cap with a peak, a badge and the goggles
        k.Colour(cap); k.Lathe(CityKit.Paint, V(0, 4.98, 0.02), V(0, 1, 0), 18, new double[] { 0.7, 0 }, new double[] { 0.7, 0.2 }, new double[] { 0.92, 0.32 }, new double[] { 0.86, 0.52 }, new double[] { 0.5, 0.66 }, new double[] { 0, 0.7 }); k.Lathe(CityKit.Paint, V(0, 4.98, -0.42), V(0, 1, 0), 16, new double[] { 0, -0.02 }, new double[] { 0.55, -0.04 }, new double[] { 0.56, 0.04 }, new double[] { 0, 0.08 });
        k.Colour("#b08a45"); k.Box(CityKit.Paint, -0.11, 5.05, -0.74, 0.11, 5.24, -0.66); foreach (double s in new double[] { -1, 1 }) { k.Colour("#b08a45"); k.Tube(CityKit.Paint, V(s * 0.24, 5.36, -0.72), V(s * 0.24, 5.32, -0.95), 0.2, 0.2, 10, false); k.Colour("#7fb0a8"); k.Tube(CityKit.Paint, V(s * 0.24, 5.34, -0.86), V(s * 0.24, 5.33, -0.92), 0.16, 0.16, 10, true); }
        if (carries) { b("#b98a55", -1.02, 2.95, -2.5, 1.02, 4.25, -0.72); b("#d9b179", -0.16, 2.93, -2.52, 0.16, 4.27, -0.7); b("#efe6d0", 0.35, 3.5, -2.53, 0.85, 3.9, -2.5); }
    }

    static void TerminalLife(CityKit k)
    {
        World(k); k.Seed(1501);
        foreach (double[] c in new double[][] { V(-28.6, 1.15, 37.6), V(-31.2, 0.95, 37.7), V(-29.9, 0.85, 35.4), V(-24.6, 1.2, 25.6), V(-24.8, 0.9, 22.9), V(-26.5, 1.1, 51.0), V(-24.1, 0.9, 51.4), V(-26.3, 0.9, 53.4), V(-34, 1.15, 62), V(-34.4, 0.95, 64.6), V(-31.6, 0.9, 62.6), V(11, 0.95, 68), V(-3.4, 1.1, 80), V(-1, 0.95, 80.4), V(29.8, 1.1, 40), V(30.2, 0.9, 42.4), V(34.2, 1.0, 66), V(-26, 1.05, 98), V(-28.4, 0.9, 98.4) }) Crate(k, c[0], 0.05, c[2], c[1], k.Between(-14, 14));
        Crate(k, -28.8, 2.35, 37.7, 0.85, 17); Crate(k, -24.7, 2.2, 25.5, 0.85, -12); Crate(k, -26.3, 2.05, 51.2, 0.8, 21); Crate(k, -34.1, 2.15, 62.2, 0.85, -18); Crate(k, -3.2, 2.05, 80.1, 0.8, 12);
        foreach (double[] p in new double[][] { V(-31, 1.95, 37.7), V(-32.6, 0.05, 35.9), V(-24.1, 1.7, 51.4), V(-22.4, 0.05, 26.6), V(-22.2, 0.05, 24.6), V(10.9, 1.78, 68), V(-1, 1.78, 80.3), V(30, 2.05, 40.1), V(-31.5, 1.7, 62.5), V(-28.4, 1.7, 98.4), V(-24, 0.05, 97) }) Parcel(k, p[0], p[1], p[2], k.Between(1.2, 1.8), k.Between(0.9, 1.5), k.Between(1.1, 1.6), k.Between(-40, 40));
        // two luggage trolleys
        foreach (double[] c in new double[][] { V(9.4, 20, 34.5), V(-20, -35, 88) }) { KitFrame f = k.F; k.F = KitFrame.Facing(c[0], 0, c[2], c[1], false); k.Box("WoodLight", -1.6, 1.0, -2.8, 1.6, 1.25, 2.8); k.Box(Green, -1.7, 0.8, -2.9, 1.7, 1.0, 2.9); foreach (double w in new double[] { -2.0, 2.0 }) foreach (double u in new double[] { -1.75, 1.75 }) { KitFrame g = k.F; double[] at = g.Point(V(u, 0.62, w)); k.F = new KitFrame(at[0], at[1], at[2], g.U, g.Turn(V(u > 0 ? 1 : -1, 0, 0))); k.Ring(Dark, 0, 0, 0.42, 0.6, -0.12, 0.12, 0, 360, 14, 1); k.Ring(Gilt, 0, 0, 0, 0.2, 0, 0.2, 0, 360, 8, 1); k.F = g; } foreach (double u in new double[] { -1.4, 1.4 }) k.Bar(Gilt, V(u, 1.2, -2.7), V(u, 4.2, -3.3), 0.16); k.Bar(Gilt, V(-1.4, 4.2, -3.3), V(1.4, 4.2, -3.3), 0.18); Parcel(k, -0.5, 1.25, 1.2, 1.9, 1.5, 1.8, 8); Parcel(k, 0.5, 1.25, -1, 1.7, 1.9, 1.7, -10); Parcel(k, -0.3, 2.75, 1.1, 1.4, 1.0, 1.3, 25); k.F = f; }
        foreach (double[] l in new double[][] { V(-24, 0, 17), V(8.6, 0, 19.6), V(32, 0, 34), V(-17.6, 0, 50.6), V(-9, 0, 58), V(11, 0, 84), V(-26, 0, 84), V(-9, 0, 104), V(32, 0, 76), V(32, 0, 100) }) HallLamp(k, l[0], l[2]);
        foreach (double[] b in new double[][] { V(-33, 0, 57), V(-33, 0, 80), V(32, 90, 50), V(32, 90, 56), V(32, 90, 88), V(10.2, -90, 96), V(10.2, -90, 90) }) Bench(k, b[0], b[2], b[1]);
        foreach (double[] t in new double[][] { V(-20.6, 0, 36.6), V(-10.8, 0, 26), V(-36, 0, 51), V(-22, 0, 104), V(11.4, 0, 110), V(-10, 0, 90), V(32, 0, 30.4) }) { k.Lathe(Trim, V(t[0], 0, t[2]), V(0, 1, 0), 14, new double[] { 1.7, 0 }, new double[] { 1.9, 1.7 }, new double[] { 1.6, 1.8 }, new double[] { 0, 1.7 }); k.Lathe(Gilt, V(t[0], 0, t[2]), V(0, 1, 0), 14, new double[] { 1.93, 1.5 }, new double[] { 2.0, 1.75 }, new double[] { 1.8, 1.85 }); for (int i = 0; i < 5; i++) { double a = i * 1.26; k.Bush(t[0] + Math.Cos(a) * 0.8, 1.6, t[2] + Math.Sin(a) * 0.8, 1.05, i % 2 == 0 ? "#f1e6d2" : null); } k.Bush(t[0], 2.4, t[2], 1.2, null); }
        // the hanging lamps of the hall
        foreach (double z in new double[] { 34, 58, 82, 106 }) foreach (double x in new double[] { -19, 7 }) { double top = Spring + (VaultB - 3.4) * Math.Sqrt(1 - Math.Pow((x - 1) / (VaultA - 3.4), 2)), y = 33; k.Tube(Dark, V(x, y, z), V(x, top, z), 0.12, 0.12, 6, false); k.F = new KitFrame(x, y, z, V(0, 0, -1), V(0, 1, 0)); RingBoth(k, Gilt, 0, 0, 2.5, 2.85, 0.16, 0, 360, 20, 1); World(k); for (int i = 0; i < 4; i++) { double a = i * Math.PI / 2 + Math.PI / 4, cx = Math.Cos(a) * 2.7, cz = Math.Sin(a) * 2.7; k.Bar(Dark, V(x, y + 2.6, z), V(x + cx, y, z + cz), 0.14); k.Lantern(x + cx, y, z + cz, 0.35, 1.5); } k.Ball(Gilt, x, y + 2.6, z, 0.5, 0.5, 0.5, 9, 6); }
        // banners of the couriers on the tall columns
        foreach (double z in new double[] { 34, 82 }) { k.F = KitFrame.Facing(-36.6, 0, z, 90, false); Standard(k, 0, 40, 0.4, 5, 13, "#1d4f4c"); } k.F = KitFrame.Facing(-24, 0, 106, 180, false); Standard(k, 0, Gallery - 1.4, 0.6, 3.6, 7.5, "#1d4f4c"); World(k);
        // the grille that keeps couriers off the outer track
        k.F = KitFrame.Facing(37.2, 0, 28, -90, false); double end = 102; for (double u = 0; u <= end; u += 6) { k.Box(Green, u - 0.25, 0, -0.25, u + 0.25, 8.6, 0.25, "d"); k.Ball(Gilt, u, 8.9, 0, 0.36, 0.42, 0.36, 8, 6); } for (double u = 0.75; u < end; u += 0.75) k.Box(Green, u - 0.06, 0.4, -0.06, u + 0.06, 7.8, 0.06, "dt"); foreach (double v in new double[] { 0.4, 4.2, 7.7 }) k.Box(v == 4.2 ? Gilt : Green, 0, v, -0.12, end, v + 0.24, 0.12, "lr"); World(k);
    }
}

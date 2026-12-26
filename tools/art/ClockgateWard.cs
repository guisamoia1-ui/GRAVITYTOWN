// ClockgateWard: the founding block of Old UPtown (GT-U01), west and behind the first street, composed with CityKit.
// References: REF-U01 (brick arches, striped canvas, stone parapet with a copper rail, terraces beyond), REF-001 A (clock
// tower over an arch, square with trees and lamps), REF-001 B (nets over the street, cafe tables), REF-008 A (rings on
// the walls), VHS-01B (market street under the nets) and VHS-04B (the clock over the street).
//
// World coordinates, in studs. The square is x -88..-50, z -44..44; the tower stands at (-72, -16); the market is its south
// side; the glass arcade runs behind the north row, x -50..14, z -31.4..-24.6, and joins the shelter by a passage through
// the dispatch hall. What is covered is stable (zones in the district file); what is open obeys the gravity of the minute.
// Solid boxes are in src/gt002/art/districts/clockgate-square.json. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    const double TowerX = -72, TowerZ = -16, West = -88, NetHeight = 46;

    static bool BuildWard(CityKit k, string name)
    {
        switch (name)
        {
            case "SquareFloor": SquareFloor(k); break;
            case "Belvedere": Belvedere(k); break;
            case "ClockTower": ClockTower(k); break;
            case "TowerBridge": TowerBridge(k); break;
            case "SquareNorth": SquareNorth(k); break;
            case "SquareSouth": SquareSouth(k); break;
            case "MarketHall": MarketHall(k); break;
            case "GlassArcade": GlassArcade(k); break;
            case "TinkerRow": TinkerRow(k); break;
            case "ShaftRow": ShaftRow(k); break;
            case "SquareNet": SquareNet(k); break;
            case "SquareLife": SquareLife(k); break;
            case "YardLife": YardLife(k); break;
            case "SkylineAirship": World(k); Airship(k, 230, 1.0); break; // it flies: the client moves it round the town
            case "Arrival": Arrival(k); break;
            case "StreetClock": StreetClock(k); break;
            case "CrateLoose": TrialCrate(k, 0); break;
            case "CrateTied": TrialCrate(k, 1); break;
            case "CrateFixed": TrialCrate(k, 2); break;
            default: return false;
        }
        return true;
    }

    static void World(CityKit k) { k.F = KitFrame.Facing(0, 0, 0, 0, false); }

    // A flat frame on the floor: u = east, v = north, w = up. For rings and discs that lie down.
    static void Lying(CityKit k, double x, double y, double z) { k.F = new KitFrame(x, y, z, V(0, 0, -1), V(0, 1, 0)); }

    // --- small things that repeat -----------------------------------------------------------------------------------

    static void LampPost(CityKit k, double x, double y, double z)
    {
        k.Box(CityKit.Stone, x - 0.55, y, z - 0.55, x + 0.55, y + 0.7, z + 0.55, "d");
        k.Tube(CityKit.Petrol, V(x, y + 0.7, z), V(x, y + 2.2, z), 0.34, 0.22, 8, false); k.Tube(CityKit.Petrol, V(x, y + 2.2, z), V(x, y + 9.6, z), 0.17, 0.13, 8, false);
        foreach (double h in new double[] { 2.1, 7.6 }) k.Tube(CityKit.Brass, V(x, y + h, z), V(x, y + h + 0.22, z), 0.3, 0.3, 8, true);
        k.Bar(CityKit.Petrol, V(x - 1.35, y + 9.1, z), V(x + 1.35, y + 9.1, z), 0.16); k.Ball(CityKit.Brass, x, y + 9.8, z, 0.2, 0.3, 0.2, 7, 4);
        foreach (double s in new double[] { -1.25, 1.25 }) k.Lantern(x + s, y + 9.05, z, 0.25, 0.85);
    }

    static void Bench(CityKit k, double x, double z, double yaw)
    {
        KitFrame before = k.F; At(k, x, 0, z, yaw, false);
        for (int i = 0; i < 3; i++) k.Box("WoodLight", -2, 1.55, -0.75 + i * 0.5, 2, 1.7, -0.35 + i * 0.5);
        for (int i = 0; i < 2; i++) k.Box("WoodLight", -2, 2.15 + i * 0.6, -1.0, 2, 2.6 + i * 0.6, -0.85);
        foreach (double u in new double[] { -1.7, 1.7 }) { k.Box(CityKit.Petrol, u - 0.1, 0, -0.95, u + 0.1, 1.55, -0.7, "dt"); k.Box(CityKit.Petrol, u - 0.1, 0, 0.45, u + 0.1, 1.55, 0.7, "dt"); k.Box(CityKit.Petrol, u - 0.1, 1.35, -0.95, u + 0.1, 1.55, 0.7); k.Box(CityKit.Petrol, u - 0.1, 1.55, -1.1, u + 0.1, 3.3, -1.0); }
        k.F = before;
    }

    // A strapped timber crate with brass corners (REF-005, REF-U01); s is half its width.
    static void Crate(CityKit k, double x, double y, double z, double s, double yaw)
    {
        KitFrame before = k.F; At(k, x, y, z, yaw, false);
        double h = s * 1.8, t = 0.07, b = s * 0.24, m = s * 0.42;
        k.Box("WoodLight", -s, 0, -s, s, h, s, "d");
        for (int side = 0; side < 4; side++)
        {
            k.F = KitFrame.Facing(x, y, z, yaw + side * 90, false);
            k.Box(CityKit.Wood, -s, 0, s, s, b, s + t, "bd"); k.Box(CityKit.Wood, -s, h - b, s, s, h, s + t, "b"); foreach (double a in new double[] { -s, s - b }) k.Box(CityKit.Wood, a, b, s, a + b, h - b, s + t, "bdt");
            k.Face(CityKit.Wood, V(-s + b, b, s + 0.03), V(-s + b * 1.9, b, s + 0.03), V(s - b, h - b * 1.9, s + 0.03), V(s - b, h - b, s + 0.03), V(s - b * 1.9, h - b, s + 0.03), V(-s + b, b * 1.9, s + 0.03));
            foreach (double a in new double[] { -1, 1 }) { k.Face(CityKit.Brass, a < 0 ? V(-s, h, s + t + 0.01) : V(s, h, s + t + 0.01), a < 0 ? V(-s, h - m, s + t + 0.01) : V(s - m, h, s + t + 0.01), a < 0 ? V(-s + m, h, s + t + 0.01) : V(s, h - m, s + t + 0.01)); }
            if (side % 2 == 0) { k.Colour("#7a4526"); k.Box(CityKit.Paint, -s * 0.16, 0, s + t, s * 0.16, h + 0.04, s + t + 0.05, "bdt"); k.Box(CityKit.Brass, -s * 0.22, h * 0.56, s + t + 0.03, s * 0.22, h * 0.74, s + t + 0.09, "b"); }
        }
        k.F = KitFrame.Facing(x, y, z, yaw, false); k.Colour("#7a4526"); k.Box(CityKit.Paint, -s * 0.16, h, -s - t - 0.05, s * 0.16, h + 0.05, s + t + 0.05, "bdf");
        k.F = before;
    }

    static void Barrel(CityKit k, double x, double z, double r, bool fruit)
    {
        double h = r * 2.5;
        k.Tube(CityKit.Wood, V(x, 0, z), V(x, h / 2, z), r * 0.86, r, 10, false); k.Tube(CityKit.Wood, V(x, h / 2, z), V(x, h, z), r, r * 0.86, 10, true);
        foreach (double v in new double[] { 0.12, 0.8 }) k.Tube(CityKit.Iron, V(x, h * v, z), V(x, h * v + 0.14, z), r * 0.97, r * 0.99, 10, false);
        if (fruit) Heap(k, x, h, z, r * 0.7);
    }

    static readonly string[] Produce = { "#c4392c", "#e58a2c", "#d9b93a", "#7fa04a", "#8d4a86" };

    static void Heap(CityKit k, double x, double y, double z, double r)
    {
        bool before = k.Small; k.Small = true;
        string colour = Produce[k.Pick(5)];
        for (int i = 0; i < 6; i++) { k.Colour(colour); if (k.Next() < 0.3) k.Dim(0.85); double g = i * 1.05, d = i == 5 ? 0 : r * 0.62; k.Ball(CityKit.Paint, x + Math.Cos(g) * d, y + (i == 5 ? r * 0.5 : r * 0.22), z + Math.Sin(g) * d, r * 0.42, r * 0.42, r * 0.42, 6, 4); }
        k.Small = before;
    }

    // An open box of produce on a slope, as on a market table.
    static void Tray(CityKit k, double u, double v, double w)
    {
        bool before = k.Small; k.Small = true;
        k.Box("WoodLight", u - 0.62, v, w - 0.5, u + 0.62, v + 0.42, w + 0.5, "dt"); k.Face(CityKit.Wood, V(u - 0.6, v + 0.3, w + 0.48), V(u + 0.6, v + 0.3, w + 0.48), V(u + 0.6, v + 0.3, w - 0.48), V(u - 0.6, v + 0.3, w - 0.48));
        string colour = Produce[k.Pick(5)];
        for (int i = 0; i < 6; i++) { k.Colour(colour); if (k.Next() < 0.35) k.Dim(0.84); k.Ball(CityKit.Paint, u - 0.38 + (i % 3) * 0.38, v + 0.46 + k.Next() * 0.08, w - 0.22 + (i / 3) * 0.42, 0.2, 0.2, 0.2, 6, 4); }
        k.Small = before;
    }

    // A tree in a ring of stone, with a round bench of its edge.
    static void SquareTree(CityKit k, double x, double z, double size)
    {
        double y = 0.05;
        k.Tube(CityKit.Stone, V(x, y, z), V(x, y + 1.5, z), 2.5 * size, 2.5 * size, 16, false); k.Tube(CityKit.Stone, V(x, y + 1.5, z), V(x, y + 1.75, z), 2.75 * size, 2.75 * size, 16, true); k.Tube(CityKit.Wood, V(x, y + 1.76, z), V(x, y + 1.8, z), 2.1 * size, 2.1 * size, 14, true);
        k.Tube(CityKit.Wood, V(x, y + 1.6, z), V(x + 0.3, y + 9.5 * size, z + 0.2), 0.55 * size, 0.3 * size, 8, false);
        for (int i = 0; i < 3; i++) { double g = i * 2.1 + 0.4; k.Tube(CityKit.Wood, V(x + 0.2, y + (6.8 + i * 0.6) * size, z + 0.1), V(x + Math.Cos(g) * 2.6 * size, y + (10.2 + i * 0.4) * size, z + Math.Sin(g) * 2.6 * size), 0.24 * size, 0.1 * size, 6, false); }
        // the crown: a few big clumps and many small ones over them, high enough to walk and look under
        for (int i = 0; i < 7; i++)
        {
            double g = i * 1.05, d = i == 6 ? 0 : 2.3 * size, r = (i == 6 ? 2.6 : k.Between(1.9, 2.2)) * size;
            k.Ball(CityKit.Leaf, x + 0.3 + Math.Cos(g) * d, y + (i == 6 ? 12.4 : 10.9 + k.Between(-0.3, 0.5)) * size, z + 0.2 + Math.Sin(g) * d, r, r * 0.78, r, 12, 8);
        }
        for (int i = 0; i < 16; i++)
        {
            double g = i * 2.4, up = k.Between(-0.35, 0.95), d = (3.6 - Math.Max(0, up) * 1.7) * size, r = k.Between(0.85, 1.3) * size;
            k.Ball(CityKit.Leaf, x + 0.3 + Math.Cos(g) * d, y + (11.3 + up * 2.5) * size, z + 0.2 + Math.Sin(g) * d, r, r * 0.8, r, 9, 6);
        }
        for (int i = 0; i < 7; i++) { double g = i * 0.9; k.Bush(x + Math.Cos(g) * 1.35 * size, y + 1.6, z + Math.Sin(g) * 1.35 * size, 0.55, i % 2 == 0 ? Flowers[k.Pick(4)] : null); }
    }

    // A brass ring on an enamel post: the couriers' anchor, at the height the hand finds it. The gameplay part is separate.
    static void RingPost(CityKit k, double x, double z)
    {
        k.Box(CityKit.Stone, x - 0.5, 0, z - 0.5, x + 0.5, 0.5, z + 0.5, "d"); k.Tube(CityKit.Petrol, V(x, 0.5, z), V(x, 3.6, z), 0.2, 0.16, 8, false); k.Ball(CityKit.Brass, x, 3.7, z, 0.26, 0.26, 0.26, 8, 5);
        KitFrame before = k.F; At(k, x, 4.5, z, 90, false);
        k.Ring(CityKit.Brass, 0, 0, 0.52, 0.78, -0.13, 0.13, 0, 360, 16, 1); k.F = KitFrame.Facing(x, 4.5, z, -90, false); k.Ring(CityKit.Brass, 0, 0, 0.52, 0.78, -0.13, 0.13, 0, 360, 16, 1);
        k.F = before;
    }

    // --- the ground of the square -----------------------------------------------------------------------------------

    static void Way(CityKit k, double x0, double z0, double x1, double z1, double y)
    {
        // brass inlay between two iron edges, square to the axes
        bool along = Math.Abs(x1 - x0) > Math.Abs(z1 - z0);
        double a = 0.3, b = 0.13;
        if (along) { Flat(k, CityKit.Iron, Math.Min(x0, x1), z0 - a, Math.Max(x0, x1), z0 + a, y); Flat(k, CityKit.Brass, Math.Min(x0, x1), z0 - b, Math.Max(x0, x1), z0 + b, y + 0.02); }
        else { Flat(k, CityKit.Iron, x0 - a, Math.Min(z0, z1), x0 + a, Math.Max(z0, z1), y); Flat(k, CityKit.Brass, x0 - b, Math.Min(z0, z1), x0 + b, Math.Max(z0, z1), y + 0.02); }
    }

    static void Curve(CityKit k, double x, double z, double r, double from, double to, double y)
    {
        Lying(k, x, y, z);
        k.Ring(CityKit.Iron, 0, 0, r - 0.3, r + 0.3, -0.02, 0, from, to, 12, 1); k.Ring(CityKit.Brass, 0, 0, r - 0.13, r + 0.13, -0.02, 0.02, from, to, 12, 1); World(k);
    }

    static void SquareFloor(CityKit k)
    {
        World(k);
        Flat(k, "StonePaving", West, -44, -50, 44, 0.05);
        // the street's two lines go on into the square: north to the tower, south to the market
        const double y = 0.075;
        Way(k, -50, -1.55, -56, -1.55, y); Way(k, -50, 1.55, -56, 1.55, y);
        Curve(k, -56, -8.55, 7, 180, 270, y); Way(k, -63, -8.55, -63, -16, y); Way(k, -63, -16, -65.4, -16, y); // u = east, v = north
        Curve(k, -56, 8.55, 7, 90, 180, y); Way(k, -63, 8.55, -63, 27, y);
        // the round of the square: cream brick, stone and brass, with the couriers' star in the middle
        const double cx = -66, cz = 8;
        Lying(k, cx, 0.055, cz);
        k.Ring("BrickCream", 0, 0, 7.4, 11.2, -0.05, 0.02, 0, 360, 40, 1); k.Ring(CityKit.Stone, 0, 0, 11.2, 11.9, -0.05, 0.03, 0, 360, 40, 1); k.Ring(CityKit.Stone, 0, 0, 6.8, 7.4, -0.05, 0.03, 0, 360, 36, 1);
        for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6, x = Math.Cos(g), z = Math.Sin(g), t = i % 3 == 0 ? 0.3 : 0.14; k.Face(CityKit.Brass, V(x * 7.7 + z * t, z * 7.7 - x * t, 0.045), V(x * 10.9 + z * t, z * 10.9 - x * t, 0.045), V(x * 10.9 - z * t, z * 10.9 + x * t, 0.045), V(x * 7.7 - z * t, z * 7.7 + x * t, 0.045)); }
        World(k);
        // drains by the shop fronts
        foreach (double z in new double[] { -36, 22 }) foreach (double x in new double[] { -78, -58 }) { Flat(k, CityKit.Copper, x - 1.5, z - 0.8, x + 1.5, z + 0.8, 0.075); for (int i = 0; i < 8; i++) Flat(k, CityKit.Iron, x - 1.3 + i * 0.34, z - 0.62, x - 1.12 + i * 0.34, z + 0.62, 0.085); }
        foreach (double[] a in new double[][] { V(-59.5, 0, -7), V(-59.5, 0, 18), V(-79.5, 0, 18), V(-79.5, 0, -5) }) RingPost(k, a[0], a[2]);
        SquareTree(k, cx, cz, 1.0);
        foreach (double z in new double[] { -40.2, -33.8, 23.5 }) foreach (double x in new double[] { -84, -54.6 }) if (z != 23.5 || x > -80) LampPost(k, x, 0, z);
        LampPost(k, -54.6, 0, -11); LampPost(k, -54.6, 0, 12);
    }

    // The west edge: stone parapet with a copper rail, and the green walk under its pergola. The city beyond it is the view.
    static void Belvedere(CityKit k)
    {
        k.F = KitFrame.Facing(West + 0.6, 0, 0, 90, false); // u runs along -z
        double[] piers = { -43.4, -31, -21, -11.1, -0.9, 7, 14.9, 23.1, 33, 43.4 }; // open at 3 and 6, the way up to the Roofline by its shaft and by its tower, and at 0, the stair to Millrace
        k.Seed(401);
        for (int i = 0; i < piers.Length; i++)
        {
            double u = piers[i];
            k.Box(CityKit.Stone, u - 0.9, 0, -0.6, u + 0.9, 3.1, 0.7, "d"); k.Box(CityKit.Stone, u - 1.1, 3.1, -0.8, u + 1.1, 3.5, 0.9); k.Box(CityKit.Stone, u - 1.05, 0, -0.75, u + 1.05, 0.6, 0.85, "d");
            k.Ring(CityKit.Brass, u, 1.75, 0.34, 0.5, 0.72, 0.86, 0, 360, 14, 1); k.Box(CityKit.Brass, u - 0.22, 2.1, 0.7, u + 0.22, 2.6, 0.9, "b");
            if (i + 1 < piers.Length && i != 0 && i != 3 && i != 6) { k.Railing(u + 0.95, piers[i + 1] - 0.95, 0.3, 0, 2.9, 2.1); k.Box(CityKit.Stone, u + 0.9, 0, -0.35, piers[i + 1] - 0.9, 0.35, 0.35, "dlr"); }
        }
        // the pergola: x -87..-81.2, z -23..27
        World(k); k.Seed(403);
        const double top = 9.6;
        for (int i = 0; i <= 8; i++)
        {
            double z = -23 + i * 6.25;
            foreach (double x in new double[] { -86.6, -81.5 })
            {
                if (x > -82 ? z > -21 && z < -11 || z > 26 : i == 1 || i == 5) continue; // the way to the tower and the two ways to the Roofline; at the market its own post carries the corner
                k.Box(CityKit.Stone, x - 0.55, 0, z - 0.55, x + 0.55, 1.5, z + 0.55, "d"); k.Tube(CityKit.Petrol, V(x, 1.5, z), V(x, top, z), 0.24, 0.19, 8, false); k.Box(CityKit.Brass, x - 0.32, top - 1.1, z - 0.32, x + 0.32, top - 0.9, z + 0.32);
            }
            k.F = KitFrame.Facing(-86.6, 0, z, 0, false); if (i != 1 && i != 5) Bracket(k, 1, top - 2.2, top, 1.9); k.F = KitFrame.Facing(-81.5, 0, z, 0, false); if (!(z > -21 && z < -11 || z > 26)) Bracket(k, -1, top - 2.2, top, 1.9); World(k);
            k.Box(CityKit.Petrol, -87.5, top, z - 0.18, -80.6, top + 0.5, z + 0.18);
            k.Lantern(-84.1, top, z, 0.5, 0.75);
        }
        foreach (double x in new double[] { -86.6, -81.5 }) k.Box(CityKit.Petrol, x - 0.18, top - 0.35, -23.6, x + 0.18, top, 27.6, "t");
        for (double z = -23.4; z < 27.6; z += 1.56) k.Box("WoodLight", -87.7, top + 0.5, z - 0.16, -80.4, top + 0.8, z + 0.16, "d");
        GlassRoof(k, V(-87.6, top + 0.86, 27.6), V(-80.5, top + 0.86, 27.6), V(-80.5, top + 0.86, -23.5), V(-87.6, top + 0.86, -23.5));
        for (int i = 0; i < 34; i++)
        {
            double z = k.Between(-23, 27), x = k.Between(-87, -81), s = k.Between(0.8, 1.35);
            k.Ball(CityKit.Leaf, x, top + 1.05, z, s * 1.2, s * 0.5, s * 1.2, 7, 4);
            if (i % 2 == 0) { k.Colour(i % 4 == 0 ? "#c9a4d8" : "#f3ead6"); double fall = k.Between(0.6, 1.3); k.Tube(CityKit.Paint, V(x, top + 0.6, z), V(x, top + 0.6 - fall, z), 0.24, 0.05, 6, false); }
        }
        foreach (double z in new double[] { -9.5, 8.6, 17.5 }) k.Bush(-86.7, 1.3, z + 3.1, 0.9, "#f3ead6");
        // a glass roof between the pergola and the west arch of the tower, so the covered way has no gap
        foreach (double z in new double[] { -20.8, -16, -11.2 }) k.Box(CityKit.Petrol, -81.6, top, z - 0.16, -78.3, top + 0.4, z + 0.16);
        k.Box(CityKit.Petrol, -78.7, top - 0.3, -20.9, -78.4, top + 0.4, -11.1); GlassRoof(k, V(-80.5, top + 0.5, -11), V(-78.2, top + 0.5, -11), V(-78.2, top + 0.5, -21), V(-80.5, top + 0.5, -21)); k.Lantern(-79.9, top, -16, 0.5, 0.75);
        // seats with the view at their back
        foreach (double z in new double[] { -4.4, 14, 20.6 }) Bench(k, -85.4, z, 90);
    }

    // --- the clock tower --------------------------------------------------------------------------------------------

    static void ClockTower(CityKit k)
    {
        const double half = 6.5, shaft = 5.6, inner = 3.6, first = 15;
        k.Seed(421);
        for (int side = 0; side < 4; side++)
        {
            double yaw = side * 90, a = yaw * Math.PI / 180, fx = Math.Sin(a), fz = Math.Cos(a);
            // ground: an arch as deep as its pier
            k.F = KitFrame.Facing(TowerX + fx * half, 0, TowerZ + fz * half, yaw, false);
            Opening arch = new Opening(-inner, inner, 0, 10.4, inner);
            List<Opening> one = new List<Opening>(); one.Add(arch);
            k.Wall("BrickRed", -half, 0, half, first, 0, one); k.Reveal(CityKit.Stone, arch, 0, half - inner, false);
            k.Ring(CityKit.Stone, 0, arch.Spring, inner, inner + 0.7, -0.02, 0.3, 0, 180, 14, 1); k.Box(CityKit.Stone, -0.45, 10.2, 0, 0.45, 11.6, 0.5, "b");
            k.Quoins(-half, 1.6, first - 1.4, 0, 1); k.Quoins(half, 1.6, first - 1.4, 0, -1);
            foreach (double u in new double[] { -half, inner }) { k.Box(CityKit.Stone, u - 0.1, 0, 0, u + half - inner + 0.1, 1.5, 0.35, "bd"); k.Box(CityKit.Stone, u, arch.Spring - 0.25, 0, u + half - inner, arch.Spring + 0.2, 0.22, "b"); }
            k.Cornice(-half - 0.3, half + 0.3, first - 1.2, 0, 1.2, true);
            foreach (double u in new double[] { -5.0, 5.0 }) { k.Bar(CityKit.Iron, V(u, 9.4, 0), V(u, 9.4, 1.3), 0.13); k.Lantern(u, 9.4, 1.2, 0.35, 0.95); }
            // the room under the tower: the inside of the arches and a timber ceiling
            k.F = KitFrame.Facing(TowerX + fx * inner, 0, TowerZ + fz * inner, yaw + 180, false);
            k.Wall("BrickCream", -inner, 0, inner, 11.4, 0, one);
            // upper stages
            k.F = KitFrame.Facing(TowerX + fx * shaft, 0, TowerZ + fz * shaft, yaw, false);
            List<Opening> holes = new List<Opening>();
            foreach (double u in new double[] { -2.2, 2.2 }) { holes.Add(new Opening(u - 0.95, u + 0.95, 18.4, 24.6, 0.95)); holes.Add(new Opening(u - 0.85, u + 0.85, 46.5, 52.4, 0.85)); }
            k.Wall("BrickRed", -shaft, first, shaft, 57, 0, holes);
            foreach (Opening o in holes) k.Window(o, 0, CityKit.Petrol, 2, 3, true);
            foreach (double u in new double[] { -shaft, shaft - 1.0 }) { k.Box(CityKit.Stone, u, first, 0, u + 1.0, 56, 0.35, "bdt"); }
            k.Box(CityKit.Stone, -shaft, 26.6, 0, shaft, 27.6, 0.55, "blr"); k.Box(CityKit.Stone, -shaft, 42.8, 0, shaft, 43.8, 0.55, "blr");
            // the dial: a frame of stone, a copper rim, and the minute between two flips around it. The hand is drawn by the game.
            k.Box(CityKit.Stone, -5.0, 30.0, 0, 5.0, 40.4, 0.25, "b");
            k.Tube(CityKit.Copper, V(0, 35.2, 0.2), V(0, 35.2, 0.75), 4.75, 4.75, 32, false); k.Ring(CityKit.Brass, 0, 35.2, 4.25, 4.78, 0.3, 0.85, 0, 360, 32, 1);
            k.Colour("#ffe7b4"); k.Disc(CityKit.Paint, 0, 35.2, 0.6, 4.3, 32);
            k.Colour("#d98a3a"); k.Ring(CityKit.Paint, 0, 35.2, 3.15, 4.2, 0.6, 0.62, 90, 150, 8, 1); k.Colour("#b83a24"); k.Ring(CityKit.Paint, 0, 35.2, 3.15, 4.2, 0.61, 0.63, 90, 120, 5, 1);
            for (int i = 0; i < 60; i++)
            {
                double g = i * Math.PI / 30, x = Math.Sin(g), y = Math.Cos(g), t = i % 15 == 0 ? 0.16 : i % 5 == 0 ? 0.1 : 0.035, from = i % 5 == 0 ? 3.2 : 3.75;
                k.Colour("#2a2723"); k.Face(CityKit.Paint, V(x * from - y * t, 35.2 + y * from + x * t, 0.64), V(x * from + y * t, 35.2 + y * from - x * t, 0.64), V(x * 4.12 + y * t, 35.2 + y * 4.12 - x * t, 0.64), V(x * 4.12 - y * t, 35.2 + y * 4.12 + x * t, 0.64));
            }
            // the gallery slab on its brackets
            k.Cornice(-shaft - 0.1, shaft + 0.1, 55.4, 0, 1.6, true);
        }
        k.F = KitFrame.Facing(TowerX, 0, TowerZ, 0, false);
        k.Face("WoodLight", V(-inner, 11.4, -inner), V(inner, 11.4, -inner), V(inner, 11.4, inner), V(-inner, 11.4, inner));
        foreach (double d in new double[] { -1.8, 1.8 }) { k.Box(CityKit.Wood, d - 0.2, 11.0, -inner, d + 0.2, 11.4, inner, "tfb"); }
        k.Lantern(0, 11.2, 0, 1.2, 1.2);
        Flat(k, "BrickCream", -half, -half, half, half, 0.07);
        // the lookout: slab, chamber with four arches, the bell and the roof
        const double g0 = 7.5, room = 4.5, pier = 1.1, open = room - pier; // slim piers: the camera follows the player through the arches
        k.Box(CityKit.Stone, -g0, 58.6, -g0, g0, 60, g0); k.Box(CityKit.Stone, -g0 + 0.8, 57.0, -g0 + 0.8, g0 - 0.8, 58.6, g0 - 0.8, "t"); Flat(k, "BrickCream", -g0 + 0.3, -g0 + 0.3, g0 - 0.3, g0 - 0.3, 60.05);
        for (int side = 0; side < 4; side++)
        {
            double yaw = side * 90, a = yaw * Math.PI / 180, fx = Math.Sin(a), fz = Math.Cos(a);
            k.F = KitFrame.Facing(TowerX + fx * room, 60, TowerZ + fz * room, yaw, false);
            Opening arch = new Opening(-open, open, 0, 9.0, open); List<Opening> one = new List<Opening>(); one.Add(arch);
            k.Wall(CityKit.Stone, -room, 0, room, 10.4, 0, one); k.Reveal(CityKit.Stone, arch, 0, pier, false);
            k.F = KitFrame.Facing(TowerX + fx * open, 60, TowerZ + fz * open, yaw + 180, false); k.Wall(CityKit.Stone, -open, 0, open, 10.4, 0, one);
            k.F = KitFrame.Facing(TowerX + fx * room, 60, TowerZ + fz * room, yaw, false);
            k.Ring(CityKit.Copper, 0, arch.Spring, open, open + 0.3, 0, 0.16, 0, 180, 12, 1); k.Cornice(-room - 0.2, room + 0.2, 9.2, 0, 1.0, false);
            // eaves over the walk, then the green copper roof with a small dial
            double e = g0 + 0.5;
            k.F = KitFrame.Facing(TowerX, 60, TowerZ, yaw, false);
            k.Face("RoofMetal", V(-e, 10.6, e), V(e, 10.6, e), V(3.2, 15.4, 3.2), V(-3.2, 15.4, 3.2)); k.Face("WoodLight", V(e, 10.55, e), V(-e, 10.55, e), V(-room, 10.35, room), V(room, 10.35, room));
            k.Box(CityKit.Copper, -e, 10.45, e - 0.1, e, 10.85, e + 0.15); k.Wall("BrickCream", -3.2, 15.4, 3.2, 18.2, 3.2, new List<Opening>()); k.Picture("WindowLit_B", V(-1.6, 15.8, 3.24), V(1.6, 15.8, 3.24), V(1.6, 17.8, 3.24), V(-1.6, 17.8, 3.24));
            k.Face("RoofMetal", V(-3.9, 18.2, 3.9), V(3.9, 18.2, 3.9), V(0, 25, 0)); k.Box(CityKit.Copper, -3.9, 18.05, 3.8, 3.9, 18.35, 4.0);
            foreach (double u in new double[] { -e + 0.4 }) { k.Tube(CityKit.Brass, V(u, 10.8, e - 0.4), V(u, 12.6, e - 0.4), 0.22, 0.03, 6, false); }
            // rail: open to the east, where the bridge lands, and to the west, where the gallery of the Windlass Tower begins
            k.F = KitFrame.Facing(TowerX + fx * (g0 - 0.3), 60, TowerZ + fz * (g0 - 0.3), yaw, false);
            if (side == 1 || side == 3) { k.Railing(-7.2, -3.2, 0, 0, 3.1, 2); k.Railing(3.2, 7.2, 0, 0, 3.1, 2); } else k.Railing(-7.2, 7.2, 0, 0, 3.1, 2.06);
        }
        k.F = KitFrame.Facing(TowerX, 60, TowerZ, 0, false);
        k.Tube(CityKit.Copper, V(0, 24.4, 0), V(0, 26.4, 0), 0.7, 0.35, 10, false); k.Ball(CityKit.Brass, 0, 27, 0, 0.7, 0.7, 0.7, 10, 6); k.Tube(CityKit.Brass, V(0, 27.5, 0), V(0, 31.5, 0), 0.14, 0.03, 6, false);
        k.Face("WoodLight", V(-open, 10.3, -open), V(open, 10.3, -open), V(open, 10.3, open), V(-open, 10.3, open)); k.Box(CityKit.Wood, -open, 9.5, -0.25, open, 10.0, 0.25);
        // the keeper's counter in the south arch, with the gears of the tapes behind it; the way in beside it joins the counter to the covered walks
        k.F = KitFrame.Facing(TowerX, 0, TowerZ + half, 0, false);
        k.Box(CityKit.Petrol, -inner, 0, -2.4, 0.8, 2.75, -1.0, "d"); for (double u = -3.45; u < 0; u += 1.42) foreach (double w in new double[] { -1.0 }) k.Box(CityKit.Petrol, u, 0.35, w, u + 1.2, 2.35, w + 0.08, "b"); k.Box(CityKit.Copper, -inner, 2.75, -2.6, 1.0, 2.95, -0.8); k.Tube(CityKit.Brass, V(0.8, 0, -1.0), V(0.8, 3.5, -1.0), 0.13, 0.13, 6, false); k.Ball(CityKit.Brass, 0.8, 3.6, -1.0, 0.24, 0.24, 0.24, 8, 6);
        k.Awning("CanvasStripeTeal", -inner - 0.4, inner + 0.4, 9.4, 0.32, 2.4, 1.2);
        foreach (int face in new int[] { 1, -1 }) // seen from the square and from the room
        {
            k.F = KitFrame.Facing(TowerX, 0, TowerZ + half - 2.6, face > 0 ? 0 : 180, false);
            Gear(k, face * -2.1, 6.3, 0, 1.25, 12, CityKit.Brass); Gear(k, face * 0.1, 7.5, -0.02, 0.85, 9, CityKit.Copper); Gear(k, face * 1.95, 7.6, 0, 1.0, 11, CityKit.Brass); Gear(k, face * -0.35, 5.3, -0.03, 0.7, 8, CityKit.Iron);
        }
        k.F = KitFrame.Facing(TowerX, 0, TowerZ + half, 0, false);
        k.Box(CityKit.Iron, -3.5, 8.75, -2.75, 3.5, 8.95, -2.45); foreach (double u in new double[] { -2.1, 0.1, 1.95 }) k.Bar(CityKit.Iron, V(u, 8.8, -2.6), V(u, u < 0 ? 6.3 : 7.5, -2.6), 0.12);
        k.Clock(-2.6, 3.5, -1.7, 0.5, 10.15, 0.2); k.Tube(CityKit.Copper, V(0.1, 2.95, -1.7), V(0.1, 3.7, -1.7), 0.3, 0.24, 8, true);
    }

    static void Gear(CityKit k, double u, double v, double w, double r, int teeth, string metal)
    {
        k.Ring(metal, u, v, r * 0.66, r * 0.9, w, w + 0.18, 0, 360, teeth * 2, 1); k.Ring(metal, u, v, 0, r * 0.22, w, w + 0.24, 0, 360, 8, 1);
        for (int i = 0; i < 4; i++) { double g = i * Math.PI / 4; k.Bar(metal, V(u - Math.Cos(g) * r * 0.7, v - Math.Sin(g) * r * 0.7, w + 0.09), V(u + Math.Cos(g) * r * 0.7, v + Math.Sin(g) * r * 0.7, w + 0.09), 0.13); }
        for (int i = 0; i < teeth; i++) { double g = i * 2 * Math.PI / teeth, x = Math.Cos(g), y = Math.Sin(g); k.Bar(metal, V(u + x * r * 0.86, v + y * r * 0.86, w + 0.09), V(u + x * r * 1.04, v + y * r * 1.04, w + 0.09), 0.2); }
    }

    // The covered bridge from the upper street to the tower's lookout. Deck and roof are solid (district file).
    static void TowerBridge(CityKit k)
    {
        World(k);
        const double x0 = -64.6, x1 = -50, z0 = -19.1, z1 = -12.9, y = Upper;
        Flat(k, "StonePaving", x0, z0, x1 + 0.3, z1, y + 0.06); k.Box(CityKit.Petrol, x0, y - 1.4, z0 - 0.2, x1, y + 0.02, z0 + 0.1, "lr"); k.Box(CityKit.Petrol, x0, y - 1.4, z1 - 0.1, x1, y + 0.02, z1 + 0.2, "lr");
        k.F = KitFrame.Facing(x1, y, z0, 180, false); k.Railing(0, x1 - x0, 0, 0, 3.1, 2.08); k.F = KitFrame.Facing(x0, y, z1, 0, false); k.Railing(0, x1 - x0, 0, 0, 3.1, 2.08);
        // arch under the deck, both sides
        foreach (double z in new double[] { z0, z1 }) { k.F = KitFrame.Facing((x0 + x1) / 2, y - 9.2, z, 0, false); k.Ring(CityKit.Petrol, 0, 0, 6.9, 7.4, -0.2, 0.2, 0, 180, 14, 1.05); for (int i = -2; i <= 2; i++) { double u = i * 2.5; k.Bar(CityKit.Petrol, V(u, Math.Sqrt(Math.Max(0, 54.7 - u * u)) * 1.05, 0), V(u, 7.9, 0), 0.22); } }
        // ribs and glass overhead
        double r = (z1 - z0) / 2 + 0.3;
        for (int i = 0; i <= 4; i++)
        {
            k.F = KitFrame.Facing(x0 + 0.4 + i * (x1 - x0 - 0.8) / 4, y, (z0 + z1) / 2, 90, false);
            k.Ring(CityKit.Petrol, 0, 6.4, r - 0.28, r, -0.14, 0.14, 0, 180, 12, 0.95); foreach (double s in new double[] { -1, 1 }) k.Box(CityKit.Petrol, s * r - (s > 0 ? 0.28 : 0), 0, -0.14, s * r + (s > 0 ? 0 : 0.28), 6.4, 0.14, "dt");
            k.Lantern(0, 6.4 + r * 0.95 - 0.3, 0, 0.7, 0.8);
        }
        k.F = KitFrame.Facing(x0, y, (z0 + z1) / 2, 90, false); double len = x1 - x0;
        for (int i = 0; i < 10; i++) { double a = i * Math.PI / 10, b = (i + 1) * Math.PI / 10; GlassRoof(k, V(Math.Cos(a) * r, 6.4 + Math.Sin(a) * r * 0.95, len), V(Math.Cos(a) * r, 6.4 + Math.Sin(a) * r * 0.95, 0), V(Math.Cos(b) * r, 6.4 + Math.Sin(b) * r * 0.95, 0), V(Math.Cos(b) * r, 6.4 + Math.Sin(b) * r * 0.95, len)); }
        foreach (double g in new double[] { 0, 45, 90, 135, 180 }) { double a = g * Math.PI / 180; k.Bar(g == 90 ? CityKit.Copper : CityKit.Petrol, V(Math.Cos(a) * r, 6.4 + Math.Sin(a) * r * 0.95, 0), V(Math.Cos(a) * r, 6.4 + Math.Sin(a) * r * 0.95, len), 0.18); }
        World(k); k.Seed(431); foreach (double x in new double[] { -61, -53.5 }) foreach (double z in new double[] { z0 + 0.1, z1 - 0.1 }) k.Bush(x, y + 2.6, z, 0.7, Flowers[k.Pick(4)]);
    }

    // --- the houses around the square -------------------------------------------------------------------------------

    static void SquareNorth(CityKit k)
    {
        At(k, West, 0, -44, 0, false); Draw(k, new House { Wide = 13, Wall = "PlasterCream", Floors = 2, Shop = "goods", Seed = 501, Arched = false, Shutters = true, Canvas = "CanvasStripeCopper", Flower = "#e58a5a", Balcony = 1 });
        At(k, West + 13, 0, -44, 0, false); Draw(k, new House { Wide = 12.4, Wall = "BrickRed", Floors = 3, Shop = "bread", Seed = 505, DoorLeft = true, Flower = "#f3ead6", Balcony = 2, FloorHeight = 5.6 });
        k.Banner(6.2, 15.4, 0.75, 2.2, 4.4);
        At(k, West + 25.4, 0, -44, 0, false); Draw(k, new House { Wide = 12.6, Wall = "BrickCream", Floors = 2, Shop = "flowers", Seed = 509, Flower = "#d9567a", Balcony = 1, Roof = "garden" });
        k.Ivy(11.2, 20, 0.3, 8, 2.2);
        // the west ends of the first street's rows become corner shops
        At(k, -50, 0, -24, -90, false); Draw(k, new House { Wide = 9.7, Bays = 2, Wall = "BrickRed", Floors = 3, Shop = "clocks", Seed = 513, Flower = "#f0c35a", Roof = "none" }); BracketClock(k, 0.5, 14.2, 0.3, 10.15);
        At(k, -50, 0, 14.25, -90, false); Draw(k, new House { Wide = 12.2, Wall = "BrickCream", Floors = 3, Shop = "bread", Seed = 517, DoorLeft = true, Canvas = "CanvasStripeCopper", Flower = "#f3ead6", Balcony = 1, Roof = "none" });
    }

    static void SquareSouth(CityKit k)
    {
        At(k, -50, 0, 44, 180, false); Draw(k, new House { Wide = 12.6, Wall = "PlasterOchre", Floors = 2, Shop = "goods", Seed = 521, DoorLeft = true, Canvas = null, Flower = "#f3ead6", Balcony = 2 });
        At(k, -62.6, 0, 44, 180, false); Draw(k, new House { Wide = 12.8, Wall = "BrickRed", Floors = 3, Shop = "fruit", Seed = 525, Canvas = null, Flower = "#f0c35a", FloorHeight = 5.6, Roof = "garden", Balcony = 3 });
        k.Ivy(2, 26, 0.3, 9, 2.2);
        At(k, -75.4, 0, 44, 180, false); Draw(k, new House { Wide = 12.6, Wall = "PlasterTeal", Floors = 2, Shop = "bread", Seed = 529, Arched = false, Canvas = null, Shutters = false, Flower = "#d9567a", Balcony = 2 });
    }

    // --- the market: an iron and glass hall against the south shops ---------------------------------------------------

    static void MarketHall(CityKit k)
    {
        World(k);
        const double x0 = -87, x1 = -53, z0 = 27.2, z1 = 43.2, spring = 9.4, rise = 5.4;
        double span = (z1 - z0) / 2, mid = (z0 + z1) / 2;
        double[] ribs = { x0, x0 + 8.5, x0 + 17, x0 + 25.5, x1 };
        foreach (double x in ribs)
        {
            k.F = KitFrame.Facing(x, 0, mid, 90, false); // u runs along -z
            k.Ring(CityKit.Petrol, 0, spring, span - 0.35, span, -0.2, 0.2, 0, 180, 18, rise / span); k.Ring(CityKit.Petrol, 0, spring, span - 1.7, span - 1.45, -0.12, 0.12, 0, 180, 18, (rise - 1.3) / (span - 1.45));
            for (int i = 1; i < 12; i++) { double a = Math.PI * i / 12, b = Math.PI * (i + 0.5) / 12; k.Bar(CityKit.Petrol, V(Math.Cos(a) * (span - 0.3), spring + Math.Sin(a) * (rise - 0.3), 0), V(Math.Cos(b) * (span - 1.55), spring + Math.Sin(b) * (rise - 1.4), 0), 0.1); }
            foreach (double s in new double[] { -1, 1 })
            {
                double u = s * (span - 0.2);
                k.Box(CityKit.Stone, u - 0.7, 0, -0.7, u + 0.7, 1.6, 0.7, "d"); k.Tube(CityKit.Petrol, V(u, 1.6, 0), V(u, spring, 0), 0.32, 0.26, 8, false); foreach (double v in new double[] { 1.6, 7.4 }) k.Tube(CityKit.Brass, V(u, v, 0), V(u, v + 0.25, 0), 0.42, 0.42, 8, true);
            }
        }
        // arcade towards the square, gutters, ridge and glass
        foreach (double z in new double[] { z0 + 0.2, z1 - 0.2 })
        {
            k.F = KitFrame.Facing(0, 0, z, 0, false);
            k.Box(CityKit.Petrol, x0 - 0.3, spring - 0.1, -0.22, x1 + 0.3, spring + 0.5, 0.22); k.Tube(CityKit.Copper, V(x0 - 0.4, spring + 0.62, z < mid ? -0.2 : 0.2), V(x1 + 0.4, spring + 0.62, z < mid ? -0.2 : 0.2), 0.22, 0.22, 8, true);
            for (int i = 0; i + 1 < ribs.Length; i++) { double c = (ribs[i] + ribs[i + 1]) / 2, r = (ribs[i + 1] - ribs[i]) / 2; k.Ring(CityKit.Petrol, c, 6.4, r - 0.3, r - 0.05, -0.12, 0.12, 0, 180, 12, 2.9 / r); }
        }
        k.F = KitFrame.Facing(x0, 0, mid, 90, false); double len = x1 - x0;
        for (int i = 0; i < 14; i++) { double a = i * Math.PI / 14, b = (i + 1) * Math.PI / 14; GlassRoof(k, V(Math.Cos(a) * span, spring + Math.Sin(a) * rise, len), V(Math.Cos(a) * span, spring + Math.Sin(a) * rise, 0), V(Math.Cos(b) * span, spring + Math.Sin(b) * rise, 0), V(Math.Cos(b) * span, spring + Math.Sin(b) * rise, len)); }
        foreach (double g in new double[] { 26, 52, 90, 128, 154 }) { double a = g * Math.PI / 180; k.Bar(g == 90 ? CityKit.Copper : CityKit.Petrol, V(Math.Cos(a) * span, spring + Math.Sin(a) * rise, 0), V(Math.Cos(a) * span, spring + Math.Sin(a) * rise, len), g == 90 ? 0.4 : 0.16); }
        World(k); k.Seed(541);
        foreach (double x in new double[] { -82.7, -74.2, -65.7, -57.2 }) k.Lantern(x, spring + rise - 0.3, mid, 1.6, 1.25);
        Flat(k, "BrickCream", x0 - 0.6, z0 - 0.4, x1 + 0.6, z1 + 0.6, 0.07);
        // string of bulbs along the front, as over Mara's in the tapes
        for (int i = 0; i + 1 < ribs.Length; i++) for (int j = 1; j < 7; j++) { double t = j / 7.0, x = ribs[i] + (ribs[i + 1] - ribs[i]) * t, sag = 4 * t * (1 - t) * 0.9; k.Ball(CityKit.Glow, x, spring - 0.75 - sag, z0 - 0.15, 0.13, 0.17, 0.13, 6, 4); if (j < 7) k.Bar(CityKit.Iron, V(ribs[i] + (ribs[i + 1] - ribs[i]) * (t - 1 / 7.0), spring - 0.6 - 4 * (t - 1 / 7.0) * (1 - t + 1 / 7.0) * 0.9, z0 - 0.15), V(x, spring - 0.6 - sag, z0 - 0.15), 0.05); }
        // Pip's stall in the middle, the others beside it, their backs to the south walk
        Stall(k, -70, 34.6, 180, "CanvasStripeTeal", "fruit", 8.4); Stall(k, -81.2, 34.6, 180, "CanvasStripeCopper", "flowers", 6.4); Stall(k, -58.6, 34.6, 180, "CanvasStripeCopper", "goods", 6.4);
        foreach (double[] b in new double[][] { V(-76.9, 0.95, 33.4), V(-75.3, 0.8, 34.4), V(-64.6, 0.95, 33.4), V(-54.3, 0.9, 33.6) }) Barrel(k, b[0], b[2], b[1], true);
        Crate(k, -63.0, 0, 34.4, 0.95, 12); Crate(k, -63.2, 1.71, 34.5, 0.7, 40); Crate(k, -86.0, 0, 41, 1.0, -8); Crate(k, -83.8, 0, 41.4, 0.8, 20);
    }

    // A market table under a striped roof. It looks to its front (yaw), 2.6 deep.
    static void Stall(CityKit k, double x, double z, double yaw, string canvas, string goods, double wide)
    {
        KitFrame before = k.F; At(k, x, 0, z, yaw, false);
        double h = wide / 2;
        k.Box(CityKit.Petrol, -h, 0, -1.3, h, 2.5, 0.7, "d"); for (double u = -h + 0.2; u + 1.2 < h; u += 1.42) k.Box(CityKit.Petrol, u, 0.35, 0.7, u + 1.2, 2.15, 0.78, "b"); k.Box("WoodLight", -h - 0.15, 2.5, -1.45, h + 0.15, 2.68, 0.95);
        foreach (double u in new double[] { -h, h }) foreach (double w in new double[] { -1.35, 0.85 }) k.Box(CityKit.Petrol, u - 0.12, 0, w - 0.12, u + 0.12, 7.2, w + 0.12, "dt");
        k.Box(CityKit.Petrol, -h, 7.05, -1.45, h, 7.25, -1.25); k.Box(CityKit.Copper, -h - 0.2, 7.2, -0.35, h + 0.2, 7.95, -0.2);
        k.Awning(canvas, -h - 0.3, h + 0.3, 7.9, -0.3, 2.6, 1.15); At(k, x, 0, z, yaw + 180, false); k.Awning(canvas, -h - 0.3, h + 0.3, 7.9, 0.3, 1.7, 0.9); At(k, x, 0, z, yaw, false);
        k.Small = true;
        if (goods == "fruit") { for (double u = -h + 0.75; u < h - 1.9; u += 1.32) { Tray(k, u, 2.68, 0.3); Tray(k, u, 3.05, -0.72); k.Box("WoodLight", u - 0.62, 2.68, -1.2, u + 0.62, 3.05, -0.24, "d"); } k.Box(CityKit.Brass, h - 1.6, 2.68, -0.5, h - 0.6, 2.95, 0.3); k.Tube(CityKit.Brass, V(h - 1.1, 2.95, -0.1), V(h - 1.1, 4.3, -0.1), 0.07, 0.07, 6, false); k.Disc(CityKit.Brass, h - 1.1, 4.4, 0.0, 0.42, 14); }
        else if (goods == "flowers") for (double u = -h + 0.6; u < h - 0.3; u += 0.95) { k.Bush(u, 2.6, 0.25, 0.62, Flowers[k.Pick(4)]); k.Bush(u + 0.3, 2.9, -0.75, 0.75, Flowers[k.Pick(4)]); }
        else for (double u = -h + 0.6; u < h - 0.4; u += 1.05) { double s = k.Between(0.3, 0.45); k.Colour(k.Pick(2) == 0 ? "#b5673a" : "#1f5f63"); k.Tube(CityKit.Paint, V(u, 2.68, -0.6), V(u, 2.68 + s * 3, -0.6), s, s * 0.8, 8, true); k.Colour("#e9d9b6"); k.Box(CityKit.Paint, u - s, 2.68, 0.0, u + s, 2.68 + s * 1.5, s * 1.4, "d"); }
        k.Small = false;
        k.Lantern(0, 7.0, 0.2, 0.3, 0.7);
        k.F = before;
    }

    // --- the arcade behind the north row ----------------------------------------------------------------------------

    static void GlassArcade(CityKit k)
    {
        World(k); k.Seed(551);
        const double south = -24.5, north = -31.2, low = 9.6, high = 11.8;
        Flat(k, "BrickCream", -50, north - 0.4, 14.5, south, 0.07); Flat(k, "BrickCream", -80, north - 0.4, -50, -22.4, 0.07);
        foreach (double[] w in new double[][] { V(-72.2, 0, -50.4), V(-45.4, 0, 5.4) }) Flat(k, CityKit.Brass, w[0], -27.95, w[2], -27.65, 0.09); Flat(k, CityKit.Brass, 8.15, -25.4, 8.45, -12.2, 0.09); Flat(k, CityKit.Brass, -72.15, -27.8, -71.85, -22.5, 0.09);
        List<double> xs = new List<double>(); for (double x = 13; x > -80; x -= 7.5) xs.Add(x);
        foreach (double x in xs)
        {
            if (x == -47) continue; // the crossing with the lane stays open: the post of the upper street stands in the middle of it
            bool square = x < -50; double s = square ? -22.9 : south;
            k.Box(CityKit.Stone, x - 0.45, 0, north - 0.45, x + 0.45, 1.3, north + 0.45, "d"); k.Tube(CityKit.Petrol, V(x, 1.3, north), V(x, low, north), 0.22, 0.17, 8, false); k.Tube(CityKit.Brass, V(x, 7.4, north), V(x, 7.6, north), 0.32, 0.32, 8, true);
            if (square && Math.Abs(x - TowerX) > 6) { k.Box(CityKit.Stone, x - 0.45, 0, s - 0.45, x + 0.45, 1.3, s + 0.45, "d"); k.Tube(CityKit.Petrol, V(x, 1.3, s), V(x, high, s), 0.22, 0.17, 8, false); }
            k.Bar(CityKit.Petrol, V(x, low + 0.1, north - 0.5), V(x, high + 0.1, s), 0.26);
            k.F = KitFrame.Facing(x, 0, north, -90, false); Bracket(k, 1, low - 2.4, low + 0.4, 2.2); World(k); // u runs along +z
            k.Lantern(x, low + 0.9, (north + s) / 2, 0.8, 0.8);
        }
        // the crossing: a flat glass roof out over the lane, on three posts and a deep beam
        k.Box(CityKit.Petrol, -54.8, low - 0.9, north - 0.2, -39.2, low + 0.1, north + 0.2); Flat(k, "BrickCream", -55.2, -36.6, -39, north - 0.4, 0.07);
        foreach (double x in new double[] { -54.5, -47, -39.5 })
        {
            k.Box(CityKit.Stone, x - 0.45, 0, -36.45, x + 0.45, 1.3, -35.55, "d"); k.Tube(CityKit.Petrol, V(x, 1.3, -36), V(x, low, -36), 0.22, 0.17, 8, false); k.Tube(CityKit.Brass, V(x, 7.4, -36), V(x, 7.6, -36), 0.32, 0.32, 8, true); k.Bar(CityKit.Petrol, V(x, low + 0.05, -36.6), V(x, low + 0.15, north), 0.24);
        }
        k.Box(CityKit.Copper, -55.2, low - 0.05, -36.8, -38.8, low + 0.25, -36.5); GlassRoof(k, V(-55.2, low + 0.2, -36.6), V(-38.8, low + 0.2, -36.6), V(-38.8, low + 0.25, north - 0.4), V(-55.2, low + 0.25, north - 0.4)); foreach (double x in new double[] { -50.7, -43.3 }) k.Lantern(x, low - 0.2, -34, 0.5, 0.85);
        foreach (double[] part in new double[][] { V(-50, 14.5, south), V(-80, -50, -22.9) })
        {
            GlassRoof(k, V(part[0], low + 0.2, north - 0.5), V(part[1], low + 0.2, north - 0.5), V(part[1], high + 0.2, part[2]), V(part[0], high + 0.2, part[2]));
            for (int i = 0; i <= 3; i++) { double t = i / 3.0, z = north - 0.5 + (part[2] - north + 0.5) * t, y = low + 0.2 + (high - low) * t; k.Box(i == 0 ? CityKit.Copper : CityKit.Petrol, part[0], y - (i == 0 ? 0.25 : 0.12), z - (i == 0 ? 0.2 : 0.07), part[1], y + 0.08, z + (i == 0 ? 0.1 : 0.07)); }
            for (double x = part[0] + 2.5; x < part[1]; x += 2.5) k.Bar(CityKit.Petrol, V(x, low + 0.22, north - 0.5), V(x, high + 0.22, part[2]), 0.09);
        }
        // tables, plants and stores along the wall: this is where one waits out the UP minute
        for (double x = -34.5; x < 0; x += 11.5) { Planter(k, x, -25.7); k.Seed((int)(600 + x)); }
        foreach (double x in new double[] { -40, -28.5, -17 }) { k.Tube(CityKit.Wood, V(x, 2.6, -25.7), V(x, 2.8, -25.7), 1.15, 1.15, 12, true); k.Tube(CityKit.Petrol, V(x, 0, -25.7), V(x, 2.6, -25.7), 0.5, 0.12, 8, false); foreach (double d in new double[] { -1.9, 1.9 }) { k.Tube(CityKit.Wood, V(x + d, 1.5, -25.7), V(x + d, 1.72, -25.7), 0.55, 0.55, 10, true); k.Tube(CityKit.Petrol, V(x + d, 0, -25.7), V(x + d, 1.5, -25.7), 0.36, 0.12, 6, false); } k.Colour("#efe3c8"); k.Tube(CityKit.Paint, V(x + 0.4, 2.8, -25.5), V(x + 0.4, 3.12, -25.5), 0.15, 0.18, 7, true); }
    }

    // The workshops on the far side of the lane, over the lab's own kerb.
    static void TinkerRow(CityKit k)
    {
        string[] walls = { "BrickCream", "BrickRed", "PlasterOchre", "BrickRed", "PlasterCream", "BrickCream" }; double[] wide = { 12.4, 13.6, 12.0, 13.4, 12.2, 12.4 };
        double x = -50;
        for (int i = 0; i < 6; i++)
        {
            At(k, x, 0, -44.1, 0, false);
            double top = 21 + (i * 5 % 3) * 3.2; k.Seed(561 + i);
            // ground floor: a wide workshop window over the kerb, with its bench and tools in the light
            bool lane = i == 4; // the fifth house stands over the lane to Tanner's Steps: x 4.4..10.8, from the kerb up
            Opening o = lane ? new Opening(3.0, 9.4, 3.2, 12.6, 2.2) : new Opening(1.4, wide[i] - 1.4, 3.2, 8.6, 0); List<Opening> hole = new List<Opening>(); hole.Add(o);
            k.Wall(walls[i], 0, 0, wide[i], top, 0, hole); k.Reveal(lane ? "BrickCream" : CityKit.Stone, o, 0, lane ? 10.1 : 1.6, !lane); if (!lane) k.Picture(i % 2 == 0 ? "WindowLit_C" : "WindowLit_A", V(o.U0, o.V0, -1.6), V(o.U1, o.V0, -1.6), V(o.U1, o.V1, -1.6), V(o.U0, o.V1, -1.6));
            k.Face(walls[i], V(0, 0, -2.2), V(0, 0, 0), V(0, top, 0), V(0, top, -2.2)); k.Face(walls[i], V(wide[i], 0, 0), V(wide[i], 0, -2.2), V(wide[i], top, -2.2), V(wide[i], top, 0));
            if (lane) { k.Ring(CityKit.Stone, 6.2, o.Spring, 3.2, 3.9, 0, 0.5, 0, 180, 16, 2.9 / 3.9); k.Box(CityKit.Stone, 2.3, 3.2, 0, 3.0, o.Spring, 0.5, "bd"); k.Box(CityKit.Stone, 9.4, 3.2, 0, 10.1, o.Spring, 0.5, "bd"); k.Lantern(1.5, 11.0, 1.0, 0.4, 1.0); k.Bar(CityKit.Iron, V(1.5, 11.0, 0), V(1.5, 11.0, 1.1), 0.12); }
            else { for (int j = 1; j < 4; j++) { double u = o.U0 + (o.U1 - o.U0) * j / 4; k.Box(CityKit.Petrol, u - 0.09, o.V0, -0.35, u + 0.09, o.V1, -0.15, "dt"); } k.Box(CityKit.Petrol, o.U0, 7.1, -0.35, o.U1, 7.28, -0.15, "lr");
            k.Box(CityKit.Wood, o.U0, 3.2, -1.6, o.U1, 3.75, -0.5, "bdlr"); for (double u = o.U0 + 0.7; u < o.U1 - 0.5; u += k.Between(1.0, 1.7)) { int kind = k.Pick(3); if (kind == 0) Gear(k, u, 4.35, -1.3, 0.55, 8, CityKit.Brass); else if (kind == 1) { k.Colour(k.Next() < 0.5 ? "#1f5f63" : "#b5673a"); k.Tube(CityKit.Paint, V(u, 3.75, -1.0), V(u, 4.7, -1.0), 0.28, 0.2, 7, true); } else k.Ring(CityKit.Copper, u, 4.4, 0.3, 0.55, -1.2, -1.0, 0, 360, 12, 1); } }
            if (!lane) { k.Box(CityKit.Stone, 0, 9.0, 0, wide[i], 9.5, 0.4, "blr"); k.Box(CityKit.Petrol, 1.0, 9.5, 0, wide[i] - 1.0, 11.0, 0.22, "b"); }
            if (i % 2 == 1) k.Awning(i == 3 ? "CanvasStripeCopper" : "CanvasStripeTeal", 1.2, wide[i] - 1.2, 8.9, 0.2, 2.2, 1.1);
            string[] lit = { "WindowLit_A", "WindowLit_B", "GlassDark", "WindowLit_C" };
            for (double v = lane ? 14.6 : 12.6; v + 4 < top; v += 5.4)
                for (int j = 0; j < 3; j++)
                {
                    double c = wide[i] * (j + 0.5) / 3, h = 1.05; k.Picture(lit[k.Pick(4)], V(c - h, v, 0.05), V(c + h, v, 0.05), V(c + h, v + 3.3, 0.05), V(c - h, v + 3.3, 0.05));
                    k.Box(CityKit.Petrol, c - h - 0.12, v, 0, c - h, v + 3.3, 0.2, "bdt"); k.Box(CityKit.Petrol, c + h, v, 0, c + h + 0.12, v + 3.3, 0.2, "bdt"); k.Box(CityKit.Petrol, c - 0.06, v, 0, c + 0.06, v + 3.3, 0.17, "bdt"); k.Box(CityKit.Stone, c - h - 0.3, v - 0.3, 0, c + h + 0.3, v, 0.38, "b"); k.Box(CityKit.Stone, c - h - 0.3, v + 3.3, 0, c + h + 0.3, v + 3.8, 0.25, "b");
                    if (k.Next() < 0.22) k.FlowerBox(c - h, c + h, v, 0.35, Flowers[k.Pick(4)]);
                }
            k.Quoins(0, 0.3, top - 1.5, 0, 1); k.Quoins(wide[i], 0.3, top - 1.5, 0, -1); k.Cornice(-0.1, wide[i] + 0.1, top - 1.2, 0, 1.2, true); k.Mansard(0, wide[i], top, 0.35, 4.2, 1.4, 9.5, 1); k.Pipe(wide[i] - 0.3, 0.3, top - 1.5, 0.5, 0.22);
            k.Chimney(i % 2 == 0 ? 2.4 : wide[i] - 2.4, top + 3.2, -5, 3);
            // the backs, which the people of Tanner's Steps see
            At(k, x + wide[i], 0, -54.2, 180, false);
            if (!lane) Rear(k, wide[i], top, walls[i], 3, 4.5, 591 + i, false);
            else
            {
                Opening back = new Opening(wide[i] - o.U1, wide[i] - o.U0, 3.2, 12.6, 2.2); hole.Clear(); hole.Add(back); k.Wall(walls[i], 0, 0, wide[i], top, 0.04, hole); double c = (back.U0 + back.U1) / 2;
                k.Ring(CityKit.Stone, c, back.Spring, 3.2, 3.9, 0, 0.45, 0, 180, 16, 2.9 / 3.9); k.Box(CityKit.Stone, back.U0 - 0.7, 3.2, 0, back.U0, back.Spring, 0.45, "bd"); k.Box(CityKit.Stone, back.U1, 3.2, 0, back.U1 + 0.7, back.Spring, 0.45, "bd");
                foreach (double u in new double[] { 2.4, 9.8 }) Pane(k, u - 1.1, u + 1.1, 16.4, 20.2, 0.04, "WindowLit_B");
            }
            x += wide[i];
        }
    }

    // The corner blocks beside the shaft: they close the street behind the gate.
    static void ShaftRow(CityKit k)
    {
        At(k, 26, 0, -24, 0, false); Rear(k, 14, 21.4, "BrickCream", 3, 8.6, 571, true); k.Mansard(0, 14, 21.4, 0.35, 4.2, 1.4, 14, 2); k.Awning("CanvasStripeCopper", 5.6, 13.0, 7.6, 0.25, 2.4, 1.2);
        At(k, 40, 0, -24, 0, false); Rear(k, 14, 26.6, "BrickRed", 3, 8.6, 573, true); k.Mansard(0, 14, 26.6, 0.35, 4.2, 1.4, 14, 2); k.Chimney(11, 29.6, -5, 3);
        At(k, 54, 0, 24, 180, false); Rear(k, 14, 24.4, "PlasterTeal", 3, 8.6, 575, true); k.Mansard(0, 14, 24.4, 0.35, 4.2, 1.4, 14, 2); k.Awning("CanvasStripeTeal", 5.6, 13.0, 7.6, 0.25, 2.4, 1.2);
        At(k, 40, 0, 24, 180, false); Rear(k, 14, 21.4, "PlasterOchre", 3, 8.6, 577, true); k.Mansard(0, 14, 21.4, 0.35, 4.2, 1.4, 14, 2); k.Chimney(3, 24.4, -5, 3);
        At(k, 26, 0, -44, -90, false); Rear(k, 20, 21.4, "BrickCream", 4, 8.6, 579, false); At(k, 26, 0, 24, -90, false); Rear(k, 20, 21.4, "PlasterOchre", 4, 8.6, 581, false);
        // the edge of the platform
        k.F = KitFrame.Facing(53.5, 0, 24, 90, false); k.Railing(0, 42, 0, 0, 3.1, 2.4); // the rest is the door of the Tramshed
        World(k); k.Seed(583); foreach (double[] at in new double[][] { V(28, 0, -13.6), V(41, 0, -13.6), V(51, 0, -14), V(51, 0, 14) }) Planter(k, at[0], at[2]);
        LampPost(k, 34, 0, -15.5); Bench(k, 46, -14, 0); Bench(k, 47.6, 13.2, 180);
        SquareTree(k, 20, -36, 0.95); SquareTree(k, 20, 36, 0.95);
        GateFront(k);
    }

    // The side of the town gate that courier sees after every drop. The gate is an original model with bare brick there;
    // this is laid on it and changes nothing of it: corner stones, four arched windows, the couriers' banners, flowers.
    // Everything stays inside the collision box of the gate, which stands 0.8 in front of the brick.
    static void GateFront(CityKit k)
    {
        const double wide = 28.2;
        At(k, 21.75, 0, 14.25, 90, false); k.Seed(601); // u runs along -z
        k.Quoins(0, 1.4, 16.8, 0, 1); k.Quoins(wide, 1.4, 16.8, 0, -1);
        foreach (double c in new double[] { 3.9, wide - 3.9 })
        {
            k.Box(CityKit.Stone, c - 3.9, 0, -0.1, c + 3.9, 1.4, 0.45, "b");
            RaisedWindow(k, new Opening(c - 1.7, c + 1.7, 3.0, 8.2, 1.7), 3);
            RaisedWindow(k, new Opening(c - 1.4, c + 1.4, 11.2, 15.6, 1.4), 2);
            k.FlowerBox(c - 1.5, c + 1.5, 10.95, 0.6, c < 10 ? "#f3ead6" : "#e58fb0");
        }
        foreach (double u in new double[] { 9.35, wide - 9.35 }) k.Banner(u, 16.2, 0.4, 2.1, 4.4);
        k.Cornice(0, wide, 16.3, 0, 0.7, true);
    }

    // Glass over a safe place. From below it has a sea-green tint: what is covered is safe, so the cover must be seen.
    static void GlassRoof(CityKit k, double[] a, double[] b, double[] c, double[] d)
    {
        double up = (b[2] - a[2]) * (d[0] - a[0]) - (b[0] - a[0]) * (d[2] - a[2]);
        if (up < 0) { GlassRoof(k, d, c, b, a); return; }
        k.Face("Glass", a, b, c, d); // both sides are one mesh in the end: MeshPacker
        k.Face("GlassBelow", V(d[0], d[1] - 0.06, d[2]), V(c[0], c[1] - 0.06, c[2]), V(b[0], b[1] - 0.06, b[2]), V(a[0], a[1] - 0.06, a[2]));
    }

    // A window on a wall that has no opening for it: its stone frame stands out from the wall instead.
    static void RaisedWindow(CityKit k, Opening o, int columns)
    {
        const double w = 0.62;
        double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2;
        k.Window(o, w, CityKit.Petrol, columns, 2, true);
        k.Box(CityKit.Stone, o.U0 - 0.42, o.V0 - 0.28, 0, o.U0, o.Spring, w + 0.02, "b"); k.Box(CityKit.Stone, o.U1, o.V0 - 0.28, 0, o.U1 + 0.42, o.Spring, w + 0.02, "b");
        k.Ring(CityKit.Stone, c, o.Spring, r, r + 0.42, 0, w, 0, 180, 12, (o.Rise + 0.42) / (r + 0.42));
    }

    // The golden net over the square (VHS-01B, REF-008 A): it holds who rises in UP and catches who falls off the bridge.
    // Between its edge and the upper street a slot of four studs stays open: a second way up, and the way down for who lands
    // on the net. A strip at the height of the lab's safety net closes the sky over the slot.
    static void SquareNet(CityKit k)
    {
        World(k);
        const double x0 = -87.5, x1 = -54.2, z0 = -43.5, z1 = 43.5;
        Func<double, double, double[]> at = delegate(double x, double z)
        {
            return V(x, NetHeight - 0.2 - 0.55 * Math.Sin(Math.PI * (x - x0) / (x1 - x0)) * Math.Abs(Math.Sin(Math.PI * (z - z0) / 29)), z);
        };
        Func<double, double, bool> inTower = delegate(double x, double z) { return Math.Abs(x - TowerX) < 5.7 && Math.Abs(z - TowerZ) < 5.7; };
        const double step = 2.54;
        // one family of diagonals each way, cut at the edges and at the tower
        for (int way = -1; way <= 1; way += 2)
            for (double c = -90; c < 90; c += step)
                for (double x = x0; x < x1 - 0.1; x += (x1 - x0) / 7)
                {
                    double xa = x, xb = x + (x1 - x0) / 7, za = way * (xa - x0) + c * 1.0, zb = way * (xb - x0) + c;
                    if (Math.Max(za, zb) < z0 || Math.Min(za, zb) > z1) continue;
                    if (za < z0) { xa += (z0 - za) / way; za = z0; } if (za > z1) { xa += (z1 - za) / way; za = z1; } if (zb < z0) { xb += (z0 - zb) / way; zb = z0; } if (zb > z1) { xb += (z1 - zb) / way; zb = z1; }
                    if (xb - xa < 0.3 || inTower((xa + xb) / 2, (za + zb) / 2)) continue;
                    k.Bar(CityKit.Brass, at(xa, za), at(xb, zb), 0.085);
                }
        foreach (double z in new double[] { z0, z1 }) k.Bar(CityKit.Brass, V(x0, NetHeight - 0.2, z), V(x1, NetHeight - 0.2, z), 0.42); foreach (double x in new double[] { x0, x1 }) k.Bar(CityKit.Brass, V(x, NetHeight - 0.2, z0), V(x, NetHeight - 0.2, z1), 0.42);
        const double high = 92.4;
        for (double z = -44; z < 43.9; z += 3) { k.Bar(CityKit.Brass, V(-56, high, z), V(-50, high, z + 3 > 44 ? 44 : z + 3), 0.1); k.Bar(CityKit.Brass, V(-50, high, z), V(-56, high, z + 3 > 44 ? 44 : z + 3), 0.1); }
        foreach (double x in new double[] { -56, -50 }) k.Bar(CityKit.Brass, V(x, high, -44), V(x, high, 44), 0.4); foreach (double z in new double[] { -44, 44 }) k.Bar(CityKit.Brass, V(-56, high, z), V(-50, high, z), 0.4);
        // every fourth rope is thicker, and cables from mast to house carry the weight (GT-004-U)
        foreach (double z in new double[] { -43.4, -6.2, 18.6, 43.4 }) Carrier(k, V(-87.5, NetHeight + 1, z), V(-50.2, NetHeight + 6.5, z), 3.6, NetHeight - 0.1, 9);
        for (double z = -36; z < 43; z += 7.2) if (Math.Abs(z - TowerZ) > 6.2) k.Bar(CityKit.Brass, at(x0, z), at(x1, z), 0.2); else { k.Bar(CityKit.Brass, at(x0, z), at(TowerX - 5.7, z), 0.2); k.Bar(CityKit.Brass, at(TowerX + 5.7, z), at(x1, z), 0.2); }
        // masts: four on the parapet, stays to the houses on the other side
        foreach (double z in new double[] { -43.4, -6.2, 18.6, 43.4 })
        {
            k.Tube(CityKit.Petrol, V(-87.5, 3.4, z), V(-87.5, NetHeight + 1, z), 0.34, 0.2, 8, false); k.Ball(CityKit.Brass, -87.5, NetHeight + 1.3, z, 0.4, 0.5, 0.4, 8, 5); foreach (double y in new double[] { 14, 28 }) k.Tube(CityKit.Brass, V(-87.5, y, z), V(-87.5, y + 0.3, z), 0.45, 0.45, 8, true);
        }
        foreach (double z in new double[] { -43, -13.4, 13.4, 43 }) { k.Bar(CityKit.Petrol, V(x1, NetHeight - 0.2, z), V(-49.4, NetHeight + (Math.Abs(z) < 20 ? 0 : -14), z), 0.22); k.F = KitFrame.Facing(x1, NetHeight - 0.4, z, 90, false); k.Ring(CityKit.Brass, 0, 0, 0.4, 0.62, -0.1, 0.1, 0, 360, 12, 1); World(k); }
    }

    // --- what people left around --------------------------------------------------------------------------------------

    static void SquareLife(CityKit k)
    {
        World(k); k.Seed(591);
        // cafe terrace in front of the north shops
        foreach (double[] at in new double[][] { V(-81.5, 0, -37.5), V(-73, 0, -37), V(-60.5, 0, -37.5) }) CafeTable(k, at[0], at[2]);
        // benches round the tree, the notice board and a cart
        Bench(k, -66, 13.2, 0); Bench(k, -60.9, 8, 90); Bench(k, -66, 2.8, 180); Bench(k, -71.1, 8, -90);
        foreach (double[] p in new double[][] { V(-52.4, 0, 27.2), V(-64.2, 0, -21.8), V(-52, 0, 13.4) }) Planter(k, p[0], p[2]);
        Cart(k, -57.2, -17.5, 28); Crate(k, -53.0, 0, -19.6, 1.0, 10); Crate(k, -52.8, 1.8, -19.4, 0.75, 34); Barrel(k, -52.4, -22.3, 0.95, false);
        foreach (double z in new double[] { 17.2, 23.6 }) Barrel(k, -51.6, z, 0.9, z < 20);
        // pennants from the tower to the corner houses
        string[] cloth = { "#1f5f63", "#e9d9b6", "#b5673a" };
        foreach (double[] line in new double[][] { V(-66.4, 0, -10.4), V(-66.4, 0, -21.6) })
        {
            double[] a = V(line[0], 15.8, line[2]), b = V(-50.3, 18.4, line[2] > -16 ? 14.6 : -23.6);
            for (int i = 0; i < 16; i++)
            {
                double t = i / 16.0, u = (i + 1) / 16.0; Func<double, double[]> on = delegate(double q) { return V(a[0] + (b[0] - a[0]) * q, a[1] + (b[1] - a[1]) * q - 4 * q * (1 - q) * 2.0, a[2] + (b[2] - a[2]) * q); };
                double[] p = on(t), r = on(u), m = V((p[0] + r[0]) / 2, (p[1] + r[1]) / 2 - 1.35, (p[2] + r[2]) / 2); k.Bar(CityKit.Iron, p, r, 0.05); k.Colour(cloth[i % 3]); k.Face(CityKit.Paint, p, m, r); k.Face(CityKit.Paint, r, m, p);
            }
        }
    }

    static void Cart(CityKit k, double x, double z, double yaw)
    {
        KitFrame before = k.F; At(k, x, 0, z, yaw, false);
        k.Box("WoodLight", -2.2, 1.7, -1.2, 2.2, 1.95, 1.2); foreach (double w in new double[] { -1.2, 1.1 }) k.Box(CityKit.Wood, -2.2, 1.95, w, 2.2, 2.7, w + 0.1); foreach (double w in new double[] { -1.0, 1.0 }) k.Bar(CityKit.Wood, V(2.2, 1.85, w), V(4.4, 2.6, w), 0.16);
        foreach (double w in new double[] { -1.45, 1.25 }) { k.Ring(CityKit.Wood, -0.4, 1.2, 0.95, 1.2, w, w + 0.2, 0, 360, 18, 1); for (int i = 0; i < 4; i++) { double g = i * Math.PI / 4; k.Bar(CityKit.Wood, V(-0.4 - Math.Cos(g), 1.2 - Math.Sin(g), w + 0.1), V(-0.4 + Math.Cos(g), 1.2 + Math.Sin(g), w + 0.1), 0.1); } k.Ball(CityKit.Brass, -0.4, 1.2, w + 0.1, 0.2, 0.2, 0.2, 7, 4); }
        k.Bar(CityKit.Iron, V(-0.4, 1.2, -1.4), V(-0.4, 1.2, 1.4), 0.12); k.Box(CityKit.Wood, 1.9, 0, -0.1, 2.05, 1.7, 0.1);
        k.Colour("#b98a55"); foreach (double[] b in new double[][] { V(-1.4, 0, -0.4), V(0.1, 0, 0.3), V(1.3, 0, -0.3) }) { double s = k.Between(0.5, 0.7); k.Colour(k.Pick(2) == 0 ? "#b98a55" : "#a87848"); k.Box(CityKit.Paint, b[0] - s, 1.95, b[2] - s, b[0] + s, 1.95 + s * 1.7, b[2] + s, "d"); k.Colour("#e9d9b6"); k.Box(CityKit.Paint, b[0] - 0.1, 1.96, b[2] - s - 0.02, b[0] + 0.1, 1.97 + s * 1.7, b[2] + s + 0.02, "d"); }
        k.F = before;
    }

    // The lanes: stores behind Dispatch, and the cargo yard behind Mara's. The middle of the yard stays free: the lab's
    // crates fly there.
    static void YardLife(CityKit k)
    {
        World(k); k.Seed(595);
        foreach (double[] c in new double[][] { V(13, 1.0, -34.5), V(13.2, 0.8, -37.2), V(11.0, 0.85, -36.8), V(-22, 0.9, -41), V(-24.2, 0.75, -41.2), V(-36, 1.0, -40.6), V(-20, 1.0, 29.4), V(-22.4, 0.85, 29.2), V(-34, 1.0, 41), V(-36.3, 0.9, 40.8), V(-34.9, 0.8, 38.8), V(14, 1.0, 29.0), V(16.2, 0.8, 29.4) }) Crate(k, c[0], 0, c[2], c[1], k.Between(-20, 20));
        Crate(k, 13.1, 1.81, -34.6, 0.75, 25); Crate(k, -34.1, 1.81, 40.9, 0.7, -15); Crate(k, -20.4, 1.81, 29.3, 0.7, 30);
        foreach (double[] b in new double[][] { V(-10, 0.9, -41.4), V(-12.1, 0.8, -41.7), V(-44, 0.95, -41.2), V(-47, 0.95, 30), V(-45.2, 0.8, 29), V(-26, 0.9, 41.6), V(17, 0.9, -41.5) }) Barrel(k, b[0], b[2], b[1], false);
        Cart(k, -29, -38.4, 12); Cart(k, -42, 36, -24); Cart(k, 24, 30, 70);
        foreach (double x in new double[] { -44, -26, -6, 12.4 }) LampPost(k, x, 0, x == -6 ? -40.5 : -40); foreach (double x in new double[] { -46, -26, 19 }) LampPost(k, x, 0, x == 19 ? 24 : 33.5);
        foreach (double x in new double[] { -38, -14 }) Bench(k, x, x == -14 ? 41.8 : -34.5, x == -14 ? 180 : 180);
        // washing across the lane and the yard
        foreach (double[] line in new double[][] { V(-33, 18.5, -24.4), V(-9, 16.5, -24.4), V(-31, 17, 26.8) })
        {
            double z0 = line[2], z1 = z0 < 0 ? -43.8 : 43.2, x = line[0]; k.Bar(CityKit.Iron, V(x, line[1], z0), V(x, line[1] - 0.4, z1), 0.06);
            for (double t = 0.16; t < 0.9; t += 0.15) { double z = z0 + (z1 - z0) * t, h = k.Between(1.6, 2.6), w = k.Between(0.7, 1.1), y = line[1] - 0.4 * t; k.Colour(new string[] { "#f3ead6", "#6f9a9c", "#c9886a", "#d9b98a" }[k.Pick(4)]); k.Face(CityKit.Paint, V(x, y - h, z + w), V(x, y - h, z - w), V(x, y, z - w), V(x, y, z + w)); k.Face(CityKit.Paint, V(x, y - h, z - w), V(x, y - h, z + w), V(x, y, z + w), V(x, y, z - w)); }
        }
        // the four posts of the upper street, as ironwork: a stone foot and brass collars
        foreach (double px in new double[] { -48, 8 }) foreach (double pz in new double[] { -28, 28 })
        {
            k.Box(CityKit.Stone, px - 1.25, 0, pz - 1.25, px + 1.25, 1.6, pz + 1.25, "d"); k.Box(CityKit.Stone, px - 1.4, 1.6, pz - 1.4, px + 1.4, 1.9, pz + 1.4);
            foreach (double h in new double[] { 1.9, 8.2, 22, 38, 54 }) k.Box(h == 1.9 ? CityKit.Copper : CityKit.Brass, px - 1.16, h, pz - 1.16, px + 1.16, h + 0.4, pz + 1.16);
            foreach (double u in new double[] { -1.06, 0.86 }) foreach (double w in new double[] { -1.06, 0.86 }) k.Box(CityKit.Petrol, px + u, 2.3, pz + w, px + u + 0.2, 57, pz + w + 0.2, "td");
        }
        // a hoist on the back of the dispatch hall
        k.F = KitFrame.Facing(-4, 0, -24.1, 180, false); k.Bar(CityKit.Petrol, V(0, 16.5, 0), V(0, 16.5, 5.2), 0.45); k.Bar(CityKit.Petrol, V(0, 13.2, 0), V(0, 16.3, 3.6), 0.28); k.Tube(CityKit.Brass, V(-0.35, 16.0, 4.6), V(0.35, 16.0, 4.6), 0.6, 0.6, 12, true); k.Bar(CityKit.Iron, V(0, 15.6, 4.6), V(0, 13.6, 4.6), 0.1); Crate(k, -4, 12.0, -28.7, 0.85, 0);
        World(k);
    }
}

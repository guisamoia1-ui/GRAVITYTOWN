// RoofWalk: the Lamplighters' Walk over Clockgate (GT-B01 / T1.5): a fire stair from the square, the roofs of the north row
// joined by iron stairs and planks, the way behind the gable clock of the dispatch hall, and the terrace under the north
// dial of the clock tower. References: WORLD-01 A ("Roof Route (with Rails)", "ROOF, Escape Route"), WORLD-01 B (roofs with
// people, brass and lanterns), REF-U01 (copper rails, planters, warm lamps).
//
// World coordinates, in studs. Solid boxes, ramps, signs and lights are in src/gt002/art/districts/clockgate-square.json; the
// heights below are those of the solid roofs in old-uptown.json. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    // the fire stair: two lanes, five flights between a north and a south landing
    const double StairEast = -53.1, StairMid = -56.6, StairWest = -60.1, FlightNorth = -20.2, FlightSouth = -12.6, LandingNorth = -23.2, LandingSouth = -9.6;
    const double RoofA = 33.2, RoofB = 33.1, RoofC = 27.1, RoofD = 28.5, FlightRise = RoofA / 5, TerraceY = 30.0;

    static bool Walk(CityKit k, string name)
    {
        switch (name)
        {
            case "RoofStair": RoofStair(k); break;
            case "RoofWalk": RoofWalk(k); break;
            case "RoofPipe": RoofPipe(k); break;
            case "DialTerrace": DialTerrace(k); break;
            default: return false;
        }
        return true;
    }

    // A rail between two points of a floor or of a flight: posts, a copper hand rail and two thin bars.
    static void WalkRail(CityKit k, double[] a, double[] b, double step)
    {
        double long3 = Math.Sqrt((b[0] - a[0]) * (b[0] - a[0]) + (b[2] - a[2]) * (b[2] - a[2])); int n = Math.Max(1, (int)Math.Round(long3 / step));
        for (int i = 0; i <= n; i++)
        {
            double t = (double)i / n, x = a[0] + (b[0] - a[0]) * t, y = a[1] + (b[1] - a[1]) * t, z = a[2] + (b[2] - a[2]) * t;
            k.Box(CityKit.Petrol, x - 0.11, y, z - 0.11, x + 0.11, y + 2.95, z + 0.11, "dt"); if (i == 0 || i == n) k.Ball(CityKit.Brass, x, y + 3.15, z, 0.2, 0.2, 0.2, 6, 4);
        }
        k.Tube(CityKit.Copper, V(a[0], a[1] + 2.95, a[2]), V(b[0], b[1] + 2.95, b[2]), 0.14, 0.14, 7, false);
        foreach (double h in new double[] { 1.0, 1.95 }) k.Bar(CityKit.Petrol, V(a[0], a[1] + h, a[2]), V(b[0], b[1] + h, b[2]), 0.09);
    }

    // The worn brass lip of a roof edge where couriers come up by the hook, with dark arrows that point in from the street (-z).
    static void HookSill(CityKit k, double x0, double x1, double y, double z)
    {
        k.Box(CityKit.Brass, x0 + 0.1, y - 0.1, z - 0.15, x1 - 0.1, y + 0.2, z + 0.42, "d"); int n = Math.Max(2, (int)Math.Round((x1 - x0) / 1.5));
        for (int i = 0; i < n; i++)
        {
            double x = x0 + (x1 - x0) * (i + 0.5) / n; k.Bar(CityKit.Petrol, V(x - 0.34, y + 0.21, z + 0.34), V(x, y + 0.21, z - 0.04), 0.09); k.Bar(CityKit.Petrol, V(x + 0.34, y + 0.21, z + 0.34), V(x, y + 0.21, z - 0.04), 0.09);
        }
    }

    // Open iron treads between two stringers. `along` 0: the flight runs in x, 1: in z. p0..p1 is its width.
    static void Treads(CityKit k, int along, double p0, double p1, double from, double yFrom, double to, double yTo, int n)
    {
        double run = (to - from) / n, rise = (yTo - yFrom) / n;
        for (int i = 0; i < n; i++)
        {
            double a = from + run * i, b = a + run * 1.06, y = yFrom + rise * (i + (rise > 0 ? 1 : 0)), lo = Math.Min(a, b), hi = Math.Max(a, b), nose = rise > 0 == run > 0 ? lo : hi;
            if (along == 0) { k.Box("CheckerPlate", lo, y - 0.13, p0, hi, y, p1); k.Box(CityKit.Brass, nose - 0.05, y - 0.16, p0, nose + 0.05, y + 0.02, p1, "lr"); }
            else { k.Box("CheckerPlate", p0, y - 0.13, lo, p1, y, hi); k.Box(CityKit.Brass, p0, y - 0.16, nose - 0.05, p1, y + 0.02, nose + 0.05, "fb"); }
        }
        foreach (double p in new double[] { p0, p1 })
        {
            double[] a = along == 0 ? V(from, yFrom - 0.1, p) : V(p, yFrom - 0.1, from), b = along == 0 ? V(to, yTo - 0.1, p) : V(p, yTo - 0.1, to);
            k.Bar(CityKit.Petrol, a, b, 0.42);
        }
    }

    // A deck of planks in an iron frame, its top at y.
    static void Planks(CityKit k, double x0, double z0, double x1, double z1, double y, double thick)
    {
        k.Box(CityKit.Petrol, x0, y - thick, z0, x1, y - 0.1, z1, thick > 0.3 ? "t" : "td"); k.Box(CityKit.Wood, x0 + 0.02, y - 0.1, z0 + 0.02, x1 - 0.02, y - 0.02, z1 - 0.02, "td");
        bool wide = x1 - x0 >= z1 - z0; double long2 = wide ? x1 - x0 : z1 - z0; int n = Math.Max(1, (int)Math.Round(long2 / 1.15));
        for (int i = 0; i < n; i++)
        {
            double a = long2 * i / n + 0.05, b = long2 * (i + 1) / n - 0.05, h = y + k.Between(-0.03, 0.03); string wood = k.Next() < 0.72 ? "WoodLight" : CityKit.Wood;
            if (wide) k.Box(wood, x0 + a, y - 0.1, z0 + 0.06, x0 + b, h, z1 - 0.06, "d"); else k.Box(wood, x0 + 0.06, y - 0.1, z0 + a, x1 - 0.06, h, z0 + b, "d");
        }
    }

    // The lamp that gives the walk its name: an iron post with a crook, a brass collar and a lantern over the way.
    static void WalkLamp(CityKit k, double x, double y, double z, double side)
    {
        k.Tube(CityKit.Petrol, V(x, y, z), V(x, y + 0.9, z), 0.3, 0.2, 8, false); k.Tube(CityKit.Petrol, V(x, y + 0.9, z), V(x, y + 6.3, z), 0.14, 0.11, 8, false); foreach (double h in new double[] { 0.85, 4.9 }) k.Tube(CityKit.Brass, V(x, y + h, z), V(x, y + h + 0.18, z), 0.24, 0.24, 8, true);
        double[] last = V(x, y + 6.3, z); for (int i = 1; i <= 5; i++) { double g = Math.PI * i / 5; double[] p = V(x, y + 6.3 + Math.Sin(g) * 0.75, z + side * (1 - Math.Cos(g)) * 0.65); k.Bar(CityKit.Petrol, last, p, 0.17); last = p; }
        k.Ball(CityKit.Brass, x, y + 6.35, z, 0.18, 0.18, 0.18, 6, 4); k.Lantern(x, last[1], last[2], 0.12, 0.95);
    }

    // A board of dark enamel in a gilt frame, for signs written by the game. Its middle at (u, v) of the frame.
    static void WalkBoard(CityKit k, double u, double v, double w, double wide, double high)
    {
        k.Colour("#14181a"); k.Box(CityKit.Paint, u - wide / 2, v - high / 2, w - 0.1, u + wide / 2, v + high / 2, w + 0.1);
        Frame(k, CityKit.Brass, u - wide / 2 - 0.08, v - high / 2 - 0.08, u + wide / 2 + 0.08, v + high / 2 + 0.08, w + 0.1, 0.14, 0.07);
        k.Box(CityKit.Petrol, u - wide / 2 - 0.1, v - high / 2 - 0.1, w - 0.16, u + wide / 2 + 0.1, v + high / 2 + 0.1, w - 0.1);
    }

    // --- the fire stair in the square --------------------------------------------------------------------------------

    static void RoofStair(CityKit k)
    {
        World(k); k.Seed(1501);
        double[] posts = { StairWest, StairMid, StairEast };
        foreach (double x in posts) foreach (double z in new double[] { LandingNorth, LandingSouth })
        {
            k.Box(CityKit.Stone, x - 0.5, 0, z - 0.5, x + 0.5, 0.9, z + 0.5, "d"); k.Box(CityKit.Petrol, x - 0.2, 0.9, z - 0.2, x + 0.2, RoofA + (x == StairMid ? 0 : 3), z + 0.2, "d");
            for (int i = 1; i <= 5; i++) k.Box(CityKit.Brass, x - 0.3, FlightRise * i - 0.75, z - 0.3, x + 0.3, FlightRise * i - 0.5, z + 0.3);
        }
        for (int i = 0; i < 5; i++)
        {
            bool north = i % 2 == 0; double y0 = FlightRise * i, y1 = y0 + FlightRise, x0 = north ? StairMid : StairWest, x1 = north ? StairEast : StairMid, from = north ? FlightSouth : FlightNorth, to = north ? FlightNorth : FlightSouth;
            Treads(k, 1, x0 + 0.12, x1 - 0.12, from, y0, to, y1, 12); foreach (double x in new double[] { x0, x1 }) WalkRail(k, V(x, y0, from), V(x, y1, to), 2.6);
            // the landing where it ends
            double a = north ? LandingNorth : FlightSouth, b = north ? FlightNorth : LandingSouth; if (i < 4) k.Box("CheckerPlate", StairWest, y1 - 0.14, a, StairEast, y1, b, "d");
            if (i == 4) { Planks(k, StairWest, -25.2, StairEast, FlightNorth, RoofA, 0.42); foreach (double x in posts) k.Bar(CityKit.Petrol, V(x, RoofA - 2.6, LandingNorth), V(x, RoofA - 0.4, -25), 0.22); }
            else foreach (double z in new double[] { a, b }) k.Box(CityKit.Petrol, StairWest, y1 - 0.5, z - 0.12, StairEast, y1 - 0.14, z + 0.12, "lr");
            double end = north ? LandingNorth : LandingSouth; if (i < 4) { WalkRail(k, V(StairWest, y1, end), V(StairEast, y1, end), 3.5); foreach (double x in new double[] { StairWest, StairEast }) WalkRail(k, V(x, y1, a), V(x, y1, b), 3.2); }
            if (i == 1 || i == 3) k.Lantern(StairMid, y1 - 0.5, LandingSouth + 0.5, 0.4, 0.95); else if (i < 4) k.Lantern(StairMid, y1 - 0.5, LandingNorth + 0.6, 0.4, 0.95);
        }
        // the open side of the highest landing, over the fourth flight, and its ends
        WalkRail(k, V(StairWest, RoofA, FlightNorth), V(StairMid, RoofA, FlightNorth), 3.5); WalkRail(k, V(StairWest, RoofA, -25.2), V(StairEast, RoofA, -25.2), 3.5); WalkRail(k, V(StairWest, RoofA, -22.6), V(StairWest, RoofA, FlightNorth), 2.6); WalkRail(k, V(StairEast, RoofA, -25.2), V(StairEast, RoofA, -23), 2.4);
        // braces between the posts, light enough to look through
        foreach (double x in new double[] { StairWest, StairEast }) for (int i = 0; i < 5; i++) { double y0 = FlightRise * i + 0.4, y1 = y0 + FlightRise - 1; if (i % 2 == (x == StairWest ? 0 : 1)) k.Bar(CityKit.Petrol, V(x, y0, LandingNorth), V(x, y1, LandingSouth), 0.13); }
        // the board over the first step, and a newel with a lamp
        k.F = KitFrame.Facing(StairMid, 0, LandingSouth + 0.35, 0, false); WalkBoard(k, 0, 10.4, 0, 6.6, 2.3); foreach (double u in new double[] { -2.6, 2.6 }) k.Bar(CityKit.Iron, V(u, 11.6, 0), V(u, FlightRise * 2 - 0.4, -0.2), 0.08); World(k);
        WalkLamp(k, StairEast + 0.4, 0, LandingSouth + 0.7, 1);
        // the bridge to the terrace goes down a little, the gangway to the first roof does not
        Treads(k, 0, -25.1, -22.7, StairWest, RoofA, -65.6, TerraceY, 8); foreach (double z in new double[] { -25.2, -22.6 }) WalkRail(k, V(StairWest, RoofA, z), V(-65.6, TerraceY, z), 2.8);
        Planks(k, StairEast, -23, -49.2, FlightNorth, RoofA, 0.42); foreach (double z in new double[] { -23, FlightNorth }) WalkRail(k, V(StairEast, RoofA, z), V(-49.8, RoofA, z), 1.7);
        foreach (double z in new double[] { -22.8, -20.4 }) k.Bar(CityKit.Petrol, V(-50, RoofA - 3.2, z), V(-52.8, RoofA - 0.4, z), 0.24);
        k.FlowerBox(StairWest + 0.4, StairMid - 0.4, RoofA + 1.9, FlightNorth + 0.05, "#d9567a");
    }

    // --- the roofs of the north row ----------------------------------------------------------------------------------

    static void RoofWalk(CityKit k)
    {
        World(k); k.Seed(1511);
        const double front = -14.4, back = -18;
        // the bakery: planks from the gangway to the front, a pigeon house and washing
        Planks(k, -49.3, -23.1, -45.9, back, RoofA + 0.05, 0.16); Planks(k, -49.3, back, -38.05, front - 0.15, RoofA + 0.05, 0.16);
        // the rail leaves a bay open over the street: the houses above hang low here, and a hook comes in under them
        WalkRail(k, V(-49.8, RoofA, front), V(-47, RoofA, front), 1.4); WalkRail(k, V(-41, RoofA, front), V(-38.2, RoofA, front), 1.4); HookSill(k, -47, -41, RoofA, front); WalkRail(k, V(-49.8, RoofA, FlightNorth), V(-49.8, RoofA, front), 2.4);
        PigeonHouse(k, -43.2, RoofA, -21.6);
        WalkLamp(k, -49.3, RoofA, front - 0.4, -1); WalkLamp(k, -38.1, RoofA, front - 0.4, -1);
        // the outfitter's roof garden, between the balustrade that was there and a hedge of planters
        Planks(k, -37.95, -23.7, -26.05, -15.6, RoofB + 0.06, 0.16);
        foreach (double[] p in new double[][] { V(-36.9, 0, -22.6), V(-31.9, 0, -22.7), V(-27.3, 0, -19.0) }) { KitFrame before = k.F; k.F = KitFrame.Facing(0, RoofB + 0.06, 0, 0, false); Planter(k, p[0], p[2]); k.F = before; }
        { KitFrame before = k.F; k.F = KitFrame.Facing(0, RoofB + 0.06, 0, 0, false); RingPost(k, -33.9, -21.8); k.F = before; }
        WaterTank(k, -28.4, RoofB, -21.6);
        for (int s = 0; s < 2; s++) // festoon lights over the garden
        {
            double[] a = V(-37.8, RoofB + 6.6, s == 0 ? -15 : -23.4), b = V(-26.2, RoofB + 6.6, s == 0 ? -23.4 : -15), last = a;
            for (int i = 1; i <= 9; i++) { double t = i / 9.0; double[] p = V(a[0] + (b[0] - a[0]) * t, a[1] - Math.Sin(Math.PI * t) * 1.1, a[2] + (b[2] - a[2]) * t); k.Bar(CityKit.Iron, last, p, 0.05); if (i < 9) k.Ball("LampLit", p[0], p[1] - 0.26, p[2], 0.17, 0.21, 0.17, 6, 4); last = p; }
            foreach (double[] e in new double[][] { a, b }) k.Tube(CityKit.Petrol, V(e[0], RoofB, e[2]), V(e[0], e[1] + 0.2, e[2]), 0.13, 0.1, 6, false);
        }
        // the board that points up the shaft to the upper street: read with the back to the lane
        foreach (double x in new double[] { -30.9, -26.7 }) k.Box(CityKit.Petrol, x - 0.1, RoofB, front - 0.5, x + 0.1, RoofB + 6.2, front - 0.3, "d"); k.F = KitFrame.Facing(-28.8, 0, front - 0.45, 180, false); WalkBoard(k, 0, RoofB + 5, 0.1, 4.2, 1.9); World(k);
        // down to the watchmaker's roof
        Treads(k, 0, back + 0.1, front - 0.3, -26, RoofB, -19.2, RoofC, 10); foreach (double z in new double[] { back, front - 0.15 }) WalkRail(k, V(-26, RoofB, z), V(-19.2, RoofC, z), 2.4); WalkRail(k, V(-26.05, RoofB, back), V(-26.05, RoofB, -23.6), 2.8);
        Planks(k, -25.2, back, -13.9, front - 0.15, RoofC + 0.05, 0.16); WalkRail(k, V(-19.2, RoofC, front), V(-13.2, RoofC, front), 2.4);
        Skylight(k, -22.6, RoofC, -20.7); WalkLamp(k, -18.9, RoofC, front - 0.4, -1);
        Treads(k, 0, back + 0.5, front - 0.5, -15.6, RoofC, -13, RoofD, 4);
        // the dispatch hall: two steep roofs, and the works of its clock between them
        Planks(k, -12.4, -17.7, -5.8, -13.75, RoofD + 0.05, 0.16); Planks(k, 5.8, -17.7, 12.4, -13.75, RoofD + 0.05, 0.16); foreach (double s in new double[] { -1, 1 }) WalkRail(k, V(s * 12.6, RoofD, -13.6), V(s * 5.9, RoofD, -13.6), 2.4);
        Planks(k, -5.8, -17.7, 5.8, -13.85, RoofD + 0.05, 0.45); WalkRail(k, V(-5.8, RoofD, -17.7), V(5.8, RoofD, -17.7), 2.4); foreach (double x in new double[] { -4, 0, 4 }) k.Box(CityKit.Petrol, x - 0.16, 24.4, -17.6, x + 0.16, RoofD - 0.4, -17.3, "dt");
        ClockWorks(k); WalkLamp(k, -12.5, RoofD, -14, -1); WalkLamp(k, 5.9, RoofD, -14, -1);
        // the end of the walk: a bench over the street, and the way down by the arcade's roof
        WalkRail(k, V(12.6, RoofD, -13.6), V(12.6, RoofD, -21.4), 2.6); { KitFrame before = k.F; k.F = KitFrame.Facing(11.5, RoofD + 0.05, -15.7, -90, false); BenchHere(k); k.F = before; }
        k.F = KitFrame.Facing(12.6, 0, -19.6, -90, false); WalkBoard(k, 0, RoofD + 4.3, 0, 3.4, 1.5); World(k);
    }

    // The same bench as in the square, in the frame that is set.
    static void BenchHere(CityKit k)
    {
        for (int i = 0; i < 3; i++) k.Box("WoodLight", -1.7, 1.4, -0.7 + i * 0.48, 1.7, 1.55, -0.32 + i * 0.48); for (int i = 0; i < 2; i++) k.Box("WoodLight", -1.7, 2.0 + i * 0.6, -0.95, 1.7, 2.45 + i * 0.6, -0.8);
        foreach (double u in new double[] { -1.4, 1.4 }) { k.Box(CityKit.Petrol, u - 0.1, 0, -0.9, u + 0.1, 3.1, -0.72, "d"); k.Box(CityKit.Petrol, u - 0.1, 0, 0.4, u + 0.1, 1.4, 0.6, "d"); }
    }

    static void PigeonHouse(CityKit k, double x, double y, double z)
    {
        foreach (double u in new double[] { -1.5, 1.5 }) foreach (double w in new double[] { -0.8, 0.8 }) k.Box(CityKit.Wood, x + u - 0.1, y, z + w - 0.1, x + u + 0.1, y + 1.5, z + w + 0.1, "dt");
        k.Colour("#2f6f6b"); k.Box(CityKit.Paint, x - 1.7, y + 1.5, z - 1, x + 1.7, y + 3.7, z + 1); k.Colour("#1c1d1f"); for (int i = 0; i < 4; i++) for (int j = 0; j < 2; j++) { double u = x - 1.2 + i * 0.8, v = y + 1.85 + j * 0.95; k.Box(CityKit.Paint, u - 0.22, v, z + 1, u + 0.22, v + 0.5, z + 1.02, "b"); k.Box("WoodLight", u - 0.3, v - 0.1, z + 1, u + 0.3, v, z + 1.35, "b"); }
        k.Face("RoofMetal", V(x - 2, y + 3.6, z + 1.35), V(x + 2, y + 3.6, z + 1.35), V(x + 2, y + 4.7, z), V(x - 2, y + 4.7, z)); k.Face("RoofMetal", V(x + 2, y + 3.6, z - 1.35), V(x - 2, y + 3.6, z - 1.35), V(x - 2, y + 4.7, z), V(x + 2, y + 4.7, z)); foreach (double s in new double[] { -1.7, 1.7 }) { k.Colour("#e9d9b6"); double[] a = V(x + s, y + 3.7, z - 1), b = V(x + s, y + 3.7, z + 1), c = V(x + s, y + 4.62, z); k.Face(CityKit.Paint, a, b, c); k.Face(CityKit.Paint, b, a, c); }
        k.Colour("#d8dadc"); foreach (double[] p in new double[][] { V(-1.25, 4.75, 0), V(0.3, 4.78, 0), V(1.3, 1.95, 1.3) }) { k.Ball(CityKit.Paint, x + p[0], y + p[1] + 0.16, z + p[2], 0.26, 0.17, 0.16, 7, 4); k.Ball(CityKit.Paint, x + p[0] + 0.22, y + p[1] + 0.36, z + p[2], 0.11, 0.11, 0.1, 6, 4); }
    }

    static void WaterTank(CityKit k, double x, double y, double z)
    {
        foreach (double u in new double[] { -1.1, 1.1 }) foreach (double w in new double[] { -1.1, 1.1 }) k.Box(CityKit.Petrol, x + u - 0.13, y, z + w - 0.13, x + u + 0.13, y + 2.3, z + w + 0.13, "dt"); k.Box(CityKit.Petrol, x - 1.5, y + 2.2, z - 1.5, x + 1.5, y + 2.45, z + 1.5);
        k.Tube(CityKit.Wood, V(x, y + 2.45, z), V(x, y + 6.2, z), 1.65, 1.55, 14, false); foreach (double h in new double[] { 2.9, 4.2, 5.5 }) k.Tube(CityKit.Brass, V(x, y + h, z), V(x, y + h + 0.17, z), 1.69, 1.67, 14, false); k.Tube(CityKit.Copper, V(x, y + 6.15, z), V(x, y + 7.5, z), 1.85, 0.08, 14, false); k.Tube(CityKit.Copper, V(x - 1.2, y + 2.3, z + 1.4), V(x - 1.2, y, z + 1.4), 0.16, 0.16, 8, false);
    }

    static void Skylight(CityKit k, double x, double y, double z)
    {
        k.Box(CityKit.Stone, x - 2, y, z - 1.4, x + 2, y + 0.5, z + 1.4, "d"); double t = y + 1.7; k.Picture("WindowLit_A", V(x - 1.9, y + 0.5, z + 1.3), V(x + 1.9, y + 0.5, z + 1.3), V(x + 1.9, t, z), V(x - 1.9, t, z)); k.Picture("WindowLit_A", V(x + 1.9, y + 0.5, z - 1.3), V(x - 1.9, y + 0.5, z - 1.3), V(x - 1.9, t, z), V(x + 1.9, t, z));
        foreach (double u in new double[] { -1.9, -0.63, 0.63, 1.9 }) foreach (double s in new double[] { -1.32, 1.32 }) k.Bar(CityKit.Petrol, V(x + u, y + 0.5, z + s), V(x + u, t + 0.02, z), 0.12); k.Bar(CityKit.Copper, V(x - 2, t + 0.05, z), V(x + 2, t + 0.05, z), 0.2);
        foreach (double u in new double[] { -1.9, 1.9 }) { double[] a = V(x + u, y + 0.5, z - 1.3), b = V(x + u, y + 0.5, z + 1.3), c = V(x + u, t, z); k.Face(CityKit.Petrol, a, b, c); k.Face(CityKit.Petrol, b, a, c); }
    }

    // What moves the hands over the street: a train of wheels on the back of the gable, a pendulum and two weights.
    static void ClockWorks(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, -13.85, 180, false); double y = RoofD;
        k.Box(CityKit.Petrol, -3.6, y + 0.9, 0, 3.6, y + 1.2, 0.5, "b"); foreach (double u in new double[] { -3.4, 3.4 }) k.Box(CityKit.Petrol, u - 0.16, y, 0, u + 0.16, y + 3.6, 0.4, "bd");
        Gear(k, 0, y + 1.9, 0.12, 1.65, 20, CityKit.Brass); Gear(k, 2.15, y + 2.75, 0.24, 0.85, 12, CityKit.Copper); Gear(k, -1.95, y + 3.0, 0.2, 1.0, 14, CityKit.Brass); Gear(k, -2.9, y + 1.75, 0.3, 0.6, 10, CityKit.Copper);
        k.Bar(CityKit.Iron, V(1.0, y + 3.7, 0.55), V(1.35, y + 0.75, 0.55), 0.09); k.F = KitFrame.Facing(0, 0, -13.85 - 0.5, 180, false); k.Disc(CityKit.Brass, 1.38, y + 0.6, 0.08, 0.42, 16);
        foreach (double u in new double[] { -4.6, 4.6 }) { k.Bar(CityKit.Iron, V(u, y + 3.9, -0.1), V(u, y + 2.1, -0.1), 0.05); k.Tube(CityKit.Brass, V(u, y + 0.9, -0.1), V(u, y + 2.1, -0.1), 0.26, 0.26, 10, true); }
        World(k);
    }

    // The low steam main across the way, for a leap: 4.2 long in z, 1.7 high, around the middle of its foot.
    static void RoofPipe(CityKit k)
    {
        World(k); k.Tube(CityKit.Copper, V(0, 1.3, -2.1), V(0, 1.3, 2.1), 0.36, 0.36, 12, true); foreach (double z in new double[] { -2.0, 0, 2.0 }) k.Tube(CityKit.Brass, V(0, 1.3, z - 0.12), V(0, 1.3, z + 0.12), 0.45, 0.45, 12, true);
        foreach (double z in new double[] { -1.4, 1.4 }) { k.Box(CityKit.Petrol, -0.35, 0, z - 0.14, 0.35, 0.14, z + 0.14, "d"); k.Box(CityKit.Petrol, -0.14, 0.14, z - 0.12, 0.14, 1.0, z + 0.12, "dt"); }
        k.Colour("#d9a92f"); foreach (double x in new double[] { -1.5, 1.35 }) k.Box(CityKit.Paint, x, 0.07, -1.8, x + 0.15, 0.1, 1.8, "d");
    }

    // --- the terrace under the north dial ------------------------------------------------------------------------------

    static void DialTerrace(CityKit k)
    {
        World(k); k.Seed(1521);
        const double x0 = -84, x1 = -65.6, z0 = -28.4, z1 = -22.55, y = TerraceY, room = -77.8; double roof = y + 9;
        Planks(k, x0, z0, x1, z1, y, 0.6); k.Box(CityKit.Brass, x0 - 0.05, y - 0.5, z0 - 0.06, x1 + 0.05, y - 0.36, z0, "f"); k.Box(CityKit.Brass, x0 - 0.06, y - 0.5, z0, x0, y - 0.36, z1, "r");
        // brackets against the tower and two posts where there is no tower
        foreach (double x in new double[] { -76.6, -72, -67.4 }) { k.Bar(CityKit.Petrol, V(x, y - 6, -21.7), V(x, y - 0.7, -27.6), 0.36); k.Bar(CityKit.Petrol, V(x, y - 0.75, -21.7), V(x, y - 0.75, -28), 0.3); k.Bar(CityKit.Petrol, V(x, y - 6, -21.9), V(x, y - 0.7, -21.9), 0.3); k.F = KitFrame.Facing(x, y - 1.9, -23.6, 90, false); k.Ring(CityKit.Brass, 0, 0, 0.5, 0.72, -0.12, 0.12, 0, 360, 14, 1); World(k); }
        foreach (double z in new double[] { -28, -24.2 }) { k.Box(CityKit.Stone, -84.05, 0, z - 0.55, -82.95, 1.2, z + 0.55, "d"); k.Box(CityKit.Petrol, -83.75, 1.2, z - 0.25, -83.25, y - 0.6, z + 0.25, "dt"); foreach (double h in new double[] { 1.2, 10.5, 20 }) k.Box(CityKit.Brass, -83.85, h, z - 0.35, -83.15, h + 0.25, z + 0.35); }
        k.Bar(CityKit.Petrol, V(-83.5, y - 8, -28), V(-83.5, y - 0.7, -24.2), 0.14); k.Bar(CityKit.Petrol, V(-83.5, y - 0.7, -28), V(-83.5, y - 8, -24.2), 0.14);
        WalkRail(k, V(x0 + 0.15, y, z0 + 0.15), V(x1, y, z0 + 0.15), 2.6); WalkRail(k, V(x0 + 0.15, y, z0 + 0.15), V(x0 + 0.15, y, z1), 2.8); WalkRail(k, V(x0 + 0.15, y, z1), V(-78.4, y, z1), 2.8); WalkRail(k, V(x1, y, z0 + 0.15), V(x1, y, -25.2), 2.8);
        for (double x = -77; x < -66.5; x += 3.6) k.FlowerBox(x, x + 2.4, y + 1.7, z0 - 0.5, Flowers[k.Pick(4)]);
        // the lamplighters' room: a roof of iron and glass over a bench, a lantern and a stove; what is under it is stable
        foreach (double x in new double[] { x0 + 0.3, room }) foreach (double z in new double[] { z0 + 0.3, z1 - 0.2 }) { k.Tube(CityKit.Petrol, V(x, y, z), V(x, roof, z), 0.17, 0.14, 8, false); k.Box(CityKit.Brass, x - 0.26, roof - 1.2, z - 0.26, x + 0.26, roof - 1.0, z + 0.26); }
        foreach (double z in new double[] { z0 + 0.3, z1 - 0.2 }) { k.F = KitFrame.Facing(x0 + 0.3, 0, z, 0, false); Bracket(k, 1, roof - 1.9, roof, 1.7); k.F = KitFrame.Facing(room, 0, z, 0, false); Bracket(k, -1, roof - 1.9, roof, 1.7); World(k); }
        k.Box(CityKit.Petrol, x0 - 0.2, roof, z0 - 0.2, room + 0.5, roof + 0.4, z0 + 0.3); k.Box(CityKit.Petrol, x0 - 0.2, roof, z1 - 0.4, room + 0.5, roof + 0.4, z1 + 0.1); foreach (double x in new double[] { x0 - 0.2, room + 0.1 }) k.Box(CityKit.Petrol, x, roof, z0 + 0.3, x + 0.4, roof + 0.4, z1 - 0.4, "fb");
        double mid = (z0 + z1) / 2, high = roof + 2.1; GlassRoof(k, V(x0 - 0.3, roof + 0.4, z1 + 0.2), V(room + 0.6, roof + 0.4, z1 + 0.2), V(room + 0.6, high, mid), V(x0 - 0.3, high, mid)); GlassRoof(k, V(room + 0.6, roof + 0.4, z0 - 0.3), V(x0 - 0.3, roof + 0.4, z0 - 0.3), V(x0 - 0.3, high, mid), V(room + 0.6, high, mid));
        for (int i = 0; i <= 3; i++) { double x = x0 - 0.2 + (room + 0.6 - x0) * i / 3; k.Bar(CityKit.Petrol, V(x, roof + 0.4, z1 + 0.1), V(x, high, mid), 0.16); k.Bar(CityKit.Petrol, V(x, roof + 0.4, z0 - 0.2), V(x, high, mid), 0.16); } k.Bar(CityKit.Copper, V(x0 - 0.5, high + 0.08, mid), V(room + 0.8, high + 0.08, mid), 0.3);
        k.Lantern(-80.9, roof + 1.9, mid, 1.6, 1.35); k.F = KitFrame.Facing(-82.6, y, mid, 90, false); BenchHere(k); World(k);
        k.Tube(CityKit.Iron, V(-79, y, -27.3), V(-79, y + 2.2, -27.3), 0.55, 0.5, 10, true); k.Tube(CityKit.Iron, V(-79, y + 2.2, -27.3), V(-79, roof + 2.6, -27.3), 0.16, 0.16, 8, false); k.Picture("LampLit", V(-79.25, y + 0.7, -26.76), V(-78.75, y + 0.7, -26.76), V(-78.75, y + 1.3, -26.76), V(-79.25, y + 1.3, -26.76));
        // the brass glass that looks at the next quarters, a ring for whoever stays when the pull turns, and flowers
        Spyglass(k, -73.4, y, -26.9); { KitFrame before = k.F; k.F = KitFrame.Facing(0, y, 0, 0, false); RingPost(k, -69.2, -27.3); Planter(k, -66.9, -27.1); k.F = before; }
        k.Lantern(-70.2, y + 0.0, z0 - 0.4, 0.6, 0.8); k.Lantern(-76, y + 0.0, z0 - 0.4, 0.6, 0.8);
        // plates that say what one sees: west and north
        k.F = KitFrame.Facing(x0 + 0.35, y, mid, 90, false); WalkBoard(k, 0, 3.9, 0, 4.4, 1.5); k.F = KitFrame.Facing(-73.4, y, z0 + 0.4, 0, false); WalkBoard(k, 3.2, 2.0, 0, 3.6, 1.3); World(k);
    }

    static void Spyglass(CityKit k, double x, double y, double z)
    {
        k.Tube(CityKit.Petrol, V(x, y, z), V(x, y + 0.3, z), 0.7, 0.5, 10, true); k.Tube(CityKit.Petrol, V(x, y + 0.3, z), V(x, y + 3.6, z), 0.18, 0.14, 8, false); k.Ball(CityKit.Brass, x, y + 3.8, z, 0.3, 0.3, 0.3, 8, 6);
        double[] a = V(x + 0.7, y + 3.75, z + 1.35), b = V(x - 0.95, y + 4.3, z - 1.75); Func<double, double[]> on = delegate(double t) { return V(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t); };
        k.Tube(CityKit.Brass, on(0), on(0.35), 0.16, 0.2, 10, true); k.Tube(CityKit.Copper, on(0.35), on(0.7), 0.24, 0.27, 10, true); k.Tube(CityKit.Brass, on(0.7), on(1), 0.31, 0.38, 10, true); k.Tube(CityKit.Brass, on(-0.05), on(0), 0.23, 0.23, 10, true);
    }
}

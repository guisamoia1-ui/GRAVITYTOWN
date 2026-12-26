// OldUptown: the first stretch of street of the district, composed with CityKit around the lab's own volumes.
// Reference: references/boards/REF-U01-uptown-metropolis.png (brick arches, petrol iron, striped canvas, warm lanterns,
// copper rails, terraces and the capital's clock tower) and the tapes in references/vhs-stills.
//
// World coordinates, in studs. The street runs along x from the square (-50, see ClockgateWard.cs) to the gate (+14), 28 wide. Nothing here
// enters the flight volumes: x -44..-24, z -10..10 over Launch, x 24..44, z -10..10 in the shaft, and the way between
// them. Solid boxes for these buildings are in src/gt002/art/districts/old-uptown.json.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    const double Front = 14, Deck = 58, Upper = 60;

    public static CityKit Build(string name)
    {
        CityKit k = new CityKit();
        switch (name)
        {
            case "StreetNorth": North(k); break;
            case "StreetSouth": South(k); break;
            case "StreetFloor": Floor(k); break;
            case "Ironwork": Iron(k); break;
            case "HangingHouses": Hanging(k); break;
            case "UpperStreet": UpperStreet(k); break;
            case "BackAlleys": BackAlleys(k); break;
            case "LowerDock": LowerDock(k); break;
            case "SkylineTown": SkylineTown(k); break;
            case "SkylineCapital": SkylineCapital(k); break;
            default: if (!BuildWard(k, name)) throw new ArgumentException("no composition named " + name); break;
        }
        return k;
    }

    static double[] V(double a, double b, double c) { return new double[] { a, b, c }; }

    // --- houses -----------------------------------------------------------------------------------------------------

    class House
    {
        public double Wide = 12; public string Wall = "BrickRed"; public int Floors = 3, Bays = 3; public bool Arched = true, DoorLeft = false, Shutters = false;
        public string Shop = null, Canvas = "CanvasStripeTeal", Flower = "#f3ead6", Roof = "mansard"; public int Balcony = 0, Seed = 1; public double FloorHeight = 6.1;
    }

    static double Height(House h) { return (h.Shop == null ? 0.8 : 9.4) + h.Floors * h.FloorHeight + 0.9; }

    static void Draw(CityKit k, House h)
    {
        k.Seed(h.Seed);
        double ground = h.Shop == null ? 0.8 : 9.4, top = Height(h), edge = 0.95;
        List<Opening> holes = new List<Opening>();
        List<Opening> windows = new List<Opening>();
        if (h.Shop != null) holes.Add(new Opening(edge, h.Wide - edge, 0, ground - 0.7, 0));
        double bay = (h.Wide - 2 * edge) / h.Bays, half = Math.Min(1.25, bay * 0.32);
        for (int f = 0; f < h.Floors; f++)
            for (int b = 0; b < h.Bays; b++)
            {
                double c = edge + bay * (b + 0.5), v = ground + f * h.FloorHeight + 1.25;
                bool door = h.Balcony == f + 1 && b == h.Bays / 2;
                windows.Add(new Opening(c - half, c + half, door ? v - 1.0 : v, v + 3.9, h.Arched ? half : 0));
            }
        holes.AddRange(windows);
        k.Wall(h.Wall, 0, 0, h.Wide, top, 0, holes);
        k.Face(h.Wall, V(0, 0, -3), V(0, 0, 0), V(0, top, 0), V(0, top, -3)); k.Face(h.Wall, V(h.Wide, 0, 0), V(h.Wide, 0, -3), V(h.Wide, top, -3), V(h.Wide, top, 0));
        k.Face("RoofMetal", V(0, top, 0), V(h.Wide, top, 0), V(h.Wide, top, -3), V(0, top, -3));
        foreach (Opening o in windows)
        {
            k.Window(o, 0, CityKit.Petrol, 2, 3, true);
            if (h.Shutters) k.Shutters(o, 0);
            else if (k.Next() < 0.28) k.FlowerBox(o.U0 - 0.2, o.U1 + 0.2, o.V0, 0.32, h.Flower);
        }
        for (int f = 0; f < h.Floors; f++) k.Box(CityKit.Stone, 0, ground + f * h.FloorHeight - 0.18, 0, h.Wide, ground + f * h.FloorHeight + 0.16, f == 0 ? 0.42 : 0.2, "blr");
        k.Quoins(0, ground + 0.3, top - 1.5, 0, 1); k.Quoins(h.Wide, ground + 0.3, top - 1.5, 0, -1);
        k.Cornice(-0.15, h.Wide + 0.15, top - 1.3, 0, 1.3, true);
        if (h.Shop != null)
        {
            k.Box(CityKit.Stone, 0, 0, 0, edge, ground - 0.2, 0.34, "bd"); k.Box(CityKit.Stone, h.Wide - edge, 0, 0, h.Wide, ground - 0.2, 0.34, "bd");
            k.Box(CityKit.Stone, -0.06, 0, 0, edge + 0.08, 1.2, 0.5, "bd"); k.Box(CityKit.Stone, h.Wide - edge - 0.08, 0, 0, h.Wide + 0.06, 1.2, 0.5, "bd");
            k.Shop(edge, h.Wide - edge, ground - 0.7, 0, h.Shop, h.DoorLeft);
            if (h.Canvas != null) k.Awning(h.Canvas, edge + 0.1, h.Wide - edge - 0.1, 7.15, 0.32, 2.5, 1.25);
            k.Lantern(h.DoorLeft ? h.Wide - 0.45 : 0.45, 8.2, 0.95, 0.4, 0.8); k.Bar(CityKit.Iron, V(h.DoorLeft ? h.Wide - 0.45 : 0.45, 8.2, 0.3), V(h.DoorLeft ? h.Wide - 0.45 : 0.45, 8.2, 1.05), 0.12);
        }
        if (h.Balcony > 0) { double c = h.Wide / 2, w = Math.Min(h.Wide * 0.36, bay * 0.5 + 1.4); k.Balcony(c - w, c + w, ground + (h.Balcony - 1) * h.FloorHeight + 0.22, 0, 1.7, h.Flower); }
        if (h.Roof == "mansard") k.Mansard(0, h.Wide, top, 0.35, 4.6, 1.5, 9.5, h.Wide > 11 ? 2 : 1);
        else if (h.Roof == "none") return; // a corner: the house beside it has the roof
        else
        {
            k.Box(CityKit.Stone, 0, top, -0.4, h.Wide, top + 0.5, 0.3, "d");
            for (double u = 0.5; u < h.Wide - 0.2; u += 0.9) k.Tube(CityKit.Stone, V(u, top + 0.5, -0.05), V(u, top + 1.7, -0.05), 0.2, 0.14, 6, false);
            k.Box(CityKit.Stone, 0, top + 1.7, -0.35, h.Wide, top + 2.05, 0.25);
            for (double u = 1.2; u < h.Wide - 0.8; u += 2.1) k.Bush(u, top + 0.9, -1.0, 1.0, h.Flower);
        }
        k.Chimney(h.DoorLeft ? 2.2 : h.Wide - 2.2, top + (h.Roof == "mansard" ? 3.4 : 0), -5.2, 3.2);
    }

    static void At(CityKit k, double x, double y, double z, double yaw, bool inverted) { k.F = KitFrame.Facing(x, y, z, yaw, inverted); }

    static void North(CityKit k)
    {
        At(k, -50, 0, -Front, 0, false);
        Draw(k, new House { Wide = 12, Wall = "BrickRed", Floors = 3, Shop = "bread", Seed = 3, Balcony = 2, Flower = "#f3ead6" });
        k.Pipe(11.6, 0.4, 27, 0.55, 0.26);
        At(k, -38, 0, -Front, 0, false);
        Draw(k, new House { Wide = 12, Wall = "PlasterCream", Floors = 4, Shop = "goods", Seed = 5, Arched = false, Shutters = true, DoorLeft = true, Canvas = "CanvasStripeCopper", Roof = "garden", Balcony = 3, Flower = "#e58a5a", FloorHeight = 5.7 });
        k.Ivy(1.4, 33, 0.3, 11, 2.4); k.Ivy(10.4, 33, 0.3, 7, 2.0);
        At(k, -26, 0, -Front, 0, false);
        Draw(k, new House { Wide = 13, Wall = "BrickCream", Floors = 2, Shop = "clocks", Seed = 9, Bays = 3, Flower = "#d9567a", Balcony = 0 });
        BracketClock(k, 0.4, 14.2, 0.3, 10.15);
        k.Banner(6.5, 15.6, 0.75, 2.2, 4.6);
        Hall(k, -13, -12.6, 0, true);
    }

    static void South(CityKit k)
    {
        // Seen from the street, u runs from the gate to the overlook.
        Hall(k, 13, 12.6, 180, false);
        At(k, -13, 0, Front, 180, false);
        Draw(k, new House { Wide = 13, Wall = "BrickRed", Floors = 3, Shop = "flowers", Seed = 21, Arched = true, Flower = "#f0c35a", Balcony = 1, Roof = "garden" });
        k.Ivy(11.6, 27, 0.3, 9, 2.2);
        At(k, -26, 0, Front, 180, false);
        Draw(k, new House { Wide = 12, Wall = "PlasterTeal", Floors = 2, Shop = "fruit", Seed = 25, Arched = false, DoorLeft = true, Canvas = "CanvasStripeCopper", Flower = "#f3ead6", Shutters = false, Balcony = 2 });
        k.Pipe(0.4, 0.4, 20, 0.55, 0.26);
        k.Banner(3.6, 15.6, 0.75, 2.2, 4.6);
        At(k, -38, 0, Front, 180, false);
        Draw(k, new House { Wide = 12, Wall = "BrickCream", Floors = 3, Shop = "goods", Seed = 31, Bays = 3, Flower = "#e58a5a", Balcony = 2 });
        BracketClock(k, 11.6, 14.2, 0.3, 10.15);
    }

    // The clock of REF-U01: a copper arm with a scroll and a round face on both sides, square to the street.
    static void BracketClock(CityKit k, double u, double v, double w, double hour)
    {
        KitFrame wall = k.F;
        k.Box(CityKit.Copper, u - 0.3, v - 1.4, w, u + 0.3, v + 1.8, w + 0.18, "b");
        k.Bar(CityKit.Copper, V(u, v + 1.35, w), V(u, v + 1.35, w + 3.1), 0.2);
        k.Bar(CityKit.Copper, V(u, v - 1.0, w), V(u, v + 1.2, w + 2.2), 0.14);
        double[] c = wall.Point(V(u, v - 0.35, w + 3.0));
        for (int side = 0; side < 2; side++)
        {
            double[] right = wall.R;
            double s = side == 0 ? 1 : -1;
            k.F = new KitFrame(c[0], c[1], c[2], wall.U, V(right[0] * s, right[1] * s, right[2] * s));
            k.Clock(0, 0, 0.02, 1.35, hour, 0.22);
        }
        k.F = wall;
        k.Ball(CityKit.Copper, u, v + 1.6, w + 3.0, 0.2, 0.32, 0.2, 7, 5);
    }

    // The two public buildings behind the counters: three great arches, a row of windows and a gable. The north one, the
    // dispatch hall, has the pigeonholes and the clock; the south one is Mara's cafe hall.
    static void Hall(CityKit k, double x, double z, double yaw, bool dispatch)
    {
        At(k, x, 0, z, yaw, false);
        k.Seed(dispatch ? 41 : 43);
        const double wide = 26, top = 24.5;
        string wall = dispatch ? "BrickRed" : "PlasterCream";
        List<Opening> arches = new List<Opening>(), windows = new List<Opening>();
        foreach (double c in new double[] { 4.7, 13, 21.3 }) arches.Add(new Opening(c - 3.1, c + 3.1, 0, 12.2, 3.1));
        for (int i = 0; i < 7; i++) { double c = 2.6 + i * 3.47; windows.Add(new Opening(c - 0.95, c + 0.95, 17.6, 21.8, 0.95)); }
        List<Opening> all = new List<Opening>(arches); all.AddRange(windows);
        k.Wall(wall, 0, 0, wide, top, 0, all);
        foreach (Opening o in windows) k.Window(o, 0, CityKit.Petrol, 2, 3, true);
        Opening way = dispatch ? arches[2] : arches[0]; // the east arch, x 5.2..11.4, goes through to the lane behind
        foreach (Opening o in arches) if (o != way) GreatArch(k, o, dispatch);
        Passage(k, way, dispatch ? 8.4 : 10.8); // the last three studs are the loading porch of the rear wall
        foreach (double u in new double[] { 0, 8.35, 16.65, 25 })
        {
            double w = u == 0 || u == 25 ? 1.0 : 1.0;
            k.Box(CityKit.Stone, u, 0, 0, u + w, 14.6, 0.4, "bd"); k.Box(CityKit.Stone, u - 0.15, 0, 0, u + w + 0.15, 1.5, 0.6, "bd"); k.Box(CityKit.Stone, u - 0.12, 8.6, 0, u + w + 0.12, 9.1, 0.55, "b");
        }
        k.Box(CityKit.Stone, 0, 14.4, 0, wide, 15.0, 0.75, "b"); k.Box(CityKit.Petrol, 0, 15.0, 0, wide, 16.4, 0.3, "b"); k.Box(CityKit.Stone, 0, 16.4, 0, wide, 16.8, 0.6, "b");
        k.Cornice(-0.2, wide + 0.2, top - 1.4, 0, 1.4, true);
        for (int side = 0; side < 2; side++) // the hall stands out from the row by 1.4
        {
            double u = side == 0 ? 0 : wide;
            if (side == 0) k.Face(wall, V(u, 0, -1.5), V(u, 0, 0), V(u, top, 0), V(u, top, -1.5)); else k.Face(wall, V(u, 0, 0), V(u, 0, -1.5), V(u, top, -1.5), V(u, top, 0));
        }
        if (dispatch)
        {
            // stepped gable with the hall's clock
            k.Box(CityKit.Stone, 7.2, top, -1.2, 18.8, top + 0.6, 0.35, "d"); k.Box(wall, 7.6, top + 0.6, -1.2, 18.4, top + 5.4, 0, "d"); k.Box(CityKit.Stone, 7.3, top + 5.4, -1.3, 18.7, top + 5.9, 0.35);
            k.Box(wall, 9.6, top + 5.9, -1.2, 16.4, top + 7.6, 0, "d"); k.Box(CityKit.Stone, 9.3, top + 7.6, -1.3, 16.7, top + 8.1, 0.35);
            k.Ball(CityKit.Copper, 13, top + 8.9, -0.5, 0.7, 0.9, 0.7, 10, 6); k.Tube(CityKit.Brass, V(13, top + 9.6, -0.5), V(13, top + 12, -0.5), 0.12, 0.03, 6, false);
            k.Clock(13, top + 3.4, 0, 2.3, 10.15, 0.4);
            k.Mansard(0, 7.2, top, 0.35, 4, 1.4, 9, 1); k.Mansard(18.8, wide, top, 0.35, 4, 1.4, 9, 1);
        }
        else
        {
            k.Mansard(0, wide, top, 0.35, 5, 1.6, 9.5, 5);
            k.Awning("CanvasStripeTeal", 18, 24.6, 9.0, 0.45, 2.3, 1.2); // not over the passage
        }
        foreach (double u in new double[] { 8.85, 17.15 }) { k.Bar(CityKit.Iron, V(u, 10.4, 0.4), V(u, 10.4, 1.5), 0.14); k.Lantern(u, 10.4, 1.4, 0.5, 1.0); }
        k.Chimney(3, top + 3.0, -6, 3.4); k.Chimney(23, top + 3.0, -6, 3.4);
    }

    // A vault through the whole hall, ribs and lanterns on the way.
    static void Passage(CityKit k, Opening o, double deep)
    {
        double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2;
        k.Reveal("BrickCream", o, 0, deep, false); k.Face("StonePaving", V(o.U0, 0.06, 0.6), V(o.U1, 0.06, 0.6), V(o.U1, 0.06, -deep - 0.4), V(o.U0, 0.06, -deep - 0.4));
        k.Ring(CityKit.Stone, c, o.Spring, r, r + 0.6, -0.02, 0.24, 0, 180, 14, 1); k.Box(CityKit.Stone, c - 0.4, o.V1 - 0.1, 0, c + 0.4, o.V1 + 1.0, 0.42, "b");
        for (int i = 0; i < 4; i++)
        {
            double w = -0.5 - i * (deep - 1) / 3;
            k.Ring(CityKit.Petrol, c, o.Spring, r - 0.3, r - 0.02, w - 0.2, w + 0.2, 0, 180, 14, 1);
            foreach (int s in new int[] { -1, 1 }) k.Box(CityKit.Petrol, s < 0 ? o.U0 : o.U1 - 0.28, 0, w - 0.2, s < 0 ? o.U0 + 0.28 : o.U1, o.Spring, w + 0.2, "dt");
            if (i > 0) k.Lantern(c, o.V1 - 0.1, w + (deep - 1) / 6, 1.6, 0.9);
        }
        foreach (int s in new int[] { -1, 1 }) k.Box(CityKit.Wood, s < 0 ? o.U0 : o.U1 - 0.12, 0.06, -deep, s < 0 ? o.U0 + 0.12 : o.U1, 3.2, 0, s < 0 ? "ldb" : "rdb");
    }

    // An arch one can look into: a lit room two studs deep, with a fan of iron over it.
    static void GreatArch(CityKit k, Opening o, bool dispatch)
    {
        double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2, back = -2.2;
        k.Reveal(CityKit.Stone, o, 0, 2.2, false);
        k.Picture("WindowLit_C", V(o.U0, 0, back), V(o.U1, 0, back), V(o.U1, o.V1, back), V(o.U0, o.V1, back));
        k.Face(CityKit.Wood, V(o.U0, 0.05, 0), V(o.U1, 0.05, 0), V(o.U1, 0.05, back), V(o.U0, 0.05, back));
        // iron: posts, transom and the fan
        k.Box(CityKit.Petrol, o.U0, 0, -0.5, o.U0 + 0.25, o.Spring, -0.2, "bdl"); k.Box(CityKit.Petrol, o.U1 - 0.25, 0, -0.5, o.U1, o.Spring, -0.2, "bdr");
        k.Box(CityKit.Petrol, o.U0, o.Spring - 0.25, -0.55, o.U1, o.Spring + 0.15, -0.15, "blr");
        k.Ring(CityKit.Petrol, c, o.Spring, r - 0.25, r, -0.5, -0.2, 0, 180, 14, 1); k.Ring(CityKit.Petrol, c, o.Spring, r * 0.4, r * 0.4 + 0.16, -0.45, -0.25, 0, 180, 10, 1);
        for (int i = 1; i < 6; i++) { double g = i * Math.PI / 6, x = Math.Cos(g), y = Math.Sin(g); k.Bar(CityKit.Petrol, V(c + x * r * 0.42, o.Spring + y * r * 0.42, -0.35), V(c + x * (r - 0.1), o.Spring + y * (r - 0.1), -0.35), 0.12); }
        k.Ring(CityKit.Stone, c, o.Spring, r, r + 0.6, -0.02, 0.24, 0, 180, 14, 1); k.Box(CityKit.Stone, c - 0.4, o.V1 - 0.1, 0, c + 0.4, o.V1 + 1.0, 0.42, "b");
        k.Lantern(c, o.Spring - 0.25, -1.1, 0.6, 0.8);
        if (dispatch)
        {
            // the wall of pigeonholes
            for (double v = 3.1; v < o.Spring - 0.4; v += 0.85) k.Box("WoodLight", o.U0, v - 0.05, back, o.U1, v + 0.05, back + 0.7, "blr");
            for (double u = o.U0 + 0.7; u < o.U1 - 0.2; u += 0.95) k.Box("WoodLight", u - 0.05, 3.1, back, u + 0.05, o.Spring - 0.6, back + 0.66, "bdt");
            for (double v = 3.2; v < o.Spring - 1.2; v += 0.85)
                for (double u = o.U0 + 0.78; u < o.U1 - 0.9; u += 0.95)
                {
                    double pick = k.Next(); if (pick < 0.35) continue;
                    k.Colour(pick < 0.6 ? "#e9d9b6" : pick < 0.8 ? "#b98a55" : "#1f5f63");
                    double h = k.Between(0.25, 0.62), s = k.Between(0.4, 0.72); k.Box(CityKit.Paint, u, v, back + 0.05, u + s, v + h, back + 0.6, "bd");
                }
            k.Box(CityKit.Wood, o.U0 + 0.3, 0.05, back, o.U1 - 0.3, 2.7, back + 1.1, "bd"); k.Box(CityKit.Copper, o.U0 + 0.2, 2.7, back, o.U1 - 0.2, 2.85, back + 1.2, "b");
        }
        else
        {
            k.Box(CityKit.Petrol, o.U0 + 0.3, 0.05, back + 0.4, o.U1 - 0.3, 2.9, back + 1.5, "bd"); k.Box(CityKit.Copper, o.U0 + 0.2, 2.9, back + 0.3, o.U1 - 0.2, 3.08, back + 1.62, "b");
            for (int row = 0; row < 3; row++)
            {
                double v = 4.2 + row * 1.35; k.Box("WoodLight", o.U0 + 0.2, v - 0.1, back, o.U1 - 0.2, v, back + 0.6, "blr");
                for (double u = o.U0 + 0.5; u < o.U1 - 0.4; u += k.Between(0.4, 0.7)) { k.Colour(k.Next() < 0.5 ? "#e9d9b6" : k.Next() < 0.5 ? "#1f5f63" : "#b5673a"); k.Tube(CityKit.Paint, V(u, v, back + 0.3), V(u, v + k.Between(0.35, 0.8), back + 0.3), 0.17, 0.14, 7, true); }
            }
            k.Tube(CityKit.Copper, V(c - 0.9, 3.08, back + 0.95), V(c - 0.9, 4.5, back + 0.95), 0.42, 0.36, 10, true); k.Ball(CityKit.Copper, c - 0.9, 4.55, back + 0.95, 0.36, 0.3, 0.36, 8, 5); // the coffee machine
        }
    }

    // --- ground -----------------------------------------------------------------------------------------------------

    static void Flat(CityKit k, string m, double x0, double z0, double x1, double z1, double y) { k.Face(m, V(x0, y, z1), V(x1, y, z1), V(x1, y, z0), V(x0, y, z0)); }

    static void Floor(CityKit k)
    {
        const string pave = "StonePaving", walk = "BrickCream";
        Flat(k, pave, -50, -10.2, 24, 10.2, 0.05);
        for (int s = -1; s <= 1; s += 2)
        {
            double a = s * 10.7, b = s * 14.4;
            Flat(k, walk, -50, Math.Min(a, b), 14, Math.Max(a, b), 0.07);
            k.Box(CityKit.Stone, -50, 0, Math.Min(s * 10.2, a), 24, 0.13, Math.Max(s * 10.2, a), "dlr");
            Flat(k, CityKit.Iron, -50, Math.Min(s * 9.75, s * 10.0), 24, Math.Max(s * 9.75, s * 10.0), 0.065);
            Flat(k, pave, 14, s < 0 ? -43 : 10.7, 54, s < 0 ? -10.7 : 43, 0.05);
        }
        Flat(k, pave, 44, -10.7, 54, 10.7, 0.05);
        Flat(k, pave, -50, -43, 14, -26, 0.05); Flat(k, pave, -50, 28, 14, 43, 0.05);
        // brass guide lines from the shelter to Launch, and the way on to the gate
        foreach (double z in new double[] { -1.55, 1.55 })
        {
            Flat(k, CityKit.Iron, -25, z - 0.3, 24, z + 0.3, 0.075); Flat(k, CityKit.Brass, -25, z - 0.13, 24, z + 0.13, 0.095);
        }
        for (double x = -23.4; x < -12.5; x += 2.6) { k.Face(CityKit.Brass, V(x + 0.55, 0.09, 0.9), V(x - 0.35, 0.09, 0), V(x + 0.55, 0.09, -0.9), V(x + 0.95, 0.09, -0.9), V(x + 0.05, 0.09, 0)); k.Face(CityKit.Brass, V(x + 0.55, 0.09, 0.9), V(x + 0.95, 0.09, 0.9), V(x + 0.05, 0.09, 0)); }
        // drains
        foreach (double x in new double[] { -46, -20, 18 })
            for (int s = -1; s <= 1; s += 2) { Flat(k, CityKit.Copper, x - 1.5, s * 8.6 - 0.8, x + 1.5, s * 8.6 + 0.8, 0.075); for (int i = 0; i < 8; i++) Flat(k, CityKit.Iron, x - 1.3 + i * 0.34, s * 8.6 - 0.62, x - 1.12 + i * 0.34, s * 8.6 + 0.62, 0.085); }
        Medallion(k, -34, 0.2, 0, 8.7); // on the Launch pad: its top is at 0.2
    }

    // The couriers' star in the floor: where one waits, launches or lands.
    static void Medallion(CityKit k, double cx, double cy, double cz, double r)
    {
        KitFrame before = k.F; double q = r / 8.7;
        k.F = new KitFrame(cx, cy, cz, V(-1, 0, 0), V(0, 1, 0));
        k.Disc(CityKit.Petrol, 0, 0, 0.03, r, 40);
        k.Ring(CityKit.Brass, 0, 0, 8.2 * q, r, 0, 0.07, 0, 360, 40, 1); k.Ring(CityKit.Brass, 0, 0, 4.4 * q, 4.65 * q, 0, 0.07, 0, 360, 32, 1); k.Ring(CityKit.Copper, 0, 0, 6.3 * q, 6.9 * q, 0, 0.06, 0, 360, 40, 1);
        for (int i = 0; i < 8; i++)
        {
            double g = i * Math.PI / 4, l = (i % 2 == 0 ? 4.2 : 2.9) * q, x = Math.Cos(g), y = Math.Sin(g), t = 0.75 * q, a = 1.1 * q;
            k.Face(CityKit.Brass, V(0, 0, 0.07), V(x * a + y * t, y * a - x * t, 0.07), V(x * l, y * l, 0.07)); k.Face(CityKit.Copper, V(0, 0, 0.07), V(x * l, y * l, 0.07), V(x * a - y * t, y * a + x * t, 0.07));
        }
        k.Disc(CityKit.Brass, 0, 0, 0.09, 0.8 * q, 16);
        k.F = before;
    }

    // --- iron: the canopy over the counters and the ribs that carry the upper street --------------------------------

    static void Iron(CityKit k)
    {
        // Canopy on the four lab posts (x, z = 11). The lab's roof slab becomes its glass.
        const double e = 12.1;
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        for (int s = -1; s <= 1; s += 2)
        {
            k.Box(CityKit.Petrol, -e, 15.6, s * e - 0.3, e, 17.2, s * e + 0.3); k.Box(CityKit.Petrol, s * e - 0.3, 15.6, -e, s * e + 0.3, 17.2, e, "fb");
            k.Tube(CityKit.Copper, V(-e - 0.4, 17.2, s * (e + 0.3)), V(e + 0.4, 17.2, s * (e + 0.3)), 0.28, 0.28, 8, true); k.Tube(CityKit.Copper, V(s * (e + 0.3), 17.2, -e), V(s * (e + 0.3), 17.2, e), 0.28, 0.28, 8, false);
        }
        for (double a = -9; a <= 9.1; a += 3) { k.Box(CityKit.Petrol, a - 0.12, 17.0, -e, a + 0.12, 17.3, e, "fbd"); k.Box(CityKit.Petrol, -e, 17.0, a - 0.12, e, 17.3, a + 0.12, "lrd"); k.Box(CityKit.Petrol, a - 0.1, 15.75, -e, a + 0.1, 16.0, e, "fbt"); }
        // glazed ridge
        for (double x = -9; x <= 9.1; x += 3) { k.Bar(CityKit.Petrol, V(x, 17.2, -5), V(x, 20.4, 0), 0.2); k.Bar(CityKit.Petrol, V(x, 17.2, 5), V(x, 20.4, 0), 0.2); }
        k.Bar(CityKit.Copper, V(-9.4, 20.5, 0), V(9.4, 20.5, 0), 0.35);
        k.Face("Glass", V(-9, 17.25, 5), V(9, 17.25, 5), V(9, 20.4, 0), V(-9, 20.4, 0)); k.Face("Glass", V(9, 17.25, -5), V(-9, 17.25, -5), V(-9, 20.4, 0), V(9, 20.4, 0));
        for (int sx = -1; sx <= 1; sx += 2)
            for (int sz = -1; sz <= 1; sz += 2)
            {
                double x = sx * 11, z = sz * 11;
                k.Box(CityKit.Stone, x - 1.15, 0, z - 1.15, x + 1.15, 1.7, z + 1.15, "d"); k.Box(CityKit.Stone, x - 1.0, 1.7, z - 1.0, x + 1.0, 2.0, z + 1.0, "d");
                foreach (double y in new double[] { 4.0, 11.5 }) k.Box(CityKit.Brass, x - 0.85, y, z - 0.85, x + 0.85, y + 0.25, z + 0.85);
                // brackets
                k.F = KitFrame.Facing(x, 0, z, 0, false); Bracket(k, -sx, 12.0, 15.6, 3.4);
                k.F = KitFrame.Facing(x, 0, z, 90, false); Bracket(k, sz, 12.0, 15.6, 3.4);
                k.F = KitFrame.Facing(0, 0, 0, 0, false);
                k.Lantern(sx * 6.5, 15.8, sz * 6.5, 1.6, 1.15);
            }
        // Full ribs across the street, clear of the opening over Launch (x -44..-24).
        foreach (double x in new double[] { -49.2, -13, 9 }) Rib(k, x, x == 9 ? 0 : 3);
        // Slim columns on the joints of the houses, up to the upper street.
        foreach (double x in new double[] { -49.2, -38, -26, -13, 9 })
            for (int s = -1; s <= 1; s += 2)
            {
                double z = s * (x == 9 ? 12.2 : 13.45), y0 = x == 9 ? 25 : 0;
                k.F = KitFrame.Facing(x, 0, z, s < 0 ? 0 : 180, false);
                k.Box(CityKit.Petrol, -0.42, y0, -0.3, 0.42, Deck, 0.3, "dt");
                if (y0 == 0) { k.Box(CityKit.Stone, -0.75, 0, -0.6, 0.75, 2.2, 0.65, "d"); }
                for (double y = 9; y < Deck; y += 12) if (y > y0) k.Box(CityKit.Brass, -0.55, y, -0.4, 0.55, y + 0.3, 0.42);
                if (x == -38 || x == -26) { Bracket(k, 1, 50, Deck, 5); Bracket(k, -1, 50, Deck, 5); }
            }
        // girders under the upper street, along it
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        for (int s = -1; s <= 1; s += 2) { k.Box(CityKit.Petrol, -50, 56.2, s * 11.6 - 0.35, 10, Deck, s * 11.6 + 0.35, "t"); k.Box(CityKit.Copper, -50, 56.0, s * 11.6 - 0.5, 10, 56.25, s * 11.6 + 0.5); }
        for (double x = -20; x <= 8; x += 5.6) k.Box(CityKit.Petrol, x - 0.3, 56.6, -11.6, x + 0.3, Deck, 11.6, "tfb");
        // the edge of the upper street, west and around the opening
        foreach (double[] z in new double[][] { V(-30, -19.4, 0), V(-12.6, 30, 0) }) { k.Box(CityKit.Petrol, -50.5, 57.4, z[0], -50, 60.2, z[1], "r"); k.Box(CityKit.Copper, -50.8, 60.2, z[0], -49.9, 60.5, z[1]); } // open where the bridge lands
        foreach (string m in new string[] { CityKit.Petrol, CityKit.Brass })
        {
            double y0 = m == CityKit.Petrol ? 57.9 : 59.85, y1 = m == CityKit.Petrol ? 59.85 : 60.15;
            k.Box(m, -44.2, y0, -10.2, -44, y1, 10.2); k.Box(m, -24, y0, -10.2, -23.8, y1, 10.2); k.Box(m, -44, y0, -10.2, -24, y1, -10); k.Box(m, -44, y0, 10, -24, y1, 10.2);
        }
        Net(k);
        // the gate: its clock towards the street, lamps towards the shaft
        k.F = KitFrame.Facing(14.55, 0, 0, -90, false); k.Clock(1.0, 13.9, 0, 2.1, 10.15, 0.4);
        k.F = KitFrame.Facing(21.5, 0, 0, 90, false);
        foreach (double u in new double[] { -7.2, 7.2 }) { k.Bar(CityKit.Iron, V(u, 9.6, 0), V(u, 9.6, 1.3), 0.14); k.Lantern(u, 9.6, 1.2, 0.4, 1.1); }
        k.Clock(-1.0, 13.4, 0, 1.7, 10.15, 0.35);
        // the shaft's own sign stands on two posts
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        for (int s = -1; s <= 1; s += 2) { k.Box(CityKit.Petrol, 50.3, 0, s * 7.5 - 0.3, 50.9, 13, s * 7.5 + 0.3, "d"); k.Box(CityKit.Stone, 49.9, 0, s * 7.5 - 0.7, 51.3, 1.4, s * 7.5 + 0.7, "d"); k.Ball(CityKit.Brass, 50.6, 13.2, s * 7.5, 0.4, 0.4, 0.4, 8, 5); }
        k.Box(CityKit.Copper, 49.7, 12.5, -9.2, 50.45, 12.75, 9.2);
        // railing around the shaft; the way in from the street stays open
        k.F = KitFrame.Facing(24, 0, -10.6, 0, false); k.Railing(0, 20.5, 0, 0, 3.1, 2.05);
        k.F = KitFrame.Facing(44.6, 0, 10.6, 180, false); k.Railing(0, 20.6, 0, 0, 3.1, 2.05);
        k.F = KitFrame.Facing(44.6, 0, -10.6, -90, false); k.Railing(0, 21.2, 0, 0, 3.1, 2.12);
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
    }

    // The golden safety net of REF-U01 over the lab's own barrier (y 92.5).
    static void Net(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        for (double x = -50; x <= 54.1; x += 5.2) k.Bar(CityKit.Brass, V(x, 91.9, -44), V(x, 91.9, 44), x == -50 || x > 53 ? 0.5 : 0.14);
        for (double z = -44; z <= 44.1; z += 5.5) k.Bar(CityKit.Brass, V(-50, 91.9, z), V(54, 91.9, z), Math.Abs(z) > 43 ? 0.5 : 0.14);
    }

    // Quarter arch between a post and the beam over it, to the right (side 1) or the left.
    static void Bracket(CityKit k, int side, double low, double high, double reach)
    {
        double tall = high - low;
        for (int i = 0; i < 6; i++)
        {
            double a = i * Math.PI / 12, b = (i + 1) * Math.PI / 12;
            k.Bar(CityKit.Petrol, V(side * reach * (1 - Math.Cos(a)), low + tall * Math.Sin(a), 0), V(side * reach * (1 - Math.Cos(b)), low + tall * Math.Sin(b), 0), 0.26);
        }
        k.Ring(CityKit.Brass, side * reach * 0.28, high - tall * 0.3, 0.32, 0.5, -0.1, 0.1, 0, 360, 10, 1);
    }

    static void Rib(CityKit k, double x, int lanterns)
    {
        k.F = KitFrame.Facing(x, 0, 0, 90, false); // u runs along -z
        double r = x == 9 ? 12.0 : 13.2, spring = 41, rise = 15.6;
        k.Ring(CityKit.Petrol, 0, spring, r - 0.5, r, -0.3, 0.3, 0, 180, 24, rise / r); k.Ring(CityKit.Petrol, 0, spring, r - 2.4, r - 2.0, -0.2, 0.2, 0, 180, 24, (rise - 2.2) / (r - 2.0));
        for (int i = 0; i <= 24; i++)
        {
            double a = Math.PI * i / 24, b = Math.PI * Math.Min(24, i + 1) / 24;
            double[] o = V(Math.Cos(a) * (r - 0.4), spring + Math.Sin(a) * (rise - 0.4), 0), n = V(Math.Cos(b) * (r - 2.2), spring + Math.Sin(b) * (rise - 2.4), 0);
            k.Bar(CityKit.Petrol, o, n, 0.14);
        }
        for (int s = -1; s <= 1; s += 2) { k.Bar(CityKit.Petrol, V(s * r * 0.97, spring, 0), V(s * r * 0.97, spring + 16, 0), 0.5); k.Bar(CityKit.Petrol, V(s * r * 0.62, spring + rise * 0.77, 0), V(s * r * 0.62, spring + 16.6, 0), 0.25); }
        if (lanterns == 0) return;
        k.Lantern(0, spring + rise - 2.4, 0, 20, 2.0); k.Lantern(-6.5, spring + rise * 0.84 - 2.4, 0, 21, 1.6); k.Lantern(6.5, spring + rise * 0.84 - 2.4, 0, 21, 1.6);
    }

    // --- the houses under the upper street: their floor is its underside ---------------------------------------------

    static void Hanging(CityKit k)
    {
        At(k, -38, Deck, -Front, 0, true); Draw(k, new House { Wide = 12, Wall = "PlasterOchre", Floors = 2, Seed = 51, Arched = true, Flower = "#f3ead6", Balcony = 1, FloorHeight = 5.4 });
        At(k, -26, Deck, -Front, 0, true); Draw(k, new House { Wide = 12, Wall = "BrickCream", Floors = 1, Seed = 53, Arched = false, Shutters = true, FloorHeight = 5.6 });
        At(k, -13, Deck, -Front, 0, true); Draw(k, new House { Wide = 13, Wall = "PlasterCream", Floors = 2, Seed = 55, Arched = true, Balcony = 2, Flower = "#d9567a", FloorHeight = 5.4 });
        At(k, -50, Deck, Front, 180, true); Draw(k, new House { Wide = 12, Wall = "BrickRed", Floors = 1, Seed = 57, Arched = true, FloorHeight = 5.6 });
        At(k, -38, Deck, Front, 180, true); Draw(k, new House { Wide = 12, Wall = "PlasterCream", Floors = 2, Seed = 59, Arched = false, Shutters = true, Balcony = 1, Flower = "#e58a5a", FloorHeight = 5.4 });
        At(k, -26, Deck, Front, 180, true); Draw(k, new House { Wide = 13, Wall = "PlasterTeal", Floors = 1, Seed = 61, Arched = true, FloorHeight = 5.6 });
    }

    // --- the backs: what one sees from the alleys, the shaft and the flight. Flat windows on the wall, no holes. -------

    static void Rear(CityKit k, double wide, double top, string wall, int columns, double first, int seed, bool door) { Rear(k, wide, top, wall, columns, first, seed, door, null, null); }

    // way: a loading porch three studs deep, with the mouth of a passage in its back wall; or null. The porch gives room
    // around the post of the upper street, which stands right before the passage.
    static void Rear(CityKit k, double wide, double top, string wall, int columns, double first, int seed, bool door, Opening way, Opening mouth)
    {
        k.Seed(seed);
        List<Opening> hole = new List<Opening>(); if (way != null) hole.Add(way);
        k.Wall(wall, 0, 0, wide, top, 0.04, hole);
        k.Box(CityKit.Stone, 0, top - 0.5, 0, wide, top + 0.1, 0.35, "b"); k.Box(CityKit.Stone, 0, 0, 0, way == null ? wide : way.U0 - 0.6, 0.9, 0.25, "bd");
        if (way != null)
        {
            double c = (mouth.U0 + mouth.U1) / 2, r = (mouth.U1 - mouth.U0) / 2; const double deep = 3.0;
            k.Box(CityKit.Stone, way.U1 + 0.6, 0, 0, wide, 0.9, 0.25, "bd"); k.Reveal("BrickCream", way, 0.04, deep, false); k.Face("StonePaving", V(way.U0, 0.065, 0), V(way.U1, 0.065, 0), V(way.U1, 0.065, -deep), V(way.U0, 0.065, -deep));
            List<Opening> inner = new List<Opening>(); inner.Add(mouth); k.Wall("BrickCream", way.U0, 0, way.U1, way.V1, 0.04 - deep, inner);
            k.Ring(CityKit.Stone, c, mouth.Spring, r, r + 0.55, 0.04 - deep, 0.3 - deep, 0, 180, 14, 1); foreach (int s in new int[] { -1, 1 }) k.Box(CityKit.Stone, c + s * (r + 0.28) - 0.28, 0, 0.04 - deep, c + s * (r + 0.28) + 0.28, mouth.Spring, 0.3 - deep, "b");
            // stone jambs, an iron beam on corbels, a lantern on each side of the mouth
            foreach (double u in new double[] { way.U0 - 0.6, way.U1 }) { k.Box(CityKit.Stone, u, 0, 0, u + 0.6, way.V1 - 0.6, 0.3, "bd"); }
            k.Box(CityKit.Petrol, way.U0 - 0.7, way.V1 - 0.6, -0.3, way.U1 + 0.7, way.V1 + 0.8, 0.45); for (double u = way.U0 + 0.4; u < way.U1; u += 1.35) k.Ball(CityKit.Brass, u, way.V1 + 0.1, 0.45, 0.14, 0.14, 0.1, 6, 4);
            foreach (int s in new int[] { -1, 1 }) { double u = c + s * (r + 1.1); if (u < way.U0 + 0.3 || u > way.U1 - 0.3) continue; k.Bar(CityKit.Iron, V(u, 9.4, -deep), V(u, 9.4, 1.0 - deep), 0.12); k.Lantern(u, 9.4, 0.9 - deep, 0.3, 0.8); }
        }
        string[] lit = { "WindowLit_A", "WindowLit_B", "WindowLit_C", "GlassDark", "GlassDark" };
        double bay = wide / columns;
        for (double v = first; v + 4.4 < top; v += 6.0)
            for (int i = 0; i < columns; i++)
            {
                if (k.Next() < 0.12) continue;
                double c = bay * (i + 0.5), h = 1.05;
                if (way != null && v < way.V1 + 1.4 && c + h > way.U0 - 1.6 && c - h < way.U1 + 1.6) continue;
                k.Picture(lit[k.Pick(5)], V(c - h, v, 0.09), V(c + h, v, 0.09), V(c + h, v + 3.3, 0.09), V(c - h, v + 3.3, 0.09));
                k.Box(CityKit.Petrol, c - h - 0.12, v, 0, c - h, v + 3.3, 0.2, "bdt"); k.Box(CityKit.Petrol, c + h, v, 0, c + h + 0.12, v + 3.3, 0.2, "bdt"); k.Box(CityKit.Petrol, c - 0.06, v, 0, c + 0.06, v + 3.3, 0.17, "bdt"); k.Box(CityKit.Petrol, c - h, v + 1.9, 0, c + h, v + 2.02, 0.17, "blr");
                k.Box(CityKit.Stone, c - h - 0.3, v - 0.3, 0, c + h + 0.3, v, 0.35, "b"); k.Box(CityKit.Stone, c - h - 0.3, v + 3.3, 0, c + h + 0.3, v + 3.75, 0.22, "b");
                if (k.Next() < 0.08) k.FlowerBox(c - h, c + h, v, 0.3, Flowers[k.Pick(4)]);
            }
        double p = wide - 0.7; k.Pipe(p, 0.3, top - 0.6, 0.5, 0.24);
        if (!door) return;
        double d = bay * 0.5;
        k.Box(CityKit.Petrol, d - 1.5, 0, 0, d + 1.5, 6.4, 0.3, "bd"); k.Box(CityKit.Stone, d - 1.9, 6.4, 0, d + 1.9, 6.9, 0.5, "b"); k.Box(CityKit.Petrol, d - 1.1, 0.5, 0.3, d + 1.1, 2.6, 0.4, "b"); k.Picture("WindowLit_A", V(d - 1.1, 3.2, 0.32), V(d + 1.1, 3.2, 0.32), V(d + 1.1, 5.9, 0.32), V(d - 1.1, 5.9, 0.32));
        k.Bar(CityKit.Iron, V(d + 2.3, 6.6, 0), V(d + 2.3, 6.6, 1.0), 0.12); k.Lantern(d + 2.3, 6.6, 0.9, 0.3, 0.8);
        k.Ivy(wide * 0.62, top - 1, 0.2, Math.Min(7, top * 0.3), 2.0);
    }

    static void BackAlleys(CityKit k)
    {
        // north row, from the alley: u runs towards the overlook
        At(k, 14, 0, -24, 180, false); Rear(k, 27, 24.2, "BrickRed", 6, 8.6, 201, false, new Opening(0.8, 12.4, 0, 12.5, 0), new Opening(2.6, 8.8, 0, 12.2, 3.1));
        At(k, -13, 0, -24, 180, false); Rear(k, 13, 22.2, "BrickCream", 3, 8.6, 203, true);
        At(k, -26, 0, -24, 180, false); Rear(k, 12, 32.8, "PlasterCream", 3, 8.6, 205, true);
        At(k, -38, 0, -24, 180, false); Rear(k, 12, 28.4, "BrickRed", 3, 8.6, 207, true);
        // south row, from the yard with the crates
        At(k, -50, 0, 26.5, 0, false); Rear(k, 12, 28.4, "BrickCream", 3, 8.6, 211, true);
        At(k, -38, 0, 26.5, 0, false); Rear(k, 12, 22.2, "PlasterTeal", 3, 8.6, 213, true);
        At(k, -26, 0, 26.5, 0, false); Rear(k, 13, 28.4, "BrickRed", 3, 8.6, 215, true);
        At(k, -13, 0, 26.5, 0, false); Rear(k, 27, 24.2, "PlasterCream", 6, 8.6, 217, true, new Opening(14.6, 26.2, 0, 12.5, 0), new Opening(18.2, 24.4, 0, 12.2, 3.1));
        // the ends of the two halls, beside the gate
        At(k, 14, 0, -14, 90, false); Rear(k, 10, 24.2, "BrickRed", 2, 8.6, 221, false);
        At(k, 14, 0, 26.5, 90, false); Rear(k, 12.4, 24.2, "PlasterCream", 3, 8.6, 223, false);
        // hanging houses
        string[] north = { "PlasterCream", "BrickCream", "PlasterOchre" }, south = { "BrickRed", "PlasterCream", "PlasterTeal" };
        double[] nh = { 12.2, 7, 12.2 }, sh = { 7, 12.2, 7 }, nx = { -26, -38, -50 }, sx = { -38, -26, -13 }, nw = { 13, 12, 12 }, sw = { 12, 12, 13 };
        for (int i = 0; i < 3; i++)
        {
            At(k, nx[i], Deck, -24, 180, true); Rear(k, nw[i], nh[i], north[i], 3, 1.6, 231 + i, false);
            At(k, sx[i], Deck, 26.5, 0, true); Rear(k, sw[i], sh[i], south[i], 3, 1.6, 241 + i, false);
        }
        // the block of Roof 7
        At(k, -12, Upper, 16.3, -90, false); Rear(k, 13, 13.8, "BrickRed", 3, 1.6, 251, false);
        At(k, 10, Upper, 29.3, 90, false); Rear(k, 13, 13.8, "BrickRed", 3, 1.6, 253, false);
        At(k, -12, Upper, 29.3, 0, false); Rear(k, 22, 13.8, "BrickRed", 5, 1.6, 255, false);
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
    }

    // --- the lower dock, under the shaft: paved, lit and marked, no more than that ------------------------------------

    static void LowerDock(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        const double y = -70;
        Flat(k, "StonePaving", -14, -30, 54, 30, y + 0.06);
        foreach (double z in new double[] { -1.55, 1.55 }) { Flat(k, CityKit.Iron, 4, z - 0.3, 25, z + 0.3, y + 0.08); Flat(k, CityKit.Brass, 4, z - 0.13, 25, z + 0.13, y + 0.1); }
        Medallion(k, 34, y + 0.06, 0, 8.7); Medallion(k, -1, y + 1, 0, 4.7);
        for (int sx = -1; sx <= 1; sx += 2) for (int sz = -1; sz <= 1; sz += 2) k.Lantern(-1 + sx * 6.5, -50, sz * 6.5, 3.6, 1.3);
        for (int s = -1; s <= 1; s += 2) { k.Box(CityKit.Petrol, -12.2, -51.2, s * 12.1 - 0.3, 10.2, -50, s * 12.1 + 0.3, "t"); k.Box(CityKit.Copper, -12.3, -51.4, s * 12.1 - 0.4, 10.3, -51.2, s * 12.1 + 0.4); }
        k.F = KitFrame.Facing(-13.6, y, -29.6, 0, false); k.Railing(0, 67.2, 0, 0, 3.2, 2.4);
        k.F = KitFrame.Facing(53.6, y, 29.6, 180, false); k.Railing(0, 67.2, 0, 0, 3.2, 2.4);
        k.F = KitFrame.Facing(-13.6, y, 29.6, 90, false); k.Railing(0, 59.2, 0, 0, 3.2, 2.47);
        k.F = KitFrame.Facing(53.6, y, 29.6, 90, false); k.Railing(0, 59.2, 0, 0, 3.2, 2.47);
        k.F = KitFrame.Facing(0, y, 0, 0, false); k.Seed(301);
        foreach (double[] at in new double[][] { V(14, 0, -12), V(14, 0, 12), V(-10, 0, -20), V(-10, 0, 20), V(48, 0, -20), V(48, 0, 20) }) Planter(k, at[0], at[2]);
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
    }

    // --- the upper street, in front of Roof 7 ------------------------------------------------------------------------

    static void UpperStreet(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        const string pave = "StonePaving"; const double y = Upper + 0.06;
        Flat(k, pave, -23.8, -30, 10, 30, y); Flat(k, pave, -50, -30, -44.2, 30, y); Flat(k, pave, -44.2, -30, -23.8, -10.2, y); Flat(k, pave, -44.2, 10.2, -23.8, 30, y);
        foreach (double z in new double[] { -1.55, 1.55 }) { Flat(k, CityKit.Iron, -23.6, z - 0.3, -6, z + 0.3, y + 0.02); Flat(k, CityKit.Brass, -23.6, z - 0.13, -6, z + 0.13, y + 0.04); }
        Medallion(k, -1, 61, 0, 4.7);
        // rails around the opening, with the side towards Roof 7 open, and along the edges of the deck
        k.F = KitFrame.Facing(-44, Upper, -10.8, 0, false); k.Railing(0, 20, 0, 0, 3.0, 2.0);
        k.F = KitFrame.Facing(-24, Upper, 10.8, 180, false); k.Railing(0, 20, 0, 0, 3.0, 2.0);
        k.F = KitFrame.Facing(-44.8, Upper, 10.8, 90, false); k.Railing(0, 21.6, 0, 0, 3.0, 2.16);
        k.F = KitFrame.Facing(-49.6, Upper, 29.6, 90, false); k.Railing(0, 42.3, 0, 0, 3.2, 2.2); k.Railing(48.9, 59.2, 0, 0, 3.2, 2.2);
        k.F = KitFrame.Facing(-49.6, Upper, -29.6, 0, false); k.Railing(0, 37, 0, 0, 3.2, 2.2);
        k.F = KitFrame.Facing(-13, Upper, 29.6, 180, false); k.Railing(0, 36.6, 0, 0, 3.2, 2.2);
        k.F = KitFrame.Facing(9.6, Upper, -14.6, -90, false); k.Railing(0, 23.4, 0, 0, 3.2, 2.2);
        // the block behind Roof 7
        At(k, 10, Upper, 15.4, 180, false);
        Draw(k, new House { Wide = 22, Wall = "BrickRed", Floors = 2, Bays = 6, Seed = 71, Arched = true, Flower = "#e58a5a", Roof = "garden", FloorHeight = 6.2 });
        // its water tank
        double t = 15.0;
        for (int i = 0; i < 4; i++) k.Bar(CityKit.Iron, V(5 + (i % 2) * 3.4, t - 0.8, -4 - (i / 2) * 3.4), V(5.4 + (i % 2) * 2.6, t + 3.4, -4.4 - (i / 2) * 2.6), 0.28);
        k.Tube(CityKit.Wood, V(6.7, t + 3.4, -5.7), V(6.7, t + 8, -5.7), 2.5, 2.4, 14, true); k.Tube(CityKit.Copper, V(6.7, t + 8, -5.7), V(6.7, t + 10.2, -5.7), 2.75, 0.1, 14, false);
        foreach (double h in new double[] { 4.2, 5.8, 7.4 }) k.Tube(CityKit.Iron, V(6.7, t + h, -5.7), V(6.7, t + h + 0.18, -5.7), 2.56, 2.56, 14, false);
        Greenhouse(k);
        // the terrace over the south row
        k.F = KitFrame.Facing(0, Upper, 0, 0, false);
        k.Seed(77);
        foreach (double[] at in new double[][] { V(-39, 0, 21), V(-30.5, 0, 24), V(-21.5, 0, 20.5) }) CafeTable(k, at[0], at[2]);
        foreach (double[] at in new double[][] { V(-47, 0, 14), V(-47, 0, -23), V(-26, 0, 15), V(-26, 0, -14), V(-14.5, 0, -14), V(-14.5, 0, 14.4), V(-44, 0, 27), V(-35, 0, -26) }) Planter(k, at[0], at[2]);
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
    }

    static void CafeTable(CityKit k, double x, double z)
    {
        k.Tube(CityKit.Petrol, V(x, 0, z), V(x, 8.4, z), 0.11, 0.09, 6, false); k.Tube(CityKit.Wood, V(x, 2.7, z), V(x, 2.9, z), 1.7, 1.7, 14, true); k.Tube(CityKit.Iron, V(x, 0, z), V(x, 0.25, z), 0.9, 0.5, 10, true);
        const int n = 8; double r = 4.0;
        for (int i = 0; i < n; i++)
        {
            double a = i * 2 * Math.PI / n, b = (i + 1) * 2 * Math.PI / n;
            double[] p = V(x + Math.Cos(a) * r, 7.0, z + Math.Sin(a) * r), q = V(x + Math.Cos(b) * r, 7.0, z + Math.Sin(b) * r), c = V(x, 8.6, z);
            k.Colour(i % 2 == 0 ? "#1f6a6e" : "#efe3c4");
            k.Face(CityKit.Paint, q, p, c); k.Face(CityKit.Paint, p, q, V(x, 8.5, z)); k.Face(CityKit.Paint, V(p[0], 6.6, p[2]), p, q, V(q[0], 6.6, q[2])); k.Face(CityKit.Paint, V(q[0], 6.6, q[2]), q, p, V(p[0], 6.6, p[2]));
        }
        k.Ball(CityKit.Brass, x, 8.75, z, 0.16, 0.2, 0.16, 6, 4);
        for (int i = 0; i < 3; i++) { double g = i * 2.1 + 0.5, sx = x + Math.Cos(g) * 2.7, sz = z + Math.Sin(g) * 2.7; k.Tube(CityKit.Wood, V(sx, 1.55, sz), V(sx, 1.8, sz), 0.62, 0.62, 10, true); k.Tube(CityKit.Petrol, V(sx, 0, sz), V(sx, 1.55, sz), 0.4, 0.14, 6, false); }
        k.Colour("#efe3c8"); k.Tube(CityKit.Paint, V(x + 0.6, 2.9, z + 0.3), V(x + 0.6, 3.25, z + 0.3), 0.16, 0.2, 7, true); k.Tube(CityKit.Paint, V(x - 0.5, 2.9, z - 0.4), V(x - 0.5, 3.25, z - 0.4), 0.16, 0.2, 7, true);
    }

    static readonly string[] Flowers = { "#f3ead6", "#e58a5a", "#d9567a", "#f0c35a" };

    static void Planter(CityKit k, double x, double z)
    {
        k.Tube(CityKit.Wood, V(x, 0, z), V(x, 1.1, z), 1.05, 1.3, 12, false); k.Tube(CityKit.Wood, V(x, 1.1, z), V(x, 2.2, z), 1.3, 1.1, 12, true);
        foreach (double y in new double[] { 0.3, 1.7 }) k.Tube(CityKit.Copper, V(x, y, z), V(x, y + 0.2, z), 1.26, 1.28, 12, false);
        k.Bush(x, 1.9, z, 1.5, Flowers[k.Pick(4)]);
    }

    // The glass house of REF-U01, on the north side of the upper street.
    static void Greenhouse(CityKit k)
    {
        k.F = KitFrame.Facing(-12, Upper, -22, 90, false); // u along -z, w along +x
        const double r = 5.6, tall = 4.2, len = 21;
        k.Seed(81);
        for (int i = 0; i <= 7; i++)
        {
            double w = len * i / 7;
            k.Ring(CityKit.Petrol, 0, tall, r - 0.22, r, w - 0.12, w + 0.12, 0, 180, 14, 1);
            for (int s = -1; s <= 1; s += 2) k.Box(CityKit.Petrol, s > 0 ? r - 0.22 : -r, 0, w - 0.12, s > 0 ? r : -r + 0.22, tall, w + 0.12, "dt");
        }
        foreach (double g in new double[] { 0, 30, 60, 90, 120, 150, 180 }) { double a = g * Math.PI / 180, x = Math.Cos(a) * (r - 0.1), y = tall + Math.Sin(a) * (r - 0.1); k.Bar(g == 90 ? CityKit.Copper : CityKit.Petrol, V(x, y, 0), V(x, y, len), g == 90 ? 0.34 : 0.16); }
        for (int s = -1; s <= 1; s += 2) k.Box("BrickCream", s > 0 ? r - 0.35 : -r - 0.1, 0, 0, s > 0 ? r + 0.1 : -r + 0.35, 1.3, len, "d");
        foreach (double w in new double[] { 0, len }) { k.Box("BrickCream", -r, 0, w - 0.2, w == 0 ? r : r, 1.3, w + 0.2, "d"); for (int i = -2; i <= 2; i++) { double u = i * r / 3; k.Box(CityKit.Petrol, u - 0.08, 1.3, w - 0.08, u + 0.08, tall + Math.Sqrt(r * r - u * u) - 0.1, w + 0.08, "dt"); } k.Box(CityKit.Petrol, -r, tall - 0.12, w - 0.1, r, tall + 0.12, w + 0.1, "lr"); }
        for (int i = 0; i < 12; i++) { double a = i * Math.PI / 12, b = (i + 1) * Math.PI / 12; k.Face("Glass", V(Math.Cos(a) * r, tall + Math.Sin(a) * r, len), V(Math.Cos(a) * r, tall + Math.Sin(a) * r, 0), V(Math.Cos(b) * r, tall + Math.Sin(b) * r, 0), V(Math.Cos(b) * r, tall + Math.Sin(b) * r, len)); }
        k.Face("Glass", V(r, 1.3, len), V(r, 1.3, 0), V(r, tall, 0), V(r, tall, len)); k.Face("Glass", V(-r, 1.3, 0), V(-r, 1.3, len), V(-r, tall, len), V(-r, tall, 0));
        for (double w = 1.8; w < len - 1; w += 2.4)
            for (int s = -1; s <= 1; s += 2) { k.Box(CityKit.Wood, s * 3.1 - 1.2, 0, w - 1.0, s * 3.1 + 1.2, 1.5, w + 1.0, "d"); k.Bush(s * 3.1, 1.3, w, k.Between(1.0, 1.7), Flowers[k.Pick(4)]); }
        for (double w = 3; w < len; w += 5) k.Lantern(0, tall + r - 0.4, w, 1.2, 0.9);
        // ivy over the south wall, towards the street
        k.F = KitFrame.Facing(-12, Upper, -16.4, 0, false); k.Ivy(2, 4.4, 0.1, 3.6, 2); k.Ivy(12, 4.4, 0.1, 4.2, 2.4); k.Ivy(18, 4.4, 0.1, 3, 2);
    }

    // --- the metropolis beyond: only a picture, in few triangles. Colours fade into the evening haze with distance. ---

    // Two compositions, so that every mesh stays under the limit of 20,000 triangles.
    static void SkylineTown(CityKit k)
    {
        k.Seed(101); k.Coarse = true;
        // terraces, from the lowest and nearest to the capital's
        Terrace(k, 190, -78, -34, -70, 74, 22, "#8f7f74");
        Terrace(k, 270, -40, 8, -62, 66, 26, "#97867a");
        Terrace(k, 370, -10, 52, -56, 60, 32, "#a08e80");
        foreach (double[] t in new double[][] { V(230, -44, 26), V(255, 30, 74), V(330, -22, 84), V(420, 24, 138), V(410, -38, 120) }) Lift(k, t[0], t[1], t[2]);
        Bridge(k, 300, 34, 66, 30);
    }

    static void SkylineCapital(CityKit k)
    {
        k.Seed(107); k.Coarse = true;
        Terrace(k, 480, 30, 104, -48, 52, 38, "#ab9888");
        Capital(k, 620, 150);
        // quieter ground to the other sides, so that no direction ends in nothing
        Terrace(k, 330, -90, -30, 84, 156, 40, "#93837a"); Terrace(k, 470, -60, 10, 90, 165, 46, "#a08e80");
        Terrace(k, 330, -90, -30, -156, -84, 40, "#93837a"); Terrace(k, 470, -60, 10, -165, -90, 46, "#a08e80");
        Airship(k, 520, 15, 250, 1.3); Airship(k, 340, -50, 150, 0.8);
        // sea of clouds under and between the terraces
        for (int i = 0; i < 40; i++)
        {
            double az = i * 137.5 % 360 - 180, d = k.Between(150, 640), y = k.Between(-112, -58) + (d > 400 ? 34 : 0), s = k.Between(18, 42) * (d > 400 ? 1.5 : 1);
            Cloud(k, d, az, y, s, "#ffe9d2");
        }
        for (int i = 0; i < 12; i++) Cloud(k, k.Between(520, 760), -62 + i * 11.5, k.Between(120, 330), k.Between(26, 60), "#fff0de");
    }

    static void Tint(CityKit k, string hex, double distance) { k.Mix(hex, "#c4b5bb", Math.Min(0.42, distance / 1250)); k.Dim(0.88); }

    // A frame at a distance and a bearing from the street, looking back at it. Bearing 0 is the overlook, positive is north.
    static void Look(CityKit k, double distance, double bearing, double y)
    {
        double a = bearing * Math.PI / 180, x = -Math.Cos(a), z = -Math.Sin(a);
        k.F = KitFrame.Facing(x * distance, y, z * distance, Math.Atan2(-x, -z) * 180 / Math.PI, false);
    }

    static void Terrace(CityKit k, double distance, double low, double high, double from, double to, double wide, string stone)
    {
        double step = wide / distance * 180 / Math.PI;
        for (double b = from; b < to; b += step)
        {
            Look(k, distance, b, 0);
            double h = wide / 2 + 0.3, r = wide * 0.33, top = high - 5;
            Tint(k, stone, distance);
            List<Opening> arch = new List<Opening>(); arch.Add(new Opening(-r, r, low, top - 1, r));
            k.Wall(CityKit.Paint, -h, low, h, high, 0, arch);
            k.Reveal(CityKit.Paint, arch[0], 0, 5, false);
            Tint(k, "#5b5a60", distance); k.Face(CityKit.Paint, V(-h, low, -5), V(h, low, -5), V(h, high, -5), V(-h, high, -5));
            Tint(k, "#cdb595", distance); k.Box(CityKit.Paint, -h, high - 1.2, -0.5, h, high + 0.6, 1.2, "blrd");
            k.Face(CityKit.Paint, V(-h, high + 0.4, 0), V(h, high + 0.4, 0), V(h, high + 0.4, -46), V(-h, high + 0.4, -46));
            int houses = 2 + k.Pick(2);
            for (int i = 0; i < houses; i++) Cottage(k, distance, -h + wide * (i + 0.5) / houses + k.Between(-2, 2), high, -k.Between(7, 13), k.Between(1.0, 1.45) * (distance > 400 ? 1.75 : distance > 300 ? 1.45 : 1.1));
            if (k.Next() < 0.7) Tree(k, distance, k.Between(-h, h), high, -3.5, k.Between(2.6, 4.2));
            if (k.Next() < 0.5) Cottage(k, distance, k.Between(-h, h), high, -k.Between(24, 34), 1.5);
        }
    }

    static readonly string[] Walls = { "#e8d8ba", "#dcc3a0", "#c9886a", "#efe0c4", "#b9785c" };
    static readonly string[] Roofs = { "#a85a3f", "#8f4a38", "#b5673a", "#5f7f7c" };

    static void Cottage(CityKit k, double distance, double u, double v, double w, double s)
    {
        double a = k.Between(3.4, 5) * s, h = k.Between(6, 11) * s, d = 4 * s, roof = k.Between(3, 4.6) * s;
        Tint(k, Walls[k.Pick(5)], distance); k.Box(CityKit.Paint, u - a, v, w - d, u + a, v + h, w + d, "bd");
        Tint(k, Roofs[k.Pick(4)], distance);
        double e = 0.7 * s, t = v + h;
        k.Face(CityKit.Paint, V(u - a - e, t, w + d + e), V(u + a + e, t, w + d + e), V(u + a * 0.5, t + roof, w), V(u - a * 0.5, t + roof, w));
        k.Face(CityKit.Paint, V(u + a + e, t, w + d + e), V(u + a + e, t, w - d - e), V(u + a * 0.5, t + roof, w)); k.Face(CityKit.Paint, V(u - a - e, t, w - d - e), V(u - a - e, t, w + d + e), V(u - a * 0.5, t + roof, w));
        for (int i = 0; i < 3; i++)
            for (double y = v + 1.6 * s; y < t - 2.4 * s; y += 3.4 * s)
                if (k.Next() < 0.72) { double c = u + (i - 1) * a * 0.58; k.Face("SkyGlow", V(c - 0.55 * s, y, w + d + 0.15), V(c + 0.55 * s, y, w + d + 0.15), V(c + 0.55 * s, y + 1.7 * s, w + d + 0.15), V(c - 0.55 * s, y + 1.7 * s, w + d + 0.15)); }
    }

    static void Tree(CityKit k, double distance, double u, double v, double w, double r) { Tint(k, "#5f8146", distance); k.Ball(CityKit.Paint, u, v + r * 1.1, w, r, r * 1.05, r, 7, 5); k.Ball(CityKit.Paint, u + r * 0.7, v + r * 0.8, w + 0.5, r * 0.7, r * 0.7, r * 0.7, 6, 4); }

    static void Lift(CityKit k, double distance, double bearing, double top)
    {
        Look(k, distance, bearing, 0); double r = distance / 70, low = -100;
        Tint(k, "#1f5558", distance);
        for (int i = 0; i < 4; i++) { double a = (i % 2 * 2 - 1) * r, b = (i / 2 * 2 - 1) * r; k.Box(CityKit.Paint, a - r * 0.18, low, b - r * 0.18, a + r * 0.18, top, b + r * 0.18, "db"); }
        for (double y = low; y < top; y += r * 3) { k.Box(CityKit.Paint, -r, y, r - 0.2, r, y + r * 0.22, r + 0.2, "blr"); k.Bar(CityKit.Paint, V(-r, y, r), V(r, y + r * 3, r), r * 0.14); k.Bar(CityKit.Paint, V(r, y, r), V(-r, y + r * 3, r), r * 0.14); }
        k.Box(CityKit.Paint, -r * 1.5, top, -r * 1.5, r * 1.5, top + r * 0.5, r * 1.5); k.Tube(CityKit.Paint, V(0, top + r * 0.5, 0), V(0, top + r * 2.4, 0), r * 1.3, r * 0.1, 8, false);
        foreach (double y in new double[] { top - r * 4, (top + low) / 2 + r * 7 }) { k.Box("SkyGlow", -r * 0.7, y, -r * 0.7, r * 0.7, y + r * 1.6, r * 0.8, "b"); Tint(k, "#1f5558", distance); k.Box(CityKit.Paint, -r * 0.85, y + r * 1.6, -r * 0.85, r * 0.85, y + r * 1.9, r * 0.95); }
    }

    static void Bridge(CityKit k, double distance, double from, double to, double y)
    {
        const int n = 7;
        for (int i = 0; i < n; i++)
        {
            Look(k, distance, from + (to - from) * (i + 0.5) / n, y); double h = distance * (to - from) / n * Math.PI / 360 + 0.4;
            Tint(k, "#24595b", distance); k.Box(CityKit.Paint, -h, 0, -5, h, 3, 5, "lr"); k.Ring(CityKit.Paint, 0, -h * 0.62, h * 0.9, h, -1, 1, 0, 180, 8, 0.62);
            k.Box(CityKit.Paint, -h, -h * 1.1, -1, -h + 1.4, 0, 1, "dt"); for (int s = 0; s < 4; s++) { double u = -h + h * 2 * (s + 0.5) / 4; k.Box(CityKit.Paint, u - 0.25, 3, 4.6, u + 0.25, 6, 5, "db"); } k.Box(CityKit.Paint, -h, 5.6, 4.6, h, 6.2, 5.1, "lrb");
            if (i % 2 == 0) { k.Ball("SkyGlow", 0, 8, 4.8, 0.9, 1.1, 0.9, 6, 4); k.Box(CityKit.Paint, -0.2, 6, 4.6, 0.2, 7.2, 5, "dt"); }
        }
    }

    static void Capital(CityKit k, double d, double ground)
    {
        // the long aqueduct wall under the palace
        Terrace(k, d - 20, ground - 95, ground, -34, 34, 44, "#bba890");
        Look(k, d, 0, ground); k.Seed(131);
        for (int i = -6; i <= 6; i++)
        {
            if (i == 0) continue;
            double u = i * 38, h = 40 - Math.Abs(i) * 2.2 + k.Between(-3, 5);
            Tint(k, "#f1dfbf", d); k.Box(CityKit.Paint, u - 19.5, 0, -24, u + 19.5, h, 0, "bd"); Tint(k, "#d9c09a", d); k.Box(CityKit.Paint, u - 20, h, -24, u + 20, h + 2.4, 1.2, "bd");
            for (int c = -2; c <= 2; c++) for (double y = 7; y < h - 7; y += 11) k.Face("SkyGlow", V(u + c * 7 - 1.5, y, 0.3), V(u + c * 7 + 1.5, y, 0.3), V(u + c * 7 + 1.5, y + 5.5, 0.3), V(u + c * 7 - 1.5, y + 5.5, 0.3));
            if (i % 2 != 0) { Tint(k, "#b5673a", d); k.Ball(CityKit.Paint, u, h + 6, -10, 9, 10, 9, 10, 6); Tint(k, "#c79a4b", d); k.Tube(CityKit.Paint, V(u, h + 15, -10), V(u, h + 25, -10), 0.9, 0.1, 5, false); }
            else { Tint(k, "#ecd7b2", d); k.Box(CityKit.Paint, u - 5, h, -14, u + 5, h + 26, -4, "bd"); Tint(k, "#8f6f55", d); k.Tube(CityKit.Paint, V(u, h + 26, -9), V(u, h + 48, -9), 6.4, 0.2, 6, false); }
        }
        // the clock tower
        double[][] body = { V(24, 62, 0), V(19, 104, 0), V(14.5, 134, 0), V(10, 150, 0) }; double low = 0;
        foreach (double[] s in body)
        {
            Tint(k, "#f6e6c8", d); k.Box(CityKit.Paint, -s[0], low, -s[0] - 12, s[0], s[1], s[0] - 12, "bd"); Tint(k, "#d9c09a", d); k.Box(CityKit.Paint, -s[0] - 1.4, s[1] - 3, -s[0] - 13, s[0] + 1.4, s[1], s[0] - 10.6, "bd");
            for (int i = -1; i <= 1; i += 2) { Tint(k, "#e4cda6", d); k.Box(CityKit.Paint, i * s[0] - 2.2, low, s[0] - 14, i * s[0] + 2.2, s[1] + 7, s[0] - 10, "bd"); k.Tube(CityKit.Paint, V(i * s[0], s[1] + 7, s[0] - 12), V(i * s[0], s[1] + 16, s[0] - 12), 2.4, 0.1, 6, false); }
            for (int c = -1; c <= 1; c++) k.Face("SkyGlow", V(c * s[0] * 0.5 - 1.3, low + 9, s[0] - 11.7), V(c * s[0] * 0.5 + 1.3, low + 9, s[0] - 11.7), V(c * s[0] * 0.5 + 1.3, low + (s[1] - low) * 0.42, s[0] - 11.7), V(c * s[0] * 0.5 - 1.3, low + (s[1] - low) * 0.42, s[0] - 11.7));
            low = s[1];
        }
        Tint(k, "#b5673a", d); k.Ball(CityKit.Paint, 0, 150, -12, 9.5, 14, 9.5, 12, 8); Tint(k, "#c79a4b", d); k.Tube(CityKit.Paint, V(0, 162, -12), V(0, 190, -12), 1.6, 0.1, 6, false);
        double f = 7.6; k.Colour("#fff0cf"); k.Disc(CityKit.Paint, 0, 88, f, 11.5, 24); Tint(k, "#8a5a34", d); k.Ring(CityKit.Paint, 0, 88, 11.5, 13.6, f - 1, f + 0.8, 0, 360, 24, 1);
        k.Colour("#5a4433"); k.Bar(CityKit.Paint, V(0, 88, f + 0.5), V(-4.6, 91.2, f + 0.5), 1.2); k.Bar(CityKit.Paint, V(0, 88, f + 0.5), V(7.0, 92.6, f + 0.5), 0.9);
    }

    static void Airship(CityKit k, double distance, double bearing, double y, double s)
    {
        Look(k, distance, bearing, y); Airship(k, distance, s);
    }
    static void Airship(CityKit k, double distance, double s)
    {
        Tint(k, "#efe0c2", distance); k.Ball(CityKit.Paint, 0, 0, 0, 24 * s, 8 * s, 8 * s, 12, 9);
        Tint(k, "#1f5f63", distance); k.Ball(CityKit.Paint, 0, 0, 0, 24.2 * s, 2 * s, 8.2 * s, 12, 5); k.Box(CityKit.Paint, 17 * s, -1, -0.4, 26 * s, 9 * s, 0.4); k.Box(CityKit.Paint, 17 * s, -0.4, -8 * s, 26 * s, 0.4, 8 * s);
        Tint(k, "#7b5232", distance); k.Box(CityKit.Paint, -7 * s, -11.5 * s, -2 * s, 7 * s, -8.4 * s, 2 * s); for (int i = -2; i <= 2; i++) k.Box("SkyGlow", i * 2.5 * s - 0.7 * s, -10.6 * s, 2 * s, i * 2.5 * s + 0.7 * s, -9.2 * s, 2.1 * s, "b");
    }

    static void Cloud(CityKit k, double distance, double bearing, double y, double s, string hex)
    {
        Look(k, distance, bearing, y);
        int n = 5 + k.Pick(2);
        for (int i = 0; i < n; i++)
        {
            double at = n < 2 ? 0 : 2.0 * i / (n - 1) - 1, r = s * (0.78 - 0.42 * at * at) * k.Between(0.82, 1.12);
            k.Mix(hex, "#eeb091", k.Between(0.1, 0.6));
            k.Ball("Cloud", at * s * 1.35, r * 0.34, k.Between(-0.25, 0.25) * s, r, r * k.Between(0.6, 0.85), r * 0.85, 8, 5);
        }
    }
}

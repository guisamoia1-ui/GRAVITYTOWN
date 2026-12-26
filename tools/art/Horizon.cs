// Horizon: the metropolis around Old UPtown. Only a picture, in few triangles, and nobody can go there.
// Reference: REF-U01 (straight terraces on tall arches at different heights, lifts between them, bridges, white capital,
// everything sinking into a light haze) and VHS-03C (the long city). What only this city has: decks with houses above
// and below, because half of the time the ground is overhead.
//
// The first version was six rings with one arch repeated; from Roof 7 it read as a stadium. Here every shelf is a piece
// of its own: width, height, angle, number of arches and houses differ, there are gaps between them, and light comes
// through the arches. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    const string Haze = "#d3cbd2";

    class Shelf
    {
        public double D, B, Turn, Wide = 100, Top, Low = -130; public int Arches = 4, Rows = 2, Seed = 1; public string Stone = "#a08e80", Until; public double Size = 1.2; public bool Dome, Mill;
    }

    // The wards that are real places by now. A silhouette stands for its ward only until that one is built (Shelf.Until).
    public static readonly HashSet<string> Built = new HashSet<string>();

    static void Tint(CityKit k, string hex, double distance) { k.Mix(hex, "#c6b9c0", Math.Min(0.5, distance / 1150)); k.Dim(0.9); }

    // A frame at a distance and a bearing from the street, looking back at it. Bearing 0 is the overlook, positive is north.
    static void Look(CityKit k, double distance, double bearing, double y) { Look(k, distance, bearing, y, 0, false); }
    static void Look(CityKit k, double distance, double bearing, double y, double turn, bool inverted)
    {
        double a = bearing * Math.PI / 180, x = -Math.Cos(a), z = -Math.Sin(a);
        k.F = KitFrame.Facing(x * distance, y, z * distance, Math.Atan2(-x, -z) * 180 / Math.PI + turn, inverted);
    }

    static void Draw(CityKit k, Shelf s)
    {
        if (s.Until != null && Built.Contains(s.Until)) return;
        k.Seed(s.Seed); Look(k, s.D, s.B, 0, s.Turn, false);
        double h = s.Wide / 2, bay = s.Wide / s.Arches, deep = 30;
        // the wall and its arches; one sees the sky through them
        List<Opening> arches = new List<Opening>();
        for (int i = 0; i < s.Arches; i++)
        {
            double c = -h + bay * (i + 0.5), r = bay * k.Between(0.33, 0.39), drop = k.Between(5, 11);
            if (k.Next() < 0.16) continue; // here and there the wall is closed
            arches.Add(new Opening(c - r, c + r, s.Low, s.Top - drop, r));
        }
        Tint(k, s.Stone, s.D); k.Wall(CityKit.Paint, -h, s.Low, h, s.Top, 0, arches);
        k.Dim(0.8); foreach (Opening o in arches) k.Reveal(CityKit.Paint, o, 0, 9, false);
        Tint(k, s.Stone, s.D); k.Dim(0.86); k.Box(CityKit.Paint, -h, s.Low, -deep, -h + 0.1, s.Top, 0, "bfrd"); k.Box(CityKit.Paint, h - 0.1, s.Low, -deep, h, s.Top, 0, "bfld");
        for (int i = 0; i <= s.Arches; i++) { double u = -h + bay * i, t = bay * 0.07; Tint(k, s.Stone, s.D); k.Box(CityKit.Paint, Math.Max(-h, u - t), s.Low, 0, Math.Min(h, u + t), s.Top - 2, 1.4, "bdt"); }
        Tint(k, "#d8c3a2", s.D); k.Box(CityKit.Paint, -h - 0.6, s.Top - 1.6, -0.5, h + 0.6, s.Top + 0.9, 1.9, "blrd"); k.Face(CityKit.Paint, V(-h, s.Top + 0.5, 0), V(h, s.Top + 0.5, 0), V(h, s.Top + 0.5, -deep), V(-h, s.Top + 0.5, -deep));
        // rows of houses, each on a step of its own
        for (int row = 0; row < s.Rows; row++)
        {
            double v = s.Top + row * 5.5 * s.Size, w = -8 - row * 10.5 * s.Size, at = -h + 3 + k.Between(0, 6);
            if (row > 0) { Tint(k, "#b9a48e", s.D); k.Box(CityKit.Paint, -h + row * 2, s.Top, w - 14, h - row * 2, v, w + 6 * s.Size, "bd"); }
            while (at < h - 4)
            {
                double pick = k.Next(), wide = k.Between(7, 11.5) * s.Size;
                if (pick < 0.16) Tree(k, s.D, at + 2.5, v, w + 3, k.Between(2.8, 4.4) * s.Size);
                else if (pick < 0.62) Cottage(k, s.D, at + wide / 2, v, w, k.Between(0.85, 1.2) * s.Size);
                else if (pick < 0.92) Townhouse(k, s.D, at + wide / 2, v, w, k.Between(0.9, 1.15) * s.Size, 2 + k.Pick(3));
                else { at += 5; continue; }
                at += pick < 0.16 ? 5 : wide + k.Between(-0.5, 2.5);
            }
        }
        if (s.Dome) { double u = k.Between(-h * 0.4, h * 0.4), r = 7 * s.Size, v = s.Top + 4; Tint(k, "#eeddbd", s.D); k.Tube(CityKit.Paint, V(u, v, -26), V(u, v + r * 2.1, -26), r, r, 12, false); Tint(k, "#4f8078", s.D); k.Ball(CityKit.Paint, u, v + r * 2.1, -26, r * 1.05, r * 1.1, r * 1.05, 12, 8); Tint(k, "#c79a4b", s.D); k.Tube(CityKit.Paint, V(u, v + r * 3.1, -26), V(u, v + r * 4.2, -26), 0.8, 0.1, 6, false); }
        if (s.Mill) Wheel(k, s.D, h * 0.55, s.Top - 22 * s.Size, 10 * s.Size);
    }

    static readonly string[] Walls = { "#e8d8ba", "#dcc3a0", "#c9886a", "#efe0c4", "#b9785c", "#d2a878" };
    static readonly string[] Roofs = { "#a85a3f", "#8f4a38", "#b5673a", "#5f7f7c", "#7a5648" };

    static void Panes(CityKit k, double u0, double u1, double v0, double v1, double w, int columns, double size)
    {
        for (int i = 0; i < columns; i++)
            for (double y = v0; y + 1.7 * size < v1; y += 3.3 * size)
            {
                if (k.Next() < 0.34) continue;
                double c = u0 + (u1 - u0) * (i + 0.5) / columns; k.Face("SkyGlow", V(c - 0.5 * size, y, w), V(c + 0.5 * size, y, w), V(c + 0.5 * size, y + 1.6 * size, w), V(c - 0.5 * size, y + 1.6 * size, w));
            }
    }

    // A small house with a hipped roof.
    static void Cottage(CityKit k, double distance, double u, double v, double w, double s)
    {
        double a = k.Between(3.2, 4.8) * s, h = k.Between(5.5, 9) * s, d = 4 * s, roof = k.Between(2.8, 4.4) * s, e = 0.7 * s, t = v + h;
        Tint(k, Walls[k.Pick(6)], distance); k.Box(CityKit.Paint, u - a, v, w - d, u + a, t, w + d, "bdt");
        Tint(k, Roofs[k.Pick(5)], distance);
        k.Face(CityKit.Paint, V(u - a - e, t, w + d + e), V(u + a + e, t, w + d + e), V(u + a * 0.5, t + roof, w), V(u - a * 0.5, t + roof, w));
        k.Face(CityKit.Paint, V(u + a + e, t, w + d + e), V(u + a + e, t, w - d - e), V(u + a * 0.5, t + roof, w)); k.Face(CityKit.Paint, V(u - a - e, t, w - d - e), V(u - a - e, t, w + d + e), V(u - a * 0.5, t + roof, w));
        Panes(k, u - a, u + a, v + 1.4 * s, t, w + d + 0.15, 3, s);
    }

    // A tall narrow house: a gable or a mansard, and a chimney that breaks the line of the roofs.
    static void Townhouse(CityKit k, double distance, double u, double v, double w, double s, int floors)
    {
        double a = k.Between(2.8, 3.8) * s, h = (floors * 3.4 + 1.6) * s, d = 4 * s, t = v + h; bool gable = k.Next() < 0.55;
        Tint(k, Walls[k.Pick(6)], distance); k.Box(CityKit.Paint, u - a, v, w - d, u + a, t, w + d, "bdt");
        string roof = Roofs[k.Pick(5)];
        if (gable) { k.Face(CityKit.Paint, V(u - a, t, w + d), V(u + a, t, w + d), V(u, t + a * 1.15, w + d)); Tint(k, roof, distance); k.Face(CityKit.Paint, V(u + a + 0.4, t - 0.4, w + d + 0.5), V(u + a + 0.4, t - 0.4, w - d), V(u, t + a * 1.2, w - d), V(u, t + a * 1.2, w + d + 0.5)); k.Face(CityKit.Paint, V(u - a - 0.4, t - 0.4, w - d), V(u - a - 0.4, t - 0.4, w + d + 0.5), V(u, t + a * 1.2, w + d + 0.5), V(u, t + a * 1.2, w - d)); }
        else { double r = 3.0 * s; Tint(k, roof, distance); k.Face(CityKit.Paint, V(u - a - 0.3, t, w + d + 0.3), V(u + a + 0.3, t, w + d + 0.3), V(u + a * 0.7, t + r, w + d * 0.5), V(u - a * 0.7, t + r, w + d * 0.5)); k.Face(CityKit.Paint, V(u + a + 0.3, t, w + d + 0.3), V(u + a + 0.3, t, w - d), V(u + a * 0.7, t + r, w - d), V(u + a * 0.7, t + r, w + d * 0.5)); k.Face(CityKit.Paint, V(u - a - 0.3, t, w - d), V(u - a - 0.3, t, w + d + 0.3), V(u - a * 0.7, t + r, w + d * 0.5), V(u - a * 0.7, t + r, w - d)); k.Dim(1.1); k.Face(CityKit.Paint, V(u - a * 0.7, t + r, w + d * 0.5), V(u + a * 0.7, t + r, w + d * 0.5), V(u + a * 0.7, t + r, w - d), V(u - a * 0.7, t + r, w - d)); }
        Tint(k, "#9c6a52", distance); double c = u + a * (k.Next() < 0.5 ? -0.55 : 0.55); k.Box(CityKit.Paint, c - 0.6 * s, t, w - 1, c + 0.6 * s, t + 5.2 * s, w + 0.4, "bd");
        Panes(k, u - a, u + a, v + 1.4 * s, t, w + d + 0.15, 2, s);
    }

    static void Tree(CityKit k, double distance, double u, double v, double w, double r) { Tint(k, "#5f8146", distance); k.Ball(CityKit.Paint, u, v + r * 1.1, w, r, r * 1.05, r, 7, 5); k.Ball(CityKit.Paint, u + r * 0.7, v + r * 0.8, w + 0.5, r * 0.7, r * 0.7, r * 0.7, 6, 4); }

    static void Wheel(CityKit k, double distance, double u, double v, double r)
    {
        Tint(k, "#7b5232", distance); k.Ring(CityKit.Paint, u, v, r * 0.86, r, 1.5, 4, 0, 360, 18, 1); k.Ring(CityKit.Paint, u, v, r * 0.4, r * 0.48, 1.6, 3.8, 0, 360, 12, 1);
        for (int i = 0; i < 4; i++) { double g = i * Math.PI / 4; k.Bar(CityKit.Paint, V(u - Math.Cos(g) * r * 0.9, v - Math.Sin(g) * r * 0.9, 2.8), V(u + Math.Cos(g) * r * 0.9, v + Math.Sin(g) * r * 0.9, 2.8), r * 0.09); }
        for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6; k.Box(CityKit.Paint, u + Math.Cos(g) * r - 0.9, v + Math.Sin(g) * r - 0.5, 1.2, u + Math.Cos(g) * r + 0.9, v + Math.Sin(g) * r + 0.5, 4.4, "b"); }
    }

    // An iron tower with lift cars. low is where its feet are lost in the haze.
    static void Lift(CityKit k, double distance, double bearing, double top)
    {
        Look(k, distance, bearing, 0); double r = distance / 64, low = -120;
        Tint(k, "#24595b", distance);
        for (int i = 0; i < 4; i++) { double a = (i % 2 * 2 - 1) * r, b = (i / 2 * 2 - 1) * r; k.Box(CityKit.Paint, a - r * 0.16, low, b - r * 0.16, a + r * 0.16, top, b + r * 0.16, "db"); }
        for (double y = low; y < top; y += r * 3) { k.Box(CityKit.Paint, -r, y, r - 0.2, r, y + r * 0.2, r + 0.2, "blr"); k.Bar(CityKit.Paint, V(-r, y, r), V(r, Math.Min(top, y + r * 3), r), r * 0.12); k.Bar(CityKit.Paint, V(r, y, r), V(-r, Math.Min(top, y + r * 3), r), r * 0.12); }
        k.Box(CityKit.Paint, -r * 1.5, top, -r * 1.5, r * 1.5, top + r * 0.5, r * 1.5); k.Tube(CityKit.Paint, V(0, top + r * 0.5, 0), V(0, top + r * 2.6, 0), r * 1.3, r * 0.1, 8, false);
        foreach (double y in new double[] { top - r * 5, (top + low) / 2 + r * 9 }) { k.Box("SkyGlow", -r * 0.7, y, -r * 0.7, r * 0.7, y + r * 1.6, r * 0.8, "b"); Tint(k, "#24595b", distance); k.Box(CityKit.Paint, -r * 0.85, y + r * 1.6, -r * 0.85, r * 0.85, y + r * 1.95, r * 0.95); k.Box(CityKit.Paint, -r * 0.85, y - r * 0.2, -r * 0.85, r * 0.85, y, r * 0.95); }
    }

    // A deck between two iron towers with a street on it and another one under it: our own street, seen from far away.
    static void DoubleDeck(CityKit k, double distance, double bearing, double y, double wide, double turn, int seed)
    {
        k.Seed(seed); Look(k, distance, bearing, y, turn, false); double h = wide / 2;
        Tint(k, "#24595b", distance); k.Box(CityKit.Paint, -h, -3, -16, h, 0, 4); Tint(k, "#b5673a", distance); k.Box(CityKit.Paint, -h - 0.5, -0.4, 4, h + 0.5, 0.8, 4.8, "b");
        foreach (double u in new double[] { -h + 5, h - 5 })
        {
            Tint(k, "#1f5558", distance);
            foreach (double w in new double[] { -13, 1 }) foreach (double d in new double[] { -3.4, 3.4 }) k.Box(CityKit.Paint, u + d - 0.7, -y - 120, w - 0.7, u + d + 0.7, 27, w + 0.7, "db");
            for (double v = -y - 110; v < 20; v += 17) { k.Bar(CityKit.Paint, V(u - 3.4, v, 1.7), V(u + 3.4, v + 17, 1.7), 0.6); k.Bar(CityKit.Paint, V(u + 3.4, v, 1.7), V(u - 3.4, v + 17, 1.7), 0.6); }
            k.Tube(CityKit.Paint, V(u, 27, -6), V(u, 39, -6), 8, 0.4, 4, false);
        }
        // the cables carry the deck between the towers
        Tint(k, "#8a7450", distance); double[] last = null;
        for (int i = 0; i <= 12; i++) { double t = i / 12.0, u = -h + 5 + (wide - 10) * t; double[] p = V(u, 26 - 4 * t * (1 - t) * 21, 3.4); if (last != null) { k.Bar(CityKit.Paint, last, p, 0.55); if (i < 12) k.Bar(CityKit.Paint, p, V(u, 0, 3.4), 0.3); } last = p; }
        for (int side = 0; side < 2; side++)
        {
            Look(k, distance, bearing, side == 0 ? y : y - 3, turn, side == 1); double at = -h + 13;
            while (at < h - 14) { double wideHouse = k.Between(7.5, 11); if (k.Next() < 0.5) Cottage(k, distance, at + wideHouse / 2, 0, -7, k.Between(0.95, 1.2)); else Townhouse(k, distance, at + wideHouse / 2, 0, -7, k.Between(0.95, 1.15), 2 + k.Pick(2)); at += wideHouse + k.Between(0, 4); }
        }
    }

    // A long railway bridge that goes away from the town.
    static void Viaduct(CityKit k, double distance, double from, double to, double y, double span)
    {
        int n = Math.Max(3, (int)Math.Round(distance * (to - from) * Math.PI / 180 / span));
        for (int i = 0; i < n; i++)
        {
            Look(k, distance, from + (to - from) * (i + 0.5) / n, y); double h = distance * (to - from) / n * Math.PI / 360 + 0.4;
            Tint(k, "#24595b", distance); k.Box(CityKit.Paint, -h, 0, -5, h, 3, 5, "lr"); k.Ring(CityKit.Paint, 0, -h * 0.62, h * 0.9, h, -1, 1, 0, 180, 8, 0.62);
            for (int s = 1; s < 5; s++) { double u = -h + h * 2 * s / 5; k.Bar(CityKit.Paint, V(u, 0, 0), V(u, -h * 0.62 + h * 0.62 * Math.Sqrt(Math.Max(0, 1 - u * u / (h * h))), 0), 0.8); }
            Tint(k, "#a08e80", distance); k.Box(CityKit.Paint, -h - 2.4, -y - 120, -4, -h + 2.4, 0, 4, "bdt"); Tint(k, "#24595b", distance); k.Box(CityKit.Paint, -h, 5.4, 4.6, h, 6.0, 5.1, "lrb");
        }
    }

    static void SkylineTown(CityKit k)
    {
        k.Coarse = true;
        // west, what one sees from the garden, the lookout and Roof 7: shelves at many heights, with the valley between. The two that stood where the Roofline is now are gone, and others go as their wards are built
        Draw(k, new Shelf { D = 215, B = -34, Turn = 14, Wide = 86, Top = -34, Arches = 3, Seed = 11, Until = "MILLRACE", Stone = "#8f7f74", Size = 1.05, Mill = true });
        Draw(k, new Shelf { D = 300, B = -15, Turn = 5, Wide = 92, Top = -2, Arches = 3, Seed = 13, Until = "KITE_GREEN", Stone = "#97867a", Size = 1.2 });
        Draw(k, new Shelf { D = 330, B = -44, Turn = 22, Wide = 118, Top = 26, Arches = 5, Seed = 14, Until = "LONG_PIER", Stone = "#9b8a7d", Size = 1.25, Rows = 3, Dome = true });
        Draw(k, new Shelf { D = 345, B = 46, Turn = -20, Wide = 124, Top = 38, Arches = 4, Seed = 15, Until = "CHIMNEY_ROW", Stone = "#9b8a7d", Size = 1.3, Rows = 3 });
        Lift(k, 222, -9, 34); if (!Built.Contains("CHIMNEY_ROW")) Lift(k, 262, 41, 58); if (!Built.Contains("LONG_PIER")) Lift(k, 318, -29, 92); if (!Built.Contains("GLASSHOUSE_TERRACES")) Lift(k, 372, 25, 112);
        Viaduct(k, 285, 33, 68, 24, 34);
        DoubleDeck(k, 292, -62, 66, 150, 30, 21);
        // north, south and east: fewer and simpler, so that no direction ends in nothing
        Draw(k, new Shelf { D = 300, B = 84, Turn = 6, Wide = 120, Top = -8, Arches = 4, Seed = 31, Stone = "#93837a", Size = 1.25 });
        Draw(k, new Shelf { D = 320, B = 126, Turn = -14, Wide = 110, Top = -30, Arches = 4, Seed = 32, Stone = "#93837a", Size = 1.25 });
        Draw(k, new Shelf { D = 310, B = -98, Turn = -8, Wide = 116, Top = -14, Arches = 4, Seed = 33, Stone = "#93837a", Size = 1.25 });
        Draw(k, new Shelf { D = 330, B = -140, Turn = 12, Wide = 112, Top = -26, Arches = 3, Seed = 34, Stone = "#93837a", Size = 1.3 });
        MeshPacker.Haze(k.Meshes[CityKit.Paint], Haze, -8, -118, 0.94);
    }

    static void SkylineCapital(CityKit k)
    {
        k.Coarse = true;
        // the last shelves under the capital, already pale
        Draw(k, new Shelf { D = 450, B = -30, Turn = 10, Wide = 150, Top = 62, Arches = 4, Seed = 41, Until = "LONG_PIER", Stone = "#ab9888", Size = 1.6, Dome = true });
        Draw(k, new Shelf { D = 470, B = 34, Turn = -12, Wide = 160, Top = 74, Arches = 4, Seed = 42, Until = "GLASSHOUSE_TERRACES", Stone = "#ab9888", Size = 1.6 });
        Draw(k, new Shelf { D = 500, B = 2, Wide = 150, Top = 70, Arches = 3, Seed = 43, Until = "KITE_GREEN", Stone = "#ae9c8b", Size = 1.7 });
        Draw(k, new Shelf { D = 480, B = 78, Turn = -8, Wide = 170, Top = 52, Arches = 4, Seed = 44, Stone = "#a99788", Size = 1.7, Dome = true });
        Draw(k, new Shelf { D = 490, B = -76, Turn = 8, Wide = 170, Top = 44, Arches = 4, Seed = 45, Stone = "#a99788", Size = 1.7 });
        Draw(k, new Shelf { D = 520, B = 158, Turn = 6, Wide = 190, Top = 14, Arches = 4, Seed = 46, Stone = "#a99788", Size = 1.8, Dome = true });
        Draw(k, new Shelf { D = 510, B = -166, Turn = -6, Wide = 180, Top = 4, Arches = 4, Seed = 47, Stone = "#a99788", Size = 1.8 });
        DoubleDeck(k, 470, 58, 128, 190, -18, 48); DoubleDeck(k, 480, 112, 92, 170, 0, 49);
        if (!Built.Contains("LONG_PIER")) Lift(k, 430, -14, 150); if (!Built.Contains("GLASSHOUSE_TERRACES")) Lift(k, 440, 19, 164);
        if (!Built.Contains("WHITE_STAIRS")) Capital(k, 640, 150);
        Airship(k, 520, 15, 262, 1.3); Airship(k, 340, -50, 165, 0.8);
        MeshPacker.Haze(k.Meshes[CityKit.Paint], Haze, 40, -100, 0.94);
        // banks of mist in the valley, long and flat, between the shelves
        k.Seed(55);
        for (int i = 0; i < 22; i++)
        {
            double az = i * 137.5 % 360 - 180, d = k.Between(150, 420); Look(k, d, az, k.Between(-104, -64) + (d > 300 ? 22 : 0));
            double s = k.Between(0.8, 1.5) * (d > 300 ? 1.5 : 1); k.Colour("#ece2e2"); k.Ball("Mist", 0, 0, 0, 74 * s, 7.5 * s, 34 * s, 14, 6); k.Ball("Mist", 24 * s, 3.4 * s, -6 * s, 46 * s, 5.5 * s, 24 * s, 12, 6);
        }
    }

    // The white towers of the Upper District on their own rock, behind everything. Nothing of it can be reached.
    static void Capital(CityKit k, double d, double ground)
    {
        Look(k, d, 0, 0); double low = -60; List<Opening> arches = new List<Opening>();
        foreach (double[] a in new double[][] { V(-196, 30, 0), V(-128, 27, 0), V(-62, 24, 0), V(62, 24, 0), V(128, 27, 0), V(196, 30, 0) }) arches.Add(new Opening(a[0] - a[1], a[0] + a[1], low, ground - 18, a[1]));
        Tint(k, "#bba890", d); k.Wall(CityKit.Paint, -250, low, 250, ground, 20, arches); k.Dim(0.84); foreach (Opening o in arches) k.Reveal(CityKit.Paint, o, 20, 22, false);
        Tint(k, "#e0ceaf", d); k.Box(CityKit.Paint, -254, ground - 4, 18, 254, ground + 1.5, 24, "bd"); k.Face(CityKit.Paint, V(-250, ground + 0.5, 20), V(250, ground + 0.5, 20), V(250, ground + 0.5, -40), V(-250, ground + 0.5, -40));
        Look(k, d, 0, ground); k.Seed(131);
        for (int i = -28; i <= 28; i++) if (k.Next() < 0.5) Tree(k, d, i * 8.4 + k.Between(-2, 2), 0, 14, k.Between(4.5, 7.5)); // the gardens on the wall
        for (int i = -6; i <= 6; i++)
        {
            if (i == 0) continue;
            double u = i * 38, h = 40 - Math.Abs(i) * 2.8 + k.Between(-6, 8);
            Tint(k, "#f6e6c8", d); k.Box(CityKit.Paint, u - 17.5, 0, -24, u + 17.5, h, 0, "bd"); Tint(k, "#d9c09a", d); k.Box(CityKit.Paint, u - 18.2, h, -24, u + 18.2, h + 2.4, 1.2, "bd");
            for (int c = -2; c <= 2; c++) for (double y = 7; y < h - 7; y += 11) k.Face("SkyGlow", V(u + c * 6.4 - 1.5, y, 0.3), V(u + c * 6.4 + 1.5, y, 0.3), V(u + c * 6.4 + 1.5, y + 5.5, 0.3), V(u + c * 6.4 - 1.5, y + 5.5, 0.3));
            if (i % 2 != 0) { Tint(k, i % 3 == 0 ? "#4f8078" : "#b5673a", d); k.Ball(CityKit.Paint, u, h + 5, -10, 10, 11, 10, 12, 7); Tint(k, "#c79a4b", d); k.Tube(CityKit.Paint, V(u, h + 15, -10), V(u, h + 27, -10), 0.9, 0.1, 5, false); }
            else { double tall = k.Between(24, 46); Tint(k, "#efdcb8", d); k.Box(CityKit.Paint, u - 5, h, -14, u + 5, h + tall, -4, "bd"); Tint(k, "#6f8f88", d); k.Tube(CityKit.Paint, V(u, h + tall, -9), V(u, h + tall + 24, -9), 6.4, 0.2, 8, false); }
        }
        // the clock tower
        double[][] body = { V(24, 62, 0), V(19, 104, 0), V(14.5, 134, 0), V(10, 150, 0) }; low = 0;
        foreach (double[] s in body)
        {
            Tint(k, "#f9ebcf", d); k.Box(CityKit.Paint, -s[0], low, -s[0] - 12, s[0], s[1], s[0] - 12, "bd"); Tint(k, "#d9c09a", d); k.Box(CityKit.Paint, -s[0] - 1.4, s[1] - 3, -s[0] - 13, s[0] + 1.4, s[1], s[0] - 10.6, "bd");
            for (int i = -1; i <= 1; i += 2) { Tint(k, "#e4cda6", d); k.Box(CityKit.Paint, i * s[0] - 2.2, low, s[0] - 14, i * s[0] + 2.2, s[1] + 7, s[0] - 10, "bd"); k.Tube(CityKit.Paint, V(i * s[0], s[1] + 7, s[0] - 12), V(i * s[0], s[1] + 16, s[0] - 12), 2.4, 0.1, 6, false); }
            for (int c = -1; c <= 1; c++) k.Face("SkyGlow", V(c * s[0] * 0.5 - 1.3, low + 9, s[0] - 11.7), V(c * s[0] * 0.5 + 1.3, low + 9, s[0] - 11.7), V(c * s[0] * 0.5 + 1.3, low + (s[1] - low) * 0.42, s[0] - 11.7), V(c * s[0] * 0.5 - 1.3, low + (s[1] - low) * 0.42, s[0] - 11.7));
            low = s[1];
        }
        Tint(k, "#b5673a", d); k.Ball(CityKit.Paint, 0, 150, -12, 9.5, 14, 9.5, 12, 8); Tint(k, "#c79a4b", d); k.Tube(CityKit.Paint, V(0, 162, -12), V(0, 190, -12), 1.6, 0.1, 6, false);
        double f = 7.6; k.Colour("#fff0cf"); k.Disc(CityKit.Paint, 0, 88, f, 11.5, 24); Tint(k, "#8a5a34", d); k.Ring(CityKit.Paint, 0, 88, 11.5, 13.6, f - 1, f + 0.8, 0, 360, 24, 1);
        k.Colour("#5a4433"); k.Bar(CityKit.Paint, V(0, 88, f + 0.5), V(-4.6, 91.2, f + 0.5), 1.2); k.Bar(CityKit.Paint, V(0, 88, f + 0.5), V(7.0, 92.6, f + 0.5), 0.9);
    }

    static void Airship(CityKit k, double distance, double bearing, double y, double s) { Look(k, distance, bearing, y); Airship(k, distance, s); }
    static void Airship(CityKit k, double distance, double s)
    {
        Tint(k, "#efe0c2", distance); k.Ball(CityKit.Paint, 0, 0, 0, 24 * s, 8 * s, 8 * s, 14, 10);
        Tint(k, "#1f5f63", distance); foreach (double u in new double[] { -12, 0, 12 }) { double r = 8.12 * Math.Sqrt(1 - u * u / 576) * s; k.Tube(CityKit.Paint, V((u - 0.7) * s, 0, 0), V((u + 0.7) * s, 0, 0), r, r, 14, false); }
        k.Box(CityKit.Paint, 17 * s, -1, -0.4, 26 * s, 9 * s, 0.4); k.Box(CityKit.Paint, 17 * s, -0.4, -8 * s, 26 * s, 0.4, 8 * s);
        Tint(k, "#7b5232", distance); k.Box(CityKit.Paint, -7 * s, -11.5 * s, -2 * s, 7 * s, -8.4 * s, 2 * s); for (int i = -2; i <= 2; i++) k.Box("SkyGlow", i * 2.5 * s - 0.7 * s, -10.6 * s, 2 * s, i * 2.5 * s + 0.7 * s, -9.2 * s, 2.1 * s, "b");
    }
}

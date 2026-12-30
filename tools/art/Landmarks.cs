// Landmarks: the large things of the open city, drawn once and placed by the plans of the wards. Their solid boxes are in
// ward-kit.json. References opened for them: WORLD-04 A (clock tower, teal station glass, fountain, stabiliser under the
// island, domes, white capital), WORLD-04 C (crane, awnings), WORLD-01 A and B. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    static bool Landmark(CityKit k, string name)
    {
        switch (name)
        {
            case "GreatClock": GreatClock(k); return true;
            case "SortingHall": SortingHall(k); return true;
            case "GrandFountain": GrandFountainOf(k); return true;
            case "MailWagon": MailWagon(k); return true;
            case "AscentGate": AscentGate(k); return true;
        }
        return false;
    }

    // Four walls around the middle, each drawn from its own front: turn, half width, distance from the middle.
    static void Four(CityKit k, double half, double y, Action<int> draw) { KitFrame f = k.F; for (int i = 0; i < 4; i++) { k.F = Side(f, i == 1 ? half : i == 3 ? -half : 0, y, i == 0 ? half : i == 2 ? -half : 0, i == 3 ? -90 : i * 90); draw(i); } k.F = f; }
    static void Pyramid(CityKit k, string m, double y, double r0, double r1, double tall) { Four(k, 0, y, delegate(int i) { k.Face(m, V(-r0, 0, r0), V(r0, 0, r0), V(r1, tall, r1), V(-r1, tall, r1)); }); }
    static void Finial(CityKit k, double x, double y, double z, double s) { k.Tube(CityKit.Brass, V(x, y, z), V(x, y + 3 * s, z), 0.22 * s, 0.08 * s, 7, true); k.Ball(CityKit.Brass, x, y + 0.9 * s, z, 0.62 * s, 0.62 * s, 0.62 * s, 9, 6); }
    static void LancetWindow(CityKit k, double u, double v, double wide, double tall, string light) { Opening o = new Opening(u - wide / 2, u + wide / 2, v, v + tall, wide / 2); double r = wide / 2; k.Picture(light, V(o.U0, v, 0.06), V(o.U1, v, 0.06), V(o.U1, o.Spring, 0.06), V(o.U0, o.Spring, 0.06)); double[][] fan = new double[11][]; for (int i = 0; i < 11; i++) { double a = Math.PI * i / 10; fan[i] = V(u + Math.Cos(a) * r, o.Spring + Math.Sin(a) * r, 0.06); } k.Colour("#ffc777"); k.Face(light == "GlassDark" ? "GlassDark" : "Glow", fan); k.Ring(CityKit.Stone, u, o.Spring, r, r + 0.6, 0, 0.4, 0, 180, 10, 1); k.Box(CityKit.Stone, o.U0 - 0.6, v - 0.5, 0, o.U0, o.Spring, 0.4, "b"); k.Box(CityKit.Stone, o.U1, v - 0.5, 0, o.U1 + 0.6, o.Spring, 0.4, "b"); k.Box(CityKit.Stone, o.U0 - 0.9, v - 1, 0, o.U1 + 0.9, v - 0.4, 0.7, "b"); k.Box(CityKit.Petrol, u - 0.12, v, 0.06, u + 0.12, o.V1, 0.22, "b"); for (double q = v + 2.6; q < o.Spring; q += 2.6) k.Box(CityKit.Petrol, o.U0, q - 0.1, 0.06, o.U1, q + 0.1, 0.2, "b"); }

    // The clock tower of the square, 136 studs to the tip: an arched foot one can walk through, brick with stone corners,
    // four dials, an open belfry and a teal spire.
    static void GreatClock(CityKit k)
    {
        const double h = 9;
        foreach (double x in new double[] { -1, 1 }) foreach (double z in new double[] { -1, 1 }) { k.Box("Ashlar", x * h - (x > 0 ? 5 : 0), 0, z * h - (z > 0 ? 5 : 0), x * h + (x > 0 ? 0 : 5), 16, z * h + (z > 0 ? 0 : 5), "td"); k.Box(CityKit.Stone, x * h - (x > 0 ? 5.5 : 0.8), 0, z * h - (z > 0 ? 5.5 : 0.8), x * h + (x > 0 ? 0.8 : 5.5), 2.4, z * h + (z > 0 ? 0.8 : 5.5), "d"); }
        Four(k, h, 0, delegate(int i)
        {
            List<Opening> door = new List<Opening>(); door.Add(new Opening(-4, 4, 0, 13, 4)); k.Wall("Ashlar", -h, 0, h, 16, 0, door); k.Reveal(CityKit.Stone, door[0], 0, 5, false); k.Ring(CityKit.Stone, 0, 9, 4, 5, 0, 0.5, 0, 180, 14, 1); k.Box(CityKit.Stone, -0.8, 12.4, 0, 0.8, 15, 0.9, "b"); k.Cornice(-h - 0.6, h + 0.6, 16, 0, 1.8, true);
            // the shaft
            const double w = h - 1; k.F = Side(k.F, 0, 0, -1, 0); k.Face("BrickRed", V(-w, 17.8, 0), V(w, 17.8, 0), V(w, 66, 0), V(-w, 66, 0)); k.Quoins(-w, 17.8, 66, 0, 1); k.Quoins(w, 17.8, 66, 0, -1); foreach (double v in new double[] { 24, 40 }) foreach (double u in new double[] { -3.4, 3.4 }) LancetWindow(k, u, v, 2.6, 9, i % 2 == 0 ? "WindowLit_A" : "WindowLit_B"); foreach (double v in new double[] { 36, 53 }) k.Box(CityKit.Stone, -w - 0.3, v, 0, w + 0.3, v + 0.9, 0.55, "b"); k.Banner(0, 34, 0.9, 3, 11);
            // the dial
            k.F = Side(k.F, 0, 0, 1.2, 0); k.Box("Ashlar", -h - 0.4, 62, -2, h + 0.4, 83, 0, "bdt"); k.Cornice(-h - 0.8, h + 0.8, 61, -0.2, 1.4, true); k.Cornice(-h - 1, h + 1, 83, 0, 1.8, true); k.Clock(0, 72.4, 0.1, 7.6, 10.2, 0.9); foreach (double u in new double[] { -8.2, 8.2 }) { k.Box(CityKit.Stone, u - 1, 62.4, 0, u + 1, 83, 0.6, "b"); }
            // the belfry
            foreach (double u in new double[] { -7.2, 0, 7.2 }) k.Box("Ashlar", u - 1.1, 84.8, -2.4, u + 1.1, 97, -0.4, "td"); foreach (double u in new double[] { -3.6, 3.6 }) { k.Ring("Ashlar", u, 94, 2.5, 4.4, -2.2, -0.6, 0, 180, 8, 1); } k.Box("Ashlar", -8.4, 97, -2.4, 8.4, 99.4, -0.3, "d"); k.Cornice(-9, 9, 99, -0.5, 1.4, false); k.Railing(-7, 7, 84.8, -0.5, 2.6, 0.8);
            k.Box("RoofBlue", -2.2, 100, -4, 2.2, 104, -1.6, "db"); k.Face(CityKit.Stone, V(-2.6, 104, -1.4), V(2.6, 104, -1.4), V(0, 107, -1.4)); k.Clock(0, 102.2, -1.55, 1.5, 4.2, 0.2);
        });
        k.Tube(CityKit.Brass, V(0, 87, 0), V(0, 92.4, 0), 2.7, 1.3, 14, true); // the bell
        Pyramid(k, "RoofBlue", 100, 8.8, 5.2, 9); Pyramid(k, "RoofBlue", 109, 5.2, 0.5, 21); Four(k, 0, 0, delegate(int i) { k.Bar(CityKit.Copper, V(8.8, 100, 8.8), V(5.2, 109, 5.2), 0.5); k.Bar(CityKit.Copper, V(5.2, 109, 5.2), V(0.5, 130, 0.5), 0.4); Spire(k, 8, 100, 8, 1.4, 8); }); Finial(k, 0, 129.6, 0, 2.1);
    }

    // The Sorting Hall: three arches to the square, a long glass roof on iron ribs, belts and pigeonholes inside.
    // Front at +z, 56 wide, 40 deep.
    static void SortingHall(CityKit k)
    {
        const double w = 28, f = 17, b = -23, eave = 26; KitFrame home = k.F; List<Opening> doors = new List<Opening>(); foreach (double u in new double[] { -18, 0, 18 }) doors.Add(new Opening(u - 6.5, u + 6.5, 0, 19, 6.5));
        k.F = Side(home, 0, 0, f, 0); k.Wall("BrickRed", -w, 0, w, eave, 0, doors); foreach (Opening o in doors) { k.Reveal(CityKit.Stone, o, 0, 2, false); double c = (o.U0 + o.U1) / 2; k.Ring(CityKit.Stone, c, o.Spring, 6.5, 7.7, 0, 0.5, 0, 180, 16, 1); k.Box(CityKit.Stone, c - 0.8, 18.6, 0, c + 0.8, 21, 0.9, "b"); for (int i = 1; i < 6; i++) { double a = Math.PI * i / 6; k.Bar(CityKit.Petrol, V(c, o.Spring, -0.9), V(c + Math.Cos(a) * 6.5, o.Spring + Math.Sin(a) * 6.5, -0.9), 0.24); } k.Bar(CityKit.Petrol, V(o.U0, o.Spring, -0.9), V(o.U1, o.Spring, -0.9), 0.4); k.Ring(CityKit.Petrol, c, o.Spring, 3, 3.3, -1, -0.8, 0, 180, 10, 1); }
        foreach (double u in new double[] { -w + 1.6, -9, 9, w - 1.6 }) { k.Box("Ashlar", u - 1.6, 0, 0, u + 1.6, eave, 1.1, "bd"); k.Box(CityKit.Stone, u - 2, 0, 0, u + 2, 3, 1.5, "bd"); k.Box(CityKit.Stone, u - 2, eave - 2, 0, u + 2, eave, 1.5, "b"); Finial(k, u, eave + 3.2, 0.2, 1.1); }
        k.Cornice(-w - 0.5, w + 0.5, eave, 0, 1.8, true); k.Box(CityKit.Petrol, -14, 20.9, 0.4, 14, 24.3, 0.9, "b"); k.Box(CityKit.Brass, -14.3, 20.6, 0.3, 14.3, 20.9, 1.1, "b"); k.Box(CityKit.Brass, -14.3, 24.3, 0.3, 14.3, 24.6, 1.1, "b");
        // gable of glass under the round roof
        const int parts = 12; double r = w - 1, rise = 15; double[][] arc = new double[parts + 1][]; for (int i = 0; i <= parts; i++) { double a = Math.PI * i / parts; arc[i] = V(Math.Cos(a) * r, eave + 1.8 + Math.Sin(a) * rise, 0); }
        k.Colour("#ffd9a0"); k.Face("GlassBelow", arc); for (int i = 0; i < parts; i++) k.Bar(CityKit.Petrol, V(arc[i][0], arc[i][1], 0.1), V(arc[i + 1][0], arc[i + 1][1], 0.1), 0.9); for (int i = 1; i < parts; i++) k.Bar(CityKit.Petrol, V(0, eave + 1.8, 0.05), V(arc[i][0], arc[i][1], 0.05), 0.28); k.Bar(CityKit.Petrol, V(-r, eave + 2, 0.05), V(r, eave + 2, 0.05), 0.7); k.Clock(0, eave + 8.4, 0.5, 4.4, 10.2, 0.7);
        k.F = home; for (int n = 0; n < 8; n++) { double z0 = f - n * (f - b) / 8, z1 = f - (n + 1) * (f - b) / 8; for (int i = 0; i < parts; i++) { bool solid = i >= 5 && i <= 6; k.Face(solid ? "RoofBlue" : "Glass", V(arc[i][0], arc[i][1] + 0.2, z0), V(arc[i][0], arc[i][1] + 0.2, z1), V(arc[i + 1][0], arc[i + 1][1] + 0.2, z1), V(arc[i + 1][0], arc[i + 1][1] + 0.2, z0)); k.Bar(CityKit.Petrol, V(arc[i][0], arc[i][1], z1), V(arc[i + 1][0], arc[i + 1][1], z1), 0.4); } }
        for (int i = 1; i < parts; i += 2) k.Bar(CityKit.Petrol, V(arc[i][0], arc[i][1], b), V(arc[i][0], arc[i][1], f), 0.24); k.Box(CityKit.Copper, -3.6, eave + 1.8 + rise, b, 3.6, eave + 2.5 + rise, f + 0.6);
        // side and back walls, seen from both sides
        foreach (double e in new double[] { -1, 1 }) { double a = e * w; k.Box("BrickRed", Math.Min(a, a - e * 1.6), 0, b, Math.Max(a, a - e * 1.6), eave, f, "dtf"); k.F = Side(home, a, 0, (f + b) / 2, e * 90); k.Cornice(-20, 20, eave, 0, 1.4, true); for (int i = 0; i < 4; i++) LancetWindow(k, -15 + i * 10, 7, 4.4, 13, "WindowLit_" + "ABC"[i % 3]); k.F = home; }
        k.Box("BrickRed", -w, 0, b, w, eave + 10, b + 1.6, "dt"); k.Box(CityKit.Stone, -w - 0.4, eave + 10, b - 0.4, w + 0.4, eave + 11, b + 2);
        // inside: pigeonholes along the back, belts to the arches, lamps
        k.F = Side(home, 0, 0, b + 1.6, 0); k.Box(CityKit.Wood, -24, 0, 0, 24, 15, 0.2, "bd"); for (int i = 0; i < 12; i++) for (int j = 0; j < 5; j++) { double u = -24 + i * 4, v = 1.2 + j * 2.7; k.Box("WoodLight", u, v, 0.2, u + 0.25, v + 2.5, 2, "b"); k.Box("WoodLight", u, v, 0.2, u + 4, v + 0.2, 2, "b"); if (k.Next() < 0.75) { k.Colour(new string[] { "#a9824f", "#8c6a43", "#c8a874", "#5b7f7c" }[k.Pick(4)]); double s = k.Between(0.9, 1.9); k.Box(CityKit.Paint, u + 0.7, v + 0.2, 0.4, u + 0.7 + s * 1.4, v + 0.2 + s, 1.8, "bd"); } } k.F = home;
        foreach (double u in new double[] { -9, 9 }) { k.Box("BeltRubber", u - 2, 2.6, b + 6, u + 2, 3, 8); foreach (double e in new double[] { -2.2, 2.0 }) k.Box(CityKit.Petrol, u + e, 2.2, b + 6, u + e + 0.2, 3.4, 8); for (double z = b + 7; z < 8; z += 4.6) { k.Box(CityKit.Petrol, u - 2, 0, z, u - 1.6, 2.6, z + 0.4, "d"); k.Box(CityKit.Petrol, u + 1.6, 0, z, u + 2, 2.6, z + 0.4, "d"); k.Colour(new string[] { "#a9824f", "#8c6a43", "#c8a874" }[k.Pick(3)]); double s = k.Between(1.2, 2); k.Box(CityKit.Paint, u - s * 0.7, 3, z + 0.6, u + s * 0.7, 3 + s, z + 0.6 + s * 1.2, "d"); } }
        foreach (double u in new double[] { -18, 0, 18 }) foreach (double z in new double[] { -12, 4 }) k.Lantern(u, eave - 2, z, 5, 1.6);
        foreach (double u in new double[] { -w + 2, w - 2 }) for (double z = b + 6; z < f - 2; z += 10) { k.Tube(CityKit.Petrol, V(u, 0, z), V(u, eave + 2, z), 0.5, 0.4, 8, false); k.Tube(CityKit.Brass, V(u, 3, z), V(u, 3.4, z), 0.7, 0.7, 8, true); }
    }

    static void GrandFountain(CityKit k)
    {
        Action<double, double, double, double> bowl = delegate(double y0, double y1, double r0, double r1) { k.Tube(CityKit.Stone, V(0, y0, 0), V(0, y1, 0), r0, r1, 32, false); k.Tube(CityKit.Stone, V(0, y1, 0), V(0, y1 + 0.5, 0), r1 + 0.5, r1 + 0.5, 32, true); };
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.8, 0), 15, 15, 36, true); bowl(0.8, 2.4, 12.4, 12.4); k.Colour("#4f9fb4"); k.Tube(CityKit.Paint, V(0, 2.9, 0), V(0, 2.95, 0), 11.8, 11.8, 32, true); k.Tube("Ashlar", V(0, 2.9, 0), V(0, 7.5, 0), 2.6, 1.8, 14, false); bowl(7, 8.4, 3, 6.4); k.Colour("#6fb7c6"); k.Tube(CityKit.Paint, V(0, 8.9, 0), V(0, 8.95, 0), 6, 6, 24, true); k.Tube(CityKit.Copper, V(0, 8.9, 0), V(0, 14, 0), 1.2, 0.8, 12, false); k.Tube(CityKit.Copper, V(0, 13.4, 0), V(0, 14.4, 0), 1, 3, 18, true);
        k.Ring(CityKit.Brass, 0, 18, 2.2, 2.7, -0.3, 0.3, 0, 360, 20, 1); k.Ball(CityKit.Brass, 0, 18, 0, 1.3, 1.3, 1.3, 12, 8); k.Bar(CityKit.Brass, V(0, 14.4, 0), V(0, 21.4, 0), 0.36);
        k.Colour("#d9f1f4"); for (int i = 0; i < 16; i++) { double a = i * Math.PI / 8, c = Math.Cos(a), s = Math.Sin(a); double[] last = V(c * 6.6, 8.6, s * 6.6); for (int j = 1; j <= 4; j++) { double t = j / 4.0; double[] now = V(c * (6.6 + t * 2.4), 8.6 - 5.6 * t * t, s * (6.6 + t * 2.4)); k.Bar(CityKit.Paint, last, now, 0.26); last = now; } }
        for (int i = 0; i < 8; i++) { double a = (i + 0.5) * Math.PI / 4, x = Math.Cos(a) * 13.8, z = Math.Sin(a) * 13.8; k.Box(CityKit.Stone, x - 1.1, 0.8, z - 1.1, x + 1.1, 2.6, z + 1.1, "d"); k.Bush(x, 2.5, z, 1.5, i % 2 == 0 ? "#7f8fd8" : "#c98fd0"); }
    }

    // A mail wagon on rails let into the paving; its length runs along x.
    static void MailWagon(CityKit k)
    {
        foreach (double e in new double[] { -5.2, 5.2 }) { k.Box(CityKit.Iron, e - 2.6, 1, -1.9, e + 2.6, 1.9, 1.9); foreach (double u in new double[] { -1.5, 1.5 }) foreach (double w in new double[] { -2.4, 2.4 }) { k.Tube(CityKit.Iron, V(e + u, 1.25, w - 0.16), V(e + u, 1.25, w + 0.16), 1.2, 1.2, 14, true); k.Tube(CityKit.Brass, V(e + u, 1.25, w - 0.24), V(e + u, 1.25, w + 0.24), 0.36, 0.36, 8, true); } }
        k.Box(CityKit.Iron, -8.4, 1.9, -2.7, 8.4, 2.7, 2.7); k.Box(CityKit.Petrol, -8, 2.7, -2.6, 8, 9.2, 2.6, "td"); k.Box(CityKit.Brass, -8.1, 5.4, -2.7, 8.1, 5.6, 2.7, "td"); k.Box(CityKit.Brass, -8.1, 9, -2.7, 8.1, 9.3, 2.7, "td");
        for (int i = 0; i < 6; i++) { double a = -1 + i / 3.0, b = -1 + (i + 1) / 3.0; k.Face("RoofMetal", V(-8.6, 10.9 - 1.6 * b * b, b * 3), V(-8.6, 10.9 - 1.6 * a * a, a * 3), V(8.6, 10.9 - 1.6 * a * a, a * 3), V(8.6, 10.9 - 1.6 * b * b, b * 3)); } foreach (double e in new double[] { -8, 8 }) { double[][] g = new double[7][]; for (int i = 0; i < 7; i++) { double t = -1 + i / 3.0; g[i] = V(e, 10.8 - 1.6 * t * t, t * 2.6); } if (e > 0) Array.Reverse(g); k.Face(CityKit.Petrol, g); }
        KitFrame f = k.F; foreach (double turn in new double[] { 0, 180 }) { k.F = Side(f, 0, 0, turn == 0 ? 2.62 : -2.62, turn); k.Box(CityKit.Wood, -2.4, 2.8, 0, 2.4, 8.8, 0.16, "b"); k.Box(CityKit.Brass, -2.6, 8.8, 0, 2.6, 9, 0.3, "b"); foreach (double u in new double[] { -6.2, -4, 4, 6.2 }) { k.Picture("WindowLit_A", V(u - 0.8, 6, 0.06), V(u + 0.8, 6, 0.06), V(u + 0.8, 8.5, 0.06), V(u - 0.8, 8.5, 0.06)); k.Box(CityKit.Brass, u - 0.95, 5.8, 0, u + 0.95, 6, 0.16, "b"); } } k.F = f;
        foreach (double e in new double[] { -8.5, 8.5 }) foreach (double w in new double[] { -1.6, 1.6 }) k.Tube(CityKit.Iron, V(e, 2.3, w), V(e + Math.Sign(e) * 0.9, 2.3, w), 0.5, 0.5, 9, true);
    }

    // Two pylons with lamps and banners, and an iron arch between them: the foot of a great ramp, 30 studs wide.
    static void AscentGate(CityKit k)
    {
        foreach (double e in new double[] { -1, 1 })
        {
            double x = e * 16.6; k.Box("Ashlar", x - 2.4, 0, -2.4, x + 2.4, 18, 2.4, "dt"); k.Box(CityKit.Stone, x - 3, 0, -3, x + 3, 2.6, 3, "d"); k.Box(CityKit.Stone, x - 2.9, 17, -2.9, x + 2.9, 18.6, 2.9); k.Tube(CityKit.Copper, V(x, 18.6, 0), V(x, 20.4, 0), 1.6, 1.2, 10, false); k.Ball("LampLit", x, 22, 0, 1.7, 1.7, 1.7, 12, 8); k.Ring(CityKit.Brass, x, 22, 1.9, 2.2, -0.15, 0.15, 0, 360, 18, 1); Finial(k, x, 23.4, 0, 0.8);
            foreach (double s in new double[] { -1, 1 }) { KitFrame f = k.F; k.F = Side(f, x, 0, s * 2.45, s > 0 ? 0 : 180); k.Banner(0, 15.6, 0.2, 2.8, 9); k.F = f; }
        }
        double[] last = V(-14.6, 15, 0); for (int i = 1; i <= 16; i++) { double a = Math.PI * i / 16; double[] now = V(-Math.Cos(a) * 14.6, 15 + Math.Sin(a) * 7, 0); k.Bar(CityKit.Petrol, last, now, 0.7); k.Bar(CityKit.Petrol, V(last[0] * 1.0, last[1] + 1.8, 0), V(now[0], now[1] + 1.8, 0), 0.4); k.Bar(CityKit.Petrol, V(now[0], now[1], 0), V(now[0], now[1] + 1.8, 0), 0.24); last = now; } foreach (double s in new double[] { 0, 180 }) { KitFrame f = k.F; k.F = Side(f, 0, 0, 0, s); k.Clock(0, 24.4, 0.4, 2.8, 10.2, 0.5); k.F = f; }
    }
}

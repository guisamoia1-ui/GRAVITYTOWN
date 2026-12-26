// ArrivalWard: where a courier comes in, and the clock that the whole street can read (GT-004-U).
// Reference: REF-U01 (green and cream tram on curved brass rails, iron and glass platform, copper clock on a bracket),
// VHS-01B (welcome board and clock over the arch) and REF-005 (strapped crates with brass corners).
// World coordinates; the solid boxes are in districts/clockgate-square.json. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    // The tram that brought the new couriers stands on the south side of the shaft walk, x 27..42, behind a clear way.
    const double TramX = 34.5, TramZ = 19.2;

    static void Arrival(CityKit k)
    {
        World(k); k.Seed(701);
        // rails in the paving, out over the edge and away on an iron viaduct
        foreach (double z in new double[] { TramZ - 1.35, TramZ + 1.35 })
        {
            k.Box(CityKit.Iron, 24.5, 0.02, z - 0.28, 53.2, 0.07, z + 0.28, "d"); k.Box(CityKit.Brass, 24.5, 0.07, z - 0.1, 53.2, 0.16, z + 0.1, "d");
        }
        for (double x = 25.2; x < 53; x += 1.9) k.Box(CityKit.Wood, x - 0.32, 0.01, TramZ - 2.1, x + 0.32, 0.055, TramZ + 2.1, "d");
        // the buffer at the end of the line
        k.Box(CityKit.Petrol, 24.6, 0, TramZ - 1.7, 25.1, 2.0, TramZ + 1.7, "d"); k.Box(CityKit.Copper, 24.5, 2.0, TramZ - 1.9, 25.2, 2.25, TramZ + 1.9); foreach (double z in new double[] { -1.1, 1.1 }) k.Tube(CityKit.Brass, V(25.1, 1.4, TramZ + z), V(25.6, 1.4, TramZ + z), 0.36, 0.42, 10, true);
        // the way it came: a curve of girders on slim trestles that goes down into the haze. Nobody can walk there.
        double[] last = null, lastSide = null;
        for (int i = 0; i <= 16; i++)
        {
            double t = i / 16.0, a = t * 1.15, r = 150, x = 53.9 + r * Math.Sin(a) * 0.62, z = TramZ + r * (1 - Math.Cos(a)) * 0.95; double[] side = V(-Math.Sin(a), 0, Math.Cos(a)), p = V(x, 0, z);
            if (last != null)
            {
                foreach (double s in new double[] { -1.35, 1.35 }) { k.Bar(CityKit.Petrol, V(last[0] + lastSide[0] * s, -0.75, last[2] + lastSide[2] * s), V(p[0] + side[0] * s, -0.75, p[2] + side[2] * s), 0.75); k.Bar(CityKit.Brass, V(last[0] + lastSide[0] * s, -0.25, last[2] + lastSide[2] * s), V(p[0] + side[0] * s, -0.25, p[2] + side[2] * s), 0.22); }
                k.Bar(CityKit.Petrol, V(last[0] + lastSide[0] * -1.35, -0.8, last[2] + lastSide[2] * -1.35), V(p[0] + side[0] * 1.35, -0.8, p[2] + side[2] * 1.35), 0.2);
            }
            if (i % 2 == 1) foreach (double s in new double[] { -1.5, 1.5 }) { k.Bar(CityKit.Petrol, V(p[0] + side[0] * s, -1, p[2] + side[2] * s), V(p[0] + side[0] * s * 2.6, -64, p[2] + side[2] * s * 2.6), 0.5); for (int c = 0; c < 4; c++) k.Bar(CityKit.Petrol, V(p[0] + side[0] * s * (1 + c * 0.25), -2 - c * 15, p[2] + side[2] * s * (1 + c * 0.25)), V(p[0] - side[0] * s * (1.25 + c * 0.25), -17 - c * 15, p[2] - side[2] * s * (1.25 + c * 0.25)), 0.22); }
            last = p; lastSide = side;
        }
        Tram(k, TramX, TramZ);
        // luggage and the first post of the day, by the door of the tram
        Crate(k, 45.6, 0, 16.4, 1.0, 14); Crate(k, 45.4, 1.8, 16.5, 0.72, -20); Crate(k, 47.6, 0, 17.0, 0.8, 32);
        LampPost(k, 24.9, 0, 15.9);
    }

    // A single tram car, 15 studs long, that looks north to the platform. Cream above, enamel below, copper lines.
    static void Tram(CityKit k, double x, double z)
    {
        KitFrame before = k.F; const double half = 7.5, deep = 1.95, floor = 1.25, belt = 3.5, sill = 3.75, head = 6.3, eaves = 6.95;
        for (int side = 0; side < 2; side++)
        {
            At(k, x, 0, z, side == 0 ? 180 : 0, false);
            k.Box(CityKit.Petrol, -half, floor, 0, half, belt, deep, "bdlrt"); k.Box(CityKit.Copper, -half, belt, deep - 0.1, half, belt + 0.22, deep + 0.08, "b"); k.Box(CityKit.Copper, -half, floor - 0.1, deep - 0.1, half, floor + 0.12, deep + 0.08, "b");
            k.Colour("#ecdfc2"); k.Box(CityKit.Paint, -half, head, 0, half, eaves, deep, "bdlrt");
            for (double u = -half + 0.5; u + 1.9 < half; u += 2.36) { k.Box(CityKit.Petrol, u, floor + 0.35, deep, u + 2.0, belt - 0.3, deep + 0.06, "b"); }
            // windows, with a door on the platform side in the middle
            for (int i = 0; i < 6; i++)
            {
                double u0 = -half + 0.35 + i * 2.39, u1 = u0 + 2.02;
                k.Colour("#ecdfc2"); k.Box(CityKit.Paint, u1, sill - 0.05, deep - 0.25, u1 + 0.37, head, deep, "bdt"); if (i == 0) k.Box(CityKit.Paint, -half, sill - 0.05, deep - 0.25, u0, head, deep, "bdt");
                k.Picture(i % 2 == 0 ? "WindowLit_C" : "WindowLit_A", V(u0, sill, deep - 0.2), V(u1, sill, deep - 0.2), V(u1, head, deep - 0.2), V(u0, head, deep - 0.2));
                k.Box(CityKit.Brass, u0, head - 0.75, deep - 0.18, u1, head - 0.67, deep - 0.1, "blr");
            }
            if (side == 0)
            {
                k.Box(CityKit.Wood, -1.35, floor, deep - 0.05, 1.35, head + 0.1, deep + 0.1, "bd"); foreach (double u in new double[] { -1.15, 0.12 }) { k.Picture("WindowLit_B", V(u, 3.4, deep + 0.12), V(u + 1.03, 3.4, deep + 0.12), V(u + 1.03, 6.0, deep + 0.12), V(u, 6.0, deep + 0.12)); k.Box("WoodLight", u, floor + 0.3, deep + 0.1, u + 1.03, 3.1, deep + 0.16, "b"); }
                foreach (double u in new double[] { -1.6, 1.6 }) k.Tube(CityKit.Brass, V(u, 1.9, deep + 0.22), V(u, 5.4, deep + 0.22), 0.07, 0.07, 6, true);
                k.Box(CityKit.Wood, -1.6, 0.55, deep, 1.6, 0.72, deep + 0.75);
            }
        }
        // ends: a round-cornered cab with one big window, a lamp and a bumper
        foreach (double yaw in new double[] { 90, -90 })
        {
            At(k, x + (yaw > 0 ? half : -half), 0, z, yaw, false);
            k.Box(CityKit.Petrol, -deep, floor, -0.3, deep, belt, 0.55, "bdt"); k.Box(CityKit.Copper, -deep - 0.05, belt, -0.3, deep + 0.05, belt + 0.22, 0.65, "b"); k.Colour("#ecdfc2"); k.Box(CityKit.Paint, -deep, belt + 0.2, -0.3, -1.45, eaves, 0.5, "bd"); k.Box(CityKit.Paint, 1.45, belt + 0.2, -0.3, deep, eaves, 0.5, "bd"); k.Box(CityKit.Paint, -1.45, head, -0.3, 1.45, eaves, 0.5, "bdlr");
            k.Picture("WindowLit_A", V(-1.45, sill, 0.35), V(1.45, sill, 0.35), V(1.45, head, 0.35), V(-1.45, head, 0.35)); k.Box(CityKit.Brass, -0.05, sill, 0.36, 0.05, head, 0.46, "bdt");
            k.Tube(CityKit.Brass, V(0, 2.55, 0.5), V(0, 2.55, 0.85), 0.52, 0.62, 12, false); k.Disc(CityKit.Glow, 0, 2.55, 0.82, 0.5, 12); k.Box(CityKit.Iron, -1.7, 0.7, 0.2, 1.7, 1.15, 0.95); k.Bar(CityKit.Copper, V(-1.6, 1.7, 0.6), V(1.6, 1.7, 0.6), 0.12);
        }
        At(k, x, 0, z, 0, false);
        // roof: a low vault with a lantern of small windows, and the arm to the wire
        double[][] vault = { V(-deep - 0.25, eaves, 0), V(-1.45, eaves + 0.55, 0), V(-0.95, eaves + 0.68, 0), V(0.95, eaves + 0.68, 0), V(1.45, eaves + 0.55, 0), V(deep + 0.25, eaves, 0) };
        for (int i = 0; i + 1 < vault.Length; i++) { double[] a = vault[i], b = vault[i + 1]; k.Colour(i == 2 ? "#8a9a92" : "#d9cbb0"); k.Face(CityKit.Paint, V(half + 0.6, a[1], a[0]), V(-half - 0.6, a[1], a[0]), V(-half - 0.6, b[1], b[0]), V(half + 0.6, b[1], b[0])); }
        foreach (double u in new double[] { -half - 0.6, half + 0.6 }) { k.Colour("#d9cbb0"); double[][] rim = new double[6][]; for (int i = 0; i < 6; i++) rim[i] = V(u, vault[u > 0 ? 5 - i : i][1], vault[u > 0 ? 5 - i : i][0]); k.Face(CityKit.Paint, rim); }
        k.Box(CityKit.Petrol, -5.4, eaves + 0.6, -0.85, 5.4, eaves + 1.25, 0.85, "d"); k.Box(CityKit.Copper, -5.6, eaves + 1.25, -1.0, 5.6, eaves + 1.4, 1.0);
        foreach (double s in new double[] { -1, 1 }) k.Bar(CityKit.Iron, V(s * 1.1, eaves + 1.4, 0), V(0, eaves + 2.6, 0), 0.1); k.Bar(CityKit.Brass, V(0, eaves + 2.6, -1.1), V(0, eaves + 2.6, 1.1), 0.12);
        // below: a dark frame, two bogies
        k.Box(CityKit.Iron, -half + 0.2, 0.75, -1.5, half - 0.2, floor, 1.5, "t");
        foreach (double u in new double[] { -5.2, -3.2, 3.2, 5.2 }) foreach (double w in new double[] { -1.5, 1.22 }) { k.F = KitFrame.Facing(x, 0, z, 0, false); k.Ring(CityKit.Iron, u, 0.72, 0.28, 0.6, w, w + 0.28, 0, 360, 14, 1); k.Tube(CityKit.Copper, V(u, 0.72, w - 0.04), V(u, 0.72, w + 0.32), 0.26, 0.26, 8, true); }
        k.F = before;
    }

    // The clock that the street reads: a copper drum on a trussed arm of the tower, half as high as the tower's own dials,
    // so that it shows under the roof of the Lower Platform from the very first step. Its hand is drawn by the game.
    static void StreetClock(CityKit k)
    {
        const double x = -64, y = 26.2, z = -6.4, r = 3.5;
        World(k);
        foreach (double h in new double[] { 1.15, -1.15 }) { k.Bar(CityKit.Petrol, V(-66.6, y + h * 2.2, -11.2), V(x, y + h * 1.0, z - r - 0.1), 0.42); }
        for (int i = 0; i < 3; i++) { double t = i / 3.0, u = (i + 1) / 3.0; k.Bar(CityKit.Petrol, V(-66.6 + 2.6 * t, y + 2.53 - 1.38 * t, -11.2 + 1.2 * t), V(-66.6 + 2.6 * u, y - 2.53 + 1.38 * u, -11.2 + 1.2 * u), 0.2); }
        k.Bar(CityKit.Iron, V(-66.4, y + 9, -10.8), V(x, y + r + 0.5, z), 0.16); k.Ball(CityKit.Brass, x, y + r + 0.75, z, 0.42, 0.55, 0.42, 9, 6); k.Tube(CityKit.Brass, V(x, y + r + 1.1, z), V(x, y + r + 2.3, z), 0.14, 0.02, 6, false);
        k.Ball(CityKit.Brass, x, y - r - 0.7, z, 0.34, 0.44, 0.34, 9, 6);
        for (int side = 0; side < 2; side++)
        {
            k.F = KitFrame.Facing(x, y, z, side == 0 ? 90 : -90, false);
            k.Tube(CityKit.Copper, V(0, 0, 0), V(0, 0, 0.8), r + 0.42, r + 0.42, 32, false); k.Ring(CityKit.Brass, 0, 0, r - 0.05, r + 0.45, 0.55, 0.98, 0, 360, 32, 1);
            k.Colour("#fff0cf"); k.Disc(CityKit.Paint, 0, 0, 0.7, r, 32);
            // the last ten seconds in amber, the last five in red: the same marks as on the tower
            k.Colour("#d98a3a"); k.Ring(CityKit.Paint, 0, 0, r * 0.72, r * 0.97, 0.7, 0.72, 90, 150, 8, 1); k.Colour("#b83a24"); k.Ring(CityKit.Paint, 0, 0, r * 0.72, r * 0.97, 0.71, 0.73, 90, 120, 5, 1);
            for (int i = 0; i < 12; i++)
            {
                double g = i * Math.PI / 6, sx = Math.Sin(g), cy = Math.Cos(g), t = i % 3 == 0 ? 0.17 : 0.09, from = r * (i % 3 == 0 ? 0.7 : 0.78), to = r * 0.94;
                k.Colour("#2a2723"); k.Face(CityKit.Paint, V(sx * from - cy * t, cy * from + sx * t, 0.75), V(sx * from + cy * t, cy * from - sx * t, 0.75), V(sx * to + cy * t, cy * to - sx * t, 0.75), V(sx * to - cy * t, cy * to + sx * t, 0.75));
            }
        }
        World(k);
    }

    // The three crates of the gravity trial in the yard, 4 studs wide and centred on their part (GT-U01-V4). They fall and
    // rise as before; the client lays this over the plain boxes. 0: loose, 1: tied to the ground, 2: bolted.
    static void TrialCrate(CityKit k, int kind)
    {
        const double h = 2.0, b = 0.42; World(k);
        for (int side = 0; side < 4; side++)
        {
            k.F = KitFrame.Facing(0, 0, 0, side * 90, false);
            CrateFace(k, h, b, kind == 2 ? CityKit.Petrol : "WoodLight", kind == 2 ? CityKit.Iron : CityKit.Wood);
            if (kind == 0) foreach (double u in new double[] { -0.75, 0.75 }) { k.Colour("#7a4526"); k.Box(CityKit.Paint, u - 0.16, -h, h + 0.02, u + 0.16, h, h + 0.07, "bdt"); k.Box(CityKit.Brass, u - 0.22, 0.5, h + 0.06, u + 0.22, 0.95, h + 0.12, "b"); }
            if (kind == 2) foreach (double u in new double[] { -1.75, 1.75 }) { k.Box(CityKit.Iron, u - 0.25, -h, h, u + 0.25, -h + 0.18, h + 0.4, "b"); k.Tube(CityKit.Brass, V(u, -h + 0.18, h + 0.22), V(u, -h + 0.34, h + 0.22), 0.12, 0.12, 6, true); }
        }
        foreach (double up in new double[] { 1, -1 })
        {
            k.F = new KitFrame(0, 0, 0, V(0, 0, -up), V(0, up, 0)); CrateFace(k, h, b, kind == 2 ? CityKit.Petrol : "WoodLight", kind == 2 ? CityKit.Iron : CityKit.Wood);
            if (kind == 0) foreach (double u in new double[] { -0.75, 0.75 }) { k.Colour("#7a4526"); k.Box(CityKit.Paint, u - 0.16, -h, h + 0.02, u + 0.16, h, h + 0.07, "bdt"); }
            if (kind == 1 && up < 0) { k.Ring(CityKit.Brass, 0, 0, 0.3, 0.5, h, h + 0.18, 0, 360, 12, 1); }
        }
        World(k);
    }

    // One side of a crate: boards, a frame, a batten across the corners and brass angles.
    static void CrateFace(CityKit k, double h, double b, string board, string frame)
    {
        k.Face(board, V(-h, -h, h - 0.08), V(h, -h, h - 0.08), V(h, h, h - 0.08), V(-h, h, h - 0.08));
        k.Box(frame, -h, -h, h - 0.1, h, -h + b, h, "bd"); k.Box(frame, -h, h - b, h - 0.1, h, h, h, "bt"); k.Box(frame, -h, -h + b, h - 0.1, -h + b, h - b, h, "bdtl"); k.Box(frame, h - b, -h + b, h - 0.1, h, h - b, h, "bdtr");
        double i = h - b, t = b * 0.55; k.Face(frame, V(-i, -i, h - 0.03), V(-i + t, -i, h - 0.03), V(i, i - t, h - 0.03), V(i, i, h - 0.03), V(i - t, i, h - 0.03), V(-i, -i + t, h - 0.03));
        double c = b * 1.5; foreach (double u in new double[] { -1, 1 }) foreach (double v in new double[] { -1, 1 }) { double[] p = V(u * h, v * h, h + 0.02), q = V(u * (h - c), v * h, h + 0.02), s = V(u * h, v * (h - c), h + 0.02); if (u * v > 0) k.Face(CityKit.Brass, p, q, s); else k.Face(CityKit.Brass, p, s, q); }
    }

    // The nets as machinery (REF-008 A, REF-U01): iron cables over the masts carry them, hangers hold them, and a winch keeps
    // them tight. The gameplay slab over them does not change.
    static void Carrier(CityKit k, double[] a, double[] b, double sag, double net, int hangers)
    {
        double[] last = a;
        for (int i = 1; i <= hangers; i++)
        {
            double t = i / (double)hangers; double[] p = V(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t - 4 * t * (1 - t) * sag, a[2] + (b[2] - a[2]) * t);
            k.Bar(CityKit.Iron, last, p, 0.2); if (i < hangers) { k.Bar(CityKit.Iron, p, V(p[0], net, p[2]), 0.08); k.Ball(CityKit.Copper, p[0], net + 0.1, p[2], 0.2, 0.26, 0.2, 6, 4); }
            last = p;
        }
    }

    // A slim lattice mast.
    static void Mast(CityKit k, double x, double z, double low, double high, double r)
    {
        for (int i = 0; i < 4; i++) { double a = i % 2 * 2 - 1, b = i / 2 * 2 - 1; k.Bar(CityKit.Petrol, V(x + a * r, low, z + b * r), V(x + a * r * 0.45, high, z + b * r * 0.45), 0.3); }
        int n = (int)Math.Max(3, Math.Round((high - low) / 7));
        for (int i = 0; i < n; i++)
        {
            double t = i / (double)n, u = (i + 1) / (double)n, p = r * (1 - 0.55 * t), q = r * (1 - 0.55 * u), y0 = low + (high - low) * t, y1 = low + (high - low) * u;
            for (int s = -1; s <= 1; s += 2) { k.Bar(CityKit.Petrol, V(x - p, y0, z + s * p), V(x + q, y1, z + s * q), 0.14); k.Bar(CityKit.Petrol, V(x + s * p, y0, z + p), V(x + s * q, y1, z - q), 0.14); }
            k.Box(CityKit.Petrol, x - q, y1 - 0.1, z - q, x + q, y1 + 0.1, z + q);
        }
        k.Tube(CityKit.Copper, V(x, high, z), V(x, high + 0.7, z), r * 0.75, r * 0.6, 10, true); k.Ball(CityKit.Brass, x, high + 1.1, z, 0.4, 0.5, 0.4, 8, 5);
    }

    // --- one draw call for what differs only in colour ---------------------------------------------------------------

    // Stalls, shelves and trays: the client shows them from near only.
    static CityKit Finish(CityKit k)
    {
        MeshPacker.Regions(k, "Detail");
        return k;
    }
}

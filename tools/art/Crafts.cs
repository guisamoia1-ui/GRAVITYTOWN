// Crafts: the things that give a square its use (D-ART-05, "dress every quadrant with a purpose"): cafes, workshops,
// lookouts, gardens, stalls, a post corner, quays, reading terraces, and the monuments they stand around. A set is one
// drawing with an inlaid floor of its own, so that a square reads as places with a way between them; OpenTown.Zones()
// finds the room for them and ward-kit.json says what of them is solid. Seen in WORLD-04 C (striped awnings, blackboard,
// pots of hydrangea, borders and drains in the paving), WORLD-04 A (planters, iron lanterns, banners), FLOW-02 (counter
// with stamp, shelves, straps) and REF-U01 (brass weights that hold everything that could fall into the sky).
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    const string Linen = "#efe2c6", TealCloth = "#2f6a68", WineCloth = "#8a3a35", Copperish = "#b5673a", Soil = "#4b3728", Paper = "#efe4cc", Hide = "#7a4a2c";
    static readonly string[] Bluish = { "#8f9ee0", "#c79ad8", "#e2a3bd", "#a9c0ea" };

    // Draws something of its own frame at (x, y, z), turned by `yaw`, in front of the frame that is set now.
    static void Put(CityKit k, double x, double y, double z, double yaw, Action draw) { KitFrame f = k.F; k.F = Side(f, x, y, z, yaw); draw(); k.F = f; }
    static void Little(CityKit k, Action draw) { bool was = k.Small; k.Small = true; draw(); k.Small = was; }

    // --- the parts of a set ------------------------------------------------------------------------------------------------

    // An inlaid floor with a border of stone and a brass line, so that the place is a place.
    static void Inlay(CityKit k, string floor, double x, double z)
    {
        k.Box(floor, -x + 0.6, 0, -z + 0.6, x - 0.6, 0.07, z - 0.6, "dlrfb");
        k.Box(CityKit.Stone, -x, 0, -z, x, 0.13, -z + 0.6, "d"); k.Box(CityKit.Stone, -x, 0, z - 0.6, x, 0.13, z, "d"); k.Box(CityKit.Stone, -x, 0, -z + 0.6, -x + 0.6, 0.13, z - 0.6, "dfb"); k.Box(CityKit.Stone, x - 0.6, 0, -z + 0.6, x, 0.13, z - 0.6, "dfb");
        double b = 0.16; foreach (double s in new double[] { -1, 1 }) { k.Box(CityKit.Brass, -x + 0.75, 0, s * (z - 0.83) - b / 2, x - 0.75, 0.09, s * (z - 0.83) + b / 2, "dlrfb"); k.Box(CityKit.Brass, s * (x - 0.83) - b / 2, 0, -z + 0.91, s * (x - 0.83) + b / 2, 0.09, z - 0.91, "dlrfb"); }
    }

    static void Parasol(CityKit k, double x, double z, double r, double tall, string a, string b)
    {
        k.Tube(CityKit.Wood, V(x, 0, z), V(x, tall + r * 0.36, z), 0.11, 0.08, 7, false); k.Tube(CityKit.Iron, V(x, 0.06, z), V(x, 0.3, z), 0.85, 0.5, 10, true); k.Ball(CityKit.Brass, x, tall + r * 0.42, z, 0.14, 0.2, 0.14, 7, 5);
        const int n = 10; Func<int, double, double, double[]> at = delegate(int i, double q, double h) { double g = i * 2 * Math.PI / n; return V(x + Math.Cos(g) * r * q, tall + h, z + Math.Sin(g) * r * q); };
        double[] top = V(x, tall + r * 0.38, z);
        for (int i = 0; i < n; i++)
        {
            k.Colour(i % 2 == 0 ? a : b); double[] m0 = at(i, 0.55, r * 0.25), m1 = at(i + 1, 0.55, r * 0.25), e0 = at(i, 1, 0), e1 = at(i + 1, 1, 0), d0 = at(i, 1.01, -0.3), d1 = at(i + 1, 1.01, -0.3), dm = V((d0[0] + d1[0]) / 2, tall - 0.52, (d0[2] + d1[2]) / 2);
            k.Face(CityKit.Paint, top, m1, m0); k.Face(CityKit.Paint, m0, m1, e1, e0); k.Face(CityKit.Paint, e0, e1, d1, dm, d0); k.Dim(0.72); k.Face(CityKit.Paint, m0, m1, top); k.Face(CityKit.Paint, e0, e1, m1, m0); k.Face(CityKit.Paint, d0, dm, d1, e1, e0);
            k.Bar(CityKit.Wood, V(x, tall - 0.1, z), at(i, 0.75, r * 0.12), 0.05);
        }
    }

    // A round table of a cafe; a line with a brass weight keeps the cloth on it when the sky turns.
    static void Bistro(CityKit k, double x, double z, double r, string cloth, bool laid)
    {
        k.Tube(CityKit.Iron, V(x, 0.07, z), V(x, 0.25, z), 0.7, 0.45, 10, true); k.Tube(CityKit.Petrol, V(x, 0.25, z), V(x, 2.35, z), 0.13, 0.11, 8, false); k.Tube(CityKit.Brass, V(x, 1.2, z), V(x, 1.34, z), 0.2, 0.2, 8, true);
        k.Tube("WhiteStone", V(x, 2.35, z), V(x, 2.52, z), r, r, 16, true); k.Tube(CityKit.Brass, V(x, 2.38, z), V(x, 2.49, z), r + 0.03, r + 0.03, 16, false);
        if (cloth != null) { k.Colour(cloth); double[][] p = new double[4][]; for (int i = 0; i < 4; i++) { double g = i * Math.PI / 2 + 0.4; p[3 - i] = V(x + Math.Cos(g) * r * 0.94, 2.535, z + Math.Sin(g) * r * 0.94); } k.Face(CityKit.Paint, p); }
        if (!laid) return;
        Little(k, delegate
        {
            foreach (double g in new double[] { 0.5, 3.5 }) { double cx = x + Math.Cos(g) * r * 0.5, cz = z + Math.Sin(g) * r * 0.5; k.Colour(Linen); k.Tube(CityKit.Paint, V(cx, 2.54, cz), V(cx, 2.58, cz), 0.24, 0.27, 10, true); k.Tube(CityKit.Paint, V(cx, 2.58, cz), V(cx, 2.82, cz), 0.09, 0.14, 8, false); k.Colour("#5a3520"); k.Tube(CityKit.Paint, V(cx, 2.76, cz), V(cx, 2.78, cz), 0.12, 0.12, 8, true); }
            k.Tube(CityKit.Brass, V(x, 2.54, z), V(x, 2.74, z), 0.16, 0.12, 8, true); k.Ball(CityKit.Brass, x, 2.84, z, 0.08, 0.1, 0.08, 6, 4);
        });
    }

    static void Chair(CityKit k, double x, double z, double yaw)
    {
        Put(k, x, 0.05, z, yaw, delegate
        {
            k.Tube("WoodLight", V(0, 1.45, 0), V(0, 1.57, 0), 0.62, 0.62, 12, true); k.Tube(CityKit.Petrol, V(0, 1.36, 0), V(0, 1.45, 0), 0.6, 0.62, 12, false);
            foreach (double u in new double[] { -0.42, 0.42 }) { k.Bar(CityKit.Petrol, V(u, 1.4, 0.4), V(u * 1.25, 0, 0.62), 0.08); k.Bar(CityKit.Petrol, V(u, 1.4, -0.4), V(u * 1.25, 0, -0.66), 0.08); k.Bar(CityKit.Petrol, V(u, 1.4, -0.45), V(u, 2.6, -0.62), 0.08); }
            k.Bar(CityKit.Petrol, V(-0.42, 2.6, -0.62), V(-0.2, 2.95, -0.66), 0.08); k.Bar(CityKit.Petrol, V(-0.2, 2.95, -0.66), V(0.2, 2.95, -0.66), 0.08); k.Bar(CityKit.Petrol, V(0.2, 2.95, -0.66), V(0.42, 2.6, -0.62), 0.08); k.Bar(CityKit.Petrol, V(-0.36, 1.7, -0.5), V(0.36, 2.6, -0.62), 0.05); k.Bar(CityKit.Petrol, V(0.36, 1.7, -0.5), V(-0.36, 2.6, -0.62), 0.05);
        });
    }

    // Stone boxes of flowers; what grows in them is mixed: shrubs, hydrangeas, grasses, something that hangs over the edge.
    static void Trough(CityKit k, double x0, double x1, double z0, double z1, double high, int seed)
    {
        k.Box("Ashlar", x0, 0, z0, x1, high - 0.25, z1, "dt"); k.Box(CityKit.Stone, x0 - 0.14, high - 0.25, z0 - 0.14, x1 + 0.14, high, z1 + 0.14, "d"); k.Colour(Soil); k.Box(CityKit.Paint, x0 + 0.2, high, z0 + 0.2, x1 - 0.2, high + 0.05, z1 - 0.2, "d");
        Sow(k, x0 + 0.5, x1 - 0.5, z0 + 0.5, z1 - 0.5, high, seed, 1.0);
        double u = k.Lot(x0 + 0.8, x1 - 0.8); Overhang(k, u, high - 0.15, z1 + 0.14, Math.Min(2, (x1 - x0) * 0.4), Math.Min(1.4, high * 0.8));
    }
    static void Sow(CityKit k, double x0, double x1, double z0, double z1, double y, int seed, double size)
    {
        double wide = Math.Max(x1 - x0, 0.01), deep = Math.Max(z1 - z0, 0.01); int across = Math.Max(1, (int)Math.Round(wide / (1.35 * size))), rows = Math.Max(1, (int)Math.Round(deep / (1.3 * size)));
        for (int j = 0; j < rows; j++) for (int i = 0; i < across; i++)
            {
                double x = x0 + wide * (across == 1 ? 0.5 : i / (across - 1.0)) + k.Lot(-0.2, 0.2), z = z0 + deep * (rows == 1 ? 0.5 : j / (rows - 1.0)) + k.Lot(-0.2, 0.2); int kind = (i * 5 + j * 3 + seed) % 7;
                if (kind == 0 || kind == 3) k.Bush(x, y, z, 0.72 * size, Bluish[(i + j + seed) % 4]); else if (kind == 5) k.Bush(x, y, z, 0.62 * size, Flowers[(i + seed) % Flowers.Length]); else if (kind == 1) k.Bush(x, y, z, 0.8 * size, null); else k.Grass(x, y, z, (kind == 2 ? 1.5 : 1.0) * size, kind == 6 ? CityKit.Olive : CityKit.Fresh);
            }
    }
    static void ClayPot(CityKit k, double x, double z, double r, string flower)
    {
        k.Colour("#b06a45"); k.Lathe(CityKit.Paint, V(x, 0, z), V(0, 1, 0), 12, new double[] { r * 0.62, 0 }, new double[] { r * 0.95, r * 1.35 }, new double[] { r * 1.1, r * 1.35 }, new double[] { r * 1.1, r * 1.65 }, new double[] { r * 0.92, r * 1.65 }, new double[] { r * 0.9, r * 1.4 }); k.Colour(Soil); k.Tube(CityKit.Paint, V(x, r * 1.38, z), V(x, r * 1.42, z), r * 0.9, r * 0.9, 10, true);
        if (flower == "grass") k.Grass(x, r * 1.4, z, r * 2.1, CityKit.Olive); else k.Bush(x, r * 1.35, z, r * 1.15, flower);
    }

    static void Chalkboard(CityKit k, double x, double z, double yaw)
    {
        Put(k, x, 0, z, yaw, delegate
        {
            foreach (double s in new double[] { 1, -1 }) Put(k, 0, 0, 0, s > 0 ? 0 : 180, delegate
            {
                double[] a = V(-0.95, 0.35, 0.62), b = V(0.95, 0.35, 0.62), c = V(0.95, 3.3, 0.05), d = V(-0.95, 3.3, 0.05); k.Colour("#26302e"); k.Face(CityKit.Paint, a, b, c, d); k.Bar(CityKit.Wood, V(-0.98, 0, 0.7), V(-0.98, 3.4, 0.05), 0.13); k.Bar(CityKit.Wood, V(0.98, 0, 0.7), V(0.98, 3.4, 0.05), 0.13); k.Bar(CityKit.Wood, d, c, 0.13); k.Bar(CityKit.Wood, a, b, 0.13);
                Little(k, delegate { k.Colour(Linen); for (int i = 0; i < 5; i++) { double v = 2.75 - i * 0.45, w = 0.05 + (3.3 - v) * 0.193 + 0.02, l = i == 0 ? 0.55 : 0.32 + (i * 37 % 10) * 0.03; k.Face(CityKit.Paint, V(-0.7, v, w + 0.02), V(-0.7 + l * 1.5, v, w + 0.02), V(-0.7 + l * 1.5, v + (i == 0 ? 0.2 : 0.09), w), V(-0.7, v + (i == 0 ? 0.2 : 0.09), w)); if (i > 0) k.Face(CityKit.Paint, V(0.45, v, w + 0.02), V(0.7, v, w + 0.02), V(0.7, v + 0.09, w), V(0.45, v + 0.09, w)); } });
            });
        });
    }

    // A cord with small lamps between two points.
    static void Festoon(CityKit k, double[] a, double[] b, double sag, int lamps)
    {
        double[] last = a; int n = lamps + 1; for (int i = 1; i <= n; i++) { double t = (double)i / n; double[] p = V(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t - sag * 4 * t * (1 - t), a[2] + (b[2] - a[2]) * t); k.Bar(CityKit.Iron, last, p, 0.05); if (i < n) { k.Tube(CityKit.Iron, V(p[0], p[1] - 0.18, p[2]), V(p[0], p[1], p[2]), 0.07, 0.07, 6, false); k.Ball("LampLit", p[0], p[1] - 0.3, p[2], 0.14, 0.17, 0.14, 7, 5); } last = p; }
    }
    static void Pole(CityKit k, double x, double z, double tall) { k.Box(CityKit.Stone, x - 0.35, 0, z - 0.35, x + 0.35, 0.45, z + 0.35, "d"); k.Tube(CityKit.Petrol, V(x, 0.45, z), V(x, tall, z), 0.13, 0.09, 7, false); k.Ball(CityKit.Brass, x, tall + 0.1, z, 0.17, 0.22, 0.17, 7, 5); }

    // A coil of rope that lies on the ground, or hangs when `flat` is false.
    static void RopeCoil(CityKit k, double x, double y, double z, double r, int turns, string hex)
    {
        k.Colour(hex); for (int j = 0; j < turns; j++) { double q = r * (1 - 0.05 * (j % 2)); double[][] p = new double[14][]; for (int i = 0; i < 14; i++) { double g = i * 2 * Math.PI / 14; p[i] = V(x + Math.Cos(g) * q, y + 0.12 + j * 0.2, z + Math.Sin(g) * q); } k.Sweep(CityKit.Paint, p, V(0, 1, 0), 0.12, 0.13, 5, true); }
    }
    // An iron weight with a ring, the thing this city runs on.
    static void Ballast(CityKit k, double x, double y, double z, double s, string metal)
    {
        k.Lathe(metal, V(x, y, z), V(0, 1, 0), 14, new double[] { 0, 0 }, new double[] { s * 0.5, 0 }, new double[] { s * 0.56, s * 0.1 }, new double[] { s * 0.56, s * 0.66 }, new double[] { s * 0.44, s * 0.82 }, new double[] { s * 0.14, s * 0.9 }, new double[] { s * 0.14, s * 1.04 }, new double[] { 0, s * 1.04 }); k.Tube(CityKit.Brass, V(x, y + s * 0.3, z), V(x, y + s * 0.42, z), s * 0.575, s * 0.575, 14, false);
        KitFrame f = k.F; k.F = Side(f, x, y + s * 1.16, z, 0); k.Ring(CityKit.Iron, 0, 0, s * 0.1, s * 0.18, -s * 0.04, s * 0.04, 0, 360, 10, 1); k.F = Side(f, x, y + s * 1.16, z, 180); k.Ring(CityKit.Iron, 0, 0, s * 0.1, s * 0.18, -s * 0.04, s * 0.04, 0, 360, 10, 1); k.F = f;
    }
    // Books, held by a brass weight. They stand along u.
    static void Books(CityKit k, double u0, double u1, double v, double w)
    {
        Little(k, delegate { double u = u0; int i = 0; string[] c = { "#6e2f2c", "#2f5a58", "#8a6a34", "#3f4a6a", "#e0d2b2", "#7b5236" }; while (u < u1 - 0.12) { double t = 0.13 + k.Next() * 0.12, h = 0.75 + k.Next() * 0.35; k.Colour(c[(i++ + k.Pick(3)) % 6]); k.Box(CityKit.Paint, u, v, w - 0.32, Math.Min(u1, u + t), v + h, w + 0.3, "d"); u += t + 0.015; } });
    }
    static void PostBox(CityKit k, double x, double y, double z, double sx, double sy, double sz, double yaw)
    {
        Put(k, x, y, z, yaw, delegate { k.Box("Cardboard", -sx, 0, -sz, sx, sy, sz, "d"); k.Colour(Hide); k.Box(CityKit.Paint, -0.07, 0, -sz - 0.025, 0.07, sy + 0.025, sz + 0.025, "d"); k.Box(CityKit.Paint, -sx - 0.025, 0, -0.07, sx + 0.025, sy + 0.025, 0.07, "d"); k.Box(CityKit.Brass, -0.13, sy + 0.02, -0.13, 0.13, sy + 0.07, 0.13, "d"); });
    }
    static void Timber(CityKit k, double x0, double x1, double z0, double z1, double top, double thick)
    {
        k.Box("WoodLight", x0, top - thick, z0, x1, top, z1); foreach (double x in new double[] { x0 + 0.3, x1 - 0.3 }) foreach (double z in new double[] { z0 + 0.3, z1 - 0.3 }) k.Box(CityKit.Wood, x - 0.16, 0, z - 0.16, x + 0.16, top - thick, z + 0.16, "td"); k.Box(CityKit.Wood, x0 + 0.3, 0.75, (z0 + z1) / 2 - 0.12, x1 - 0.3, 0.95, (z0 + z1) / 2 + 0.12);
    }
    // A pile of crates under a net, tied to the ground.
    static void Netted(CityKit k, double x, double z, double s)
    {
        Crate(k, x - s * 1.1, 0.05, z, s, 4); Crate(k, x + s * 1.1, 0.05, z + 0.1, s, -5); Crate(k, x, 0.05 + s * 1.82, z, s, 12); k.Colour("#c9a869"); double w = s * 2.5, h = s * 3.9;
        for (int i = 0; i <= 5; i++) { double u = -1 + i * 0.4; double[] a = V(x + u * w, 0.05, z + s * 1.5), b = V(x + u * s * 0.95, h, z + s * 0.6), c = V(x + u * s * 0.95, h, z - s * 0.6), d = V(x + u * w, 0.05, z - s * 1.5); k.Bar(CityKit.Paint, a, b, 0.08); k.Bar(CityKit.Paint, b, c, 0.08); k.Bar(CityKit.Paint, c, d, 0.08); }
        for (int j = 1; j <= 3; j++) { double t = j / 4.0, q = w + (s * 0.95 - w) * t, e = s * 1.5 + (s * 0.6 - s * 1.5) * t, y = h * t; foreach (double g in new double[] { -1, 1 }) { k.Bar(CityKit.Paint, V(x - q, y, z + g * e), V(x + q, y, z + g * e), 0.08); k.Bar(CityKit.Paint, V(x + g * q, y, z - e), V(x + g * q, y, z + e), 0.08); } }
        foreach (double g in new double[] { -1, 1 }) foreach (double e in new double[] { -1, 1 }) { k.Ball(CityKit.Brass, x + g * w, 0.12, z + e * s * 1.5, 0.16, 0.14, 0.16, 7, 4); }
    }

    // --- water ------------------------------------------------------------------------------------------------------------
    // "Water" is a surface that the game moves, "Fall" a sheet that runs down (Waters.luau).

    static void Pool(CityKit k, double x, double y, double z, double r, int sides) { double[][] p = new double[sides][]; for (int i = 0; i < sides; i++) { double g = -i * 2 * Math.PI / sides; p[i] = V(x + Math.Cos(g) * r, y, z + Math.Sin(g) * r); } k.Face("Water", p); }
    // A ribbon of water from a lip at `a` outwards along (c, s): it leaves level and falls `drop`, `far` studs out.
    static void Spout(CityKit k, double[] a, double c, double s, double far, double drop, double wide)
    {
        const int n = 6; double[] l = V(-s * wide / 2, 0, c * wide / 2); double[] p = a; for (int i = 1; i <= n; i++) { double t = (double)i / n; double[] q = V(a[0] + c * far * t, a[1] - drop * t * t, a[2] + s * far * t); double e = 1 - 0.25 * t, b = 1 - 0.25 * (t - 1.0 / n); k.Face("Fall", V(q[0] + l[0] * e, q[1], q[2] + l[2] * e), V(q[0] - l[0] * e, q[1], q[2] - l[2] * e), V(p[0] - l[0] * b, p[1], p[2] - l[2] * b), V(p[0] + l[0] * b, p[1], p[2] + l[2] * b)); k.Face("Fall", V(p[0] + l[0] * b, p[1], p[2] + l[2] * b), V(p[0] - l[0] * b, p[1], p[2] - l[2] * b), V(q[0] - l[0] * e, q[1], q[2] - l[2] * e), V(q[0] + l[0] * e, q[1], q[2] + l[2] * e)); p = q; }
    }
    // A sheet of water that leaps over an edge at `top` and falls: two layers, the outer one torn into ribbons.
    static void Cascade(CityKit k, double x0, double x1, double top, double z, double drop, double leap)
    {
        const int n = 9; Func<double, double, double[]> at = delegate(double t, double off) { return V(0, top - drop * t, z + off + leap * (1 - Math.Exp(-t * 5))); };
        for (int layer = 0; layer < 2; layer++)
        {
            double off = 0.1 + layer * 0.35; List<double[]> strips = new List<double[]>(); if (layer == 0) strips.Add(new double[] { x0, x1, 1 }); else for (double u = x0; u < x1 - 0.3; ) { double w = k.Lot(0.8, 1.9); strips.Add(new double[] { u, Math.Min(x1, u + w), k.Lot(0.5, 1) }); u += w + k.Lot(0.3, 1.1); }
            foreach (double[] s in strips) for (int i = 0; i < n; i++)
                {
                    double t0 = (double)i / n * s[2], t1 = (i + 1.0) / n * s[2]; double[] a = at(t0, off), b = at(t1, off); k.Face("Fall", V(s[0], b[1], b[2]), V(s[1], b[1], b[2]), V(s[1], a[1], a[2]), V(s[0], a[1], a[2])); if (layer == 0) k.Face("Fall", V(s[0], a[1], a[2]), V(s[1], a[1], a[2]), V(s[1], b[1], b[2]), V(s[0], b[1], b[2]));
                }
        }
        k.Face("Water", V(x0, top + 0.05, z + 0.25), V(x1, top + 0.05, z + 0.25), V(x1, top + 0.05, z - 1.2), V(x0, top + 0.05, z - 1.2));
    }

    // A basin with a moulded rim; the water stands `low` under it.
    static void Basin(CityKit k, string stone, double y, double r, double high, double low, int sides)
    {
        k.Lathe(stone, V(0, y, 0), V(0, 1, 0), sides, new double[] { r - 0.1, 0 }, new double[] { r + 0.25, 0.25 }, new double[] { r - 0.05, 0.6 }, new double[] { r - 0.05, high - 0.5 }, new double[] { r + 0.4, high - 0.3 }, new double[] { r + 0.4, high }, new double[] { r - 0.55, high }, new double[] { r - 0.55, high - low - 0.3 }); Pool(k, 0, y + high - low, 0, r - 0.5, sides);
    }

    static void FountainOf(CityKit k) // the lesser one, 10 studs wide: a shell of bronze on a stem
    {
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.35, 0), 6.1, 6.1, 24, true); Basin(k, CityKit.Stone, 0.35, 4.7, 1.75, 0.35, 24); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4; Put(k, 0, 0.35, 0, g * 180 / Math.PI, delegate { k.Box(CityKit.Stone, -0.45, 0.1, 4.6, 0.45, 1.3, 5.05, "bd"); k.Ball(CityKit.Brass, 0, 0.75, 5.06, 0.2, 0.2, 0.08, 7, 5); }); }
        k.Lathe("Ashlar", V(0, 1.2, 0), V(0, 1, 0), 14, new double[] { 1.3, 0 }, new double[] { 1.3, 0.7 }, new double[] { 0.7, 1.1 }, new double[] { 0.55, 2.6 }, new double[] { 0.9, 3 });
        k.Lathe(CityKit.Copper, V(0, 4.1, 0), V(0, 1, 0), 24, new double[] { 0.6, 0 }, new double[] { 1.9, 0.45 }, new double[] { 2.7, 1.15 }, new double[] { 2.85, 1.3 }, new double[] { 2.6, 1.3 }, new double[] { 1.9, 0.8 }, new double[] { 0, 0.55 }); Pool(k, 0, 5.24, 0, 2.55, 20);
        for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4 + 0.39; Spout(k, V(Math.Cos(g) * 2.7, 5.36, Math.Sin(g) * 2.7), Math.Cos(g), Math.Sin(g), 1.0, 3.6, 0.62); }
        k.Tube(CityKit.Brass, V(0, 4.6, 0), V(0, 6.7, 0), 0.24, 0.16, 9, false); Put(k, 0, 7.3, 0, 0, delegate { k.Ring(CityKit.Brass, 0, 0, 0.62, 0.8, -0.1, 0.1, 0, 360, 18, 1); }); Put(k, 0, 7.3, 0, 180, delegate { k.Ring(CityKit.Brass, 0, 0, 0.62, 0.8, -0.1, 0.1, 0, 360, 18, 1); }); k.Ball(CityKit.Brass, 0, 7.3, 0, 0.34, 0.34, 0.34, 10, 7);
    }

    // The great one: three basins, four stone brackets with bronze masks that spout, and an armillary sphere whose
    // weight hangs in the middle: up or down, it always points to where things fall.
    static void GrandFountainOf(CityKit k)
    {
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.45, 0), 15.4, 15.4, 40, true); k.Tube(CityKit.Stone, V(0, 0.45, 0), V(0, 0.85, 0), 14.2, 14.2, 40, true); Basin(k, "Ashlar", 0.85, 12.2, 2.1, 0.45, 40); k.Tube(CityKit.Brass, V(0, 1.6, 0), V(0, 1.75, 0), 12.22, 12.22, 40, false);
        for (int i = 0; i < 8; i++) { double g = (i + 0.5) * Math.PI / 4; Put(k, 0, 0, 0, g * 180 / Math.PI, delegate { k.Box(CityKit.Stone, -1, 0.85, 12, 1, 2.6, 13.4, "d"); k.Box(CityKit.Stone, -1.2, 2.6, 11.9, 1.2, 2.95, 13.6); k.Lathe(CityKit.Copper, V(0, 2.95, 12.8), V(0, 1, 0), 12, new double[] { 0.45, 0 }, new double[] { 0.5, 0.2 }, new double[] { 0.95, 0.9 }, new double[] { 1.05, 1.15 }, new double[] { 0.85, 1.15 }, new double[] { 0.8, 1 }); k.Bush(0, 3.9, 12.8, 1.0, Bluish[i % 4]); }); }
        k.Lathe("Ashlar", V(0, 2, 0), V(0, 1, 0), 16, new double[] { 4.4, 0 }, new double[] { 4.4, 0.7 }, new double[] { 3.4, 1.1 }, new double[] { 2.3, 2.2 }, new double[] { 2, 4.4 }, new double[] { 2.7, 5.1 }, new double[] { 2.7, 5.5 });
        for (int i = 0; i < 4; i++) Put(k, 0, 2, 0, i * 90 + 45, delegate { k.Box(CityKit.Stone, -0.6, 0.6, 1.8, 0.6, 3, 3.5, "d"); k.Ball(CityKit.Copper, 0, 2.5, 3.6, 0.62, 0.72, 0.4, 10, 7); k.Tube(CityKit.Brass, V(0, 2.35, 3.8), V(0, 2.3, 4.3), 0.2, 0.26, 8, false); Spout(k, V(0, 2.3, 4.3), 0, 1, 1.9, 1.75, 0.5); });
        k.Lathe(CityKit.Stone, V(0, 7.4, 0), V(0, 1, 0), 32, new double[] { 2.4, 0 }, new double[] { 5.2, 0.7 }, new double[] { 6.2, 1.5 }, new double[] { 6.6, 1.6 }, new double[] { 6.6, 1.95 }, new double[] { 6, 1.95 }, new double[] { 5, 1.4 }, new double[] { 0, 1.2 }); Pool(k, 0, 9.2, 0, 6.0, 28);
        for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6 + 0.13; Spout(k, V(Math.Cos(g) * 6.45, 9.36, Math.Sin(g) * 6.45), Math.Cos(g), Math.Sin(g), 2.0, 6.7, 1.05); }
        k.Lathe(CityKit.Copper, V(0, 8.6, 0), V(0, 1, 0), 16, new double[] { 1.5, 0 }, new double[] { 1.6, 0.7 }, new double[] { 0.8, 1.2 }, new double[] { 0.6, 3.4 }, new double[] { 1.1, 3.9 }, new double[] { 2.9, 4.7 }, new double[] { 3.1, 5 }, new double[] { 2.8, 5 }, new double[] { 0, 4.4 }); Pool(k, 0, 13.42, 0, 2.7, 20);
        for (int i = 0; i < 7; i++) { double g = i * 2 * Math.PI / 7; Spout(k, V(Math.Cos(g) * 3, 13.6, Math.Sin(g) * 3), Math.Cos(g), Math.Sin(g), 1.4, 4.3, 0.75); }
        k.Tube(CityKit.Brass, V(0, 13, 0), V(0, 15.6, 0), 0.4, 0.28, 10, false); Armillary(k, 0, 18.4, 0, 2.9);
    }
    // Rings around a hanging weight.
    static void Armillary(CityKit k, double x, double y, double z, double r)
    {
        for (int i = 0; i < 4; i++) Put(k, x, y, z, i * 45, delegate { double q = r * (1 - (i % 2) * 0.09); k.Ring(i % 2 == 0 ? CityKit.Brass : CityKit.Copper, 0, 0, q - r * 0.07, q, -r * 0.035, r * 0.035, 0, 360, 28, 1); }); for (int i = 0; i < 4; i++) Put(k, x, y, z, i * 45 + 180, delegate { double q = r * (1 - (i % 2) * 0.09); k.Ring(i % 2 == 0 ? CityKit.Brass : CityKit.Copper, 0, 0, q - r * 0.07, q, -r * 0.035, r * 0.035, 0, 360, 28, 1); });
        double[][] p = new double[28][]; for (int i = 0; i < 28; i++) { double g = i * 2 * Math.PI / 28; p[i] = V(x + Math.Cos(g) * r * 1.06, y + Math.Sin(g) * r * 0.36, z + Math.Sin(g) * r * 1.0); } k.Sweep(CityKit.Brass, p, V(0, 0.93, -0.36), r * 0.05, r * 0.03, 6, true);
        k.Bar(CityKit.Brass, V(x, y - r, z), V(x, y + r * 1.32, z), r * 0.05); k.Ball(CityKit.Brass, x, y + r * 1.36, z, r * 0.09, r * 0.12, r * 0.09, 8, 6); Ballast(k, x, y - r * 0.42, z, r * 0.62, CityKit.Copper);
    }

    // The Counterweight: a bronze weight as tall as a house hangs in a stone arch over a stepped plinth. It has no water
    // and no hero on it: this city was raised by weights.
    static void CounterweightOf(CityKit k)
    {
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.5, 0), 5.4, 5.4, 8, true); k.Tube("Ashlar", V(0, 0.5, 0), V(0, 1.6, 0), 4.3, 4.2, 8, true); k.Tube(CityKit.Stone, V(0, 1.6, 0), V(0, 1.9, 0), 4.45, 4.45, 8, true);
        foreach (double s in new double[] { -1, 1 }) { k.Box("Ashlar", s * 2.9 - 0.85, 1.9, -1.05, s * 2.9 + 0.85, 10.5, 1.05, "dt"); k.Box(CityKit.Stone, s * 2.9 - 1.1, 1.9, -1.3, s * 2.9 + 1.1, 2.7, 1.3, "d"); k.Box(CityKit.Stone, s * 2.9 - 1.1, 10.1, -1.3, s * 2.9 + 1.1, 10.7, 1.3); k.Box(CityKit.Brass, s * 2.9 - 0.9, 5.8, -1.1, s * 2.9 + 0.9, 6.05, 1.1, "td"); }
        for (int e = 0; e < 2; e++) Put(k, 0, 0, 0, e * 180, delegate { k.Ring("Ashlar", 0, 10.7, 2.05, 3.75, 0, 1.05, 0, 180, 14, 1); k.Ring(CityKit.Stone, 0, 10.7, 3.6, 4.0, 0, 1.3, 0, 180, 14, 1); k.Box(CityKit.Stone, -0.6, 12.4, 0, 0.6, 15.1, 1.45, "b"); k.Ball(CityKit.Brass, 0, 13.7, 1.46, 0.5, 0.5, 0.14, 12, 6); });
        k.Tube(CityKit.Iron, V(0, 9.6, 0), V(0, 12.6, 0), 0.16, 0.16, 8, false); Gear(k, 0, 11.6, 0.4, 1.1, 14, CityKit.Brass); Ballast(k, 0, 4.2, 0, 4.4, CityKit.Copper);
        for (int i = 0; i < 4; i++) Put(k, 0, 0, 0, i * 90 + 45, delegate { k.Box(CityKit.Stone, -1.1, 0.5, 3.9, 1.1, 1.5, 5.0, "d"); Sow(k, -0.6, 0.6, 4.4, 4.4, 1.5, i, 1); });
        k.Box(CityKit.Brass, -1.3, 0.75, 3.98, 1.3, 1.4, 4.1, "b");
    }

    // --- the windmill -------------------------------------------------------------------------------------------------------
    // It pumps the water of the green up to the Rise and winds the dynamo of the lamps: a stone foot, an octagon of timber, a
    // slate cap that turns, a gallery to reach the sails from, the shaft that comes down to the pump. The sails are a model
    // of their own, that the game turns ("MillSails").
    static void MillOf(CityKit k)
    {
        Func<double, double, int, double[]> at = delegate(double r, double y, int i) { double g = (i + 0.5) * Math.PI / 4; return V(Math.Cos(g) * r, y, Math.Sin(g) * r); };
        k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.25, 0), 2.75, 2.75, 16, true); k.Tube("Ashlar", V(0, 0.25, 0), V(0, 2.5, 0), 2.35, 2.2, 16, false); k.Tube(CityKit.Stone, V(0, 2.5, 0), V(0, 2.75, 0), 2.4, 2.4, 16, true);
        for (int i = 0; i < 8; i++) // the smock: boards between posts
        {
            double[] a = at(1.95, 2.75, i), b = at(1.95, 2.75, i + 1), c = at(1.3, 7.7, i + 1), d = at(1.3, 7.7, i); k.Face("WoodLight", b, a, d, c); k.Bar(CityKit.Wood, a, d, 0.16);
            for (int j = 1; j < 5; j++) { double t = j / 5.0; k.Bar(CityKit.Wood, V(a[0] + (d[0] - a[0]) * t, a[1] + (d[1] - a[1]) * t, a[2] + (d[2] - a[2]) * t), V(b[0] + (c[0] - b[0]) * t, b[1] + (c[1] - b[1]) * t, b[2] + (c[2] - b[2]) * t), j == 2 ? 0.1 : 0.05); }
        }
        k.Tube(CityKit.Wood, V(0, 3.3, 0), V(0, 3.45, 0), 2.7, 2.7, 16, true); k.Tube(CityKit.Wood, V(0, 3.2, 0), V(0, 3.3, 0), 2.1, 2.7, 16, false); // the gallery and its rail
        for (int i = 0; i < 16; i++) { double g = i * Math.PI / 8, h = g + Math.PI / 8; double[] p = V(Math.Cos(g) * 2.6, 3.45, Math.Sin(g) * 2.6), q = V(Math.Cos(h) * 2.6, 3.45, Math.Sin(h) * 2.6); k.Bar(CityKit.Petrol, p, V(p[0], 4.05, p[2]), 0.05); k.Bar(CityKit.Brass, V(p[0], 4.05, p[2]), V(q[0], 4.05, q[2]), 0.06); k.Bar(CityKit.Petrol, V(p[0], 3.75, p[2]), V(q[0], 3.75, q[2]), 0.035); }
        k.Tube(CityKit.Stone, V(0, 7.65, 0), V(0, 7.95, 0), 1.6, 1.6, 16, true); k.Tube(CityKit.Brass, V(0, 7.95, 0), V(0, 8.08, 0), 1.5, 1.5, 16, false);
        k.Lathe("RoofTeal", V(0, 8.05, 0), V(0, 1, 0), 16, new double[] { 1.62, 0 }, new double[] { 1.6, 0.35 }, new double[] { 1.3, 1.25 }, new double[] { 0.75, 1.95 }, new double[] { 0.2, 2.3 }, new double[] { 0, 2.35 }); k.Tube(CityKit.Brass, V(0, 10.3, 0), V(0, 10.95, 0), 0.07, 0.03, 6, false); k.Ball(CityKit.Brass, 0, 10.55, 0, 0.12, 0.12, 0.12, 7, 5);
        k.Tube(CityKit.Iron, V(0, 8.9, 0.9), V(0, 8.9, 1.95), 0.2, 0.2, 10, true); k.Box(CityKit.Wood, -0.45, 8.45, 1.1, 0.45, 9.3, 1.55); // the shaft of the sails
        k.Bar(CityKit.Wood, V(0, 8.9, -1.1), V(0, 8.9, -2.6), 0.12); k.Bar(CityKit.Wood, V(0, 8.2, -1.3), V(0, 8.7, -2.6), 0.08); for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3; Put(k, 0, 8.9, -2.6, 90, delegate { double c = Math.Cos(g), s = Math.Sin(g); double[] a = V(c * 0.12 - s * 0.05, s * 0.12 + c * 0.05, 0.04), b = V(c * 0.8 - s * 0.16, s * 0.8 + c * 0.16, 0.1), d = V(c * 0.8 + s * 0.16, s * 0.8 - c * 0.16, -0.06), e = V(c * 0.12 + s * 0.05, s * 0.12 - c * 0.05, -0.04); k.Colour(i % 2 == 0 ? Linen : TealCloth); k.Face(CityKit.Paint, a, e, d, b); k.Face(CityKit.Paint, b, d, e, a); }); } // the fantail
        // the door, lit windows, and what the mill does: crown wheel, rod, pump and gauge on the side
        Put(k, 0, 0, 0, 0, delegate { k.Box(CityKit.Stone, -0.62, 0.25, 2.1, 0.62, 2.05, 2.42, "bd"); k.Box(CityKit.Petrol, -0.46, 0.25, 2.3, 0.46, 1.85, 2.46, "bd"); k.Box(CityKit.Brass, -0.46, 1.0, 2.44, 0.46, 1.08, 2.49, "b"); k.Ball(CityKit.Brass, 0.32, 1.15, 2.5, 0.05, 0.05, 0.05, 6, 4); k.Lantern(0, 2.75, 2.55, 0.06, 0.34); });
        for (int i = 0; i < 3; i++) Put(k, 0, 0, 0, i * 120 + 60, delegate { double w = 1.66; k.Box(CityKit.Petrol, -0.3, 4.9, w - 0.15, 0.3, 5.75, w + 0.02, "b"); k.Picture("WindowLit_A", V(-0.23, 4.97, w + 0.03), V(0.23, 4.97, w + 0.03), V(0.23, 5.68, w + 0.03), V(-0.23, 5.68, w + 0.03)); });
        Put(k, 0, 0, 0, 90, delegate
        {
            k.Tube(CityKit.Iron, V(0, 1.1, 2.55), V(0, 7.4, 1.6), 0.06, 0.06, 7, false); Gear(k, 0, 1.45, 2.42, 0.62, 16, CityKit.Brass); Gear(k, 0.72, 0.95, 2.46, 0.34, 10, CityKit.Copper);
            k.Tube(CityKit.Petrol, V(0.72, 0.25, 2.85), V(0.72, 1.5, 2.85), 0.2, 0.2, 10, true); k.Tube(CityKit.Petrol, V(0.72, 1.25, 2.85), V(1.25, 1.12, 2.95), 0.09, 0.09, 8, true); k.Tube(CityKit.Brass, V(0.72, 0.8, 2.85), V(0.72, 0.9, 2.85), 0.24, 0.24, 10, true);
            k.Box(CityKit.Stone, 0.85, 0, 2.6, 2.3, 0.62, 3.6, "d"); k.Box(CityKit.Stone, 0.95, 0.62, 2.7, 2.2, 0.63, 3.5, "d"); k.Face("Water", V(0.98, 0.64, 3.47), V(2.17, 0.64, 3.47), V(2.17, 0.64, 2.73), V(0.98, 0.64, 2.73)); Spout(k, V(1.28, 1.1, 2.97), 1, 0.2, 0.22, 0.46, 0.12);
            k.Tube(CityKit.Copper, V(-0.75, 0.25, 2.6), V(-0.75, 2.9, 2.35), 0.09, 0.09, 8, false); KitFrame f = k.F; k.F = Side(f, -0.75, 1.75, 2.62, 0); k.Colour(Linen); k.Ring(CityKit.Brass, 0, 0, 0, 0.27, -0.05, 0.05, 0, 360, 14, 1); k.Disc(CityKit.Paint, 0, 0, 0.06, 0.21, 14); k.Bar(CityKit.Iron, V(0, 0, 0.08), V(0.1, 0.12, 0.08), 0.03); k.F = f;
        });
        // a guard of iron where the sails pass near the ground
        foreach (double s in new double[] { -1, 1 }) { k.Tube(CityKit.Petrol, V(s * 1.35, 0.1, 2.75), V(s * 1.35, 1.35, 2.75), 0.05, 0.05, 6, false); k.Ball(CityKit.Brass, s * 1.35, 1.42, 2.75, 0.08, 0.08, 0.08, 7, 5); k.Tube(CityKit.Petrol, V(s * 0.7, 0.1, 3.1), V(s * 0.7, 1.35, 3.1), 0.05, 0.05, 6, false); k.Ball(CityKit.Brass, s * 0.7, 1.42, 3.1, 0.08, 0.08, 0.08, 7, 5); foreach (double y in new double[] { 0.75, 1.3 }) k.Bar(CityKit.Petrol, V(s * 1.35, y, 2.75), V(s * 0.7, y, 3.1), 0.04); }
    }
    // Four sails of lattice and cloth on a brass hub, 22 studs from tip to tip; the middle of the hub is the origin.
    static void SailsOf(CityKit k)
    {
        k.Tube(CityKit.Iron, V(0, 0, -0.7), V(0, 0, 0.5), 0.42, 0.42, 12, true); k.Tube(CityKit.Brass, V(0, 0, 0.35), V(0, 0, 0.75), 0.7, 0.55, 14, true); k.Ball(CityKit.Brass, 0, 0, 0.8, 0.4, 0.4, 0.25, 10, 6); KitFrame f = k.F;
        for (int i = 0; i < 4; i++)
        {
            double a = i * Math.PI / 2 + 0.3, c = Math.Cos(a), s = Math.Sin(a); double[] up = f.Turn(V(-s, c, 0)), o = f.Point(V(0, 0, 0)); k.F = new KitFrame(o[0], o[1], o[2], up, f.W);
            k.Tube(CityKit.Wood, V(0, 0, 0), V(0, 11, 0), 0.22, 0.11, 7, true); k.Box(CityKit.Iron, -0.28, 0.6, -0.26, 0.28, 0.9, 0.26); k.Box(CityKit.Iron, -0.24, 2.0, -0.22, 0.24, 2.2, 0.22);
            Func<double, double, double[]> p = delegate(double u, double v) { return V(u, v, 0.05 + u * 0.2); }; // set at an angle to the wind
            for (int j = 0; j <= 7; j++) k.Bar(CityKit.Wood, p(-0.5, 2.8 + j * 1.1), p(2.3, 2.8 + j * 1.1), 0.08); foreach (double u in new double[] { 1.2, 2.3 }) k.Bar(CityKit.Wood, p(u, 2.8), p(u, 10.5), 0.08);
            for (int j = 0; j < 6; j++) { k.Colour(j % 3 == 1 ? TealCloth : Linen); double v0 = 3.9 + j * 1.1, v1 = v0 + 1.1, b0 = 0.12 + 0.1 * Math.Sin(j * 1.05), b1 = 0.12 + 0.1 * Math.Sin((j + 1) * 1.05); double[] q0 = p(0.12, v0), q1 = p(2.2, v0), q2 = p(2.2, v1), q3 = p(0.12, v1); q1[2] += b0; q2[2] += b1; k.Face(CityKit.Paint, q0, q1, q2, q3); k.Dim(0.85); k.Face(CityKit.Paint, q3, q2, q1, q0); }
            k.Colour(Linen); k.Tube(CityKit.Paint, p(0.1, 3.75), p(2.25, 3.75), 0.16, 0.16, 7, true); k.F = f; // the cloth is reefed at its foot
        }
        k.F = f;
    }

    // --- sets ---------------------------------------------------------------------------------------------------------------
    // Front: +z. What is solid of them stands in src/gt002/art/ward-kit.json, their size in OpenTown.SetSize.

    // A signal mast stands in a stone foot, held by a brass collar and four stays with their eyes in the ground.
    static void MastOf(CityKit k)
    {
        k.Box(CityKit.Stone, -2, 0, -2, 2, 0.6, 2, "d"); k.Box(CityKit.Ashlar, -1.5, 0.6, -1.5, 1.5, 1.7, 1.5, "d"); k.Tube(CityKit.Brass, V(0, 1.7, 0), V(0, 2.4, 0), 1.0, 0.86, 12, true); foreach (double y in new double[] { 8, 20, 29 }) k.Tube(CityKit.Brass, V(0, y, 0), V(0, y + 0.45, 0), 0.72 - y * 0.008, 0.72 - y * 0.008, 10, true);
        k.Tube(CityKit.Wood, V(0, 1.7, 0), V(0, 34, 0), 0.66, 0.34, 12, false); k.Ball(CityKit.Brass, 0, 34.3, 0, 0.5, 0.6, 0.5, 9, 6);
        foreach (double y in new double[] { 14, 24 }) { double h = y == 14 ? 6 : 4.4; k.Tube(CityKit.Wood, V(-h, y, 0.5), V(h, y, 0.5), 0.26, 0.26, 8, true); foreach (double e in new double[] { -1, 1 }) { k.Tube(CityKit.Brass, V(e * h, y, 0.5), V(e * (h + 0.35), y, 0.5), 0.32, 0.2, 8, true); k.Bar(CityKit.Iron, V(e * h * 0.55, y, 0.5), V(0, y + 2.6, 0), 0.1); } }
        k.Colour("#cbb287"); foreach (double u in new double[] { -6, 6 }) { k.Tube(CityKit.Paint, V(u, 14, 0.5), V(u * 0.73, 24, 0.5), 0.06, 0.06, 5, false); k.Tube(CityKit.Paint, V(u * 0.73, 24, 0.5), V(0, 32.6, 0), 0.06, 0.06, 5, false); }
        foreach (double u in new double[] { -1, 1 }) foreach (double w in new double[] { -1, 1 }) { k.Colour("#cbb287"); k.Tube(CityKit.Paint, V(u * 1.75, 1.0, w * 1.75), V(u * 0.3, 14, w * 0.3), 0.07, 0.07, 5, false); k.Ball(CityKit.Brass, u * 1.75, 0.8, w * 1.75, 0.2, 0.26, 0.2, 7, 5); }
        string[] flags = { "#c9553a", "#e9d9a8", "#2f7d80", "#d99a3c", "#e9e1d2", "#3f6ea8" };
        for (int i = 0; i < 6; i++) { double y = 25.4 + i * 1.15, x = 4.2 * (1 - i / 6.2); k.Colour(flags[i]); k.Face(CityKit.Paint, V(x, y, 0.52), V(x + 1.7, y - 0.1, 0.72), V(x + 1.62, y + 0.86, 0.72), V(x - 0.35, y + 0.95, 0.52)); k.Face(CityKit.Paint, V(x - 0.35, y + 0.95, 0.5), V(x + 1.62, y + 0.86, 0.7), V(x + 1.7, y - 0.1, 0.7), V(x, y, 0.5)); }
        k.Colour("#c9553a"); k.Face(CityKit.Paint, V(0.3, 33.5, 0.02), V(0.3, 31, 0.02), V(5, 32.2, 0.3)); k.Face(CityKit.Paint, V(5, 32.2, 0.28), V(0.3, 31, -0.02), V(0.3, 33.5, -0.02));
        Put(k, 1.2, 1.7, 1.1, 0, delegate { RopeCoil(k, 0, 0, 0, 0.45, 3, "#cbb287"); });
    }

    // Tanned leather on a rack: each hide hangs from two hooks, thick, with a curl at its edge and a stitched hem.
    static void HidesOf(CityKit k)
    {
        foreach (double u in new double[] { -4, 4 }) { k.Box(CityKit.Stone, u - 0.55, 0, -1.3, u + 0.55, 0.35, 1.3, "d"); k.Box(CityKit.Wood, u - 0.24, 0.35, -0.24, u + 0.24, 8, 0.24, "d"); foreach (double w in new double[] { -1, 1 }) k.Bar(CityKit.Wood, V(u, 0.4, w * 1.1), V(u, 3, 0), 0.24); k.Box(CityKit.Brass, u - 0.3, 7.7, -0.3, u + 0.3, 8.05, 0.3, ""); }
        k.Tube(CityKit.Wood, V(-4.6, 7.6, 0), V(4.6, 7.6, 0), 0.16, 0.16, 8, true); string[] tones = { "#9a5a33", "#7d4527", "#b98654" }, dark = { "#7c4627", "#623419", "#9a6b3e" };
        for (int i = 0; i < 3; i++)
        {
            double c = -2.5 + i * 2.5; double[] y = { 7.1, 5.9, 4.5, 3.1, 2.0 }, half = { 0.72, 0.98, 1.06, 0.9, 0.6 }, bow = { 0, 0.16, 0.24, 0.16, 0.34 };
            foreach (double e in new double[] { -0.5, 0.5 }) { k.Bar(CityKit.Iron, V(c + e, 7.75, 0), V(c + e, 7.0, 0), 0.07); }
            for (int r = 0; r < 4; r++) for (int s = 0; s < 4; s++)
                {
                    double a = -1 + s * 0.5, b = a + 0.5; Func<int, double, double[]> at = delegate(int q, double t) { return V(c + t * half[q] + (q == 4 ? 0.12 * t * t : 0), y[q] - (q == 4 ? 0.25 * (1 - Math.Abs(t)) : 0), bow[q] * (1 - t * t) + 0.14 * Math.Abs(t) * t * (i == 1 ? -1 : 1)); };
                    double[] p = at(r + 1, a), q1 = at(r + 1, b), q2 = at(r, b), q3 = at(r, a); k.Mix(tones[i], dark[i], (r + s) % 2 * 0.35 + r * 0.12); k.Face(CityKit.Paint, p, q1, q2, q3);
                    k.Colour(dark[i]); k.Face(CityKit.Paint, V(q3[0], q3[1], q3[2] - 0.09), V(q2[0], q2[1], q2[2] - 0.09), V(q1[0], q1[1], q1[2] - 0.09), V(p[0], p[1], p[2] - 0.09));
                }
        }
    }

    // A deck winch: iron cheeks on a bed of oak, the drum wound with rope, a toothed wheel and two crank handles.
    static void WinchOf(CityKit k)
    {
        k.Box(CityKit.Wood, -2.9, 0, -1.9, 2.9, 0.4, 1.9, "d"); foreach (double u in new double[] { -2.2, 2.2 }) { k.Bar(CityKit.Petrol, V(u, 0.4, -1.5), V(u, 3.2, 0), 0.38); k.Bar(CityKit.Petrol, V(u, 0.4, 1.5), V(u, 3.2, 0), 0.38); k.Bar(CityKit.Petrol, V(u, 1.5, -0.9), V(u, 1.5, 0.9), 0.26); k.Tube(CityKit.Brass, V(u - 0.25, 3.1, 0), V(u + 0.25, 3.1, 0), 0.5, 0.5, 12, true); foreach (double w in new double[] { -1.5, 1.5 }) k.Ball(CityKit.Brass, u, 0.5, w, 0.16, 0.14, 0.16, 6, 4); }
        foreach (double u in new double[] { -1.75, 1.6 }) k.Tube(CityKit.Iron, V(u, 3.1, 0), V(u + 0.15, 3.1, 0), 1.55, 1.55, 16, true); k.Tube(CityKit.Wood, V(-1.7, 3.1, 0), V(1.7, 3.1, 0), 0.8, 0.8, 12, false);
        for (int i = 0; i < 9; i++) { double u = -1.42 + i * 0.35; k.Colour(i % 2 == 0 ? "#cbb287" : "#b89c6c"); k.Tube(CityKit.Paint, V(u, 3.1, 0), V(u + 0.34, 3.1, 0), 1.12, 1.12, 14, false); }
        k.Colour("#cbb287"); k.Tube(CityKit.Paint, V(0.6, 4.2, 0), V(0.6, 4.2, 2.4), 0.13, 0.13, 6, false); foreach (double e in new double[] { -1, 1 }) { k.Bar(CityKit.Iron, V(e * 2.75, 3.1, 0), V(e * 2.75, 3.1 + e * 1.3, 0.5), 0.2); k.Tube(CityKit.Wood, V(e * 2.75, 3.1 + e * 1.3, 0.5), V(e * 3.6, 3.1 + e * 1.3, 0.5), 0.15, 0.15, 8, true); }
        k.F = KitFrame.Facing(0, 0, 0, 90, false); Gear(k, 0, 3.1, 2.45, 1.4, 16, CityKit.Brass); k.F = KitFrame.Facing(0, 0, 0, 0, false);
    }

    static bool Craft(CityKit k, string name)
    {
        switch (name)
        {
            case "WindmillSmall": MillOf(k); return true;
            case "MillSails": SailsOf(k); return true;
            case "Fountain": FountainOf(k); return true;
            case "Mast": MastOf(k); return true;
            case "Hides": HidesOf(k); return true;
            case "Winch": WinchOf(k); return true;
            case "GrandFountain": GrandFountainOf(k); return true;
            case "Statue": CounterweightOf(k); return true;
            case "SetCafe": SetCafe(k, TealCloth, "CanvasStripeTeal"); return true;
            case "SetCafeWarm": SetCafe(k, WineCloth, "CanvasStripeCopper"); return true;
            case "SetWorkshop": SetWorkshop(k); return true;
            case "SetLookout": SetLookout(k); return true;
            case "SetGardenA": SetGarden(k, "TreeRose", 1); return true;
            case "SetGardenB": SetGarden(k, "TreeGold", 4); return true;
            case "SetGardenC": SetGarden(k, "TreeOlive", 2); return true;
            case "SetMarket": SetMarket(k); return true;
            case "SetPost": SetPost(k); return true;
            case "SetRigger": SetRigger(k); return true;
            case "SetCargo": SetCargo(k); return true;
            case "SetNursery": SetNursery(k); return true;
            case "SetParterre": SetParterre(k); return true;
            case "SetReading": SetReading(k); return true;
            case "SetKites": SetKites(k); return true;
            case "SetPlatform": SetPlatform(k); return true;
        }
        return false;
    }

    // 18 x 12: a coffee cart under its awning, three tables with parasols, a board, flowers, lamps on a cord.
    static void SetCafe(CityKit k, string cloth, string canvas)
    {
        Inlay(k, "DeckPlanks", 9, 6); KitFrame f = k.F;
        Put(k, -4.2, 0.07, -3.6, 0, delegate // the bar
        {
            k.Box(CityKit.Wood, -3.4, 0, -0.9, 3.4, 3.1, 0.9, "dt"); for (int i = 0; i < 5; i++) { double u = -3.1 + i * 1.28; k.Box(CityKit.Petrol, u, 0.45, 0.9, u + 1.1, 2.65, 0.98, "b"); k.Box(CityKit.Brass, u + 0.12, 0.6, 0.98, u + 0.98, 0.68, 1.02, "b"); } k.Box("WhiteStone", -3.65, 3.1, -1.15, 3.65, 3.32, 1.2); k.Tube(CityKit.Brass, V(-3.3, 0.35, 1.35), V(3.3, 0.35, 1.35), 0.09, 0.09, 8, true); foreach (double u in new double[] { -3, 0, 3 }) k.Bar(CityKit.Brass, V(u, 0.35, 1.35), V(u, 0.35, 0.9), 0.08);
            // the machine: a boiler with a dome, two heads and a gauge
            k.Box(CityKit.Iron, -2.6, 3.32, -0.75, -0.2, 3.5, 0.55); k.Tube(CityKit.Copper, V(-2.5, 4.35, -0.2), V(-0.3, 4.35, -0.2), 0.62, 0.62, 16, true); foreach (double u in new double[] { -2.5, -1.4, -0.42 }) k.Tube(CityKit.Brass, V(u, 4.35, -0.2), V(u + 0.12, 4.35, -0.2), 0.67, 0.67, 16, true); k.Lathe(CityKit.Copper, V(-1.4, 4.9, -0.2), V(0, 1, 0), 14, new double[] { 0.45, 0 }, new double[] { 0.45, 0.3 }, new double[] { 0.36, 0.55 }, new double[] { 0.1, 0.72 }, new double[] { 0.1, 0.95 }, new double[] { 0, 1 });
            foreach (double u in new double[] { -2.05, -0.75 }) { k.Tube(CityKit.Brass, V(u, 3.85, 0.35), V(u, 4.15, 0.35), 0.17, 0.2, 9, true); k.Bar(CityKit.Wood, V(u, 3.9, 0.45), V(u + 0.12, 3.86, 0.95), 0.09); k.Bar(CityKit.Brass, V(u, 4.3, 0.42), V(u, 4.95, 0.62), 0.06); } k.Tube(CityKit.Brass, V(-1.4, 4.4, 0.42), V(-1.4, 4.4, 0.5), 0.2, 0.2, 12, true);
            Little(k, delegate { k.Colour(Linen); for (int i = 0; i < 9; i++) k.Tube(CityKit.Paint, V(0.35 + (i % 3) * 0.32, 3.32 + (i / 3) * 0.24, -0.5), V(0.35 + (i % 3) * 0.32, 3.54 + (i / 3) * 0.24, -0.5), 0.1, 0.14, 8, false); k.Colour("#c98f4e"); for (int i = 0; i < 5; i++) k.Ball(CityKit.Paint, 1.9 + (i % 3) * 0.42, 3.5, 0.1 + (i / 3) * 0.4, 0.24, 0.15, 0.17, 7, 5); });
            k.Tube(CityKit.Brass, V(2.3, 3.32, 0.3), V(2.3, 3.38, 0.3), 0.85, 0.85, 16, true); k.Ball("Glass", 2.3, 3.4, 0.3, 0.78, 0.82, 0.78, 12, 6); k.Ball(CityKit.Brass, 2.3, 4.26, 0.3, 0.09, 0.09, 0.09, 6, 4);
            foreach (double u in new double[] { -3.5, 3.5 }) foreach (double w in new double[] { -1.0, 1.1 }) k.Tube(CityKit.Petrol, V(u, 3.3, w), V(u, 7.6, w), 0.09, 0.09, 7, false); k.Awning(canvas, -3.9, 3.9, 8.2, -1.2, 3.6, 1.0); k.Box(CityKit.Wood, -3.9, 7.9, -1.3, 3.9, 8.2, -1.1); k.Box(CityKit.Wood, -3.5, 5.4, -1.15, 3.5, 5.55, -0.65);
            Little(k, delegate { for (int i = 0; i < 9; i++) { k.Colour(new string[] { "#8a3a35", "#d9c08a", "#2f6a68", "#5a3a26" }[i % 4]); k.Tube(CityKit.Paint, V(-3.1 + i * 0.75, 5.55, -0.9), V(-3.1 + i * 0.75, 6.15 + (i % 3) * 0.12, -0.9), 0.2, 0.2, 9, true); k.Tube(CityKit.Brass, V(-3.1 + i * 0.75, 6.15 + (i % 3) * 0.12, -0.9), V(-3.1 + i * 0.75, 6.25 + (i % 3) * 0.12, -0.9), 0.14, 0.1, 8, true); } });
            k.Lantern(-1.8, 7.7, 0.6, 0.3, 0.6); k.Lantern(1.8, 7.7, 0.6, 0.3, 0.6);
        });
        Bistro(k, 3.4, -2.2, 1.25, cloth, true); Chair(k, 1.75, -2.5, 80); Chair(k, 5.05, -1.9, -100); Parasol(k, 3.4, -2.2, 2.9, 6.6, cloth, Linen); Bistro(k, 5.6, 2.9, 1.25, null, true); Chair(k, 4, 2.4, 70); Chair(k, 6.4, 4.4, 200); Parasol(k, 5.6, 2.9, 2.7, 6.2, Linen, cloth); Bistro(k, -1.2, 3.1, 1.15, cloth, true); Chair(k, -2.8, 3.3, 95); Chair(k, 0.4, 3.2, -90);
        Chalkboard(k, -6.4, 2.6, 25); Trough(k, 7.0, 8.9, -5.7, -1.0, 1.5, 3); ClayPot(k, -8.0, 4.6, 0.75, Bluish[0]); ClayPot(k, -8.1, -1.4, 0.65, "grass"); ClayPot(k, -8.2, -4.8, 0.8, Bluish[2]); ClayPot(k, 8.0, 5.0, 0.7, Flowers[1]);
        Pole(k, -8.6, 5.6, 9); Pole(k, 8.6, 5.6, 9); Pole(k, 8.6, -5.6, 9); Pole(k, -8.6, -5.6, 9); Festoon(k, V(-8.6, 8.8, 5.6), V(8.6, 8.8, 5.6), 1.3, 9); Festoon(k, V(-8.6, 8.8, -5.6), V(8.6, 8.8, -5.6), 0.5, 9); Festoon(k, V(8.6, 8.8, -5.6), V(8.6, 8.8, 5.6), 0.9, 6); k.F = f;
    }

    // 16 x 10: a shed roof on posts, the bench with its vise, tools on the wall, gears, a grindstone, a drum of cable.
    static void SetWorkshop(CityKit k)
    {
        Inlay(k, "StonePaving", 8, 5);
        foreach (double u in new double[] { -6.6, -0.2, 6.2 }) { k.Box(CityKit.Wood, u, 0, -4.6, u + 0.4, 9.6, -4.2, "d"); k.Bar(CityKit.Wood, V(u + 0.2, 7.2, -4.3), V(u + 0.2, 8.7, -1.6), 0.24); } foreach (double u in new double[] { -6.6, 6.2 }) { k.Box(CityKit.Stone, u - 0.1, 0, 0.6, u + 0.5, 0.7, 1.2, "d"); k.Box(CityKit.Wood, u, 0.7, 0.7, u + 0.4, 8, 1.1, "d"); }
        k.Box(CityKit.Wood, -6.9, 7.7, 0.6, 6.9, 8.1, 1.2); k.Face("RoofMetal", V(-7.4, 7.75, 2.2), V(7.4, 7.75, 2.2), V(7.4, 9.95, -5), V(-7.4, 9.95, -5)); k.Face("WoodLight", V(-7.4, 9.8, -5), V(7.4, 9.8, -5), V(7.4, 7.6, 2.2), V(-7.4, 7.6, 2.2)); k.Box(CityKit.Copper, -7.45, 7.5, 2.1, 7.45, 7.85, 2.3); for (int i = 0; i < 9; i++) { double u = -7 + i * 1.75; k.Bar("RoofMetal", V(u, 7.85, 2.2), V(u, 10.02, -5), 0.12); }
        for (int i = 0; i < 9; i++) k.Box(i % 2 == 0 ? "WoodLight" : CityKit.Wood, -6.4, 0.3 + i * 0.75, -4.45, 6.4, 1.0 + i * 0.75, -4.3, "b"); // boards behind
        Little(k, delegate
        {
            for (int i = 0; i < 6; i++) { double u = -5.6 + i * 0.75, h = 1.0 + (i * 7 % 5) * 0.14; k.Bar(CityKit.Iron, V(u, 6.4, -4.2), V(u, 6.4 - h, -4.2), 0.1); k.Box(CityKit.Iron, u - 0.17, 6.4 - h - 0.22, -4.26, u + 0.17, 6.4 - h + 0.05, -4.14); }
            for (int i = 0; i < 3; i++) { double u = 3 + i * 1.15; k.Bar(CityKit.Wood, V(u, 6.6, -4.2), V(u, 5.3, -4.2), 0.12); k.Box(CityKit.Iron, u - 0.32, 5.1, -4.28, u + 0.32, 5.42, -4.1); }
            k.Face(CityKit.Iron, V(-0.2, 5.4, -4.2), V(1.7, 5.75, -4.2), V(1.7, 5.95, -4.2), V(-0.2, 6.25, -4.2)); k.Box(CityKit.Wood, -0.7, 5.4, -4.28, -0.15, 6.25, -4.12);
        });
        Gear(k, 5.2, 4.1, -4.2, 0.9, 16, CityKit.Brass); Gear(k, -1.1, 6.0, -4.2, 0.55, 12, CityKit.Copper); k.Box(CityKit.Wood, -6.3, 3.75, -4.3, 2.4, 3.9, -3.5); Little(k, delegate { for (int i = 0; i < 10; i++) { k.Colour(new string[] { "#7a2f2a", "#2f6a68", "#caa24e", "#d8cfb8" }[i % 4]); double u = -5.9 + i * 0.84; if (i % 3 == 2) k.Box(CityKit.Paint, u - 0.26, 3.9, -4.1, u + 0.26, 4.3, -3.65, "d"); else k.Tube(CityKit.Paint, V(u, 3.9, -3.9), V(u, 4.45, -3.9), 0.17, 0.17, 8, true); } });
        // the bench
        Put(k, -2.6, 0, -2.3, 0, delegate
        {
            Timber(k, -3.7, 3.7, -1.2, 1.2, 2.95, 0.3); k.Box(CityKit.Wood, -3.3, 1.5, -1.0, -0.9, 2.65, 1.1, "t"); foreach (double v in new double[] { 1.7, 2.2 }) { k.Box("WoodLight", -3.2, v, 1.1, -1.0, v + 0.4, 1.17, "b"); k.Ball(CityKit.Brass, -2.1, v + 0.2, 1.22, 0.08, 0.08, 0.08, 6, 4); }
            k.Box(CityKit.Iron, 2.2, 2.95, 0.3, 3.0, 3.5, 1.0); k.Box(CityKit.Iron, 2.25, 3.4, 1.05, 2.95, 3.75, 1.3); k.Bar(CityKit.Iron, V(2.6, 3.2, 0.9), V(2.6, 3.2, 1.9), 0.13); k.Bar(CityKit.Brass, V(2.2, 3.2, 1.85), V(3.0, 3.2, 1.85), 0.07);
            Little(k, delegate { k.Colour(Paper); k.Face(CityKit.Paint, V(-1.5, 2.97, 0.8), V(0.9, 2.97, 0.95), V(1.0, 2.97, -0.5), V(-1.4, 2.97, -0.65)); k.Colour("#3f6a86"); for (int i = 0; i < 4; i++) k.Bar(CityKit.Paint, V(-1.2 + i * 0.5, 2.985, 0.6), V(-1.0 + i * 0.5, 2.985, -0.4), 0.03); Ballast(k, -1.35, 2.97, 0.7, 0.32, CityKit.Brass); Ballast(k, 0.85, 2.97, -0.4, 0.32, CityKit.Brass); });
            k.Bar(CityKit.Petrol, V(1.4, 2.95, -0.9), V(1.4, 4.4, -0.9), 0.08); k.Bar(CityKit.Petrol, V(1.4, 4.4, -0.9), V(0.7, 4.8, 0), 0.08); k.Tube(CityKit.Petrol, V(0.7, 4.5, 0), V(0.7, 4.85, 0), 0.42, 0.12, 10, false); k.Ball("LampLit", 0.7, 4.52, 0, 0.17, 0.17, 0.17, 7, 5);
            Gear(k, -2.6, 3.5, -0.6, 0.5, 12, CityKit.Brass);
        });
        Put(k, 4.6, 0, -1.6, -20, delegate { foreach (double u in new double[] { -0.75, 0.75 }) { k.Bar(CityKit.Wood, V(u, 0, -0.9), V(u, 2.1, 0), 0.2); k.Bar(CityKit.Wood, V(u, 0, 0.9), V(u, 2.1, 0), 0.2); } k.Tube(CityKit.Iron, V(-1.15, 2.15, 0), V(1.0, 2.15, 0), 0.1, 0.1, 7, true); k.Tube(CityKit.Stone, V(-0.28, 2.15, 0), V(0.28, 2.15, 0), 1.15, 1.15, 20, true); k.Bar(CityKit.Iron, V(-1.15, 2.15, 0), V(-1.15, 1.5, 0.3), 0.1); k.Box(CityKit.Wood, -0.5, 0.35, -0.8, 0.5, 0.95, 0.8); });
        Put(k, 6.3, 0, 2.9, 35, delegate { foreach (double u in new double[] { -0.9, 0.9 }) k.Tube(CityKit.Wood, V(u - 0.12, 1.35, 0), V(u + 0.12, 1.35, 0), 1.35, 1.35, 16, true); k.Tube(CityKit.Copper, V(-0.8, 1.35, 0), V(0.8, 1.35, 0), 0.95, 0.95, 14, false); for (int i = 0; i < 5; i++) k.Tube(CityKit.Copper, V(-0.7 + i * 0.32, 1.35, 0), V(-0.55 + i * 0.32, 1.35, 0), 1.02, 1.02, 14, false); });
        Crate(k, -6.6, 0.07, 2.6, 0.95, 12); Crate(k, -6.4, 1.8, 2.5, 0.65, -20); Barrel(k, -4.3, 3.4, 0.75, false); Ballast(k, 2.3, 0.07, 3.3, 1.5, CityKit.Iron); Ballast(k, 0.7, 0.07, 3.8, 1.1, CityKit.Iron); RopeCoil(k, 3.9, 0.07, 3.9, 0.75, 3, "#b98f56"); k.Lantern(-4.5, 7.6, 0.2, 0.7, 0.75); k.Lantern(3.6, 7.6, 0.2, 0.7, 0.75);
    }

    // 14 x 9: a terrace to look out from, its back to the drop: a curved seat, a spyglass, a table with the map of the islands.
    static void SetLookout(CityKit k)
    {
        Inlay(k, "Ashlar", 7, 4.5); KitFrame f = k.F; k.F = new KitFrame(f.Point(V(0, 0.08, 0))[0], f.Point(V(0, 0.08, 0))[1], f.Point(V(0, 0.08, 0))[2], f.Turn(V(0, 0, -1)), f.Turn(V(0, 1, 0)));
        k.Ring(CityKit.Brass, 0, 0, 2.75, 2.9, 0, 0.04, 0, 360, 32, 1); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4, l = i % 2 == 0 ? 2.6 : 1.7, c = Math.Cos(g), s = Math.Sin(g); k.Face(i % 2 == 0 ? CityKit.Petrol : CityKit.Copper, V(c * l, s * l, 0.03), V(-s * 0.3 + c * 0.4, c * 0.3 + s * 0.4, 0.03), V(0, 0, 0.03), V(s * 0.3 + c * 0.4, -c * 0.3 + s * 0.4, 0.03)); } k.F = f;
        // the seat: slats bent round an iron frame, facing the view
        Func<double, double, double, double[]> arc = delegate(double r, double t, double y) { double g = (200 + 140 * t) * Math.PI / 180; return V(Math.Cos(g) * r, y, -Math.Sin(g) * r - 1.0); };
        foreach (double r in new double[] { 3.4, 3.85, 4.3 }) { double[][] p = new double[13][]; for (int i = 0; i < 13; i++) p[i] = arc(r, i / 12.0, 1.62); k.Sweep("WoodLight", p, V(0, 1, 0), 0.09, 0.2, 4, false); }
        foreach (double y in new double[] { 2.3, 2.85, 3.4 }) { double[][] p = new double[13][]; for (int i = 0; i < 13; i++) p[i] = arc(4.7 + (y - 2.3) * 0.12, i / 12.0, y); k.Sweep("WoodLight", p, V(0, 1, 0), 0.2, 0.07, 4, false); }
        for (int i = 0; i < 5; i++) { double t = 0.04 + i * 0.23; double[] a = arc(3.4, t, 0.08), b = arc(3.4, t, 1.52), c = arc(4.55, t, 1.52), d = arc(4.55, t, 0.08), e = arc(4.95, t, 3.6); k.Bar(CityKit.Petrol, a, b, 0.14); k.Bar(CityKit.Petrol, b, c, 0.14); k.Bar(CityKit.Petrol, d, c, 0.14); k.Bar(CityKit.Petrol, c, e, 0.12); k.Ball(CityKit.Brass, e[0], e[1] + 0.08, e[2], 0.11, 0.11, 0.11, 7, 5); }
        // the spyglass
        Put(k, 0, 0, -3.3, 180, delegate { k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.4, 0), 0.8, 0.7, 12, true); k.Tube(CityKit.Petrol, V(0, 0.4, 0), V(0, 3.5, 0), 0.2, 0.14, 9, false); k.Tube(CityKit.Brass, V(0, 3.4, 0), V(0, 3.65, 0), 0.3, 0.3, 10, true); foreach (double u in new double[] { -0.32, 0.32 }) k.Bar(CityKit.Brass, V(u * 0.5, 3.6, 0), V(u, 4.3, 0), 0.1); k.Tube(CityKit.Brass, V(0, 4.05, -1.1), V(0, 4.45, 0.7), 0.17, 0.24, 12, true); k.Tube(CityKit.Petrol, V(0, 4.45, 0.7), V(0, 4.68, 1.75), 0.3, 0.36, 12, false); k.Tube(CityKit.Brass, V(0, 4.67, 1.7), V(0, 4.7, 1.85), 0.42, 0.42, 12, true); k.Tube(CityKit.Brass, V(0, 4.0, -1.3), V(0, 4.05, -1.08), 0.13, 0.2, 10, true); k.Box(CityKit.Petrol, 0.12, 2.4, -0.2, 0.55, 3.1, 0.2); k.Box(CityKit.Brass, 0.25, 2.9, 0.2, 0.42, 2.95, 0.24, "b"); });
        // the enamel map of the islands
        Put(k, 5.1, 0, -1.7, -40, delegate { k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 0.4, 0), 0.7, 0.6, 12, true); k.Tube(CityKit.Petrol, V(0, 0.4, 0), V(0, 2.6, 0), 0.24, 0.2, 9, false); double[] o = k.F.Point(V(0, 2.75, 0)); KitFrame g = k.F; k.F = new KitFrame(o[0], o[1], o[2], g.Turn(V(0, 0.5, -0.866)), g.Turn(V(0, 0.866, 0.5))); k.Ring(CityKit.Brass, 0, 0, 1.15, 1.35, -0.12, 0.08, 0, 360, 24, 1); k.Colour("#dfe7df"); k.Disc(CityKit.Paint, 0, 0, 0.02, 1.16, 24); Little(k, delegate { for (int i = 0; i < 7; i++) { k.Colour(new string[] { "#7a9c63", "#c9a86a", "#4d8a86" }[i % 3]); double a = i * 2.4, r = 0.2 + i * 0.11; k.Ball(CityKit.Paint, Math.Cos(a) * r, Math.Sin(a) * r, 0.03, 0.16 + (i % 3) * 0.05, 0.11, 0.05, 7, 4); } }); k.Tube(CityKit.Brass, V(0.35, 0.3, 0.02), V(0.35, 0.3, 0.4), 0.04, 0.04, 6, true); k.F = g; });
        Trough(k, -6.8, -4.9, -4.2, 0.4, 1.5, 2); ClayPot(k, 6.1, 3.4, 0.75, Bluish[1]); ClayPot(k, -6.0, 3.3, 0.7, "grass"); k.Box(CityKit.Stone, 5.7, 0, -4.35, 6.6, 0.6, -3.45, "d"); k.Tube(CityKit.Petrol, V(6.15, 0.6, -3.9), V(6.15, 13, -3.9), 0.16, 0.09, 8, false); k.Ball(CityKit.Brass, 6.15, 13.15, -3.9, 0.2, 0.26, 0.2, 7, 5);
        k.Colour(TealCloth); double[] last0 = V(6.2, 12.6, -3.9), last1 = V(6.2, 10.9, -3.9); for (int i = 1; i <= 5; i++) { double t = i / 5.0, sway = 0.35 * Math.Sin(t * 5); double[] n0 = V(6.2 - t * 4.2, 12.6 - t * 0.75, -3.9 + sway), n1 = V(6.2 - t * 4.2, 10.9 + t * 0.6, -3.9 + sway); if (i == 3) k.Colour(Linen); if (i == 4) k.Colour(TealCloth); k.Face(CityKit.Paint, n1, last1, last0, n0); k.Face(CityKit.Paint, n0, last0, last1, n1); last0 = n0; last1 = n1; }
    }

    // 13 x 10: a bed with a kerb that is not a rectangle, a tree, what flowers under it, a sundial, a seat before it.
    static void SetGarden(CityKit k, string tree, int seed)
    {
        const int n = 28; double[][] rim = new double[n][], soil = new double[n][]; for (int i = 0; i < n; i++) { double g = -i * 2 * Math.PI / n, r = 1 + 0.08 * Math.Sin(g * 3 + seed) + 0.05 * Math.Sin(g * 2); rim[i] = V(Math.Cos(g) * 6 * r, 0.32, Math.Sin(g) * 3.7 * r - 1.0); soil[i] = V(rim[i][0] * 0.97, 0.42, (rim[i][2] + 1) * 0.97 - 1); }
        k.Sweep("Ashlar", rim, V(0, 1, 0), 0.46, 0.4, 6, true); k.Face("Lawn", soil); k.Colour(Soil); double[][] bare = new double[14][]; for (int i = 0; i < 14; i++) { double g = -i * 2 * Math.PI / 14; bare[i] = V(-1.6 + Math.Cos(g) * 1.9, 0.44, -1.5 + Math.Sin(g) * 1.5); } k.Face(CityKit.Paint, bare);
        TreeOf(k, tree, -1.6, 0.4, -1.5, 0.92); for (int i = 0; i < 22; i++) { double g = i * 2 * Math.PI / 22 + k.Lot(-0.1, 0.1), r = 0.82 + k.Lot(-0.05, 0.03), x = Math.Cos(g) * 6 * r, z = Math.Sin(g) * 3.7 * r - 1; if (z > 1.4 && Math.Abs(x) < 1.4) continue; int s = (i + seed) % 5; if (s == 0 || s == 2) k.Bush(x, 0.4, z, k.Lot(0.65, 0.95), Bluish[(i / 2 + seed) % 4]); else if (s == 4) k.Bush(x, 0.4, z, k.Lot(0.6, 0.85), i % 2 == 0 ? null : Flowers[(i + seed) % Flowers.Length]); else k.Grass(x, 0.42, z, k.Lot(0.9, 1.6), s == 1 ? CityKit.Fresh : CityKit.Olive); }
        for (int i = 0; i < 9; i++) k.Grass(k.Lot(-4, 4.2), 0.42, k.Lot(-3, 1), k.Lot(0.6, 0.9), CityKit.Fresh);
        k.Lathe(CityKit.Stone, V(3.2, 0.4, -0.8), V(0, 1, 0), 12, new double[] { 0.6, 0 }, new double[] { 0.6, 0.25 }, new double[] { 0.28, 0.5 }, new double[] { 0.24, 2.0 }, new double[] { 0.62, 2.3 }, new double[] { 0.62, 2.5 }, new double[] { 0, 2.5 }); k.Tube(CityKit.Brass, V(3.2, 2.9, -0.8), V(3.2, 2.95, -0.8), 0.52, 0.52, 14, true); k.Face(CityKit.Brass, V(2.9, 2.95, -0.8), V(3.6, 2.95, -0.8), V(3.6, 3.5, -0.8)); k.Face(CityKit.Brass, V(3.6, 3.5, -0.8), V(3.6, 2.95, -0.8), V(2.9, 2.95, -0.8));
        foreach (double[] s in new double[][] { V(5.0, 0.3, -2.4), V(-5.1, 0.35, 0.4) }) { k.Colour("#a9a191"); k.Ball(CityKit.Paint, s[0], 0.5, s[2], 0.75, 0.5, 0.6, 7, 4); }
        Bench(k, 0, 3.9, 0);
    }

    // 18 x 9: two stalls that belong together, what waits beside them, a scale, and cords with flags between the poles.
    static void SetMarket(CityKit k)
    {
        Inlay(k, "StonePaving", 9, 4.5); int stall = 0;
        foreach (double x in new double[] { -4.6, 4.4 }) Put(k, x, 0, -1.4, x < 0 ? 4 : -4, delegate
        {
            string canvas = stall == 0 ? "CanvasStripeCopper" : "CanvasStripeTeal"; foreach (double u in new double[] { -3.4, 3.4 }) { k.Tube(CityKit.Wood, V(u, 0, -1.7), V(u, 7.6, -1.7), 0.14, 0.12, 7, false); k.Tube(CityKit.Wood, V(u, 0, 1.5), V(u, 6.4, 1.5), 0.14, 0.12, 7, false); k.Bar(CityKit.Wood, V(u, 6.4, 1.5), V(u, 7.5, -1.7), 0.14); }
            k.Awning(canvas, -3.8, 3.8, 7.7, -1.9, 4.1, 1.3); Timber(k, -3.3, 3.3, -0.9, 1.1, 2.6, 0.25); k.Box(CityKit.Wood, -3.3, 1.0, -0.8, 3.3, 1.15, 1.0); k.Colour(stall == 0 ? WineCloth : TealCloth); for (int i = 0; i < 11; i++) { double u = -3.3 + i * 0.6; k.Face(CityKit.Paint, V(u, 1.75 - (i % 2) * 0.14, 1.13), V(u + 0.6, 1.75 - (i % 2) * 0.14, 1.13), V(u + 0.6, 2.6, 1.12), V(u, 2.6, 1.12)); }
            if (stall == 0) { for (int i = 0; i < 5; i++) Tray(k, -2.6 + i * 1.3, 2.6, 0.45); for (int i = 0; i < 4; i++) Tray(k, -2.1 + i * 1.35, 2.95, -0.45); Little(k, delegate { for (int i = 0; i < 5; i++) { double u = -2.6 + i * 1.2; k.Bar(CityKit.Iron, V(u, 6.9, -0.6), V(u, 6.2, -0.6), 0.03); k.Colour(i % 2 == 0 ? "#a34a30" : "#d9b45a"); for (int j = 0; j < 3; j++) k.Ball(CityKit.Paint, u + (j - 1) * 0.12, 6.05 - j * 0.16, -0.6, 0.14, 0.16, 0.14, 6, 4); } }); }
            else { Little(k, delegate { for (int i = 0; i < 6; i++) { double u = -2.7 + i * 1.05; k.Colour(new string[] { TealCloth, Linen, WineCloth, "#caa24e", "#4a5f80", "#a9593a" }[i]); if (i % 2 == 0) for (int j = 0; j < 3; j++) k.Box(CityKit.Paint, u - 0.4, 2.62 + j * 0.22, -0.1, u + 0.4, 2.8 + j * 0.22, 0.75, "d"); else k.Lathe(CityKit.Paint, V(u, 2.6, 0.3), V(0, 1, 0), 10, new double[] { 0.2, 0 }, new double[] { 0.38, 0.35 }, new double[] { 0.34, 0.7 }, new double[] { 0.16, 0.9 }, new double[] { 0.2, 1.05 }); } }); foreach (double u in new double[] { -2, 0.2, 2.2 }) k.Lantern(u, 6.8, -0.5, 0.25, 0.55); }
            stall++;
        });
        Barrel(k, -0.4, -2.6, 0.9, true); Barrel(k, 0.9, -1.4, 0.75, true); Crate(k, -8.0, 0.07, 1.5, 0.85, 10); Crate(k, 8.0, 0.07, 1.9, 0.8, -14); Crate(k, 7.7, 0.07, 3.4, 0.6, 20); Chalkboard(k, 0.2, 2.6, 10); ClayPot(k, -7.6, 3.4, 0.7, Flowers[2]); RopeCoil(k, 8.0, 0.07, -3.4, 0.7, 3, "#b98f56");
        Put(k, -1.2, 0, 0.8, 0, delegate { k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 0.2, 0), 0.6, 0.5, 10, true); k.Tube(CityKit.Petrol, V(0, 0.2, 0), V(0, 4.4, 0), 0.12, 0.1, 8, false); k.Bar(CityKit.Brass, V(-0.9, 4.2, 0), V(0.9, 4.2, 0), 0.1); foreach (double u in new double[] { -0.85, 0.85 }) { k.Bar(CityKit.Iron, V(u, 4.2, 0), V(u, 3.1, 0), 0.03); k.Tube(CityKit.Brass, V(u, 3.0, 0), V(u, 3.1, 0), 0.35, 0.45, 12, true); } Ballast(k, 0.85, 3.1, 0, 0.35, CityKit.Iron); });
        Pole(k, -8.7, -4.2, 9.6); Pole(k, 8.7, -4.2, 9.6); double[] p0 = V(-8.7, 9.4, -4.2), p1 = V(8.7, 9.4, -4.2); for (int i = 0; i < 16; i++) { double t = (i + 0.5) / 16, u = p0[0] + (p1[0] - p0[0]) * t, v = 9.4 - 1.2 * 4 * t * (1 - t); k.Colour(new string[] { WineCloth, Linen, TealCloth, "#caa24e" }[i % 4]); k.Face(CityKit.Paint, V(u - 0.36, v, -4.2), V(u, v - 0.8, -4.2), V(u + 0.36, v, -4.2)); k.Face(CityKit.Paint, V(u + 0.36, v, -4.2), V(u, v - 0.8, -4.2), V(u - 0.36, v, -4.2)); } Festoon(k, p0, p1, 1.2, 8);
    }

    // 14 x 8: the corner of the post: a wall of brass boxes under a small roof, the pillar for letters, a barrow of parcels, a clock.
    static void SetPost(CityKit k)
    {
        Inlay(k, "StonePaving", 7, 4);
        Put(k, -2.4, 0, -2.7, 0, delegate
        {
            k.Box(CityKit.Stone, -3.5, 0, -0.9, 3.5, 0.9, 0.9, "d"); k.Box(CityKit.Petrol, -3.3, 0.9, -0.8, 3.3, 6.6, 0.6, "d"); for (int j = 0; j < 5; j++) for (int i = 0; i < 9; i++) { double u = -3.06 + i * 0.69, v = 1.25 + j * 0.98; k.Box(CityKit.Brass, u, v, 0.6, u + 0.6, v + 0.86, 0.68, "b"); Little(k, delegate { k.Box(CityKit.Iron, u + 0.12, v + 0.55, 0.68, u + 0.48, v + 0.62, 0.7, "b"); k.Ball(CityKit.Copper, u + 0.3, v + 0.28, 0.7, 0.06, 0.06, 0.05, 6, 4); }); }
            k.Face("RoofTeal", V(-3.9, 7.1, 1.6), V(3.9, 7.1, 1.6), V(3.9, 8.5, -0.1), V(-3.9, 8.5, -0.1)); k.Face("RoofTeal", V(3.9, 7.1, -1.6), V(-3.9, 7.1, -1.6), V(-3.9, 8.5, -0.1), V(3.9, 8.5, -0.1)); k.Box(CityKit.Wood, -3.8, 6.6, -1.3, 3.8, 7.1, 1.4); foreach (double u in new double[] { -3.85, 3.85 }) { k.Face(CityKit.Wood, V(u, 7.05, 1.5), V(u, 7.05, -1.5), V(u, 8.4, -0.1)); k.Face(CityKit.Wood, V(u, 8.4, -0.1), V(u, 7.05, -1.5), V(u, 7.05, 1.5)); } k.Tube(CityKit.Brass, V(-3.9, 8.55, -0.1), V(3.9, 8.55, -0.1), 0.12, 0.12, 7, true); k.Lantern(-2.4, 6.6, 1.2, 0.15, 0.5); k.Lantern(2.4, 6.6, 1.2, 0.15, 0.5);
        });
        Put(k, 3.0, 0, -2.6, 0, delegate { k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 0.5, 0), 0.95, 0.85, 16, false); k.Colour(WineCloth); k.Tube(CityKit.Paint, V(0, 0.5, 0), V(0, 4.0, 0), 0.78, 0.78, 16, false); k.Lathe(CityKit.Paint, V(0, 4.0, 0), V(0, 1, 0), 16, new double[] { 0.95, 0 }, new double[] { 0.95, 0.25 }, new double[] { 0.7, 0.55 }, new double[] { 0, 0.75 }); k.Tube(CityKit.Brass, V(0, 3.86, 0), V(0, 4.0, 0), 0.84, 0.84, 16, false); k.Box(CityKit.Iron, -0.45, 3.2, 0.72, 0.45, 3.4, 0.83, "b"); k.Box(CityKit.Brass, -0.4, 2.0, 0.72, 0.4, 2.7, 0.82, "b"); });
        Put(k, 5.6, 0, -2.9, -25, delegate { k.Box(CityKit.Stone, -0.6, 0, -0.6, 0.6, 0.7, 0.6, "d"); k.Tube(CityKit.Petrol, V(0, 0.7, 0), V(0, 8.6, 0), 0.24, 0.16, 9, false); k.Tube(CityKit.Brass, V(0, 2.4, 0), V(0, 2.6, 0), 0.34, 0.34, 10, true); for (int e = 0; e < 2; e++) Put(k, 0, 9.7, 0, e * 180, delegate { k.Clock(0, 0, 0.34, 1.05, 9.2, 0.3); }); });
        Put(k, 2.9, 0, 1.6, 20, delegate // the barrow
        {
            k.Box("WoodLight", -1.9, 1.5, -1.0, 1.9, 1.75, 1.0); foreach (double w in new double[] { -1.0, 0.88 }) k.Box(CityKit.Wood, -1.9, 1.75, w, 1.9, 2.15, w + 0.12, "d"); foreach (double w in new double[] { -1.2, 1.2 }) { Put(k, 0.5, 1.0, w, 0, delegate { k.Ring(CityKit.Wood, 0, 0, 0.78, 1.0, -0.08, 0.08, 0, 360, 16, 1); for (int i = 0; i < 4; i++) { double g = i * Math.PI / 4; k.Bar(CityKit.Wood, V(-Math.Cos(g) * 0.8, -Math.Sin(g) * 0.8, 0), V(Math.Cos(g) * 0.8, Math.Sin(g) * 0.8, 0), 0.1); } k.Ball(CityKit.Brass, 0, 0, 0, 0.16, 0.16, 0.14, 7, 5); }); Put(k, 0.5, 1.0, w, 180, delegate { k.Ring(CityKit.Wood, 0, 0, 0.78, 1.0, -0.08, 0.08, 0, 360, 16, 1); }); }
            foreach (double w in new double[] { -0.7, 0.7 }) { k.Bar(CityKit.Wood, V(-1.8, 1.6, w), V(-4.0, 2.4, w), 0.14); k.Bar(CityKit.Wood, V(-1.6, 1.5, w), V(-1.8, 0, w), 0.14); } PostBox(k, -0.9, 1.75, 0, 0.75, 1.0, 0.7, 4); PostBox(k, 0.9, 1.75, 0.1, 0.8, 0.75, 0.75, -6); PostBox(k, 0.1, 2.75, 0, 0.55, 0.6, 0.5, 15); PostBox(k, 1.2, 2.5, 0.1, 0.4, 0.4, 0.4, 30);
        });
        PostBox(k, -5.6, 0.07, 0.3, 0.9, 1.1, 0.8, 8); PostBox(k, -5.5, 1.17, 0.3, 0.6, 0.7, 0.55, -12); Put(k, -5.6, 0, 2.4, 60, delegate { k.Box(CityKit.Wood, -1.2, 0, -0.1, -1.0, 5.2, 0.1, "d"); k.Box(CityKit.Wood, 1.0, 0, -0.1, 1.2, 5.2, 0.1, "d"); k.Box("WoodLight", -1.0, 2.2, -0.08, 1.0, 5.0, 0.08); Little(k, delegate { for (int i = 0; i < 6; i++) { k.Colour(i % 3 == 0 ? "#e2c27a" : Paper); double u = -0.62 + (i % 2) * 0.75, v = 4.1 - (i / 2) * 0.85; k.Box(CityKit.Paint, u - 0.28, v, 0.08, u + 0.32, v + 0.68, 0.11, "b"); k.Ball(CityKit.Brass, u, v + 0.62, 0.13, 0.04, 0.04, 0.03, 5, 3); } }); }); ClayPot(k, 6.1, 2.9, 0.7, Bluish[3]);
    }

    // 16 x 10, Cloud Harbor: a jib crane with a crate on the hook, a net on its rack, ropes, floats and weights.
    static void SetRigger(CityKit k)
    {
        Inlay(k, "DeckPlanks", 8, 5);
        Put(k, -5.2, 0, -2.4, 35, delegate
        {
            k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 0.8, 0), 1.6, 1.3, 14, true); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4; k.Ball(CityKit.Brass, Math.Cos(g) * 1.35, 0.62, Math.Sin(g) * 1.35, 0.13, 0.13, 0.13, 6, 4); } k.Tube(CityKit.Petrol, V(0, 0.8, 0), V(0, 11.4, 0), 0.5, 0.36, 10, false); k.Bar(CityKit.Petrol, V(0, 11, -2.4), V(0, 11, 7.4), 0.5); k.Bar(CityKit.Petrol, V(0, 6.6, 0.2), V(0, 10.8, 5.0), 0.34); k.Bar(CityKit.Brass, V(0, 13, 0), V(0, 11.2, 7.2), 0.1); k.Bar(CityKit.Brass, V(0, 13, 0), V(0, 11.2, -2.3), 0.1); k.Tube(CityKit.Petrol, V(0, 11.2, 0), V(0, 13.1, 0), 0.22, 0.12, 8, false); k.Box(CityKit.Iron, -0.8, 9.6, -3.2, 0.8, 11.2, -1.7);
            KitFrame f = k.F; k.F = Side(f, 0, 0, 0, 90); k.Tube(CityKit.Brass, V(-6.8, 10.9, -0.2), V(-6.8, 10.9, 0.2), 0.62, 0.62, 14, true); k.Tube(CityKit.Wood, V(-1.0, 3.1, -0.75), V(-1.0, 3.1, 0.75), 0.6, 0.6, 12, true); Gear(k, -1.0, 3.1, 0.8, 0.85, 14, CityKit.Brass); k.Bar(CityKit.Iron, V(-1.0, 3.1, 1.05), V(-0.5, 2.3, 1.05), 0.12); k.F = f;
            k.Colour("#c9a869"); k.Bar(CityKit.Paint, V(0, 10.4, 6.8), V(0, 9.2, 6.8), 0.12); k.Bar(CityKit.Paint, V(0, 11.4, 6.6), V(0, 3.5, 1.4), 0.08); k.Tube(CityKit.Brass, V(0, 8.8, 6.8), V(0, 9.3, 6.8), 0.3, 0.2, 9, true); foreach (double u in new double[] { -0.9, 0.9 }) foreach (double w in new double[] { -0.9, 0.9 }) k.Bar(CityKit.Paint, V(0, 8.8, 6.8), V(u, 7.6, 6.8 + w), 0.07); k.Box("WoodLight", -1, 5.8, 5.8, 1, 7.6, 7.8); k.Box(CityKit.Wood, -1.06, 5.8, 5.74, 1.06, 6.1, 7.86); k.Box(CityKit.Wood, -1.06, 7.3, 5.74, 1.06, 7.6, 7.86); k.Box(CityKit.Brass, -0.3, 6.5, 7.8, 0.3, 6.9, 7.88, "b");
        });
        Put(k, 4.2, 0, -3.6, 0, delegate { foreach (double u in new double[] { -3.2, 3.2 }) { k.Bar(CityKit.Wood, V(u, 0, 0.9), V(u, 7, 0), 0.26); k.Bar(CityKit.Wood, V(u, 0, -0.9), V(u, 7, 0), 0.26); } k.Tube(CityKit.Wood, V(-3.6, 6.9, 0), V(3.6, 6.9, 0), 0.16, 0.16, 8, true); k.Colour("#cdb27a"); for (int i = 0; i <= 12; i++) { double u = -3 + i * 0.5, low = 1.2 + 0.7 * Math.Abs(Math.Sin(i * 0.9)); k.Bar(CityKit.Paint, V(u, 6.9, 0.1), V(u + 0.1 * Math.Sin(i), low, 0.35), 0.06); } for (int j = 1; j < 9; j++) k.Bar(CityKit.Paint, V(-3, 6.9 - j * 0.6, 0.12 + j * 0.03), V(3, 6.9 - j * 0.6 - 0.1, 0.12 + j * 0.03), 0.06); for (int i = 0; i < 5; i++) { k.Colour(i % 2 == 0 ? "#b5492f" : Linen); k.Ball(CityKit.Paint, -2.6 + i * 1.3, 1.6 + (i % 2) * 0.5, 0.5, 0.36, 0.36, 0.36, 9, 6); } });
        RopeCoil(k, 1.0, 0.07, 1.8, 1.1, 4, "#c0975a"); RopeCoil(k, 3.4, 0.07, 2.9, 0.85, 3, "#a87b45"); Barrel(k, 6.6, 0.4, 0.9, false); Barrel(k, 6.9, 2.4, 0.75, false); Ballast(k, -1.4, 0.07, 3.4, 1.6, CityKit.Iron); Ballast(k, -3.2, 0.07, 3.8, 1.2, CityKit.Iron); Crate(k, 1.1, 0.07, -1.9, 0.9, 14); k.Box(CityKit.Stone, 7, 0, -4.7, 7.8, 0.6, -3.9, "d"); LampPost(k, 7.4, 0, -4.3);
        Put(k, 5.0, 0, 3.8, 180, delegate { k.Box("WoodLight", -1.9, 1.5, -0.5, 1.9, 1.7, 0.5); foreach (double u in new double[] { -1.5, 1.5 }) k.Box(CityKit.Wood, u - 0.12, 0, -0.45, u + 0.12, 1.5, 0.45, "td"); });
    }

    // 16 x 10: sealed freight under nets, the scale it was weighed on, the desk where it is counted.
    static void SetCargo(CityKit k)
    {
        Inlay(k, "StonePaving", 8, 5); Netted(k, -5.0, -2.2, 1.25); Netted(k, 1.2, -2.8, 1.05); Crate(k, -6.4, 0.07, 2.4, 1.0, 8); Crate(k, -4.2, 0.07, 2.8, 0.8, -16);
        Put(k, 5.4, 0, -2.2, -25, delegate { k.Box(CityKit.Iron, -1.7, 0, -1.3, 1.7, 0.5, 1.5); k.Box("CheckerPlate", -1.55, 0.5, -0.8, 1.55, 0.6, 1.4, "d"); k.Box(CityKit.Petrol, -0.35, 0.5, -1.3, 0.35, 4.6, -0.8); for (int e = 0; e < 1; e++) { KitFrame f = k.F; k.F = Side(f, 0, 5.2, -0.75, 0); k.Colour(Linen); k.Ring(CityKit.Brass, 0, 0, 0.85, 1.05, -0.35, 0.1, 0, 360, 20, 1); k.Disc(CityKit.Paint, 0, 0, 0.02, 0.88, 20); for (int i = 0; i < 9; i++) { double g = (210 - i * 30) * Math.PI / 180; k.Bar(CityKit.Iron, V(Math.Cos(g) * 0.66, Math.Sin(g) * 0.66, 0.05), V(Math.Cos(g) * 0.8, Math.Sin(g) * 0.8, 0.05), 0.04); } k.Bar(CityKit.Copper, V(-0.1, -0.1, 0.08), V(0.45, 0.42, 0.08), 0.05); k.F = Side(f, 0, 5.2, -1.1, 180); k.Disc(CityKit.Brass, 0, 0, 0, 1.05, 20); k.F = f; } Crate(k, 5.4, 0.6, -2.0, 0.85, -20); });
        Put(k, 3.6, 0, 2.2, 160, delegate { Timber(k, -1.8, 1.8, -0.9, 0.9, 3.0, 0.2); Little(k, delegate { k.Colour(Paper); k.Box(CityKit.Paint, -1.0, 3.0, -0.45, 0.2, 3.12, 0.45, "d"); k.Colour("#5a3520"); k.Bar(CityKit.Paint, V(-0.4, 3.13, -0.45), V(-0.4, 3.13, 0.45), 0.03); k.Colour(Hide); k.Tube(CityKit.Paint, V(0.8, 3.0, -0.3), V(0.8, 3.5, -0.3), 0.14, 0.1, 8, true); k.Ball(CityKit.Brass, 0.8, 3.6, -0.3, 0.12, 0.12, 0.12, 7, 5); }); k.Bar(CityKit.Petrol, V(1.4, 3.0, 0.6), V(1.4, 4.2, 0.6), 0.07); k.Tube(CityKit.Petrol, V(1.4, 4.1, 0.6), V(1.4, 4.5, 0.6), 0.4, 0.15, 10, false); k.Ball("LampLit", 1.4, 4.12, 0.6, 0.15, 0.15, 0.15, 7, 5); });
        Barrel(k, 7.0, 1.4, 0.85, false); Barrel(k, 6.7, 3.2, 0.75, false); Ballast(k, -1.6, 0.07, 3.6, 1.5, CityKit.Iron); Ballast(k, 0.1, 0.07, 3.9, 1.1, CityKit.Iron); RopeCoil(k, -1.6, 0.07, 1.0, 0.8, 3, "#b98f56"); LampPost(k, 7.3, 0, -4.4);
    }

    // 16 x 9, Hanging Gardens: the potting bench, shelves of seedlings, a glass frame, cans, a barrow of earth.
    static void SetNursery(CityKit k)
    {
        Inlay(k, "StonePaving", 8, 4.5);
        Put(k, -3.6, 0, -2.8, 0, delegate { Timber(k, -3.6, 3.6, -1.1, 1.1, 2.8, 0.25); k.Box("WoodLight", -3.6, 2.8, -1.1, 3.6, 4.2, -0.95, "b"); k.Box(CityKit.Wood, -3.6, 4.2, -1.15, 3.6, 4.35, -0.4); k.Box(CityKit.Wood, -3.4, 0.9, -0.9, 3.4, 1.05, 0.9); for (int i = 0; i < 6; i++) Put(k, -3 + i * 1.2, 4.35, -0.75, 0, delegate { ClayPot(k, 0, 0, 0.32, i % 3 == 1 ? "grass" : Flowers[i % Flowers.Length]); }); for (int i = 0; i < 4; i++) Put(k, -2.8 + i * 1.5, 2.8, 0.2, 0, delegate { ClayPot(k, 0, 0, 0.42, i == 2 ? null : Bluish[i % 4]); }); for (int i = 0; i < 5; i++) Put(k, -2.8 + i * 1.35, 1.05, 0.1, 0, delegate { k.Colour("#b06a45"); k.Tube(CityKit.Paint, V(0, 0, 0), V(0, 0.75, 0), 0.32, 0.45, 9, false); k.Tube(CityKit.Paint, V(0, 0.6, 0), V(0, 0.95, 0), 0.34, 0.47, 9, false); }); });
        Put(k, 4.4, 0, -2.6, 0, delegate // the frame of glass over seedlings
        {
            k.Box("BrickCream", -3, 0, -1.5, 3, 1.3, 1.5, "dt"); k.Box(CityKit.Stone, -3.15, 1.3, -1.65, 3.15, 1.5, 1.65, "d"); k.Colour(Soil); k.Box(CityKit.Paint, -2.8, 1.5, -1.3, 2.8, 1.55, 1.3, "d"); for (int i = 0; i < 12; i++) k.Grass(-2.5 + (i % 6) * 1.0, 1.52, -0.7 + (i / 6) * 1.4, 0.75, CityKit.Fresh); k.Face("Glass", V(-3, 1.6, 1.5), V(3, 1.6, 1.5), V(3, 3.6, -1.4), V(-3, 3.6, -1.4)); for (int i = 0; i <= 4; i++) k.Bar(CityKit.Petrol, V(-3 + i * 1.5, 1.6, 1.5), V(-3 + i * 1.5, 3.6, -1.4), 0.12); k.Bar(CityKit.Petrol, V(-3, 3.6, -1.4), V(3, 3.6, -1.4), 0.14); k.Bar(CityKit.Petrol, V(-3, 1.6, 1.5), V(3, 1.6, 1.5), 0.14); foreach (double u in new double[] { -3, 3 }) k.Bar(CityKit.Petrol, V(u, 1.5, -1.4), V(u, 3.6, -1.4), 0.12);
        });
        foreach (double[] c in new double[][] { V(1.0, 0, -0.9), V(-7.0, 0, 1.4) }) Put(k, c[0], 0.07, c[2], c[0] > 0 ? 30 : -50, delegate { k.Tube(CityKit.Copper, V(0, 0, 0), V(0, 0.95, 0), 0.42, 0.38, 12, true); k.Bar(CityKit.Copper, V(0.35, 0.3, 0), V(1.0, 1.05, 0), 0.12); k.Tube(CityKit.Brass, V(0.95, 1.0, 0), V(1.12, 1.18, 0), 0.08, 0.2, 9, true); double[] l = V(-0.38, 0.2, 0); foreach (double[] n in new double[][] { V(-0.8, 0.7, 0), V(-0.6, 1.3, 0), V(0, 1.4, 0), V(0.25, 0.95, 0) }) { k.Bar(CityKit.Brass, l, n, 0.07); l = n; } });
        Put(k, 1.6, 0, 2.2, 15, delegate { double[] a = V(-1.2, 0.9, -0.7), b = V(1.0, 0.9, -0.6), c = V(1.5, 1.9, -0.95), d = V(-1.4, 1.9, -1.0); k.Face(CityKit.Petrol, b, a, d, c); k.Face(CityKit.Petrol, V(a[0], a[1], 0.7), V(b[0], b[1], 0.6), V(c[0], c[1], 0.95), V(d[0], d[1], 1.0)); k.Face(CityKit.Petrol, V(b[0], b[1], 0.6), b, c, V(c[0], c[1], 0.95)); k.Face(CityKit.Petrol, a, V(a[0], a[1], 0.7), V(d[0], d[1], 1.0), d); k.Colour(Soil); k.Ball(CityKit.Paint, 0, 1.8, 0, 1.2, 0.45, 0.8, 9, 6); k.Grass(0.2, 2.1, 0.1, 0.9, CityKit.Fresh); foreach (double w in new double[] { -0.6, 0.6 }) { k.Bar(CityKit.Wood, V(1.6, 0.8, w * 0.6), V(-3.0, 1.9, w * 1.15), 0.13); k.Bar(CityKit.Iron, V(-1.0, 1.0, w), V(-1.2, 0, w), 0.1); } k.Tube(CityKit.Wood, V(1.9, 0.62, -0.12), V(1.9, 0.62, 0.12), 0.6, 0.6, 14, true); });
        Trough(k, -7.7, -5.9, 2.6, 4.2, 1.3, 5); ClayPot(k, -3.9, 2.7, 0.9, Bluish[1]); ClayPot(k, -2.2, 3.4, 0.65, "grass"); ClayPot(k, -3.0, 1.2, 0.55, Flowers[0]); ClayPot(k, 6.6, 2.0, 0.95, null); ClayPot(k, 5.0, 3.2, 0.7, Bluish[3]); ClayPot(k, 7.0, 3.7, 0.6, Flowers[3 % Flowers.Length]);
        k.Colour("#6b7f55"); double[][] hose = new double[22][]; for (int i = 0; i < 22; i++) { double g = i * 0.62, r = 0.9 - i * 0.012; hose[i] = V(-0.6 + Math.Cos(g) * r, 0.14 + i * 0.012, 3.4 + Math.Sin(g) * r); } k.Sweep(CityKit.Paint, hose, V(0, 1, 0), 0.07, 0.07, 5, false);
    }

    // 18 x 14, Sky Capital: clipped hedges in a pattern, gravel, four cones, urns, a small counterweight in the middle.
    static void SetParterre(CityKit k)
    {
        k.Box(CityKit.Stone, -9, 0, -7, 9, 0.12, 7, "d"); k.Colour("#d6c7a6"); k.Box(CityKit.Paint, -8.6, 0.12, -6.6, 8.6, 0.14, 6.6, "dlrfb");
        Action<double, double, double, double> hedge = delegate(double x0, double z0, double x1, double z1) { k.Colour("#3d5c33"); k.Box(CityKit.Paint, x0, 0.12, z0, x1, 1.35, z1, "d"); double w = x1 - x0, d = z1 - z0; int n = Math.Max(1, (int)Math.Round(Math.Max(w, d) / 0.95)); for (int i = 0; i < n; i++) { double t = (i + 0.5) / n, x = w > d ? x0 + w * t : (x0 + x1) / 2, z = w > d ? (z0 + z1) / 2 : z0 + d * t; k.Crown(x, 0.95, z, w > d ? 0.55 : w / 2 + 0.1, 0.55, w > d ? d / 2 + 0.1 : 0.55, 7, 0.55, CityKit.Deep, 0); } };
        foreach (double sx in new double[] { -1, 1 }) foreach (double sz in new double[] { -1, 1 })
            {
                double ax = sx * 8.2, bx = sx * 1.7, az = sz * 6.2, bz = sz * 1.5; hedge(Math.Min(ax, bx), Math.Min(az, az - sz * 0.8), Math.Max(ax, bx), Math.Max(az, az - sz * 0.8)); hedge(Math.Min(ax, ax - sx * 0.8), Math.Min(az - sz * 0.8, bz), Math.Max(ax, ax - sx * 0.8), Math.Max(az - sz * 0.8, bz)); hedge(Math.Min(sx * 4.4, sx * 7.4), Math.Min(bz, bz + sz * 0.8), Math.Max(sx * 4.4, sx * 7.4), Math.Max(bz, bz + sz * 0.8));
                k.Colour(Soil); k.Box(CityKit.Paint, Math.Min(sx * 2.0, sx * 7.3), 0.12, Math.Min(sz * 2.4, sz * 5.3), Math.Max(sx * 2.0, sx * 7.3), 0.2, Math.Max(sz * 2.4, sz * 5.3), "d"); Sow(k, Math.Min(sx * 2.6, sx * 6.8), Math.Max(sx * 2.6, sx * 6.8), Math.Min(sz * 2.9, sz * 4.8), Math.Max(sz * 2.9, sz * 4.8), 0.2, (int)(sx + sz * 2 + 5), 0.95);
                k.Colour("#35532f"); k.Tube(CityKit.Paint, V(sx * 4.7, 0.2, sz * 3.9), V(sx * 4.7, 5.6, sz * 3.9), 1.1, 0.12, 10, false); for (int i = 0; i < 4; i++) k.Crown(sx * 4.7, 0.9 + i * 1.3, sz * 3.9, 1.12 - i * 0.26, 0.75, 1.12 - i * 0.26, 12 - i * 2, 0.62, CityKit.Deep, 0);
            }
        k.Tube(CityKit.Stone, V(0, 0.12, 0), V(0, 0.6, 0), 1.9, 1.9, 8, true); k.Tube("Ashlar", V(0, 0.6, 0), V(0, 2.6, 0), 1.2, 1.05, 8, true); k.Tube(CityKit.Stone, V(0, 2.6, 0), V(0, 2.9, 0), 1.35, 1.35, 8, true); k.Tube(CityKit.Brass, V(0, 2.9, 0), V(0, 3.4, 0), 0.3, 0.22, 9, false); Armillary(k, 0, 5.2, 0, 1.75);
    }

    // 15 x 9, Sky Capital: a long table under the sky, books that a brass weight keeps on it, a globe, a trolley of returns.
    static void SetReading(CityKit k)
    {
        Inlay(k, "MarblePaving", 7.5, 4.5);
        Put(k, 0, 0, -0.6, 0, delegate { k.Box("WoodDark", -3.6, 2.4, -1.2, 3.6, 2.7, 1.2); k.Colour("#2f5a4c"); k.Box(CityKit.Paint, -3.2, 2.7, -0.85, 3.2, 2.72, 0.85, "d"); foreach (double u in new double[] { -2.9, 2.9 }) { k.Box("WoodDark", u - 0.35, 0.3, -0.35, u + 0.35, 2.4, 0.35, "td"); k.Box("WoodDark", u - 0.45, 0.07, -1.0, u + 0.45, 0.35, 1.0); } k.Box("WoodDark", -2.6, 0.9, -0.12, 2.6, 1.15, 0.12); foreach (double u in new double[] { -1.6, 1.6 }) { k.Tube(CityKit.Brass, V(u, 2.72, 0), V(u, 2.8, 0), 0.3, 0.26, 10, true); k.Bar(CityKit.Brass, V(u, 2.8, 0), V(u, 3.9, 0), 0.08); k.Colour("#2f7a5a"); k.Tube(CityKit.Paint, V(u - 0.65, 4.0, 0), V(u + 0.65, 4.0, 0), 0.24, 0.24, 10, true); k.Box("LampLit", u - 0.5, 3.74, -0.12, u + 0.5, 3.78, 0.12); } Little(k, delegate { k.Colour(Paper); foreach (double u in new double[] { -2.4, 0.2, 2.5 }) { k.Face(CityKit.Paint, V(u - 0.55, 2.78, 0.75), V(u, 2.74, 0.75), V(u, 2.74, 0.05), V(u - 0.55, 2.78, 0.05)); k.Face(CityKit.Paint, V(u, 2.74, 0.75), V(u + 0.55, 2.78, 0.75), V(u + 0.55, 2.78, 0.05), V(u, 2.74, 0.05)); Ballast(k, u + 0.4, 2.78, 0.2, 0.24, CityKit.Brass); } }); Books(k, -0.9, 0.7, 2.72, -0.5); });
        foreach (double u in new double[] { -2.4, 0.1, 2.5 }) Chair(k, u, 1.6, 180); foreach (double u in new double[] { -1.4, 1.4 }) Chair(k, u, -2.7, 0);
        Put(k, 5.6, 0, -2.4, 0, delegate { k.Tube("WoodDark", V(0, 0.07, 0), V(0, 0.35, 0), 0.9, 0.8, 12, true); k.Tube("WoodDark", V(0, 0.35, 0), V(0, 1.7, 0), 0.22, 0.18, 9, false); k.Colour("#cfd9cf"); k.Ball(CityKit.Paint, 0, 3.1, 0, 1.1, 1.1, 1.1, 16, 11); Little(k, delegate { for (int i = 0; i < 9; i++) { k.Colour(i % 2 == 0 ? "#b98f56" : "#6f8f62"); double a = i * 2.4, h = -0.6 + i * 0.15, r = Math.Sqrt(1 - h * h); k.Ball(CityKit.Paint, Math.Cos(a) * r * 0.98, 3.1 + h * 1.05, Math.Sin(a) * r * 0.98, 0.3, 0.2, 0.3, 7, 5); } }); for (int e = 0; e < 2; e++) Put(k, 0, 3.1, 0, 30 + e * 180, delegate { k.Ring(CityKit.Brass, 0, 0, 1.22, 1.36, -0.07, 0.07, 0, 360, 24, 1); }); k.Tube(CityKit.Brass, V(0, 1.65, 0), V(0, 1.85, 0), 0.16, 0.16, 8, true); });
        Put(k, -5.6, 0, -2.6, 20, delegate { foreach (double y in new double[] { 0.7, 2.1, 3.5 }) k.Box("WoodDark", -1.5, y, -0.55, 1.5, y + 0.14, 0.55); foreach (double u in new double[] { -1.5, 1.4 }) k.Box("WoodDark", u, 0.45, -0.55, u + 0.1, 4.3, 0.55); Books(k, -1.3, 1.1, 0.84, 0); Books(k, -1.3, 0.4, 2.24, 0); Books(k, -0.7, 1.25, 3.64, 0); Ballast(k, 0.8, 2.24, 0, 0.45, CityKit.Brass); foreach (double u in new double[] { -1.2, 1.2 }) foreach (double w in new double[] { -0.4, 0.4 }) Put(k, u, 0.25, w, 0, delegate { k.Tube(CityKit.Brass, V(0, 0, -0.06), V(0, 0, 0.06), 0.25, 0.25, 9, true); }); });
        Parasol(k, -4.9, 2.4, 2.4, 6.4, Linen, "#d9c79c"); Bistro(k, -4.9, 2.4, 1.0, null, false); Chair(k, -6.4, 2.6, 95); Trough(k, 4.6, 7.2, 2.6, 4.2, 1.5, 6); ClayPot(k, 7.0, 0.2, 0.7, Bluish[0]); LampPost(k, -7.0, 0, -4.1); LampPost(k, 7.0, 0, -4.1);
    }

    // 16 x 9, Upper District: kites dry on a line between masts; the drum of the line, frames, a basket, spools of tail.
    static void SetKites(CityKit k)
    {
        Inlay(k, "StonePaving", 8, 4.5); foreach (double x in new double[] { -7.2, 7.2 }) { k.Box(CityKit.Stone, x - 0.6, 0, -4, x + 0.6, 0.9, -2.8, "d"); k.Tube(CityKit.Wood, V(x, 0.9, -3.4), V(x, 12, -3.4), 0.24, 0.15, 8, false); k.Tube(CityKit.Brass, V(x, 11.6, -3.4), V(x, 11.8, -3.4), 0.3, 0.3, 9, true); k.Bar(CityKit.Iron, V(x, 11.4, -3.4), V(x + Math.Sign(x) * 0.6, 0.6, -1.6), 0.05); }
        for (int j = 0; j < 2; j++) { double y = 11.2 - j * 4.6; k.Bar(CityKit.Iron, V(-7.2, y, -3.4), V(7.2, y, -3.4), 0.06); for (int i = 0; i < 4; i++) { double x = -5.1 + i * 3.4 + j * 0.4, s = 1.15 + ((i + j) % 2) * 0.25, t = (i % 2 == 0 ? 0.14 : -0.12); string a = new string[] { WineCloth, TealCloth, "#caa24e", "#4a5f80" }[(i + j * 2) % 4]; double[] top = V(x, y - 0.1, -3.3), left = V(x - s, y - 1.5, -3.25 + t), right = V(x + s, y - 1.5, -3.25 - t), foot = V(x, y - 3.6 * s * 0.75, -3.2), mid = V(x, y - 1.5, -3.05); k.Colour(a); k.Face(CityKit.Paint, top, left, mid); k.Face(CityKit.Paint, mid, right, top); k.Colour(Linen); k.Face(CityKit.Paint, left, foot, mid); k.Colour(a); k.Dim(0.85); k.Face(CityKit.Paint, mid, foot, right); k.Colour(Linen); k.Dim(0.8); k.Face(CityKit.Paint, top, right, foot, left); k.Bar(CityKit.Wood, left, right, 0.06); k.Bar(CityKit.Wood, top, foot, 0.06); Little(k, delegate { double[] l = foot; for (int q = 1; q <= 3; q++) { double[] n = V(foot[0] + Math.Sin(q * 1.4) * 0.25, foot[1] - q * 0.35, foot[2] + 0.1 * q); k.Bar(CityKit.Iron, l, n, 0.03); k.Colour(q % 2 == 0 ? Linen : a); k.Face(CityKit.Paint, V(n[0] - 0.2, n[1] + 0.09, n[2]), V(n[0] - 0.2, n[1] - 0.09, n[2]), V(n[0] + 0.2, n[1] + 0.09, n[2])); k.Face(CityKit.Paint, V(n[0] + 0.2, n[1] + 0.09, n[2]), V(n[0] - 0.2, n[1] - 0.09, n[2]), V(n[0] - 0.2, n[1] + 0.09, n[2])); l = n; } }); } }
        Put(k, -3.2, 0, 1.2, -15, delegate { foreach (double u in new double[] { -1.5, 1.5 }) { k.Bar(CityKit.Petrol, V(u, 0, -1.1), V(u, 2.4, 0), 0.24); k.Bar(CityKit.Petrol, V(u, 0, 1.1), V(u, 2.4, 0), 0.24); } k.Tube(CityKit.Wood, V(-1.3, 2.4, 0), V(1.3, 2.4, 0), 0.7, 0.7, 14, true); k.Colour("#d8c08a"); k.Tube(CityKit.Paint, V(-1.0, 2.4, 0), V(1.0, 2.4, 0), 1.0, 1.0, 14, false); foreach (double u in new double[] { -1.15, 1.05 }) k.Tube(CityKit.Brass, V(u, 2.4, 0), V(u + 0.1, 2.4, 0), 1.3, 1.3, 16, true); k.Bar(CityKit.Iron, V(1.6, 2.4, 0), V(1.9, 2.4, 0), 0.12); k.Bar(CityKit.Iron, V(1.9, 2.4, 0), V(1.9, 1.6, 0.4), 0.12); });
        Put(k, 3.4, 0, 0.6, 0, delegate { Timber(k, -2.6, 2.6, -1, 1, 2.7, 0.2); Little(k, delegate { k.Colour("#caa24e"); k.Face(CityKit.Paint, V(-2.0, 2.72, 0.1), V(-0.4, 2.72, 0.75), V(1.2, 2.72, 0.1), V(-0.4, 2.72, -0.6)); k.Bar(CityKit.Wood, V(-2.0, 2.75, 0.1), V(1.2, 2.75, 0.1), 0.06); k.Bar(CityKit.Wood, V(-0.4, 2.75, 0.75), V(-0.4, 2.75, -0.6), 0.06); foreach (double u in new double[] { 1.6, 2.1 }) { k.Colour(u < 2 ? WineCloth : TealCloth); k.Tube(CityKit.Paint, V(u, 2.7, -0.3), V(u, 3.2, -0.3), 0.2, 0.2, 9, true); } Ballast(k, -1.5, 2.7, 0.55, 0.3, CityKit.Brass); }); });
        Put(k, 6.4, 0, 2.6, 0, delegate { k.Colour("#a9824e"); k.Lathe(CityKit.Paint, V(0, 0.07, 0), V(0, 1, 0), 12, new double[] { 0.75, 0 }, new double[] { 1.05, 1.4 }, new double[] { 0.95, 1.4 }, new double[] { 0.7, 0.2 }); for (int i = 0; i < 6; i++) { double g = i; k.Bar(CityKit.Wood, V(Math.Cos(g) * 0.3, 0.3, Math.Sin(g) * 0.3), V(Math.Cos(g) * 0.75, 3.2 + (i % 3) * 0.4, Math.Sin(g) * 0.75), 0.07); } }); Crate(k, -6.6, 0.07, 1.6, 0.9, 12); RopeCoil(k, 0.3, 0.07, 3.2, 0.7, 3, "#d8c08a"); ClayPot(k, 7.1, -0.6, 0.65, Bluish[2]); ClayPot(k, -7.0, 3.6, 0.7, "grass"); Bench(k, -2.6, 3.6, 0);
    }

    // 16 x 8, Old Uptown: a platform that waits for its train: a canopy of iron and glass, benches, luggage, the board of departures.
    static void SetPlatform(CityKit k)
    {
        Inlay(k, "StonePaving", 8, 4); foreach (double x in new double[] { -5, 5 }) { k.Box(CityKit.Stone, x - 0.6, 0, -2.6, x + 0.6, 0.9, -1.4, "d"); k.Tube(CityKit.Petrol, V(x, 0.9, -2), V(x, 8.6, -2), 0.26, 0.2, 10, false); foreach (double y in new double[] { 1.1, 6.9 }) k.Tube(CityKit.Brass, V(x, y, -2), V(x, y + 0.22, -2), 0.38, 0.38, 10, true); foreach (double s in new double[] { -1, 1 }) { double[][] p = new double[7][]; for (int i = 0; i < 7; i++) { double g = i * Math.PI / 12; p[i] = V(x, 8.8 - 2.4 * (1 - Math.Sin(g)), -2 + s * 2.6 * (1 - Math.Cos(g))); } k.Sweep(CityKit.Petrol, p, V(1, 0, 0), 0.1, 0.12, 6, false); } }
        k.Box(CityKit.Petrol, -7.6, 8.6, -4.6, 7.6, 8.95, -4.35); k.Box(CityKit.Petrol, -7.6, 8.6, 0.6, 7.6, 8.95, 0.85); k.Box(CityKit.Petrol, -7.6, 9.6, -2.12, 7.6, 9.9, -1.88); for (int i = 0; i <= 8; i++) { double u = -7.6 + i * 1.9; k.Bar(CityKit.Petrol, V(u, 8.8, -4.5), V(u, 9.75, -2), 0.12); k.Bar(CityKit.Petrol, V(u, 8.8, 0.7), V(u, 9.75, -2), 0.12); } foreach (double s in new double[] { -1, 1 }) { double z = s < 0 ? -4.5 : 0.7; double[] a = V(-7.6, 8.9, z), b = V(7.6, 8.9, z), c = V(7.6, 9.85, -2), d = V(-7.6, 9.85, -2); if (s > 0) { k.Face("Glass", a, b, c, d); } else k.Face("Glass", b, a, d, c); }
        for (int i = 0; i < 20; i++) { double u = -7.6 + i * 0.76; k.Face("WoodLight", V(u + 0.04, 8.0, 0.9), V(u + 0.72, 8.0, 0.9), V(u + 0.72, 8.62, 0.9), V(u + 0.04, 8.62, 0.9)); k.Face("WoodLight", V(u + 0.72, 8.62, 0.88), V(u + 0.72, 8.0, 0.88), V(u + 0.04, 8.0, 0.88), V(u + 0.04, 8.62, 0.88)); } foreach (double u in new double[] { -2.6, 2.6 }) k.Lantern(u, 8.6, -0.4, 0.3, 0.8);
        Bench(k, -2.4, -2.4, 0); Bench(k, 2.2, -2.4, 0); Put(k, 0, 0, -4.1, 0, delegate { k.Box(CityKit.Petrol, -2.6, 4.4, -0.2, 2.6, 7.4, 0.15); k.Box(CityKit.Brass, -2.75, 7.35, -0.25, 2.75, 7.6, 0.2); k.Box(CityKit.Brass, -2.75, 4.2, -0.25, 2.75, 4.42, 0.2); foreach (double u in new double[] { -2.5, 2.3 }) k.Box(CityKit.Petrol, u, 0, -0.15, u + 0.2, 4.2, 0.1, "d"); Little(k, delegate { for (int j = 0; j < 5; j++) { k.Colour("#1f2927"); k.Box(CityKit.Paint, -2.4, 6.75 - j * 0.52, 0.15, 2.4, 7.18 - j * 0.52, 0.2, "b"); k.Colour(j == 0 ? "#f0c66a" : Linen); for (int i = 0; i < 4; i++) { double u = -2.2 + i * 1.2, l = 0.5 + ((i * 3 + j * 5) % 4) * 0.13; k.Box(CityKit.Paint, u, 6.87 - j * 0.52, 0.2, u + l, 7.03 - j * 0.52, 0.215, "b"); } } }); });
        Put(k, 5.9, 0, 1.5, -20, delegate { k.Box("WoodLight", -1.7, 1.0, -0.9, 1.7, 1.2, 0.9); foreach (double u in new double[] { -1.1, 1.1 }) foreach (double w in new double[] { -0.75, 0.75 }) Put(k, u, 0.5, w, 0, delegate { k.Tube(CityKit.Iron, V(0, 0, -0.1), V(0, 0, 0.1), 0.48, 0.48, 11, true); }); k.Bar(CityKit.Brass, V(-1.7, 1.2, -0.8), V(-1.9, 3.8, -0.8), 0.1); k.Bar(CityKit.Brass, V(-1.7, 1.2, 0.8), V(-1.9, 3.8, 0.8), 0.1); k.Bar(CityKit.Brass, V(-1.9, 3.8, -0.8), V(-1.9, 3.8, 0.8), 0.1); string[] bag = { Hide, "#5a2f2c", "#3a5a58" }; double[][] at = { V(-0.7, 1.2, 0), V(0.8, 1.2, 0.1), V(-0.2, 2.35, 0) }; for (int i = 0; i < 3; i++) { k.Colour(bag[i]); double w = 0.78 - i * 0.06, h = 1.1 - i * 0.15; k.Box(CityKit.Paint, at[i][0] - w, at[i][1], -0.55, at[i][0] + w, at[i][1] + h, 0.6, "d"); foreach (double u in new double[] { -0.45, 0.45 }) k.Box(CityKit.Brass, at[i][0] + u - 0.06, at[i][1], -0.58, at[i][0] + u + 0.06, at[i][1] + h + 0.03, 0.63, "d"); k.Bar(CityKit.Iron, V(at[i][0] - 0.25, at[i][1] + h + 0.16, 0.05), V(at[i][0] + 0.25, at[i][1] + h + 0.16, 0.05), 0.08); } });
        ClayPot(k, -7.1, 2.9, 0.8, Bluish[0]); ClayPot(k, 7.2, -3.4, 0.7, Bluish[2]); PostBox(k, -5.4, 0.07, 1.4, 0.9, 1.0, 0.7, 12); PostBox(k, -5.3, 1.07, 1.4, 0.55, 0.6, 0.5, -15); k.Tube(CityKit.Brass, V(-7.2, 0.07, -0.4), V(-7.2, 1.2, -0.4), 0.45, 0.55, 12, false);
    }
}

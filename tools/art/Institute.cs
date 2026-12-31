// Institute: the Gravity Institute (GT-DPLAY10, opened for this): a round white atrium under a dome of glass, open to the clouds
// through pointed arches on its north side; the suspended body with its rings; galleries with warm strips of light, brass
// rails and hanging plants; a gallery that hangs head down from the dome, floor of whoever is up there while the town is
// turned over; a round tower for the vertical trial and a cube whose six faces are all floors for the trial of vectors.
// Where things are is said once (InstituteShape): the plan takes its solids from there and the drawing its walls.
// Local axes: x east, z south (the portal), y up; origin in the middle of the foot. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static class InstituteShape
{
    public const double Z = 14, R = 64, High = 72, DomeHigh = 46, Eye = 10, Thick = 3; public const int Sides = 24; // the atrium
    public const double L1 = 20, L2 = 44, In1 = 47, Ramp0 = 36, Ramp1 = 46, Sky = 64, SkyIn = 20, SkyOut = 36, OrbY = 41, OrbR = 9.5;
    public const double TX = 66, TZ = -52, TR = 27, THigh = 88, Cube = 23; // the tower at (-TX, TZ), the cube at (TX, TZ) turned by 45 degrees
    public static double Turn(int i) { return i * 360.0 / Sides; }
    public static string Side(int i) { i = ((i % Sides) + Sides) % Sides; int j = i > 12 ? Sides - i : i; return j == 0 ? "gate" : j == 1 ? "door" : j == 9 ? "pass" : j == 12 ? "terrace" : j >= 8 ? "glass" : j == 3 || j == 5 || j == 7 ? "niche" : "wall"; }
    // A point of the dome: t from 0 at the wall to 1 at the lantern.
    public static double[] Dome(double t) { double a = t * Math.Acos(Eye / R); return new double[] { R * Math.Cos(a), High + DomeHigh * Math.Sin(a) }; }
    // the shelves of the vertical trial: angle in the tower, from and to; inner and outer radius; the height of its top; thickness
    public static readonly double[][] Shelves = { new double[] { 20, 95, 11, 26, 9, 1.6 }, new double[] { 120, 190, 11, 26, 18, 1.6 }, new double[] { 205, 400, 6, 26, 47, 2.2 }, new double[] { 60, 130, 11, 26, 56, 1.6 }, new double[] { 150, 330, 9, 26, 68, 2 } };
    // the pads of the trial of vectors: which face (0 floor, 1 ceiling, 2 -x, 3 +x, 4 -z, 5 +z), middle on it (a, b), half size
    public static readonly double[][] Pads = { new double[] { 0, 0, 15, 6, 5 }, new double[] { 3, -4, 6, 7, 6 }, new double[] { 1, 8, 0, 7, 7 }, new double[] { 2, 4, -8, 7, 6 }, new double[] { 4, 0, 2, 7, 7 }, new double[] { 0, 8, -12, 6, 6 } };
}

public partial class WardPlan
{
    static double[] Polar(double g, double r) { double a = g * Math.PI / 180; return new double[] { Math.Sin(a) * r, InstituteShape.Z + Math.Cos(a) * r }; }
    WardPiece Fit(string kind, string name, double x, double y, double z, double turn, double hx, double hy, double hz, Dictionary<string, object> o) { if (o == null) o = new Dictionary<string, object>(); o["isle"] = "True"; return Lay(kind, name, At(x, y, z, turn), hx, hy, hz, 0, o); }
    // A curved floor between two angles as straight boxes; y may climb. cx, cz: the middle of its circle.
    void Bent(string kind, string name, double cx, double cz, double g0, double g1, double r0, double r1, double y0, double y1, double thick, double step, Dictionary<string, object> o)
    {
        int n = Math.Max(1, (int)Math.Round(Math.Abs(g1 - g0) / step)); double mid = (r0 + r1) / 2, d = (g1 - g0) / n, half = r1 * Math.Tan(Math.Abs(d) / 2 * Math.PI / 180) + 0.1; for (int i = 0; i < n; i++)
        {
            double g = (g0 + d * (i + 0.5)) * Math.PI / 180, ya = y0 + (y1 - y0) * i / n, yb = y0 + (y1 - y0) * (i + 1) / n, climb = (yb - ya) * Math.Sign(d); Dictionary<string, object> q = o == null ? new Dictionary<string, object>() : new Dictionary<string, object>(o); q["isle"] = "True"; KitFrame flat = At(cx + Math.Sin(g) * mid, (ya + yb) / 2 - thick / 2, cz + Math.Cos(g) * mid, g * 180 / Math.PI);
            if (Math.Abs(climb) < 0.01) { Lay(kind, name, flat, half, thick / 2, (r1 - r0) / 2, 0, q); continue; }
            double run = 2 * mid * Math.Tan(Math.Abs(d) / 2 * Math.PI / 180), l = Math.Sqrt(run * run + climb * climb); double[] along = { flat.R[0] * run / l, climb / l, flat.R[2] * run / l }, up = { -flat.R[0] * climb / l, run / l, -flat.R[2] * climb / l }; Lay("RAMP", name, new KitFrame(flat.O[0], flat.O[1], flat.O[2], up, along), (r1 - r0) / 2, thick / 2, l / 2 + 0.5, climb, q);
        }
    }

    void Academy(double[] at, double turn)
    {
        double R = InstituteShape.R, Z = InstituteShape.Z, H = InstituteShape.High; Here(at[0], at[1], at[2], turn); const int m = 9; double c = 67 * Math.Cos(Math.PI / 2 / m), s = 67 * Math.Sin(Math.PI / 2 / m);
        for (int i = 0; i < m; i++) Fit("FLOOR", "Atrium", 0, -0.5, Z, i * 180.0 / m, s, 0.5, c, Said("rock", "True")); for (int i = 0; i < 5; i++) Fit("FLOOR", "Tower", -InstituteShape.TX, -0.5, InstituteShape.TZ, 45 + i * 36, 29.5 * Math.Sin(Math.PI / 10), 0.5, 29.5 * Math.Cos(Math.PI / 10), Said("rock", "True")); Fit("FLOOR", "Cube", InstituteShape.TX, -0.5, InstituteShape.TZ, 45, 26, 0.5, 26, Said("rock", "True")); Fit("FLOOR", "Forecourt", 1.5, -0.5, 86, 0, 25, 0.5, 11, Said("rock", "True"));
        Fit("FLOOR", "Terrace", 0, -0.5, -58, 0, 17, 0.5, 10, Said("rock", "True")); foreach (double e in new double[] { -1, 1 }) Fit("RAIL", "Terrace", e * 16.8, 1.75, -59.4, 0, 0.2, 1.75, 8, null);
        // the round wall; what is open in it
        for (int i = 0; i < InstituteShape.Sides; i++)
        {
            string side = InstituteShape.Side(i); double g = InstituteShape.Turn(i); double[] p = Polar(g, R + 1.5); double w = 8.9, open = side == "gate" ? 38 : side == "door" ? 24 : side == "pass" ? 15 : side == "terrace" ? 26 : 0, half = side == "gate" ? 6.6 : side == "door" ? 5.2 : side == "pass" ? 4.4 : 5.6; Dictionary<string, object> stone = Said("look", side == "glass" ? "glass" : "wall"); if (open == 0) { Fit("WALL", "Hall", p[0], H / 2, p[1], g, w, H / 2, 1.5, stone); continue; }
            Fit("WALL", "Hall", p[0], (open + H) / 2, p[1], g, w, (H - open) / 2, 1.5, stone); foreach (double e in new double[] { -1, 1 }) { double[] q = { p[0] + Math.Cos(g * Math.PI / 180) * e * (w + half) / 2, p[1] - Math.Sin(g * Math.PI / 180) * e * (w + half) / 2 }; Fit("WALL", "Hall", q[0], open / 2, q[1], g, (w - half) / 2, open / 2, 1.5, Said("look", "wall")); }
        }
        // the dome
        const int tiers = 4; for (int j = 0; j < tiers; j++) for (int i = 0; i < InstituteShape.Sides; i++) { double[] a = InstituteShape.Dome((double)j / tiers), b = InstituteShape.Dome((j + 1.0) / tiers); double g = InstituteShape.Turn(i) * Math.PI / 180, dr = a[0] - b[0], dy = b[1] - a[1], l = Math.Sqrt(dr * dr + dy * dy), rm = (a[0] + b[0]) / 2; KitFrame f = At(Math.Sin(g) * rm, (a[1] + b[1]) / 2, Z + Math.Cos(g) * rm, g * 180 / Math.PI); double[] inwards = { -f.W[0] * dr / l, dy / l, -f.W[2] * dr / l }, up = { f.W[0] * dy / l, dr / l, f.W[2] * dy / l }; Lay("ROOF", "Dome", new KitFrame(f.O[0], f.O[1], f.O[2], up, inwards), a[0] * Math.Tan(Math.PI / InstituteShape.Sides) + 0.2, 0.5, l / 2 + 0.2, 0, Said("look", "arcade", "isle", "True")); }
        Fit("ROOF", "Lantern", 0, H + InstituteShape.DomeHigh + 3, Z, 0, 9, 3, 9, Said("look", "arcade"));
        // porch, and calm air wherever a gallery is overhead
        Fit("ROOF", "Porch", 0, 41.5, 84, 0, 23, 1.5, 11, Said("look", "arcade")); foreach (double e in new double[] { -1, 1 }) foreach (double x in new double[] { 8, 21 }) Fit("BOX", "Column", e * x, 20, 92, 0, 1.6, 20, 1.6, null); Fit("ZONE", "Porch", 0, 19.5, 81, 0, 23, 20.5, 15.5, null);
        Bent("FLOOR", "Gallery", 0, Z, 22.5, 337.5, InstituteShape.In1, R, InstituteShape.L1, InstituteShape.L1, 2, 15, null); Bent("FLOOR", "HighGallery", 0, Z, -52.5, 52.5, InstituteShape.In1, R, InstituteShape.L2, InstituteShape.L2, 2, 15, null); Bent("ZONE", "Gallery", 0, Z, 22.5, 337.5, InstituteShape.In1 + 0.5, R, 17.5, 17.5, 18.5, 15, null); Bent("ZONE", "HighGallery", 0, Z, -22.5, 22.5, InstituteShape.In1 + 0.5, R + 4, 41, 41, 42, 15, null);
        foreach (double e in new double[] { -1, 1 })
        {
            Bent("RAMP", "Rise", 0, Z, e * 36, e * 120, InstituteShape.Ramp0, InstituteShape.Ramp1, 0, InstituteShape.L1, 1.6, 7, null); Bent("FLOOR", "Landing", 0, Z, e * 120, e * 132, InstituteShape.Ramp0, InstituteShape.In1 + 0.4, InstituteShape.L1, InstituteShape.L1, 1.8, 12, null); Bent("RAMP", "Climb", 0, Z, e * 137, e * 52.5, 55, R - 0.6, InstituteShape.L1, InstituteShape.L2, 1.4, 7.05, null);
            foreach (double[] v in new double[][] { new double[] { 36, 120, 36.3, 0, 20 }, new double[] { 120, 132, 36.3, 20, 20 }, new double[] { 22.5, 117, 47.3, 20, 20 }, new double[] { 133, 180, 47.3, 20, 20 }, new double[] { 0, 52.5, 47.3, 44, 44 }, new double[] { 52.5, 130, 55.2, 44, 21.8 } }) Bent("RAIL", "Rail", 0, Z, e * v[0], e * v[1], v[2] - 0.2, v[2] + 0.2, v[3] + 3.4, v[4] + 3.4, 3.4, 7.5, null);
            Fit("RAIL", "Rail", Polar(e * 22.5, 55.5)[0], 21.7, Polar(e * 22.5, 55.5)[1], e * 22.5, 0.2, 1.7, 8.3, null);
        }
        // what hangs: the gallery under the dome, the body
        Bent("FLOOR", "SkyGallery", 0, Z, 0, 360, InstituteShape.SkyIn, InstituteShape.SkyOut, InstituteShape.Sky + 2, InstituteShape.Sky + 2, 2, 24, null); Fit("BOX", "Body", 0, InstituteShape.OrbY, Z, 22.5, 8, 8, 8, Said("look", "body")); Fit("BOX", "Body", 0, InstituteShape.OrbY, Z, 67.5, 8, 8, 8, Said("look", "body"));
        Tower(); CubeSolids(); Module("Institute", 0, 0, 0, 0, null); Module("InstituteHall", 0, 0, 0, 0, null); Module("InstituteWell", 0, 0, 0, 0, null); Module("InstituteCube", 0, 0, 0, 0, null);
        foreach (double e in new double[] { -1, 1 }) { double[] q = Polar(e * 64, 58); Run(new object[] { "checkpoint", e < 0 ? "CP_ATRIUM" : "CP_VECTORS", q[0], 0.1, q[1], 6.0, 6.0 }); } double[] who = Polar(-40, 57); Run(new object[] { "person", "Vesper", "TownsfolkSimple", who[0], 0.0, who[1], 150.0, Said("groups", new object[] { "Person4" }) }); who = Polar(-150, 57); Run(new object[] { "person", "Cadet", "TownsfolkSimple", who[0], 0.0, who[1], 40.0, Said("groups", new object[] { "Person2" }) }); who = Polar(150, 57); Run(new object[] { "person", "Instructor", "TownsfolkSimple", who[0], 0.0, who[1], -40.0, Said("groups", new object[] { "Person1" }) });
        foreach (double g in new double[] { 0, 60, 120, 180, 240, 300 }) { double[] q = Polar(g, 52); Run(new object[] { "light", q[0], 14.0, q[1], 40.0, 0.7 }); } Run(new object[] { "light", 0.0, InstituteShape.OrbY - 12, Z, 60.0, 1.2 });
        foreach (double g in new double[] { 30, 90, 150, 210, 270, 330 }) { double[] q = Polar(g, 24); Here(at[0], at[1], at[2], turn); Ring(q[0], 0, q[1]); }
    }
    void Tower()
    {
        double x = -InstituteShape.TX, z = InstituteShape.TZ, r = InstituteShape.TR, h = InstituteShape.THigh; for (int i = 0; i < 16; i++) { double g = 45 + i * 22.5, a = g * Math.PI / 180, w = (r + 2) * Math.Tan(Math.PI / 16) + 0.1, low = i == 0 ? 15 : 0; Fit("WALL", "Tower", x + Math.Sin(a) * (r + 1), (low + h) / 2, z + Math.Cos(a) * (r + 1), g, w, (h - low) / 2, 1, Said("look", "wall")); }
        for (int i = 0; i < 5; i++) Fit("ROOF", "Tower", x, h + 1, z, i * 36, 29 * Math.Sin(Math.PI / 10), 1, 29 * Math.Cos(Math.PI / 10), Said("look", "arcade")); foreach (double[] s in InstituteShape.Shelves) Bent("FLOOR", "Shelf", x, z, s[0] + 45, s[1] + 45, s[2], s[3] + 0.5, s[4], s[4], s[5], 18, null);
    }
    void CubeSolids()
    {
        double x = InstituteShape.TX, z = InstituteShape.TZ, h = InstituteShape.Cube, side = 2 * h; for (int i = 0; i < 4; i++) { double g = -45 + i * 90, a = g * Math.PI / 180, low = i == 0 ? 15 : 0, px = x + Math.Sin(a) * (h + 1), pz = z + Math.Cos(a) * (h + 1); if (i > 0) { Fit("WALL", "Cube", px, side / 2, pz, g, h + 2, side / 2, 1, Said("look", "wall")); continue; } Fit("WALL", "Cube", px, (low + side) / 2, pz, g, h + 2, (side - low) / 2, 1, Said("look", "wall")); foreach (double e in new double[] { -1, 1 }) Fit("WALL", "Cube", px + Math.Cos(a) * e * (h + 2 + 4.4) / 2, low / 2, pz - Math.Sin(a) * e * (h + 2 + 4.4) / 2, g, (h + 2 - 4.4) / 2, low / 2, 1, Said("look", "wall")); }
        Fit("ROOF", "Cube", x, side + 1, z, 45, h + 2, 1, h + 2, Said("look", "arcade"));
    }
}

public static partial class OldUptown
{
    // --- pieces -----------------------------------------------------------------------------------------------------------------

    static double[] Ap(double g, double r, double y) { double a = g * Math.PI / 180; return V(Math.Sin(a) * r, y, Math.Cos(a) * r); } // around the frame's own axis, g from w towards u
    // A curved slab with its edges; the top may climb. Materials: top, under, edge.
    static void Bow(CityKit k, string top, string under, string edge, double g0, double g1, double r0, double r1, double y0, double y1, double thick, double step)
    {
        if (g1 < g0) { double t = g0; g0 = g1; g1 = t; t = y0; y0 = y1; y1 = t; } int n = Math.Max(1, (int)Math.Round((g1 - g0) / step)); for (int i = 0; i < n; i++)
        {
            double a = g0 + (g1 - g0) * i / n, b = g0 + (g1 - g0) * (i + 1) / n, ya = y0 + (y1 - y0) * i / n, yb = y0 + (y1 - y0) * (i + 1) / n; k.Face(top, Ap(a, r1, ya), Ap(b, r1, yb), Ap(b, r0, yb), Ap(a, r0, ya)); k.Face(under, Ap(a, r0, ya - thick), Ap(b, r0, yb - thick), Ap(b, r1, yb - thick), Ap(a, r1, ya - thick)); k.Face(edge, Ap(b, r0, yb - thick), Ap(a, r0, ya - thick), Ap(a, r0, ya), Ap(b, r0, yb)); k.Face(edge, Ap(a, r1, ya - thick), Ap(b, r1, yb - thick), Ap(b, r1, yb), Ap(a, r1, ya));
        }
        if (g1 - g0 > 359) return; k.Face(edge, Ap(g0, r0, y0 - thick), Ap(g0, r1, y0 - thick), Ap(g0, r1, y0), Ap(g0, r0, y0)); k.Face(edge, Ap(g1, r1, y1 - thick), Ap(g1, r0, y1 - thick), Ap(g1, r0, y1), Ap(g1, r1, y1));
    }
    // A band standing on a circle, seen from its inner (or outer) side.
    static void Hoop0(CityKit k, string m, double g0, double g1, double r, double y0, double y1, double climb, double step, bool inside) { int n = Math.Max(1, (int)Math.Round((g1 - g0) / step)); for (int i = 0; i < n; i++) { double a = g0 + (g1 - g0) * i / n, b = g0 + (g1 - g0) * (i + 1) / n, ya = climb * i / n, yb = climb * (i + 1) / n; if (inside) k.Face(m, Ap(b, r, y0 + yb), Ap(a, r, y0 + ya), Ap(a, r, y1 + ya), Ap(b, r, y1 + yb)); else k.Face(m, Ap(a, r, y0 + ya), Ap(b, r, y0 + yb), Ap(b, r, y1 + yb), Ap(a, r, y1 + ya)); } }
    // The rail of the galleries: blocks of stone with a lamp in them, and two rods of brass.
    static void OrbitRail(CityKit k, double g0, double g1, double r, double y0, double y1, double every)
    {
        int n = Math.Max(1, (int)Math.Round(Math.Abs(g1 - g0) * Math.PI / 180 * r / every)); KitFrame f = k.F; for (int i = 0; i <= n; i++)
        {
            double g = g0 + (g1 - g0) * i / n, y = y0 + (y1 - y0) * i / n; double[] p = Ap(g, r, y); if (i < n) for (int q = 0; q < 3; q++) { double a = g + (g1 - g0) / n * q / 3, b = g + (g1 - g0) / n * (q + 1) / 3, ya = y + (y1 - y0) / n * q / 3, yb = y + (y1 - y0) / n * (q + 1) / 3; k.Bar(CityKit.Brass, Ap(a, r, ya + 3.1), Ap(b, r, yb + 3.1), 0.3); k.Bar(CityKit.Brass, Ap(a, r, ya + 1.7), Ap(b, r, yb + 1.7), 0.18); if (q > 0) k.Bar(CityKit.Brass, Ap(a, r, ya), Ap(a, r, ya + 3.1), 0.2); }
            k.F = Side(f, p[0], p[1], p[2], g); k.Box("WhiteStone", -0.7, -0.1, -0.7, 0.7, 3.5, 0.7, "d"); k.Box("WhiteStone", -0.85, 3.5, -0.85, 0.85, 3.8, 0.85); k.Box("LampLit", -0.22, 0.9, -0.76, 0.22, 2.6, 0.76, "dt"); k.F = f;
        }
    }
    // A wall with a pointed opening, u -wide..wide, 0..high; the opening `half` wide to each side springs at `spring`. In front w1, behind w0.
    static void Gothic(CityKit k, string front, string back, double wide1, double wide0, double foot, double high, double half, double sill, double spring, double w0, double w1)
    {
        const int n = 7; double r = half * 2; List<double[]> c = new List<double[]>(); c.Add(V(-half, sill, 0)); for (int i = 0; i <= n; i++) { double a = Math.PI - Math.PI / 3 * i / n; c.Add(V(half + r * Math.Cos(a), spring + r * Math.Sin(a), 0)); }
        foreach (bool f in new bool[] { true, false })
        {
            double w = f ? w1 : w0, e = f ? wide1 : wide0; string m = f ? front : back; if (m == null) continue; Action<double[], double[], double[], double[]> q = delegate(double[] a, double[] b, double[] d, double[] g) { if (f) k.Face(m, a, b, d, g); else k.Face(m, g, d, b, a); }; if (sill > foot) q(V(-e, foot, w), V(e, foot, w), V(e, sill, w), V(-e, sill, w));
            for (int i = 0; i + 1 < c.Count; i++) { double[] a = c[i], b = c[i + 1]; q(V(-e, a[1], w), V(a[0], a[1], w), V(b[0], b[1], w), V(-e, b[1], w)); q(V(-a[0], a[1], w), V(e, a[1], w), V(e, b[1], w), V(-b[0], b[1], w)); } double top = c[c.Count - 1][1]; q(V(-e, top, w), V(e, top, w), V(e, high, w), V(-e, high, w));
        }
        for (int i = 0; i + 1 < c.Count; i++) { double[] a = c[i], b = c[i + 1]; k.Face(front ?? back, V(a[0], a[1], w1), V(a[0], a[1], w0), V(b[0], b[1], w0), V(b[0], b[1], w1)); k.Face(front ?? back, V(-a[0], a[1], w0), V(-a[0], a[1], w1), V(-b[0], b[1], w1), V(-b[0], b[1], w0)); } if (sill > foot) k.Face(front ?? back, V(-half, sill, w1), V(half, sill, w1), V(half, sill, w0), V(-half, sill, w0));
    }
    // Glass and slender bars in such an opening.
    static void Tracery(CityKit k, double half, double sill, double spring, double w, bool both)
    {
        const int n = 6; double r = half * 2; Func<double, double> top = delegate(double u) { double a = Math.Abs(u); return spring + Math.Sqrt(Math.Max(0, r * r - (a + half) * (a + half))); }; double[] us = { -half, -half / 3, half / 3, half };
        for (int i = 0; i < 3; i++) for (int q = 0; q < n / 2; q++) { double a = us[i] + (us[i + 1] - us[i]) * q / (n / 2), b = us[i] + (us[i + 1] - us[i]) * (q + 1) / (n / 2); k.Face("Glass", V(a, sill, w), V(b, sill, w), V(b, top(b), w), V(a, top(a), w)); if (both) k.Face("GlassBelow", V(b, sill, w), V(a, sill, w), V(a, top(a), w), V(b, top(b), w)); }
        foreach (double u in new double[] { -half / 3, half / 3 }) k.Bar("WhiteStone", V(u, sill, w), V(u, top(u), w), 0.42); for (double v = sill + 9; v < spring + 2; v += 9) k.Bar(CityKit.Brass, V(-half, v, w), V(half, v, w), 0.22); foreach (double e in new double[] { -1, 1 }) for (int i = 0; i < 5; i++) { double a = Math.PI / 3 * i / 5, b = Math.PI / 3 * (i + 1) / 5, q = half * 2 / 3; k.Bar("WhiteStone", V(e * (-half / 3 - q + r / 1.5 * Math.Cos(a)) * 1, spring + r / 1.5 * Math.Sin(a) * 0.95, w), V(e * (-half / 3 - q + r / 1.5 * Math.Cos(b)) * 1, spring + r / 1.5 * Math.Sin(b) * 0.95, w), 0.3); }
    }
    // The sign of the town on a wall: a sun, two orbits, their bodies.
    static void Emblem(CityKit k, double u, double v, double w, double s)
    {
        k.Ball(CityKit.Brass, u, v, w, 1.5 * s, 1.5 * s, 0.7 * s, 14, 8); for (int o = 0; o < 2; o++) { double tilt = o == 0 ? 0.42 : -0.75, a0 = (o == 0 ? 4.6 : 3.4) * s, b0 = (o == 0 ? 1.7 : 3.1) * s; const int n = 30; for (int i = 0; i < n; i++) { if (o == 1 && i % 15 == 7) continue; double a = i * 2 * Math.PI / n, b = (i + 1) * 2 * Math.PI / n; Func<double, double[]> at = delegate(double g) { double x = Math.Cos(g) * a0, y = Math.Sin(g) * b0; return V(u + x * Math.Cos(tilt) - y * Math.Sin(tilt), v + x * Math.Sin(tilt) + y * Math.Cos(tilt), w + 0.2 * s); }; k.Bar(CityKit.Brass, at(a), at(b), 0.34 * s); } double[] e = V(u + a0 * Math.Cos(tilt), v + a0 * Math.Sin(tilt), w + 0.2 * s); k.Ball(CityKit.Brass, e[0], e[1], e[2], 0.62 * s, 0.62 * s, 0.4 * s, 10, 6); }
    }
    // Arrows on a face: they say which way the ground will be. u right, v up in the frame, all in the plane w.
    static void Chevrons(CityKit k, double u, double v, double w, double s, int count, double turn) { double c = Math.Cos(turn), d = Math.Sin(turn); for (int i = 0; i < count; i++) { double x = (i - (count - 1) / 2.0) * 1.7 * s; Func<double, double, double[]> at = delegate(double a, double b) { a += x; return V(u + a * c - b * d, v + a * d + b * c, w); }; k.Face("GlowTeal", at(-0.2 * s, 1.6 * s), at(0.9 * s, 0), at(1.6 * s, 0), at(0.5 * s, 1.6 * s)); k.Face("GlowTeal", at(-0.2 * s, -1.6 * s), at(0.5 * s, -1.6 * s), at(1.6 * s, 0), at(0.9 * s, 0)); } }
    static void OrbitBanner(CityKit k, double u, double top, double w, double wide, double tall)
    {
        double h = wide / 2; k.Bar(CityKit.Brass, V(u - h - 0.6, top + 0.2, w + 0.5), V(u + h + 0.6, top + 0.2, w + 0.5), 0.4); k.Colour("#1f6466"); k.Face(CityKit.Paint, V(u - h, top - tall, w + 0.45), V(u, top - tall - h * 0.9, w + 0.45), V(u + h, top - tall, w + 0.45), V(u + h, top, w + 0.45), V(u - h, top, w + 0.45)); k.Colour("#c79a4b"); foreach (double e in new double[] { -1, 1 }) { k.Box(CityKit.Paint, u + e * h - 0.14, top - tall, w + 0.4, u + e * h + 0.14, top, w + 0.55); k.Bar(CityKit.Paint, V(u + e * h, top - tall, w + 0.47), V(u, top - tall - h * 0.9, w + 0.47), 0.26); } KitFrame f = k.F; k.F = Side(f, 0, 0, w + 0.45, 0); k.Ring(CityKit.Paint, u, top - tall * 0.42, h * 0.5, h * 0.6, 0.02, 0.06, 0, 360, 20, 1); k.Ring(CityKit.Paint, u, top - tall * 0.42, h * 0.72, h * 0.8, 0.02, 0.06, 0, 360, 22, 0.35); k.Disc(CityKit.Paint, u, top - tall * 0.42, 0.06, h * 0.22, 12); k.F = f;
    }
    // Ivy and ferns that hang from a box on an edge.
    static void Hanging(CityKit k, double g, double r, double y, double drop, double wide) { KitFrame f = k.F; double[] p = Ap(g, r, y); k.F = Side(f, p[0], p[1], p[2], g + 180); k.Box("WhiteStone", -wide / 2, 0, -0.8, wide / 2, 1.3, 0.8, "d"); Overhang(k, 0, 1.2, 0.8, wide * 0.9, drop); k.F = f; }

    static bool InstituteThing(CityKit k, string name)
    {
        KitFrame f = k.F; switch (name)
        {
            case "Institute": InstituteOutside(k); break; case "InstituteHall": k.F = Side(f, 0, 0, InstituteShape.Z, 0); InstituteHall(k); break;
            case "InstituteWell": k.F = Side(f, -InstituteShape.TX, 0, InstituteShape.TZ, 0); InstituteWell(k); break; case "InstituteCube": k.F = Side(f, InstituteShape.TX, 0, InstituteShape.TZ, 45); InstituteCube(k); break; default: return false;
        }
        k.F = f; return true;
    }

    static double Open(string side) { return side == "gate" ? 6.6 : side == "door" ? 5.2 : side == "pass" ? 4.4 : side == "terrace" ? 5.6 : 6.2; }
    static double SpringOf(string side) { return side == "gate" ? 26.5 : side == "door" ? 15 : side == "pass" ? 7.4 : side == "terrace" ? 16.3 : 44; }

    // What the town sees.
    static void InstituteOutside(CityKit k)
    {
        KitFrame f = k.F; double R = InstituteShape.R, H = InstituteShape.High, o = InstituteShape.R + InstituteShape.Thick, wo = o * Math.Tan(Math.PI / InstituteShape.Sides), wi = R * Math.Tan(Math.PI / InstituteShape.Sides); int step = distant ? 1 : 1; KitFrame c = Side(f, 0, 0, InstituteShape.Z, 0);
        for (int i = 0; i < InstituteShape.Sides; i += step)
        {
            string side = InstituteShape.Side(i); double g = InstituteShape.Turn(i), a = g * Math.PI / 180; k.F = Side(c, Math.Sin(a) * R, 0, Math.Cos(a) * R, g); if (side == "glass" || side == "terrace") { Gothic(k, "WhiteStone", null, wo, wi, side == "glass" ? -1 : 29, H, 6.2, side == "glass" ? 3 : 29, 44, 0, InstituteShape.Thick); if (side == "terrace") { k.Box("WhiteStone", -6.4, 27, 0.6, 6.4, 29.4, 3.6); Gothic(k, "WhiteStone", null, wo, wi, 0, 29, 5.6, 0, 16.3, 0, InstituteShape.Thick); k.Box("MarblePaving", -17, -1, 2.6, 17, 0.06, 18, "bdlr"); k.Box("MarblePaving", -5.7, -1, -3.2, 5.7, 0.06, 2.6, "bdlrt"); foreach (double h in new double[] { -1, 1 }) { k.Box("WhiteStone", h * 16.8 - 0.35, 0, 4, h * 16.8 + 0.35, 0.7, 17.6); for (int q = 0; q < 8; q++) k.Lathe("WhiteStone", V(h * 16.8, 0.7, 5 + q * 1.65), V(0, 1, 0), 6, new double[] { 0.22, 0 }, new double[] { 0.36, 0.7 }, new double[] { 0.18, 1.5 }, new double[] { 0.28, 2.1 }); k.Box("WhiteStone", h * 16.8 - 0.45, 2.8, 3.8, h * 16.8 + 0.45, 3.4, 17.8); } if (!distant) { Emblem(k, 0, 24.6, 3.1, 0.62); foreach (double h in new double[] { -1, 1 }) { k.Tube(CityKit.Brass, V(h * 7, 12, 3), V(h * 7, 12, 4.4), 0.18, 0.18, 6, false); k.Ball("LampLit", h * 7, 11.3, 4.6, 0.7, 0.8, 0.7, 10, 7); } } } Tracery(k, 6.2, side == "glass" ? 3 : 29, 44, 1.4, false); }
            else if (side == "gate" || side == "door" || side == "pass") Gothic(k, "IvoryStone", null, wo, wi, side == "gate" ? 0 : 0, H, Open(side), 0, SpringOf(side), 0, InstituteShape.Thick); else { Gothic(k, "IvoryStone", null, wo, wi, -1, H, 3.4, 40, 56, 0, InstituteShape.Thick); Tracery(k, 3.4, 40, 56, 1.4, false); if (!distant) { k.Box("WhiteStone", -5, 36, 3, 5, 37, 3.6, "b"); k.Box("Ivory", -4.6, 8, 3, 4.6, 33, 3.25, "b"); } }
            k.Box("WhiteStone", -wo - 0.1, -1.2, InstituteShape.Thick, wo + 0.1, 2.2, InstituteShape.Thick + 0.7, side == "gate" || side == "door" || side == "pass" || side == "terrace" ? "lrdtbf" : "b"); k.Box("WhiteStone", -wo - 0.35, H - 3, InstituteShape.Thick - 0.4, wo + 0.35, H - 0.6, InstituteShape.Thick + 1.4, "b"); k.Box("WhiteStone", -wo - 0.5, H - 0.6, 0, wo + 0.5, H + 0.8, InstituteShape.Thick + 2); if (!distant) for (int q = -2; q <= 2; q++) k.Box(CityKit.Brass, q * 3.4 - 0.35, H - 4.4, InstituteShape.Thick, q * 3.4 + 0.35, H - 3, InstituteShape.Thick + 1.1, "bt");
            // a buttress on every corner, with a small spire
            double e = g + 7.5, b = e * Math.PI / 180, rc = o / Math.Cos(Math.PI / InstituteShape.Sides); k.F = Side(c, Math.Sin(b) * rc, 0, Math.Cos(b) * rc, e); bool gate = i == 0 || i == 23 || i == 1 || i == 22; double deep = gate ? 1.6 : 5.4; k.Box("IvoryStone", -1.5, -2, -1.2, 1.5, 30, deep, "db"); if (!gate) k.Face("WhiteStone", V(-1.5, 30, deep), V(1.5, 30, deep), V(1.5, 39, 1.8), V(-1.5, 39, 1.8)); if (!gate) foreach (double s in new double[] { -1.5, 1.5 }) { double[] p0 = V(s, 30, deep), p1 = V(s, 30, 1.8), p2 = V(s, 39, 1.8); if (s > 0) k.Face("IvoryStone", p0, p1, p2); else k.Face("IvoryStone", p1, p0, p2); } k.Box("IvoryStone", -1.5, 30, -1.2, 1.5, H + 1.5, 1.8, "db"); k.Box("WhiteStone", -1.8, H + 1.5, -1.5, 1.8, H + 2.3, 2.1); k.Tube("RoofTeal", V(0, H + 2.3, 0.3), V(0, H + 9, 0.3), 1.6, 0.05, 6, false); if (!distant) k.Ball(CityKit.Brass, 0, H + 9.2, 0.3, 0.45, 0.45, 0.45, 8, 6);
        }
        // the dome: glass between white ribs, brass hoops, the lantern and the orbit on top
        const int tiers = 8; int turns = InstituteShape.Sides * (distant ? 1 : 2); k.F = c; for (int j = 0; j < tiers; j++) { double[] a = InstituteShape.Dome((double)j / tiers), b = InstituteShape.Dome((j + 1.0) / tiers); for (int i = 0; i < turns; i++) { double g0 = (i - 0.5) * 360.0 / turns, g1 = (i + 0.5) * 360.0 / turns; if (distant) { g0 = (i - 0.5) * 15; g1 = (i + 0.5) * 15; } k.Face("Glass", Ap(g0, a[0], a[1] + 0.8), Ap(g1, a[0], a[1] + 0.8), Ap(g1, b[0], b[1] + 0.8), Ap(g0, b[0], b[1] + 0.8)); } }
        for (int i = 0; i < InstituteShape.Sides; i++) { double g = i * 15 + 7.5; for (int j = 0; j < tiers; j++) { double[] a = InstituteShape.Dome((double)j / tiers), b = InstituteShape.Dome((j + 1.0) / tiers); if (i % 2 == 1 && j >= 5) continue; k.Bar("WhiteStone", Ap(g, a[0], a[1] + 0.9), Ap(g, b[0], b[1] + 0.9), i % 2 == 0 ? 1.7 : 1.0); } } for (int j = 1; j < tiers; j++) { double[] a = InstituteShape.Dome((double)j / tiers); for (int i = 0; i < InstituteShape.Sides; i++) k.Bar(j == 5 ? "WhiteStone" : CityKit.Brass, Ap(i * 15 - 7.5, a[0] + 0.2, a[1] + 1), Ap(i * 15 + 7.5, a[0] + 0.2, a[1] + 1), j == 5 ? 1.1 : 0.45); }
        double y = H + InstituteShape.DomeHigh; k.Lathe("WhiteStone", V(0, y - 2, 0), V(0, 1, 0), distant ? 12 : 24, new double[] { 11.6, 0 }, new double[] { 11.6, 2.4 }, new double[] { 10.6, 3 }, new double[] { 0, 3 }); for (int i = 0; i < 12; i++) k.Tube("WhiteStone", Ap(i * 30, 8.4, y + 1), Ap(i * 30, 8.4, y + 11), 0.7, 0.6, 7, false); k.Tube("LampLit", V(0, y + 1, 0), V(0, y + 10.6, 0), 5, 5, 12, false); k.Lathe("WhiteStone", V(0, y + 11, 0), V(0, 1, 0), distant ? 12 : 24, new double[] { 8, 0 }, new double[] { 9.8, 0.2 }, new double[] { 9.8, 1.2 }, new double[] { 8.6, 1.6 }); k.Lathe("RoofTeal", V(0, y + 12.6, 0), V(0, 1, 0), distant ? 12 : 24, new double[] { 8.6, 0 }, new double[] { 7.8, 3.4 }, new double[] { 5.4, 6.2 }, new double[] { 2, 7.8 }, new double[] { 1, 8.2 }); k.Tube(CityKit.Brass, V(0, y + 20, 0), V(0, y + 27, 0), 0.9, 0.4, 8, false); k.Ball("GlowTeal", 0, y + 31, 0, 3, 3, 3, 16, 10); Orbit(k, CityKit.Brass, 0, y + 31, 0, 10.5, 0.9, 0.7, 40, 0.38, 0.4, "LampLit"); Orbit(k, CityKit.Brass, 0, y + 31, 0, 7.6, 0.7, 0.55, 34, -0.7, 1.7, null); k.Ball(CityKit.Copper, 9.4, y + 34.2, -1.6, 1.1, 1.1, 1.1, 10, 7);
        PorchOf(k, f); TowerOutside(k, f); CubeOutside(k, f);
    }

    // The front: a porch on four great columns, a gable with the sign of the town, two pylons with banners.
    static void PorchOf(CityKit k, KitFrame f)
    {
        k.F = f; foreach (double e in new double[] { -1, 1 }) foreach (double x in new double[] { 8, 21 }) { k.F = Side(f, e * x, 0, 92, 0); k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), distant ? 8 : 16, new double[] { 2.7, 0 }, new double[] { 2.7, 1.4 }, new double[] { 2.3, 1.8 }, new double[] { 2.4, 2.4 }, new double[] { 1.75, 3 }, new double[] { 1.55, 33 }, new double[] { 1.9, 33.4 }, new double[] { 1.6, 33.9 }, new double[] { 2.8, 37 }, new double[] { 2.8, 37.6 }); k.Box("WhiteStone", -2.9, 37.6, -2.9, 2.9, 40, 2.9); if (!distant) { k.Ring0(CityKit.Brass, 12, 1.78, 0.4, 14); k.Ring0(CityKit.Brass, 33.2, 1.85, 0.4, 14); } }
        k.F = f; k.Box("WhiteStone", -24, 40, 73, 24, 43, 95.4, "b"); k.Box("WhiteStone", -25, 43, 73, 25, 44.2, 96.4, "b"); if (!distant) { k.Face("WoodLight", V(-23, 39.9, 73), V(23, 39.9, 73), V(23, 39.9, 94), V(-23, 39.9, 94)); for (int i = -5; i <= 5; i++) k.Box("WhiteStone", i * 4.2 - 0.4, 39, 73, i * 4.2 + 0.4, 40, 94.6, "bt"); }
        double[] a0 = V(-25, 44.2, 95.6), a1 = V(25, 44.2, 95.6), top = V(0, 59, 95.6), b0 = V(-25, 44.2, 73), b1 = V(25, 44.2, 73), bt = V(0, 59, 73); k.Face("Ivory", a0, a1, top); k.Face("RoofTeal", a1, b1, bt, top); k.Face("RoofTeal", b0, a0, top, bt); k.Bar("WhiteStone", V(-25.6, 44.4, 96), V(0, 59.6, 96), 1.3); k.Bar("WhiteStone", V(25.6, 44.4, 96), V(0, 59.6, 96), 1.3); k.F = Side(f, 0, 49.6, 95.6, 0); Emblem(k, 0, 0, 0.2, 1.05); k.F = Side(f, 0, 59.6, 95, 0); OrbitFinial(k, 0, 0.4, 0, 1.6);
        foreach (double e in new double[] { -1, 1 })
        {
            k.F = Side(f, e * 33.5, 0, 82, 0); const double h = 78; k.Box("IvoryStone", -6, -3, -6, 6, h, 6, "db"); k.Box("IvoryStone", -6, -3, -6.02, 6, h, -5.9, "d"); k.Box("WhiteStone", -6.6, -3, -6.6, 6.6, 3, 6.6, "d"); foreach (double v in new double[] { 26, 52 }) k.Box("WhiteStone", -6.4, v, -6.4, 6.4, v + 1.2, 6.4); k.Box("WhiteStone", -7.2, h, -7.2, 7.2, h + 2, 7.2);
            for (int s = 0; s < 4; s++) { KitFrame g = k.F; k.F = Side(g, 0, 0, 0, s * 90); double w = 6; foreach (double u in new double[] { -5.1, 5.1 }) k.Box("WhiteStone", u - 0.9, 3, w, u + 0.9, h, w + 0.4, "bd"); LancetPane2(k, 0, 56, 5, 18, w); if (s == 0) { OrbitBanner(k, 0, 50, w, 6.4, 20); Emblem(k, 0, 14, w + 0.2, 0.85); } else LancetPane2(k, 0, 30, 4, 16, w); k.F = g; }
            for (int i = 0; i < 8; i++) k.Tube("WhiteStone", Ap(i * 45 + 22.5, 5.4, h + 2), Ap(i * 45 + 22.5, 5.4, h + 11), 0.6, 0.5, 6, false); k.Tube("LampLit", V(0, h + 2, 0), V(0, h + 10.5, 0), 3, 3, 10, false); k.Lathe("WhiteStone", V(0, h + 11, 0), V(0, 1, 0), 16, new double[] { 5, 0 }, new double[] { 6.6, 0.2 }, new double[] { 6.6, 1 }, new double[] { 5.8, 1.4 }); k.Lathe("RoofTeal", V(0, h + 12.4, 0), V(0, 1, 0), distant ? 10 : 20, new double[] { 5.8, 0 }, new double[] { 5.3, 3 }, new double[] { 3.6, 6 }, new double[] { 1.2, 9 }, new double[] { 0.4, 13 }); OrbitFinial(k, 0, h + 25, 0, 1.4);
        }
        k.F = f;
    }
    static void LancetPane2(CityKit k, double u, double v, double wide, double tall, double w) { KitFrame f = k.F; k.F = Side(f, u, v, w, 0); double h = wide / 2; int n = distant ? 2 : 4; double r = h * 2, spring = tall - h * 1.73; k.Box("WhiteStone", -h - 0.5, -0.7, 0, h + 0.5, 0, 0.7, "b"); List<double[]> c = new List<double[]>(); c.Add(V(-h, 0, 0.1)); for (int i = 0; i <= n; i++) { double a = Math.PI - Math.PI / 3 * i / n; c.Add(V(h + r * Math.Cos(a), spring + r * Math.Sin(a), 0.1)); } for (int i = 0; i + 1 < c.Count; i++) k.Face("GlassDark", c[i], V(-c[i][0], c[i][1], 0.1), V(-c[i + 1][0], c[i + 1][1], 0.1), c[i + 1]); if (!distant) { for (int i = 0; i + 1 < c.Count; i++) { k.Bar("WhiteStone", c[i], c[i + 1], 0.55); k.Bar("WhiteStone", V(-c[i][0], c[i][1], 0.1), V(-c[i + 1][0], c[i + 1][1], 0.1), 0.55); } k.Bar(CityKit.Petrol, V(0, 0, 0.2), V(0, tall, 0.2), 0.22); for (double q = 3; q < spring + 1; q += 3.4) k.Bar(CityKit.Petrol, V(-h, q, 0.2), V(h, q, 0.2), 0.18); } k.F = f; }

    static void TowerOutside(CityKit k, KitFrame f)
    {
        k.F = Side(f, -InstituteShape.TX, 0, InstituteShape.TZ, 0); KitFrame c = k.F; double r = InstituteShape.TR + 2, h = InstituteShape.THigh; int n = 32; for (int i = 0; i < n; i++) { double g = 45 + i * 360.0 / n; if (i == 0 || i == 1 || i == n - 1) { Hoop0(k, "IvoryStone", g - 5.7, g + 5.7, r, 16, h, 0, 12, false); continue; } Hoop0(k, "IvoryStone", g - 5.7, g + 5.7, r, -3, h, 0, 12, false); }
        for (int i = 0; i < 16; i++) { double g = 45 + 11.25 + i * 22.5; k.F = Side(c, Ap(g, r, 0)[0], 0, Ap(g, r, 0)[2], g); k.Box("WhiteStone", -1.1, -3, -0.4, 1.1, h, 1.1, "bd"); double gm = 45 + i * 22.5; if (i == 0) continue; k.F = Side(c, Ap(gm, r - 0.05, 0)[0], 0, Ap(gm, r - 0.05, 0)[2], gm); double v = 10 + i % 4 * 12; while (v < h - 18) { LancetPane2(k, 0, v, 4, 13, 0); v += 34; } }
        k.F = c; foreach (double v in new double[] { 1, 34, 68 }) { Hoop0(k, "WhiteStone", 0, 360, r + 0.7, v, v + 1.6, 0, 11.25, false); k.Lathe("WhiteStone", V(0, v + 1.6, 0), V(0, 1, 0), 32, new double[] { r + 0.7, 0 }, new double[] { r - 0.3, 0.5 }); } k.Lathe("WhiteStone", V(0, h, 0), V(0, 1, 0), 32, new double[] { r, -3 }, new double[] { r + 2.2, -1 }, new double[] { r + 2.2, 1.6 }, new double[] { r - 1, 2 }); k.Lathe("RoofTeal", V(0, h + 2, 0), V(0, 1, 0), 32, new double[] { r - 1, 0 }, new double[] { r - 2.6, 9 }, new double[] { r - 8, 18 }, new double[] { r - 16, 24.5 }, new double[] { 5, 28 }); for (int i = 0; i < 16; i++) { double g = i * 22.5; double[][] p = { V(r - 1, h + 2, 0), V(r - 2.6, h + 11, 0), V(r - 8, h + 20, 0), V(r - 16, h + 26.5, 0), V(5, h + 30, 0) }; for (int j = 0; j < 4; j++) k.Bar(CityKit.Copper, Ap(g, p[j][0], p[j][1] + 0.1), Ap(g, p[j + 1][0], p[j + 1][1] + 0.1), 0.5); }
        for (int i = 0; i < 8; i++) k.Tube("WhiteStone", Ap(i * 45, 4, h + 29.4), Ap(i * 45, 4, h + 37), 0.5, 0.45, 6, false); k.Tube("GlowTeal", V(0, h + 29.4, 0), V(0, h + 36.8, 0), 2.2, 2.2, 10, false); k.Lathe("RoofTeal", V(0, h + 37, 0), V(0, 1, 0), 16, new double[] { 5.4, 0 }, new double[] { 4.6, 2.4 }, new double[] { 2, 4.6 }, new double[] { 0.4, 7 }); OrbitFinial(k, 0, h + 44, 0, 1.7); k.F = f;
    }
    static void CubeOutside(CityKit k, KitFrame f)
    {
        k.F = Side(f, InstituteShape.TX, 0, InstituteShape.TZ, 0); KitFrame c = k.F; double h = InstituteShape.Cube + 2, top = InstituteShape.Cube * 2 + 2; for (int i = 0; i < 4; i++)
        {
            double g = -45 + i * 90, a = g * Math.PI / 180; k.F = Side(c, Math.Sin(a) * h, 0, Math.Cos(a) * h, g); if (i == 0) { Gothic(k, "WhiteStone", null, h, h, 0, top, 4.4, 0, 7.4, -2, 0); } else { k.Face("IvoryStone", V(-h, -3, 0), V(h, -3, 0), V(h, top, 0), V(-h, top, 0)); foreach (double u in new double[] { -14, 0, 14 }) LancetPane2(k, u, 10, 7, 26, 0); }
            foreach (double u in new double[] { -h, -7.2, 7.2, h }) k.Box("WhiteStone", u - 1.3, -3, 0, u + 1.3, top, 1.4, "bd"); k.Box("WhiteStone", -h - 1.3, -3, 0, h + 1.3, 3, 1.9, i == 0 ? "lrdtbf" : "b"); k.Box("WhiteStone", -h - 2, top - 1, -1, h + 2, top + 1.4, 2.4, "b"); k.Box("WhiteStone", -h - 1.2, top + 1.4, -1.2, h + 1.2, top + 4.6, 0.6, "b");
        }
        k.F = Side(c, 0, top + 1.4, 0, 45); k.Box("RoofMetal", -h, 0, -h, h, 0.6, h, "d"); k.Lathe("WhiteStone", V(0, 0, 0), V(0, 1, 0), 24, new double[] { 19, 0 }, new double[] { 19, 5 }, new double[] { 20.2, 5.4 }, new double[] { 20.2, 6.6 }, new double[] { 18.6, 7 }); k.Lathe("RoofTeal", V(0, 7, 0), V(0, 1, 0), 24, new double[] { 18.6, 0 }, new double[] { 17, 7 }, new double[] { 12, 13.5 }, new double[] { 5, 17 }, new double[] { 2.4, 17.6 }); OrbitFinial(k, 0, 25, 0, 2.2); k.F = f;
    }

    // --- inside ---------------------------------------------------------------------------------------------------------------------------

    static void InstituteHall(CityKit k)
    {
        KitFrame c = k.F; double R = InstituteShape.R, H = InstituteShape.High, wi = R * Math.Tan(Math.PI / InstituteShape.Sides), L1 = InstituteShape.L1, L2 = InstituteShape.L2;
        for (int i = 0; i < InstituteShape.Sides; i++) // the inner skin of the wall
        {
            string side = InstituteShape.Side(i); double g = InstituteShape.Turn(i), a = g * Math.PI / 180; k.F = Side(c, Math.Sin(a) * R, 0, Math.Cos(a) * R, g + 180); KitFrame wall = k.F; // u runs along the wall, w looks into the hall
            if (side == "glass" || side == "terrace") { Gothic(k, "WhiteStone", null, wi, wi, side == "glass" ? 0 : 28.9, H, 6.2, side == "glass" ? 3 : 28.9, 44, -1.6, 0); if (side == "terrace") k.F = Side(wall, 0, 0, 0.02, 0); if (side == "terrace") { k.F = wall; Gothic(k, "WhiteStone", null, wi, wi, 0, 28.9, 5.6, 0, 16.3, -3, 0.05); } } else if (side == "gate" || side == "door" || side == "pass") Gothic(k, "WhiteStone", null, wi, wi, 0, H, Open(side), 0, SpringOf(side), -3, 0);
            else { Gothic(k, "WhiteStone", null, wi, wi, 0, H, 3.4, 40, 56, -1.6, 0); Tracery(k, 3.4, 40, 56, -1.5, false); if (side == "niche") { k.Box("Ivory", -5, 1.2, 0, 5, 15.6, 0.35, "b"); k.Box("RoofTeal", -4.4, 1.8, 0.3, 4.4, 15, 0.5, "b"); Emblem(k, 0, 9.4, 0.7, 0.62); k.Box("WhiteStone", -3.4, 0, 0.3, 3.4, 2.6, 2.6, "bd"); k.Box(CityKit.Brass, -3.6, 2.6, 0.2, 3.6, 2.9, 2.8); k.Box("GlowTeal", -2.6, 2.9, 0.9, 2.6, 3, 2.2, "d"); } else { k.Box("Ivory", -5.6, 2, 0, 5.6, 15.4, 0.3, "b"); for (int q = 0; q < 3; q++) k.Box("WhiteStone", -5 + q * 3.7, 2.8, 0.25, -2.4 + q * 3.7, 14.6, 0.45, "b"); } if (i % 2 == 0) OrbitBanner(k, 0, 39, 0, 5, 13); else if (side != "glass") Emblem(k, 0, 32, 0.3, 0.8); }
            k.F = wall; k.Box("LampLit", -wi, L1 - 2.7, 0, wi, L1 - 2.4, 0.3, side == "gate" || side == "door" ? "lrdtbf" : "b"); k.Box("WhiteStone", -wi, H - 2.2, 0, wi, H, 1.6, "b"); k.Box(CityKit.Brass, -wi, H - 2.6, 0, wi, H - 2.2, 1.2, "b"); k.Box("LampLit", -wi, H - 0.1, 0.3, wi, H + 0.25, 1.2, "b");
            // a bundled pier in every corner that opens into the ribs of the dome
            double e = g + 7.5, b = e * Math.PI / 180, rc = R / Math.Cos(Math.PI / InstituteShape.Sides); k.F = Side(c, Math.Sin(b) * (rc - 0.4), 0, Math.Cos(b) * (rc - 0.4), e + 180); foreach (double u in new double[] { -1.1, 0, 1.1 }) k.Tube("WhiteStone", V(u, 0, u == 0 ? 0.6 : 0), V(u, H, u == 0 ? 0.6 : 0), u == 0 ? 0.85 : 0.6, u == 0 ? 0.8 : 0.55, 8, false); k.Box("WhiteStone", -2, 0, -0.6, 2, 2, 1.9, "bd"); foreach (double v in new double[] { 14, 40, 66 }) { k.Lathe("WhiteStone", V(0, v, 0.4), V(0, 1, 0), 10, new double[] { 1.2, 0 }, new double[] { 2, 1.4 }, new double[] { 2, 2 }, new double[] { 1.2, 2.2 }); k.Tube(CityKit.Brass, V(0, v - 0.4, 0.4), V(0, v, 0.4), 1.75, 1.75, 10, false); }
        }
        // the underside of the dome's ribs
        k.F = c; const int tiers = 8; for (int i = 0; i < InstituteShape.Sides; i += 2) { double g = i * 15 + 7.5; for (int j = 0; j < tiers; j++) { double[] a = InstituteShape.Dome((double)j / tiers), b = InstituteShape.Dome((j + 1.0) / tiers); k.Bar("WhiteStone", Ap(g, a[0] - 0.8, a[1] - 0.6), Ap(g, b[0] - 0.4, b[1] - 0.8), 1.5); } }
        // floor: rings of marble, orbits of brass, the sign in the middle
        k.F = FlatAt(0, 0.03, 0); KitFrame flat = new KitFrame(c.O[0], c.O[1] + 0.03, c.O[2], V(-c.W[0], -c.W[1], -c.W[2]), c.U); k.F = flat; const int n = 60; double[] rs = { 0, 13, 14, 33, 34.2, 46, 47, 64.4 }; string[] of = { "MarblePaving", "WhiteStone", "MarblePaving", "WhiteStone", "MarblePaving", "WhiteStone", "StonePaving" }; for (int q = 0; q < 7; q++) if (q == 0) k.Disc(of[0], 0, 0, 0, 13, n); else k.Ring(of[q], 0, 0, rs[q], rs[q + 1], -0.02, 0, 0, 360, n, 1);
        k.Ring(CityKit.Brass, 0, 0, 14.6, 15, 0, 0.05, 0, 360, n, 1); k.Ring(CityKit.Brass, 0, 0, 32, 32.4, 0, 0.05, 0, 360, n, 1); k.Ring("GlowTeal", 0, 0, 23.4, 23.7, 0, 0.05, 0, 360, n, 1); k.Ring(CityKit.Brass, 0, 0, 9, 9.4, 0, 0.05, 0, 360, 48, 0.42); k.Ring(CityKit.Brass, 0, 0, 11.4, 11.9, 0, 0.05, 0, 360, 48, 1); k.Ring(CityKit.Brass, 0, 0, 5, 5.3, 0, 0.05, 0, 360, 40, 1); k.Disc(CityKit.Brass, 0, 0, 0.06, 2.4, 24); k.Disc(CityKit.Brass, 8.9, 1.2, 0.06, 0.9, 14); k.Disc(CityKit.Brass, -4.4, 2.6, 0.06, 0.7, 14); k.F = c;
        // galleries and ramps
        Action<double, double, double, double, double> gallery = delegate(double g0, double g1, double r0, double y, double thick) { Bow(k, "MarblePaving", "WhiteStone", "WhiteStone", g0, g1, r0, R, y, y, thick, 5); double s = (g1 - g0); Hoop0(k, CityKit.Brass, g0, g1, r0 - 0.12, y - 0.35, y - 0.05, 0, 5, true); int count = Math.Max(1, (int)Math.Round(s / 15)); for (int i = 0; i < count; i++) { double a = g0 + s * (i + 0.2) / count, b = g0 + s * (i + 0.8) / count; Hoop0(k, "LampLit", a, b, r0 - 0.06, y - thick + 0.5, y - thick + 1.0, 0, 5, true); Bow(k, "LampLit", "LampLit", CityKit.Brass, a, b, r0 + 2, r0 + 2.4, y - thick + 0.02, y - thick + 0.02, 0.12, 5); } };
        gallery(22.5, 337.5, InstituteShape.In1, L1, 2); gallery(-52.5, 52.5, InstituteShape.In1, L2, 2);
        for (int i = 2; i < 23; i++) { double g = i * 15 - 7.5; if (g > 340) continue; ArchUnder(k, g, InstituteShape.In1 + 1, R - 1, L1 - 2, 7); } for (int i = -3; i <= 4; i++) ArchUnder(k, i * 15 - 7.5, InstituteShape.In1 + 1, R - 1, L2 - 2, 9);
        foreach (double e in new double[] { -1, 1 })
        {
            Bow(k, "StonePaving", "WhiteStone", "WhiteStone", e * 36, e * 120, InstituteShape.Ramp0, InstituteShape.Ramp1, 0.02, L1, 1.6, 3.5); Bow(k, "MarblePaving", "WhiteStone", "WhiteStone", e * 120, e * 132, InstituteShape.Ramp0, InstituteShape.In1 + 0.4, L1, L1, 1.8, 4); Bow(k, "StonePaving", "WhiteStone", "WhiteStone", e * 137, e * 52.5, 55, R - 0.6, L1 + 0.02, L2, 1.4, 3.5);
            for (int i = 0; i < 6; i++) { double t = (i + 0.7) / 6, g = e * (36 + 84 * t), y = L1 * t - 1.6; if (y < 2) continue; double[] p = Ap(g, 41, 0); k.F = Side(c, p[0], 0, p[2], g); k.Box("WhiteStone", -1.1, 0, -3.4, 1.1, y, 3.4, "dt"); k.F = c; }
            OrbitRail(k, e * 36, e * 120, 36.3, 0, L1, 10); OrbitRail(k, e * 120, e * 132, 36.3, L1, L1, 8); OrbitRail(k, e * 22.5, e * 117, 47.3, L1, L1, 10); OrbitRail(k, e * 133, e * 180, 47.3, L1, L1, 10); OrbitRail(k, e * 0.5, e * 52.5, 47.3, L2, L2, 10); OrbitRail(k, e * 52.5, e * 130, 55.2, L2, L1 + 1.8, 11);
            { double[] p = Ap(e * 52.1, 51, 0); k.F = Side(c, p[0], L2, p[2], e * 52.1); k.Box("GlowTeal", -0.25, 0, -3.5, 0.25, 0.08, 3.5); foreach (double w in new double[] { -3.9, 3.9 }) { k.Tube(CityKit.Brass, V(0, 0, w), V(0, 3.2, w), 0.3, 0.22, 8, true); k.Ball(CityKit.Brass, 0, 3.6, w, 0.5, 0.5, 0.5, 10, 6); } k.F = c; } // the open end where the hook lands
            foreach (double[] h in new double[][] { new double[] { 30, L1, 7 }, new double[] { 63, L1, 9 }, new double[] { 100, L1, 6 }, new double[] { 146, L1, 10 }, new double[] { 170, L1, 7 }, new double[] { 14, L2, 11 }, new double[] { 40, L2, 8 } }) Hanging(k, e * h[0], 48.2, h[1], h[2], 4.2);
        }
        // the gallery head down, its arrows and its two rings to hook on
        Bow(k, "WhiteStone", "MarblePaving", "WhiteStone", 0, 360, InstituteShape.SkyIn, InstituteShape.SkyOut, InstituteShape.Sky + 2, InstituteShape.Sky + 2, 2, 6); Hoop0(k, CityKit.Brass, 0, 360, InstituteShape.SkyOut + 0.1, InstituteShape.Sky + 0.1, InstituteShape.Sky + 0.5, 0, 6, false); Hoop0(k, "LampLit", 0, 360, InstituteShape.SkyOut + 0.1, InstituteShape.Sky + 0.9, InstituteShape.Sky + 1.5, 0, 6, false); Hoop0(k, "LampLit", 0, 360, InstituteShape.SkyIn - 0.1, InstituteShape.Sky + 0.9, InstituteShape.Sky + 1.5, 0, 6, true); for (int i = 0; i < 12; i++) k.Tube(CityKit.Brass, Ap(i * 30 + 7.5, 34, InstituteShape.Sky + 2), Ap(i * 30 + 7.5, 38, InstituteShape.Dome(0.62)[1] - 1), 0.35, 0.35, 6, false);
        KitFrame under = new KitFrame(c.O[0], c.O[1] + InstituteShape.Sky - 0.04, c.O[2], c.W, V(0, -1, 0)); k.F = under; for (int i = 0; i < 8; i++) { double a = i * Math.PI / 4 + 0.2; Chevrons(k, Math.Cos(a) * 28, Math.Sin(a) * 28, 0.03, 1.5, 3, a + Math.PI / 2); } k.Ring(CityKit.Brass, 0, 0, 34.4, 34.8, 0, 0.06, 0, 360, 60, 1); k.Ring(CityKit.Brass, 0, 0, 21.2, 21.6, 0, 0.06, 0, 360, 48, 1); for (int i = 0; i < 4; i++) { double a = i * Math.PI / 2 + 0.6, u = Math.Cos(a) * 28, v = Math.Sin(a) * 28; k.Ring("LampLit", u, v, 1.2, 1.6, 0, 0.3, 0, 360, 18, 1); k.Ring(CityKit.Brass, u, v, 1.6, 2.6, 0, 0.35, 0, 360, 20, 1); k.Ball(CityKit.Brass, u, v, 0.5, 0.6, 0.6, 0.6, 10, 6); } k.F = c;
        // the suspended body
        double oy = InstituteShape.OrbY, or = InstituteShape.OrbR; k.Tube("WhiteStone", V(0, oy + or + 3, 0), V(0, H + InstituteShape.DomeHigh - 2, 0), 0.9, 0.9, 10, false); k.Tube(CityKit.Brass, V(0, oy + or, 0), V(0, oy + or + 4, 0), 3, 1.2, 14, false); foreach (double v in new double[] { 60, 84, 100 }) k.Ball(CityKit.Brass, 0, v, 0, 1.7, 1.1, 1.7, 14, 8); k.Ball("Glass", 0, oy, 0, or, or, or, 28, 18); k.Ball("GlowTeal", 0, oy, 0, 4.4, 4.4, 4.4, 18, 12); k.Lathe("LampLit", V(0, oy - or * 0.92, 0), V(0, 1, 0), 20, new double[] { 0, 0 }, new double[] { 4.6, 0.6 }, new double[] { 5, 1.2 }, new double[] { 0, 1.2 }); k.Lathe(CityKit.Brass, V(0, oy - or - 5, 0), V(0, 1, 0), 16, new double[] { 0, 0 }, new double[] { 0.6, 1.4 }, new double[] { 2.6, 3.4 }, new double[] { 5, 5 }, new double[] { 5.4, 6.4 });
        Orbit(k, "WhiteStone", 0, oy, 0, 17, 1.5, 1.2, 64, 0.1, 0.3, "LampLit"); Orbit(k, "WhiteStone", 0, oy, 0, 12.6, 1.3, 0.9, 52, Math.PI / 2, 0.5, CityKit.Brass); Orbit(k, "WhiteStone", 0, oy, 0, 12.2, 1.3, 0.9, 52, Math.PI / 2, 0.5 + Math.PI / 2, CityKit.Brass); Orbit(k, "GlowTeal", 0, oy, 0, 7.6, 0.35, 0.3, 44, 0.42, 1.1, null); Orbit(k, "GlowTeal", 0, oy, 0, 6.4, 0.3, 0.3, 40, -0.6, 2.2, null); k.Ball(CityKit.Brass, Math.Cos(0.3) * 16.6, oy, -Math.Sin(0.3) * 16.6, 1.4, 1.4, 1.4, 12, 8);
        k.F = c; Little(k, delegate { for (int i = 0; i < 12; i++) { if (i == 0 || i == 6) continue; double g = i * 30 + 15; if (Math.Abs(((g + 180) % 360) - 180) < 40) continue; double[] p = Ap(g, 50.5, 0); k.F = Side(c, p[0], 0, p[2], g + 180); k.Box("WhiteStone", -2.6, 0, -1.4, 2.6, 1.7, 1.4, "d"); k.Box("WoodLight", -2.4, 1.7, -1.2, 2.4, 1.95, 1.2, "d"); } k.F = c; });
    }
    // A pointed rib under a gallery, from the wall to its edge.
    static void ArchUnder(CityKit k, double g, double r0, double r1, double y, double drop) { const int n = 6; double span = r1 - r0; for (int i = 0; i < n; i++) { double a = Math.PI / 2 * i / n, b = Math.PI / 2 * (i + 1) / n; double[] p = Ap(g, r1 - span * Math.Sin(a), y - drop * (1 - Math.Sin(a)) * 1.2 - 0.2), q = Ap(g, r1 - span * Math.Sin(b), y - drop * (1 - Math.Sin(b)) * 1.2 - 0.2); k.Bar("WhiteStone", p, q, 0.9); } }

    // The round tower of the vertical trial: shelves with two faces to stand on, rings of light between them.
    static void InstituteWell(CityKit k)
    {
        KitFrame c = k.F; double r = InstituteShape.TR, h = InstituteShape.THigh; Hoop0(k, "WhiteStone", 57, 393, r, 0, h, 0, 11.2, true); Hoop0(k, "WhiteStone", 33, 57, r, 15, h, 0, 12, true); foreach (double v in new double[] { 24, 40, 62, 80 }) { Hoop0(k, CityKit.Brass, 0, 360, r - 0.15, v, v + 0.4, 0, 11.25, true); Hoop0(k, "LampLit", 0, 360, r - 0.1, v - 0.7, v - 0.3, 0, 11.25, true); }
        for (int i = 0; i < 16; i++) { double g = 45 + 11.25 + i * 22.5; k.F = Side(c, Ap(g, r, 0)[0], 0, Ap(g, r, 0)[2], g + 180); k.Box("Ivory", -0.9, 0, 0, 0.9, h, 0.8, "bd"); if (i % 4 == 1) Chevrons(k, 4.6, 30, 0.12, 1.4, 3, Math.PI / 2); if (i % 4 == 3) Emblem(k, 5.2, 34, 0.2, 0.7); } k.F = c;
        KitFrame flat = new KitFrame(c.O[0], c.O[1] + 0.03, c.O[2], V(-c.W[0], -c.W[1], -c.W[2]), c.U); k.F = flat; k.Disc("MarblePaving", 0, 0, 0, r, 40); k.Ring(CityKit.Brass, 0, 0, 20, 20.4, 0, 0.05, 0, 360, 40, 1); k.Ring("GlowTeal", 0, 0, 7, 7.4, 0, 0.05, 0, 360, 32, 1); k.Ring(CityKit.Brass, 0, 0, 8.4, 8.7, 0, 0.05, 0, 360, 32, 1); k.F = new KitFrame(c.O[0], c.O[1] + h - 0.03, c.O[2], c.W, V(0, -1, 0)); k.Disc("MarblePaving", 0, 0, 0, r, 40); k.Ring(CityKit.Brass, 0, 0, 20, 20.4, 0, 0.05, 0, 360, 40, 1); k.Ring("LampLit", 0, 0, 12, 13, 0, 0.1, 0, 360, 32, 1); k.F = c;
        int nr = 0; foreach (double[] s in InstituteShape.Shelves) { double g0 = s[0] + 45, g1 = s[1] + 45; Bow(k, "MarblePaving", "MarblePaving", "WhiteStone", g0, g1, s[2], s[3] + 0.6, s[4], s[4], s[5], 6); Hoop0(k, "LampLit", g0, g1, s[2] - 0.06, s[4] - s[5] * 0.62, s[4] - s[5] * 0.36, 0, 6, true); double gm = (g0 + g1) / 2, rm = (s[2] + s[3]) / 2; KitFrame up = new KitFrame(c.O[0], c.O[1] + s[4] + 0.03, c.O[2], V(-c.W[0], -c.W[1], -c.W[2]), c.U), down = new KitFrame(c.O[0], c.O[1] + s[4] - s[5] - 0.03, c.O[2], c.W, V(0, -1, 0)); double a = gm * Math.PI / 180, u = Math.Sin(a) * rm, w = Math.Cos(a) * rm; k.F = up; k.Ring("GlowTeal", u, -w, 2.6, 2.9, 0, 0.05, 0, 360, 24, 1); k.Ring(CityKit.Brass, u, -w, 3.6, 3.9, 0, 0.05, 0, 360, 24, 1); k.F = down; k.Ring("GlowTeal", u, w, 2.6, 2.9, 0, 0.05, 0, 360, 24, 1); if (nr == 2) Chevrons(k, u, w, 0.05, 1.3, 3, -a); k.F = c; nr++; if (nr % 2 == 0) Hanging(k, g0 + 9, s[2] + 1, s[4], 5, 3); }
    }
    // The cube of vectors: six faces alike, each with its own number of rings, so that one always knows on which one stands.
    static void InstituteCube(CityKit k)
    {
        KitFrame c = k.F; double h = InstituteShape.Cube; KitFrame mid = Side(c, 0, h, 0, 0); KitFrame[] faces = CubeFaces(mid, h); for (int i = 0; i < 6; i++)
        {
            k.F = faces[i]; bool door = i == 2; string m = i < 2 ? "MarblePaving" : "WhiteStone"; if (door) Gothic(k, m, null, h, h, -h, h, 4.4, -h, -h + 7.4, -3, 0); else k.Face(m, V(-h, -h, 0), V(h, -h, 0), V(h, h, 0), V(-h, h, 0));
            foreach (double e in new double[] { -1, 1 }) { k.Box("Ivory", e * (h - 1) - 1, -h, 0, e * (h - 1) + 1, h, 0.9, "b"); k.Box(CityKit.Brass, e * (h - 2.3) - 0.15, -h, 0, e * (h - 2.3) + 0.15, h, 0.3, "b"); if (!door || e > 0) k.Box("LampLit", -h + 2, e * (h - 1.5) - 0.2, 0, h - 2, e * (h - 1.5) + 0.2, 0.25, "b"); }
            if (door) { foreach (double e in new double[] { -1, 1 }) Emblem(k, e * 13, 2, 0.2, 0.9); continue; } int rings = i == 0 ? 1 : i == 1 ? 2 : i; for (int q = 0; q < rings; q++) k.Ring("GlowTeal", 0, 0, 3 + q * 1.5, 3.35 + q * 1.5, 0, 0.06, 0, 360, 36, 1); k.Ring(CityKit.Brass, 0, 0, 15, 15.4, 0, 0.06, 0, 360, 48, 1);
        }
        foreach (double[] p in InstituteShape.Pads) { k.F = faces[(int)p[0]]; k.Box("Ivory", p[1] - p[3], p[2] - p[4], 0, p[1] + p[3], p[2] + p[4], 0.35, "b"); k.Box(CityKit.Brass, p[1] - p[3] - 0.25, p[2] - p[4] - 0.25, 0, p[1] + p[3] + 0.25, p[2] + p[4] + 0.25, 0.2, "b"); Chevrons(k, p[1], p[2], 0.4, 1.1, 3, 0); }
        k.F = mid; k.Ball("Glass", 0, 0, 0, 3.6, 3.6, 3.6, 18, 12); k.Ball("GlowTeal", 0, 0, 0, 2, 2, 2, 14, 9); Orbit(k, "WhiteStone", 0, 0, 0, 6.6, 0.6, 0.5, 40, 0.4, 0.3, "LampLit"); Orbit(k, CityKit.Brass, 0, 0, 0, 5.2, 0.4, 0.35, 36, -0.7, 1.4, null); foreach (double e in new double[] { -1, 1 }) k.Tube(CityKit.Brass, V(0, e * 3.4, 0), V(0, e * h, 0), 0.25, 0.25, 6, false); k.F = c;
    }
    // Frames on the faces of a cube, w looking in: floor, ceiling, -x, +x, -z, +z. v points up on the walls and north on the floor.
    static KitFrame[] CubeFaces(KitFrame m, double h) { KitFrame[] f = new KitFrame[6]; double[][] n = { V(0, 1, 0), V(0, -1, 0), V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) }, u = { V(0, 0, -1), V(0, 0, 1), V(0, 1, 0), V(0, 1, 0), V(0, 1, 0), V(0, 1, 0) }; for (int i = 0; i < 6; i++) { double[] o = m.Point(V(-n[i][0] * h, -n[i][1] * h, -n[i][2] * h)); f[i] = new KitFrame(o[0], o[1], o[2], m.Turn(u[i]), m.Turn(n[i])); } return f; }
}

// IsleArt: how the ground and the covered walks of the island look (IslePlan.cs says where they are). Boards opened for it:
// GT-DPLAY08 (round plaza of pale stone with orbit lines in brass, balustrades, white arcades, flowers down the great stair),
// GT-DPLAY04 (promenades on terraces above the bay, arched bridge). Everything is drawn in the island's own axes.
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    static readonly KitFrame World0 = KitFrame.Facing(0, 0, 0, 0, false);
    static KitFrame FlatAt(double x, double y, double z) { return new KitFrame(x, y, z, V(0, 0, -1), V(0, 1, 0)); } // u east, v north, w up: for rings on the ground
    static double[] P3(double[] p, double up) { return V(p[0], p[1] + up, p[2]); }

    static void IsleArt(CityKit k, WardPlan plan, WardPiece p, Style s)
    {
        k.F = World0; object v; switch (p.Look)
        {
            case "isle.street": StreetArt(k, plan, (IsleStreet)p.More["street"]); break;
            case "isle.place": PlaceArt(k, plan, (IsleNode)p.More["node"], s); break;
            case "isle.lane": LaneArt(k, (IsleLine)p.More["line"], (double)p.More["from"], (double)p.More["to"], (double)p.More["side"], (double)p.More["half"], (List<double[]>)p.More["columns"], (string)p.More["style"], (string)p.More["closed"] == "True"); break;
            case "isle.basins": if (p.More.TryGetValue("street", out v)) BasinArt(k, (IsleStreet)v); break;
        }
        k.F = World0;
    }

    // --- paving ------------------------------------------------------------------------------------------------------------------

    // A street from place to place: kerbs, a paved middle, a paler lane under the cover, flanks that go into the hillside. Its ends
    // follow the round rim of the places they meet.
    static void StreetArt(CityKit k, WardPlan plan, IsleStreet s)
    {
        IsleLine l = s.Line; double half = s.Wide / 2, all = l.Length; bool stair = s.Kind == "stair"; double step = distant ? 12 : stair ? 3.4 : 4.2; int n = Math.Max(2, (int)Math.Round(all / step)); List<double> cut = new List<double>(); List<string> of = new List<string>(); List<double[]> lanes = WardPlan.LanesOf(s);
        double k0 = 1.3; bool left = false, right = false; foreach (double[] a in lanes) if (a[1] < 0) left = true; else right = true; Action<double, string> to = delegate(double u, string m) { cut.Add(u); of.Add(m); };
        cut.Add(-half); if (left) { to(-half + s.CoverWide - 0.5, "MarblePaving"); to(-half + s.CoverWide + 0.5, "WhiteStone"); } else to(-half + k0, "WhiteStone"); double c0 = cut[cut.Count - 1], c1 = right ? half - s.CoverWide - 0.5 : half - k0; int parts = distant ? 1 : 4; for (int i = 1; i <= parts; i++) to(c0 + (c1 - c0) * i / parts, "StonePaving"); if (right) { to(half - s.CoverWide + 0.5, "WhiteStone"); to(half, "MarblePaving"); } else to(half, "WhiteStone");
        double[] from = new double[cut.Count], till = new double[cut.Count]; for (int c = 0; c < cut.Count; c++) { from[c] = End(l, cut[c], s.From, false); till[c] = End(l, cut[c], s.To, true); }
        double[][] was = null; for (int i = 0; i <= n; i++)
        {
            double[][] row = new double[cut.Count][]; for (int c = 0; c < cut.Count; c++) row[c] = l.Off(from[c] + (till[c] - from[c]) * i / n, cut[c]);
            if (was != null)
            {
                for (int c = 0; c + 1 < cut.Count; c++)
                {
                    if (!stair || distant) { k.Face(of[c], P3(was[c], 0), P3(was[c + 1], 0), P3(row[c + 1], 0), P3(row[c], 0)); continue; }
                    double a = (was[c][1] + row[c][1]) / 2, b = (was[c + 1][1] + row[c + 1][1]) / 2, y = (a + b) / 2; double[] q0 = V(was[c][0], y, was[c][2]), q1 = V(was[c + 1][0], y, was[c + 1][2]), q2 = V(row[c + 1][0], y, row[c + 1][2]), q3 = V(row[c][0], y, row[c][2]); k.Face(of[c], q0, q1, q2, q3); // a tread; its riser stands at the lower end
                    double next = Math.Abs(row[c][1] - was[c][1]); if (next < 0.02) continue; if (row[c][1] > was[c][1]) k.Face("WhiteStone", V(q1[0], y - next, q1[2]), V(q0[0], y - next, q0[2]), q0, q1); else k.Face("WhiteStone", V(q3[0], y - next, q3[2]), V(q2[0], y - next, q2[2]), q2, q3);
                }
                int e = cut.Count - 1; double mid = (from[0] + (till[0] - from[0]) * (i - 0.5) / n); Flank(k, plan, was[0], row[0], 1, OnBridgeAt(s, mid)); Flank(k, plan, row[e], was[e], 1, OnBridgeAt(s, mid));
            }
            was = row;
        }
        foreach (double[] b in s.Bridges) BridgeArt(k, s, b); if (distant) return;
        if (!stair && s.Wide >= 26 && s.Kind != "grand") for (double a = 24; a < all - 18; a += 44) { double[] q = l.Off(a, lanes.Count == 1 ? -lanes[0][1] * s.CoverWide / 2 : 0); double slope = (l.At(a + 3)[1] - l.At(a - 3)[1]) / 6; Inlay(k, q, slope, 5.2); }
    }
    static bool OnBridgeAt(IsleStreet s, double a) { foreach (double[] b in s.Bridges) if (a > b[0] - 2 && a < b[1] + 2) return true; return false; }
    // Where the strip `side` studs beside the line meets the rim of the place it runs into.
    static double End(IsleLine l, double side, IsleNode n, bool last) { double r = n.R - 0.02; for (double a = 0; a < Math.Min(l.Length / 2, 24); a += 0.1) { double at = last ? l.Length - a : a; double[] p = l.Off(at, side); if (Math.Sqrt((p[0] - n.X) * (p[0] - n.X) + (p[2] - n.Z) * (p[2] - n.Z)) >= r) return at; } return last ? l.Length : 0; }
    // The stone side of a street between two points of its edge, seen from outside.
    static void Flank(CityKit k, WardPlan plan, double[] a, double[] b, double out_, bool bridge)
    {
        double dx = b[0] - a[0], dz = b[2] - a[2], d = Math.Sqrt(dx * dx + dz * dz); if (d < 0.05) return; double nx = dz / d, nz = -dx / d; // a to b with the street on the right hand side of who walks it backwards: outwards is (nx, nz)
        double deep = bridge ? 1.2 : Math.Max(3.2, Math.Min(26, plan.Land.Drop((a[0] + b[0]) / 2 + nx * 3, (a[2] + b[2]) / 2 + nz * 3, (a[1] + b[1]) / 2) + 3)); if (!bridge && !plan.Land.LandAt((a[0] + b[0]) / 2 + nx * 3, (a[2] + b[2]) / 2 + nz * 3)) deep = 14;
        k.Face("IvoryStone", V(a[0], a[1] - deep, a[2]), V(b[0], b[1] - deep, b[2]), V(b[0], b[1] - 0.8, b[2]), V(a[0], a[1] - 0.8, a[2])); double q = 0.3; double[] a1 = V(a[0] + nx * q, a[1] - 0.85, a[2] + nz * q), b1 = V(b[0] + nx * q, b[1] - 0.85, b[2] + nz * q), a2 = V(a[0] + nx * q, a[1] + 0.06, a[2] + nz * q), b2 = V(b[0] + nx * q, b[1] + 0.06, b[2] + nz * q); k.Face("WhiteStone", a1, b1, b2, a2); k.Face("WhiteStone", V(a[0] - nx * q, a[1] + 0.06, a[2] - nz * q), a2, b2, V(b[0] - nx * q, b[1] + 0.06, b[2] - nz * q)); if (!distant) k.Face("WhiteStone", V(a[0], a[1] - 0.85, a[2]), V(b[0], b[1] - 0.85, b[2]), b1, a1);
    }
    // One arch of stone over the water, its foot in both banks.
    static void BridgeArt(CityKit k, IsleStreet s, double[] b)
    {
        IsleLine l = s.Line; double from = b[0] - 3, to = b[1] + 3, mid = (from + to) / 2, reach = (to - from) / 2; int n = distant ? 6 : 14; Func<double, double> low = delegate(double a) { double t = (a - mid) / reach; return -2 - 8.5 * t * t; };
        foreach (double e in new double[] { -1, 1 }) for (int i = 0; i < n; i++)
            {
                double a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n; double[] p = l.Off(a0, e * (s.Wide / 2 + 0.25)), q = l.Off(a1, e * (s.Wide / 2 + 0.25)); double[] m0 = P3(p, low(a0)), m1 = P3(q, low(a1)), m2 = P3(q, -0.8), m3 = P3(p, -0.8); if (e > 0) k.Face("IvoryStone", m1, m0, m3, m2); else k.Face("IvoryStone", m0, m1, m2, m3); if (distant) continue;
                p = l.Off(a0, e * (s.Wide / 2 + 0.55)); q = l.Off(a1, e * (s.Wide / 2 + 0.55)); m0 = P3(p, low(a0) - 0.1); m1 = P3(q, low(a1) - 0.1); m2 = P3(q, low(a1) + 1); m3 = P3(p, low(a0) + 1); if (e > 0) k.Face("WhiteStone", m1, m0, m3, m2); else k.Face("WhiteStone", m0, m1, m2, m3);
            }
        for (int i = 0; i < n; i++) { double a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n, h = s.Wide / 2 + 0.55; k.Face("WhiteStone", P3(l.Off(a0, -h), low(a0)), P3(l.Off(a1, -h), low(a1)), P3(l.Off(a1, h), low(a1)), P3(l.Off(a0, h), low(a0))); }
    }
    // Two orbits and their sun, in brass, let into the paving.
    static void Inlay(CityKit k, double[] at, double slope, double r)
    {
        double l = Math.Sqrt(1 + slope * slope), dx = at[3], dz = at[4]; double[] ahead = V(dx / l, slope / l, dz / l), up = V(-dx * slope / l, 1 / l, -dz * slope / l); k.F = new KitFrame(at[0], at[1] + 0.02, at[2], ahead, up); k.Ring("WhiteStone", 0, 0, r - 0.8, r, 0, 0.03, 0, 360, 28, 1); k.Ring(CityKit.Brass, 0, 0, r - 1.25, r - 1.0, 0, 0.05, 0, 360, 28, 1); k.Ring(CityKit.Brass, 0, 0, r * 0.45, r * 0.5, 0, 0.05, 0, 360, 20, 1.35); k.Colour("#2f7577"); k.Disc(CityKit.Paint, 0, 0, 0.05, r * 0.2, 16); k.Ring(CityKit.Brass, 0, 0, r * 0.2, r * 0.25, 0, 0.06, 0, 360, 16, 1); k.F = World0;
    }

    static void PlaceArt(CityKit k, WardPlan plan, IsleNode n, Style s)
    {
        double r = n.R; int m = distant ? 24 : r > 40 ? 64 : 40; bool big = r > 40; double[] cover = WardPlan.CoverOf(n); double lane = r - 10.4; string floor = big ? "MarblePaving" : "StonePaving"; k.F = World0; double[] rs = big ? new double[] { 0, r * 0.3, r * 0.3 + 0.9, lane * 0.76, lane * 0.76 + 0.9, lane - 0.9, lane, r - 1.3, r } : new double[] { 0, lane * 0.62, lane * 0.62 + 0.7, lane - 0.8, lane, r - 1.2, r }; string[] of = big ? new string[] { "StonePaving", "WhiteStone", floor, "WhiteStone", "StonePaving", "WhiteStone", "MarblePaving", "WhiteStone" } : new string[] { floor, "WhiteStone", floor, "WhiteStone", "MarblePaving", "WhiteStone" };
        for (int q = 0; q + 1 < rs.Length; q++) for (int i = 0; i < m; i++) { double g0 = i * 2 * Math.PI / m, g1 = (i + 1) * 2 * Math.PI / m; double[] a = V(n.X + Math.Cos(g0) * rs[q], n.Y, n.Z + Math.Sin(g0) * rs[q]), b = V(n.X + Math.Cos(g1) * rs[q], n.Y, n.Z + Math.Sin(g1) * rs[q]), c = V(n.X + Math.Cos(g1) * rs[q + 1], n.Y, n.Z + Math.Sin(g1) * rs[q + 1]), d = V(n.X + Math.Cos(g0) * rs[q + 1], n.Y, n.Z + Math.Sin(g0) * rs[q + 1]); if (rs[q] == 0) k.Face(of[q], a, c, d); else k.Face(of[q], a, b, c, d); }
        for (int i = 0; i < m; i++)
        {
            double g0 = i * 2 * Math.PI / m, g1 = (i + 1) * 2 * Math.PI / m, gm = (g0 + g1) / 2, x = n.X + Math.Cos(gm) * (r + 3), z = n.Z + Math.Sin(gm) * (r + 3), deep = plan.Land.LandAt(x, z) ? Math.Max(3.5, Math.Min(30, plan.Land.Drop(x, z, n.Y) + 3)) : 24; double[] a = V(n.X + Math.Cos(g0) * r, n.Y, n.Z + Math.Sin(g0) * r), b = V(n.X + Math.Cos(g1) * r, n.Y, n.Z + Math.Sin(g1) * r);
            k.Face("IvoryStone", P3(b, -deep), P3(a, -deep), P3(a, -0.8), P3(b, -0.8)); double o = (r + 0.35) / r; double[] a1 = V(n.X + Math.Cos(g0) * r * o, n.Y, n.Z + Math.Sin(g0) * r * o), b1 = V(n.X + Math.Cos(g1) * r * o, n.Y, n.Z + Math.Sin(g1) * r * o); k.Face("WhiteStone", P3(b1, -0.9), P3(a1, -0.9), P3(a1, 0.05), P3(b1, 0.05)); k.Face("WhiteStone", P3(a, 0.05), P3(b, 0.05), P3(b1, 0.05), P3(a1, 0.05)); if (distant || deep < 9 || i % 2 == 1) continue;
            k.F = new KitFrame(a[0], a[1], a[2], V(0, 1, 0), V(Math.Cos(g0), 0, Math.Sin(g0))); k.Box("IvoryStone", -0.8, -deep, 0, 0.8, -1.4, 0.9, "bdt"); k.Box("WhiteStone", -1, -1.9, 0, 1, -1.2, 1.15, "b"); k.F = World0;
        }
        if (distant) return; k.F = FlatAt(n.X, n.Y, n.Z); k.Ring(CityKit.Brass, 0, 0, lane - 1.6, lane - 1.35, 0, 0.05, 0, 360, m, 1);
        if (big) { k.Ring(CityKit.Brass, 0, 0, lane * 0.76 + 1.5, lane * 0.76 + 1.8, 0, 0.05, 0, 360, m, 1); for (int i = 0; i < 16; i++) { double g = i * Math.PI / 8, c = Math.Cos(g), d = Math.Sin(g), r0 = r * 0.3 + 1.6, r1 = lane * (i % 2 == 0 ? 0.74 : 0.6), w = i % 2 == 0 ? 1.7 : 1.0; k.Face(i % 2 == 0 ? "WhiteStone" : CityKit.Brass, V(c * r1, d * r1, 0.035), V(-d * w + c * (r0 + 5), c * w + d * (r0 + 5), 0.035), V(c * r0, d * r0, 0.035), V(d * w + c * (r0 + 5), -c * w + d * (r0 + 5), 0.035)); } }
        if (WardPlan.Str(n.O, "center", "") == "Compass") { double q = r * 0.42; for (int i = 0; i < 3; i++) k.Ring(CityKit.Brass, 0, 0, q * (0.55 + i * 0.22), q * (0.55 + i * 0.22) + 0.3, 0.03, 0.06, 0, 360, 48, 1); for (int i = 0; i < 16; i++) { double g = i * Math.PI / 8 + Math.PI / 2, c = Math.Cos(g), d = Math.Sin(g), len = q * (i % 4 == 0 ? 1.15 : i % 2 == 0 ? 0.85 : 0.6), w = q * (i % 2 == 0 ? 0.1 : 0.05); if (i % 2 == 0) k.Colour(i == 0 ? "#c79a4b" : "#2f7577"); else k.Colour("#d8c9a8"); k.Face(CityKit.Paint, V(c * len, d * len, 0.07), V(-d * w, c * w, 0.07), V(0, 0, 0.07)); k.Dim(0.8); k.Face(CityKit.Paint, V(c * len, d * len, 0.07), V(0, 0, 0.07), V(d * w, -c * w, 0.07)); } k.Ball(CityKit.Brass, 0, 0, 0, 1.4, 1.4, 0.3, 16, 4); }
        k.F = World0;
    }

    // --- the covered walks --------------------------------------------------------------------------------------------------------------

    // stone: white columns, round arches between them, a shallow roof of teal tiles. pergola: slim columns, timber and glass with green on it.
    static void LaneArt(CityKit k, IsleLine l, double from, double to, double side, double half, List<double[]> columns, string style, bool closed)
    {
        bool wood = style == "pergola"; double under = 11, step = distant ? 10 : 4.4; int n = Math.Max(2, (int)Math.Round((to - from) / step)); double edge = half + 0.55, beam = wood ? 0.9 : 1.5, eave = under + beam, ridge = eave + (wood ? 0.45 : 1.25); Func<double, double, double, double[]> at = delegate(double a, double t, double v) { double[] p = l.Off(a, side + t); return V(p[0], p[1] + v, p[2]); };
        for (int i = 0; i < n; i++)
        {
            double a = from + (to - from) * i / n, b = from + (to - from) * (i + 1) / n; Action<string, double, double, double, double> strip = delegate(string m, double t0, double v0, double t1, double v1) { k.Face(m, at(a, t0, v0), at(a, t1, v1), at(b, t1, v1), at(b, t0, v0)); }; // seen from above when t0 < t1
            string top = wood ? "Glass" : "RoofTeal"; strip(top, -edge, eave, 0, ridge); strip(top, 0, ridge, edge, eave); if (distant) { strip("WhiteStone", -edge, under, -edge, eave); strip("WhiteStone", edge, eave, edge, under); continue; }
            if (wood) { strip("GlassBelow", 0, ridge - 0.05, -edge, eave - 0.05); strip("GlassBelow", edge, eave - 0.05, 0, ridge - 0.05); } else strip("WoodLight", half, under + 0.05, -half, under + 0.05);
            foreach (double e in new double[] { -1, 1 }) { double t0 = e * (half - 0.55), t1 = e * edge; string m = "WhiteStone"; if (e > 0) { strip(m, t0, under - 0.1, t0, eave); strip(m, t1, eave + 0.12, t1, under - 0.1); strip(m, t1, under - 0.1, t0, under - 0.1); strip(m, t0, eave + 0.12, t1, eave + 0.12); } else { strip(m, t0, eave, t0, under - 0.1); strip(m, t1, under - 0.1, t1, eave + 0.12); strip(m, t0, under - 0.1, t1, under - 0.1); strip(m, t1, eave + 0.12, t0, eave + 0.12); } }
            if (!wood) { k.Bar(CityKit.Copper, at(a, 0, ridge + 0.04), at(b, 0, ridge + 0.04), 0.3); foreach (double e in new double[] { -1, 1 }) k.Bar(CityKit.Brass, at(a, e * (edge + 0.08), under + 0.45), at(b, e * (edge + 0.08), under + 0.45), 0.13); k.Bar("LampLit", at(a, half - 0.7, under - 0.02), at(b, half - 0.7, under - 0.02), 0.16); if (i % 2 == 0) { k.Bar("WhiteStone", at(a, -half, under - 0.12), at(a, half, under - 0.12), 0.42); } }
            else { k.Bar(CityKit.Petrol, at(a, 0, ridge), at(b, 0, ridge), 0.22); for (int q = 0; q < 2; q++) { double c = a + (b - a) * (q + 0.5) / 2; k.Bar("WoodLight", at(c, -edge - 0.7, eave - 0.25), at(c, edge + 0.7, eave - 0.25), 0.34); } if (i % 3 == 1) { double t = k.Lot(-half * 0.6, half * 0.6); double[] p = at((a + b) / 2, t, ridge + 0.1); k.Crown(p[0], p[1], p[2], 2.4, 0.7, 2.4, 9, 1.0, i % 2 == 0 ? CityKit.Fresh : CityKit.Olive, 0); if (i % 2 == 0) for (int q = 0; q < 4; q++) { double[] f = at((a + b) / 2 + k.Lot(-2, 2), t + k.Lot(-1.6, 1.6), ridge + 0.75); k.Bush(f[0], f[1], f[2], 0.6, "#e9a0b4"); } } }
        }
        // columns, and an arch from each to the next one on the same side
        foreach (double e in new double[] { -1, 1 })
        {
            List<double[]> row = columns.FindAll(delegate(double[] c) { return c[1] * e > 0; }); row.Sort(delegate(double[] a, double[] b) { return a[0].CompareTo(b[0]); }); foreach (double[] c in row) Column(k, at(c[0], c[1], 0), l.At(c[0]), wood);
            if (distant) continue; for (int i = 0; i < row.Count; i++)
            {
                double[] a = row[i], b = row[(i + 1) % row.Count]; double end = b[0]; if (i + 1 == row.Count) { if (!closed || row.Count < 3) continue; end += to - from; } double gap = end - a[0], t = a[1]; if (gap < 2.2 || gap > 27) continue; Func<double, double> wrap = delegate(double q) { return closed ? from + (q - from) % (to - from) : q; };
                double x0 = a[0] + 0.5, x1 = end - 0.5, r = (x1 - x0) / 2, rise = Math.Min(wood ? 1.6 : 3.1, r * 0.8), spring = under - 0.15 - rise; int steps = gap > 14 ? 12 : wood ? 4 : 6;
                for (int q = 0; q < steps; q++)
                {
                    double g0 = Math.PI - Math.PI * q / steps, g1 = Math.PI - Math.PI * (q + 1) / steps, u0 = (x0 + x1) / 2 + Math.Cos(g0) * r, u1 = (x0 + x1) / 2 + Math.Cos(g1) * r, v0 = spring + Math.Sin(g0) * rise, v1 = spring + Math.Sin(g1) * rise; const double w = 0.36; double[] n0 = at(wrap(u0), t - w, v0), n1 = at(wrap(u1), t - w, v1), n2 = at(wrap(u1), t - w, under), n3 = at(wrap(u0), t - w, under), f0 = at(wrap(u0), t + w, v0), f1 = at(wrap(u1), t + w, v1), f2 = at(wrap(u1), t + w, under), f3 = at(wrap(u0), t + w, under);
                    k.Face("Ivory", n0, n1, n2, n3); k.Face("Ivory", f1, f0, f3, f2); k.Face("WhiteStone", f0, f1, n1, n0);
                }
            }
        }
        if (distant) return; double every = wood ? 17 : 13; int lamps = Math.Max(1, (int)Math.Round((to - from) / every)); for (int i = 0; i < lamps; i++) { double[] p = at(from + (to - from) * (i + 0.5) / lamps, 0, under); k.F = Side(World0, p[0], p[1], p[2], 0); k.Lantern(0, 0, 0, 0.7, 0.8); k.F = World0; }
    }
    static void Column(CityKit k, double[] at, double[] line, bool wood)
    {
        if (distant) { k.F = Side(World0, at[0], at[1], at[2], 0); k.Box("WhiteStone", -0.5, -1, -0.5, 0.5, 11, 0.5, "dt"); k.F = World0; return; }
        k.F = Side(World0, at[0], at[1], at[2], Math.Atan2(line[3], line[4]) * 180 / Math.PI); double r = wood ? 0.34 : 0.55; k.Box("WhiteStone", -r - 0.4, -1.5, -r - 0.4, r + 0.4, 0.7, r + 0.4, "d"); int sides = wood ? 7 : 9;
        k.Tube("WhiteStone", V(0, 0.7, 0), V(0, 1.05, 0), r + 0.32, r + 0.12, sides, false); k.Tube(wood ? CityKit.Petrol : "WhiteStone", V(0, 1.05, 0), V(0, 7.6, 0), r + 0.04, r * 0.86, sides, false); k.Tube(CityKit.Brass, V(0, 7.6, 0), V(0, 7.85, 0), r + 0.12, r + 0.12, sides, false); k.Tube("WhiteStone", V(0, 7.85, 0), V(0, 8.5, 0), r * 0.9, r + 0.38, sides, false); k.Box("WhiteStone", -r - 0.42, 8.5, -r - 0.42, r + 0.42, 8.9, r + 0.42); k.Box("WhiteStone", -r * 0.85, 8.9, -r * 0.7, r * 0.85, 11, r * 0.7, "dt"); k.F = World0;
    }

    // --- the stair of water -------------------------------------------------------------------------------------------------------------------

    static void BasinArt(CityKit k, IsleStreet s)
    {
        List<double[]> all = WardPlan.BasinsOf(s); foreach (double[] b in all)
        {
            double[] p = s.Line.At((b[0] + b[1]) / 2); bool up = s.Line.At(b[1])[1] > s.Line.At(b[0])[1]; double low = Math.Min(s.Line.At(b[0])[1], s.Line.At(b[1])[1]), len = (b[1] - b[0]) / 2, tall = b[2] - low, turn = Math.Atan2(p[3], p[4]) * 180 / Math.PI + (up ? 180 : 0); k.F = Side(World0, p[0], low, p[2], turn); // its front looks down the hill
            k.Box("IvoryStone", -5, -1.5, -len, 5, tall, len, "dt"); foreach (double e in new double[] { -1, 1 }) { k.Box("WhiteStone", e < 0 ? -5.3 : 4.3, tall, -len - 0.2, e < 0 ? -4.3 : 5.3, tall + 0.45, len + 0.2, "d"); k.Box("WhiteStone", e < 0 ? -2.7 : 2.1, tall - 0.4, -len, e < 0 ? -2.1 : 2.7, tall + 0.35, len, "d"); k.Face("Foliage", V(e < 0 ? -4.3 : 2.7, tall + 0.15, len), V(e < 0 ? -2.7 : 4.3, tall + 0.15, len), V(e < 0 ? -2.7 : 4.3, tall + 0.15, -len), V(e < 0 ? -4.3 : 2.7, tall + 0.15, -len)); }
            k.Box("WhiteStone", -5.3, tall, -len - 0.3, 5.3, tall + 0.45, -len + 0.6, "d"); foreach (double e in new double[] { -1, 1 }) k.Box("WhiteStone", e < 0 ? -5.3 : 2.1, tall, len - 0.6, e < 0 ? -2.1 : 5.3, tall + 0.45, len + 0.3, "d"); k.Face("Water", V(-2.1, tall + 0.05, len + 0.1), V(2.1, tall + 0.05, len + 0.1), V(2.1, tall + 0.05, -len), V(-2.1, tall + 0.05, -len)); if (distant) continue;
            Cascade(k, -1.9, 1.9, tall + 0.02, len + 0.25, tall - 0.3, 0.7); k.Box("WhiteStone", -3, -0.2, len, 3, 0.35, len + 2.2, "d"); k.Face("Water", V(-2.6, 0.4, len + 1.9), V(2.6, 0.4, len + 1.9), V(2.6, 0.4, len + 0.1), V(-2.6, 0.4, len + 0.1)); string[] blooms = { "#e9a0b4", "#f3ead6", "#d9567a", "#a9b6e6", "#f0c35a" };
            Little(k, delegate { foreach (double e in new double[] { -1, 1 }) for (double w = -len + 0.9; w < len - 0.7; w += 1.25) k.Bush(e * 3.5 + k.Lot(-0.25, 0.25), tall + 0.35, w, k.Lot(0.62, 0.88), blooms[k.Pick(5)]); foreach (double e in new double[] { -1, 1 }) { double[] c = { e * 4.8, tall + 0.45, len }; k.Box("WhiteStone", c[0] - 0.6, c[1], c[2] - 0.6, c[0] + 0.6, c[1] + 0.9, c[2] + 0.6, "d"); k.Ball(CityKit.Brass, c[0], c[1] + 1.4, c[2], 0.55, 0.55, 0.55, 8, 6); } });
        }
        k.F = World0;
    }
}

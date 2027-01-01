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
            case "isle.lane": LaneArt(k, (IsleLine)p.More["line"], (double)p.More["side"], (double)p.More["half"], (int)p.More["street"], (List<double[]>)p.More["bays"], (string)p.More["style"], (string)p.More["closed"] == "True", (string)p.More["gala"] == "True"); break;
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
                    double next = Math.Abs(row[c][1] - was[c][1]); if (next < 0.02) continue; if (row[c][1] > was[c][1]) k.Face("WhiteStone", V(q0[0], y - next, q0[2]), V(q1[0], y - next, q1[2]), q1, q0); else k.Face("WhiteStone", V(q2[0], y - next, q2[2]), V(q3[0], y - next, q3[2]), q3, q2);
                }
                int e = cut.Count - 1; double mid = (from[0] + (till[0] - from[0]) * (i - 0.5) / n); Flank(k, plan, was[0], row[0], 1, OnBridgeAt(s, mid)); Flank(k, plan, row[e], was[e], 1, OnBridgeAt(s, mid));
            }
            was = row;
        }
        foreach (bool last in new bool[] { false, true }) // up to the round kerb of the place, which curves away from the first and last row
        {
            IsleNode at = last ? s.To : s.From; double[] e0 = l.At(last ? all : 0), e1 = l.At(last ? Math.Max(0, all - 3) : Math.Min(all, 3)); double dx = e0[0] - e1[0], dz = e0[2] - e1[2], d = Math.Sqrt(dx * dx + dz * dz); if (d < 0.1) continue; dx /= d; dz /= d; double[][] outer = new double[cut.Count][], inner = new double[cut.Count][];
            for (int c = 0; c < cut.Count; c++) { double[] p = l.Off(last ? till[c] : from[c], cut[c]); double rx = p[0] - at.X, rz = p[2] - at.Z, b = rx * dx + rz * dz, q = rx * rx + rz * rz - (at.R + 0.05) * (at.R + 0.05), t = q <= 0 || b * b < q ? 0 : Math.Min(14, -b - Math.Sqrt(b * b - q)); outer[c] = p; inner[c] = t <= 0.03 ? null : V(p[0] + dx * t, at.Y + 0.01, p[2] + dz * t); }
            for (int c = 0; c + 1 < cut.Count; c++) { if (inner[c] == null && inner[c + 1] == null) continue; double[] a = inner[c] ?? P3(outer[c], 0), b = inner[c + 1] ?? P3(outer[c + 1], 0); if (last) k.Face(of[c], P3(outer[c], 0), P3(outer[c + 1], 0), b, a); else k.Face(of[c], a, b, P3(outer[c + 1], 0), P3(outer[c], 0)); }
        }
        foreach (double[] b in s.Bridges) if (WardPlan.IsViaduct(s, b)) ViaductArt(k, s, b); else BridgeArt(k, s, b); if (distant) return;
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
        k.Face("IvoryStone", V(b[0], b[1] - deep, b[2]), V(a[0], a[1] - deep, a[2]), V(a[0], a[1] - 0.8, a[2]), V(b[0], b[1] - 0.8, b[2])); double q = 0.3; double[] a1 = V(a[0] + nx * q, a[1] - 0.85, a[2] + nz * q), b1 = V(b[0] + nx * q, b[1] - 0.85, b[2] + nz * q), a2 = V(a[0] + nx * q, a[1] + 0.06, a[2] + nz * q), b2 = V(b[0] + nx * q, b[1] + 0.06, b[2] + nz * q); k.Face("WhiteStone", b1, a1, a2, b2); k.Face("WhiteStone", V(b[0] - nx * q, b[1] + 0.06, b[2] - nz * q), b2, a2, V(a[0] - nx * q, a[1] + 0.06, a[2] - nz * q)); if (!distant) k.Face("WhiteStone", a1, b1, V(b[0], b[1] - 0.85, b[2]), V(a[0], a[1] - 0.85, a[2]));
    }
    // One arch of stone over the water, its foot in both banks.
    static void BridgeArt(CityKit k, IsleStreet s, double[] b)
    {
        bool great = b.Length > 2; IsleLine l = s.Line; double from = b[0] - 3, to = b[1] + 3, mid = (from + to) / 2, reach = (to - from) / 2; int n = great ? distant ? 10 : 24 : distant ? 6 : 14; Func<double, double> low = delegate(double a) { return WardPlan.ArchLow(b, a); };
        foreach (double e in new double[] { -1, 1 }) for (int i = 0; i < n; i++)
            {
                double a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n; double[] p = l.Off(a0, e * (s.Wide / 2 + 0.25)), q = l.Off(a1, e * (s.Wide / 2 + 0.25)); double[] m0 = P3(p, low(a0)), m1 = P3(q, low(a1)), m2 = P3(q, -0.8), m3 = P3(p, -0.8); if (e < 0) k.Face("IvoryStone", m1, m0, m3, m2); else k.Face("IvoryStone", m0, m1, m2, m3); if (distant) continue;
                p = l.Off(a0, e * (s.Wide / 2 + 0.55)); q = l.Off(a1, e * (s.Wide / 2 + 0.55)); m0 = P3(p, low(a0) - 0.1); m1 = P3(q, low(a1) - 0.1); m2 = P3(q, low(a1) + 1); m3 = P3(p, low(a0) + 1); if (e < 0) k.Face("WhiteStone", m1, m0, m3, m2); else k.Face("WhiteStone", m0, m1, m2, m3);
            }
        for (int i = 0; i < n; i++) { double a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n, h = s.Wide / 2 + 0.55; k.Face("WhiteStone", P3(l.Off(a0, -h), low(a0)), P3(l.Off(a1, -h), low(a1)), P3(l.Off(a1, h), low(a1)), P3(l.Off(a0, h), low(a0))); }
        if (!great || distant) return; // over a rift: a cornice, a hem of brass along the arch, pilasters over its shoulders and the orbit in its crown
        foreach (double e in new double[] { -1, 1 })
        {
            double h = s.Wide / 2 + 0.25; for (int i = 0; i < n; i++)
            {
                double a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n; Action<string, double, double, double, double, double> strip = delegate(string m, double o0, double o1, double y0, double y1, double turn) { double[] p0 = P3(l.Off(a0, e * (h + o0)), y0), p1 = P3(l.Off(a1, e * (h + o0)), y0 + turn), p2 = P3(l.Off(a1, e * (h + o1)), y1 + turn), p3 = P3(l.Off(a0, e * (h + o1)), y1); if (e < 0) k.Face(m, p1, p0, p3, p2); else k.Face(m, p0, p1, p2, p3); };
                strip("WhiteStone", 0, 0.9, -2.6, -2.0, 0); strip("WhiteStone", 0.9, 0.9, -2.0, -1.5, 0); strip("WhiteStone", 0.9, 0, -1.5, -1.5, 0); double rise = low(a1) - low(a0); strip(CityKit.Brass, 0.42, 0.42, low(a0) + 1.05, low(a0) + 1.4, rise);
            }
            foreach (double t in new double[] { -0.86, -0.62, 0.62, 0.86 }) { double a = mid + reach * t, deep = low(a) + 1.2; if (deep > -5) continue; double[] p = l.Off(a, e * h); k.F = new KitFrame(p[0], p[1], p[2], V(0, 1, 0), V(-p[4] * e, 0, p[3] * e)); k.Box("WhiteStone", -0.9, deep, 0, 0.9, -2.4, 0.55, "bd"); k.Box(CityKit.Brass, -1.05, -3.4, 0, 1.05, -3.0, 0.7, "d"); }
            { double[] p = l.Off(mid, e * (h + 0.3)); k.F = new KitFrame(p[0], p[1] - 3.1, p[2], V(0, 1, 0), V(-p[4] * e, 0, p[3] * e)); k.Lathe("WhiteStone", V(0, 0, 0), V(0, 0, 1), 20, V(0, 0, 0), V(2.3, 0, 0), V(2.3, 0.5, 0), V(1.9, 0.7, 0), V(0, 0.7, 0)); k.Colour("#2f7577"); k.Disc(CityKit.Paint, 0, 0, 0.74, 1.75, 20); k.Ring(CityKit.Brass, 0, 0, 1.75, 2.0, 0.6, 0.95, 0, 360, 20, 1); k.Ring(CityKit.Brass, 0, 0, 1.0, 1.2, 0.74, 0.95, 0, 360, 18, 0.45); k.Ball(CityKit.Brass, 0, 0, 0.8, 0.5, 0.5, 0.3, 10, 5); }
            k.F = World0;
        }
    }
    // Two orbits and their sun, in brass, let into the paving.
    static void Inlay(CityKit k, double[] at, double slope, double r)
    {
        double l = Math.Sqrt(1 + slope * slope), dx = at[3], dz = at[4]; double[] ahead = V(dx / l, slope / l, dz / l), up = V(-dx * slope / l, 1 / l, -dz * slope / l); k.F = new KitFrame(at[0], at[1] + 0.02, at[2], ahead, up); k.Ring("WhiteStone", 0, 0, r - 0.8, r, 0, 0.03, 0, 360, 28, 1); k.Ring(CityKit.Brass, 0, 0, r - 1.25, r - 1.0, 0, 0.05, 0, 360, 28, 1); k.Ring(CityKit.Brass, 0, 0, r * 0.45, r * 0.5, 0, 0.05, 0, 360, 20, 1.35); k.Colour("#2f7577"); k.Disc(CityKit.Paint, 0, 0, 0.05, r * 0.2, 16); k.Ring(CityKit.Brass, 0, 0, r * 0.2, r * 0.25, 0, 0.06, 0, 360, 16, 1); k.F = World0;
    }

    static void PlaceArt(CityKit k, WardPlan plan, IsleNode n, Style s)
    {
        double r = n.R; int m = distant ? 24 : r > 40 ? 64 : 40; bool big = r > 40; double[] cover = WardPlan.CoverOf(n); double lane = r - 10.4; string floor = big ? "MarblePaving" : "StonePaving"; k.F = World0; double[] rs = big ? new double[] { 0, r * 0.3, r * 0.3 + 0.9, r * 0.45, r * 0.45 + 0.7, lane * 0.76, lane * 0.76 + 0.9, lane - 0.9, lane, r - 1.3, r } : new double[] { 0, lane * 0.62, lane * 0.62 + 0.7, lane - 0.8, lane, r - 1.2, r }; string[] of = big ? new string[] { "StonePaving", "WhiteStone", floor, "WhiteStone", floor, "WhiteStone", "StonePaving", "WhiteStone", "MarblePaving", "WhiteStone" } : new string[] { floor, "WhiteStone", floor, "WhiteStone", "MarblePaving", "WhiteStone" };
        for (int q = 0; q + 1 < rs.Length; q++) for (int i = 0; i < m; i++) { double g0 = i * 2 * Math.PI / m, g1 = (i + 1) * 2 * Math.PI / m; double[] a = V(n.X + Math.Cos(g0) * rs[q], n.Y, n.Z + Math.Sin(g0) * rs[q]), b = V(n.X + Math.Cos(g1) * rs[q], n.Y, n.Z + Math.Sin(g1) * rs[q]), c = V(n.X + Math.Cos(g1) * rs[q + 1], n.Y, n.Z + Math.Sin(g1) * rs[q + 1]), d = V(n.X + Math.Cos(g0) * rs[q + 1], n.Y, n.Z + Math.Sin(g0) * rs[q + 1]); if (rs[q] == 0) k.Face(of[q], a, c, d); else k.Face(big && q == 4 && i / 4 % 2 == 1 ? "StonePaving" : of[q], a, b, c, d); }
        for (int i = 0; i < m; i++)
        {
            double g0 = i * 2 * Math.PI / m, g1 = (i + 1) * 2 * Math.PI / m, gm = (g0 + g1) / 2, x = n.X + Math.Cos(gm) * (r + 3), z = n.Z + Math.Sin(gm) * (r + 3), deep = plan.Land.LandAt(x, z) ? Math.Max(3.5, Math.Min(30, plan.Land.Drop(x, z, n.Y) + 3)) : 24; double[] a = V(n.X + Math.Cos(g0) * r, n.Y, n.Z + Math.Sin(g0) * r), b = V(n.X + Math.Cos(g1) * r, n.Y, n.Z + Math.Sin(g1) * r);
            k.Face("IvoryStone", P3(b, -deep), P3(a, -deep), P3(a, -0.8), P3(b, -0.8)); double o = (r + 0.35) / r; double[] a1 = V(n.X + Math.Cos(g0) * r * o, n.Y, n.Z + Math.Sin(g0) * r * o), b1 = V(n.X + Math.Cos(g1) * r * o, n.Y, n.Z + Math.Sin(g1) * r * o); k.Face("WhiteStone", P3(b1, -0.9), P3(a1, -0.9), P3(a1, 0.05), P3(b1, 0.05)); k.Face("WhiteStone", P3(a, 0), P3(b, 0), P3(b1, 0.05), P3(a1, 0.05)); if (distant || deep < 9 || i % 2 == 1) continue;
            k.F = new KitFrame(a[0], a[1], a[2], V(0, 1, 0), V(Math.Cos(g0), 0, Math.Sin(g0))); k.Box("IvoryStone", -0.8, -deep, 0, 0.8, -1.4, 0.9, "bdt"); k.Box("WhiteStone", -1, -1.9, 0, 1, -1.2, 1.15, "b"); k.F = World0;
        }
        if (distant) return; k.F = FlatAt(n.X, n.Y, n.Z); k.Ring(CityKit.Brass, 0, 0, lane - 1.6, lane - 1.35, 0, 0.05, 0, 360, m, 1);
        if (big) { k.Ring(CityKit.Brass, 0, 0, lane * 0.76 + 1.5, lane * 0.76 + 1.8, 0, 0.05, 0, 360, m, 1); k.Ring(CityKit.Brass, 0, 0, r * 0.3 + 1.4, r * 0.3 + 1.65, 0, 0.05, 0, 360, m, 1);
            for (int i = 0; i < 16; i++) { double g = i * Math.PI / 8, c = Math.Cos(g), d = Math.Sin(g), r0 = r * 0.45 + 0.7, r1 = lane * 0.76; foreach (double[] w in new double[][] { new double[] { 0.42, 0.025 }, new double[] { 0.11, 0.045 } }) k.Face(w[0] > 0.2 ? "WhiteStone" : CityKit.Brass, V(c * r1 + d * w[0], d * r1 - c * w[0], w[1]), V(c * r1 - d * w[0], d * r1 + c * w[0], w[1]), V(c * r0 - d * w[0], d * r0 + c * w[0], w[1]), V(c * r0 + d * w[0], d * r0 - c * w[0], w[1])); } // board 02 VIEWS, arrival: bands and fields around the fountain
            k.F = World0; if (r > 40) for (int i = 0; i < 4; i++) { double g = (i + 0.5) * Math.PI / 2; Inlay(k, new double[] { n.X + Math.Cos(g) * r * 0.38, n.Y + 0.01, n.Z + Math.Sin(g) * r * 0.38, Math.Cos(g), Math.Sin(g) }, 0, r * 0.05); } }
        if (WardPlan.Str(n.O, "center", "") == "Compass") { double q = r * 0.42; for (int i = 0; i < 3; i++) k.Ring(CityKit.Brass, 0, 0, q * (0.55 + i * 0.22), q * (0.55 + i * 0.22) + 0.3, 0.03, 0.06, 0, 360, 48, 1); for (int i = 0; i < 16; i++) { double g = i * Math.PI / 8 + Math.PI / 2, c = Math.Cos(g), d = Math.Sin(g), len = q * (i % 4 == 0 ? 1.15 : i % 2 == 0 ? 0.85 : 0.6), w = q * (i % 2 == 0 ? 0.1 : 0.05); if (i % 2 == 0) k.Colour(i == 0 ? "#c79a4b" : "#2f7577"); else k.Colour("#d8c9a8"); k.Face(CityKit.Paint, V(c * len, d * len, 0.07), V(-d * w, c * w, 0.07), V(0, 0, 0.07)); k.Dim(0.8); k.Face(CityKit.Paint, V(c * len, d * len, 0.07), V(0, 0, 0.07), V(d * w, -c * w, 0.07)); } k.Ball(CityKit.Brass, 0, 0, 0, 1.4, 1.4, 0.3, 16, 4); }
        k.F = World0;
    }

    // --- models that follow a line ---------------------------------------------------------------------------------------------------------

    static readonly Dictionary<string, CityKit> bendable = new Dictionary<string, CityKit>();
    // A model of Blender along a line: its x from `x0` to `x1` becomes the way from `a0` to `a1` (against the line when `turn` is -1),
    // its z the way beside the line, `side` + turn * z * `deep`; heights are kept. Only what lies between `x0 + keep` and `x1 - keep` is
    // stretched, so columns keep their shape.
    static void Bend(CityKit k, string model, IsleLine l, double a0, double a1, int turn, double side, double x0, double x1, double keep, double deep, double lift, bool closed)
    {
        double turned = Math.Abs(Heading(l, a0, closed) - Heading(l, a1, closed)) % 360; if (turned > 180) turned = 360 - turned; int cuts = Math.Min(6, (int)Math.Round(turned / 12)); string key = model + "/" + cuts;
        CityKit from; if (!bendable.TryGetValue(key, out from)) { from = new CityKit(); from.F = World0; Blend.Into(from, model); for (int i = 1; i < cuts; i++) foreach (GltfMesh whole in from.Meshes.Values) Slice(whole, x0 + keep + (x1 - x0 - 2 * keep) * i / cuts); bendable[key] = from; } double free = x1 - x0 - 2 * keep, want = a1 - a0 - 2 * keep, by = free > 0.01 ? want / free : 1, all = l.Length;
        foreach (KeyValuePair<string, GltfMesh> mesh in from.Meshes)
        {
            GltfMesh m = mesh.Value, to; if (!k.Meshes.TryGetValue(mesh.Key, out to)) { to = new GltfMesh(); k.Meshes[mesh.Key] = to; } if (!to.HasColor) { to.HasColor = true; to.Colors.Clear(); for (int i = 0; i < to.Positions.Count; i++) to.Colors.Add(new byte[] { 255, 255, 255, 255 }); } int first = to.Positions.Count;
            for (int i = 0; i < m.Positions.Count; i++)
            {
                double x = m.Positions[i][0], u = x < x0 + keep ? x - x0 : x > x1 - keep ? a1 - a0 - (x1 - x) : keep + (x - x0 - keep) * by, a = turn > 0 ? a0 + u : a1 - u; if (closed) a = (a % all + all) % all; double[] p = l.At(a), q = l.At(a + 0.5 > all ? a - 0.5 : a + 0.5); double over = closed ? 0 : a < 0 ? a : a > all ? a - all : 0, slope = Math.Abs(over) > 0 ? 0 : (q[1] - p[1]) / (a + 0.5 > all ? -0.5 : 0.5), t = side + turn * m.Positions[i][2] * deep, dx = p[3], dz = p[4];
                to.Positions.Add(new float[] { (float)(p[0] + dx * over - dz * t), (float)(p[1] + m.Positions[i][1] + lift), (float)(p[2] + dz * over + dx * t) }); double nx = m.Normals[i][0], ny = m.Normals[i][1], nz = m.Normals[i][2]; nx = nx * turn - slope * ny; double r = nz * turn, vx = dx * nx - dz * r, vz = dz * nx + dx * r, len = Math.Sqrt(vx * vx + ny * ny + vz * vz); to.Normals.Add(new float[] { (float)(vx / len), (float)(ny / len), (float)(vz / len) }); to.Uvs.Add(m.Uvs[i]); to.Colors.Add(m.Colors[i]);
            }
            foreach (int[] f in m.Triangles) to.Triangles.Add(new int[] { f[0] + first, f[1] + first, f[2] + first });
        }
    }

    static double Heading(IsleLine l, double a, bool closed) { double all = l.Length; double[] p = l.At(closed ? (a % all + all) % all : Math.Max(0, Math.Min(all, a))); return Math.Atan2(p[3], p[4]) * 180 / Math.PI; }
    // Cuts every triangle that crosses x = `at` there. Around a small place a bay turns by more than forty degrees: without these
    // cuts its roof went straight on from pier to pier and left the arch, which follows the ring, standing alone outside it.
    static void Slice(GltfMesh m, double at)
    {
        const double near = 0.02; List<int[]> all = m.Triangles; m.Triangles = new List<int[]>(); Dictionary<long, int> made = new Dictionary<long, int>();
        Func<int, int, int> between = delegate(int a, int b)
        {
            long key = a < b ? ((long)a << 32) | (uint)b : ((long)b << 32) | (uint)a; int id; if (made.TryGetValue(key, out id)) return id; float t = (float)((at - m.Positions[a][0]) / (m.Positions[b][0] - m.Positions[a][0])); Func<float[], float[], float[]> mix = delegate(float[] p, float[] q) { float[] r = new float[p.Length]; for (int i = 0; i < r.Length; i++) r[i] = p[i] + (q[i] - p[i]) * t; return r; };
            id = m.Positions.Count; m.Positions.Add(mix(m.Positions[a], m.Positions[b])); m.Normals.Add(mix(m.Normals[a], m.Normals[b])); m.Uvs.Add(mix(m.Uvs[a], m.Uvs[b])); byte[] c = m.Colors[a], d = m.Colors[b], e = new byte[c.Length]; for (int i = 0; i < e.Length; i++) e[i] = (byte)Math.Round(c[i] + (d[i] - c[i]) * t); m.Colors.Add(e); made[key] = id; return id;
        };
        foreach (int[] f in all)
        {
            int[] s = new int[3]; for (int i = 0; i < 3; i++) { double d = m.Positions[f[i]][0] - at; s[i] = d > near ? 1 : d < -near ? -1 : 0; } if (Math.Min(s[0], Math.Min(s[1], s[2])) >= 0 || Math.Max(s[0], Math.Max(s[1], s[2])) <= 0) { m.Triangles.Add(f); continue; }
            int one = 0; for (int i = 0; i < 3; i++) if (s[i] == 0 || s[(i + 1) % 3] == s[(i + 2) % 3]) one = i; int p = f[one], q = f[(one + 1) % 3], r = f[(one + 2) % 3]; // the corner on the cut, or the one alone on its side
            if (s[one] == 0) { int n = between(q, r); m.Triangles.Add(new int[] { p, q, n }); m.Triangles.Add(new int[] { p, n, r }); } else { int n = between(p, q), o = between(p, r); m.Triangles.Add(new int[] { p, n, o }); m.Triangles.Add(new int[] { n, q, r }); m.Triangles.Add(new int[] { n, r, o }); }
        }
    }

    // --- the covered walks --------------------------------------------------------------------------------------------------------------

    // An arcade of round arches on piers with bands of brass (board 03 KIT, module A), a garden on every third roof.
    static void LaneArt(CityKit k, IsleLine l, double side, double half, int street, List<double[]> bays, string style, bool closed, bool gala)
    {
        bool green = style == "pergola"; double front = side + street * (half + 0.4); for (int i = 0; i < bays.Count; i++) { double[] b = bays[i]; bool whole = b[1] - b[0] < 18, planted = whole && (green || gala ? i % 2 == 0 : i % 3 == 1); Bend(k, distant ? "LaneBay.far" : planted ? "LaneBayGreen" : gala && whole ? "LaneBayBanner" : "LaneBay", l, b[0], b[1], street, front, -6, 6, 1.6, 1, 0, closed); }
        if (closed || bays.Count == 0) return; double end = street > 0 ? bays[bays.Count - 1][1] : bays[0][0]; Bend(k, distant && Blend.HasFar("LaneEnd") ? "LaneEnd.far" : "LaneEnd", l, end - 1.5, end + 1.5, street, front, -1.5, 1.5, 1.5, 1, 0, false);
    }

    // A bridge of many arches on tall piers over the void (board 02 VIEWS, lower face).
    static void ViaductArt(CityKit k, IsleStreet s, double[] b) { int n = WardPlan.ViaductBays(b); for (int i = 0; i < n; i++) Bend(k, distant ? "ViaductBay.far" : "ViaductBay", s.Line, b[0] + (b[1] - b[0]) * i / n, b[0] + (b[1] - b[0]) * (i + 1) / n, 1, 0, -12, 12, 0, (s.Wide / 2 + 0.3) / 17.3, -0.35, false); }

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

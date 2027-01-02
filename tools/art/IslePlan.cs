// IslePlan: what a ward takes out of the island (Isle.cs), as pieces of its plan: what is solid, where gravity holds still, where
// doors, people, checkpoints and gates are. A ward whose file says "isle": true gets the places and streets that carry its
// name, with everything along them. The same lists tell IsleArt.cs what to draw. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public partial class WardPlan
{
    public Isle Land; public bool OnIsle { get { return Yes(Raw, "isle"); } }
    public static string ArtFolder; // src/gt002/art
    const double LaneHigh = 11, Lintel = 2.2;

    static Dictionary<string, object> Said(params object[] a) { Dictionary<string, object> o = new Dictionary<string, object>(); for (int i = 0; i < a.Length; i += 2) o[(string)a[i]] = a[i + 1]; return o; }
    void Here(double x, double y, double z, double turn) { yaw = turn; frame = KitFrame.Facing(x, y, z, turn, false); }

    // Boxes along a line, `side` studs beside it, `half` wide to each side and between two heights over it. They reach into each
    // other at the bends. give: middle, up, along, half length, climb, from, to.
    delegate void Slab4(KitFrame f, double halfLong, double climb, double a0, double a1);
    static void Along(IsleLine line, double from, double to, double step, double side, double half, double v, Slab4 give)
    {
        List<double> cuts = line.Cuts.FindAll(delegate(double c) { return c > from + 0.8 && c < to - 0.8; }); if (cuts.Count > 0) { cuts.Insert(0, from); cuts.Add(to); for (int i = 0; i + 1 < cuts.Count; i++) Straight(line, cuts[i], cuts[i + 1], Math.Abs(line.At(cuts[i])[1] - line.At(cuts[i + 1])[1]) < 0.02 && cuts[i + 1] - cuts[i] > 4.5 ? 3.4 : step, side, half, v, give); } else Straight(line, from, to, step, side, half, v, give);
    }
    static void Straight(IsleLine line, double from, double to, double step, double side, double half, double v, Slab4 give)
    {
        int n = Math.Max(1, (int)Math.Round((to - from) / step)); for (int i = 0; i < n; i++)
        {
            double a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n; double[] p = line.Off(a0, side), q = line.Off(a1, side); double dx = q[0] - p[0], dy = q[1] - p[1], dz = q[2] - p[2], l = Math.Sqrt(dx * dx + dy * dy + dz * dz), flat = Math.Sqrt(dx * dx + dz * dz); if (flat < 0.05) continue;
            double bend = Math.Max(Math.Abs(p[3] * dz - p[4] * dx), Math.Abs(q[3] * dz - q[4] * dx)) / flat; double[] w = { dx / l, dy / l, dz / l }, u = { -dx / flat * dy / l, flat / l, -dz / flat * dy / l };
            give(new KitFrame((p[0] + q[0]) / 2 + u[0] * v, (p[1] + q[1]) / 2 + u[1] * v, (p[2] + q[2]) / 2 + u[2] * v, u, w), l / 2 + Math.Min(half * 0.7, bend * half * 1.05) + 0.12, dy, a0, a1);
        }
    }
    WardPiece Lay(string kind, string name, KitFrame f, double x, double y, double z, double climb, Dictionary<string, object> more) { WardPiece p = new WardPiece { Kind = kind, Name = name, F = f, X = x, Y = y, Z = z, Tall = climb, More = more ?? new Dictionary<string, object>() }; p.Look = Str(p.More, "look", null); p.Material = Str(p.More, "mat", null); Pieces.Add(p); return p; }
    void Sketch(string look, params object[] more) { Dictionary<string, object> o = Said(more); o["isle"] = "True"; o["look"] = look; Lay("DRAW", look, KitFrame.Facing(0, 0, 0, 0, false), 1, 1, 1, 0, o); }

    void Island()
    {
        if (ArtFolder == null) throw new InvalidOperationException("WardPlan.ArtFolder is not set"); Land = Isle.Of(ArtFolder);
        foreach (IsleNode n in Land.Nodes.Values) if (n.Ward == Id) PlaceOf(n); foreach (IsleStreet s in Land.Streets) if (s.Ward == Id) StreetPieces(s);
        foreach (IsleLot l in Land.Lots) if (l.Ward == Id) LotPieces(l); foreach (Dictionary<string, object> h in Land.Halls) if (Str(h, "ward", "") == Id) HallPieces(h); foreach (Dictionary<string, object> o in Land.Paths) if (Str(o, "ward", "") == Id) PathPieces(o);
        Wayside(); object rest; if (Land.Raw.TryGetValue("rests", out rest)) foreach (object item in (object[])rest) { object[] a = (object[])item; if ((string)a[1] != Id) continue; Here(D(a[2]), D(a[3]), D(a[4]), D(a[5])); Run(new object[] { "checkpoint", a[0], 0.0, 0.1, 0.0, 6.0, 6.0, Said("afar", "True") }); Run(new object[] { "zone", "Rest", -4.5, 4.5, -1.0, 9.0, -4.5, 4.5 }); } // where one is brought back to off the streets
        foreach (IsleStreet s in Land.Streets) { GateOf(s, s.From, false); GateOf(s, s.To, true); }
        foreach (IsleNode n in Land.Nodes.Values) if (n.Ward == Id) FurnishPlace(n); foreach (IsleStreet s in Land.Streets) if (s.Ward == Id) FurnishStreet(s);
        foreach (double[] g in Glades(Land)) if (Land.WardOf[Land.CellAt(g[0], g[2])] == Id) Glade(g); HillWalls(); Wild(); Rims(); Falls(); BoundsOfIsle(); Here(0, 0, 0, 0);
    }

    // --- what is near a point -------------------------------------------------------------------------------------------------------

    bool Built(double x, double z, double more) { foreach (IsleLot l in Land.Lots) { if (Math.Abs(l.X - x) > 40 || Math.Abs(l.Z - z) > 40) continue; double a = l.Yaw * Math.PI / 180, cx = l.X - Math.Sin(a) * l.D / 2, cz = l.Z - Math.Cos(a) * l.D / 2; if (Isle.FromRect(x, z, cx, cz, l.W / 2, l.D / 2, l.Yaw) < more) return true; } return false; }
    bool OnStreet(double x, double z, double more, IsleStreet but) { foreach (IsleStreet s in Land.Streets) { if (s == but) continue; double at; if (s.Line.Near(x, z, out at) < s.Wide / 2 + more) return true; } return false; }
    bool OnPlace(double x, double z, double more, IsleNode but) { foreach (IsleNode n in Land.Nodes.Values) if (n != but && Math.Pow(n.X - x, 2) + Math.Pow(n.Z - z, 2) < (n.R + more) * (n.R + more)) return true; return false; }
    static double Gap(double a, double b) { double d = (a - b) % (2 * Math.PI); if (d > Math.PI) d -= 2 * Math.PI; if (d < -Math.PI) d += 2 * Math.PI; return d; }
    static IsleArm Mouth(IsleNode n, double g, double r, double more) { foreach (IsleArm a in n.Arms) if (Math.Abs(Gap(g, a.Angle)) * r < a.Street.Wide / 2 + more) return a; return null; }
    static bool Covered(IsleNode n, double g) { double[] c = CoverOf(n); double d = (g * 180 / Math.PI % 360 + 720) % 360; return c[1] - c[0] >= 359 || d >= c[0] && d <= c[1] || d + 360 <= c[1]; }
    public static double[] CoverOf(IsleNode n) { object v; return n.O.TryGetValue("cover", out v) ? Row(v) : new double[] { 0, 360 }; }
    // An arc of a place as a line with the outside on its right.
    public static IsleLine Arc(IsleNode n, double r, double from, double to) { IsleLine l = new IsleLine(); double a = to * Math.PI / 180, b = from * Math.PI / 180; int m = Math.Max(6, (int)((a - b) * r / 2)); for (int i = 0; i <= m; i++) { double g = a + (b - a) * i / m; l.Add(n.X + Math.Cos(g) * r, n.Y, n.Z + Math.Sin(g) * r); } return l; }

    // --- places -----------------------------------------------------------------------------------------------------------------------

    void PlaceOf(IsleNode n)
    {
        // the floor reaches a little past the circle, so that no crack opens towards the houses
        const int m = 9; double r = n.R, c = r, s = r * Math.Tan(Math.PI / 2 / m); for (int i = 0; i < m; i++) Lay("FLOOR", n.Id, KitFrame.Facing(n.X, n.Y - 0.5, n.Z, i * 180.0 / m, false), s, 0.5, c, 0, Said("rock", "True", "isle", "True"));
        Sketch("isle.place", "node", n); RingWalk(n);
        // a rail where one could fall
        int steps = (int)(r * 2 * Math.PI / 2.5); bool forced = Yes(n.O, "parapet"); Func<int, bool> open = delegate(int i) { double g = i * 2 * Math.PI / steps, x = n.X + Math.Cos(g) * (r + 4), z = n.Z + Math.Sin(g) * (r + 4); return Mouth(n, g, r, 0.4) == null && !Built(x, z, 2.5) && !InHall(x, z) && (Land.Drop(x, z, n.Y) > 3 || forced && Land.Drop(n.X + Math.Cos(g) * (r + 14), n.Z + Math.Sin(g) * (r + 14), n.Y) > 6); };
        int first = 0; while (first < steps && open(first)) first++; if (first == steps) RailArc(n, 0, 360); else for (int i = 0; i < steps; ) { int a = first + i; if (!open(a % steps)) { i++; continue; } int b = a; while (b < first + steps && open(b % steps)) b++; if (b - a > 1) RailArc(n, (a - 0.5) * 360.0 / steps, (b - 0.5) * 360.0 / steps); i = b - first; }
        // checkpoints and people under the ring
        object v; if (n.O.TryGetValue("checks", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; double g = D(a[1]) * Math.PI / 180, q = a.Length > 3 ? D(a[3]) : r - 5; Here(n.X + Math.Cos(g) * q, n.Y, n.Z + Math.Sin(g) * q, a.Length > 2 && a[2] != null ? D(a[2]) : TurnTo(-Math.Cos(g), -Math.Sin(g))); if ((string)a[0] == "CP_GROUND") { Run(new object[] { "spawn", a[0], 0.0, 0.1, 0.0, 180.0 }); Lay("ZONE", n.Id, At(0, LaneHigh / 2 - 0.5, -(r - q) / 2 + 4, 0), 9, LaneHigh / 2 + 0.5, (r - q) / 2 + 5, 0, null); } else { Run(new object[] { "checkpoint", a[0], 0.0, 0.1, 0.0, 6.0, 6.0, a.Length > 4 ? Plain("reach", D(a[4])) : null }); } }
        if (n.O.TryGetValue("people", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; string trade = a[1] as string; if (trade != null) Stand(n, (string)a[0], trade, D(a[2]), new Dictionary<string, object>()); else Stand(n, (string)a[0], "TownsfolkSimple", D(a[2]), Said("groups", new object[] { "Person" + Convert.ToString(a[1]) })); }
        // somebody who stands at one open spot of the place, made fast to a post, and looks one way: [id, look, x, z from its middle, yaw]
        if (n.O.TryGetValue("posts", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; double turn = D(a[4]); Here(n.X + D(a[2]), n.Y, n.Z + D(a[3]), turn); Run(new object[] { "person", a[0], a[1], 0.0, 0.07, 0.0, 0.0, new Dictionary<string, object>() }); double[] post = At(0, 0, 1.86, 0).O; Here(post[0], post[1], post[2], turn + 180); Module("MooringPost", 0, 0, 0, 0, null); foreach (double[] b in Blend.Solids("MooringPost")) Stone(b); }
        if (n.O.TryGetValue("tellers", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; Stand(n, (string)a[0], (string)a[1], D(a[2]), a.Length > 3 ? Said("groups", new object[] { "Person" + Convert.ToString(a[3]) }) : new Dictionary<string, object>()); }
    }
    // The covered walk around a place. Where the mouths of two streets meet, the column between them stands beside the way that
    // leads in from each covered walk, never on it.
    void RingWalk(IsleNode n)
    {
        double r = n.R; double[] cover = CoverOf(n); IsleLine line = Arc(n, r - 5, cover[0], cover[1]); bool all = cover[1] - cover[0] >= 359; List<double[]> open_ = new List<double[]>(); List<double> ways = new List<double>();
        foreach (IsleArm a in n.Arms) { if (!Covered(n, a.Angle)) continue; double at = AtAngle(n, line, cover, a.Angle), k = (r - 5) / (r - 7), w = a.Street.Wide / 2; if (w > 14) { open_.Add(new double[] { at - (w + 1.2) * k, at - (w - 9.6) * k }); open_.Add(new double[] { at - (w - 9.6) * k, at + (w - 9.6) * k }); open_.Add(new double[] { at + (w - 9.6) * k, at + (w + 1.2) * k }); } else open_.Add(new double[] { at - (w + 1.2) * k, at + (w + 1.2) * k }); }
        foreach (IsleStreet s in Land.Streets) foreach (bool end in new bool[] { false, true }) if ((end ? s.To : s.From) == n) foreach (double[] lane in LanesOf(s)) { double[] foot = s.Line.Off(end ? s.Line.Length : 0, lane[0]); double g = Math.Atan2(foot[2] - n.Z, foot[0] - n.X); if (Covered(n, g)) ways.Add(AtAngle(n, line, cover, g)); }
        Lane(line, 0, line.Length, 0, 5.2, -1, open_, Str(n.O, "style", "stone"), n.Id, all, 0.5, ways);
    }
    // Every column of the covered walks of the island, whichever ward it belongs to: the ways of a ward pass those of its neighbours too.
    static Isle columnsOf; static List<WardPiece> columns;
    public static List<WardPiece> Columns(Isle land)
    {
        if (columnsOf == land) return columns; WardPlan all = new WardPlan(); all.Id = "ALL"; all.Land = land; foreach (IsleNode n in land.Nodes.Values) all.RingWalk(n); foreach (IsleStreet s in land.Streets) all.StreetWalks(s);
        columns = all.Pieces.FindAll(delegate(WardPiece p) { return p.Name == "Column"; }); columnsOf = land; return columns;
    }
    static double TurnTo(double dx, double dz) { return Math.Atan2(dx, dz) * 180 / Math.PI; } // the yaw that looks that way
    static double AtAngle(IsleNode n, IsleLine line, double[] cover, double angle) { double d = (angle * 180 / Math.PI % 360 + 720) % 360; if (d < cover[0]) d += 360; return line.Length * (cover[1] - d) / (cover[1] - cover[0]); }
    void Stand(IsleNode n, string id, string look, double degrees, Dictionary<string, object> o) { double g = degrees * Math.PI / 180, q = n.R - 3.4; for (int t = 0; t < 40; t++) { double h = g + (t % 2 == 0 ? 1 : -1) * ((t + 1) / 2) * 0.05, x = n.X + Math.Cos(h) * q, z = n.Z + Math.Sin(h) * q; bool ok = Mouth(n, h, n.R, 1) == null; foreach (WardPoint p in Points) if ((p.Kind == "PERSON" || p.Kind == "CHECKPOINT") && Math.Pow(p.P[0] - x, 2) + Math.Pow(p.P[2] - z, 2) < 30) ok = false; foreach (WardPiece p in Pieces) if (p.Name == "Column" && Math.Pow(p.F.O[0] - x, 2) + Math.Pow(p.F.O[2] - z, 2) < 6.3) ok = false; foreach (IsleLot l in Land.Lots) if (l.Type == "ROOM" && Math.Pow(l.X - x, 2) + Math.Pow(l.Z - z, 2) < 40) ok = false; if (!ok) continue; Here(x, n.Y, z, TurnTo(-Math.Cos(h), -Math.Sin(h))); Run(new object[] { "person", id, look, 0.0, 0.0, 0.0, 0.0, o }); return; } throw new InvalidOperationException("no room for " + id + " at " + n.Id); }
    void RailArc(IsleNode n, double from, double to) { IsleLine l = Arc(n, n.R - 0.6, from, to); Along(l, 0, l.Length, 9, 0, 0.2, RailHeight / 2, delegate(KitFrame f, double h, double climb, double a0, double a1) { Lay("RAIL", n.Id, f, 0.2, RailHeight / 2, h - 0.1, 0, null); }); }
    bool InHall(double x, double z) { foreach (Dictionary<string, object> h in Land.Halls) { double[] at = Row(h["at"]), foot = Row(h["foot"]); if (Isle.FromRect(x, z, at[0], at[2], foot[0] / 2 + 3, foot[1] / 2 + 3, Num(h, "yaw", 0)) < 0) return true; } foreach (double[] r in Land.Reserved) if (Isle.FromRect(x, z, r[0], r[1], r[2] + 2, r[3] + 2, r[4]) < 0) return true; return false; }

    // --- covered walks ----------------------------------------------------------------------------------------------------------------

    // Under it both phases are the same: a stable zone, a roof, an arcade of bays (LaneBay). `street`: the side it opens to, 1 right
    // of the line, -1 left; `open`: what has to be one opening, as { from, to }: the mouth of a street, a door.
    void Lane(IsleLine line, double from, double to, double side, double half, int street, List<double[]> open, string style, string name, bool closed, double more, List<double> ways)
    {
        Action<KitFrame, double, double, Action<KitFrame, double>> over = delegate(KitFrame f, double h, double climb, Action<KitFrame, double> put) { double e = line.Cuts.Count == 0 || Math.Abs(climb) < 0.04 ? 0 : 13 * Math.Abs(f.W[1]) / Math.Sqrt(1 - f.W[1] * f.W[1]), s = Math.Sign(climb); if (e > 0) f = new KitFrame(f.O[0] + f.W[0] * s * e / 2, f.O[1] + f.W[1] * s * e / 2, f.O[2] + f.W[2] * s * e / 2, f.U, f.W); put(f, h + e / 2); }; // what leans with a flight reaches over the landing above it, or the cover stands open there
        Along(line, from, to, 8, side, half, LaneHigh / 2 - 0.5, delegate(KitFrame f0, double h0, double climb, double a0, double a1) { over(f0, h0, climb, delegate(KitFrame f, double h) { Lay("ZONE", name, f, half + more * 0.5, LaneHigh / 2 + 0.5, h + (a0 <= from || a1 >= to ? 1.6 : 0), climb, null); }); });
        Along(line, from, to, 8, side + street * (half - 4.6), 5.3, LaneHigh + 0.8, delegate(KitFrame f0, double h0, double climb, double a0, double a1) { over(f0, h0, climb, delegate(KitFrame f, double h) { Lay("ROOF", name, f, 5.3, 0.8, h, climb, Said("look", "arcade", "isle", "True")); }); });
        foreach (IsleLot l in Land.Lots) { double at; if (l.Type != "ROOM" || Math.Abs(l.Y - line.At(0)[1]) > 60 || line.Near(l.X, l.Z, out at) > half + Math.Abs(side) + 3 || at < from + 2 || at > to - 2) continue; double[] foot = line.Off(at, side); if (Math.Pow(foot[0] - l.X, 2) + Math.Pow(foot[2] - l.Z, 2) > Math.Pow(half + 3, 2)) continue; bool inside = false; foreach (double[] o in open) if (at > o[0] - 4 && at < o[1] + 4) inside = true; if (!inside) open.Add(new double[] { at - 5.7, at + 5.7 }); }
        List<double[]> bays = BaysOf(from, to, open, closed, ways); List<double> feet = new List<double>(); foreach (double[] b in bays) { feet.Add(b[0]); feet.Add(b[1]); } feet.Sort(); double last = double.NaN;
        foreach (double a in feet) { if (Math.Abs(a - last) < 0.5) continue; last = a; if (closed && a > from + line.Length - 0.5) continue; foreach (double[] c in new double[][] { new double[] { 0.8, 1.15 }, new double[] { 8.6, 0.95 } }) { double[] p = line.Off(closed ? (a - from + line.Length) % line.Length + from : a, side + street * (half - c[0])); Lay("BOX", "Column", KitFrame.Facing(p[0], p[1] + LaneHigh / 2, p[2], TurnTo(p[3], p[4]), false), c[1], LaneHigh / 2, c[1], 0, Said("isle", "True")); } }
        Sketch("isle.lane", "line", line, "side", side, "half", half, "street", street, "bays", bays, "style", style, "closed", closed ? "True" : "", "gala", Land.Nodes.ContainsKey(name) && Land.Nodes[name].R > 40 ? "True" : "");
        int lights = Math.Max(1, (int)Math.Round((to - from) / 30)); for (int i = 0; i < lights; i++) { double[] p = line.Off(from + (to - from) * (i + 0.5) / lights, side); Here(p[0], p[1], p[2], 0); Run(new object[] { "light", 0.0, 8.5, 0.0, 26.0, 0.8 }); }
    }

    // The place nearest to `m` that leaves 3.4 studs to every way through the arcade: within `room` of it, or a little further.
    static double Beside(double m, double room, List<double> ways, double round)
    {
        if (ways == null) return m; double best = m, most = -1; for (int i = 0; i <= (room + 4) / 0.25; i++) foreach (int e in new int[] { 1, -1 }) { double at = m + e * i * 0.25, least = 1e9; foreach (double w in ways) { double d = Math.Abs(at - w); if (round > 0) d = Math.Min(d, Math.Abs(round - d)); least = Math.Min(least, d); } if (least >= 3.4) return at; if (least > most) { most = least; best = at; } } return best;
    }

    // The bays of an arcade between its openings, each 9 to 16 studs long, as { from, to }; a ring of them has no end.
    static List<double[]> BaysOf(double from, double to, List<double[]> open, bool closed, List<double> ways)
    {
        List<double[]> all = new List<double[]>(), cuts = new List<double[]>(); double long_ = to - from; foreach (double[] o in open) cuts.Add(new double[] { o[0], o[1] }); cuts.Sort(delegate(double[] a, double[] b) { return a[0].CompareTo(b[0]); });
        for (int i = 0; i + 1 < cuts.Count; ) { if (cuts[i + 1][0] < cuts[i][1] - 0.5) { double m = Beside((cuts[i + 1][0] + cuts[i][1]) / 2, (cuts[i][1] - cuts[i + 1][0]) / 2, ways, closed ? long_ : 0); cuts[i][1] = m; cuts[i + 1][0] = m; } i++; }
        if (ways != null) foreach (double[] o in cuts) { o[0] = Beside(o[0], 0, ways, closed ? long_ : 0); o[1] = Beside(o[1], 0, ways, closed ? long_ : 0); }
        if (!closed) { cuts.RemoveAll(delegate(double[] o) { return o[1] < from + 4 || o[0] > to - 4; }); foreach (double[] o in cuts) { o[0] = Math.Max(from + 1.3, o[0]); o[1] = Math.Min(to - 1.3, o[1]); } }
        double at = closed ? (cuts.Count > 0 ? cuts[cuts.Count - 1][1] - long_ : from) : from + 1.3; for (int i = 0; i <= cuts.Count; i++)
        {
            double till = i < cuts.Count ? cuts[i][0] : closed ? at + (cuts.Count > 0 ? 0 : long_) : to - 1.3, gap = till - at; if (gap > 0.4) { if (gap < 5 && all.Count > 0 && i < cuts.Count) { cuts[i][0] = at; } else { int n = Math.Max(1, (int)Math.Round(gap / 12.2)); for (int q = 0; q < n; q++) all.Add(new double[] { at + gap * q / n, at + gap * (q + 1) / n }); } }
            if (i < cuts.Count) { all.Add(cuts[i]); at = cuts[i][1]; }
        }
        return all;
    }

    // --- streets ------------------------------------------------------------------------------------------------------------------------

    static bool OnBridge(IsleStreet s, double a0, double a1) { foreach (double[] b in s.Bridges) if (a1 > b[0] && a0 < b[1]) return true; return false; }
    public static List<double[]> LanesOf(IsleStreet s) { List<double[]> r = new List<double[]>(); double off = s.Wide / 2 - s.CoverWide / 2; if (s.Cover == "") return r; double first = s.Cover == "l" ? -1 : 1; r.Add(new double[] { first * off, first }); if (Yes(s.O, "both")) r.Add(new double[] { -first * off, -first }); return r; }
    void StreetWalks(IsleStreet s) { foreach (double[] lane in LanesOf(s)) Lane(s.Line, 0, s.Line.Length, lane[0], s.CoverWide / 2, -(int)lane[1], new List<double[]>(), Str(s.O, "style", "stone"), s.Id, false, 0.4, null); }
    void StreetPieces(IsleStreet s)
    {
        double all = s.Line.Length; Along(s.Line, 0, all, 11, 0, s.Wide / 2, -0.5, delegate(KitFrame f, double h, double climb, double a0, double a1) { Dictionary<string, object> o = Said("isle", "True"); if (!OnBridge(s, a0, a1)) o["rock"] = "True"; Lay(Math.Abs(climb) < 0.04 ? "FLOOR" : "RAMP", s.Id, f, s.Wide / 2 + 0.15, 0.5, h + (a0 <= 0 || a1 >= all ? 1.2 : 0), climb, o); });
        Sketch("isle.street", "street", s);
        StreetWalks(s);
        foreach (double[] b in s.Bridges) if (IsViaduct(s, b)) { int n = ViaductBays(b); for (int i = 0; i <= n; i++) foreach (double e in new double[] { -1, 1 }) { double[] p = s.Line.Off(b[0] + (b[1] - b[0]) * i / n, e * s.Wide * 0.344); Lay("BOX", "Pier", KitFrame.Facing(p[0], p[1] - 36, p[2], TurnTo(p[3], p[4]), false), s.Wide * 0.147, 34, 3, 0, Said("isle", "True")); } }
        foreach (double[] b in s.Bridges) if (b.Length > 2) for (int i = 0; i < 8; i++) { double long_ = b[1] - b[0] + 6, a = b[0] - 3 + long_ * (i + 0.5) / 8, deep = -1 - ArchLow(b, a); double[] p = s.Line.At(a); Lay("BOX", "Arch", KitFrame.Facing(p[0], p[1] - 1 - deep / 2, p[2], TurnTo(p[3], p[4]), false), s.Wide / 2 + 0.2, deep / 2, long_ / 16 + 0.1, 0, Said("isle", "True")); }
        // rails where the ground falls away beside it, and all along a bridge
        foreach (double e in new double[] { -1, 1 })
        {
            int steps = (int)(all / 2.5); Func<int, bool> open = delegate(int i) { double a = Math.Min(all, i * 2.5); double[] p = s.Line.Off(a, e * (s.Wide / 2 + 3)), q = s.Line.Off(a, e * (s.Wide / 2 + 0.6)); if (OnPlace(q[0], q[2], 0.2, null) || OnStreet(q[0], q[2], 0.2, s) || Built(p[0], p[2], 1.5) || InHall(p[0], p[2])) return false; bool bridge = OnBridge(s, a - 1, a + 1); return bridge || Land.Drop(p[0], p[2], p[1]) > 3; };
            for (int i = 0; i <= steps; ) { if (!open(i)) { i++; continue; } int b = i; while (b + 1 <= steps && open(b + 1)) b++; double a0 = Math.Max(0, i * 2.5 - 1.25), a1 = Math.Min(all, b * 2.5 + 1.25); if (a1 - a0 > 2) Along(s.Line, a0, a1, 10, e * (s.Wide / 2 - 0.35), 0.2, RailHeight / 2, delegate(KitFrame f, double h, double climb, double c0, double c1) { Lay("RAIL", s.Id, f, 0.2, RailHeight / 2, h - 0.1, climb, null); }); i = b + 1; }
        }
        if (s.Kind == "grand") Median(s);
    }
    // The underside of a bridge at `a`, from the street down: a flat bow over a brook, half an ellipse that springs from the walls of a rift.
    public static double ArchLow(double[] b, double a) { double from = b[0] - 3, to = b[1] + 3, t = Math.Max(-1, Math.Min(1, (a - (from + to) / 2) / ((to - from) / 2))); if (b.Length < 3) return -2 - 8.5 * t * t; double most = Math.Min(30, 7 + (to - from) * 0.36); return -3.2 - most * (1 - Math.Sqrt(Math.Max(0, 1 - 0.985 * t * t))); }
    public static bool IsViaduct(IsleStreet s, double[] b) { return Yes(s.O, "viaduct") && b[1] - b[0] > 40; }
    public static int ViaductBays(double[] b) { return Math.Max(2, (int)Math.Round((b[1] - b[0]) / 24)); }
    // A stair of water down the middle of the great ascent, between beds of flowers; one crosses between its basins.
    public static List<double[]> BasinsOf(IsleStreet s) { List<double[]> r = new List<double[]>(); double all = s.Line.Length, from = 20, to = all - 26; int n = Math.Max(2, (int)Math.Round((to - from) / 22)); for (int i = 0; i < n; i++) { double a = from + (to - from) * i / n, b = from + (to - from) * (i + 1) / n - (i % 2 == 1 ? 8 : 0); r.Add(new double[] { a, b, Math.Max(s.Line.At(a)[1], s.Line.At(b)[1]) + 1.3 }); } return r; }
    void Median(IsleStreet s) { foreach (double[] b in BasinsOf(s)) { double[] p = s.Line.At((b[0] + b[1]) / 2); double low = Math.Min(s.Line.At(b[0])[1], s.Line.At(b[1])[1]) - 1; Lay("BOX", "Basin", KitFrame.Facing(p[0], (low + b[2]) / 2, p[2], TurnTo(p[3], p[4]), false), 5, (b[2] - low) / 2, (b[1] - b[0]) / 2, 0, Said("isle", "True")); } Sketch("isle.basins", "street", s); }

    // --- buildings ------------------------------------------------------------------------------------------------------------------------

    void LotPieces(IsleLot l)
    {
        if (l.Type == "ROOM")
        {
            Dictionary<string, object> q = new Dictionary<string, object>(); foreach (string key in new string[] { "person", "goods", "sides", "sign", "signWide", "floor", "counter" }) if (l.O.ContainsKey(key)) q[key] = l.O[key]; q["terminal"] = Str(l.O, "terminal", l.Room); q["dir"] = "-z"; q["bare"] = "1"; q["high"] = 12.0; q["mat"] = Str(l.O, "wall", "Ivory");
            Here(l.X, l.Y, l.Z, l.Yaw + 180); Lodge(l.Room, new double[] { -l.W / 2, l.W / 2, 0, l.D }, 0, q); Box("BOX", l.Room + "Base", 0.05 - l.W / 2, l.W / 2 - 0.05, -5, -1.02, 0.05, l.D - 0.05, Said("look", "base", "mat", "Ashlar")); /* where the ground goes down beside it */ string top = Str(l.O, "top", "VT4"); Villa over = Villa.Kinds[top]; double sx = l.W / over.Wide, sz = l.D / over.Deep; Here(l.X, l.Y + 13, l.Z, l.Yaw); Modules.Add(new WardModule { Name = top, P = new double[] { l.X, l.Y + 13, l.Z }, Yaw = l.Yaw, S = new double[] { sx, 1, sz }, Tint = TintOf(l) }); Body(over, l.W, l.D, TintOf(l)); return;
        }
        Villa v = Villa.Kinds[l.Type]; Here(l.X, l.Y, l.Z, l.Yaw); Modules.Add(new WardModule { Name = l.Type, P = new double[] { l.X, l.Y, l.Z }, Yaw = l.Yaw, Tint = TintOf(l) }); Body(v, l.W, l.D, TintOf(l));
    }
    // Every ward has its own colours of plaster and of roofs ("palettes" of isle.json), and no house wears those of the one beside it.
    Dictionary<IsleLot, string> tints;
    string TintOf(IsleLot l)
    {
        if (tints == null)
        {
            tints = new Dictionary<IsleLot, string>(); object all; Dictionary<string, object> mine = null; if (Land.Raw.TryGetValue("palettes", out all)) { object own; if (((Dictionary<string, object>)all).TryGetValue(Id, out own)) mine = (Dictionary<string, object>)own; } string wall = "", roof = "", before = "";
            foreach (IsleLot o in Land.Lots)
            {
                if (o.Ward != Id) continue; if (mine == null) { tints[o] = ""; continue; } object[] walls = (object[])mine["walls"], roofs = (object[])mine["roofs"]; double h = Isle.Hash(o.X * 0.37 + 2, o.Z * 0.21), k = Isle.Hash(o.Z * 0.43, o.X * 0.19 + 7); int a = (int)(h * walls.Length), b = (int)(k * roofs.Length);
                for (int i = 0; i < walls.Length && (string)walls[a] == wall; i++) a = (a + 1) % walls.Length; for (int i = 0; i < roofs.Length && ((string)roofs[b] == roof || (string)roofs[b] == before); i++) b = (b + 1) % roofs.Length; wall = (string)walls[a]; before = roof; roof = (string)roofs[b]; tints[o] = wall + "|" + roof;
            }
        }
        return tints[l];
    }
    void Body(Villa v, double wide, double deep, string tint)
    {
        bool first = true; List<double[]> own = Blend.Has(v.Name) ? Blend.Solids(v.Name) : new List<double[]>(); if (own.Count > 0)
        {
            KitFrame home = At(0, 0, 0, 0); double[] by = { wide / v.Wide, 1, deep / v.Deep }; foreach (double[] b in own) { for (int i = 0; i < 6; i++) b[i] *= by[i % 3]; WardPiece p = Lay(first ? "HOUSE" : "BOX", v.Name, Leaning(home, yaw, b), b[3] / 2, b[4] / 2, b[5] / 2, 0, Said("isle", "True")); if (first) { p.Look = v.Name; p.Tall = v.Top; p.More["home"] = home; p.More["by"] = by; p.More["tint"] = tint; } first = false; } return;
        }
        foreach (double[] s in v.Solids(wide, deep))
        {
            WardPiece p = Lay(first ? "HOUSE" : "BOX", v.Name, At(s[1], s[2], s[3], s[7]), s[4] / 2, s[5] / 2, s[6] / 2, 0, Said("isle", "True")); if (first) { p.Look = v.Name; p.Tall = v.Top; } if (s[0] > 0) p.More["shape"] = s[0] == 1 ? "Wedge" : "CornerWedge"; first = false;
        }
    }
    void HallPieces(Dictionary<string, object> h)
    {
        double[] at = Row(h["at"]), foot = Row(h["foot"]); string name = Str(h, "module", ""); double turn = Num(h, "yaw", 0), scale = Num(h, "scale", 1); if (name == "Institute") { Academy(at, turn); return; }
        if (h.ContainsKey("line")) { SkyPiece(h, name, at, turn); return; }
        if (Yes(h, "air"))
        {
            Here(at[0], at[1], at[2], turn); Module(name, 0, 0, 0, 0, scale == 1 ? null : Said("scale", scale)); object air; // it hangs: nothing under it but its own model
            if (name == "LowerGallery") foreach (double[] l in new double[][] { new double[] { 0, 9.4, -12, 30, 1.0 }, new double[] { 45, 9.4, -11, 30, 0.9 }, new double[] { -45, 9.4, -11, 30, 0.9 } }) Run(new object[] { "light", l[0], l[1], l[2], l[3], l[4] }); // what its lanterns throw on the stone
            else if (name == "LowerHall") foreach (double w in new double[] { -84, -44, 0, 44, 84 }) Run(new object[] { "light", w, 9.4, w == 0 ? -14.0 : -12.0, 28.0, 0.9 });
            else if (name == "LowerArch") Run(new object[] { "light", 0.0, 10.0, 0.0, 26.0, 0.8 });
            else if (name == "OrbitCrown") { foreach (string part in new string[] { "RayBody", "RayWingP", "RayWingN", "RayTipP", "RayTipN", "RayTail", "RayPlate" }) Run(new object[] { "bring", part }); foreach (double s in new double[] { -1, 1 }) Run(new object[] { "light", s * 13, 36.0, 0.0, 34.0, 0.4 }); }
            else if (name == "CargoFloat") { Run(new object[] { "bring", "FloatCrate" }); for (int i = 0; i < 4; i++) { Here(at[0], at[1], at[2], i * 45); Box("BOX", "HookTop", -5.4, 5.4, -1.4, 0, -2.1, 2.1, null); } Here(at[0], at[1], at[2], turn); }
            else if (name.StartsWith("WellTower")) for (double v = 9; v < (name.EndsWith("West") ? 80 : 60); v += 16) Run(new object[] { "light", 0.0, v, 0.0, 26.0, 0.8 });
            if (h.TryGetValue("bounds", out air)) { double[] b = Row(air); Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Air", F = KitFrame.Facing(at[0], at[1] + b[1] / 2 - 6, at[2], turn, false), X = b[0], Y = b[1] / 2 + 6, Z = b[2] }); } return;
        }
        Here(at[0], at[1], at[2], turn); Dictionary<string, object> o = Said("rock", "True", "look", "way", "skirt", 4.0); double x = foot[0] / 2 + 2, z = foot[1] / 2 + 2; Floor("Hall", -x, x, 0, -z, z, o); Module(name, 0, 0, 0, 0, scale == 1 ? null : Said("scale", scale));
        if (name == "CargoYard") { Run(new object[] { "sign", "sign.adrift", 0.0, 3.3, 12.84, 180.0, 6.4, 2.6, Said("style", "board") }); Run(new object[] { "light", 0.0, 15.0, 0.0, 28.0, 0.8 }); }
        if (name == "BellTower") Run(new object[] { "live", "TownBell", 0.0, 71.0 * scale, 0.0, 0.0, Said("scale", scale) });
        if (name == "WaterMill") Run(new object[] { "live", "MillWheel", -9.4, 4.0, -1.5, 90.0, Said("scale", 1.0) });
        if (name == "WindMast") Run(new object[] { "live", "WindStreamer", 0.0, 36.6 * scale, 0.0, 0.0, Said("scale", scale) });
        if (name == "WindmillSmall") Run(new object[] { "live", "MillSails", 0.0, 11.4 * scale, 4.2 * scale, 0.0, Said("scale", scale) });
    }

    // A tower, a fork or a post of the SkyLines: its front is where the cable leaves. On a platform the pull is always DOWN.
    void SkyPiece(Dictionary<string, object> h, string name, double[] at, double turn)
    {
        Here(at[0], at[1], at[2], turn); Dictionary<string, object> paved = Said("rock", "True", "look", "way", "skirt", 4.0); string id = Str(h, "line", "");
        if (!SkyPlan.Lands(name)) { if (!Yes(h, "air")) Floor("Hall", -4.2, 4.2, 0, -4.2, 4.2, paved); Module(name, 0, 0, 0, 0, null); if (name == "SkyFork") { Run(new object[] { "bring", "SkyTrolley" }); Run(new object[] { "bring", "SkyRing" }); } return; }
        if (Yes(h, "air")) { } else if (name == "SkyTower") Floor("Hall", -13.4, 9, 0, -13.4, 9, paved); else Floor("Hall", -8.6, 8.6, 0, -20.6, 8.6, paved); Module(name, 0, 0, 0, 0, null); double y = SkyPlan.Deck + SkyPlan.Lift(name);
        Lay("ZONE", "Sky" + id, At(0, y + 6.4, 0, 0), 7.2, 6.6, 7.2, 0, null); Run(new object[] { "light", 0.0, y + 11.0, 0.0, 24.0, 0.8 });
        foreach (double s in new double[] { -1, 1 }) Run(new object[] { "sign", "sign.sky." + id.ToLowerInvariant(), 0.0, 20.6 + SkyPlan.Lift(name) + (name == "SkyTower" ? SkyPlan.Clear : 0), s * 6.62, s > 0 ? 0.0 : 180.0, 9.0, 1.3 });
    }

    // A way of stone from a landing down to a street, with a rail on the side where the ground falls away (1: on the left hand).
    void PathPieces(Dictionary<string, object> o)
    {
        double[] a = Row(o["from"]), b = Row(o["to"]); double wide = Num(o, "wide", 6), rail = Num(o, "rail", 0), dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], flat = Math.Sqrt(dx * dx + dz * dz), l = Math.Sqrt(flat * flat + dy * dy);
        Here(0, 0, 0, 0); Ramp("Path", a[0], a[1], a[2], b[0], b[1], b[2], wide, Said("rock", "True", "look", "way", "skirt", 4.0));
        string sign = Str(o, "sign", ""); if (sign != "") { double side = wide / 2 + 1, px = a[0] + dz / flat * side + dx / flat * 2, pz = a[2] - dx / flat * side + dz / flat * 2; Here(px, a[1], pz, 0); Module("WayPost", 0, 0, 0, 0, null); WayArm(sign, px, a[1] + 8.3, pz, TurnTo(dx, dz)); }
        if (rail == 0) return;
        double e = wide / 2 - 0.35, nx = dz / flat * rail * e, nz = -dx / flat * rail * e, v = RailHeight / 2; double[] w = { dx / l, dy / l, dz / l }, u = { -dx / flat * dy / l, flat / l, -dz / flat * dy / l };
        Lay("RAIL", "Path", new KitFrame((a[0] + b[0]) / 2 + nx + u[0] * v, (a[1] + b[1]) / 2 + u[1] * v, (a[2] + b[2]) / 2 + nz + u[2] * v, u, w), 0.2, v, l / 2 - 0.1, dy, null);
    }

    // --- gates between wards ----------------------------------------------------------------------------------------------------------------

    void GateOf(IsleStreet s, IsleNode n, bool end)
    {
        if (s.Ward == n.Ward || s.Ward != Id && n.Ward != Id || s.Cover == "") return; double side = LanesOf(s)[0][0], all = s.Line.Length, e = end ? all : 0; double[] at = s.Line.Off(e, side), a = s.Line.Off(end ? all - 7 : 7, side); double g = Math.Atan2(at[2] - n.Z, at[0] - n.X); double[] b = { n.X + Math.Cos(g) * (n.R - 5), n.Y, n.Z + Math.Sin(g) * (n.R - 5) };
        WardPiece box = new WardPiece { Kind = "GATE", Name = "Gate", F = KitFrame.Facing(at[0], at[1] + LaneHigh / 2, at[2], TurnTo(at[3], at[4]), false), X = s.CoverWide / 2 - 0.4, Y = LaneHigh / 2, Z = 4 }; Gates.Add(new WardGate { Id = s.Id + "_" + n.Id, From = s.Ward, To = n.Ward, A = new double[] { a[0], a[1], a[2] }, B = b, Box = box });
    }

    // --- furniture ---------------------------------------------------------------------------------------------------------------------------

    bool Free(double x, double y, double z, double room)
    {
        IsleNode gate; if (Land.Nodes.TryGetValue("ARENA", out gate)) { double dx = gate.X - 9.5 - x, dz = gate.Z - 31 - z; if (dx * dx + dz * dz < (room + 9) * (room + 9)) return false; } // the gate of the guardian is seen from its street
        foreach (WardPoint p in Points) if ((p.Kind == "PERSON" || p.Kind == "CHECKPOINT" || p.Kind == "ANCHOR" || p.Kind == "TERMINAL") && Math.Pow(p.P[0] - x, 2) + Math.Pow(p.P[2] - z, 2) < (room + (p.Kind == "CHECKPOINT" ? 5 : 2)) * (room + (p.Kind == "CHECKPOINT" ? 5 : 2))) return false;
        foreach (WardGate g in Gates) { double[] l = g.Box.Local(new double[] { x, y + 3, z }); if (Math.Abs(l[0]) < g.Box.X + room && Math.Abs(l[2]) < g.Box.Z + room) return false; }
        foreach (IsleLot l in Land.Lots) if (l.Type == "ROOM" && Math.Pow(l.X - x, 2) + Math.Pow(l.Z - z, 2) < Math.Pow(6.5 + room, 2)) return false;
        foreach (WardPiece p in Pieces) { if (!p.Solid || p.Kind == "FLOOR" || p.Kind == "RAMP" || p.Kind == "ROOF") continue; if (Math.Abs(p.F.O[0] - x) > 70 || Math.Abs(p.F.O[2] - z) > 70) continue; double[] l = p.Local(new double[] { x, y + 2, z }); if (Math.Abs(l[0]) < p.X + room && Math.Abs(l[1]) < p.Y + 2 && Math.Abs(l[2]) < p.Z + room) return false; }
        return true;
    }
    void Set(string what, double x, double y, double z, double turn, double room)
    {
        if (!Free(x, y, z, room)) return; Here(x, y, z, turn); if (what == "Ring") Ring(0, 0, 0); else if (what == "OrbitLamp") { Module("OrbitLamp", 0, 0, 0, 0, null); Run(new object[] { "light", 0.0, 9.0, 0.0, 28.0, 0.9 }); } else Module(what, 0, 0, 0, 0, null);
    }
    // What stands around a place, from its east side on to the south, and what stands farther in: every place is known by it. The
    // arrival is the one of board 01-MASTER: stalls on the right hand, blossom and cypresses on the left.
    static readonly Dictionary<string, string[]> Casts = new Dictionary<string, string[]> {
        { "ARRIVAL", new string[] { "MarketStallA MarketStallB MarketStallC - - PlanterLong - PlanterLong TreeRose FlowerBed TreeWisteria BannerMast TreeRose FlowerBed TreeWisteria PlanterCypress OrbitLamp - - OrbitLamp PlanterCypress TreeRose BannerMast MarketStallB", "Ring FlowerBed - FlowerBed Ring FlowerBed - FlowerBed", "OrbitLamp" } }, // clear on the axis, from where one arrives to the Heart
        { "ORBIT", new string[] { "PlanterCypress OrbitLamp BannerMast PlanterLong TreeClipped Bench Ring PlanterRound PlanterCypress OrbitLamp BannerMast PlanterLong TreeClipped Bench OrbitLamp PlanterCypress Bench PlanterLong PlanterLong Bench PlanterCypress OrbitLamp BannerMast PlanterRound", "GardenBedA Ring", "" } }, // only low things to the north: nothing stands between the square and the Heart
        { "INST", new string[] { "BannerMast OrbitLamp PlanterCypress Ring Bench PlanterRound", "Ring PlanterRound", "" } },
        { "ARCH", new string[] { "TreeOlive OrbitLamp Ring Bench PlanterRound Ring" } }, { "MILL", new string[] { "Hydrangea Ring Bench OrbitLamp" } }, { "TANNER", new string[] { "StreetTable OrbitLamp PlanterRound Ring TreeClipped Ring" } },
        { "GLASS", new string[] { "FlowerBed Ring TreeWisteria OrbitLamp Hydrangea Bench" } }, { "MEADOW", new string[] { "TreeRose Ring FlowerBed OrbitLamp" } }, { "KITE", new string[] { "WindVane Ring Bench TreeOlive OrbitLamp FlowerBed" } }, { "LAKE", new string[] { "TreeWisteria Ring StreetTable OrbitLamp" } },
        { "CHIMNEY", new string[] { "StreetTable Ring PlanterRound OrbitLamp TreeGold Bench" } }, { "ROOFLINE", new string[] { "TreeClipped Ring PlanterLong OrbitLamp StreetTable BannerMast" } }, { "PALACE", new string[] { "PlanterCypress Ring BannerMast OrbitLamp" } },
        { "BOND", new string[] { "MarketStallB Ring PlanterRound MarketStallC OrbitLamp BannerMast" } }, { "TRAM", new string[] { "MarketStallC OrbitLamp StreetTable Ring MarketStallA TreeRose" } }, { "RIGGERS", new string[] { "MarketStallA Ring OrbitLamp PlanterRound" } },
        { "OBS", new string[] { "PlanterCypress Ring OrbitLamp Bench" } }, { "PIER", new string[] { "WindVane OrbitLamp Ring BannerMast Bench PlanterRound" } }, { "CROSSING", new string[] { "BannerMast Ring OrbitLamp PlanterCypress" } }, { "RUIN", new string[] { "TreeOlive Ring FlowerBed Bench" } }, { "ARENA", new string[] { "- - - -" } } };
    static readonly string[][] Ways = { // along the streets: the market side, the homes, the paths through the green
        new string[] { "OrbitLamp", "MarketStallA", "Ring", "PlanterCypress", "StreetTable", "OrbitLamp", "TreeRose", "MarketStallC", "BannerMast", "Ring", "PlanterLong", "MarketStallB" },
        new string[] { "OrbitLamp", "TreeWisteria", "Ring", "PlanterRound", "Bench", "TreeCypress", "OrbitLamp", "PlanterLong", "Ring", "TreeRose", "PlanterCypress", "StreetTable" },
        new string[] { "OrbitLamp", "TreeOlive", "Ring", "FlowerBed", "TreeRose", "Bench", "OrbitLamp", "Hydrangea", "Ring", "GardenArch", "TreeCypress", "PlanterRound" } };
    // What stands at one spot of a place: the model, degrees from the east over the south, studs from the middle, the way it looks.
    static readonly Dictionary<string, object[][]> Spots = new Dictionary<string, object[][]> {
        { "ARRIVAL", new object[][] { new object[] { "StreetTable", 14.0, 44.0, 180.0 }, new object[] { "GardenArch", 85.0, 50.0, 270.0 }, new object[] { "Hydrangea", 75.0, 47.5, 270.0 }, new object[] { "Hydrangea", 95.0, 47.5, 270.0 } } } }; // board 02 VIEWS, arrival: one walks out under blossom
    static double Room(string what) { return what.StartsWith("Tree") || what == "BeaconPillar" ? 2.4 : what.StartsWith("MarketStall") ? 3.6 : what == "PlanterLong" || what == "FlowerBed" || what == "GardenArch" ? 3 : what == "StreetTable" || what == "PlanterCypress" ? 2.4 : what.StartsWith("GardenBed") ? 7 : 1.6; }
    void Around(IsleNode n, string cast, int count, double shift, Func<double, double> radius) { string[] of = cast.Split(' '); if (cast != "") for (int i = 0; i < count; i++) { string what = of[i % of.Length]; double g = (i + shift) * 2 * Math.PI / count, r = radius(g); if (what == "-" || Mouth(n, g, r, 1.5) != null || AtPath(n.X + Math.Cos(g) * r, n.Z + Math.Sin(g) * r)) continue; if ((what.StartsWith("Tree") || what == "PlanterCypress") && NearReturn(n, n.X + Math.Cos(g) * r, n.Z + Math.Sin(g) * r)) what = "PlanterRound"; Set(what, n.X + Math.Cos(g) * r, n.Y, n.Z + Math.Sin(g) * r, TurnTo(-Math.Cos(g), -Math.Sin(g)), Room(what)); } }
    // Where a player comes back after a fall no crown may hang between the camera and them.
    static bool NearReturn(IsleNode n, double x, double z)
    {
        object v; if (!n.O.TryGetValue("checks", out v)) return false;
        foreach (object item in (object[])v) { object[] a = (object[])item; double g = D(a[1]) * Math.PI / 180, q = a.Length > 3 ? D(a[3]) : n.R - 5, dx = n.X + Math.Cos(g) * q - x, dz = n.Z + Math.Sin(g) * q - z; if (dx * dx + dz * dz < 13 * 13) return true; }
        return false;
    }
    void FurnishPlace(IsleNode n)
    {
        string center = Str(n.O, "center", ""); double turn = Num(n.O, "turn", 0); Here(n.X, n.Y, n.Z, turn); if (center != "" && center != "Compass") Module(center, 0, 0, 0, 0, null); double inner = n.R - 10, open = inner - 3.5; bool big = n.R > 40; string[] cast; if (!Casts.TryGetValue(n.Id, out cast)) cast = new string[] { "OrbitLamp Ring Bench PlanterRound" };
        Around(n, cast[0], big ? n.R > 60 ? 24 : 18 : 12, 0.5, delegate(double g) { return Covered(n, g) ? open : n.R - 3; }); bool axis = cast.Length > 2 && cast[2] != ""; if (cast.Length > 1) Around(n, cast[1], 8, axis ? 0 : 0.25, delegate(double g) { return open * 0.62; }); if (axis) Around(n, cast[2], 8, 0.5, delegate(double g) { return open * 0.8; });
        object[][] spots; if (Spots.TryGetValue(n.Id, out spots)) foreach (object[] o in spots) { double g = (double)o[1] * Math.PI / 180, look = (double)o[3] * Math.PI / 180, r = (double)o[2]; Set((string)o[0], n.X + Math.Cos(g) * r, n.Y, n.Z + Math.Sin(g) * r, TurnTo(Math.Cos(look), Math.Sin(look)), Room((string)o[0])); }
        if (n.Id == "ARENA") Terrace(n); Signpost(n);
        // green that hangs over the rim where the ground falls away
        int m = Math.Max(6, (int)(n.R * 2 * Math.PI / 19)); for (int i = 0; i < m; i++) { double g = (i + 0.35) * 2 * Math.PI / m, x = Math.Cos(g), z = Math.Sin(g); if (Mouth(n, g, n.R, 7) == null) Drape(n.X + x * (n.R + 0.5), n.Y - 0.5, n.Z + z * (n.R + 0.5), x, z, i + n.Id.Length); }
    }
    // The stones that project an orbit and what takes one there (board GT-P03-POI-01). Where they stand is also in ExplorationRules.Stones.
    void Wayside()
    {
        // The hook takes straight edges: four bars across a round floor give it eight of them, close under the rim.
        Action<double, double, double, double, double> rim = delegate(double x, double y, double z, double top, double r) { for (int i = 0; i < 4; i++) { Here(x, y, z, i * 45); Box("BOX", "HookTop", -r * 0.94, r * 0.94, top - 1.4, top, -r * 0.34, r * 0.34, null); } };
        if (Id == "ARCHIVE_HILL")
        {
            Here(-213, 181.4, -372, 0); Module("StoneRound", 0, 0, 0, 0, null); Module("OrbitStone", 0, 0.3, 0, 0, null);
            Here(-208.4, 181.7, -373.6, TurnTo(0.72, -0.69)); Module("SkyScope", 0, 0, 0, 0, null); // it looks at the Heart
            foreach (double[] p in new double[][] { new double[] { -222, -366 }, new double[] { -221, -380.5 } }) OnGround("OrbitLamp", p[0], p[1], 0);
            OnGround("Bench", -223, -372.5, TurnTo(1, -0.1)); foreach (double[] p in new double[][] { new double[] { -225, -378 }, new double[] { -225.5, -367 }, new double[] { -215, -361.5 }, new double[] { -217, -383 } }) OnGround("Hydrangea", p[0], p[1], p[0] * 7);
        }
        else if (Id == "TRAMSHED") { Here(300, 181.6, -92, 0); Module("StonePerch", 0, 0, 0, 0, null); Module("OrbitStone", 0, 0, 0, 0, null); rim(300, 181.6, -92, 0, 5.8); }
        else if (Id == "RIGGERS_REST") { Here(404, 168, -163, 0); Module("RiggerMast", 0, 0, 0, 0, null); Module("OrbitStone", 0, 32, 0, 0, null); rim(404, 168, -163, 32, 5.8); rim(404, 168, -163, 17, 7.2); }
        else if (Id == "KITE_GREEN")
        {
            Here(-741.5, 250.2, -497, 90); Module("RockIsletB", 0, 0, 0, 0, null); Module("StoneRound", 1.5, 0.1, 1, 0, null); Module("OrbitStone", 1.5, 0.4, 1, 0, null); Box("BOX", "HookTop", -5.5, 5.5, -1.6, 0, 10.5, 13.9, null);
            Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Air", F = KitFrame.Facing(-728, 260, -497, 0, false), X = 36, Y = 34, Z = 34 });
            foreach (double z in new double[] { -488.5, -506 }) { Here(-706.5, z < -500 ? 253.6 : 250.2, z, 0); Module("RoofMark", 0, 0, 0, 0, null); } // from between the two one leaps
        }
        else if (Id == "LONG_PIER")
        {
            Here(286, 289.6, -1140, 0); Module("OrbitStone", 0, 0, 0, 0, null);
            Here(300, 289.6, -1160.4, 0); Module("ShipGate", 0, 0, 0, 0, null); Run(new object[] { "sign", "sign.closed", 0.0, 2.35, 0.14, 180.0, 4.2, 1.7, Said("style", "board") });
            foreach (double x in new double[] { 316.5, 274 }) { double dx = x - 300, dz = -24, l = Math.Sqrt(dx * dx + dz * dz); Here(300 + dx / l * 31, 289.6, -1126 + dz / l * 31, TurnTo(dx, dz)); Module("SkyScope", 0, 0, 0, 0, null); }
        }
        // the six pages (ExplorationRules.Finds has the same places): who reads one stands before its front
        object[][] pages = { new object[] { "APOTHECARY_WALK", -317.2, 213.1, -480.0, -90.0 }, new object[] { "MILLRACE", -236.2, 147.1, -69.4, 135.0 }, new object[] { "KITE_GREEN", -684.7, 263.5, -523.2, 50.0 }, new object[] { "CHIMNEY_ROW", -623.2, 301.1, -721.0, 35.0 }, new object[] { "WATERSTAIR", -240.5, 396.0, -910.0, -158.0 }, new object[] { "ARCHIVE_HILL", -133.8, 128.2, -398.8, 0.0 } };
        foreach (object[] p in pages) if ((string)p[0] == Id) { Here((double)p[1], (double)p[2], (double)p[3], (double)p[4]); Module(Id == "ARCHIVE_HILL" ? "FindStandUnder" : "FindStand", 0, 0, 0, 0, null); }
        if (Id == "WHITE_STAIRS") { Here(-8, 145, -393, 0); Module("OrbitStoneUnder", 0, 0, 0, 0, null); Run(new object[] { "bring", "OrbitEcho" }); Run(new object[] { "bring", "OrbitHoop" }); }
    }

    // A thing on the meadow: as deep as the ground is there.
    void OnGround(string what, double x, double z, double turn) { Here(x, Land.HeightAt(x, z), z, turn); Module(what, 0, 0, 0, 0, null); }

    // One signpost for every square, where no street is in its way: an arm for each street, with the name of the square it leads to, and
    // one for what lies beside it. It stands so that one sees it on coming in, and never on the axis of a street.
    static readonly Dictionary<string, object[][]> WaysTo = new Dictionary<string, object[][]> {
        { "ARCH", new object[][] { new object[] { "way.LOOKOUT", -213.0, -372.0 } } }, { "TRAM", new object[][] { new object[] { "way.ROOF", 290.0, -92.0 } } }, { "RIGGERS", new object[][] { new object[] { "way.MAST", 404.0, -163.0 } } },
        { "KITE", new object[][] { new object[] { "way.RIM", -706.0, -497.0 } } }, { "PIER", new object[][] { new object[] { "way.SKYPORT", 300.0, -1092.0 } } }, { "ORBIT", new object[][] { new object[] { "way.SKYLINE", 38.6, -347.1 } } },
        { "BOND", new object[][] { new object[] { "way.SKYLINE", 235.5, -346.9 }, new object[] { "way.CARGO", 222.0, -412.0 } } }, { "INST", new object[][] { new object[] { "way.INSTITUTE", 440.0, -430.0 }, new object[] { "way.SKYLINE", 379.0, -420.0 } } } };
    void Signpost(IsleNode n)
    {
        List<object[]> arms = new List<object[]>(); foreach (IsleArm a in n.Arms) { IsleNode to = a.End ? a.Street.From : a.Street.To; arms.Add(new object[] { "ex." + to.Id, n.X + Math.Cos(a.Angle) * (n.R + 6), n.Z + Math.Sin(a.Angle) * (n.R + 6) }); }
        object[][] more; if (WaysTo.TryGetValue(n.Id, out more)) arms.AddRange(more); if (arms.Count == 0) return;
        bool ring = n.Id == "ARENA"; // one fights there: its post stands at the edge, beside the arcade one leaves by
        double best = -1e9, bx = 0, bz = 0; foreach (double share in ring ? new double[] { 1.35 } : new double[] { 0.55, 0.68, 0.8 }) for (int i = 0; i < 36; i++)
        {
            if (ring && (i < 15 || i > 20)) continue;
            double g = i * Math.PI / 18, r = (n.R - 10) * share, x = n.X + Math.Cos(g) * r, z = n.Z + Math.Sin(g) * r, side = 99; if (!Free(x, n.Y, z, 2.2) || NearReturn(n, x, z)) continue;
            foreach (object[] a in arms) { double ax = (double)a[1] - n.X, az = (double)a[2] - n.Z, l = Math.Sqrt(ax * ax + az * az), along = ((x - n.X) * ax + (z - n.Z) * az) / l; if (along > 0) side = Math.Min(side, Math.Abs((x - n.X) * az - (z - n.Z) * ax) / l); }
            double worth = Math.Min(side, 11) - share * 3; if (worth > best) { best = worth; bx = x; bz = z; }
        }
        if (best < -1e8) return; Here(bx, n.Y, bz, 0); Module("WayPost", 0, 0, 0, 0, null);
        for (int i = 0; i < arms.Count; i++)
            WayArm((string)arms[i][0], bx, n.Y + 9.6 - i * 1.3, bz, TurnTo((double)arms[i][1] - bx, (double)arms[i][2] - bz));
    }
    void WayArm(string text, double x, double y, double z, double turn)
    {
        Here(x, y, z, turn - 90); Module("WayArm", 0, 0, 0, 0, null);
        foreach (double s in new double[] { -1, 1 }) Run(new object[] { "sign", text, 2.75, 0.0, s * 0.235, s > 0 ? 180.0 : 0.0, 4.4, 0.8, Said("style", "way") });
    }
    bool AtPath(double x, double z) { return Land.Paths.Exists(delegate(Dictionary<string, object> o) { double[] a = Row(o["from"]), b = Row(o["to"]); return Math.Min(Math.Pow(a[0] - x, 2) + Math.Pow(a[2] - z, 2), Math.Pow(b[0] - x, 2) + Math.Pow(b[2] - z, 2)) < 64; }); }

    // The terrace of the training guardian (board GT-P03-BOSS-01): who waits there, the line its leap never crosses (CreatureRules: 23 that
    // it goes from the middle, and not quite 5 that it hits), and two towers to catch one's breath on.
    void Terrace(IsleNode n)
    {
        Action<double, double, double> stand = delegate(double degrees, double far, double look) { double g = degrees * Math.PI / 180, l = look * Math.PI / 180; Here(n.X + Math.Cos(g) * far, n.Y, n.Z + Math.Sin(g) * far, TurnTo(Math.Cos(l), Math.Sin(l))); };
        stand(248.9, 38, 280); Module("GuardianEasel", 0, 0, 0, 0, null); Run(new object[] { "sign", "sign.guardian", 0.0, 4.15, 0.42, 180.0, 4.0, 1.9, Said("style", "board") });
        stand(252.8, 28.85, 252.8); Module("SafeStrip", 0, 0, 0, 0, null); Run(new object[] { "sign", "sign.entry", 0.0, 0.07, 0.0, -90.0, 5.2, 1.15, Said("style", "floor") });
        foreach (double g in new double[] { 47, 133 }) { stand(g, 36.5, g + 180); Module("RestTower", 0, 0, 0, 0, null); Run(new object[] { "sign", "sign.rest", 0.0, 3.3, 2.42, 180.0, 3.2, 0.8 }); Box("BOX", "HookTop", -3.8, 3.8, 13.6, 15, -3.8, 3.8, null); Ring(0, 15, -3); } // the hook takes the square in the round platform; the ring stands behind the landing
        Run(new object[] { "bring", "FieldRing" }); Run(new object[] { "bring", "FieldArrow" });
    }
    // A curtain of leaves and blossom over an edge that looks to (dx, dz), when there is room for it below.
    void Drape(double x, double y, double z, double dx, double dz, int number)
    {
        double px = x + dx * 4, pz = z + dz * 4, drop = Land.LandAt(px, pz) ? Land.Drop(px, pz, y) : 40; if (drop < 7 || Built(px, pz, 5) || OnPlace(px, pz, 2, null) || OnStreet(px, pz, 2, null) || InHall(px, pz)) return; double h = Isle.Hash(x * 0.37, z * 0.23); if (h < 0.22) return;
        string what = drop > 26 && h > 0.6 ? "HangGreenC" : drop > 15 ? "HangGreenB" : "HangGreenA"; double own = what == "HangGreenC" ? 22 : what == "HangGreenB" ? 14 : 8, size = Math.Round(Math.Min(1.35, Math.Max(0.7, 0.9 + 0.5 * h)), 2); Here(x, y, z, TurnTo(dx, dz)); Module(what, 0, 0, 0, 0, Said("scale", new object[] { size, Math.Round(Math.Min(size, drop / own), 2), 1.0 }));
    }
    // No crown beside the tower of a SkyLine either: whoever arrives has the camera behind them.
    bool NearDock(double x, double z) { foreach (Dictionary<string, object> h in Land.Halls) if (SkyPlan.Lands(Str(h, "module", ""))) { double[] at = Row(h["at"]); if (Math.Pow(at[0] - x, 2) + Math.Pow(at[2] - z, 2) < 19 * 19) return true; } return false; }
    void FurnishStreet(IsleStreet s)
    {
        double all = s.Line.Length; bool wild = Str(s.O, "style", "") == "pergola"; string[] cast = Ways[s.Id == "EAST_AVENUE" || s.Id == "TRAM_STREET" || s.Id == "RIGGER_ROAD" || s.Id == "INSTITUTE_WAY" || s.Id == "RIGGERS_RISE" ? 0 : wild ? 2 : 1]; if (s.O.ContainsKey("cast")) cast = Array.ConvertAll((object[])s.O["cast"], delegate(object o) { return (string)o; }); int n = (int)((all - 8) / 9.5), start = s.Id.Length % cast.Length; List<double[]> lanes = LanesOf(s); double e = lanes.Count == 0 ? 1 : -lanes[0][1];
        for (int i = 0; i < n; i++)
        {
            double a = 5 + (all - 10) * (i + 0.5) / n; string what = cast[(i + start) % cast.Length]; bool steep = Math.Abs(s.Line.At(Math.Min(all, a + 3))[1] - s.Line.At(Math.Max(0, a - 3))[1]) > 1.3; if (steep && Room(what) > 2.5) what = "PlanterRound"; if (OnBridge(s, a - 3, a + 3) && what.StartsWith("Tree")) what = "BannerMast";
            if (lanes.Count == 2) { foreach (double d in new double[] { -1, 1 }) { if (what == "Bench") continue; double[] q = s.Line.Off(a, d * (s.Wide / 2 - s.CoverWide - 1.6)); Set(Room(what) > 2 ? "PlanterRound" : what, q[0], q[1], q[2], TurnTo(q[4] * d, -q[3] * d), 1.4); } continue; }
            double[] p = s.Line.Off(a, e * (s.Wide / 2 - (what.StartsWith("MarketStall") ? 3.4 : what == "GardenArch" ? 5 : 2.3))); if (what.StartsWith("Tree") && NearDock(p[0], p[2])) what = "PlanterRound"; if (AtPath(p[0], p[2])) continue; Set(what, p[0], p[1], p[2], what == "GardenArch" ? TurnTo(p[3], p[4]) : TurnTo(p[4] * e, -p[3] * e), what == "GardenArch" ? 1.4 : Math.Min(3.4, Room(what)));
        }
        foreach (double d in new double[] { -1, 1 }) for (double a = 9; a < all - 8; a += 17) { if (OnBridge(s, a - 6, a + 6)) continue; double[] p = s.Line.Off(a, d * (s.Wide / 2 + 0.5)); Drape(p[0], p[1] - 0.5, p[2], -p[4] * d, p[3] * d, (int)a); }
    }

    // --- woods and rocks -------------------------------------------------------------------------------------------------------------------------


    void Wild()
    {
        const double step = 12; Isle o = Land; for (double z = o.Z0; z < o.Z0 + o.NZ * Isle.Cell; z += step) for (double x = o.X0; x < o.X0 + o.NX * Isle.Cell; x += step)
            {
                double h1 = Isle.Hash(x * 0.13, z * 0.17), h2 = Isle.Hash(x * 0.31 + 5, z * 0.07), h3 = Isle.Hash(x * 0.05, z * 0.29 + 9), px = x + (h1 - 0.5) * step, pz = z + (h2 - 0.5) * step; int c = o.CellAt(px, pz); if (c < 0 || !o.Land[c] || o.WardOf[c] != Id || o.Wet[c] != 0 || o.Inner[c] < 9 || o.Away[c] < 6 || InHall(px, pz) || Land.Hollowed(px, pz) || InGlade(px, pz) || Land.Walled(px, pz, 1.6)) continue;
                double y = o.HeightAt(px, pz), slope = Math.Max(Math.Abs(o.HeightAt(px + 4, pz) - y), Math.Abs(o.HeightAt(px, pz + 4) - y)) / 4, wood = 0.5 + 0.5 * Isle.Noise(px / 62, pz / 62, 31) + 0.22 * Isle.Noise(px / 21, pz / 21, 32); if (slope > 1.1) continue;
                bool verge = o.Away[c] < 22, high = y > 225; double bed = Isle.Noise(px / 44, pz / 44, 53); if (h3 > (high ? 0.2 + wood * 0.62 : 0.26 + wood * 0.66)) { if (verge && slope < 0.6 && h3 < 0.8) { Grown(h2 < 0.45 ? "Hydrangea" : h2 < 0.75 ? "Bush" : "WildFlowers", px, y - 0.15, pz, h1 * 360, 0.8 + h2 * 0.5); continue; } if (h3 > 0.93 && slope < 0.9) Grown(h1 < 0.5 ? "WildRock" : "WildRock2", px, y - 0.3, pz, h2 * 360, 0.7 + h1 * 1.1); else if (slope < 0.8 && bed > 0.08) Grown("WildFlowers", px, y - 0.1, pz, h2 * 360, 1.25 + h1 * 0.7); else if (slope < 0.8 && bed < -0.3 && h2 < 0.45) Grown(h1 < 0.5 ? "Bush" : "Hydrangea", px, y - 0.2, pz, h2 * 800, 1.1 + h1 * 0.7); else if (h3 > 0.8) Grown("WildFlowers", px, y - 0.1, pz, h2 * 360, 0.9 + h1 * 0.6); else if (h2 < 0.55) Grown("WildGrass", px, y - 0.1, pz, h1 * 360, 1 + h2 * 0.9); continue; }
                double tone = Isle.Noise(px / 90, pz / 90, 41); string kind = slope > 0.62 ? "WildCypress" : high ? (tone > 0.18 ? (h1 < 0.5 ? "WildRose" : h1 < 0.68 ? "WildOlive" : "WildCypress") : tone < -0.25 ? (h1 < 0.42 ? "WildDeep" : "WildCypress") : h1 < 0.26 ? "WildLeaf" : h1 < 0.44 ? "WildOlive" : h1 < 0.56 ? "WildDeep" : "WildCypress") : tone > 0.32 ? (h1 < 0.65 ? "WildRose" : "WildOlive") : tone < -0.3 ? (h1 < 0.6 ? "WildDeep" : "WildCypress") : h1 < 0.4 ? "WildDeep" : h1 < 0.72 ? "WildLeaf" : h1 < 0.88 ? "WildOlive" : "WildCypress"; Grown(kind, px, y - 0.5, pz, h2 * 360, (high ? 0.8 : 1.05) + 0.55 * h2);
            }
    }

    // The glades: on the widest level greens, where no street leads, somebody has made a place to rest under a tree, with flowers
    // around it and a lamp that says so from afar (board GT-RESET02 01-MASTER: gardens between the houses and the rim). They are
    // chosen by the ground itself, the same ones for every ward: the levellest first, and never two close together.
    static List<double[]> glades; static Isle gladesOf; const double GladeRoom = 13;
    static List<double[]> Glades(Isle o)
    {
        if (gladesOf == o) return glades; List<double[]> found = new List<double[]>(); for (double z = o.Z0; z < o.Z0 + o.NZ * Isle.Cell; z += 8) for (double x = o.X0; x < o.X0 + o.NX * Isle.Cell; x += 8)
            {
                int c = o.CellAt(x, z); if (c < 0 || !o.Land[c] || o.Inner[c] < 24 || o.Away[c] < 19 || o.Hollowed(x, z)) continue; double y = o.HeightAt(x, z), low = y, high = y; bool open = true;
                for (int i = 0; i < 12 && open; i++) foreach (double r in new double[] { 5, 10 }) { double px = x + Math.Cos(i * Math.PI / 6) * r, pz = z + Math.Sin(i * Math.PI / 6) * r; int q = o.CellAt(px, pz); if (q < 0 || !o.Land[q] || o.Wet[q] != 0 || o.WardOf[q] != o.WardOf[c] || Taken(o, px, pz)) { open = false; break; } double h = o.HeightAt(px, pz); low = Math.Min(low, h); high = Math.Max(high, h); }
                if (open && high - low < 5.5) found.Add(new double[] { x, y, z, high - low, 0 });
            }
        found.Sort(delegate(double[] a, double[] b) { int s = a[3].CompareTo(b[3]); return s != 0 ? s : a[0] != b[0] ? a[0].CompareTo(b[0]) : a[2].CompareTo(b[2]); });
        List<double[]> kept = new List<double[]>(); foreach (double[] f in found) { bool far = kept.Count < 16; foreach (double[] k in kept) far &= Math.Pow(k[0] - f[0], 2) + Math.Pow(k[2] - f[2], 2) > 78 * 78; if (far) { f[4] = kept.Count; kept.Add(f); } }
        gladesOf = o; glades = kept; return kept;
    }
    static bool Taken(Isle o, double x, double z) { foreach (Dictionary<string, object> h in o.Halls) { double[] at = Row(h["at"]), foot = Row(h["foot"]); if (Isle.FromRect(x, z, at[0], at[2], foot[0] / 2 + 6, foot[1] / 2 + 6, Num(h, "yaw", 0)) < 0) return true; } foreach (double[] r in o.Reserved) if (Isle.FromRect(x, z, r[0], r[1], r[2] + 4, r[3] + 4, r[4]) < 0) return true; return false; }
    bool InGlade(double x, double z) { foreach (double[] g in Glades(Land)) if (Math.Pow(g[0] - x, 2) + Math.Pow(g[2] - z, 2) < GladeRoom * GladeRoom) return true; return false; }
    void Glade(double[] g)
    {
        double turn = TurnTo(-g[0], -520 - g[2]); // it opens to the Heart
        Action<string, double, double, double, double> put = delegate(string what, double a, double r, double look, double size) { double t = (turn + a) * Math.PI / 180, x = g[0] + Math.Sin(t) * r, z = g[2] + Math.Cos(t) * r; Here(x, Land.HeightAt(x, z) - 0.12, z, turn + look); Module(what, 0, 0, 0, 0, size == 1 ? null : Said("scale", size)); if (what == "OrbitLamp") Run(new object[] { "light", 0.0, 9.0, 0.0, 28.0, 0.9 }); };
        switch ((int)g[4] % 4)
        {
            case 0: put("TreeRing", 0, 0, 0, 1); put("OrbitLamp", 62, 9.5, 0, 1); put("Hydrangea", 130, 9.5, 130, 1); put("Hydrangea", 230, 9.5, 230, 1); put("WildFlowers", 180, 10.5, 40, 1.4); break;
            case 1: put("TreeRose", 180, 5.5, 0, 1.1); put("Bench", 118, 6.5, 0, 1); put("Bench", 242, 6.5, 0, 1); put("OrbitLamp", 78, 8.5, 0, 1); put("FlowerBed", 180, 10.5, 0, 1); put("WildFlowers", 300, 10, 90, 1.3); break;
            case 2: put("GardenBedA", 180, 4.5, 0, 1); put("GardenArch", 0, 8.5, 0, 1); put("Bench", 90, 7.6, -60, 1); put("OrbitLamp", 275, 9, 0, 1); put("WildFlowers", 215, 11.5, 10, 1.3); break;
            default: put("TreeWisteria", 180, 5, 0, 1.15); put("StreetTable", 45, 5.5, 0, 1); put("OrbitLamp", 300, 8, 0, 1); put("Hydrangea", 120, 9.5, 120, 1); put("Hydrangea", 180, 10.8, 180, 1); put("WildFlowers", 245, 10, 60, 1.3); break;
        }
    }
    void Grown(string name, double x, double y, double z, double turn, double size) { Here(x, y, z, turn); Module(name, 0, 0, 0, 0, Said("scale", Math.Round(size, 2))); }

    // Where a river ends at the rim, and where it comes out of the hill.
    void Falls()
    {
        for (int r = 0; r < Land.Rivers.Count; r++)
        {
            IsleLine l = Land.Rivers[r]; double a = l.Length; while (a > 0 && !Land.LandAt(l.At(a)[0], l.At(a)[2])) a -= 1; double[] p = l.At(a); int c = Land.CellAt(p[0], p[2]); if (c < 0 || Land.WardOf[c] != Id || Land.Inner[c] > 40) continue; IsleCrag by = null; double best = 1e9; foreach (IsleCrag g in Land.Crags) { double dx = g.B[0] - g.A[0], dz = g.B[2] - g.A[2], t = Math.Max(0, Math.Min(1, ((p[0] - g.A[0]) * dx + (p[2] - g.A[2]) * dz) / (dx * dx + dz * dz))), d = Math.Pow(g.A[0] + dx * t - p[0], 2) + Math.Pow(g.A[2] + dz * t - p[2], 2); if (d < best) { best = d; by = g; } }
            double wide = Land.Broad(r, a); string what = wide > 26 ? "FallGreat" : wide > 19 ? "FallTwin" : wide > 14 ? "FallStep" : "FallTall"; double own = what == "FallGreat" ? 35 : what == "FallTwin" ? 26 : what == "FallStep" ? 26 : 17, size = Math.Round(Math.Max(0.8, Math.Min(1.25, wide / own)), 2), turn = by == null ? TurnTo(p[3], p[4]) : by.Yaw; Here(p[0], p[1] + 0.35, p[2], turn); Module(what, 0, 0, 3, 0, Said("scale", new object[] { size, 1.0, 1.0 }));
        }
        foreach (double[] f in Land.Cascades) { int c = Land.CellAt(f[0], f[2]); if (c >= 0 && Land.WardOf[c] == Id) { Here(f[0], f[1], f[2], f[3]); Module("FallLow", 0, 0, 0, 0, Said("scale", new object[] { f[4], f[5], 1.0 })); } } // where a river drops into a lake
        foreach (double[] f in Land.Springs) if (Land.WardOf[Land.CellAt(f[0], f[2])] == Id) { Here(f[0], f[1], f[2], f[3]); Module("Fall" + (f[4] == 0 ? "Tall" : f[4] == 1 ? "Twin" : "Step"), 0, 0, 0, 0, null); }
    }

    // --- the air of a ward -----------------------------------------------------------------------------------------------------------------------------

    void BoundsOfIsle()
    {
        Isle o = Land; double high = -1e9; foreach (WardPiece p in Pieces) if (p.Kind == "FLOOR" || p.Kind == "RAMP") { double[] r = p.Reach(0); high = Math.Max(high, p.F.O[1] + r[1]); Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Bounds", F = KitFrame.Facing(p.F.O[0], p.F.O[1] + 5.5, p.F.O[2], 0, false), X = r[0] + 1.5, Y = r[1] + 7.5, Z = r[2] + 1.5 }); }
        double up = Math.Max(high + 150, Id == "GRAVITY_INSTITUTE" ? 450 : 0); // whoever falls into the sky is brought back within seconds; over the dome there is still room to fly
        const int b = 12; int nx = (o.NX + b - 1) / b, nz = (o.NZ + b - 1) / b; bool[,] mine = new bool[nx, nz]; for (int k = 0; k < nz; k++) for (int i = 0; i < nx; i++) { int n = 0, all = 0; for (int w = 0; w < b; w++) for (int u = 0; u < b; u++) { int x = i * b + u, z = k * b + w; if (x >= o.NX || z >= o.NZ) continue; all++; if (o.WardOf[z * o.NX + x] == Id) n++; } mine[i, k] = n * 5 > all; }
        for (int k = 0; k < nz; k++) for (int i = 0; i < nx; i++) { if (!mine[i, k]) continue; int i1 = i; while (i1 < nx && mine[i1, k]) i1++; int k1 = k + 1; for (; k1 < nz; k1++) { bool full = true; for (int q = i; q < i1; q++) full &= mine[q, k1]; if (!full) break; } for (int c = k; c < k1; c++) for (int q = i; q < i1; q++) mine[q, c] = false; double s = b * Isle.Cell; Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Air", F = KitFrame.Facing(o.X0 + (i + i1) * s / 2, (up - 80) / 2, o.Z0 + (k + k1) * s / 2, 0, false), X = (i1 - i) * s / 2 + 4, Y = (up + 80) / 2, Z = (k1 - k) * s / 2 + 4 }); }
    }
}

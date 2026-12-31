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
        foreach (IsleLot l in Land.Lots) if (l.Ward == Id) LotPieces(l); foreach (Dictionary<string, object> h in Land.Halls) if (Str(h, "ward", "") == Id) HallPieces(h);
        foreach (IsleStreet s in Land.Streets) { GateOf(s, s.From, false); GateOf(s, s.To, true); }
        foreach (IsleNode n in Land.Nodes.Values) if (n.Ward == Id) FurnishPlace(n); foreach (IsleStreet s in Land.Streets) if (s.Ward == Id) FurnishStreet(s);
        Wild(); Falls(); BoundsOfIsle(); Here(0, 0, 0, 0);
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
        Sketch("isle.place", "node", n); double[] cover = CoverOf(n); IsleLine line = Arc(n, r - 5, cover[0], cover[1]); List<double[]> columns = new List<double[]>(); bool all = cover[1] - cover[0] >= 359;
        double inner = r - 9.3, outer = r - 0.9; int bays = Math.Max(4, (int)Math.Round((cover[1] - cover[0]) * Math.PI / 180 * inner / 8.6)); if (bays % 2 == 1) bays++;
        for (int i = 0; i <= bays; i++) { if (all && i == bays) continue; double at = line.Length * i / bays; double[] p = line.At(at); double g = Math.Atan2(p[2] - n.Z, p[0] - n.X); IsleArm door = Mouth(n, g, inner, -1); if (door == null) columns.Add(new double[] { at, inner - (r - 5) }); if (Mouth(n, g, outer, 1) == null && !Built(n.X + Math.Cos(g) * (r + 2), n.Z + Math.Sin(g) * (r + 2), 1)) columns.Add(new double[] { at, outer - (r - 5) }); }
        foreach (IsleArm a in n.Arms) { if (!Covered(n, a.Angle)) continue; double at = AtAngle(n, line, cover, a.Angle); int k = a.Street.Wide > 40 ? 3 : 1; foreach (double e in new double[] { -1, 1 }) for (int q = 0; q < k; q++) { double off = e * (q == 0 ? a.Street.Wide / 2 : q == 1 ? 15 : 6.5) / inner * (r - 5), w = at + off; if (all) w = (w + line.Length) % line.Length; if (w < 0.6 || w > line.Length - 0.6) continue; bool near = false; foreach (double[] o in columns) if (o[1] < 0 && Math.Abs(o[0] - w) < 3.4) near = true; if (!near) columns.Add(new double[] { w, inner - (r - 5) }); } }
        Lane(line, 0, line.Length, 0, 5.2, columns, Str(n.O, "style", "stone"), n.Id, all, 0.5);
        // a rail where one could fall
        int steps = (int)(r * 2 * Math.PI / 2.5); bool forced = Yes(n.O, "parapet"); Func<int, bool> open = delegate(int i) { double g = i * 2 * Math.PI / steps, x = n.X + Math.Cos(g) * (r + 4), z = n.Z + Math.Sin(g) * (r + 4); return Mouth(n, g, r, 0.4) == null && !Built(x, z, 2.5) && !InHall(x, z) && (Land.Drop(x, z, n.Y) > 3 || forced && Land.Drop(n.X + Math.Cos(g) * (r + 14), n.Z + Math.Sin(g) * (r + 14), n.Y) > 6); };
        int first = 0; while (first < steps && open(first)) first++; if (first == steps) RailArc(n, 0, 360); else for (int i = 0; i < steps; ) { int a = first + i; if (!open(a % steps)) { i++; continue; } int b = a; while (b < first + steps && open(b % steps)) b++; if (b - a > 1) RailArc(n, (a - 0.5) * 360.0 / steps, (b - 0.5) * 360.0 / steps); i = b - first; }
        // checkpoints and people under the ring
        object v; if (n.O.TryGetValue("checks", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; double g = D(a[1]) * Math.PI / 180, q = r - 5; Here(n.X + Math.Cos(g) * q, n.Y, n.Z + Math.Sin(g) * q, a.Length > 2 ? D(a[2]) : TurnTo(-Math.Cos(g), -Math.Sin(g))); if ((string)a[0] == "CP_GROUND") Run(new object[] { "spawn", a[0], 0.0, 0.1, 0.0, 180.0 }); else Run(new object[] { "checkpoint", a[0], 0.0, 0.1, 0.0, 6.0, 6.0 }); }
        if (n.O.TryGetValue("people", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; Stand(n, (string)a[0], "TownsfolkSimple", D(a[2]), Said("groups", new object[] { "Person" + Convert.ToString(a[1]) })); }
        if (n.O.TryGetValue("tellers", out v)) foreach (object item in (object[])v) { object[] a = (object[])item; Stand(n, (string)a[0], (string)a[1], D(a[2]), a.Length > 3 ? Said("groups", new object[] { "Person" + Convert.ToString(a[3]) }) : new Dictionary<string, object>()); }
    }
    static double TurnTo(double dx, double dz) { return Math.Atan2(dx, dz) * 180 / Math.PI; } // the yaw that looks that way
    static double AtAngle(IsleNode n, IsleLine line, double[] cover, double angle) { double d = (angle * 180 / Math.PI % 360 + 720) % 360; if (d < cover[0]) d += 360; return line.Length * (cover[1] - d) / (cover[1] - cover[0]); }
    void Stand(IsleNode n, string id, string look, double degrees, Dictionary<string, object> o) { double g = degrees * Math.PI / 180, q = n.R - 3.4; for (int t = 0; t < 40; t++) { double h = g + (t % 2 == 0 ? 1 : -1) * ((t + 1) / 2) * 0.05, x = n.X + Math.Cos(h) * q, z = n.Z + Math.Sin(h) * q; bool ok = Mouth(n, h, n.R, 1) == null; foreach (WardPoint p in Points) if ((p.Kind == "PERSON" || p.Kind == "CHECKPOINT") && Math.Pow(p.P[0] - x, 2) + Math.Pow(p.P[2] - z, 2) < 30) ok = false; foreach (IsleLot l in Land.Lots) if (l.Type == "ROOM" && Math.Pow(l.X - x, 2) + Math.Pow(l.Z - z, 2) < 40) ok = false; if (!ok) continue; Here(x, n.Y, z, TurnTo(-Math.Cos(h), -Math.Sin(h))); Run(new object[] { "person", id, look, 0.0, 0.0, 0.0, 0.0, o }); return; } throw new InvalidOperationException("no room for " + id + " at " + n.Id); }
    void RailArc(IsleNode n, double from, double to) { IsleLine l = Arc(n, n.R - 0.6, from, to); Along(l, 0, l.Length, 9, 0, 0.2, RailHeight / 2, delegate(KitFrame f, double h, double climb, double a0, double a1) { Lay("RAIL", n.Id, f, 0.2, RailHeight / 2, h - 0.1, 0, null); }); }
    bool InHall(double x, double z) { foreach (Dictionary<string, object> h in Land.Halls) { double[] at = Row(h["at"]), foot = Row(h["foot"]); if (Isle.FromRect(x, z, at[0], at[2], foot[0] / 2 + 3, foot[1] / 2 + 3, Num(h, "yaw", 0)) < 0) return true; } return false; }

    // --- covered walks ----------------------------------------------------------------------------------------------------------------

    // Under it both phases are the same: a stable zone, a roof, columns. `columns`: { along, beside the middle of the lane }.
    void Lane(IsleLine line, double from, double to, double side, double half, List<double[]> columns, string style, string name, bool closed, double more)
    {
        Along(line, from, to, 8, side, half, LaneHigh / 2 - 0.5, delegate(KitFrame f, double h, double climb, double a0, double a1) { Lay("ZONE", name, f, half + more * 0.5, LaneHigh / 2 + 0.5, h + (a0 <= from || a1 >= to ? 1.6 : 0), climb, null); });
        double thick = style == "pergola" ? 1.4 : Lintel; Along(line, from, to, 8, side, half, LaneHigh + thick / 2, delegate(KitFrame f, double h, double climb, double a0, double a1) { Lay("ROOF", name, f, half + 0.5, thick / 2, h, climb, Said("look", "arcade", "isle", "True")); });
        foreach (double[] c in columns) { double[] p = line.Off(c[0], side + c[1]); Lay("BOX", "Column", KitFrame.Facing(p[0], p[1] + LaneHigh / 2, p[2], TurnTo(p[3], p[4]), false), 0.6, LaneHigh / 2, 0.6, 0, Said("isle", "True")); }
        Sketch("isle.lane", "line", line, "from", from, "to", to, "side", side, "half", half, "columns", columns, "style", style, "closed", closed ? "True" : "");
        int lights = Math.Max(1, (int)Math.Round((to - from) / 30)); for (int i = 0; i < lights; i++) { double[] p = line.Off(from + (to - from) * (i + 0.5) / lights, side); Here(p[0], p[1], p[2], 0); Run(new object[] { "light", 0.0, 8.5, 0.0, 26.0, 0.8 }); }
    }

    // --- streets ------------------------------------------------------------------------------------------------------------------------

    static bool OnBridge(IsleStreet s, double a0, double a1) { foreach (double[] b in s.Bridges) if (a1 > b[0] && a0 < b[1]) return true; return false; }
    public static List<double[]> LanesOf(IsleStreet s) { List<double[]> r = new List<double[]>(); double off = s.Wide / 2 - s.CoverWide / 2; if (s.Cover == "") return r; double first = s.Cover == "l" ? -1 : 1; r.Add(new double[] { first * off, first }); if (Yes(s.O, "both")) r.Add(new double[] { -first * off, -first }); return r; }
    void StreetPieces(IsleStreet s)
    {
        double all = s.Line.Length; Along(s.Line, 0, all, 11, 0, s.Wide / 2, -0.5, delegate(KitFrame f, double h, double climb, double a0, double a1) { Dictionary<string, object> o = Said("isle", "True"); if (!OnBridge(s, a0, a1)) o["rock"] = "True"; Lay(Math.Abs(climb) < 0.04 ? "FLOOR" : "RAMP", s.Id, f, s.Wide / 2 + 0.15, 0.5, h + (a0 <= 0 || a1 >= all ? 1.2 : 0), climb, o); });
        Sketch("isle.street", "street", s); string style = Str(s.O, "style", "stone");
        foreach (double[] lane in LanesOf(s))
        {
            List<double[]> columns = new List<double[]>(); double e = lane[1]; int n = Math.Max(1, (int)Math.Round((all - 3) / 9.2)); for (int i = 0; i <= n; i++)
            {
                double a = 1.5 + (all - 3) * i / n; IsleNode end = i == 0 ? s.From : i == n ? s.To : null; if (end != null) { double[] foot = s.Line.Off(a, lane[0]); if (Covered(end, Math.Atan2(foot[2] - end.Z, foot[0] - end.X))) continue; } // the ring of the place carries the roof there, and one turns under it
                columns.Add(new double[] { a, -e * (s.CoverWide / 2 - 0.7) }); double[] p = s.Line.Off(a, e * (s.Wide / 2 + 2)); bool door = false; foreach (double d in s.Doors) if (e == LanesOf(s)[0][1] && Math.Abs(d - a) < 5) door = true;
                if (!door && !Built(p[0], p[2], 1.2)) columns.Add(new double[] { a, e * (s.CoverWide / 2 - 0.7) });
            }
            Lane(s.Line, 0, all, lane[0], s.CoverWide / 2, columns, style, s.Id, false, 0.4);
        }
        // rails where the ground falls away beside it, and all along a bridge
        foreach (double e in new double[] { -1, 1 })
        {
            int steps = (int)(all / 2.5); Func<int, bool> open = delegate(int i) { double a = Math.Min(all, i * 2.5); double[] p = s.Line.Off(a, e * (s.Wide / 2 + 3)), q = s.Line.Off(a, e * (s.Wide / 2 + 0.6)); if (OnPlace(q[0], q[2], 0.2, null) || OnStreet(q[0], q[2], 0.2, s) || Built(p[0], p[2], 1.5)) return false; bool bridge = OnBridge(s, a - 1, a + 1); return bridge || Land.Drop(p[0], p[2], p[1]) > 3; };
            for (int i = 0; i <= steps; ) { if (!open(i)) { i++; continue; } int b = i; while (b + 1 <= steps && open(b + 1)) b++; double a0 = Math.Max(0, i * 2.5 - 1.25), a1 = Math.Min(all, b * 2.5 + 1.25); if (a1 - a0 > 2) Along(s.Line, a0, a1, 10, e * (s.Wide / 2 - 0.35), 0.2, RailHeight / 2, delegate(KitFrame f, double h, double climb, double c0, double c1) { Lay("RAIL", s.Id, f, 0.2, RailHeight / 2, h - 0.1, climb, null); }); i = b + 1; }
        }
        if (s.Kind == "grand") Median(s);
    }
    // A stair of water down the middle of the great ascent, between beds of flowers; one crosses between its basins.
    public static List<double[]> BasinsOf(IsleStreet s) { List<double[]> r = new List<double[]>(); double all = s.Line.Length, from = 20, to = all - 26; int n = Math.Max(2, (int)Math.Round((to - from) / 22)); for (int i = 0; i < n; i++) { double a = from + (to - from) * i / n, b = from + (to - from) * (i + 1) / n - (i % 2 == 1 ? 8 : 0); r.Add(new double[] { a, b, Math.Max(s.Line.At(a)[1], s.Line.At(b)[1]) + 1.3 }); } return r; }
    void Median(IsleStreet s) { foreach (double[] b in BasinsOf(s)) { double[] p = s.Line.At((b[0] + b[1]) / 2); double low = Math.Min(s.Line.At(b[0])[1], s.Line.At(b[1])[1]) - 1; Lay("BOX", "Basin", KitFrame.Facing(p[0], (low + b[2]) / 2, p[2], TurnTo(p[3], p[4]), false), 5, (b[2] - low) / 2, (b[1] - b[0]) / 2, 0, Said("isle", "True")); } Sketch("isle.basins", "street", s); }

    // --- buildings ------------------------------------------------------------------------------------------------------------------------

    void LotPieces(IsleLot l)
    {
        if (l.Type == "ROOM")
        {
            Dictionary<string, object> q = new Dictionary<string, object>(); foreach (string key in new string[] { "person", "goods", "sides", "sign", "signWide", "floor", "counter" }) if (l.O.ContainsKey(key)) q[key] = l.O[key]; q["terminal"] = Str(l.O, "terminal", l.Room); q["dir"] = "-z"; q["bare"] = "1"; q["high"] = 12.0; q["mat"] = Str(l.O, "wall", "Ivory");
            Here(l.X, l.Y, l.Z, l.Yaw + 180); Lodge(l.Room, new double[] { -l.W / 2, l.W / 2, 0, l.D }, 0, q); string top = Str(l.O, "top", "VT4"); Villa over = Villa.Kinds[top]; double sx = l.W / over.Wide, sz = l.D / over.Deep; Here(l.X, l.Y + 13, l.Z, l.Yaw); Modules.Add(new WardModule { Name = top, P = new double[] { l.X, l.Y + 13, l.Z }, Yaw = l.Yaw, S = new double[] { sx, 1, sz } }); Body(over, l.W, l.D); return;
        }
        Villa v = Villa.Kinds[l.Type]; Here(l.X, l.Y, l.Z, l.Yaw); Modules.Add(new WardModule { Name = l.Type, P = new double[] { l.X, l.Y, l.Z }, Yaw = l.Yaw }); Body(v, l.W, l.D);
    }
    void Body(Villa v, double wide, double deep)
    {
        bool first = true; foreach (double[] s in v.Solids(wide, deep))
        {
            WardPiece p = Lay(first ? "HOUSE" : "BOX", v.Name, At(s[1], s[2], s[3], s[7]), s[4] / 2, s[5] / 2, s[6] / 2, 0, Said("isle", "True")); if (first) { p.Look = v.Name; p.Tall = v.Top; } if (s[0] > 0) p.More["shape"] = s[0] == 1 ? "Wedge" : "CornerWedge"; first = false;
        }
    }
    void HallPieces(Dictionary<string, object> h)
    {
        double[] at = Row(h["at"]), foot = Row(h["foot"]); string name = Str(h, "module", ""); double turn = Num(h, "yaw", 0), scale = Num(h, "scale", 1); if (name == "Institute") { Academy(at, turn); return; }
        Here(at[0], at[1], at[2], turn); Dictionary<string, object> o = Said("rock", "True", "look", "way", "skirt", 4.0); double x = foot[0] / 2 + 2, z = foot[1] / 2 + 2; Floor("Hall", -x, x, 0, -z, z, o); Module(name, 0, 0, 0, 0, scale == 1 ? null : Said("scale", scale));
        if (name == "WindmillSmall") Run(new object[] { "live", "MillSails", 0.0, 8.9 * scale, 2.1 * scale, 0.0, Said("scale", scale) });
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
    void FurnishPlace(IsleNode n)
    {
        string center = Str(n.O, "center", ""); double turn = Num(n.O, "turn", 0); Here(n.X, n.Y, n.Z, turn); if (center != "" && center != "Compass") Module(center, 0, 0, 0, 0, null); double inner = n.R - 10, open = inner - 3.5; bool big = n.R > 40; double[] cover = CoverOf(n);
        int count = big ? 24 : 12; string[] cast = big ? new string[] { "OrbitLamp", "Bench", "FlowerBed", "Ring", "Tree", "Bench", "OrbitLamp", "Planter" } : new string[] { "OrbitLamp", "Ring", "Bench", "Planter" };
        for (int i = 0; i < count; i++) { double g = (i + 0.5) * 2 * Math.PI / count, r = Covered(n, g) ? open : n.R - 3; if (Mouth(n, g, r, 1.5) != null) continue; Set(cast[i % cast.Length], n.X + Math.Cos(g) * r, n.Y, n.Z + Math.Sin(g) * r, TurnTo(-Math.Cos(g), -Math.Sin(g)), 1.6); }
        if (big) for (int i = 0; i < 8; i++) { double g = (i + 0.25) * Math.PI / 4, r = open * 0.62; Set(i % 2 == 0 ? "Ring" : "FlowerBed", n.X + Math.Cos(g) * r, n.Y, n.Z + Math.Sin(g) * r, TurnTo(-Math.Cos(g), -Math.Sin(g)), 3); }
    }
    void FurnishStreet(IsleStreet s)
    {
        double all = s.Line.Length; string[] cast = { "OrbitLamp", "Tree", "Ring", "Planter", "OrbitLamp", "Ring", "Bench", "Tree" }; int n = (int)((all - 8) / 9.5), start = s.Id.Length % 8; List<double[]> lanes = LanesOf(s); double e = lanes.Count == 0 ? 1 : -lanes[0][1]; bool wild = Str(s.O, "style", "") == "pergola";
        for (int i = 0; i < n; i++) { double a = 5 + (all - 10) * (i + 0.5) / n; string what = cast[(i + start) % 8]; if (lanes.Count == 2) { foreach (double d in new double[] { -1, 1 }) { if (what == "Bench") continue; double[] q = s.Line.Off(a, d * (s.Wide / 2 - s.CoverWide - 1.6)); Set(what == "Tree" ? "Planter" : what, q[0], q[1], q[2], TurnTo(q[4] * d, -q[3] * d), 1.4); } continue; } double[] p = s.Line.Off(a, e * (s.Wide / 2 - 2.3)); Set(what, p[0], p[1], p[2], TurnTo(p[4] * e, -p[3] * e), what == "Tree" ? 2.4 : 1.4); }
    }

    // --- woods and rocks -------------------------------------------------------------------------------------------------------------------------

    void Wild()
    {
        const double step = 13; Isle o = Land; for (double z = o.Z0; z < o.Z0 + o.NZ * Isle.Cell; z += step) for (double x = o.X0; x < o.X0 + o.NX * Isle.Cell; x += step)
            {
                double h1 = Isle.Hash(x * 0.13, z * 0.17), h2 = Isle.Hash(x * 0.31 + 5, z * 0.07), h3 = Isle.Hash(x * 0.05, z * 0.29 + 9), px = x + (h1 - 0.5) * step, pz = z + (h2 - 0.5) * step; int c = o.CellAt(px, pz); if (c < 0 || !o.Land[c] || o.WardOf[c] != Id || o.Wet[c] != 0 || o.Inner[c] < 9 || o.Away[c] < 6 || InHall(px, pz)) continue;
                double y = o.HeightAt(px, pz), slope = Math.Max(Math.Abs(o.HeightAt(px + 4, pz) - y), Math.Abs(o.HeightAt(px, pz + 4) - y)) / 4, wood = 0.5 + 0.5 * Isle.Noise(px / 62, pz / 62, 31) + 0.22 * Isle.Noise(px / 21, pz / 21, 32); if (slope > 1.1) continue;
                if (h3 > 0.16 + wood * 0.62) { if (h3 > 0.93 && slope < 0.9) Grown(h1 < 0.5 ? "WildRock" : "WildRock2", px, y - 0.6, pz, h2 * 360, 0.7 + h1 * 1.1); else if (h3 > 0.84) Grown("WildFlowers", px, y - 0.1, pz, h2 * 360, 0.9 + h1 * 0.6); continue; }
                double tone = Isle.Noise(px / 90, pz / 90, 41); string kind = y > 225 || slope > 0.62 ? "WildCypress" : tone > 0.32 ? (h1 < 0.65 ? "WildRose" : "WildOlive") : tone < -0.3 ? (h1 < 0.6 ? "WildDeep" : "WildCypress") : h1 < 0.4 ? "WildDeep" : h1 < 0.72 ? "WildLeaf" : h1 < 0.88 ? "WildOlive" : "WildCypress"; Grown(kind, px, y - 0.5, pz, h2 * 360, (y > 225 ? 0.8 : 1.05) + 0.55 * h2);
            }
    }
    void Grown(string name, double x, double y, double z, double turn, double size) { Here(x, y, z, turn); Module(name, 0, 0, 0, 0, Said("scale", Math.Round(size, 2))); }

    // Where a river ends at the rim, and where it comes out of the hill.
    void Falls() { for (int r = 0; r < Land.Rivers.Count; r++) { IsleLine l = Land.Rivers[r]; double[] p = l.At(l.Length); int c = Land.CellAt(p[0], p[2]); string at = c < 0 ? null : Land.WardOf[c]; if (at != Id || Land.Inner[c] > 40) continue; Here(p[0], p[1] - 90.6, p[2], TurnTo(p[3], p[4])); Run(new object[] { "draw", "fall", -Land.RiverWide[r] / 2, Land.RiverWide[r] / 2, -90.0, 90.0, 0.0, 3.0, new Dictionary<string, object>() }); } }

    // --- the air of a ward -----------------------------------------------------------------------------------------------------------------------------

    void BoundsOfIsle()
    {
        Isle o = Land; foreach (WardPiece p in Pieces) if (p.Kind == "FLOOR" || p.Kind == "RAMP") { double[] r = p.Reach(0); Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Bounds", F = KitFrame.Facing(p.F.O[0], p.F.O[1] + 5.5, p.F.O[2], 0, false), X = r[0] + 1.5, Y = r[1] + 7.5, Z = r[2] + 1.5 }); }
        const int b = 12; int nx = (o.NX + b - 1) / b, nz = (o.NZ + b - 1) / b; bool[,] mine = new bool[nx, nz]; for (int k = 0; k < nz; k++) for (int i = 0; i < nx; i++) { int n = 0, all = 0; for (int w = 0; w < b; w++) for (int u = 0; u < b; u++) { int x = i * b + u, z = k * b + w; if (x >= o.NX || z >= o.NZ) continue; all++; if (o.WardOf[z * o.NX + x] == Id) n++; } mine[i, k] = n * 5 > all; }
        for (int k = 0; k < nz; k++) for (int i = 0; i < nx; i++) { if (!mine[i, k]) continue; int i1 = i; while (i1 < nx && mine[i1, k]) i1++; int k1 = k + 1; for (; k1 < nz; k1++) { bool full = true; for (int q = i; q < i1; q++) full &= mine[q, k1]; if (!full) break; } for (int c = k; c < k1; c++) for (int q = i; q < i1; q++) mine[q, c] = false; double s = b * Isle.Cell; Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Air", F = KitFrame.Facing(o.X0 + (i + i1) * s / 2, 170, o.Z0 + (k + k1) * s / 2, 0, false), X = (i1 - i) * s / 2 + 4, Y = 250, Z = (k1 - k) * s / 2 + 4 }); }
    }
}

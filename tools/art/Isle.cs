// Isle: Gravity Town as ONE island (GT-RESET-01). The old wards were lists of rectangles hung next to each other; here one
// plan (src/gt002/art/isle.json) says where the coast runs, where the round places lie, which curved streets join them,
// where water flows and where great buildings stand. Everything else follows from that: the hills between the streets, the
// houses along them, the covered walks where both phases are safe, parapets where the ground falls away, and the woods.
//   IsleLine    a smooth line with heights        IsleNode    a round place where streets meet
//   IsleStreet  a line from place to place        IsleLot     a building with its own ground
// A ward takes what is its own out of it (IslePlan.cs), so all checks, maps and shells of the game stay as they are.
// Everything here is the same on every run. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public class IsleLine
{
    public List<double[]> P = new List<double[]>(); public List<double> S = new List<double>(), Cuts = new List<double>(); // Cuts: where a flight meets a landing; no piece may reach over it
    public double Length { get { return S.Count == 0 ? 0 : S[S.Count - 1]; } }
    public void Add(double x, double y, double z) { if (P.Count > 0) { double[] q = P[P.Count - 1]; double d = Math.Sqrt((x - q[0]) * (x - q[0]) + (z - q[2]) * (z - q[2])); if (d < 1e-6) return; S.Add(S[S.Count - 1] + d); } else S.Add(0); P.Add(new double[] { x, y, z }); }
    int Find(double s) { int a = 0, b = S.Count - 1; while (b - a > 1) { int m = (a + b) / 2; if (S[m] <= s) a = m; else b = m; } return a; }
    // x, y, z, and the direction (dx, dz) in which the line goes there
    public double[] At(double s)
    {
        s = Math.Max(0, Math.Min(Length, s)); int i = Find(s); double t = (s - S[i]) / (S[i + 1] - S[i]); double[] a = P[i], b = P[i + 1], o = P[Math.Max(0, i - 1)], e = P[Math.Min(P.Count - 1, i + 2)];
        double ax = b[0] - o[0], az = b[2] - o[2], bx = e[0] - a[0], bz = e[2] - a[2], la = Math.Sqrt(ax * ax + az * az), lb = Math.Sqrt(bx * bx + bz * bz), dx = ax / la * (1 - t) + bx / lb * t, dz = az / la * (1 - t) + bz / lb * t, l = Math.Sqrt(dx * dx + dz * dz);
        return new double[] { a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, dx / l, dz / l };
    }
    // the point `side` studs to the right of the line
    public double[] Off(double s, double side) { double[] p = At(s); return new double[] { p[0] - p[4] * side, p[1], p[2] + p[3] * side, p[3], p[4] }; }
    public IsleLine Beside(double side, double from, double to, double step) { IsleLine l = new IsleLine(); int n = Math.Max(1, (int)Math.Round((to - from) / step)); for (int i = 0; i <= n; i++) { double[] p = Off(from + (to - from) * i / n, side); l.Add(p[0], p[1], p[2]); } return l; }
    // How far a point is from the line on the ground, and where along it.
    public double Near(double x, double z, out double at)
    {
        double best = 1e18; at = 0; for (int i = 0; i + 1 < P.Count; i++) { double[] a = P[i], b = P[i + 1]; double dx = b[0] - a[0], dz = b[2] - a[2], t = Math.Max(0, Math.Min(1, ((x - a[0]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz))), ex = a[0] + dx * t - x, ez = a[2] + dz * t - z, d = ex * ex + ez * ez; if (d < best) { best = d; at = S[i] + (S[i + 1] - S[i]) * t; } } return Math.Sqrt(best);
    }
    // A smooth curve through the points (centripetal Catmull-Rom), one sample every `step` studs. Closed ones come back to the first.
    public static List<double[]> Curve(List<double[]> c, bool closed, double step)
    {
        List<double[]> r = new List<double[]>(); int n = c.Count, spans = closed ? n : n - 1;
        for (int i = 0; i < spans; i++)
        {
            double[] p1 = c[i], p2 = c[(i + 1) % n], p0 = closed ? c[(i + n - 1) % n] : i > 0 ? c[i - 1] : new double[] { 2 * p1[0] - p2[0], 2 * p1[1] - p2[1] }, p3 = closed ? c[(i + 2) % n] : i + 2 < n ? c[i + 2] : new double[] { 2 * p2[0] - p1[0], 2 * p2[1] - p1[1] };
            double t0 = 0, t1 = t0 + Gap(p0, p1), t2 = t1 + Gap(p1, p2), t3 = t2 + Gap(p2, p3); int m = Math.Max(1, (int)Math.Ceiling(Math.Sqrt(Math.Pow(p2[0] - p1[0], 2) + Math.Pow(p2[1] - p1[1], 2)) / step));
            for (int q = 0; q < m; q++)
            {
                double t = t1 + (t2 - t1) * q / m; double[] o = new double[2]; for (int a = 0; a < 2; a++)
                {
                    double a1 = (t1 - t) / (t1 - t0) * p0[a] + (t - t0) / (t1 - t0) * p1[a], a2 = (t2 - t) / (t2 - t1) * p1[a] + (t - t1) / (t2 - t1) * p2[a], a3 = (t3 - t) / (t3 - t2) * p2[a] + (t - t2) / (t3 - t2) * p3[a];
                    double b1 = (t2 - t) / (t2 - t0) * a1 + (t - t0) / (t2 - t0) * a2, b2 = (t3 - t) / (t3 - t1) * a2 + (t - t1) / (t3 - t1) * a3; o[a] = (t2 - t) / (t2 - t1) * b1 + (t - t1) / (t2 - t1) * b2;
                }
                r.Add(o);
            }
        }
        if (!closed) r.Add(new double[] { c[n - 1][0], c[n - 1][1] }); return r;
    }
    static double Gap(double[] a, double[] b) { return Math.Max(1e-3, Math.Pow(Math.Pow(a[0] - b[0], 2) + Math.Pow(a[1] - b[1], 2), 0.25)); }
}

public class IsleArm { public IsleStreet Street; public bool End; public double Angle, Half, Cover; /* angle of the covered side, or NaN */ }
public class IsleNode { public string Id, Ward, Kind; public double X, Y, Z, R; public Dictionary<string, object> O; public List<IsleArm> Arms = new List<IsleArm>(); public double CoverWide = 9; }
public class IsleStreet { public string Id, Ward, Kind, Cover; public IsleNode From, To; public double Wide, CoverWide = 9; public IsleLine Line; public Dictionary<string, object> O; public List<double[]> Bridges = new List<double[]>(); public List<double> Doors = new List<double>(); }
public class IsleLot { public string Ward, Type, Room, Of; public double X, Y, Z, Yaw, W, D; public Dictionary<string, object> O; } // x, z: the middle of the front, on the street; the front looks along yaw
public class IsleSpot { public double X, Z, HX, HZ, Yaw, R; public string What; public double Y; public bool Air; /* nothing under it asks for ground */ } // reserved ground: a turned rectangle, or a circle when R > 0

public partial class Isle
{
    public const double Cell = 4; public int NX, NZ; public double X0, Z0; public double[] Height, Inner, Away; public bool[] Land; public byte[] Wet; // Wet: 1 lake or river, 2 under a fall
    public double[] WaterY; public string[] WardOf; public Dictionary<string, object> Raw; public string Folder;
    public Dictionary<string, IsleNode> Nodes = new Dictionary<string, IsleNode>(); public List<IsleStreet> Streets = new List<IsleStreet>(); public List<IsleLot> Lots = new List<IsleLot>(); public List<IsleSpot> Spots = new List<IsleSpot>();
    public List<Dictionary<string, object>> Halls = new List<Dictionary<string, object>>(), Paths = new List<Dictionary<string, object>>(); public List<double[]> Coast; public List<List<double[]>> Rifts = new List<List<double[]>>(); /* where the island is open down to the clouds between its three masses */ public List<IsleLine> Rivers = new List<IsleLine>(); public List<double> RiverWide = new List<double>(), RiverMouth = new List<double>(); public List<List<double[]>> Lakes = new List<List<double[]>>(); public List<double> LakeY = new List<double>(); public List<string> Report = new List<string>();

    public List<double[]> Reserved = new List<double[]>(); // x, z, half x, half z, turn: kept free of houses and trees
    // The open chamber of the Institute: a hole in the island, and a ring of rock around it that carries its walls, low at both
    // sides and as high as the ground before and behind it.
    double[] chamber; public double Shaft(double x, double z, int which) { if (chamber == null) return 9; double a = (x - chamber[0]) / chamber[2 + which * 2], b = (z - chamber[1]) / chamber[3 + which * 2]; return Math.Sqrt(a * a + b * b); }
    // Where the columns of its decks come down the ring of rock reaches out under them.
    List<double[]> capes = new List<double[]>(); bool Cape(double x, double z) { foreach (double[] c in capes) { double dx = c[3] - c[0], dz = c[4] - c[1], t = Math.Max(0, Math.Min(1, ((x - c[0]) * dx + (z - c[1]) * dz) / (dx * dx + dz * dz))), ox = x - c[0] - dx * t, oz = z - c[1] - dz * t; if (Math.Sqrt(ox * ox + oz * oz) < c[2] + 9 * t) return true; } return false; }
    public bool Open { get { return chamber != null; } } public double Foot { get { return chamber[6]; } }
    public double North(double z) { return (chamber[1] - z) / chamber[3]; } // 1 at the chamber's north end
    public double Shell(double x, double z) { double a = (x - chamber[0]) / (chamber[2] - 2), b = (z - chamber[1]) / (chamber[3] - 2); return Math.Sqrt(a * a + b * b); }

    static Isle one; static string known;
    public static Isle Of(string folder) { string path = Path.Combine(folder, "isle.json"); string stamp = path + File.GetLastWriteTimeUtc(path).Ticks; if (one == null || known != stamp) { one = new Isle(path); known = stamp; } return one; }

    // --- reading ------------------------------------------------------------------------------------------------------------

    public static double D(object v) { return Convert.ToDouble(v, CultureInfo.InvariantCulture); }
    public static double[] Row(object v) { object[] a = (object[])v; double[] r = new double[a.Length]; for (int i = 0; i < r.Length; i++) r[i] = D(a[i]); return r; }
    public static double Num(Dictionary<string, object> o, string key, double otherwise) { return WardPlan.Num(o, key, otherwise); }
    public static string Str(Dictionary<string, object> o, string key, string otherwise) { return WardPlan.Str(o, key, otherwise); }
    static object[] List(Dictionary<string, object> o, string key) { object v; return o != null && o.TryGetValue(key, out v) && v is object[] ? (object[])v : new object[0]; }
    public static double Noise(double x, double z, double n) { return Rock.Noise(x, n, z); }
    public static double Hash(double a, double b) { double v = Math.Sin(a * 127.1 + b * 311.7) * 43758.5453; return v - Math.Floor(v); }

    Isle(string path)
    {
        JavaScriptSerializer json = new JavaScriptSerializer(); json.MaxJsonLength = int.MaxValue; Raw = (Dictionary<string, object>)json.DeserializeObject(File.ReadAllText(path, Encoding.UTF8)); Folder = Path.GetDirectoryName(path);
        List<double[]> coast = new List<double[]>(); foreach (object p in List(Raw, "coast")) coast.Add(Row(p)); Coast = IsleLine.Curve(coast, true, 6);
        foreach (object item in List(Raw, "rifts")) { List<double[]> c = new List<double[]>(); foreach (object p in List((Dictionary<string, object>)item, "shore")) c.Add(Row(p)); Rifts.Add(IsleLine.Curve(c, true, 6)); }
        foreach (object item in List(Raw, "nodes")) { Dictionary<string, object> o = (Dictionary<string, object>)item; double[] at = Row(o["at"]); IsleNode n = new IsleNode { Id = Str(o, "id", ""), Ward = Str(o, "ward", ""), Kind = Str(o, "kind", "circle"), X = at[0], Y = at[1], Z = at[2], R = Num(o, "r", 20), O = o }; Nodes[n.Id] = n; Spots.Add(new IsleSpot { X = n.X, Z = n.Z, R = n.R, What = "node " + n.Id, Y = n.Y }); }
        object said; if (Raw.TryGetValue("chamber", out said)) { Dictionary<string, object> o = (Dictionary<string, object>)said; double[] at = Row(o["at"]), hole = Row(o["hole"]), wall = Row(o["wall"]), high = Row(o["high"]); chamber = new double[] { at[0], at[2], hole[0], hole[1], wall[0], wall[1], Num(o, "low", 0), high[0], high[1] }; if (o.ContainsKey("capes")) foreach (object item in (object[])o["capes"]) { double[] c = Row(item); double far = 1.05 / Shaft(c[0], c[1], 0); capes.Add(new double[] { c[0], c[1], c[2], at[0] + (c[0] - at[0]) * far, at[2] + (c[1] - at[2]) * far }); } }
        foreach (object item in List(Raw, "reserved")) { double[] r = Row(item); Reserved.Add(r); Spots.Add(new IsleSpot { X = r[0], Z = r[1], HX = r[2], HZ = r[3], Yaw = r[4], What = "reserved", Air = true }); }
        // A short paved way with its own slope: from a landing down to a street, the ground laid under it as under a street.
        foreach (object item in List(Raw, "cascades")) Cascades.Add(Row(item));
        foreach (object item in List(Raw, "paths")) { Dictionary<string, object> o = (Dictionary<string, object>)item; Paths.Add(o); double[] a = Row(o["from"]), b = Row(o["to"]); double dx = b[0] - a[0], dz = b[2] - a[2]; double[] r = { (a[0] + b[0]) / 2, (a[2] + b[2]) / 2, Num(o, "wide", 6) / 2, Math.Sqrt(dx * dx + dz * dz) / 2, Math.Atan2(dx, dz) * 180 / Math.PI }; Reserved.Add(r); Spots.Add(new IsleSpot { X = r[0], Z = r[1], HX = r[2] + 0.8, HZ = r[3], Yaw = r[4], What = "reserved", Air = true }); }
        foreach (object item in List(Raw, "rivers")) { Dictionary<string, object> o = (Dictionary<string, object>)item; Rivers.Add(LineOf(List(o, "path"), 3)); RiverWide.Add(Num(o, "wide", 16)); RiverMouth.Add(Num(o, "mouth", Num(o, "wide", 16))); }
        foreach (object item in List(Raw, "lakes")) { Dictionary<string, object> o = (Dictionary<string, object>)item; List<double[]> c = new List<double[]>(); foreach (object p in List(o, "shore")) c.Add(Row(p)); Lakes.Add(IsleLine.Curve(c, true, 5)); LakeY.Add(Num(o, "y", 0)); }
        foreach (object item in List(Raw, "streets")) Streets.Add(StreetOf((Dictionary<string, object>)item));
        foreach (IsleNode n in Nodes.Values) n.Arms.Sort(delegate(IsleArm a, IsleArm b) { return a.Angle.CompareTo(b.Angle); });
        foreach (object item in List(Raw, "halls")) { Dictionary<string, object> o = (Dictionary<string, object>)item; Halls.Add(o); double[] at = Row(o["at"]), foot = Row(o["foot"]); if (foot[0] > 0) Spots.Add(new IsleSpot { X = at[0], Z = at[2], HX = foot[0] / 2, HZ = foot[1] / 2, Yaw = Num(o, "yaw", 0), What = "hall " + Str(o, "module", ""), Y = at[1], Air = WardPlan.Yes(o, "air") }); }
        Ground0(); foreach (IsleStreet s in Streets) RoomsOf(s); foreach (IsleNode n in Nodes.Values) RoomsOf(n); foreach (IsleNode n in Nodes.Values) RowsOf(n); foreach (IsleStreet s in Streets) RowsOf(s); Wards(); Ground1(); Rims(); Hang();
    }

    IsleLine LineOf(object[] points, double step)
    {
        List<double[]> c = new List<double[]>(); foreach (object p in points) { double[] q = Row(p); c.Add(new double[] { q[0], q[q.Length - 1], q.Length > 2 ? q[1] : double.NaN }); } return Smooth(c, step, 0, 0);
    }
    // x, z and y (or none) of the corners -> a line; the heights go evenly from one known corner to the next and are then rounded off.
    static IsleLine Smooth(List<double[]> c, double step, double flat0, double flat1)
    {
        List<double[]> xz = IsleLine.Curve(c, false, step); double[] s = new double[xz.Count]; for (int i = 1; i < s.Length; i++) s[i] = s[i - 1] + Math.Sqrt(Math.Pow(xz[i][0] - xz[i - 1][0], 2) + Math.Pow(xz[i][1] - xz[i - 1][1], 2));
        List<double> ks = new List<double>(), ky = new List<double>(); foreach (double[] p in c) { if (double.IsNaN(p[2])) continue; int best = 0; double d = 1e18; for (int i = 0; i < s.Length; i++) { double e = Math.Pow(xz[i][0] - p[0], 2) + Math.Pow(xz[i][1] - p[1], 2); if (e < d) { d = e; best = i; } } ks.Add(s[best]); ky.Add(p[2]); }
        double all = s[s.Length - 1]; if (flat0 > 0) ks[0] = Math.Min(flat0, all * 0.4); if (flat1 > 0) ks[ks.Count - 1] = Math.Max(all - flat1, all * 0.6);
        double[] y = new double[s.Length]; for (int i = 0; i < y.Length; i++) { int k = 0; while (k < ks.Count - 1 && s[i] > ks[k + 1]) k++; y[i] = s[i] <= ks[0] ? ky[0] : k >= ks.Count - 1 ? ky[ky.Count - 1] : ky[k] + (ky[k + 1] - ky[k]) * (s[i] - ks[k]) / (ks[k + 1] - ks[k]); }
        for (int round = 0; round < 40; round++) { double[] n = (double[])y.Clone(); for (int i = 1; i + 1 < y.Length; i++) if (s[i] > Math.Max(0, ks[0] - 1.6) && s[i] < all - Math.Max(0, all - ks[ks.Count - 1] - 1.6)) n[i] = (y[i - 1] + y[i] * 2 + y[i + 1]) / 4; y = n; }
        IsleLine l = new IsleLine(); for (int i = 0; i < y.Length; i++) l.Add(xz[i][0], y[i], xz[i][1]); return l;
    }

    IsleStreet StreetOf(Dictionary<string, object> o)
    {
        IsleStreet s = new IsleStreet { Id = Str(o, "id", ""), Ward = Str(o, "ward", ""), Kind = Str(o, "kind", "street"), Cover = Str(o, "cover", "l"), Wide = Num(o, "wide", 22), CoverWide = Num(o, "coverWide", 9), O = o, From = Nodes[Str(o, "from", "")], To = Nodes[Str(o, "to", "")] };
        List<double[]> c = new List<double[]>(); c.Add(new double[] { s.From.X, s.From.Z, s.From.Y }); foreach (object p in List(o, "by")) { double[] q = Row(p); c.Add(new double[] { q[0], q[q.Length - 1], q.Length > 2 ? q[1] : double.NaN }); } c.Add(new double[] { s.To.X, s.To.Z, s.To.Y });
        // The street is level up to the round kerb of the place, or a step stands open there.
        double r0 = Rim(s.From, s.Wide), r1 = Rim(s.To, s.Wide); IsleLine whole = s.Kind == "stair" && o.ContainsKey("flights") ? Flights(c, 1.5, s.From.R + 2.4, s.To.R + 2.4, s.Wide / 2 + 2.5, 34, 6) : Smooth(c, 1.5, s.From.R + 2.4, s.To.R + 2.4); IsleLine cut = new IsleLine();
        int first = 0; while (Far(whole.P[first], s.From) < r0) first++; int last = whole.P.Count - 1; while (Far(whole.P[last], s.To) < r1) last--; if (last - first < 4) throw new InvalidDataException("the street " + s.Id + " has no length");
        for (int i = first; i <= last; i++) cut.Add(whole.P[i][0], whole.P[i][1], whole.P[i][2]); if (o.ContainsKey("landings")) Landings(cut, Row(o["landings"]), 6); foreach (double at in whole.Cuts) { double e = at - whole.S[first]; if (e > 1 && e < cut.Length - 1) cut.Cuts.Add(e); } s.Line = cut;
        double steep = 0; for (int i = 6; i < cut.P.Count; i++) steep = Math.Max(steep, Math.Abs(cut.P[i][1] - cut.P[i - 6][1]) / (cut.S[i] - cut.S[i - 6])); Report.Add(string.Format(CultureInfo.InvariantCulture, "{0}: {1:0} studs, steepest {2:0.00}", s.Id, cut.Length, steep));
        foreach (bool end in new bool[] { false, true })
        {
            IsleNode n = end ? s.To : s.From; double[] p = end ? cut.At(cut.Length) : cut.At(0); double angle = Math.Atan2(p[2] - n.Z, p[0] - n.X), side = s.Cover == "l" ? -1 : 1, off = side * (s.Wide / 2 - s.CoverWide / 2), cover = double.NaN; if (s.Cover != "") { double[] q = cut.Off(end ? cut.Length : 0, off); cover = Math.Atan2(q[2] - n.Z, q[0] - n.X); }
            n.Arms.Add(new IsleArm { Street = s, End = end, Angle = angle, Half = Math.Asin(Math.Min(0.95, s.Wide / 2 / n.R)), Cover = cover });
        }
        // over a river it is a bridge
        for (int r = 0; r < Rivers.Count; r++) { double from = -1, to = -1; for (double a = 0; a <= cut.Length; a += 2) { double[] p = cut.At(a); double at, d = Rivers[r].Near(p[0], p[2], out at); if (d < Broad(r, at) / 2 + s.Wide * 0.35 + 5) { if (from < 0) from = a; to = a; } } if (from >= 0) s.Bridges.Add(new double[] { Math.Max(2, from), Math.Min(cut.Length - 2, to) }); }
        foreach (object b in List(o, "bridges")) s.Bridges.Add(Row(b));
        foreach (List<double[]> rift in Rifts) { double from = -1, to = -1; for (double a = 0; a <= cut.Length; a += 1) { bool over = false; foreach (double e in new double[] { -0.5, 0, 0.5 }) { double[] p = cut.Off(a, s.Wide * e); over |= InRift(rift, p[0], p[2]); } if (over) { if (from < 0) from = a; to = a; } } if (from < 0) continue; foreach (double[] b in s.Bridges) if (from < b[1] && to > b[0]) from = -1; if (from >= 0) s.Bridges.Add(new double[] { Math.Max(2, from - 3), Math.Min(cut.Length - 2, to + 3), 1 }); }
        return s;
    }
    // A great stair: straight flights from corner to corner, all equally steep, and a level landing wherever it turns (an arc of
    // `round` studs) and half way up a long flight.
    static IsleLine Flights(List<double[]> c, double step, double flat0, double flat1, double round, double most, double rest)
    {
        List<double[]> xz = new List<double[]>(), level = new List<double[]>(); List<double> bends = new List<double>(); double s = 0; Action<double, double> to = delegate(double x, double z) { if (xz.Count > 0) { double[] q = xz[xz.Count - 1]; double d = Math.Sqrt((x - q[0]) * (x - q[0]) + (z - q[1]) * (z - q[1])); if (d < 1e-4) return; s += d; } xz.Add(new double[] { x, z, s }); };
        Action<double, double, double, double> run = delegate(double x0, double z0, double x1, double z1) { double d = Math.Sqrt((x1 - x0) * (x1 - x0) + (z1 - z0) * (z1 - z0)); int n = Math.Max(1, (int)Math.Round(d / step)); for (int i = 0; i <= n; i++) to(x0 + (x1 - x0) * i / n, z0 + (z1 - z0) * i / n); };
        double px = c[0][0], pz = c[0][1]; level.Add(new double[] { 0, flat0 }); for (int i = 1; i + 1 < c.Count; i++)
        {
            double ax = c[i][0] - c[i - 1][0], az = c[i][1] - c[i - 1][1], bx = c[i + 1][0] - c[i][0], bz = c[i + 1][1] - c[i][1], la = Math.Sqrt(ax * ax + az * az), lb = Math.Sqrt(bx * bx + bz * bz); ax /= la; az /= la; bx /= lb; bz /= lb; double turn = Math.Atan2(ax * bz - az * bx, ax * bx + az * bz), cut = round * Math.Tan(Math.Abs(turn) / 2), x0 = c[i][0] - ax * cut, z0 = c[i][1] - az * cut; run(px, pz, x0, z0);
            double from = s - 2, arc = s, e = Math.Sign(turn), mx = x0 - az * e * round, mz = z0 + ax * e * round; int n = Math.Max(2, (int)(round * Math.Abs(turn) / step)); for (int k = 1; k <= n; k++) { double g = turn * k / n, rx = x0 - mx, rz = z0 - mz; to(mx + rx * Math.Cos(g) - rz * Math.Sin(g), mz + rx * Math.Sin(g) + rz * Math.Cos(g)); } level.Add(new double[] { Math.Min(from, s + 2 - rest), s + 2 }); bends.Add(arc); bends.Add(s); px = xz[xz.Count - 1][0]; pz = xz[xz.Count - 1][1];
        }
        run(px, pz, c[c.Count - 1][0], c[c.Count - 1][1]); level.Add(new double[] { s - flat1, s }); List<double[]> all = new List<double[]>();
        for (int i = 0; i + 1 < level.Count; i++) { all.Add(level[i]); double a = level[i][1], b = level[i + 1][0]; int n = (int)Math.Ceiling((b - a) / most) - 1; for (int k = 1; k <= n; k++) { double m = a + (b - a) * k / (n + 1); all.Add(new double[] { m - rest / 2, m + rest / 2 }); } } all.Add(level[level.Count - 1]);
        double climb = 0; for (int i = 0; i + 1 < all.Count; i++) climb += Math.Max(0, all[i + 1][0] - all[i][1]); double y0 = c[0][2], y1 = c[c.Count - 1][2]; IsleLine l = new IsleLine(); SortedDictionary<double, double[]> at = new SortedDictionary<double, double[]>(); foreach (double[] p in xz) at[p[2]] = p;
        for (int i = 0; i < all.Count; i++) for (int e = 0; e < 2; e++) { double q = all[i][e]; if (q <= 0 || q >= s) continue; l.Cuts.Add(q); int k = 0; while (k + 2 < xz.Count && xz[k + 1][2] < q) k++; double t = (q - xz[k][2]) / (xz[k + 1][2] - xz[k][2]); at[q] = new double[] { xz[k][0] + (xz[k + 1][0] - xz[k][0]) * t, xz[k][1] + (xz[k + 1][1] - xz[k][1]) * t, q }; }
        l.Cuts.AddRange(bends); l.Cuts.Sort(); foreach (double[] p in at.Values) { double done = 0; for (int i = 0; i + 1 < all.Count; i++) done += Math.Max(0, Math.Min(p[2], all[i + 1][0]) - all[i][1]); l.Add(p[0], y0 + (y1 - y0) * done / climb, p[1]); } return l;
    }
    // A climb goes up in flights: about every `every[0]` studs it is level for `every[1]`. What the middle of a landing had for a height it keeps.
    static void Landings(IsleLine l, double[] every, int soft)
    {
        int n = (int)Math.Round(l.Length / every[0]) - 1; if (n < 1) return; double part = l.Length / (n + 1), h = every[1] / 2; double[] y = new double[l.P.Count];
        for (int i = 0; i < y.Length; i++) { int k = Math.Min(n, (int)(l.S[i] / part)); double a = k == 0 ? 0 : h, b = k == n ? 0 : h, t = (l.S[i] - k * part - a) / (part - a - b); y[i] = l.At((k + Math.Max(0, Math.Min(1, t))) * part)[1]; }
        for (int round = 0; round < soft; round++) { double[] q = (double[])y.Clone(); for (int i = 1; i + 1 < y.Length; i++) q[i] = (y[i - 1] + y[i] * 2 + y[i + 1]) / 4; y = q; } for (int i = 0; i < y.Length; i++) l.P[i][1] = y[i];
    }
    static bool InRift(List<double[]> rift, double x, double z) { return Inside(rift, x + 3 * Noise(x / 38, z / 38, 3) + 2 * Noise(x / 13, z / 13, 4), z + 3 * Noise(x / 38, z / 38, 7) + 2 * Noise(x / 13, z / 13, 8)); }
    static double Rim(IsleNode n, double wide) { return Math.Sqrt(Math.Max(1, n.R * n.R - wide * wide / 4)) - 1.2; }
    static double Far(double[] p, IsleNode n) { return Math.Sqrt((p[0] - n.X) * (p[0] - n.X) + (p[2] - n.Z) * (p[2] - n.Z)); }

    // --- ground that is taken ------------------------------------------------------------------------------------------------

    static double[][] Corners(double x, double z, double hx, double hz, double yaw) { double a = yaw * Math.PI / 180, c = Math.Cos(a), s = Math.Sin(a); double[][] r = new double[4][]; for (int i = 0; i < 4; i++) { double u = i == 0 || i == 3 ? -hx : hx, w = i < 2 ? -hz : hz; r[i] = new double[] { x + u * c + w * s, z - u * s + w * c }; } return r; }
    // Signed distance from a turned rectangle; negative inside.
    public static double FromRect(double px, double pz, double x, double z, double hx, double hz, double yaw) { double a = yaw * Math.PI / 180, dx = px - x, dz = pz - z, u = Math.Abs(dx * Math.Cos(a) - dz * Math.Sin(a)) - hx, w = Math.Abs(dx * Math.Sin(a) + dz * Math.Cos(a)) - hz; return u > 0 && w > 0 ? Math.Sqrt(u * u + w * w) : Math.Max(u, w); }
    static bool Apart(double[][] a, double[][] b) { for (int turn = 0; turn < 2; turn++) { double[][] p = turn == 0 ? a : b; for (int i = 0; i < 2; i++) { double nx = p[i + 1][0] - p[i][0], nz = p[i + 1][1] - p[i][1], a0 = 1e18, a1 = -1e18, b0 = 1e18, b1 = -1e18; foreach (double[] q in a) { double v = q[0] * nx + q[1] * nz; a0 = Math.Min(a0, v); a1 = Math.Max(a1, v); } foreach (double[] q in b) { double v = q[0] * nx + q[1] * nz; b0 = Math.Min(b0, v); b1 = Math.Max(b1, v); } if (a1 < b0 || b1 < a0) return true; } } return false; }

    // Whether a building of this size may stand here: on land, off every street, place, building and water. `mine`: the street or place it belongs to.
    bool Clear(double x, double z, double hx, double hz, double yaw, object mine, double room)
    {
        double[][] c = Corners(x, z, hx, hz, yaw); foreach (double[] p in c) { int i = (int)((p[0] - X0) / Cell), k = (int)((p[1] - Z0) / Cell); if (i < 0 || k < 0 || i >= NX || k >= NZ || Inner[k * NX + i] < 9) return false; }
        double reach = Math.Sqrt(hx * hx + hz * hz);
        foreach (IsleSpot s in Spots) { double d = Math.Sqrt((s.X - x) * (s.X - x) + (s.Z - z) * (s.Z - z)); if (s.R > 0) { if (d > s.R + reach + 1) continue; if (FromRect(s.X, s.Z, x, z, hx, hz, yaw) < s.R + (mine is IsleNode && s.What == "node " + ((IsleNode)mine).Id ? -3.6 : 1.5)) return false; } else if (d < reach + Math.Sqrt(s.HX * s.HX + s.HZ * s.HZ) + 2 && !Apart(c, Corners(s.X, s.Z, s.HX + room, s.HZ + room, s.Yaw))) return false; }
        foreach (IsleStreet s in Streets) for (double a = 0; a <= s.Line.Length; a += 4) { double[] p = s.Line.At(a); double dx = p[0] - x, dz = p[2] - z; if (dx * dx + dz * dz > (reach + s.Wide) * (reach + s.Wide)) continue; if (FromRect(p[0], p[2], x, z, hx, hz, yaw) < s.Wide / 2 - (s == mine ? 0.6 : -1.5)) return false; }
        for (int r = 0; r < Rivers.Count; r++) for (double a = 0; a <= Rivers[r].Length; a += 5) { double[] p = Rivers[r].At(a); if (FromRect(p[0], p[2], x, z, hx, hz, yaw) < Broad(r, a) / 2 + 5) return false; }
        foreach (List<double[]> lake in Lakes) { foreach (double[] p in lake) if (FromRect(p[0], p[1], x, z, hx, hz, yaw) < 4) return false; if (Inside(lake, x, z)) return false; }
        return true;
    }
    public static bool Inside(List<double[]> poly, double x, double z) { bool r = false; for (int i = 0, j = poly.Count - 1; i < poly.Count; j = i++) if (poly[i][1] > z != poly[j][1] > z && x < (poly[j][0] - poly[i][0]) * (z - poly[i][1]) / (poly[j][1] - poly[i][1]) + poly[i][0]) r = !r; return r; }

    // --- rooms and houses -------------------------------------------------------------------------------------------------------

    // Along a line: fronts look at it from `side` (-1 left, 1 right), `half` studs from its middle.
    IsleLot Put(IsleLine line, double at, double side, double half, double w, double d, string ward, string type, object mine, double room)
    {
        double[] p = line.Off(at, side * half); double nx = -p[4] * side, nz = p[3] * side, x = p[0] + nx * d / 2, z = p[2] + nz * d / 2, yaw = Math.Atan2(-nx, -nz) * 180 / Math.PI; if (!Clear(x, z, w / 2, d / 2 - 0.3, yaw, mine, room)) return null;
        IsleLot l = new IsleLot { Ward = ward, Type = type, X = p[0], Y = p[1], Z = p[2], Yaw = yaw, W = w, D = d, Of = mine is IsleStreet ? ((IsleStreet)mine).Id : ((IsleNode)mine).Id }; Lots.Add(l); Spots.Add(new IsleSpot { X = x, Z = z, HX = w / 2, HZ = d / 2, Yaw = yaw, What = "lot " + type, Y = p[1] }); return l;
    }
    // The rim of a place as a line that runs so that the outside is on its right.
    public static IsleLine RimOf(IsleNode n, double r) { IsleLine l = new IsleLine(); int m = Math.Max(24, (int)(r * 2 * Math.PI / 2)); for (int i = 0; i <= m; i++) { double a = -i * 2 * Math.PI / m; l.Add(n.X + Math.Cos(a) * r, n.Y, n.Z + Math.Sin(a) * r); } return l; }

    void RoomsOf(IsleStreet s) { foreach (object item in List(s.O, "rooms")) { Dictionary<string, object> o = (Dictionary<string, object>)item; string sd = Str(o, "side", s.Cover); double side = sd == "l" ? -1 : 1, set = s.Wide / 2 + Num(o, "set", 0.2), w = Num(o, "wide", 24), d = Num(o, "deep", 18), at = Num(o, "at", 0.5) * s.Line.Length; IsleLot l = null; for (int n = 0; n < s.Line.Length && l == null; n++) { double a = at + (n % 2 == 0 ? 1 : -1) * ((n + 1) / 2) * 2; if (a < w / 2 + 3 || a > s.Line.Length - w / 2 - 3) continue; l = Put(s.Line, a, side, set, w, d, s.Ward, "ROOM", s, 0.6); if (l != null && sd == s.Cover) s.Doors.Add(a); } if (l == null) { Report.Add("NO ROOM for " + Str(o, "id", "?") + " on " + s.Id); continue; } l.Room = Str(o, "id", ""); l.O = o; } }
    void RoomsOf(IsleNode n)
    {
        IsleLine rim = RimOf(n, n.R); foreach (object item in List(n.O, "rooms")) { Dictionary<string, object> o = (Dictionary<string, object>)item; double w = Num(o, "wide", 24), d = Num(o, "deep", 18), sag = n.R - Math.Sqrt(n.R * n.R - w * w / 4 * 0.5), a = Num(o, "angle", 0) * Math.PI / 180, at = ((-a % (2 * Math.PI)) + 2 * Math.PI) % (2 * Math.PI) / (2 * Math.PI) * rim.Length; IsleLot l = null; for (int q = 0; q < rim.Length && l == null; q++) { double e = (at + (q % 2 == 0 ? 1 : -1) * ((q + 1) / 2) * 2 + rim.Length) % rim.Length; l = Put(rim, e, 1, -sag * 0.6, w, d, n.Ward, "ROOM", n, 0.6); } if (l == null) { Report.Add("NO ROOM for " + Str(o, "id", "?") + " at " + n.Id); continue; } l.Room = Str(o, "id", ""); l.O = o; }
    }
    void RowsOf(IsleStreet s) { foreach (object item in List(s.O, "lots")) { Dictionary<string, object> o = (Dictionary<string, object>)item; string sd = Str(o, "side", "r"); Row(s.Line, sd == "l" ? -1 : 1, s.Wide / 2 + Num(o, "set", 0.3), Num(o, "from", 6), s.Line.Length - Num(o, "to", 6), o, s.Ward, s, s.Id); } }
    void RowsOf(IsleNode n) { foreach (object item in List(n.O, "lots")) { Dictionary<string, object> o = (Dictionary<string, object>)item; IsleLine rim = RimOf(n, n.R); Func<double, double> at = delegate(double g) { return ((-g / 360 % 1) + 1) % 1 * rim.Length; }; double a = at(Num(o, "to", 0)), b = at(Num(o, "from", 360) + 1e-6); if (b <= a) b += rim.Length; IsleLine twice = rim; if (b > rim.Length) { twice = new IsleLine(); for (int t = 0; t < 2; t++) foreach (double[] p in rim.P) twice.Add(p[0], p[1], p[2]); } Row(twice, 1, Num(o, "set", 0.5), a, b, o, n.Ward, n, n.Id); } }
    void Row(IsleLine line, double side, double half, double from, double to, Dictionary<string, object> o, string ward, object mine, string name)
    {
        object[] pool = List(o, "pool"); double gap = Num(o, "gap", 1.2), at = from; int n = 0, seed = name.Length * 13 + (int)(from * 7) + (int)Num(o, "seed", 0);
        while (at < to)
        {
            // the house least like the ones around it: no neighbour of the same make, nor two alike roofs side by side
            double[] here = line.At(at + 8); string[] kinds = new string[pool.Length]; double[] alike = new double[pool.Length]; for (int q = 0; q < pool.Length; q++)
            {
                kinds[q] = (string)pool[q]; alike[q] = 0.9 * Hash(seed + n * 3.7 + q * 1.3, side + q); string roof = Villa.Kinds[kinds[q]].Roof;
                foreach (IsleLot near in Lots) { double away = Math.Sqrt(Math.Pow(near.X - here[0], 2) + Math.Pow(near.Z - here[2], 2)); if (near.Type == kinds[q] && away < 90) alike[q] += 4 * (1 - away / 90); else if (away < 34 && Villa.Kinds.ContainsKey(near.Type) && Villa.Kinds[near.Type].Roof == roof) alike[q] += 0.7; }
            }
            Array.Sort(alike, kinds); IsleLot l = null;
            for (int q = 0; q < kinds.Length && l == null; q++) { double[] size = Villa.Size(kinds[q]); if (at + size[0] > to + 1) continue; l = Put(line, at + size[0] / 2, side, half, size[0], size[1], ward, kinds[q], mine, Math.Min(0.4, gap)); if (l != null) { double lift = Num(o, "lift", 0); l.Y += lift; Spots[Spots.Count - 1].Y += lift; at += size[0] + gap * (0.6 + 0.8 * Hash(n, seed)); n++; } } if (l == null) at += 2.5;
        }
        Report.Add("  " + name + ": " + n + " houses");
    }

    // --- the hills ----------------------------------------------------------------------------------------------------------------

    public double Edge(int c) { return fixedAt[c]; } // how far a cell lies outside of what is built there, below zero inside; 1e9 on free land
    public List<double[]> Cascades = new List<double[]>(); // where a river drops into a lake: x, y, z, yaw, how wide, how high (module FallLow)
    bool[] built; public bool Built(int c) // under a house or a hall
    {
        if (built == null)
        {
            built = new bool[NX * NZ]; foreach (IsleSpot s in Spots) { if (s.Air || !s.What.StartsWith("lot") && !s.What.StartsWith("hall")) continue; double r = Math.Sqrt(s.HX * s.HX + s.HZ * s.HZ) + 2; for (int k = Math.Max(0, (int)((s.Z - r - Z0) / Cell)); k <= Math.Min(NZ - 1, (int)((s.Z + r - Z0) / Cell)); k++) for (int i = Math.Max(0, (int)((s.X - r - X0) / Cell)); i <= Math.Min(NX - 1, (int)((s.X + r - X0) / Cell)); i++) if (FromRect(X0 + (i + 0.5) * Cell, Z0 + (k + 0.5) * Cell, s.X, s.Z, s.HX, s.HZ, s.Yaw) < 1) built[k * NX + i] = true; }
        }
        return built[c];
    }
    double[] fixedAt, target; // how far inside the thing that decides, and the height it asks for
    void Ground0() // the grid, the land and its rim
    {
        double x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9; foreach (double[] p in Coast) { x0 = Math.Min(x0, p[0]); x1 = Math.Max(x1, p[0]); z0 = Math.Min(z0, p[1]); z1 = Math.Max(z1, p[1]); }
        X0 = Math.Floor((x0 - 60) / 16) * 16; Z0 = Math.Floor((z0 - 60) / 16) * 16; NX = (int)((x1 + 60 - X0) / Cell) + 1; NZ = (int)((z1 + 60 - Z0) / Cell) + 1; int cols = NX * NZ; Land = new bool[cols]; Height = new double[cols]; Wet = new byte[cols]; WaterY = new double[cols];
        for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell; Land[k * NX + i] = Inside(Coast, x + 3 * Noise(x / 38, z / 38, 3) + 2 * Noise(x / 13, z / 13, 4), z + 3 * Noise(x / 38, z / 38, 7) + 2 * Noise(x / 13, z / 13, 8)); } // the curtains of rock (IsleRim.cs) give the rim its shape
        foreach (List<double[]> rift in Rifts) for (int c = 0; c < cols; c++) if (Land[c] && InRift(rift, X0 + (c % NX + 0.5) * Cell, Z0 + (c / NX + 0.5) * Cell)) Land[c] = false;
        // whatever is built stands on land
        Action<double, double, double> disc = delegate(double x, double z, double r) { for (int k = Math.Max(0, (int)((z - r - Z0) / Cell)); k <= Math.Min(NZ - 1, (int)((z + r - Z0) / Cell)); k++) for (int i = Math.Max(0, (int)((x - r - X0) / Cell)); i <= Math.Min(NX - 1, (int)((x + r - X0) / Cell)); i++) { double a = X0 + (i + 0.5) * Cell - x, b = Z0 + (k + 0.5) * Cell - z; if (a * a + b * b < r * r) Land[k * NX + i] = true; } };
        foreach (IsleNode n in Nodes.Values) disc(n.X, n.Z, n.R + 6); foreach (IsleStreet s in Streets) for (double a = 0; a < s.Line.Length; a += 5) { bool over = false; foreach (double[] b in s.Bridges) over |= a > b[0] && a < b[1]; if (over) continue; double[] p = s.Line.At(a); disc(p[0], p[2], s.Wide / 2 + 6); } foreach (IsleSpot s in Spots) if (s.R <= 0 && !s.Air) disc(s.X, s.Z, Math.Sqrt(s.HX * s.HX + s.HZ * s.HZ) + 5);
        if (chamber != null) for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell; if (Shaft(x, z, 0) < 1) Land[k * NX + i] = Cape(x, z); else if (Shaft(x, z, 1) < 1) Land[k * NX + i] = true; }
        Coastline(); Inner = Distance(delegate(int c) { return !Land[c]; });
    }
    public double[] Distance(Func<int, bool> from)
    {
        int cols = NX * NZ; double[] d = new double[cols]; int[] who = new int[cols]; for (int c = 0; c < cols; c++) { d[c] = from(c) ? 0 : 1e9; who[c] = c; }
        for (int round = 0; round < 2; round++) for (int pass = 0; pass < 2; pass++) for (int n = 0; n < cols; n++)
                {
                    int c = pass == 0 ? n : cols - 1 - n, i = c % NX, k = c / NX, s = pass == 0 ? -1 : 1; for (int q = 0; q < 4; q++) { int a = i + (q == 0 ? s : q == 1 ? 0 : q == 2 ? s : -s), b = k + (q == 0 ? 0 : s); if (a < 0 || b < 0 || a >= NX || b >= NZ) continue; int e = b * NX + a; if (d[e] > 1e8) continue; int w = who[e]; double dx = (i - w % NX) * Cell, dz = (k - w / NX) * Cell, l = Math.Sqrt(dx * dx + dz * dz); if (l < d[c]) { d[c] = l; who[c] = w; } }
                }
        return d;
    }
    // Something asks for a height around it. The one that is deepest inside its own thing decides.
    void Ask(double x, double z, double reach, Func<double, double, double> far, double y, double under)
    {
        for (int k = Math.Max(0, (int)((z - reach - Z0) / Cell)); k <= Math.Min(NZ - 1, (int)((z + reach - Z0) / Cell)); k++) for (int i = Math.Max(0, (int)((x - reach - X0) / Cell)); i <= Math.Min(NX - 1, (int)((x + reach - X0) / Cell)); i++)
            { int c = k * NX + i; double e = far(X0 + (i + 0.5) * Cell, Z0 + (k + 0.5) * Cell); if (e > 5.5 || e >= fixedAt[c]) continue; fixedAt[c] = e; target[c] = e < -1.2 ? y - under : y - (under > 4 ? 1.1 : 0.55); }
    }
    void Ground1()
    {
        int cols = NX * NZ; fixedAt = new double[cols]; target = new double[cols]; for (int c = 0; c < cols; c++) fixedAt[c] = 1e9;
        foreach (IsleNode n in Nodes.Values) { IsleNode m = n; Ask(n.X, n.Z, n.R + 8, delegate(double x, double z) { return Math.Sqrt((x - m.X) * (x - m.X) + (z - m.Z) * (z - m.Z)) - m.R; }, n.Y, 5); }
        foreach (IsleStreet s in Streets) for (double a = 0; a <= s.Line.Length; a += 2) { bool over = false; foreach (double[] b in s.Bridges) over |= a > b[0] + 4 && a < b[1] - 4; if (over) continue; double[] p = s.Line.At(a); double half = s.Wide / 2; Ask(p[0], p[2], half + 8, delegate(double x, double z) { return Math.Sqrt((x - p[0]) * (x - p[0]) + (z - p[2]) * (z - p[2])) - half; }, p[1], 4.4); } // the rock of the engine rounds itself up between its cells
        foreach (Dictionary<string, object> o in Paths) { double[] a = Row(o["from"]), b = Row(o["to"]); double half = Num(o, "wide", 6) / 2; for (int i = 0; i <= 10; i++) { double t = i / 10.0, px = a[0] + (b[0] - a[0]) * t, pz = a[2] + (b[2] - a[2]) * t; Ask(px, pz, half + 8, delegate(double x, double z) { return Math.Sqrt((x - px) * (x - px) + (z - pz) * (z - pz)) - half; }, a[1] + (b[1] - a[1]) * t, 1.8); } }
        if (chamber != null) for (int c = 0; c < cols; c++) { double x = X0 + (c % NX + 0.5) * Cell, z = Z0 + (c / NX + 0.5) * Cell; if (!Land[c] || Shaft(x, z, 1) >= 1) continue; double g = Math.Atan2(z - chamber[1], x - chamber[0]), t = Ease((Math.Abs(Math.Sin(g)) - 0.62) / 0.24); fixedAt[c] = -1; target[c] = Shaft(x, z, 0) < 1 ? chamber[6] + 1.5 : chamber[6] + ((Math.Sin(g) > 0 ? chamber[7] : chamber[8]) - chamber[6]) * t; }
        foreach (IsleSpot s in Spots) if (s.R <= 0 && !s.Air) { IsleSpot m = s; Ask(s.X, s.Z, Math.Sqrt(s.HX * s.HX + s.HZ * s.HZ) + 8, delegate(double x, double z) { return FromRect(x, z, m.X, m.Z, m.HX, m.HZ, m.Yaw); }, s.Y, 1.8); }
        foreach (object item in List(Raw, "heights")) { double[] h = Row(item); double r = h.Length > 3 ? h[3] : 8; for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { double dx = X0 + (i + 0.5) * Cell - h[0], dz = Z0 + (k + 0.5) * Cell - h[1]; int c = k * NX + i; if (dx * dx + dz * dz < r * r && fixedAt[c] > 6) { fixedAt[c] = 7; target[c] = h[2]; } } }
        // water: a bed below its level, a bank a little above it
        for (int n = 0; n < Lakes.Count; n++) { List<double[]> shore = Lakes[n]; double y = LakeY[n]; for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell; int c = k * NX + i; double d = 1e9; foreach (double[] p in shore) d = Math.Min(d, Math.Pow(p[0] - x, 2) + Math.Pow(p[1] - z, 2)); d = Math.Sqrt(d); if (d > 300) continue; bool inside = Inside(shore, x, z); if (inside) { Wet[c] = 1; WaterY[c] = y; fixedAt[c] = -50; target[c] = y - 2.6 - Math.Min(2.2, d / 9); } else if (d < 7 && fixedAt[c] > 0) { fixedAt[c] = 0; target[c] = y + 0.9; } } }
        for (int r = 0; r < Rivers.Count; r++) for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell, at; int c = k * NX + i; if (Wet[c] == 1) continue; double d = Rivers[r].Near(x, z, out at), half = Broad(r, at) / 2 * (0.82 + 0.25 * Noise(at / 23, r, 5)); if (d > half + 8) continue; double y = Rivers[r].At(at)[1]; if (d < half) { Wet[c] = 1; WaterY[c] = y; fixedAt[c] = -40; target[c] = y - 2.4; } else if (fixedAt[c] > 0) { fixedAt[c] = 0; target[c] = y + 0.8; } }
        // between all that the ground goes over smoothly
        double[] h0 = new double[cols]; int[] near = new int[cols]; Nearest(near, delegate(int c) { return fixedAt[c] < 8; }); for (int c = 0; c < cols; c++) h0[c] = target[near[c]];
        for (int round = 0; round < 900; round++) for (int color = 0; color < 2; color++) for (int k = 1; k + 1 < NZ; k++) for (int i = 1 + (k + color) % 2; i + 1 < NX; i += 2) { int c = k * NX + i; if (fixedAt[c] < 8) continue; h0[c] += 1.82 * ((h0[c - 1] + h0[c + 1] + h0[c - NX] + h0[c + NX]) / 4 - h0[c]); }
        Away = Distance(delegate(int c) { return fixedAt[c] < 8; }); object[] peaks = List(Raw, "peaks");
        for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++)
            {
                int c = k * NX + i; double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell, free = Ease((Away[c] - 5) / 42), h = h0[c]; if (fixedAt[c] < 8) { Height[c] = h; continue; }
                foreach (object item in peaks) { double[] p = Row(item); double dx = x - p[0], dz = z - p[1], g = Math.Atan2(dz, dx), d = Math.Sqrt(dx * dx + dz * dz) / (p[2] * (1 + 0.24 * Noise(Math.Cos(g) * 1.6 + p[0], Math.Sin(g) * 1.6, 11) + 0.12 * Noise(Math.Cos(g) * 4, Math.Sin(g) * 4 + p[1], 12))); if (d >= 1) continue; double ridge = 1 - Math.Abs(Noise(x / 46 + p[0], z / 46, 13)), ridge2 = 1 - Math.Abs(Noise(x / 19, z / 19 + p[1], 14)), rise = Math.Pow(1 - d, 1.25) * (0.7 + 0.36 * ridge + 0.12 * ridge2); h += p[3] * rise * Ease((Away[c] - 3) / 30); }
                h += free * (3.2 * Noise(x / 47, z / 47, 15) + 1.3 * Noise(x / 17, z / 17, 16)); double rim = Inner[c];
                h -= 5 * Math.Exp(-rim / 4.5) * Math.Min(1, Away[c] / 8); Height[c] = h;
            }
        for (int round = 0; round < 2; round++) { double[] n = (double[])Height.Clone(); for (int k = 1; k + 1 < NZ; k++) for (int i = 1; i + 1 < NX; i++) { int c = k * NX + i; if (fixedAt[c] < 8) continue; n[c] = (Height[c] * 4 + Height[c - 1] + Height[c + 1] + Height[c - NX] + Height[c + NX]) / 8; } Height = n; }
        Terraces();
    }
    // A river may open out (`mouth`) over its last studs before it falls from the rim.
    public double Broad(int r, double at) { return RiverWide[r] + (RiverMouth[r] - RiverWide[r]) * Ease((at - Rivers[r].Length + 34) / 20); }
    public static double Ease(double t) { t = Math.Max(0, Math.Min(1, t)); return t * t * (3 - 2 * t); }
    public void Nearest(int[] who, Func<int, bool> from)
    {
        int cols = NX * NZ; double[] d = new double[cols]; for (int c = 0; c < cols; c++) { d[c] = from(c) ? 0 : 1e9; who[c] = c; }
        for (int round = 0; round < 2; round++) for (int pass = 0; pass < 2; pass++) for (int n = 0; n < cols; n++) { int c = pass == 0 ? n : cols - 1 - n, i = c % NX, k = c / NX, s = pass == 0 ? -1 : 1; for (int q = 0; q < 4; q++) { int a = i + (q == 0 ? s : q == 1 ? 0 : q == 2 ? s : -s), b = k + (q == 0 ? 0 : s); if (a < 0 || b < 0 || a >= NX || b >= NZ) continue; int e = b * NX + a; if (d[e] > 1e8) continue; int w = who[e]; double dx = i - w % NX, dz = k - w / NX, l = Math.Sqrt(dx * dx + dz * dz); if (l < d[c]) { d[c] = l; who[c] = w; } } }
    }
    // The ground at a point, and whether there is any.
    public double HeightAt(double x, double z) { double u = (x - X0) / Cell - 0.5, w = (z - Z0) / Cell - 0.5; int i = Math.Max(0, Math.Min(NX - 2, (int)Math.Floor(u))), k = Math.Max(0, Math.Min(NZ - 2, (int)Math.Floor(w))); double a = Math.Max(0, Math.Min(1, u - i)), b = Math.Max(0, Math.Min(1, w - k)); int c = k * NX + i; return (Height[c] * (1 - a) + Height[c + 1] * a) * (1 - b) + (Height[c + NX] * (1 - a) + Height[c + NX + 1] * a) * b; }
    public int CellAt(double x, double z) { int i = (int)((x - X0) / Cell), k = (int)((z - Z0) / Cell); return i < 0 || k < 0 || i >= NX || k >= NZ ? -1 : k * NX + i; }
    public bool LandAt(double x, double z) { int c = CellAt(x, z); return c >= 0 && Land[c]; }
    // How far one falls beside a floor at height y; 999 off the island.
    public double Drop(double x, double z, double y) { return LandAt(x, z) ? y - HeightAt(x, z) : 999; }

    // --- which ward a piece of ground belongs to ---------------------------------------------------------------------------------

    void Wards()
    {
        int cols = NX * NZ; WardOf = new string[cols]; string[] seed = new string[cols]; Action<double, double, string> mark = delegate(double x, double z, string w) { int c = CellAt(x, z); if (c >= 0) seed[c] = w; };
        foreach (IsleStreet s in Streets) for (double a = 0; a <= s.Line.Length; a += 4) { double[] p = s.Line.At(a); mark(p[0], p[2], s.Ward); } foreach (IsleNode n in Nodes.Values) for (double g = 0; g < 6.28; g += 0.2) for (double r = 0; r <= n.R; r += 4) mark(n.X + Math.Cos(g) * r, n.Z + Math.Sin(g) * r, n.Ward);
        foreach (IsleSpot s in Spots) if (s.What.StartsWith("lot")) foreach (IsleLot l in Lots) if (Math.Abs(l.W / 2 - s.HX) < 0.01 && Math.Abs(l.Yaw - s.Yaw) < 0.01 && Math.Pow(l.X - s.X, 2) + Math.Pow(l.Z - s.Z, 2) < l.D * l.D) { mark(s.X, s.Z, l.Ward); break; }
        foreach (Dictionary<string, object> h in Halls) { double[] at = Row(h["at"]); mark(at[0], at[2], Str(h, "ward", "")); } foreach (object item in List(Raw, "claims")) { object[] a = (object[])item; mark(D(a[1]), D(a[2]), (string)a[0]); }
        int[] who = new int[cols]; Nearest(who, delegate(int c) { return seed[c] != null; }); for (int c = 0; c < cols; c++) WardOf[c] = seed[who[c]];
    }
}

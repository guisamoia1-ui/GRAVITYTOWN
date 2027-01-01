// WardPlan: reads the plan of a ward (src/gt002/art/wards/*.json) and turns it into pieces. One list of pieces gives the
// solid boxes, the stable zones, the drawn shell, the silhouette on the horizon and the checks of WardCheck.cs, so what
// one sees, what one touches and what the rules say can never disagree.
//
// A plan is a list of sections. Each has a frame (position and yaw) and commands in the order of `Run` below, always
// written in the section's own axes: x to its right, y up, z to its front. The larger commands (deck, hall, tower, drop)
// are closed by construction: what is open ends in a net, what is covered is a stable zone, and nothing but a portal
// leads out. The rule of the town, in one place. C# 5, .NET Framework only.
using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public class WardPiece
{
    public string Kind, Name, Look, Material;
    public KitFrame F;                       // turned like the piece; its origin is the middle of the piece
    public double X, Y, Z;                   // half sizes along the frame's axes
    public double Tall;                      // HOUSE: height of the front; RAMP: how much it climbs
    public Dictionary<string, object> More = new Dictionary<string, object>();
    public bool Solid { get { return Kind == "FLOOR" || Kind == "WALL" || Kind == "HOUSE" || Kind == "ROOF" || Kind == "NET" || Kind == "RAIL" || Kind == "RAMP" || Kind == "BOX"; } }
    public double[] Local(double[] p)
    {
        double a = p[0] - F.O[0], b = p[1] - F.O[1], c = p[2] - F.O[2];
        return new double[] { a * F.R[0] + b * F.R[1] + c * F.R[2], a * F.U[0] + b * F.U[1] + c * F.U[2], a * F.W[0] + b * F.W[1] + c * F.W[2] };
    }
    public double[] Reach(double more)
    {
        double[] r = new double[3];
        for (int i = 0; i < 3; i++) r[i] = Math.Abs(F.R[i]) * (X + more) + Math.Abs(F.U[i]) * (Y + more) + Math.Abs(F.W[i]) * (Z + more);
        return r;
    }
}

public class WardPoint { public string Kind, Id, Look; public double[] P; public double Yaw; public double[] S; public Dictionary<string, object> More = new Dictionary<string, object>(); }
public class WardModule { public string Name; public double[] P; public double Yaw, Roll; /* around the axis it looks along: cliffs lean with the rim */ public double[] S = { 1, 1, 1 }; public string Swap = "", Tint = ""; /* "#wall|#roof": what this one house is painted in */ public bool Live; /* drawn from the library, moved by the game: LiveProps.luau */ }
public class WardGate { public bool Leap; /* only gravity carries through it: a shaft */ public string Id, From, To, License; public double[] A, B; public WardPiece Box; }
public class WardPortal { public string Name; public double[] P; public double Yaw, Wide, High; } // yaw: looking out of the deck

public partial class WardPlan
{
    const double DayLamp = 0.4; // of the light of a lamp: the island lives in full day
    public string Id, District, About;
    // Downtown: its street things are the same ones in other materials ("Low" before their names, LowerCity.cs).
    // `style` in a plan names its look when that is not the one of its district: The Divide goes from one to the other.
    public string StyleName { get { return Str(Raw, "style", District); } }
    public bool Below { get { return StyleName == "DIVIDE_LOW" || District == "SCRAPMARKET" || District == "RUST_DISTRICT" || District == "BLACK_RAIL" || District == "THE_HOLLOWS"; } }
    public List<WardPiece> Pieces = new List<WardPiece>();
    public List<WardPoint> Points = new List<WardPoint>();
    public List<WardModule> Modules = new List<WardModule>();
    public List<WardGate> Gates = new List<WardGate>();
    public Dictionary<string, WardPortal> Portals = new Dictionary<string, WardPortal>();
    public List<WardPiece> Bounds = new List<WardPiece>();
    public List<WardPiece> Borders = new List<WardPiece>();
    public Dictionary<string, object> Raw;
    KitFrame frame; double yaw; int rings, serial;

    public const double RailHeight = 3.5, Slab = 1, NetThick = 1, DoorHeight = 9;

    // The house types of ward-kit.json: name -> { Wide, Height } for the plan; OldUptown draws them.
    public static Dictionary<string, double[]> Houses = new Dictionary<string, double[]>();
    public static Dictionary<string, string> Roofs = new Dictionary<string, string>(); // mansard, garden, none; empty in the lower city
    public static Dictionary<string, object[]> Props = new Dictionary<string, object[]>(); // the solid boxes of the street things

    public static WardPlan Load(string path)
    {
        JavaScriptSerializer json = new JavaScriptSerializer(); json.MaxJsonLength = int.MaxValue;
        WardPlan plan = new WardPlan(); if (ArtFolder == null) ArtFolder = Path.GetDirectoryName(Path.GetDirectoryName(Path.GetFullPath(path)));
        plan.Raw = (Dictionary<string, object>)json.DeserializeObject(File.ReadAllText(path, Encoding.UTF8));
        plan.Id = (string)plan.Raw["id"]; plan.District = (string)plan.Raw["district"];
        foreach (bool halls in new bool[] { false, true }) foreach (object item in (object[])plan.Raw["sections"]) // halls last: they join the portals of all sections
        {
            Dictionary<string, object> section = (Dictionary<string, object>)item;
            object[] at = (object[])section["frame"];
            plan.yaw = D(at[3]); plan.frame = KitFrame.Facing(D(at[0]), D(at[1]), D(at[2]), plan.yaw, false);
            foreach (object line in (object[])section["do"])
            {
                object[] a = (object[])line; if ((string)a[0] == "hall" != halls) continue;
                try { plan.Run(a); }
                catch (Exception e) { throw new InvalidDataException(Path.GetFileName(path) + ": " + json.Serialize(a) + ": " + e.Message, e); }
            }
        }
        if (plan.OnIsle) plan.Island(); if (plan.Open) plan.FinishGround();
        plan.Clean();
        return plan;
    }

    // The solid boxes of a model file of the build: what already stands next to a ward.
    public static List<WardPiece> SolidsOf(string path)
    {
        JavaScriptSerializer json = new JavaScriptSerializer(); json.MaxJsonLength = int.MaxValue; json.RecursionLimit = 200; List<WardPiece> list = new List<WardPiece>();
        Collect(json.DeserializeObject(File.ReadAllText(path, Encoding.UTF8)) as Dictionary<string, object>, list); return list;
    }
    static void Collect(Dictionary<string, object> node, List<WardPiece> list)
    {
        if (node == null) return; object v, size, frame; Dictionary<string, object> p = node.TryGetValue("properties", out v) ? v as Dictionary<string, object> : null;
        if (p != null && p.TryGetValue("Size", out size) && p.TryGetValue("CFrame", out frame) && !(p.TryGetValue("CanCollide", out v) && v is bool && !(bool)v))
        {
            double[] c = Row(frame), s = Row(size); KitFrame f = new KitFrame(c[0], c[1], c[2], new double[] { c[4], c[7], c[10] }, new double[] { c[5], c[8], c[11] });
            list.Add(new WardPiece { Kind = "BOX", Name = Str(node, "name", "Part"), F = f, X = s[0] / 2, Y = s[1] / 2, Z = s[2] / 2 });
        }
        if (node.TryGetValue("children", out v) && v is object[]) foreach (object child in (object[])v) Collect(child as Dictionary<string, object>, list);
    }

    // --- reading --------------------------------------------------------------------------------------------------

    static double D(object value) { return Convert.ToDouble(value, CultureInfo.InvariantCulture); }
    static Dictionary<string, object> Opts(object[] a) { Dictionary<string, object> o = a[a.Length - 1] as Dictionary<string, object>; return o ?? new Dictionary<string, object>(); }
    public static string Str(Dictionary<string, object> o, string key, string fallback) { object v; return o.TryGetValue(key, out v) && v != null ? Convert.ToString(v, CultureInfo.InvariantCulture) : fallback; }
    public static double Num(Dictionary<string, object> o, string key, double fallback) { object v; return o.TryGetValue(key, out v) && v != null ? D(v) : fallback; }
    public static bool Yes(Dictionary<string, object> o, string key) { object v; return o.TryGetValue(key, out v) && v is bool && (bool)v; }
    static double[] Row(object value) { object[] list = (object[])value; double[] r = new double[list.Length]; for (int i = 0; i < r.Length; i++) r[i] = D(list[i]); return r; }

    public KitFrame At(double x, double y, double z, double turn) { double[] p = frame.Point(new double[] { x, y, z }); return KitFrame.Facing(p[0], p[1], p[2], yaw + turn, false); }

    // --- plain pieces -----------------------------------------------------------------------------------------------

    public WardPiece Box(string kind, string name, double x0, double x1, double y0, double y1, double z0, double z1, Dictionary<string, object> o)
    {
        if (x1 < x0) { double t = x0; x0 = x1; x1 = t; } if (y1 < y0) { double t = y0; y0 = y1; y1 = t; } if (z1 < z0) { double t = z0; z0 = z1; z1 = t; }
        WardPiece p = new WardPiece { Kind = kind, Name = name, F = At((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, 0), X = (x1 - x0) / 2, Y = (y1 - y0) / 2, Z = (z1 - z0) / 2 };
        if (o != null) { p.More = o; p.Look = Str(o, "look", null); p.Material = Str(o, "mat", null); }
        Pieces.Add(p); return p;
    }

    void Floor(string name, double x0, double x1, double y, double z0, double z1, Dictionary<string, object> o) { Box("FLOOR", name, x0, x1, y - Slab, y, z0, z1, o); }
    void Net(string name, double x0, double x1, double y, double z0, double z1) { Box("NET", name, x0, x1, y, y + NetThick, z0, z1, null); }
    void Curtain(string kind, string name, double x0, double z0, double x1, double z1, double y0, double y1, Dictionary<string, object> o)
    {
        const double half = 0.2;
        if (y1 - y0 < 0.05) return;
        Box(kind, name, Math.Min(x0, x1) - (x0 == x1 ? half : 0), Math.Max(x0, x1) + (x0 == x1 ? half : 0), y0, y1, Math.Min(z0, z1) - (z0 == z1 ? half : 0), Math.Max(z0, z1) + (z0 == z1 ? half : 0), o);
    }
    void Cover(string name, double x0, double x1, double y, double high, double z0, double z1, Dictionary<string, object> o)
    {
        Box("ROOF", name, x0, x1, y + high, y + high + Slab, z0, z1, o);
        Box("ZONE", name, x0, x1, y - 1, y + high, z0, z1, null);
    }
    // Posts under the long edges of a roof. Clean() takes away those that would stand in a door or on something.
    void Posts(string name, double x0, double x1, double y0, double y1, double z0, double z1, double step)
    {
        bool alongX = x1 - x0 >= z1 - z0; double from = alongX ? x0 : z0, to = alongX ? x1 : z1; if (to - from < 3) return; int n = Math.Max(1, (int)Math.Round((to - from - 2) / step));
        for (int i = 0; i <= n; i++) foreach (double edge in alongX ? new double[] { z0 + 0.5, z1 - 0.5 } : new double[] { x0 + 0.5, x1 - 0.5 })
            { double a = from + 1 + (to - from - 2) * i / n; if (alongX) Box("BOX", "Post", a - 0.25, a + 0.25, y0, y1, edge - 0.25, edge + 0.25, Plain("look", "post")); else Box("BOX", "Post", edge - 0.25, edge + 0.25, y0, y1, a - 0.25, a + 0.25, Plain("look", "post")); }
    }
    void Clean()
    {
        Pieces.RemoveAll(delegate(WardPiece p)
        {
            if (p.Name != "Post") return false; double[] foot = p.F.Point(new double[] { 0, -p.Y + 1, 0 }), head = p.F.Point(new double[] { 0, p.Y - 1.2, 0 });
            foreach (WardPortal d in Portals.Values) { double a = d.Yaw * Math.PI / 180, dx = foot[0] - d.P[0], dz = foot[2] - d.P[2], along = dx * Math.Cos(a) - dz * Math.Sin(a), deep = dx * Math.Sin(a) + dz * Math.Cos(a); if (Math.Abs(foot[1] - 1 - d.P[1]) < 4 && Math.Abs(along) < d.Wide / 2 + 1 && Math.Abs(deep) < 3) return true; }
            foreach (WardPoint q in Points) if ((q.Kind == "TERMINAL" || q.Kind == "PERSON" || q.Kind == "CHECKPOINT") && Math.Abs(q.P[1] - foot[1]) < 4 && Math.Abs(q.P[0] - foot[0]) < 2.6 && Math.Abs(q.P[2] - foot[2]) < 2.6) return true;
            foreach (WardGate g in Gates) { double[] l = g.Box.Local(foot); if (Math.Abs(l[0]) < g.Box.X + 1 && Math.Abs(l[1]) < g.Box.Y + 1 && Math.Abs(l[2]) < g.Box.Z + 1) return true; }
            foreach (WardPiece s in Pieces)
            {
                if (s == p || !s.Solid || s.Kind == "RAIL") continue; double[] l = s.Local(foot), t = s.Local(head); double more = s.Name == "Post" ? 1.2 : s.Kind == "NET" || s.Kind == "FLOOR" ? 0 : 0.3;
                if (s.Name == "Post" && Pieces.IndexOf(s) > Pieces.IndexOf(p)) continue;
                if (Math.Abs(l[0]) < s.X + more && Math.Abs(l[1]) < s.Y + (s.Kind == "RAMP" ? 3 : 0) && Math.Abs(l[2]) < s.Z + more || Math.Abs(t[0]) < s.X && Math.Abs(t[1]) < s.Y && Math.Abs(t[2]) < s.Z) return true;
            }
            return false;
        });
    }

    // A rail, and over it a net up to `top`.
    void Fence(string name, double x0, double z0, double x1, double z1, double y, double top, Dictionary<string, object> o)
    {
        string look = o == null ? "rail" : Str(o, "side", "rail");
        if (look == "wall") { Curtain("WALL", name, x0, z0, x1, z1, y - Slab, top, o); return; }
        Curtain("RAIL", name, x0, z0, x1, z1, y, y + RailHeight, o); Curtain("NET", name, x0, z0, x1, z1, y + RailHeight, top, null);
    }
    void Ramp(string name, double x0, double y0, double z0, double x1, double y1, double z1, double wide, Dictionary<string, object> o)
    {
        double[] a = frame.Point(new double[] { x0, y0, z0 }), b = frame.Point(new double[] { x1, y1, z1 });
        double dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], l = Math.Sqrt(dx * dx + dy * dy + dz * dz), flat = Math.Sqrt(dx * dx + dz * dz);
        double[] w = { dx / l, dy / l, dz / l }, u = { -dx / flat * dy / l, flat / l, -dz / flat * dy / l };
        double h = Slab / 2;
        WardPiece p = new WardPiece { Kind = "RAMP", Name = name, F = new KitFrame((a[0] + b[0]) / 2 - u[0] * h, (a[1] + b[1]) / 2 - u[1] * h, (a[2] + b[2]) / 2 - u[2] * h, u, w), X = wide / 2, Y = h, Z = l / 2, Tall = dy };
        if (o != null) { p.More = o; p.Look = Str(o, "look", null); p.Material = Str(o, "mat", null); }
        Pieces.Add(p);
    }
    WardPoint Point(string kind, string id, double x, double y, double z, double turn, Dictionary<string, object> o)
    {
        WardPoint p = new WardPoint { Kind = kind, Id = id, P = frame.Point(new double[] { x, y, z }), Yaw = yaw + turn };
        if (o != null) p.More = o;
        Points.Add(p); return p;
    }
    void Module(string name, double x, double y, double z, double turn, Dictionary<string, object> o)
    {
        WardModule m = new WardModule { Name = (Below ? "Low" : "") + name, P = frame.Point(new double[] { x, y, z }), Yaw = yaw + turn };
        object v;
        if (o != null)
        {
            if (o.TryGetValue("scale", out v)) m.S = v is object[] ? Row(v) : new double[] { D(v), D(v), D(v) };
            m.Swap = Str(o, "swap", "");
        }
        object[] boxes = o != null && o.TryGetValue("solid", out v) ? (object[])v : null; if (boxes == null && !Props.TryGetValue(name, out boxes)) boxes = new object[0];
        KitFrame f = At(x, y, z, turn);
        foreach (object item in boxes)
        {
            double[] b = Row(item); for (int i = 0; i < 6; i++) b[i] *= m.S[i % 3]; Pieces.Add(new WardPiece { Kind = "BOX", Name = name, F = Leaning(f, yaw + turn, b), X = b[3] / 2, Y = b[4] / 2, Z = b[5] / 2 });
        }
        if (name == "Tree" && !Below) m.Name = OldUptown.TreeAt(StyleName, m.P); // its species; what is solid of it is the same
        Modules.Add(m); Shelter(name, f, yaw + turn, m.S);
    }
    // The frame of a collision box of a model that stands in `f`: plain, turned by b[6], or turned freely by b[6..14].
    static KitFrame Leaning(KitFrame f, double turned, double[] b)
    {
        double[] c = f.Point(new double[] { b[0], b[1], b[2] }); if (b.Length < 15) return KitFrame.Facing(c[0], c[1], c[2], turned + (b.Length > 6 ? b[6] : 0), false);
        return new KitFrame(c[0], c[1], c[2], f.Turn(new double[] { b[7], b[10], b[13] }), f.Turn(new double[] { b[8], b[11], b[14] }));
    }
    void Ring(double x, double y, double z)
    {
        rings++; Point("ANCHOR", Id + "_RING_" + rings, x, y + 4.5, z, 0, null);
        Module("RingPost", x, y, z, 0, null);
        Box("BOX", "RingPost", x - 0.25, x + 0.25, y, y + 3.4, z - 0.25, z + 0.25, null);
    }

    // --- houses -----------------------------------------------------------------------------------------------------

    static double Turn(string dir) { return dir == "+z" ? 0 : dir == "-z" ? 180 : dir == "+x" ? 90 : -90; }

    // Houses side by side. Their fronts look along `dir` and stand on the line `at`; the first one starts at `from`, on
    // the low side of the axis. A number instead of a type leaves that much room.
    void Row(string name, string dir, double at, double from, double y, double deep, object[] types, Dictionary<string, object> o)
    {
        double turn = Turn(dir), sign = dir[0] == '+' ? 1 : -1, foot = Num(o, "foot", 1); bool alongX = dir[1] == 'z'; int index = 0;
        foreach (object type in types)
        {
            index++;
            if (!(type is string)) { from += D(type); continue; }
            string[] parts = { (string)type };
            double[] size; if (!Houses.TryGetValue(parts[0], out size)) throw new KeyNotFoundException("no house type " + parts[0]);
            double stretch = Num(o, "stretch", 1), wide = size[0] * stretch, tall = size[1], to = from + wide, back = at - sign * deep;
            WardPiece p = alongX ? Box("HOUSE", name + index, from, to, y - foot, y + tall, at, back, o) : Box("HOUSE", name + index, at, back, y - foot, y + tall, from, to, o);
            p.Tall = tall; p.Look = parts[0]; p.Material = "";
            // its frame looks out of the front, with the origin at the left foot, as OldUptown.Draw wants it
            bool low = dir == "+z" || dir == "-x"; double corner = low ? from : to;
            p.More = new Dictionary<string, object>(p.More); p.More["deep"] = deep; p.More["wide"] = wide;
            KitFrame f = alongX ? At(corner, y, at, turn) : At(at, y, corner, turn);
            p.More["front"] = f;
            string roof; if (!Roofs.TryGetValue(parts[0], out roof)) roof = "";
            if (roof == "mansard") Deck(name + index, f, 0.8, wide - 0.8, tall, tall + 4.6, -9.1 * deep / 16, -1.1 * deep / 16);
            Modules.Add(new WardModule { Name = "House" + parts[0], P = f.O, Yaw = yaw + turn, S = new double[] { stretch, 1, deep / 16 } }); // one model per type, 16 deep
            from = to;
        }
    }

    // The flat top of a drawn mansard: whoever comes there by the hook stands on it and not in it.
    void Deck(string name, KitFrame f, double u0, double u1, double v0, double v1, double w0, double w1)
    {
        KitFrame c = new KitFrame(0, 0, 0, f.U, f.W); c.O = f.Point(new double[] { (u0 + u1) / 2, (v0 + v1) / 2, (w0 + w1) / 2 });
        Pieces.Add(new WardPiece { Kind = "BOX", Name = name + "Deck", F = c, X = (u1 - u0) / 2, Y = (v1 - v0) / 2, Z = (w1 - w0) / 2 });
    }

    // --- decks ------------------------------------------------------------------------------------------------------

    // A level of streets and squares. Rectangles are [kind, x0, x1, z0, z1, options]: "open" ends in the net at y + high,
    // "cover" is under a roof, "solid" is taken by houses that a row puts there, "void" is a hole. "row" puts its houses
    // there itself (options dir and types) and "room" a room one can enter (options dir, door, and those of Room). Later
    // ones win. Every edge towards nothing gets a rail and a net up to the ceiling, except at the portals. Options of an
    // open rectangle: lamps and rings, the studs from one to the next; of the deck: piers, the height at which they end.
    void Deck(string name, double y, double high, object[] rects, Dictionary<string, object> o)
    {
        List<double> xs = new List<double>(), zs = new List<double>();
        List<double[]> r = new List<double[]>(); List<string> kinds = new List<string>(); List<Dictionary<string, object>> opts = new List<Dictionary<string, object>>();
        foreach (object item in rects)
        {
            object[] a = (object[])item; double[] b = { D(a[1]), D(a[2]), D(a[3]), D(a[4]) }; r.Add(b); kinds.Add((string)a[0]); opts.Add(Opts(a)); Furnish((string)a[0], b, y, Opts(a), name + r.Count, null);
            foreach (double v in new double[] { b[0], b[1] }) if (!xs.Contains(v)) xs.Add(v); foreach (double v in new double[] { b[2], b[3] }) if (!zs.Contains(v)) zs.Add(v);
        }
        xs.Sort(); zs.Sort(); int nx = xs.Count - 1, nz = zs.Count - 1;
        int[,] cell = new int[nx, nz];
        for (int i = 0; i < nx; i++) for (int j = 0; j < nz; j++)
            {
                double cx = (xs[i] + xs[i + 1]) / 2, cz = (zs[j] + zs[j + 1]) / 2; cell[i, j] = -1;
                for (int n = 0; n < r.Count; n++) if (cx > r[n][0] && cx < r[n][1] && cz > r[n][2] && cz < r[n][3]) cell[i, j] = n;
            }
        Func<int, int, string> kind = delegate(int i, int j) { return i < 0 || j < 0 || i >= nx || j >= nz || cell[i, j] < 0 ? "void" : kinds[cell[i, j]]; };
        Func<string, bool> walk = delegate(string k) { return k == "open" || k == "cover"; };
        for (int n = 0; n < r.Count; n++) if (kinds[n] == "open") Furnish("street", r[n], y, opts[n], name, delegate(double x, double z)
            {
                for (int i = 0; i < nx; i++) for (int j = 0; j < nz; j++) if (x > xs[i] && x < xs[i + 1] && z > zs[j] && z < zs[j + 1]) return cell[i, j] >= 0 && kinds[cell[i, j]] == "open"; return false;
            });
        // floors by material, ceilings over everything one can walk on
        Merge(nx, nz, delegate(int i, int j) { string k = kind(i, j); return k == "void" || k == "room" ? null : Str(opts[cell[i, j]], "mat", Str(o, "mat", "")) + "|"; }, delegate(string key, int i0, int i1, int j0, int j1)
        {
            Dictionary<string, object> f = new Dictionary<string, object>(); string mat = key.TrimEnd('|'); if (mat != "") f["mat"] = mat;
            Floor(name, xs[i0], xs[i1], y, zs[j0], zs[j1], f);
        });
        Merge(nx, nz, delegate(int i, int j) { return walk(kind(i, j)) ? "net" : null; }, delegate(string key, int i0, int i1, int j0, int j1) { Net(name, xs[i0], xs[i1], y + high, zs[j0], zs[j1]); });
        for (int n = 0; n < r.Count; n++) if (kinds[n] == "cover")
            {
                double tall = Num(opts[n], "high", 10); Cover(name + "Cover" + n, r[n][0], r[n][1], y, tall, r[n][2], r[n][3], opts[n]);
                if (Str(opts[n], "posts", "True") == "True") Posts(name, r[n][0], r[n][1], y, y + tall, r[n][2], r[n][3], 12);
            }
        for (int n = 0; n < r.Count; n++) if (kinds[n] == "room" && Num(opts[n], "high", 12) + 1 < high) Box("BOX", name + "Over" + n, r[n][0], r[n][1], y + Num(opts[n], "high", 12) + 1, y + high + 0.5, r[n][2], r[n][3], Plain("look", "storey")); // the floors above it, up to the net
        if (o.ContainsKey("piers")) for (int n = 0; n < r.Count; n++) if (kinds[n] != "void" && Str(opts[n], "piers", "") != "False" && r[n][1] - r[n][0] > 24 && r[n][3] - r[n][2] > 9)
                for (double px = r[n][0] + 8; px <= r[n][1] - 8; px += Math.Max(16, (r[n][1] - r[n][0] - 16) / Math.Max(1, Math.Round((r[n][1] - r[n][0] - 16) / 40)))) { double pz = (r[n][2] + r[n][3]) / 2, h = Math.Min(5, (r[n][3] - r[n][2]) / 2 - 1); Box("PIER", name + "Pier", px - 5, px + 5, Num(o, "piers", -140), y - Slab, pz - h, pz + h, null); }
        // portals: [name, x, z, direction out, width, height]
        List<object[]> doors = new List<object[]>(); object v2;
        if (o.TryGetValue("portals", out v2)) foreach (object item in (object[])v2)
            {
                object[] a = (object[])item; doors.Add(a); double wide = a.Length > 4 ? D(a[4]) : 8, tall = a.Length > 5 ? D(a[5]) : DoorHeight;
                Portals[(string)a[0]] = new WardPortal { Name = (string)a[0], P = frame.Point(new double[] { D(a[1]), y, D(a[2]) }), Yaw = yaw + Turn((string)a[3]), Wide = wide, High = tall };
            }
        // edges, joined into long runs
        for (int line = 0; line <= nx; line++) for (int side = -1; side <= 1; side += 2) Edge(name, true, xs[line], side, zs, nz, delegate(int j) { return walk(kind(side < 0 ? line : line - 1, j)) && kind(side < 0 ? line - 1 : line, j) == "void"; }, y, high, doors, o);
        for (int line = 0; line <= nz; line++) for (int side = -1; side <= 1; side += 2) Edge(name, false, zs[line], side, xs, nx, delegate(int i) { return walk(kind(i, side < 0 ? line : line - 1)) && kind(i, side < 0 ? line - 1 : line) == "void"; }, y, high, doors, o);
    }

    void Furnish(string kind, double[] b, double y, Dictionary<string, object> o, string name, Func<double, double, bool> free)
    {
        if (kind == "row")
        {
            string dir = Str(o, "dir", "-z"); double at = dir == "+z" ? b[3] : dir == "-z" ? b[2] : dir == "+x" ? b[1] : b[0]; bool alongX = dir[1] == 'z'; double room = alongX ? b[1] - b[0] : b[3] - b[2], used = 0;
            foreach (object type in (object[])o["types"]) used += type is string ? Houses[(string)type][0] * Num(o, "stretch", 1) : D(type); if (Open && !o.ContainsKey("stretch")) { double houses = 0; foreach (object type in (object[])o["types"]) if (type is string) houses += Houses[(string)type][0]; o = new Dictionary<string, object>(o); o["stretch"] = (room - used + houses) / houses; used = room; }
            if (Math.Abs(room - used) > 0.01) throw new InvalidDataException(string.Format(CultureInfo.InvariantCulture, "the row {0} has {1} studs of houses for {2} studs of street", name, used, room));
            Row(name + "Row", dir, at, alongX ? b[0] : b[2], y, alongX ? b[3] - b[2] : b[1] - b[0], (object[])o["types"], o);
        }
        else if (kind == "room") { Dictionary<string, object> r = new Dictionary<string, object>(o); r["door"] = Num(o, "wide", 6); Room(name + "Room", b[0], b[1], y, b[2], b[3], Str(o, "dir", "-z"), Num(o, "door", 0), r); }
        else if (kind == "street")
        {
            bool alongX = b[1] - b[0] >= b[3] - b[2]; double from = alongX ? b[0] : b[2], to = alongX ? b[1] : b[3], mid = alongX ? (b[2] + b[3]) / 2 : (b[0] + b[1]) / 2, side = (alongX ? b[3] - b[2] : b[1] - b[0]) / 2 - 1.8, lamps = Num(o, "lamps", 0), rings = Num(o, "rings", 0);
            if (lamps > 0) for (double a = from + lamps / 2; a < to - 3; a += lamps) { double x = alongX ? a : mid, z = alongX ? mid : a; if (free(x, z)) Run(new object[] { "lamp", x, y, z }); }
            if (rings > 0) { int n = 0; for (double a = from + rings * 0.6; a < to - 3; a += rings, n++) { double s = mid + (n % 2 == 0 ? side : -side), x = alongX ? a : s, z = alongX ? s : a; if (free(x, z)) Ring(x, y, z); } }
        }
    }

    void Edge(string name, bool alongZ, double at, int side, List<double> cuts, int count, Func<int, bool> open, double y, double high, List<object[]> doors, Dictionary<string, object> o)
    {
        int i = 0;
        while (i < count)
        {
            if (!open(i)) { i++; continue; }
            int first = i; while (i < count && open(i)) i++;
            double from = cuts[first], to = cuts[i];
            string dir = (side < 0 ? "-" : "+") + (alongZ ? "x" : "z");
            List<double[]> gaps = new List<double[]>();
            foreach (object[] d in doors)
            {
                double x = D(d[1]), z = D(d[2]), wide = d.Length > 4 ? D(d[4]) : 8, tall = d.Length > 5 ? D(d[5]) : DoorHeight;
                if ((string)d[3] != dir || Math.Abs((alongZ ? x : z) - at) > 0.01) continue;
                double c = alongZ ? z : x; if (c < from || c > to) continue;
                gaps.Add(new double[] { c - wide / 2, c + wide / 2, tall });
            }
            gaps.Sort(delegate(double[] a, double[] b) { return a[0].CompareTo(b[0]); });
            double start = from;
            foreach (double[] g in gaps)
            {
                if (g[0] - start > 0.05) EdgeRun(name, alongZ, at, start, g[0], y, y + high, o);
                if (g[2] < high) { if (alongZ) Curtain("NET", name, at, g[0], at, g[1], y + g[2], y + high, null); else Curtain("NET", name, g[0], at, g[1], at, y + g[2], y + high, null); }
                start = g[1];
            }
            if (to - start > 0.05) EdgeRun(name, alongZ, at, start, to, y, y + high, o);
        }
    }
    void EdgeRun(string name, bool alongZ, double at, double from, double to, double y, double top, Dictionary<string, object> o)
    {
        if (alongZ) Fence(name, at, from, at, to, y, top, o); else Fence(name, from, at, to, at, y, top, o);
    }

    static void Merge(int nx, int nz, Func<int, int, string> key, Action<string, int, int, int, int> give)
    {
        bool[,] done = new bool[nx, nz];
        for (int j = 0; j < nz; j++) for (int i = 0; i < nx; i++)
            {
                string k = key(i, j); if (k == null || done[i, j]) continue;
                int i1 = i; while (i1 < nx && !done[i1, j] && key(i1, j) == k) i1++;
                int j1 = j + 1; bool same = true;
                while (j1 < nz && same) { for (int n = i; n < i1; n++) if (done[n, j1] || key(n, j1) != k) { same = false; break; } if (same) j1++; }
                for (int a = i; a < i1; a++) for (int b = j; b < j1; b++) done[a, b] = true;
                give(k, i, i1, j, j1);
            }
    }

    // --- ways between decks -------------------------------------------------------------------------------------------

    static double[] Out(WardPortal p, double by) { double a = p.Yaw * Math.PI / 180; return new double[] { p.P[0] + Math.Sin(a) * by, p.P[1], p.P[2] + Math.Cos(a) * by }; }

    // A covered way between two portals, level or climbing. It reaches a little into both decks, so that decks of different
    // directions still close. `level` studs at each end stay flat, for whoever stands in the door.
    void Hall(string name, string from, string to, Dictionary<string, object> o)
    {
        WardPortal a, b; if (!Portals.TryGetValue(from, out a)) throw new KeyNotFoundException("no portal " + from); if (!Portals.TryGetValue(to, out b)) throw new KeyNotFoundException("no portal " + to);
        double dx = b.P[0] - a.P[0], dz = b.P[2] - a.P[2], length = Math.Sqrt(dx * dx + dz * dz), climb = b.P[1] - a.P[1];
        KitFrame oldFrame = frame; double oldYaw = yaw;
        yaw = Math.Atan2(dx, dz) * 180 / Math.PI; frame = KitFrame.Facing(a.P[0], a.P[1], a.P[2], yaw, false); // z runs along the way
        double half = Math.Min(a.Wide, b.Wide) / 2 + 0.6, high = Num(o, "high", Math.Min(a.High, b.High)), lap = Num(o, "lap", 2.2), flat = climb == 0 ? length : Num(o, "level", 3);
        if (climb != 0 && Math.Abs(climb) / (length - 2 * flat) > 0.72) throw new InvalidDataException(string.Format("{0} is too steep: {1} over {2}", name, climb, length - 2 * flat));
        Dictionary<string, object> look = new Dictionary<string, object>(o); if (!look.ContainsKey("look")) look["look"] = "hall";
        if (climb == 0)
        {
            HallPart(name, half, -lap, length + lap, 0, 0, high, o, look);
            Floor(name, -half - 0.4, half + 0.4, 0, -lap, length + lap, look);
        }
        else
        {
            Floor(name, -half - 0.4, half + 0.4, 0, -lap, flat, look); Floor(name, -half - 0.4, half + 0.4, climb, length - flat, length + lap, look);
            Ramp(name, 0, 0, flat, 0, climb, length - flat, half * 2 + 0.8, o);
            int n = Math.Max(1, (int)Math.Ceiling(Math.Abs(climb) / 3.0)); double run = (length - 2 * flat) / n, rise = climb / n;
            HallPart(name, half, -lap, flat, 0, 0, high, o, look); HallPart(name, half, length - flat, length + lap, climb, climb, high, o, look);
            for (int i = 0; i < n; i++) HallPart(name, half, flat + run * i, flat + run * (i + 1), rise * i, rise * (i + 1), high, o, look);
            for (int i = 0; i <= n + 1; i++) // between two roofs of different height
            {
                double low = i == 0 ? 0 : Math.Max(rise * (i - 1), Math.Min(climb, rise * i)), here = i == 0 ? 0 : i > n ? climb : Math.Max(rise * (i - 1), rise * i), next = i >= n ? climb : Math.Max(rise * i, rise * (i + 1));
                if (i == n + 1) break; double z = flat + run * i, lo = Math.Min(here, next) + high, hi = Math.Max(here, next) + high + Slab;
                if (hi - lo > Slab + 0.05) Box("ROOF", name, -half - 0.4, half + 0.4, lo, hi, z - 0.25, z + 0.25, Plain("look", "riser"));
            }
        }
        frame = oldFrame; yaw = oldYaw;
    }

    void HallPart(string name, double half, double z0, double z1, double ya, double yb, double high, Dictionary<string, object> o, Dictionary<string, object> look)
    {
        double low = Math.Min(ya, yb), top = Math.Max(ya, yb) + high; string side = Str(o, "side", "rail");
        Box("ROOF", name, -half - 0.4, half + 0.4, top, top + Slab, z0, z1, look);
        Box("ZONE", name, -half, half, low - 1, top, z0, z1, null);
        for (int s = -1; s <= 1; s += 2)
        {
            double x = s * (half + 0.2);
            if (side == "wall") Box("WALL", name, x - 0.2, x + 0.2, low - Slab, top, z0, z1, o);
            else if (ya == yb) { Curtain("RAIL", name, x, z0, x, z1, low, low + RailHeight, o); Curtain("NET", name, x, z0, x, z1, low + RailHeight, top, null); }
            else Box("NET", name, x - 0.2, x + 0.2, low - Slab, top, z0, z1, Plain("look", "stairside"));
        }
    }
    static Dictionary<string, object> Plain(string key, object value) { Dictionary<string, object> o = new Dictionary<string, object>(); o[key] = value; return o; }

    // A square stair tower. Every flight climbs `rise` along one side; doors are [flight, side out, portal name], where
    // flight 0 is the ground and flight n the landing after n flights. The corner of a landing is (start + n) % 4, in the
    // order +x+z, -x+z, -x-z, +x-z.
    void Tower(string name, double cx, double cz, double y0, double y1, object[] doors, Dictionary<string, object> o)
    {
        double half = Num(o, "half", 12), lane = Num(o, "lane", 5), rise = Num(o, "rise", 7.5), inner = half - 1, shaft = inner - lane, c = inner - lane / 2; int start = (int)Num(o, "start", 0);
        int flights = (int)Math.Round((y1 - y0) / rise); rise = (y1 - y0) / flights; double head = Num(o, "head", 11), top = y1 + head;
        double x0 = cx - half, x1 = cx + half, z0 = cz - half, z1 = cz + half;
        double[][] corner = { new double[] { cx + c, cz + c }, new double[] { cx - c, cz + c }, new double[] { cx - c, cz - c }, new double[] { cx + c, cz - c } };
        Floor(name, x0, x1, y0, z0, z1, o);
        Box("ZONE", name, x0, x1, y0 - 1, top, z0, z1, null); Box("ROOF", name, x0 - 1.5, x1 + 1.5, top, top + Slab, z0 - 1.5, z1 + 1.5, Plain("look", "tower"));
        Box("WALL", name + "Shaft", cx - shaft, cx + shaft, y0, y1 - 1, cz - shaft, cz + shaft, Plain("look", "shaft"));
        // the walls, open at the doors
        foreach (string dir in new string[] { "+x", "-x", "+z", "-z" })
        {
            List<double[]> gaps = new List<double[]>();
            foreach (object item in doors)
            {
                object[] a = (object[])item; if ((string)a[1] != dir) continue;
                int n = (int)D(a[0]); double[] p = corner[(start + n) % 4]; double y = y0 + rise * n, along = dir[1] == 'x' ? p[1] : p[0], wide = lane - 0.4; if (a.Length > 3) wide = D(a[3]); if (a.Length > 4) { along = D(a[4]); p = new double[] { along, along }; }
                gaps.Add(new double[] { y, along - wide / 2, along + wide / 2 });
                double sign = dir[0] == '+' ? 1 : -1, px = dir[1] == 'x' ? cx + sign * half : p[0], pz = dir[1] == 'x' ? p[1] : cz + sign * half;
                if (n > 0) { if (dir[1] == 'x') Floor(name + "Sill", px - sign, px, y, along - wide / 2, along + wide / 2, o); else Floor(name + "Sill", along - wide / 2, along + wide / 2, y, pz - sign, pz, o); }
                Portals[(string)a[2]] = new WardPortal { Name = (string)a[2], P = frame.Point(new double[] { px, y, pz }), Yaw = yaw + Turn(dir), Wide = wide, High = DoorHeight };
            }
            gaps.Sort(delegate(double[] a, double[] b) { return a[0].CompareTo(b[0]); });
            double at = y0; double lo = dir[1] == 'x' ? z0 : x0, hi = dir[1] == 'x' ? z1 : x1;
            foreach (double[] g in gaps)
            {
                if (g[0] - at > 0.05) TowerWall(name, dir, cx, cz, half, lo, hi, at, g[0], o);
                TowerWall(name, dir, cx, cz, half, lo, g[1], g[0], g[0] + DoorHeight, o); TowerWall(name, dir, cx, cz, half, g[2], hi, g[0], g[0] + DoorHeight, o);
                at = g[0] + DoorHeight;
            }
            TowerWall(name, dir, cx, cz, half, lo, hi, at, top, o);
        }
        for (int n = 0; n < flights; n++)
        {
            double[] from = corner[(start + n) % 4], to = corner[(start + n + 1) % 4]; double dx = Math.Sign(to[0] - from[0]), dz = Math.Sign(to[1] - from[1]), a = y0 + rise * n, b = a + rise;
            Ramp(name + "Stair", from[0] + dx * lane / 2, a, from[1] + dz * lane / 2, to[0] - dx * lane / 2, b, to[1] - dz * lane / 2, lane, o);
            if (n < flights - 1) Floor(name + "Landing", to[0] - lane / 2, to[0] + lane / 2, b, to[1] - lane / 2, to[1] + lane / 2, o);
        }
        // the room at the top: a floor everywhere but over the last flight, with a rail along that hole
        {
            double[] from = corner[(start + flights - 1) % 4], to = corner[(start + flights) % 4]; bool alongX = Math.Abs(to[0] - from[0]) > 1; double t = lane / 2;
            double hx0 = alongX ? Math.Min(from[0], to[0]) + (to[0] > from[0] ? -t : t) : from[0] - t, hx1 = alongX ? Math.Max(from[0], to[0]) + (to[0] > from[0] ? -t : t) : from[0] + t, hz0 = alongX ? from[1] - t : Math.Min(from[1], to[1]) + (to[1] > from[1] ? -t : t), hz1 = alongX ? from[1] + t : Math.Max(from[1], to[1]) + (to[1] > from[1] ? -t : t);
            const double head2 = 1.8; // the flight before the last one also needs room for a head: the hole is wider than the lane
            if (alongX)
            {
                if (from[1] > cz) hz0 -= head2; else hz1 += head2;
                if (hz0 - (cz - inner) > 0.05) Floor(name + "Top", cx - inner, cx + inner, y1, cz - inner, hz0, o); if (cz + inner - hz1 > 0.05) Floor(name + "Top", cx - inner, cx + inner, y1, hz1, cz + inner, o);
                if (to[0] > from[0]) Floor(name + "Top", hx1, cx + inner, y1, hz0, hz1, o); else Floor(name + "Top", cx - inner, hx0, y1, hz0, hz1, o); double w = from[1] > cz ? hz0 : hz1; Curtain("RAIL", name, hx0, w, hx1, w, y1, y1 + RailHeight, null);
            }
            else
            {
                if (from[0] > cx) hx0 -= head2; else hx1 += head2;
                if (hx0 - (cx - inner) > 0.05) Floor(name + "Top", cx - inner, hx0, y1, cz - inner, cz + inner, o); if (cx + inner - hx1 > 0.05) Floor(name + "Top", hx1, cx + inner, y1, cz - inner, cz + inner, o);
                if (to[1] > from[1]) Floor(name + "Top", hx0, hx1, y1, hz1, cz + inner, o); else Floor(name + "Top", hx0, hx1, y1, cz - inner, hz0, o); double w = from[0] > cx ? hx0 : hx1; Curtain("RAIL", name, w, hz0, w, hz1, y1, y1 + RailHeight, null);
            }
        }
        serial++;
    }
    void TowerWall(string name, string dir, double cx, double cz, double half, double lo, double hi, double y0, double y1, Dictionary<string, object> o)
    {
        if (hi - lo < 0.05 || y1 - y0 < 0.05) return; double s = dir[0] == '+' ? 1 : -1; Dictionary<string, object> w = new Dictionary<string, object>(o); w["look"] = "tower"; w["out"] = dir;
        if (dir[1] == 'x') Box("WALL", name, cx + s * half, cx + s * (half - 1), y0, y1, lo, hi, w); else Box("WALL", name, lo, hi, y0, y1, cz + s * half, cz + s * (half - 1), w);
    }

    // An open column with a net below, a net above and nets around: one falls or rises through it. Doors are holes in the
    // sides: [side, from, to, y0, y1]. Rings stand inside the doors.
    void Drop(string name, double x0, double x1, double y0, double y1, double z0, double z1, object[] doors, Dictionary<string, object> o)
    {
        Net(name, x0, x1, y1, z0, z1); if (!Yes(o, "ground")) Box("NET", name, x0, x1, y0 - NetThick, y0, z0, z1, null);
        foreach (string dir in new string[] { "+x", "-x", "+z", "-z" })
        {
            bool alongZ = dir[1] == 'x'; double at = dir == "+x" ? x1 : dir == "-x" ? x0 : dir == "+z" ? z1 : z0, lo = alongZ ? z0 : x0, hi = alongZ ? z1 : x1;
            List<double[]> gaps = new List<double[]>(); foreach (object item in doors) { object[] a = (object[])item; if ((string)a[0] == dir) gaps.Add(new double[] { D(a[1]), D(a[2]), D(a[3]), D(a[4]) }); }
            // cut the side into rows between the heights at which a door starts or ends
            List<double> ys = new List<double>(); ys.Add(y0 - NetThick); ys.Add(y1 + NetThick); foreach (double[] g in gaps) { if (!ys.Contains(g[2])) ys.Add(g[2]); if (!ys.Contains(g[3])) ys.Add(g[3]); } ys.Sort();
            for (int i = 0; i + 1 < ys.Count; i++)
            {
                double mid = (ys[i] + ys[i + 1]) / 2, from = lo; List<double[]> here = gaps.FindAll(delegate(double[] g) { return mid > g[2] && mid < g[3]; }); here.Sort(delegate(double[] a, double[] b) { return a[0].CompareTo(b[0]); });
                foreach (double[] g in here) { if (g[0] - from > 0.05) DropSide(name, alongZ, at, from, g[0], ys[i], ys[i + 1]); from = g[1]; }
                if (hi - from > 0.05) DropSide(name, alongZ, at, from, hi, ys[i], ys[i + 1]);
            }
        }
    }
    void DropSide(string name, bool alongZ, double at, double from, double to, double y0, double y1) { if (alongZ) Curtain("NET", name, at, from, at, to, y0, y1, null); else Curtain("NET", name, from, at, to, at, y0, y1, null); }

    // A room behind a house front that one can enter: walls, a floor, a ceiling, a counter and shelves.
    void Room(string name, double x0, double x1, double y, double z0, double z1, string dir, double door, Dictionary<string, object> o)
    {
        double high = Num(o, "high", 12), wide = Num(o, "door", 6), t = 0.8; bool alongX = dir[1] == 'z'; Dictionary<string, object> w = new Dictionary<string, object>(o); w["look"] = "room";
        Floor(name, x0, x1, y, z0, z1, Plain("mat", Str(o, "floor", "WoodDark"))); Cover(name, x0, x1, y, high, z0, z1, Plain("look", "room"));
        foreach (string side in new string[] { "+x", "-x", "+z", "-z" })
        {
            bool ends = side[1] == 'x'; double at = side == "+x" ? x1 : side == "-x" ? x0 : side == "+z" ? z1 : z0, into = side[0] == '+' ? -t : t;
            Action<double, double, double, double> wall = delegate(double a, double b, double v0, double v1) { if (b - a < 0.05) return; if (ends) Box("WALL", name, at, at + into, v0, v1, a, b, w); else Box("WALL", name, a, b, v0, v1, at, at + into, w); };
            double lo = ends ? z0 : x0, hi = ends ? z1 : x1;
            if (side != dir) { Dictionary<string, object> kept = w; w = new Dictionary<string, object>(o); w["look"] = "room"; w["out"] = side; wall(lo, hi, y, y + high); w = kept; continue; } if (o.ContainsKey("front")) { w = new Dictionary<string, object>(w); w["face"] = dir; }
            wall(lo, door - wide / 2, y, y + high); wall(door + wide / 2, hi, y, y + high); wall(door - wide / 2, door + wide / 2, y + 8.6, y + high);
        }
    }

    // --- commands -----------------------------------------------------------------------------------------------------

    void Run(object[] a)
    {
        string c = (string)a[0]; Dictionary<string, object> o = Opts(a);
        switch (c)
        {
            case "floor": Floor((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), o); break;
            case "cover": Cover((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); break;
            case "roof": Box("ROOF", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[4]) + Slab, D(a[5]), D(a[6]), o); break;
            case "zone": Box("ZONE", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), null); break;
            case "net": Net((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6])); break;
            case "curtain": Curtain("NET", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); break;
            case "rail": Curtain("RAIL", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[6]) + RailHeight, o); break;
            case "fence": Fence((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); break;
            case "wall": Box("WALL", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); break;
            case "box": Box("BOX", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); break;
            case "ramp": Ramp((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), D(a[8]), o); break;
            case "pier": Box("PIER", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); break;
            case "row": Row((string)a[1], (string)a[2], D(a[3]), D(a[4]), D(a[5]), D(a[6]), (object[])a[7], o); break;
            case "deck": Deck((string)a[1], D(a[2]), D(a[3]), (object[])a[4], o); break;
            case "portal": Portals[(string)a[1]] = new WardPortal { Name = (string)a[1], P = frame.Point(new double[] { D(a[2]), D(a[3]), D(a[4]) }), Yaw = yaw + Turn((string)a[5]), Wide = D(a[6]), High = D(a[7]) }; break;
            case "hall": Hall((string)a[1], (string)a[2], (string)a[3], o); break;
            case "tower": Tower((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), (object[])a[6], o); break;
            case "drop": Drop((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), (object[])a[8], o); break;
            case "room": Room((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), (string)a[7], D(a[8]), o); break;
            case "prop": Module((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), o); break;
            case "live": Module((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), o); Modules[Modules.Count - 1].Live = true; { WardPoint p = Point("LIVE", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), o); p.Look = Modules[Modules.Count - 1].Name; } break;
            // a model that is drawn here only when the game puts one somewhere (FieldArt.luau)
            case "bring": Module((string)a[1], 0, 0, 0, 0, null); Modules[Modules.Count - 1].Live = true; Modules[Modules.Count - 1].Name = (string)a[1]; break;
            // a place of the work in the field: found by its id, never by what stands there (Spots.luau)
            case "spot": Point("SPOT", (string)a[1], D(a[2]), D(a[3]), D(a[4]), a.Length > 5 && !(a[5] is Dictionary<string, object>) ? D(a[5]) : 0, null); break;
            // solid only for couriers of the other side: `side` may pass (server/Border.luau)
            case "border": { WardPiece p = Box("BORDER", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), null); Pieces.Remove(p); Borders.Add(p); break; }
            case "ring": Ring(D(a[1]), D(a[2]), D(a[3])); break;
            case "anchor": Point("ANCHOR", (string)a[1], D(a[2]), D(a[3]), D(a[4]), 0, o); break;
            case "checkpoint": { WardPoint p = Point("CHECKPOINT", (string)a[1], D(a[2]), D(a[3]), D(a[4]), 0, o); p.S = new double[] { D(a[5]), 0.2, D(a[6]) }; break; }
            case "terminal": Point("TERMINAL", (string)a[1], D(a[2]), D(a[3]), D(a[4]), 0, o); break;
            case "person": { WardPoint p = Point("PERSON", (string)a[1], D(a[3]), D(a[4]), D(a[5]), D(a[6]), o); p.Look = (string)a[2]; break; }
            case "asset": { WardPoint p = Point("ASSET", (string)a[1], D(a[3]), D(a[4]), D(a[5]), D(a[6]), o); p.Look = (string)a[2]; break; }
            case "sign": { WardPoint p = Point("SIGN", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), o); p.S = o != null && o.ContainsKey("style") && (string)o["style"] == "floor" ? new double[] { D(a[7]), 0.06, D(a[6]) } : new double[] { D(a[6]), D(a[7]), 0.14 }; break; }
            case "lamp": Module("LampPost", D(a[1]), D(a[2]), D(a[3]), a.Length > 4 && !(a[4] is Dictionary<string, object>) ? D(a[4]) : 0, null); Box("BOX", "Lamp", D(a[1]) - 0.3, D(a[1]) + 0.3, D(a[2]), D(a[2]) + 9, D(a[3]) - 0.3, D(a[3]) + 0.3, null); { WardPoint p = Point("LIGHT", "Light", D(a[1]), D(a[2]) + 8, D(a[3]), 0, null); p.S = new double[] { 26, 0.9 }; } break;
            case "lantern": Module("Lantern", D(a[1]), D(a[2]), D(a[3]), 0, null); { WardPoint p = Point("LIGHT", "Light", D(a[1]), D(a[2]) - 2, D(a[3]), 0, null); p.S = new double[] { 22, 0.9 }; } break;
            case "posts": Posts((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), D(a[8])); break;
            case "light": { WardPoint p = Point("LIGHT", "Light", D(a[1]), D(a[2]), D(a[3]), 0, o); p.S = new double[] { D(a[4]), D(a[5]) }; if (o != null && o.ContainsKey("cool")) p.Look = "cool"; break; }
            // rock behind a ward, out of reach: only drawn
            case "cliff": Box("CLIFF", "Cliff", D(a[1]), D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), o); break;
            // where a courier of this side stands up: id, x, y, z, yaw
            case "spawn": { WardPoint p = Point("CHECKPOINT", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), o); p.S = new double[] { 8, 0.2, 8 }; p.Look = "spawn"; break; }
            case "vent": { WardPoint p = Point("VENT", "Vent", D(a[1]), D(a[2]), D(a[3]), 0, o); p.S = new double[] { D(a[4]) }; break; }
            // a way through the open air that is quicker in one phase: phase, [from], [to]
            case "shortcut": { double[] q = Row(a[2]); WardPoint p = Point("SHORTCUT", "", q[0], q[1], q[2], 0, null); p.Look = (string)a[1]; p.S = frame.Point(Row(a[3])); break; }
            case "bounds": { WardPiece p = Box("BOUNDS", "Bounds", D(a[1]), D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), null); Pieces.Remove(p); Bounds.Add(p); break; }
            // gate: id, from ward, to ward, [point on this side], [point on the other], [x0, x1, y0, y1, z0, z1] of the way between them
            case "gate":
                {
                    double[] b = Row(a[6]); WardPiece box = Box("GATE", (string)a[1], b[0], b[1], b[2], b[3], b[4], b[5], null); Pieces.Remove(box);
                    Gates.Add(new WardGate { Id = (string)a[1], From = (string)a[2], To = (string)a[3], A = frame.Point(Row(a[4])), B = frame.Point(Row(a[5])), Box = box, License = Str(o, "license", null), Leap = Yes(o, "leap") }); break;
                }
            default: if (!RunOpen(c, a, o)) throw new InvalidDataException("unknown command " + c); break;
        }
    }

    // --- output -------------------------------------------------------------------------------------------------------

    static string N(double v) { v = Math.Round(v, 4); if (v == 0) v = 0; return v.ToString("0.####", CultureInfo.InvariantCulture); }
    static string List(params double[] v) { string[] s = new string[v.Length]; for (int i = 0; i < v.Length; i++) s[i] = N(v[i]); return "[" + string.Join(",", s) + "]"; }
    static string Q(string s) { return "\"" + s.Replace("\\", "\\\\").Replace("\"", "\\\"") + "\""; }
    // What is solid within some studs of a point, for the one who writes the plan.
    public List<string> Around(double x, double y, double z, double studs)
    {
        List<string> list = new List<string>();
        foreach (WardPiece p in Pieces)
        {
            if (!p.Solid && p.Kind != "ZONE") continue; double[] q = p.Local(new double[] { x, y, z }); if (Math.Abs(q[0]) > p.X + studs || Math.Abs(q[1]) > p.Y + studs || Math.Abs(q[2]) > p.Z + studs) continue; double[] r = p.Reach(0);
            list.Add("  " + p.Kind + " " + p.Name + " x " + N(p.F.O[0] - r[0]) + ".." + N(p.F.O[0] + r[0]) + " y " + N(p.F.O[1] - r[1]) + ".." + N(p.F.O[1] + r[1]) + " z " + N(p.F.O[2] - r[2]) + ".." + N(p.F.O[2] + r[2]));
        }
        return list;
    }
    static string CFrameOf(KitFrame f) { string[] s = new string[12]; for (int r = 0; r < 3; r++) { s[r] = N(f.O[r]); s[3 + r * 3] = R(f.R[r]); s[4 + r * 3] = R(f.U[r]); s[5 + r * 3] = R(f.W[r]); } return "[" + string.Join(",", s) + "]"; }
    static string R(double v) { v = Math.Round(v, 6); if (v == 0) v = 0; return v.ToString("0.######", CultureInfo.InvariantCulture); }

    static void Part(StringBuilder s, string name, KitFrame f, double[] size, string rest, string attributes, string children) { Part(s, name, f, size, rest, attributes, children, "Part"); }
    static void Part(StringBuilder s, string name, KitFrame f, double[] size, string rest, string attributes, string children, string className)
    {
        if (s.Length > 0 && s[s.Length - 1] != '[') s.Append(",\n");
        s.Append("{\"name\":").Append(Q(name)).Append(",\"className\":\"").Append(className).Append("\",\"properties\":{\"Anchored\":true,\"TopSurface\":\"Smooth\",\"BottomSurface\":\"Smooth\",\"CFrame\":").Append(CFrameOf(f)).Append(",\"Size\":").Append(List(size)).Append(rest).Append("}");
        if (attributes != null) s.Append(",\"attributes\":{").Append(attributes).Append("}");
        if (children != null) s.Append(",\"children\":[").Append(children).Append("]");
        s.Append("}");
    }

    const string Ghost = ",\"CanCollide\":false,\"CanQuery\":false,\"CanTouch\":false,\"CastShadow\":false,\"Transparency\":1,\"Color\":[1,1,1],\"Material\":\"SmoothPlastic\"";
    const string Plate = ",\"CanCollide\":false,\"CanQuery\":false,\"CanTouch\":false,\"CastShadow\":false,\"Color\":[0.1216,0.3725,0.3882],\"Material\":\"SmoothPlastic\"";
    const string PlateBelow = ",\"CanCollide\":false,\"CanQuery\":false,\"CanTouch\":false,\"CastShadow\":false,\"Color\":[0.1804,0.1255,0.1255],\"Material\":\"SmoothPlastic\"";
    const string SolidLook = ",\"CastShadow\":false,\"Transparency\":1,\"Color\":[1,1,1],\"Material\":\"SmoothPlastic\"";

    static double[] Twice(WardPiece p) { return new double[] { p.X * 2, p.Y * 2, p.Z * 2 }; }

    // The barrel of a drawn canopy is higher than its flat box: who stands on it stands on the glass and not in it.
    double Crown(WardPiece p)
    {
        if (!Open || p.Kind != "ROOF" || p.Look == "riser" || p.Look == "room" || p.Look == "tower" || p.Look == "arcade") return 0;
        return Math.Max(0, Math.Min(2.1, Math.Min(p.X, p.Z) * 0.34) * 0.75 - 0.53);
    }

    // What the Gravity Hook takes in every ward: the top edge of houses, roofs, decks and thick walls, and of boxes as big as
    // a shed; not flower pots, steps and rails. Whether there is room to land is asked in the game (HookWorld).
    static bool Hookable(WardPiece p)
    {
        if (Math.Abs(p.F.U[1]) < 0.9995 || Math.Min(p.X, p.Z) < 1.25 || p.Look == "riser" || p.More.ContainsKey("shape")) return false; // half sizes
        return p.Kind == "HOUSE" || p.Kind == "ROOF" || p.Kind == "FLOOR" || p.Kind == "WALL" || p.Kind == "BOX" && (p.Y >= 2 || p.Name == "HookTop") && Math.Min(p.X, p.Z) >= 2;
    }

    // What a step sounds like here (Footsteps): wood, metal or grass; stone needs no word.
    string WalkOf(WardPiece p)
    {
        if (p.Kind != "FLOOR" && p.Kind != "RAMP" && p.Kind != "ROOF" && p.Kind != "NET" && p.Kind != "BOX") return null;
        if (p.Look == "lawn") return "GRASS"; if (p.Kind == "NET") return "METAL"; if (p.Kind == "RAMP" && p.More.ContainsKey("stairs")) return null; // those are cut stone
        string mat = p.Material ?? ""; if (mat == "") { if (p.Kind == "ROOF") return "METAL"; if (p.Kind == "BOX") return null; mat = OldUptown.FloorOf(StyleName); }
        if (mat.Contains("Wood") || mat.Contains("Deck")) return "WOOD"; if (mat.Contains("Iron") || mat.Contains("Sheet") || mat.Contains("Metal") || mat.Contains("Net") || mat.Contains("Rust")) return "METAL"; return null;
    }

    // The folder of the ward: solid boxes, people, signs, terminals, lamps and vents.
    public string WorldJson()
    {
        StringBuilder solid = new StringBuilder(), signs = new StringBuilder(), terminals = new StringBuilder(), lights = new StringBuilder(), vents = new StringBuilder(), folders = new StringBuilder();
        foreach (WardPiece p in Pieces)
        {
            if (!p.Solid) continue;
            bool wall = (p.Kind == "HOUSE" || p.Kind == "WALL" || p.Kind == "BOX") && p.Y >= 3.5 && Math.Max(p.X, p.Z) >= 2 && Math.Min(p.X, p.Z) > 0.35 || p.Kind == "ROOF" && p.Look != "riser"
                || p.Kind == "RAMP" || p.Kind == "FLOOR" // going down a stair, the camera would end up under it
                || (p.Kind == "BOX" || p.Kind == "HOUSE") && Math.Min(p.X, p.Z) >= 3; // decks, galleries and terraces: looking up from them, it would sink into their floor
            string stop = wall ? "\"UptownWall\"" : p.Kind == "BOX" && (p.Look == "pillar" || p.Name == "Column") ? "\"UptownPillar\"" : ""; // CameraWalls
            string tags = stop + (Hookable(p) ? (stop != "" ? "," : "") + "\"GravityHook\"" : "");
            KitFrame at = p.F; double[] size = Twice(p); double crown = Crown(p); if (crown > 0) { at = new KitFrame(0, 0, 0, p.F.U, p.F.W); at.O = p.F.Point(new double[] { 0, crown / 2, 0 }); size[1] += crown; }
            string walk = WalkOf(p); Part(solid, p.Kind, at, size, SolidLook + (p.More.ContainsKey("shape") ? ",\"Shape\":" + Q((string)p.More["shape"]) : "") + (tags != "" ? ",\"Tags\":[" + tags + "]" : ""), walk == null ? null : "\"Walk\":" + Q(walk), null);
        }
        int heard = 0; // where water runs and where a mill turns, for the ears
        foreach (WardModule m in Modules)
        {
            string kind = m.Name == "GrandFountain" || m.Name == "Fountain" ? "WATER" : m.Name == "WindmillSmall" ? "MILL" : null; if (kind == null) continue;
            Part(folders, "Sound" + (++heard), KitFrame.Facing(m.P[0], m.P[1] + (kind == "MILL" ? 9 * m.S[1] : 3), m.P[2], 0, false), new double[] { 0.2, 0.2, 0.2 }, Ghost + ",\"Tags\":[\"SoundSpot\"]", "\"Kind\":" + Q(kind), null);
        }
        foreach (WardPiece p in Pieces) if (p.Kind == "DRAW" && p.Look == "fall") Part(folders, "Sound" + (++heard), KitFrame.Facing(p.F.O[0], p.F.O[1] - p.Y + 4, p.F.O[2], 0, false), new double[] { 0.2, 0.2, 0.2 }, Ghost + ",\"Tags\":[\"SoundSpot\"]", "\"Kind\":\"WATER\"", null);
        foreach (WardPoint p in Points)
        {
            KitFrame f = KitFrame.Facing(p.P[0], p.P[1], p.P[2], p.Yaw, false); double[] dot = { 0.2, 0.2, 0.2 };
            if (p.Kind == "SIGN") Part(signs, "Sign", f, p.S, (Below ? PlateBelow : Plate) + (p.More.ContainsKey("style") ? ",\"Transparency\":1" : "") + ",\"Tags\":[\"UptownSign\"]", "\"TextKey\":" + Q(p.Id) + (p.More.ContainsKey("style") ? ",\"Style\":" + Q((string)p.More["style"]) : ""), null); // with a style it writes on a board that is already drawn
            else if (p.Kind == "TERMINAL") Part(terminals, p.Id, f, new double[] { 1, 0.2, 1 }, Ghost + ",\"Tags\":[\"DeliveryTerminal\"]", "\"Id\":" + Q(p.Id), null);
            else if (p.Kind == "SPOT") Part(terminals, p.Id, f, dot, Ghost + ",\"Tags\":[\"FieldSpot\"]", "\"Id\":" + Q(p.Id), null);
            else if (p.Kind == "FOLK") Part(folders, p.Id, f, dot, Ghost + ",\"Tags\":[\"FolkSpot\"]", "\"Act\":" + Q(p.Look) + ",\"Trade\":" + N(p.S[0]) + ",\"Ward\":" + Q(Id), null);
            else if (p.Kind == "LIVE") Part(folders, p.Id, f, dot, Ghost + ",\"Tags\":[\"LiveProp\"]", "\"Model\":" + Q(p.Look) + ",\"Ward\":" + Q(Id), null);
            else if (p.Kind == "VENT") Part(vents, "Vent", f, dot, Ghost + ",\"Tags\":[\"UptownVent\"]", "\"Scale\":" + N(p.S[0]), null);
            else if (p.Kind == "LIGHT") Part(lights, "Light", f, dot, Ghost, null, "{\"name\":\"PointLight\",\"className\":\"PointLight\",\"properties\":{\"Color\":" + (p.Look == "cool" ? "[0.45,1,0.95]" : "[1,0.84,0.62]") + ",\"Range\":" + N(p.S[0]) + ",\"Brightness\":" + N(Math.Round(p.S[1] * DayLamp, 2)) + ",\"Shadows\":false}}");
            else if (p.Kind == "PERSON" || p.Kind == "ASSET")
            {
                StringBuilder parts = new StringBuilder(); string attributes = "\"Asset\":" + Q(p.Look) + ",\"Ward\":" + Q(Id); object v; List<string> tags = new List<string>(); tags.Add("UptownArtOrigin");
                if (p.More.TryGetValue("groups", out v)) { List<string> g = new List<string>(); foreach (object item in (object[])v) g.Add((string)item); attributes += ",\"Groups\":" + Q(string.Join(",", g.ToArray())); }
                if (p.More.TryGetValue("scale", out v)) attributes += ",\"Scale\":" + N(D(v));
                if (p.Kind == "PERSON") tags.Add("UptownFolk"); if (p.More.TryGetValue("tag", out v)) tags.Add((string)v);
                Part(parts, "Origin", f, dot, Ghost + ",\"Tags\":[\"" + string.Join("\",\"", tags.ToArray()) + "\"]", attributes, null);
                if (p.Kind == "PERSON") { double[] c = f.Point(new double[] { 0, 2.5, 0 }); Part(parts, "Collider", KitFrame.Facing(c[0], c[1], c[2], p.Yaw, false), new double[] { 2, 5, 1.4 }, SolidLook, null, null); }
                if (p.More.TryGetValue("display", out v)) { double[] b = Row(v), c = f.Point(b); Part(parts, "Display", KitFrame.Facing(c[0], c[1], c[2], p.Yaw, false), new double[] { b[3], b[4], b[5] }, ",\"CanCollide\":false,\"CanQuery\":false,\"CanTouch\":false,\"CastShadow\":false,\"Color\":[0.1137,0.1255,0.1451],\"Material\":\"SmoothPlastic\",\"Tags\":[\"GravityBoard\"]", null, null); }
                folders.Append(",\n").Append(FolderOf(p.Id, parts));
            }
        }
        return "{\"name\":" + Q(Id) + ",\"className\":\"Folder\",\"children\":[" + FolderOf("Solid", solid) + ",\n" + FolderOf("Signs", signs) + ",\n" + FolderOf("Terminals", terminals) + ",\n" + FolderOf("Lights", lights) + ",\n" + FolderOf("Vents", vents) + (folders.Length > 0 && folders[0] != ',' ? ",\n" : "") + folders + "]}";
    }
    static string FolderOf(string name, StringBuilder children) { return "{\"name\":" + Q(name) + ",\"className\":\"Folder\",\"children\":[" + children + "]}"; }

    // What the rules find by tag: stable zones, checkpoints and anchors.
    public string RulesJson()
    {
        StringBuilder s = new StringBuilder(); int n = 0;
        foreach (WardPiece p in Pieces) if (p.Kind == "ZONE") { n++; string id = "SZ_" + Id + "_" + n; Part(s, id, p.F, Twice(p), Ghost + ",\"Tags\":[\"StableZone\"]", "\"Id\":" + Q(id), null); }
        foreach (WardPiece p in Borders) Part(s, "Border", p.F, Twice(p), ",\"CanQuery\":false,\"CanTouch\":false,\"CastShadow\":false,\"Transparency\":1,\"Tags\":[\"SideBorder\"]", "\"Side\":" + Q(p.Name), null);
        foreach (WardPoint p in Points)
        {
            KitFrame f = KitFrame.Facing(p.P[0], p.P[1], p.P[2], p.Yaw, false);
            if (p.Look == "spawn") Part(s, p.Id, f, p.S, ",\"CastShadow\":false,\"Transparency\":1,\"Color\":[1,1,1],\"Material\":\"SmoothPlastic\",\"Duration\":0,\"Neutral\":true,\"Enabled\":true,\"Tags\":[\"GravityCheckpoint\"]", "\"Id\":" + Q(p.Id) + ",\"Reach\":20", null, "SpawnLocation");
            else if (p.Kind == "CHECKPOINT") Part(s, p.Id, f, p.S, ",\"CastShadow\":false,\"Transparency\":1,\"Color\":[0.796,0.718,0.584],\"Material\":\"Limestone\",\"Tags\":[\"GravityCheckpoint\"]", "\"Id\":" + Q(p.Id) + ",\"Reach\":" + (p.More.ContainsKey("reach") ? D(p.More["reach"]) : 20), null);
            else if (p.Kind == "ANCHOR") Part(s, p.Id, f, new double[] { 2, 2, 2 }, ",\"CastShadow\":false,\"Transparency\":1,\"Color\":[0.816,0.541,0.271],\"Material\":\"Metal\",\"Shape\":\"Ball\",\"Tags\":[\"GravityAnchor\"]", "\"Id\":" + Q(p.Id), null);
        }
        return "{\"name\":" + Q(Id) + ",\"className\":\"Folder\",\"children\":[" + s + "]}";
    }

    // --- the atlas, as Luau ---------------------------------------------------------------------------------------------

    static string Vec(double[] p) { return "Vector3.new(" + N(p[0]) + ", " + N(p[1]) + ", " + N(p[2]) + ")"; }
    static string Zone(WardPiece p) { string[] s = CFrameOf(p.F).Trim('[', ']').Split(','); return "{ cframe = CFrame.new(" + string.Join(", ", s) + "), size = " + Vec(Twice(p)) + " }"; }
    public string AtlasLuau(string streets)
    {
        StringBuilder s = new StringBuilder(); s.Append("\t").Append(Id).Append(" = {\n\t\tlimits = {\n"); foreach (WardPiece b in Bounds) s.Append("\t\t\t").Append(Zone(b)).Append(",\n"); s.Append("\t\t},\n\t\tgates = {\n");
        foreach (WardGate g in Gates) s.Append("\t\t\t{ id = ").Append(Q(g.Id)).Append(", from = ").Append(Q(g.From)).Append(", to = ").Append(Q(g.To)).Append(", a = ").Append(Vec(g.A)).Append(", b = ").Append(Vec(g.B)).Append(", way = ").Append(Zone(g.Box)).Append(g.License != null ? ", license = " + Q(g.License) : "").Append(g.Leap ? ", leap = true" : "").Append(" },\n");
        s.Append("\t\t},\n\t\tshortcuts = {\n"); foreach (WardPoint p in Points) if (p.Kind == "SHORTCUT") s.Append("\t\t\t{ phase = ").Append(Q(p.Look)).Append(", a = ").Append(Vec(p.P)).Append(", b = ").Append(Vec(p.S)).Append(" },\n");
        return s.Append("\t\t},\n").Append(streets).Append("\t},\n").ToString();
    }

    // A tree is drawn by its simple shape beyond the reach of small things: a hill keeps its wood however far one looks.
    public static string FarOf(string name) { return (name.StartsWith("Wild") || name.StartsWith("Tree")) && Blend.HasFar(name) || Coarse.HasEnd(name) ? name + "Far" : null; }
    // Everything a piece of the library is also drawn as, with the distance: WardArt.luau looks for these names in the pack.
    public static string[] ShapesOf(string name) { List<string> all = new List<string>(); foreach (string other in new string[] { Coarse.MidOf(name), FarOf(name) }) if (other != null) all.Add(other); return all.ToArray(); }

    // What the client puts together by itself: which piece of the library stands where.
    public string PackJson(Func<string, string> swap)
    {
        List<string> names = new List<string>(), swaps = new List<string>(), tints = new List<string>(); StringBuilder s = new StringBuilder(); double[] low = { 1e9, 1e9, 1e9 }, high = { -1e9, -1e9, -1e9 };
        foreach (WardModule m in Modules)
        {
            int n = names.IndexOf(m.Name); if (n < 0) { n = names.Count; names.Add(m.Name); } if (m.Live) continue; int w = 0; if (m.Swap != "") { w = swaps.IndexOf(m.Swap); if (w < 0) { w = swaps.Count; swaps.Add(m.Swap); } w++; }
            if (s.Length > 0) s.Append(","); s.Append("[").Append(n + 1).Append(",").Append(N(m.P[0])).Append(",").Append(N(m.P[1])).Append(",").Append(N(m.P[2])).Append(",").Append(N(m.Yaw)); int tint = 0; if (m.Tint != "") { tint = tints.IndexOf(m.Tint); if (tint < 0) { tint = tints.Count; tints.Add(m.Tint); } tint++; } bool scaled = m.S[0] != 1 || m.S[1] != 1 || m.S[2] != 1 || m.Roll != 0 || tint > 0;
            if (scaled || w > 0) s.Append(",").Append(w); if (scaled) s.Append(",").Append(N(m.S[0])).Append(",").Append(N(m.S[1])).Append(",").Append(N(m.S[2])); if (m.Roll != 0 || tint > 0) s.Append(",").Append(N(m.Roll)); if (tint > 0) s.Append(",").Append(tint); s.Append("]");
        }
        foreach (WardPiece p in Pieces) { if (!p.Solid) continue; double[] r = p.Reach(0); for (int a = 0; a < 3; a++) { low[a] = Math.Min(low[a], p.F.O[a] - r[a]); high[a] = Math.Max(high[a], p.F.O[a] + r[a]); } }
        foreach (string name in names.ToArray()) names.AddRange(ShapesOf(name));
        List<string> q = new List<string>(); foreach (string name in names) q.Add(Q(name)); List<string> t = new List<string>(); foreach (string name in swaps) t.Add(swap(name)); List<string> c = new List<string>(); foreach (string name in tints) { List<string> both = new List<string>(); foreach (string hex in name.Split('|')) { double[] rgb = Rgb(hex); both.Add("[" + N(rgb[0]) + "," + N(rgb[1]) + "," + N(rgb[2]) + "]"); } c.Add("[" + string.Join(",", both.ToArray()) + "]"); }
        return "{\"ward\":" + Q(Id) + ",\"low\":" + List(low) + ",\"high\":" + List(high) + ",\"modules\":[" + string.Join(",", q.ToArray()) + "],\"swaps\":[" + string.Join(",", t.ToArray()) + "],\"tints\":[" + string.Join(",", c.ToArray()) + "],\"place\":[" + s + "]}";
    }
    public static double[] Rgb(string hex) { return new double[] { Convert.ToInt32(hex.Substring(1, 2), 16), Convert.ToInt32(hex.Substring(3, 2), 16), Convert.ToInt32(hex.Substring(5, 2), 16) }; }
}

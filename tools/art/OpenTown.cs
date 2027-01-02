// OpenTown: the commands of a plan for a ward under the open sky ("open": true, D-ART-03 and D-ART-04). A town of
// terraces, squares, avenues and stairs that stand on rock, instead of decks inside nets:
//   ground   a terrace: [name, y, rects, options]. Rects as in a deck ("open", "cover", "row", "room", "solid", "void"),
//            and "lawn". No net above and none at the edges: whoever is under a cover is safe in both phases, whoever is
//            in the open reads the clock, holds a ring or shoots the hook. Rails and retaining walls find their own
//            places: a rail wherever the ground ends above a drop, a wall below every edge that is not on rock.
//   way      an avenue, a ramp, a bridge or a flight of stairs between two points, with a covered side
//   passage  a box in which no rail may stand
//   islet    a rock of its own (Rock.cs): a pier of a bridge stands on it, or a tree
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;

public partial class WardPlan
{
    public bool Open { get { object v; return Raw != null && Raw.TryGetValue("open", out v) && v is bool && (bool)v; } }

    class Ground { public string Name; public double Y, Yaw; public KitFrame F; public List<double> Xs, Zs; public int[,] Cell; public List<double[]> R; public List<string> Kinds; public List<Dictionary<string, object>> Opts; public Dictionary<string, object> O; }
    readonly List<Ground> grounds = new List<Ground>();
    public readonly List<WardPiece> Passages = new List<WardPiece>();
    public readonly List<double[]> Islets = new List<double[]>(); // x, y of the top, z, radius, depth

    bool RunOpen(string c, object[] a, Dictionary<string, object> o)
    {
        switch (c)
        {
            case "ground": GroundOf((string)a[1], D(a[2]), (object[])a[3], o); return true;
            case "way": Way((string)a[1], Row(a[2]), Row(a[3]), o); return true;
            case "well": Well((string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), (string)a[6], (string)a[7], o); return true;
            case "passage": Passage(D(a[1]), D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6])); return true;
            case "islet": { double[] p = frame.Point(new double[] { D(a[1]), D(a[2]), D(a[3]) }); Islets.Add(new double[] { p[0], p[1], p[2], D(a[4]), D(a[5]) }); return true; }
            // a drawn thing of the shell without a body of its own: kind of look, box
            case "draw": { WardPiece p = Box("DRAW", (string)a[1], D(a[2]), D(a[3]), D(a[4]), D(a[5]), D(a[6]), D(a[7]), o); p.Look = (string)a[1]; return true; }
        }
        return false;
    }

    void Passage(double x0, double x1, double y0, double y1, double z0, double z1) { WardPiece p = Box("PASSAGE", "Passage", x0, x1, y0, y1, z0, z1, null); Pieces.Remove(p); Passages.Add(p); }

    // A gravity well: a shaft of glass and brass hoops between two terraces. One rises in it when the city turns UP, falls in
    // it, or climbs it with the hook: the quick way beside the covered stairs, and the risky one for a fragile box. foot and
    // head: the sides on which its doors are. Options: half (7), floor: true where no terrace is below, up and down: the
    // names of its signs.
    void Well(string name, double cx, double cz, double y0, double y1, string foot, string head, Dictionary<string, object> o)
    {
        double h = Num(o, "half", 7), top = y1 + 11; Func<string, double, double, double[]> door = delegate(string side, double a, double b) { return side[1] == 'x' ? new double[] { cz - h, cz + h } : new double[] { cx - h, cx + h }; };
        double[] d0 = door(foot, 0, 0), d1 = door(head, 0, 0); Drop(name, cx - h, cx + h, y0, top, cz - h, cz + h, new object[] { new object[] { foot, d0[0], d0[1], y0 - 1, y0 + 10 }, new object[] { head, d1[0], d1[1], y1 - 1, top } }, Plain2("ground", true));
        if (Yes(o, "floor")) { Dictionary<string, object> f = new Dictionary<string, object>(); f["rock"] = true; Floor(name + "Foot", cx - h, cx + h, y0, cz - h, cz + h, f); }
        Action<string, double, object, double> dress = delegate(string side, double y, object sign, double s)
        {
            double dx = side == "+x" ? 1 : side == "-x" ? -1 : 0, dz = side == "+z" ? 1 : side == "-z" ? -1 : 0, ux = Math.Abs(dz), uz = Math.Abs(dx); Passage(cx + dx * h - (ux > 0 ? h - 0.6 : 3), cx + dx * h + (ux > 0 ? h - 0.6 : 3), y - 1, y + 10, cz + dz * h - (uz > 0 ? h - 0.6 : 3), cz + dz * h + (uz > 0 ? h - 0.6 : 3));
            foreach (double e in new double[] { -1, 1 }) Ring(cx + dx * (h + 1.1) + ux * e * (h - 1.4), y, cz + dz * (h + 1.1) + uz * e * (h - 1.4)); if (sign != null) Run(new object[] { "sign", sign, cx + dx * (h + 0.7), y + 9.6, cz + dz * (h + 0.7), Turn(side) + 180, 11, 1.2, new Dictionary<string, object>() });
        };
        object v; dress(foot, y0, o.TryGetValue("up", out v) ? v : null, 0); dress(head, y1, o.TryGetValue("down", out v) ? v : null, 0);
        double[] low = { cx + (foot[1] == 'x' ? (foot[0] == '+' ? 1 : -1) * (h - 3) : 0), y0, cz + (foot[1] == 'z' ? (foot[0] == '+' ? 1 : -1) * (h - 3) : 0) }, high = { cx + (head[1] == 'x' ? (head[0] == '+' ? 1 : -1) * (h + 3.5) : 0), y1, cz + (head[1] == 'z' ? (head[0] == '+' ? 1 : -1) * (h + 3.5) : 0) };
        object[] l = { low[0], low[1], low[2] }, t = { high[0], high[1], high[2] }; Run(new object[] { "shortcut", "UP", l, t }); Run(new object[] { "shortcut", "DOWN", t, l });
    }
    static Dictionary<string, object> Plain2(string key, object value) { Dictionary<string, object> d = new Dictionary<string, object>(); d[key] = value; return d; }

    // Halls one can walk into: stable air under their roofs. Name -> the box, from the ground up.
    static readonly Dictionary<string, double[]> Shelters = new Dictionary<string, double[]> { { "GlassDome", new double[] { 38, 14, 38 } }, { "GreatGlasshouse", new double[] { 31, 13, 79 } }, { "RailStation", new double[] { 41, 17, 95 } }, { "Hangar", new double[] { 58, 14, 58 } }, { "Rotunda", new double[] { 19, 13, 19 } } };
    void Shelter(string name, KitFrame f, double turn, double[] s) { double[] b; if (!Open || !Shelters.TryGetValue(name, out b)) return; double[] c = f.Point(new double[] { 0, b[1] * s[1] / 2 - 0.5, 0 }); Pieces.Add(new WardPiece { Kind = "ZONE", Name = name, F = KitFrame.Facing(c[0], c[1], c[2], turn, false), X = b[0] * s[0] / 2, Y = b[1] * s[1] / 2 + 0.5, Z = b[2] * s[2] / 2 }); }

    // The space that belongs to a ward: close around every terrace and way, where somebody walks there, and wide around them:
    // the air one falls, climbs and swings through. Of two wards the closer box wins (Wayfinder.wardAt).
    void FindBounds()
    {
        if (Bounds.Count > 0) return; Action<WardPiece, double, double, double> add = delegate(WardPiece p, double side, double down, double up) { double[] r = p.Reach(0); double lo = p.F.O[1] - r[1] - down, hi = p.F.O[1] + r[1] + up; Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Bounds", F = KitFrame.Facing(p.F.O[0], (lo + hi) / 2, p.F.O[2], 0, false), X = r[0] + side, Y = (hi - lo) / 2, Z = r[2] + side }); };
        List<WardPiece> walked = Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "RAMP" || p.Kind == "FLOOR"; }); foreach (WardPiece p in walked) add(p, 1.5, 2, 13); // here one stands
        foreach (Ground g in grounds) { double x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9; for (int i = 0; i + 1 < g.Xs.Count; i++) for (int j = 0; j + 1 < g.Zs.Count; j++) if (g.Cell[i, j] >= 0) { x0 = Math.Min(x0, g.Xs[i]); x1 = Math.Max(x1, g.Xs[i + 1]); z0 = Math.Min(z0, g.Zs[j]); z1 = Math.Max(z1, g.Zs[j + 1]); } double[] c = g.F.Point(new double[] { (x0 + x1) / 2, g.Y, (z0 + z1) / 2 }); Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Air", F = KitFrame.Facing(c[0], c[1] + 40, c[2], g.Yaw, false), X = (x1 - x0) / 2 + 26, Y = 90, Z = (z1 - z0) / 2 + 26 }); }
        foreach (double[] w in ways) { double lo = Math.Min(w[1], w[4]) - 50, hi = Math.Max(w[1], w[4]) + 120; Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Air", F = KitFrame.Facing((w[0] + w[3]) / 2, (lo + hi) / 2, (w[2] + w[5]) / 2, 0, false), X = Math.Abs(w[0] - w[3]) / 2 + w[6] + 24, Y = (hi - lo) / 2, Z = Math.Abs(w[2] - w[5]) / 2 + w[6] + 24 }); }
    }
    readonly List<double[]> ways = new List<double[]>();

    // --- a terrace --------------------------------------------------------------------------------------------------

    static bool Walked(string k) { return k == "open" || k == "cover" || k == "lawn"; }

    void GroundOf(string name, double y, object[] rects, Dictionary<string, object> o)
    {
        Ground g = new Ground { Name = name, Y = y, Yaw = yaw, F = frame, Xs = new List<double>(), Zs = new List<double>(), R = new List<double[]>(), Kinds = new List<string>(), Opts = new List<Dictionary<string, object>>(), O = o };
        foreach (object item in rects)
        {
            object[] a = (object[])item; double[] b = { Math.Min(D(a[1]), D(a[2])), Math.Max(D(a[1]), D(a[2])), Math.Min(D(a[3]), D(a[4])), Math.Max(D(a[3]), D(a[4])) }; string k = (string)a[0]; Dictionary<string, object> q = Opts(a);
            g.R.Add(b); g.Kinds.Add(k); g.Opts.Add(q);
            if (k == "row") { if (!q.ContainsKey("types")) q = Choose(b, q, name + g.R.Count); Furnish(k, b, y, q, name + g.R.Count, null); }
            int before = Pieces.Count; if (k == "room") Lodge(name + g.R.Count, b, y, q); if (k == "room" && Str(o, "rock", "True") == "True") for (int i = before; i < Pieces.Count; i++) if (Pieces[i].Kind == "FLOOR") Pieces[i].More["rock"] = true; if (Walked(k)) Dress(g, g.R.Count - 1, b, y, q);
            for (int i = 0; i < 2; i++) { if (!g.Xs.Contains(b[i])) g.Xs.Add(b[i]); if (!g.Zs.Contains(b[i + 2])) g.Zs.Add(b[i + 2]); }
        }
        g.Xs.Sort(); g.Zs.Sort(); int nx = g.Xs.Count - 1, nz = g.Zs.Count - 1; g.Cell = new int[nx, nz];
        for (int i = 0; i < nx; i++) for (int j = 0; j < nz; j++)
            {
                double cx = (g.Xs[i] + g.Xs[i + 1]) / 2, cz = (g.Zs[j] + g.Zs[j + 1]) / 2; g.Cell[i, j] = -1;
                for (int n = 0; n < g.R.Count; n++) if (cx > g.R[n][0] && cx < g.R[n][1] && cz > g.R[n][2] && cz < g.R[n][3]) g.Cell[i, j] = g.Kinds[n] == "void" ? -1 : n;
            }
        bool rock = Str(o, "rock", "True") == "True";
        Merge(nx, nz, delegate(int i, int j) { int n = g.Cell[i, j]; return n < 0 || g.Kinds[n] == "room" ? null : (g.Kinds[n] == "lawn" ? "lawn" : Str(g.Opts[n], "mat", Str(o, "mat", ""))) + "|"; }, delegate(string key, int i0, int i1, int j0, int j1)
        {
            Dictionary<string, object> f = new Dictionary<string, object>(); string mat = key.TrimEnd('|'); if (mat == "lawn") f["look"] = "lawn"; else if (mat != "") f["mat"] = mat; if (rock) f["rock"] = true;
            Floor(name, g.Xs[i0], g.Xs[i1], y, g.Zs[j0], g.Zs[j1], f);
        });
        for (int n = 0; n < g.R.Count; n++) if (g.Kinds[n] == "cover")
            {
                Dictionary<string, object> q = new Dictionary<string, object>(g.Opts[n]); if (!q.ContainsKey("look")) q["look"] = Str(o, "cover", Str(Raw, "canopy", "canopy")); double tall = Num(q, "high", 11);
                Cover(name + "Cover" + n, g.R[n][0], g.R[n][1], y, tall, g.R[n][2], g.R[n][3], q); if (Str(q, "posts", "True") == "True") Columns(name, g.R[n][0], g.R[n][1], y, y + tall, g.R[n][2], g.R[n][3], Num(q, "step", 14), (string)q["look"]);
            }
        grounds.Add(g);
    }

    int RectAt(Ground g, double x, double z) { for (int i = 0; i + 1 < g.Xs.Count; i++) for (int j = 0; j + 1 < g.Zs.Count; j++) if (x > g.Xs[i] && x < g.Xs[i + 1] && z > g.Zs[j] && z < g.Zs[j + 1]) return g.Cell[i, j]; return -1; }

    // Houses for a row that names none: from the pool of the rect or of the plan, never twice the same side by side, all
    // stretched by the same few per cent so that they fill the street.
    Dictionary<string, object> Choose(double[] b, Dictionary<string, object> o, string name)
    {
        string dir = Str(o, "dir", "-z"); double room = dir[1] == 'z' ? b[1] - b[0] : b[3] - b[2], used = 0; string[] pool = Str(o, "pool", Str(Raw, "pool", "TA TB TC")).Split(' '); uint seed = (uint)Num(o, "seed", 0) * 7919u; foreach (char ch in Id + name) seed = seed * 31 + ch;
        List<object> types = null; double best = 1e9;
        for (int attempt = 0; attempt < 80; attempt++) // the row that needs the least stretching, of so many drawn by lot
        {
            List<object> row = new List<object>(); double sum = 0; string last = "";
            while (true) { seed = seed * 1103515245u + 12345u; string t = pool[(seed >> 16) % (uint)pool.Length]; if (t == last && pool.Length > 1) continue; if (row.Count > 0 && Math.Abs(room - sum) <= Math.Abs(room - sum - Houses[t][0])) break; row.Add(t); sum += Houses[t][0]; last = t; }
            double off = Math.Abs(Math.Log(room / sum)); if (off < best - 0.01) { best = off; types = row; used = sum; }
        }
        double stretch = room / used; if (stretch < 0.7 || stretch > 1.5) throw new InvalidDataException(string.Format(CultureInfo.InvariantCulture, "the row {0} of {1} studs cannot be filled ({2:0.00})", name, room, stretch));
        o = new Dictionary<string, object>(o); o["types"] = types.ToArray(); o["stretch"] = stretch; return o;
    }

    // --- street furniture: found room for when everything else stands -------------------------------------------------------

    class Wish { public string What; public double X, Y, Z, Turn, Room; public KitFrame F; public double Yaw; public Ground G; public int Rect; }
    readonly List<Wish> wishes = new List<Wish>();
    // The sets of tools/art/Crafts.cs: how wide and deep each is, and who is at work or at rest there: x, z, turn, what they
    // do, their trade (Citizens.luau). Two who TALK stand face to face.
    class SetPlan { public double Wide, Deep; public object[][] Folk; }
    static SetPlan Setting(double wide, double deep, params object[][] folk) { return new SetPlan { Wide = wide, Deep = deep, Folk = folk }; }
    static object[] Soul(double x, double z, double turn, string act, int trade) { return new object[] { x, z, turn, act, trade }; }
    static readonly Dictionary<string, SetPlan> Sets = new Dictionary<string, SetPlan>
    {
        { "SetCafe", Setting(18, 12, Soul(-4.2, -5.2, 0, "SERVE", 3), Soul(-1.6, 0.4, -60, "TALK", 1), Soul(-3.6, 1.5, 120, "TALK", 2)) }, { "SetCafeWarm", Setting(18, 12, Soul(-4.2, -5.2, 0, "SERVE", 3), Soul(3.2, 0.9, 50, "TALK", 2), Soul(5.4, -0.2, -130, "TALK", 1)) },
        { "SetWorkshop", Setting(16, 10, Soul(-2.4, -0.3, 180, "HAMMER", 0), Soul(4.4, 0.6, 180, "TEND", 5)) }, { "SetLookout", Setting(14, 9, Soul(-1.9, -3.2, 180, "LOOK", 2), Soul(2.6, -2.6, 170, "LOOK", 1)) },
        { "SetGardenA", Setting(13, 10, Soul(4.6, 4.0, 200, "TEND", 7)) }, { "SetGardenB", Setting(13, 10, Soul(-4.4, 4.0, 150, "TEND", 7)) }, { "SetGardenC", Setting(13, 10, Soul(4.4, 3.9, -70, "TALK", 1), Soul(2.2, 4.5, 110, "TALK", 7)) },
        { "SetMarket", Setting(18, 9, Soul(-4.4, -3.4, 0, "SERVE", 3), Soul(4.4, -3.4, 0, "SERVE", 1), Soul(4.0, 1.4, 180, "LOOK", 2)) }, { "SetPost", Setting(14, 8, Soul(-1.0, -0.4, 180, "COUNT", 4), Soul(0.0, 2.6, 60, "TALK", 6), Soul(1.0, 3.6, -120, "TALK", 4)) },
        { "SetRigger", Setting(16, 10, Soul(-3.3, -0.3, 230, "WIND", 5), Soul(4.0, -1.9, 180, "TEND", 5)) }, { "SetCargo", Setting(16, 10, Soul(3.0, 4.0, 160, "COUNT", 6), Soul(-1.4, -0.2, 200, "TALK", 5), Soul(-3.0, 0.8, 20, "TALK", 0)) },
        { "SetNursery", Setting(16, 9, Soul(-3.6, -0.9, 180, "TEND", 7), Soul(4.4, -0.2, 180, "TEND", 7)) }, { "SetParterre", Setting(18, 14, Soul(0.6, 5.0, 180, "TEND", 7), Soul(-0.7, -4.2, 0, "LOOK", 1)) },
        { "SetReading", Setting(15, 9, Soul(0.8, 2.9, 180, "READ", 6), Soul(-2.2, 3.2, 90, "TALK", 2), Soul(-0.2, 3.9, -100, "TALK", 6)) }, { "SetKites", Setting(16, 9, Soul(-3.2, 3.0, 180, "WIND", 4), Soul(3.4, 2.3, 180, "TEND", 1)) },
        { "SetPlatform", Setting(16, 8, Soul(0.0, -0.4, 180, "LOOK", 2), Soul(3.6, 2.4, -80, "TALK", 0), Soul(1.6, 2.8, 100, "TALK", 1)) }
    };
    readonly List<Wish> zones = new List<Wish>(); readonly List<WardPiece> stages = new List<WardPiece>(); public static readonly List<string> Crowded = new List<string>();

    // Finds the room for the sets of a square, before lamps and benches look for theirs: at its edges, with their back to the
    // wall or to the drop, never in a way, a door, before a terminal or a checkpoint, and with `lane` studs left free before them.
    // An item of `zones` is a name, or [name, x, z, turn] for one that has to stand there.
    void Settle()
    {
        KitFrame oldFrame = frame; double oldYaw = yaw; List<WardPiece> ramps = Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "RAMP" || p.Kind == "FLOOR"; });
        foreach (Wish w in zones)
        {
            frame = w.F; yaw = w.Yaw; double[] b = w.G.R[w.Rect]; Dictionary<string, object> o = w.G.Opts[w.Rect]; double lane = Num(o, "lane", 13); SetPlan plan = Sets[w.What];
            List<WardPiece> near = Pieces.FindAll(delegate(WardPiece p) { return p.Solid && p.Kind != "FLOOR" && p.Kind != "RAMP" && p.Kind != "ROOF" || p.Kind == "DRAW" && (p.Look == "rails" || p.Look == "water" || p.Look == "fall"); }), rails = near.FindAll(delegate(WardPiece p) { return p.Kind == "RAIL"; });
            Func<double, double, double, bool> fits = delegate(double x, double z, double turn)
            {
                double a = turn * Math.PI / 180, c = Math.Cos(a), s = Math.Sin(a); int nx = (int)Math.Ceiling(plan.Wide / 2.2), nz = (int)Math.Ceiling(plan.Deep / 2.2);
                for (int i = 0; i <= nx; i++) for (int j = 0; j <= nz; j++)
                    {
                        double u = -plan.Wide / 2 + plan.Wide * i / nx, d = -plan.Deep / 2 + plan.Deep * j / nz, px = x + c * u + s * d, pz = z - s * u + c * d; if (RectAt(w.G, px, pz) != w.Rect) return false; double[] at = frame.Point(new double[] { px, w.Y, pz }), body = { at[0], at[1] + 2, at[2] };
                        foreach (WardPoint p in Points) if ((p.Kind == "TERMINAL" || p.Kind == "PERSON" || p.Kind == "CHECKPOINT" || p.Kind == "ANCHOR" || p.Kind == "ASSET" || p.Kind == "SPOT") && Math.Abs(p.P[1] - at[1]) < 7 && Math.Sqrt(Math.Pow(p.P[0] - at[0], 2) + Math.Pow(p.P[2] - at[2], 2)) < (p.Kind == "CHECKPOINT" ? 6 : 3.5)) return false;
                        foreach (WardPiece v in Passages) if (Holds(v, body, 1.5)) return false; foreach (WardPiece p in near) if (Holds(p, body, p.Kind == "RAIL" ? 0.2 : p.Look == "rails" ? 2.6 : 0.6)) return false; foreach (WardPiece p in stages) if (Holds(p, body, 2.5)) return false;
                        foreach (WardPiece r in ramps) { double? top = TopAt(r, at[0], at[2]); if (top != null && top > at[1] + 0.3 && top < at[1] + 14) return false; }
                    }
                return true;
            };
            double bestX = 0, bestZ = 0, bestTurn = 0, best = -1e9; bool fixed_ = w.Room < 0;
            if (fixed_) { bestX = w.X; bestZ = w.Z; bestTurn = w.Turn; if (fits(bestX, bestZ, bestTurn)) best = 1; }
            else for (int side = 0; side < 4; side++) // 0 its back to the low z, 1 to the high z, 2 to the low x, 3 to the high x
                {
                    bool alongX = side < 2; double from = alongX ? b[0] : b[2], to = alongX ? b[1] : b[3], across = alongX ? b[3] - b[2] : b[1] - b[0], turn = new double[] { 0, 180, 90, -90 }[side]; if (across - plan.Deep - 0.6 < lane) continue;
                    for (double a = from + plan.Wide / 2 + 0.6; a <= to - plan.Wide / 2 - 0.5; a += 1.5)
                    {
                        double off = 0.6 + plan.Deep / 2, x = alongX ? a : side == 2 ? b[0] + off : b[1] - off, z = !alongX ? a : side == 0 ? b[2] + off : b[3] - off; double[] back = frame.Point(new double[] { alongX ? a : side == 2 ? b[0] : b[1], w.Y + 1.5, !alongX ? a : side == 0 ? b[2] : b[3] }), at = frame.Point(new double[] { x, w.Y, z });
                        bool drop = false; foreach (WardPiece r in rails) if (Holds(r, back, 2.4)) { drop = true; break; } double score = (drop == (w.What == "SetLookout" || w.What.StartsWith("SetGarden") || w.What == "SetKites" || w.What == "SetRigger")) ? 30 : 0, apart = 60; foreach (WardPiece p in stages) apart = Math.Min(apart, Math.Sqrt(Math.Pow(p.F.O[0] - at[0], 2) + Math.Pow(p.F.O[2] - at[2], 2))); score += apart * 0.8 - Math.Abs(a - (from + to) / 2) * 0.05;
                        if (score > best && fits(x, z, turn)) { best = score; bestX = x; bestZ = z; bestTurn = turn; }
                    }
                }
            if (best <= -1e8) { Crowded.Add(string.Format(CultureInfo.InvariantCulture, "{0} {1}: no room for {2}", Id, w.G.Name, w.What)); if (!fixed_) continue; }
            Module(w.What, bestX, w.Y, bestZ, bestTurn, null); KitFrame f = At(bestX, w.Y, bestZ, bestTurn); double[] mid = f.Point(new double[] { 0, 3, 0 }); stages.Add(new WardPiece { Kind = "STAGE", Name = w.What, F = KitFrame.Facing(mid[0], mid[1], mid[2], yaw + bestTurn, false), X = plan.Wide / 2, Y = 5, Z = plan.Deep / 2 });
            foreach (object[] s in plan.Folk) if ((string)s[3] == "TALK") foreach (object[] t in plan.Folk) if (t != s && (string)t[3] == "TALK") s[2] = Math.Atan2((double)t[0] - (double)s[0], (double)t[1] - (double)s[1]) * 180 / Math.PI; // face to face
            int n = 0; foreach (object[] s in plan.Folk) { double[] p = f.Point(new double[] { (double)s[0], 0.07, (double)s[1] }); WardPoint q = new WardPoint { Kind = "FOLK", Id = w.What + stages.Count + "_" + n++, P = p, Yaw = yaw + bestTurn + (double)s[2], Look = (string)s[3], S = new double[] { (int)s[4] } }; Points.Add(q); }
        }
        frame = oldFrame; yaw = oldYaw;
    }

    // Options of an open rect: rings, lamps, trees, benches, planters, beds, bollards: studs from one to the next along both
    // long sides; `middle`: things along the middle line, by name, in turn, `middleStep` studs apart.
    void Dress(Ground g, int rect, double[] b, double y, Dictionary<string, object> o)
    {
        bool alongX = b[1] - b[0] >= b[3] - b[2]; double from = alongX ? b[0] : b[2], to = alongX ? b[1] : b[3], mid = alongX ? (b[2] + b[3]) / 2 : (b[0] + b[1]) / 2, half = (alongX ? b[3] - b[2] : b[1] - b[0]) / 2;
        string[] keys = { "rings", "lamps", "trees", "beds", "benches", "planters", "bollards" }, things = { "Ring", "Lamp", "Tree", "FlowerBed", "Bench", "Planter", "Bollard" }; double[] off = { 1.8, 2.4, 4.4, 2.6, 2.4, 2.2, 1.4 }, phase = { 0.62, 0.5, 0.25, 0.75, 0.38, 0.12, 0.2 }, need = { 1.4, 1.6, 3.4, 4.6, 2.6, 1.8, 1.2 };
        for (int k = 0; k < keys.Length; k++)
        {
            double step = Num(o, keys[k], 0); if (step <= 0) continue; int n = 0; for (double a = from + step * phase[k]; a < to - 2; a += step, n++) for (int side = -1; side <= 1; side += 2)
                { if (half < 9 && (n % 2 == 0) != (side < 0)) continue; double s = mid + side * (half - off[k]); wishes.Add(new Wish { What = things[k], X = alongX ? a : s, Y = y, Z = alongX ? s : a, Turn = alongX ? (side < 0 ? 0 : 180) : (side < 0 ? 90 : -90), Room = need[k], F = frame, Yaw = yaw, G = g, Rect = rect }); }
        }
        object v; if (o.TryGetValue("zones", out v)) foreach (object item in (object[])v) { object[] a = item as object[]; zones.Add(a == null ? new Wish { What = (string)item, Y = y, F = frame, Yaw = yaw, G = g, Rect = rect } : new Wish { What = (string)a[0], X = D(a[1]), Z = D(a[2]), Turn = D(a[3]), Y = y, F = frame, Yaw = yaw, G = g, Rect = rect, Room = -1 }); }
        if (o.TryGetValue("middle", out v)) { object[] list = (object[])v; double step = Num(o, "middleStep", 30); int n = Math.Max(1, (int)Math.Round((to - from) / step)); for (int i = 0; i < n; i++) { double a = from + (to - from) * (i + 0.5) / n; wishes.Add(new Wish { What = (string)list[i % list.Length], X = alongX ? a : mid, Y = y, Z = alongX ? mid : a, Turn = alongX ? 0 : 90, Room = 4.5, F = frame, Yaw = yaw, G = g, Rect = rect }); } }
    }
    void Grant()
    {
        Settle(); KitFrame oldFrame = frame; double oldYaw = yaw; List<double[]> taken = new List<double[]>();
        foreach (WardPoint p in Points) if (p.Kind == "TERMINAL" || p.Kind == "PERSON" || p.Kind == "CHECKPOINT" || p.Kind == "ANCHOR" || p.Kind == "ASSET" || p.Kind == "SPOT") taken.Add(new double[] { p.P[0], p.P[1], p.P[2], p.Kind == "CHECKPOINT" ? 5 : 2 });
        List<WardPiece> near = Pieces.FindAll(delegate(WardPiece p) { return p.Solid && p.Kind != "FLOOR" && p.Kind != "RAMP" && p.Kind != "ROOF" || p.Kind == "DRAW" && p.Look == "rails"; }), ramps = Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "RAMP" || p.Kind == "FLOOR"; });
        foreach (Wish w in wishes)
        {
            frame = w.F; yaw = w.Yaw; double[] at = frame.Point(new double[] { w.X, w.Y, w.Z }), body = { at[0], at[1] + 2, at[2] }; bool ok = RectAt(w.G, w.X, w.Z) == w.Rect; if (!ok) continue;
            foreach (double[] t in taken) if (Math.Abs(t[1] - at[1]) < 6 && Math.Sqrt(Math.Pow(t[0] - at[0], 2) + Math.Pow(t[2] - at[2], 2)) < t[3] + w.Room) { ok = false; break; }
            if (ok) foreach (WardPiece v in Passages) if (Holds(v, body, w.Room * 0.8)) { ok = false; break; }
            if (ok) foreach (WardPiece v in stages) if (Holds(v, body, w.Room * 0.6 + 0.6)) { ok = false; break; }
            if (ok) foreach (WardPiece p in near) if (Holds(p, body, p.Kind == "RAIL" ? 0.4 : p.Look == "rails" ? 2.4 : w.Room * 0.75)) { ok = false; break; }
            if (ok) foreach (WardPiece r in ramps) { double? top = TopAt(r, at[0], at[2]); if (top != null && top > at[1] + 0.3 && top < at[1] + 14) { ok = false; break; } }
            if (!ok) continue; taken.Add(new double[] { at[0], at[1], at[2], w.Room });
            if (w.What == "Ring") Ring(w.X, w.Y, w.Z); else if (w.What == "Lamp") Run(new object[] { "lamp", w.X, w.Y, w.Z, w.Turn + 90 }); else Module(w.What, w.X, w.Y, w.Z, w.Turn, null);
        }
        frame = oldFrame; yaw = oldYaw;
    }

    // --- a shop one can enter: counter, somebody behind it, goods, lanterns and the name over the door ------------------------

    // How far a thing of the kit reaches to its sides, to its back and to its front, as its collision boxes say.
    static double[] Reach(string name)
    {
        double[] r = { 2, 0, 0 }; object[] boxes; if (Props.TryGetValue(name, out boxes)) foreach (object item in boxes) { double[] e = Row(item); double a = (e.Length > 6 ? e[6] : 0) * Math.PI / 180, c = Math.Abs(Math.Cos(a)), s = Math.Abs(Math.Sin(a)); r[0] = Math.Max(r[0], Math.Abs(e[0]) + e[3] / 2 * c + e[5] / 2 * s); r[1] = Math.Max(r[1], e[5] / 2 * c + e[3] / 2 * s - e[2]); r[2] = Math.Max(r[2], e[5] / 2 * c + e[3] / 2 * s + e[2]); } return r;
    }

    // Options: terminal, person [id, asset, options], goods [names along the back wall], sides [names along the side walls],
    // sign (key), signWide.
    void Shop(double[] b, double y, Dictionary<string, object> q, string dir, double door)
    {
        double turn = Turn(dir), high = Num(q, "high", 12), deep = dir[1] == 'z' ? b[3] - b[2] : b[1] - b[0], wide = dir[1] == 'z' ? b[1] - b[0] : b[3] - b[2]; object v;
        Func<double, double, double[]> at = delegate(double u, double d) { return dir == "-z" ? new double[] { door + u, b[2] + d } : dir == "+z" ? new double[] { door - u, b[3] - d } : dir == "-x" ? new double[] { b[0] + d, door - u } : new double[] { b[1] - d, door + u }; };
        double lo = dir == "-z" ? b[0] - door : dir == "+z" ? door - b[1] : dir == "-x" ? door - b[3] : b[2] - door, hi = lo + wide, mid = (lo + hi) / 2, counter = Math.Min(8.6, Num(q, "counter", deep * 0.52)), c0 = Math.Max(lo + 5.4, -4), c1 = Math.Min(hi - 5.4, 4); if (c1 - c0 < 3) { c0 = mid - 2; c1 = mid + 2; }
        if (q.ContainsKey("terminal"))
        {
            double[] p = at(c0, counter - 0.9), r = at(c1, counter + 0.9); Box("BOX", "Counter", p[0], r[0], y, y + 3, p[1], r[1], Plain("look", "counter")); double[] t = at((c0 + c1) / 2, counter - 3.5); Run(new object[] { "terminal", q["terminal"], t[0], y, t[1] });
            if (q.TryGetValue("person", out v)) { object[] who = (object[])v; double behind = counter + 3.2; object shelf; if (q.TryGetValue("goods", out shelf) && ((object[])shelf).Length % 2 == 1) { double[] far = Reach((string)((object[])shelf)[((object[])shelf).Length / 2]); behind = Math.Max(counter + 2.1, Math.Min(behind, deep - Math.Max(2, far[1] + 0.3) - far[2] - 1.3)); } double[] s = at((c0 + c1) / 2, behind); Run(new object[] { "person", who[0], who[1], s[0], y, s[1], turn + 180, who.Length > 2 ? who[2] : new Dictionary<string, object>() }); }
        }
        else if (q.TryGetValue("person", out v)) { object[] who = (object[])v; double[] s = at(mid, deep * 0.6); Run(new object[] { "person", who[0], who[1], s[0], y, s[1], turn + 180, who.Length > 2 ? who[2] : new Dictionary<string, object>() }); }
        if (q.TryGetValue("goods", out v))
        {
            // side by side from wall to wall: what is together wider than the room becomes narrower, so that nothing goes through a wall or its neighbour
            object[] list = (object[])v; double room = wide - 2.4, all = 0, from; double[] wides = new double[list.Length]; for (int i = 0; i < list.Length; i++) { wides[i] = Reach((string)list[i])[0] * 2 + 0.3; all += wides[i]; }
            double thin = Math.Min(1, room / all), gap = (room - all * thin) / list.Length; from = lo + 1.2; for (int i = 0; i < list.Length; i++) { double own = wides[i] * thin + gap; double[] s = at(from + own / 2, deep - Math.Max(2, Reach((string)list[i])[1] + 0.3)); from += own; Module((string)list[i], s[0], y, s[1], turn, thin < 1 ? Plain("scale", new object[] { Math.Round(thin, 3), 1.0, 1.0 }) : null); }
        }
        if (q.TryGetValue("sides", out v)) { object[] list = (object[])v; for (int i = 0; i < list.Length; i++) { bool left = i % 2 == 0; double[] far = Reach((string)list[i]); double off = Math.Max(2.6, far[1] + 0.6); double[] s = at(left ? lo + off : hi - off, Math.Max(far[0] + 0.5, Math.Min(deep - 5, 5.5 + (i / 2) * 6))); Module((string)list[i], s[0], y, s[1], turn + (left ? -90 : 90), null); } }
        foreach (double u in new double[] { mid - wide * 0.22, mid + wide * 0.22 }) { double[] s = at(u, counter - 2); Run(new object[] { "lantern", s[0], y + high, s[1] }); }
        if (q.TryGetValue("sign", out v)) { double[] s = at(Math.Max(lo + 6, Math.Min(hi - 6, 0)), -0.66); Run(new object[] { "sign", v, s[0], y + high - 1.4, s[1], turn + 180, Num(q, "signWide", 11), 1.4, new Dictionary<string, object>() }); }
        double[] f0 = at(-3.6, -7), f1 = at(3.6, 3); Passage(f0[0], f1[0], y - 1, y + 9, f0[1], f1[1]);
    }

    // A room behind a shop front, and the storeys of the house above it: options as of Room, and `over`, the types on top.
    void Lodge(string name, double[] b, double y, Dictionary<string, object> q)
    {
        Dictionary<string, object> r = new Dictionary<string, object>(q); r["door"] = Num(q, "wide", 7); r["front"] = true; string dir = Str(q, "dir", "-z"); double high = Num(q, "high", 12); object over;
        Room(name + "Room", b[0], b[1], y, b[2], b[3], dir, Num(q, "door", (dir[1] == 'z' ? b[0] + b[1] : b[2] + b[3]) / 2), r);
        Shop(b, y, q, dir, Num(q, "door", (dir[1] == 'z' ? b[0] + b[1] : b[2] + b[3]) / 2));
        if (q.TryGetValue("pool", out over)) { b = (double[])b.Clone(); Dictionary<string, object> top = Plain("dir", dir); top["pool"] = over; top["foot"] = 0; Furnish("row", b, y + high + Slab, Choose(b, top, name), name + "Over", null); }
        else if (q.TryGetValue("over", out over)) { b = (double[])b.Clone(); Dictionary<string, object> top = Plain("dir", dir); top["types"] = over; top["foot"] = 0; Furnish("row", b, y + high + Slab, top, name + "Over", null); }
        else if (Str(q, "bare", "") == "")
        {
            Box("BOX", name + "Attic", b[0], b[1], y + high + Slab, y + high + 9, b[2], b[3], Plain("look", "attic")); double lean = Math.Min(3.4, Math.Min(b[1] - b[0], b[3] - b[2]) / 4); // as OpenArt.Attic draws it
            Box("BOX", name + "AtticDeck", b[0] + lean, b[1] - lean, y + high + 9, y + high + 15.2, b[2] + lean, b[3] - lean, null);
        }
    }

    // Columns under the edges of a cover. Those that would stand in a door, in a wall or in a way are taken away by Clean().
    void Columns(string name, double x0, double x1, double y0, double y1, double z0, double z1, double step, string look)
    {
        bool alongX = x1 - x0 >= z1 - z0; double from = alongX ? x0 : z0, to = alongX ? x1 : z1, half = look == "arcade" ? 0.9 : 0.4, off = look == "arcade" ? 1.0 : 0.7; if (to - from < 3) return; int n = Math.Max(1, (int)Math.Round((to - from - 2) / step));
        for (int i = 0; i <= n; i++) foreach (double edge in alongX ? new double[] { z0 + off, z1 - off } : new double[] { x0 + off, x1 - off })
            {
                double a = from + 1.2 + (to - from - 2.4) * i / n; Dictionary<string, object> q = Plain("look", look == "arcade" ? "pillar" : "column"); q["axis"] = alongX ? "x" : "z"; q["in"] = alongX ? (edge < (z0 + z1) / 2 ? "+z" : "-z") : (edge < (x0 + x1) / 2 ? "+x" : "-x"); q["end"] = i == 0 ? "-" : i == n ? "+" : "";
                WardPiece p = alongX ? Box("BOX", "Post", a - half, a + half, y0, y1, edge - half, edge + half, q) : Box("BOX", "Post", edge - half, edge + half, y0, y1, a - half, a + half, q); p.Tall = (to - from - 2.4) / n;
            }
    }

    // --- avenues, ramps, bridges and stairs ----------------------------------------------------------------------------

    // Options: wide; cover "l", "r", "all" or "" and its width; landings between the slopes, `rest` studs each; arches: the
    // height at which the piers of a viaduct end, or rock: true for a way on the hillside; lamps and rings from one to the next.
    void Way(string name, double[] p0, double[] p1, Dictionary<string, object> o)
    {
        double[] a = frame.Point(p0), b = frame.Point(p1); ways.Add(new double[] { a[0], a[1], a[2], b[0], b[1], b[2], Num(o, "wide", 24) / 2 }); double dx = b[0] - a[0], dz = b[2] - a[2], length = Math.Sqrt(dx * dx + dz * dz), climb = b[1] - a[1];
        double wide = Num(o, "wide", 24), half = wide / 2, flat = Num(o, "level", climb == 0 ? length / 2 : 4), rest = Num(o, "rest", 10), high = Num(o, "high", 11), coverWide = Num(o, "coverWide", 9); int landings = (int)Num(o, "landings", 0); string cover = Str(o, "cover", "l"), look = Str(o, "look", Str(Raw, "canopy", "canopy"));
        KitFrame oldFrame = frame; double oldYaw = yaw; yaw = Math.Atan2(dx, dz) * 180 / Math.PI; frame = KitFrame.Facing(a[0], a[1], a[2], yaw, false);
        double slopes = length - 2 * flat - landings * rest, slope = climb == 0 ? 0 : Math.Abs(climb) / slopes; if (climb != 0 && (slopes <= 0 || slope > 0.72)) throw new InvalidDataException(string.Format(CultureInfo.InvariantCulture, "{0} is too steep: {1} over {2}", name, climb, slopes));
        bool rock = Str(o, "rock", "") == "True"; Dictionary<string, object> f = new Dictionary<string, object>(); f["look"] = "way"; f["skirt"] = Num(o, "skirt", rock ? 9 : 3); if (rock) f["rock"] = true; object mat; if (o.TryGetValue("mat", out mat)) f["mat"] = mat; if (Str(o, "stairs", slope > 0.4 ? "True" : "") == "True") f["stairs"] = true;
        // the profile: z and y of its corners
        List<double[]> line = new List<double[]>(); line.Add(new double[] { 0, 0 }); double z = flat, y = 0; if (climb != 0) { line.Add(new double[] { z, 0 }); for (int i = 0; i <= landings; i++) { z += slopes / (landings + 1); y += climb / (landings + 1); line.Add(new double[] { z, y }); if (i < landings) { z += rest; line.Add(new double[] { z, y }); } } } line.Add(new double[] { length, climb });
        double lap = Num(o, "lap", 0.6);
        for (int i = 1; i < line.Count; i++)
        {
            double z0 = line[i - 1][0], y0 = line[i - 1][1], z1 = line[i][0], y1 = line[i][1]; if (z1 - z0 < 0.01) continue;
            if (y0 == y1) Floor(name, -half, half, y0, i == 1 ? z0 - lap : z0, i == line.Count - 1 ? z1 + lap : z1, f); else Ramp(name, 0, y0, z0, 0, y1, z1, wide, f);
            foreach (double side in new double[] { -1, 1 })
            {
                bool sheltered = cover == "all" || cover == (side < 0 ? "l" : "r"); double x = side * (half - 0.35), inner = side * (half - coverWide);
                if (Str(o, "rail", "True") == "True") Banister(name, x, y0, z0, y1, z1);
                if (cover == "all" && side > 0 || !sheltered) continue; double x0 = cover == "all" ? -half : Math.Min(side * half, inner), x1 = cover == "all" ? half : Math.Max(side * half, inner);
                // the roof follows the way; the stable air below it is built of steps that stay under the roof
                double za = i == 1 ? z0 - 1 : z0, zb = i == line.Count - 1 ? z1 + 1 : z1; Dictionary<string, object> roof = Plain("look", look); roof["along"] = "z"; if (i > 1) roof["joined"] = true;
                if (y0 == y1) Box("ROOF", name, x0, x1, y0 + high, y0 + high + Slab, za, zb, roof);
                else Slant("ROOF", name, (x0 + x1) / 2, y0 + high + Slab, z0, y1 + high + Slab, z1, x1 - x0, roof);
                int parts = y0 == y1 ? 1 : Math.Max(1, (int)Math.Ceiling(Math.Abs(y1 - y0) / 2)); for (int n = 0; n < parts; n++) { double ya = y0 + (y1 - y0) * n / parts, yb = y0 + (y1 - y0) * (n + 1) / parts; Box("ZONE", name, x0, x1, Math.Min(ya, yb) - 1, Math.Max(ya, yb) + high, n == 0 ? za : z0 + (z1 - z0) * n / parts, n == parts - 1 ? zb : z0 + (z1 - z0) * (n + 1) / parts, null); }
                double step = Num(o, "step", 14); int posts = Math.Max(1, (int)Math.Round((z1 - z0) / step));
                for (int n = i == 1 ? 0 : 1; n <= posts; n++) foreach (double edge in new double[] { x0 + 0.7, x1 - 0.7 })
                    {
                        double pz = Math.Max(1.2, Math.Min(length - 1.2, z0 + (z1 - z0) * n / posts)), py = y0 + (y1 - y0) * (pz - z0) / (z1 - z0), head = py;
                        Dictionary<string, object> q = Plain("look", look == "arcade" ? "pillar" : "column"); q["axis"] = "z"; q["in"] = edge < (x0 + x1) / 2 ? "+x" : "-x"; q["end"] = ""; Box("BOX", "Post", edge - 0.4, edge + 0.4, py - 0.3, head + high, pz - 0.4, pz + 0.4, q).Tall = (z1 - z0) / posts;
                    }
            }
        }
        double lamps = Num(o, "lamps", 0), rings = Num(o, "rings", 0), free = cover == "l" ? half - 1.6 : cover == "r" ? -half + 1.6 : 0; Func<double, double> height = delegate(double at) { for (int i = 1; i < line.Count; i++) if (at <= line[i][0]) return line[i - 1][1] + (line[i][1] - line[i - 1][1]) * (at - line[i - 1][0]) / Math.Max(0.01, line[i][0] - line[i - 1][0]); return climb; };
        if (cover != "all") { if (lamps > 0) for (double at = lamps / 2; at < length - 4; at += lamps) Run(new object[] { "lamp", free, height(at), at }); if (rings > 0) for (double at = rings; at < length - 4; at += rings) Ring(free, height(at), at); }
        if (o.ContainsKey("arches")) { Dictionary<string, object> s = new Dictionary<string, object>(); s["line"] = line; s["foot"] = Num(o, "arches", -40) - a[1]; s["span"] = Num(o, "span", 40); s["length"] = length; WardPiece p = Box("SPAN", name, -half, half, Math.Min(0, climb) - 1, Math.Max(0, climb), 0, length, s); p.Look = "viaduct"; int bays = Math.Max(1, (int)Math.Round(length / Num(o, "span", 40))); for (int i = 1; i < bays; i++)
                {
                    double at = length * i / bays, pier = Math.Min(3.6, length / bays * 0.11), foot = Math.Max(Num(o, "arches", -40) - a[1], height(at) - PierDeep); Box("BOX", "Pier", -half + 0.5, half - 0.5, foot, height(at) - 2, at - pier, at + pier, null);
                    double[] stand = frame.Point(new double[] { 0, foot + 3, at }); double r = Math.Max(half + 5, 14); Islets.Add(new double[] { stand[0], stand[1], stand[2], r, r * (i % 2 == 0 ? 2.6 : 2.0) }); // no pier ends in the air: each stands on a rock of its own or in the hillside
                } }
        Passage(-half + 0.7, half - 0.7, -1, 10, -5, 4); Passage(-half + 0.7, half - 0.7, climb - 1, climb + 10, length - 4, length + 5);
        frame = oldFrame; yaw = oldYaw;
    }

    public const double PierDeep = 46; // studs below its way at which a pier meets rock

    // A slab that follows a slope; the heights are those of its upper side.
    void Slant(string kind, string name, double x, double y0, double z0, double y1, double z1, double wide, Dictionary<string, object> o)
    {
        int before = Pieces.Count; Ramp(name, x, y0, z0, x, y1, z1, wide, null); WardPiece p = Pieces[before]; p.Kind = kind; p.Tall = 0; p.More = o; p.Look = Str(o, "look", null);
    }

    // A rail that follows a slope. Its box is tilted; the drawing keeps the posts upright.
    void Banister(string name, double x, double y0, double z0, double y1, double z1)
    {
        if (y0 == y1) { Box("RAIL", name, x - 0.2, x + 0.2, y0, y0 + RailHeight, z0, z1, null); return; }
        double[] a = frame.Point(new double[] { x, y0, z0 }), b = frame.Point(new double[] { x, y1, z1 }); double dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], l = Math.Sqrt(dx * dx + dy * dy + dz * dz), flat = Math.Sqrt(dx * dx + dz * dz);
        double[] w = { dx / l, dy / l, dz / l }, u = { -dx / flat * dy / l, flat / l, -dz / flat * dy / l }; double h = RailHeight / 2 * flat / l;
        Pieces.Add(new WardPiece { Kind = "RAIL", Name = name, F = new KitFrame((a[0] + b[0]) / 2 + u[0] * h, (a[1] + b[1]) / 2 + u[1] * h, (a[2] + b[2]) / 2 + u[2] * h, u, w), X = 0.2, Y = h, Z = l / 2, Tall = dy });
    }

    // --- rails and walls find their places ------------------------------------------------------------------------------

    // The height of a floor or a ramp above or below a point, or null.
    public static double? TopAt(WardPiece p, double x, double z)
    {
        double ox = p.F.O[0] + p.F.U[0] * p.Y, oy = p.F.O[1] + p.F.U[1] * p.Y, oz = p.F.O[2] + p.F.U[2] * p.Y; if (p.F.U[1] < 0.3) return null;
        double y = oy - ((x - ox) * p.F.U[0] + (z - oz) * p.F.U[2]) / p.F.U[1]; double[] l = p.Local(new double[] { x, y, z }); if (Math.Abs(l[0]) > p.X + 0.02 || Math.Abs(l[2]) > p.Z + 0.02) return null; return y;
    }
    static bool Holds(WardPiece p, double[] at, double more) { double[] l = p.Local(at); return Math.Abs(l[0]) <= p.X + more && Math.Abs(l[1]) <= p.Y + more && Math.Abs(l[2]) <= p.Z + more; }

    void FinishGround()
    {
        List<WardPiece> floors = Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "FLOOR" || p.Kind == "RAMP"; }), walls = Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "HOUSE" || p.Kind == "WALL" || p.Kind == "BOX" && p.Name != "Post" && p.Y > 1.7; });
        foreach (WardGate gate in Gates) Passages.Add(gate.Box);
        foreach (Ground g in grounds)
        {
            frame = g.F; yaw = g.Yaw; int nx = g.Xs.Count - 1, nz = g.Zs.Count - 1; double depth = Num(g.O, "wall", 12); bool rails = Str(g.O, "rail", "True") == "True";
            for (int axis = 0; axis < 2; axis++)
            {
                bool alongZ = axis == 0; List<double> lines = alongZ ? g.Xs : g.Zs, cuts = alongZ ? g.Zs : g.Xs; int count = cuts.Count - 1;
                for (int line = 0; line < lines.Count; line++) for (int side = -1; side <= 1; side += 2)
                    {
                        int inside = side < 0 ? line : line - 1, outside = side < 0 ? line - 1 : line; if (inside < 0 || inside >= lines.Count - 1) continue;
                        // stud by stud along the whole line: 0 nothing, 1 rail; and how deep the wall goes
                        double from = cuts[0], to = cuts[count]; int steps = (int)Math.Round((to - from) / 0.5); int[] rail = new int[steps]; double[] deep = new double[steps];
                        for (int s = 0; s < steps; s++)
                        {
                            double at = from + (s + 0.5) * 0.5; int c = 0; while (c < count - 1 && at > cuts[c + 1]) c++; int ci = alongZ ? g.Cell[inside, c] : g.Cell[c, inside]; if (ci < 0) continue;
                            int co = outside < 0 || outside >= lines.Count - 1 ? -1 : alongZ ? g.Cell[outside, c] : g.Cell[c, outside]; if (co >= 0) continue;
                            double[] near = frame.Point(alongZ ? new double[] { lines[line] + side * 0.7, g.Y + 2.2, at } : new double[] { at, g.Y + 2.2, lines[line] + side * 0.7 }), far = frame.Point(alongZ ? new double[] { lines[line] + side * 2.4, g.Y + 2.2, at } : new double[] { at, g.Y + 2.2, lines[line] + side * 2.4 });
                            double below = g.Y - depth; bool level = false; foreach (WardPiece f in floors) { double? t = TopAt(f, near[0], near[2]); if (t == null) t = TopAt(f, far[0], far[2]); if (t == null) continue; if (Math.Abs(t.Value - g.Y) < 1.7) level = true; else if (t.Value < g.Y) below = Math.Max(below, t.Value - Slab); }
                            if (!level) deep[s] = Math.Round((g.Y - Slab - below) * 2) / 2; bool blocked = false; foreach (WardPiece w in walls) if (Holds(w, near, 0.1)) { blocked = true; break; }
                            bool open = false; double[] body = frame.Point(alongZ ? new double[] { lines[line], g.Y + 2, at } : new double[] { at, g.Y + 2, lines[line] }); foreach (WardPiece v in Passages) if (Holds(v, body, 0.05)) { open = true; break; }
                            rail[s] = rails && !level && !blocked && !open && Walked(g.Kinds[ci]) ? 1 : 0;
                        }
                        for (int s = 0; s < steps; ) { int e = s; while (e < steps && rail[e] == rail[s]) e++; double a = from + s * 0.5, b = from + e * 0.5, at = lines[line] - side * 0.35; if (rail[s] == 1 && b - a > 0.9) Curtain("RAIL", g.Name, alongZ ? at : a, alongZ ? a : at, alongZ ? at : b, alongZ ? b : at, g.Y, g.Y + RailHeight, null); s = e; }
                        for (int s = 0; s < steps; )
                        {
                            int e = s; while (e < steps && deep[e] == deep[s]) e++; double a = from + s * 0.5, b = from + e * 0.5, at = lines[line];
                            if (deep[s] > 0.4 && b - a > 0.4) { Dictionary<string, object> q = Plain("look", "retain"); q["out"] = (side > 0 ? "+" : "-") + (alongZ ? "x" : "z"); double lo = Math.Min(at + side * 0.3, at - side * 1.7), hi = Math.Max(at + side * 0.3, at - side * 1.7); if (alongZ) Box("WALL", g.Name + "Wall", lo, hi, g.Y - Slab - deep[s], g.Y - Slab, a, b, q); else Box("WALL", g.Name + "Wall", a, b, g.Y - Slab - deep[s], g.Y - Slab, lo, hi, q); }
                            s = e;
                        }
                    }
            }
        }
        // posts that would stand in a way, and then the furniture
        Pieces.RemoveAll(delegate(WardPiece p) { if (p.Name != "Post") return false; double[] foot = p.F.Point(new double[] { 0, -p.Y + 1.5, 0 }); foreach (WardPiece v in Passages) if (Holds(v, foot, 0.4)) return true; return false; }); Grant(); FindBounds();
    }

    // --- how much ground there is ----------------------------------------------------------------------------------------

    // Square studs one can stand on: tops of floors and ramps, without what houses and walls take, in cells of 2 studs;
    // floors one above the other count once each, floors that overlap at one height count once.
    public double Area()
    {
        HashSet<long> cells = new HashSet<long>(); List<WardPiece> solid = Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "HOUSE" || p.Kind == "WALL" || p.Kind == "BOX" && p.Y > 1; });
        foreach (WardPiece p in Pieces)
        {
            if (p.Kind != "FLOOR" && p.Kind != "RAMP") continue; double[] r = p.Reach(0);
            for (double x = Math.Floor((p.F.O[0] - r[0]) / 2) * 2 + 1; x < p.F.O[0] + r[0]; x += 2) for (double z = Math.Floor((p.F.O[2] - r[2]) / 2) * 2 + 1; z < p.F.O[2] + r[2]; z += 2)
                {
                    double? y = TopAt(p, x, z); if (y == null) continue; long key = ((long)(x + 4000) << 40) | ((long)(z + 4000) << 20) | (long)Math.Round((y.Value + 1000) / 4); if (cells.Contains(key)) continue; bool taken = false; double[] at = { x, y.Value + 2.5, z };
                    foreach (WardPiece s in solid) if (Holds(s, at, 0)) { taken = true; break; } if (!taken) cells.Add(key);
                }
        }
        return cells.Count * 4.0;
    }
}

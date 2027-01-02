// Rock: the mass of the islands (WORLD-04 A and B): stratified rock with grass on its shoulders and closed, tapering
// undersides, grown under whatever the plans of the open wards say stands on rock. It is one field of cubes of 4 studs for
// the whole city: Roblox Terrain in the game (RockTerrain.luau), so one can land on it, and a mesh in the sketches.
//   ground   floors marked `rock`, and the rects of src/gt002/art/rock.json (the founding block)
//   filled   the gaps between terraces of one island become hillside
//   carved   the space over every floor, every covered way, and all around the wards of The Divide and Downtown
// The same plans always give the same rock. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Web.Script.Serialization;

public class Rock
{
    public const double Cell = 4; public int NX, NY, NZ; public double X0, Y0, Z0; public byte[] Full, Kind; // occupancy 0..250 and material
    public const byte Stone = 1, Dark = 2, Light = 3, Grass = 4, Leaf = 5, Soil = 7, Crag = 8; // the engine lets blades grow out of Grass alone
    double[] top, inner, thick, refer; bool[] region, foot; int cols;
    public int Solid;

    // --- noise --------------------------------------------------------------------------------------------------------

    static double Hash(int x, int y, int z) { uint h = (uint)(x * 374761393 + y * 668265263 + z * 2147483629); h = (h ^ (h >> 13)) * 1274126177u; return ((h ^ (h >> 16)) & 0xffffff) / 16777215.0; }
    static double Smooth(double t) { return t * t * (3 - 2 * t); }
    public static double Noise(double x, double y, double z)
    {
        int i = (int)Math.Floor(x), j = (int)Math.Floor(y), k = (int)Math.Floor(z); double u = Smooth(x - i), v = Smooth(y - j), w = Smooth(z - k), r = 0;
        for (int a = 0; a < 2; a++) for (int b = 0; b < 2; b++) for (int c = 0; c < 2; c++) r += Hash(i + a, j + b, k + c) * (a == 0 ? 1 - u : u) * (b == 0 ? 1 - v : v) * (c == 0 ? 1 - w : w); return r * 2 - 1;
    }

    int Col(int i, int k) { return k * NX + i; }
    int At(int i, int j, int k) { return (j * NZ + k) * NX + i; }

    // --- building -------------------------------------------------------------------------------------------------------

    static double D(object v) { return Convert.ToDouble(v); }
    static double[] Row(object v) { object[] a = (object[])v; double[] r = new double[a.Length]; for (int i = 0; i < r.Length; i++) r[i] = D(a[i]); return r; }

    public static Rock Grow(string root, List<WardPlan> open, List<WardPlan> others)
    {
        foreach (WardPlan p in open) if (p.OnIsle) return GrowIsle(p.Land, open);
        JavaScriptSerializer json = new JavaScriptSerializer(); Dictionary<string, object> extra = (Dictionary<string, object>)json.DeserializeObject(File.ReadAllText(Path.Combine(root, "src/gt002/art/rock.json"), Encoding.UTF8));
        List<WardPiece> ground = new List<WardPiece>(), walls = new List<WardPiece>(), room = new List<WardPiece>(), around = new List<WardPiece>(); List<double[]> islets = new List<double[]>();
        foreach (object item in (object[])extra["ground"]) { double[] b = Row(item); ground.Add(Block(b[0], b[1], b[4] - 1, b[4], b[2], b[3])); }
        foreach (object item in (object[])extra["islets"]) islets.Add(Row(item));
        foreach (WardPlan plan in open)
        {
            foreach (WardPiece p in plan.Pieces) { bool floor = p.Kind == "FLOOR" || p.Kind == "RAMP"; if (floor && WardPlan.Str(p.More, "rock", "") == "True") ground.Add(p); if (floor || p.Kind == "ZONE") room.Add(p); if (p.Kind == "WALL" && p.Look == "retain" && p.Y > 2) walls.Add(p); }
            islets.AddRange(plan.Islets); foreach (WardGate g in plan.Gates) room.Add(g.Box);
        }
        foreach (WardPlan plan in others) foreach (WardPiece p in plan.Pieces) if (p.Solid) around.Add(p);
        Rock r = new Rock(); double[] low = { 1e9, 1e9, 1e9 }, high = { -1e9, -1e9, -1e9 };
        foreach (WardPiece p in ground) { double[] q = p.Reach(0); for (int a = 0; a < 3; a++) { low[a] = Math.Min(low[a], p.F.O[a] - q[a]); high[a] = Math.Max(high[a], p.F.O[a] + q[a]); } }
        foreach (double[] s in islets) { low[0] = Math.Min(low[0], s[0] - s[3]); high[0] = Math.Max(high[0], s[0] + s[3]); low[2] = Math.Min(low[2], s[2] - s[3]); high[2] = Math.Max(high[2], s[2] + s[3]); low[1] = Math.Min(low[1], s[1] - s[4]); high[1] = Math.Max(high[1], s[1]); }
        r.X0 = Math.Floor((low[0] - 60) / 16) * 16; r.Z0 = Math.Floor((low[2] - 60) / 16) * 16; r.Y0 = Math.Floor((low[1] - 330) / 16) * 16; r.NX = (int)((high[0] + 60 - r.X0) / Cell) + 1; r.NZ = (int)((high[2] + 60 - r.Z0) / Cell) + 1; r.NY = (int)((high[1] + 24 - r.Y0) / Cell) + 1; r.cols = r.NX * r.NZ;
        r.Columns(ground, walls); r.Fill(islets, D(extra["low"])); foreach (WardPiece p in room) r.Carve(p, 2.5, p.Kind == "ZONE" ? 1 : 15, 0); foreach (WardPiece p in around) r.Carve(p, 11, 11, 11);
        foreach (object item in (object[])extra["carve"]) { double[] b = Row(item); r.Carve(Block(b[0], b[1], b[2], b[3], b[4], b[5]), 0, 0, 0); }
        r.Loose(); r.Dress(); return r;
    }
    // The one island of GT-RESET-01: its ground comes from Isle.cs; here it gets its body, its cliffs and its water.
    static Rock GrowIsle(Isle o, List<WardPlan> open)
    {
        List<WardPiece> room = new List<WardPiece>(); List<double[]> islets = new List<double[]>(); foreach (WardPlan plan in open) { foreach (WardPiece p in plan.Pieces) if (p.Kind == "FLOOR" || p.Kind == "RAMP" || p.Kind == "ZONE" || p.Kind == "HOLLOW") room.Add(p); islets.AddRange(plan.Islets); foreach (WardGate g in plan.Gates) room.Add(g.Box); }
        double high = 0; foreach (double h in o.Height) high = Math.Max(high, h); foreach (double[] s in islets) high = Math.Max(high, s[1]); Rock r = new Rock(); r.X0 = o.X0; r.Z0 = o.Z0; r.Y0 = -272; r.NX = o.NX; r.NZ = o.NZ; r.NY = (int)((high + 24 - r.Y0) / Cell) + 1; r.cols = r.NX * r.NZ; r.land = o;
        r.region = o.Land; r.top = o.Height; r.inner = o.Inner; r.foot = new bool[r.cols]; r.isle = new int[r.cols]; r.thick = new double[r.cols]; r.refer = new double[r.cols]; r.deepest = new List<double>(new double[] { 0, o.Most() });
        for (int c = 0; c < r.cols; c++) if (o.Land[c]) { r.isle[c] = 1; r.refer[c] = o.Refer(o.Height[c]); }
        r.Fill(islets, -262); foreach (WardPiece p in room) r.Carve(p, p.Kind == "HOLLOW" ? 0 : 1.2, p.Kind == "ZONE" || p.Kind == "HOLLOW" ? 0.5 : 13, 0);
        foreach (WardPiece p in room) if (p.Kind == "FLOOR" || p.Kind == "RAMP") r.Pare(p);
        object carve; if (o.Raw.TryGetValue("carve", out carve)) foreach (object item in (object[])carve) { double[] b = Row(item); r.Carve(Block(b[0], b[1], b[2], b[3], b[4], b[5]), 0, 0, 0); } // under what brings its own floor
        r.Clear(); r.Loose(); r.Dress(); r.Clothe(); return r;
    }
    Isle land;
    // The rock rounds itself up into the wall of the chamber: from a step above its foot it stays behind the blind arcade, and on
    // the garden's side it stays behind the clouds that one sees through the arches, all the way up to the soil.
    void Clear()
    {
        if (!land.Open) return;
        for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++)
            {
                double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell, shell = land.Shell(x, z); bool garden = shell > 1 && shell <= 1.22 && land.North(z) > 0.3; if (shell > 1 && !garden) continue;
                for (int j = Math.Max(0, (int)((land.Foot + (garden ? 14 : 6) - Y0) / Cell)); j < NY; j++) { if (garden && Y0 + (j + 0.5) * Cell > land.Foot + 44.5) break; Full[At(i, j, k)] = 0; }
            }
    }
    // Grass on gentle ground and down to the water, bare rock where it is steep, and the water itself. Under a floor nothing grows,
    // and along a path the lawn is worn down to moss and earth (board S061-V06 TRANSITION).
    void Clothe()
    {
        int layer = NX * NZ; for (int k = 1; k + 1 < NZ; k++) for (int i = 1; i + 1 < NX; i++)
            {
                int c = Col(i, k); if (!region[c]) continue; double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell, slope = Math.Sqrt(Math.Pow(top[c + 1] - top[c - 1], 2) + Math.Pow(top[c + NX] - top[c - NX], 2)) / (2 * Cell), n = Noise(x / 27, 4, z / 27), wood = Noise(x / 62, 31, z / 62); bool shore = false; for (int b = -2; b <= 2 && !shore; b++) for (int a = -2; a <= 2 && !shore; a++) { int e = c + a + b * NX; if (e >= 0 && e < cols && land.Wet[e] != 0) shore = true; }
                byte kind = slope > 1.55 + 0.35 * n ? Crag : shore || wood > 0.3 || slope > 0.95 ? Leaf : Grass; double edge = land.Edge(c), worn = Noise(x / 11, 7, z / 11) + 0.4 * Noise(x / 4.7, 9, z / 4.7); if (kind != Crag && !shore && (edge < 2.4 || edge < 5.6 && worn > 0.12 || land.Built(c))) kind = edge < 1.6 || worn > 0.02 ? Soil : Leaf; int j1 = Math.Min(NY - 1, (int)((top[c] - Y0) / Cell) + 1); for (int j = j1; j >= Math.Max(0, j1 - 3); j--) { int at = At(i, j, k); if (Full[at] > 0 && Kind[at] != Water && (Kind[at] >= Grass || kind >= Grass && Y0 + (j + 1) * Cell > top[c] - 5)) Kind[at] = kind; } // the engine mixes in what lies right under the top
                if (land.Wet[c] == 0) continue; double level = land.WaterY[c]; for (int j = 0; j < NY; j++) { double y = Y0 + j * Cell; int at = At(i, j, k); if (y >= level || y + Cell < top[c] - 0.5 || Kind[at] == Water && Full[at] > 0) continue; double solid = Full[at] / 250.0, wet = Math.Min(1, (level - y) / Cell); if (wet <= solid + 0.05) continue; if (solid > 0.5) continue; Full[at] = (byte)(wet * 250); Kind[at] = Water; }
            }
    }
    public const byte Water = 6;
    static WardPiece Block(double x0, double x1, double y0, double y1, double z0, double z1) { return new WardPiece { Kind = "BOX", F = KitFrame.Facing((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, 0, false), X = (x1 - x0) / 2, Y = (y1 - y0) / 2, Z = (z1 - z0) / 2 }; }

    // Two passes over the grid: the distance to the nearest column for which `from` holds, in studs, and which one it is.
    double[] Distance(bool[] from, int[] nearest)
    {
        double[] d = new double[cols]; int[] who = nearest ?? new int[cols]; for (int c = 0; c < cols; c++) { d[c] = from[c] ? 0 : 1e9; who[c] = c; }
        for (int round = 0; round < 2; round++) for (int pass = 0; pass < 2; pass++)
                for (int n = 0; n < cols; n++)
                {
                    int c = pass == 0 ? n : cols - 1 - n, i = c % NX, k = c / NX, s = pass == 0 ? -1 : 1;
                    for (int q = 0; q < 4; q++) { int a = i + (q == 0 ? s : q == 1 ? 0 : q == 2 ? s : -s), b = k + (q == 0 ? 0 : s); if (a < 0 || b < 0 || a >= NX || b >= NZ) continue; int e = Col(a, b); if (d[e] > 1e8) continue; int w = who[e]; double dx = (i - w % NX) * Cell, dz = (k - w / NX) * Cell, l = Math.Sqrt(dx * dx + dz * dz); if (l < d[c]) { d[c] = l; who[c] = w; } }
                }
        return d;
    }

    void Columns(List<WardPiece> ground, List<WardPiece> walls)
    {
        foot = new bool[cols]; top = new double[cols]; for (int c = 0; c < cols; c++) top[c] = -1e9;
        foreach (WardPiece p in ground)
        {
            double[] q = p.Reach(0); int i0 = (int)((p.F.O[0] - q[0] - X0) / Cell), i1 = (int)((p.F.O[0] + q[0] - X0) / Cell), k0 = (int)((p.F.O[2] - q[2] - Z0) / Cell), k1 = (int)((p.F.O[2] + q[2] - Z0) / Cell);
            for (int k = k0; k <= k1; k++) for (int i = i0; i <= i1; i++) { double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell; double? y = WardPlan.TopAt(p, x, z); if (y == null) continue; int c = Col(i, k); foot[c] = true; top[c] = Math.Max(top[c], y.Value - 4.2); }
        }
        // Before a retaining wall the hillside begins at its foot, so that its arches are seen; behind it the rock stays clear of it.
        double[] sill = new double[cols]; for (int c = 0; c < cols; c++) sill[c] = 1e9;
        foreach (WardPiece p in walls)
        {
            string way = WardPlan.Str(p.More, "out", "+z"); bool ends = way[1] == 'x'; double sign = way[0] == '+' ? 1 : -1, deep = ends ? p.X : p.Z, half = ends ? p.Z : p.X, foot0 = p.F.O[1] - p.Y + 1.5, head = p.F.O[1] + p.Y; double[] q = p.Reach(12);
            int i0 = Math.Max(0, (int)((p.F.O[0] - q[0] - X0) / Cell)), i1 = Math.Min(NX - 1, (int)((p.F.O[0] + q[0] - X0) / Cell)), k0 = Math.Max(0, (int)((p.F.O[2] - q[2] - Z0) / Cell)), k1 = Math.Min(NZ - 1, (int)((p.F.O[2] + q[2] - Z0) / Cell));
            for (int k = k0; k <= k1; k++) for (int i = i0; i <= i1; i++)
                {
                    double[] l = p.Local(new double[] { X0 + (i + 0.5) * Cell, p.F.O[1], Z0 + (k + 0.5) * Cell }); double out_ = (ends ? l[0] : l[2]) * sign - deep, along = Math.Abs(ends ? l[2] : l[0]) - half; int c = Col(i, k); if (out_ < -5 || out_ > 9 || along > (out_ > 0 ? 3 : 0)) continue; double toe = Math.Max(foot0, head - 15 - 5 * Noise(i / 9.0, 21, k / 9.0));
                    if (foot[c]) { if (top[c] > toe && top[c] < p.F.O[1] + p.Y + 2) top[c] = toe; } else sill[c] = Math.Min(sill[c], toe);
                }
        }
        int[] near = new int[cols]; double[] away = Distance(foot, near); const double close = 34; bool[] wide = new bool[cols], outside = new bool[cols]; for (int c = 0; c < cols; c++) { wide[c] = away[c] < close; outside[c] = !wide[c]; }
        double[] back = Distance(outside, null); region = new bool[cols]; for (int c = 0; c < cols; c++) { double x = c % NX, z = c / NX, more = 11 + 6 * Noise(x / 9, 3, z / 9) + 4 * Noise(x / 3.5, 7, z / 3.5); region[c] = foot[c] || wide[c] && back[c] > close - more; }
        // hillside: between terraces the height goes over from one to the other; at the rim it falls off
        double[] h = new double[cols]; for (int c = 0; c < cols; c++) h[c] = foot[c] ? top[c] : sill[c] < 1e8 ? sill[c] : top[near[c]];
        for (int round = 0; round < 260; round++) { double[] next = (double[])h.Clone(); for (int c = 0; c < cols; c++) { if (foot[c] || !wide[c] || sill[c] < 1e8) continue; double sum = 0; int n = 0; foreach (int e in new int[] { c - 1, c + 1, c - NX, c + NX }) if (e >= 0 && e < cols && wide[e]) { sum += h[e]; n++; } if (n > 0) next[c] = sum / n; } h = next; }
        bool[] beyond = new bool[cols]; for (int c = 0; c < cols; c++) beyond[c] = !region[c]; inner = Distance(beyond, null);
        for (int c = 0; c < cols; c++) if (region[c] && !foot[c]) top[c] = h[c] - (sill[c] < 1e8 ? 0 : 5 * (1 - Math.Exp(-away[c] / 7))) - 6 * Math.Exp(-inner[c] / 5) + 1.8 * Noise(c % NX / 2.7, 11, c / NX / 2.7);
        // islands: how far in their middle is, and how high they stand
        int[] island = new int[cols]; int count = 0; List<double> most = new List<double>(); List<List<double>> tops = new List<List<double>>(); most.Add(0); tops.Add(null);
        for (int c = 0; c < cols; c++) if (region[c] && island[c] == 0) { count++; most.Add(0); tops.Add(new List<double>()); Queue<int> line = new Queue<int>(); line.Enqueue(c); island[c] = count; while (line.Count > 0) { int a = line.Dequeue(); most[count] = Math.Max(most[count], inner[a]); if (foot[a]) tops[count].Add(top[a]); foreach (int e in new int[] { a - 1, a + 1, a - NX, a + NX }) if (e >= 0 && e < cols && region[e] && island[e] == 0) { island[e] = count; line.Enqueue(e); } } }
        thick = new double[cols]; refer = new double[cols]; double[] low = new double[count + 1]; for (int n = 1; n <= count; n++) { tops[n].Sort(); low[n] = tops[n].Count == 0 ? 0 : tops[n][tops[n].Count / 6]; }
        for (int c = 0; c < cols; c++) if (region[c]) { int n = island[c]; thick[c] = Math.Max(26, Math.Min(250, most[n] * 1.75)); refer[c] = low[n] + (Math.Min(top[c], h[c]) - low[n]) * 0.55; middle[c % NX + ":" + c / NX] = 0; }
        middle.Clear(); deepest = most; isle = island;
    }
    Dictionary<string, int> middle = new Dictionary<string, int>(); List<double> deepest; int[] isle;

    // How thick the rock is `d` studs in from the rim of its island, before the ledges.
    double Under(int c, double d, double x, double z)
    {
        if (d <= 0) return 0; if (land != null) return land.Keel(x, z, 0, d, deepest[1]); double t = Math.Min(1, d / deepest[isle[c]]), lumps = 0.78 + 0.34 * Noise(x / 74, 1.5, z / 74) + 0.2 * Noise(x / 31, 4.5, z / 31); return Math.Min(30, 8 + d * 2.2) + thick[c] * Math.Pow(t, 0.8) * Math.Max(0.3, lumps);
    }
    static double Ledge(double y, double x, double z) { double band = y / 13 + 0.35 * Noise(x / 90, 2, z / 90); int n = (int)Math.Floor(band); double f = band - n, a = Hash(n, 5, 1), b = Hash(n + 1, 5, 1), t = f < 0.7 ? 0 : (f - 0.7) / 0.3; return (a + (b - a) * t) * 13; }

    void Fill(List<double[]> islets, double lowest)
    {
        Full = new byte[NX * NY * NZ]; Kind = new byte[NX * NY * NZ];
        Parallel.For(0, NZ, delegate(int k)
        {
            for (int i = 0; i < NX; i++)
            {
                int c = Col(i, k); if (!region[c]) continue; double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell; int j1 = Math.Min(NY - 1, (int)((top[c] - Y0) / Cell));
                for (int j = j1; j >= 0; j--)
                {
                    double y = Y0 + (j + 0.5) * Cell; if (y < lowest) break; double deep = refer[c] - y, over = (top[c] - (Y0 + j * Cell)) / Cell;
                    double cut = Math.Max(0, Ledge(y, x, z) * Math.Min(1, Math.Max(0, (top[c] - y - 6) / 14)) + 3.5 * Noise(x / 11, y / 9, z / 11)), rest = Under(c, inner[c] - cut, x, z) - deep; if (land != null) rest = Math.Min(rest, 5 + 3 * Math.Max(0, inner[c] - 6) - (top[c] - y)); // at the rim a thin edge: before it hang the cliffs of IsleRim.cs
                    double full = Math.Min(over, rest / Cell + 0.5); if (full <= 0.02) { if (deep > 40 && rest < -60) break; continue; } Full[At(i, j, k)] = (byte)Math.Round(Math.Min(1, full) * 250);
                }
            }
        });
        foreach (double[] s in islets)
        {
            int i0 = Math.Max(0, (int)((s[0] - s[3] * 1.3 - X0) / Cell)), i1 = Math.Min(NX - 1, (int)((s[0] + s[3] * 1.3 - X0) / Cell)), k0 = Math.Max(0, (int)((s[2] - s[3] * 1.3 - Z0) / Cell)), k1 = Math.Min(NZ - 1, (int)((s[2] + s[3] * 1.3 - Z0) / Cell)), j0 = Math.Max(0, (int)((s[1] - s[4] * 1.2 - Y0) / Cell)), jt = Math.Min(NY - 1, (int)((s[1] - Y0) / Cell));
            for (int j = j0; j <= jt; j++) for (int k = k0; k <= k1; k++) for (int i = i0; i <= i1; i++)
                    {
                        double x = X0 + (i + 0.5) * Cell, y = Y0 + (j + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell, t = Math.Max(0, (s[1] - y) / s[4]), r = s[3] * Math.Pow(Math.Max(0, 1 - t), 0.62) * (1 + 0.22 * Noise(x / 17, y / 21, z / 17)) - Ledge(y, x, z) * 0.32 * Math.Min(1, t * 6), d = Math.Sqrt((x - s[0]) * (x - s[0]) + (z - s[2]) * (z - s[2]));
                        double full = Math.Min((r - d) / Cell + 0.5, (s[1] + 1.5 * Noise(x / 13, 3, z / 13) - (Y0 + j * Cell)) / Cell); if (full <= 0.02) continue; int a = At(i, j, k); Full[a] = Math.Max(Full[a], (byte)Math.Round(Math.Min(1, full) * 250));
                    }
        }
    }

    // Takes away what is inside a piece, `side` studs around it, `up` above its middle plane and `down` below.
    void Carve(WardPiece p, double side, double up, double down)
    {
        double[] q = p.Reach(Math.Max(side, Math.Max(up, down))); int i0 = Math.Max(0, (int)((p.F.O[0] - q[0] - X0) / Cell)), i1 = Math.Min(NX - 1, (int)((p.F.O[0] + q[0] - X0) / Cell)), j0 = Math.Max(0, (int)((p.F.O[1] - q[1] - Y0) / Cell)), j1 = Math.Min(NY - 1, (int)((p.F.O[1] + q[1] - Y0) / Cell)), k0 = Math.Max(0, (int)((p.F.O[2] - q[2] - Z0) / Cell)), k1 = Math.Min(NZ - 1, (int)((p.F.O[2] + q[2] - Z0) / Cell)); bool floor = p.Kind == "FLOOR" || p.Kind == "RAMP";
        for (int j = j0; j <= j1; j++) for (int k = k0; k <= k1; k++) for (int i = i0; i <= i1; i++)
                {
                    int a = At(i, j, k); if (Full[a] == 0) continue; double[] l = p.Local(new double[] { X0 + (i + 0.5) * Cell, Y0 + (j + 0.5) * Cell, Z0 + (k + 0.5) * Cell }); if (Math.Abs(l[0]) > p.X + side || Math.Abs(l[2]) > p.Z + side || l[1] > p.Y + up) continue;
                    if (floor && down == 0) { double above = (l[1] + p.Y + 1.4) / Cell; if (above <= -0.5) continue; Full[a] = (byte)Math.Min((int)Full[a], (int)(Math.Max(0, 0.5 - above) * 250)); } else if (l[1] >= -p.Y - down) Full[a] = 0;
                }
    }

    // The engine draws the ground evenly from one cell to the next: a bank that begins right behind a wall comes in over the floor.
    // So the first cells around a floor end a little under it.
    void Pare(WardPiece p)
    {
        double[] q = p.Reach(13); int i0 = Math.Max(0, (int)((p.F.O[0] - q[0] - X0) / Cell)), i1 = Math.Min(NX - 1, (int)((p.F.O[0] + q[0] - X0) / Cell)), j0 = Math.Max(0, (int)((p.F.O[1] - q[1] - Y0) / Cell)), j1 = Math.Min(NY - 1, (int)((p.F.O[1] + q[1] - Y0) / Cell)), k0 = Math.Max(0, (int)((p.F.O[2] - q[2] - Z0) / Cell)), k1 = Math.Min(NZ - 1, (int)((p.F.O[2] + q[2] - Z0) / Cell));
        for (int j = j0; j <= j1; j++) for (int k = k0; k <= k1; k++) for (int i = i0; i <= i1; i++)
                {
                    int a = At(i, j, k); if (Full[a] == 0) continue; double[] l = p.Local(new double[] { X0 + (i + 0.5) * Cell, Y0 + (j + 0.5) * Cell, Z0 + (k + 0.5) * Cell }); double out_ = Math.Max(Math.Abs(l[0]) - p.X, Math.Abs(l[2]) - p.Z); if (out_ > 3.8 || l[1] > p.Y + 13) continue;
                    double above = (l[1] - p.Y + (out_ < 2 ? 2.3 : 1.5)) / Cell; if (above > -0.5) Full[a] = (byte)Math.Min((int)Full[a], (int)(Math.Max(0, 0.5 - above) * 250));
                }
    }

    // Crumbs that hang in the air by themselves go away.
    void Loose()
    {
        int[] seen = new int[Full.Length]; int mark = 0; int[] steps = { 1, -1, NX, -NX, NX * NZ, -NX * NZ };
        for (int s = 0; s < Full.Length; s++)
        {
            if (Full[s] < 60 || seen[s] != 0) continue; mark++; List<int> all = new List<int>(); all.Add(s); seen[s] = mark; for (int h = 0; h < all.Count; h++) foreach (int d in steps) { int t = all[h] + d; if (t >= 0 && t < Full.Length && Full[t] >= 60 && seen[t] == 0) { seen[t] = mark; all.Add(t); } }
            if (all.Count < 90) foreach (int a in all) Full[a] = 0;
        }
        for (int s = 0; s < Full.Length; s++) if (Full[s] > 0 && Full[s] < 60) { bool held = false; foreach (int d in steps) { int t = s + d; if (t >= 0 && t < Full.Length && Full[t] >= 60) held = true; } if (!held) Full[s] = 0; }
    }

    void Dress()
    {
        int layer = NX * NZ; Solid = 0;
        for (int j = 0; j < NY; j++) for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++)
                {
                    int a = At(i, j, k); if (Full[a] == 0) continue; Solid++; double x = X0 + i * Cell, y = Y0 + j * Cell, z = Z0 + k * Cell; int band = (int)Math.Floor(y / 17 + 1.1 * Noise(x / 70, 2, z / 70) + 0.3 * Noise(x / 21, 5, z / 21)); double h = 0.49 + 0.3 * (Hash(band, 9, 2) - 0.5) + 0.62 * Noise(x / 52, y / 34, z / 52) + 0.34 * Noise(x / 17, y / 11, z / 17); byte kind = h < 0.3 ? Dark : h > 0.7 ? Light : Stone;
                    bool sky = true; for (int up = 1; up <= 7 && sky; up++) if (a + layer * up < Full.Length && Full[a + layer * up] > 120) sky = up == 1 && false; int c = Col(i, k);
                    if (sky && (a + layer >= Full.Length || Full[a + layer] < 60)) { bool under = foot[c] && y > top[c] - 6; if (kind == Light) kind = Stone; if (!under) kind = region[c] && y > top[c] - 9 ? Grass : Noise(x / 15, y / 15, z / 15) > -0.3 ? Leaf : kind; } Kind[a] = kind;
                }
        Hang(layer);
    }

    // What grows on a ledge hangs over its lip: a few cubes down the face of the rock, more in some places than in others.
    void Hang(int layer)
    {
        List<int> green = new List<int>(); for (int k = 1; k < NZ - 1; k++) for (int j = 1; j < NY; j++) for (int i = 1; i < NX - 1; i++) { int a = At(i, j, k); if (Full[a] == 0 || Kind[a] != Leaf && Kind[a] != Grass) continue; if (Full[At(i - 1, j, k)] == 0 || Full[At(i + 1, j, k)] == 0 || Full[At(i, j, k - 1)] == 0 || Full[At(i, j, k + 1)] == 0) green.Add(a); }
        foreach (int a in green) { int j = a / layer; double x = a % layer, n = Noise(x / 7.3, 3, j / 9.0) + 0.5 * Noise(x / 2.9, 8, j / 5.0); int deep = (int)Math.Round(1 + 7 * n); for (int d = 1; d <= deep && a - layer * d >= 0; d++) { int b = a - layer * d; if (Full[b] == 0 || Kind[b] == Grass) break; Kind[b] = Leaf; } }
    }

    // --- output --------------------------------------------------------------------------------------------------------------

    // Workspace.Terrain.SmoothGrid: a version and the size of a chunk (2 to the 5th), then the chunks of 32 x 32 x 32 cubes: how far
    // each is from the one before (x, y, z, their bytes interleaved, high first) and its runs: material, 0x40 when an
    // occupancy follows, 0x80 when a length follows. In a chunk y goes slowest and x fastest.
    static readonly byte[] Materials = { 0, 3, 3, 3, 2, 19, 1, 14, 8 }; // air, slate under the island (from afar rock turns into scales there, sandstone and limestone into stripes), grass, leafy grass, water, ground, rock in the light
    public byte[] SmoothGrid()
    {
        MemoryStream m = new MemoryStream(); m.WriteByte(1); m.WriteByte(5); int ox = (int)(X0 / Cell), oy = (int)(Y0 / Cell), oz = (int)(Z0 / Cell); int[] last = new int[3];
        for (int cx = Down(ox); cx <= Down(ox + NX - 1); cx++) for (int cy = Down(oy); cy <= Down(oy + NY - 1); cy++) for (int cz = Down(oz); cz <= Down(oz + NZ - 1); cz++)
                {
                    int[] codes = new int[32768]; bool any = false; int n = 0; for (int y = 0; y < 32; y++) for (int z = 0; z < 32; z++) for (int x = 0; x < 32; x++, n++) { int i = cx * 32 + x - ox, j = cy * 32 + y - oy, k = cz * 32 + z - oz; if (i < 0 || j < 0 || k < 0 || i >= NX || j >= NY || k >= NZ) continue; int a = At(i, j, k); if (Full[a] < 6) continue; any = true; codes[n] = Materials[Kind[a]] << 8 | Math.Max(1, (int)Math.Round(Full[a] * 255 / 250.0)); }
                    if (!any) continue; int[] to = { cx, cy, cz }; for (int b = 3; b >= 0; b--) for (int c = 0; c < 3; c++) m.WriteByte((byte)((to[c] - last[c]) >> (8 * b))); last = to;
                    for (int at = 0; at < codes.Length; ) { int len = 1; while (at + len < codes.Length && len < 256 && codes[at + len] == codes[at]) len++; int mat = codes[at] >> 8, full = codes[at] & 255; bool part = mat != 0 && full < 255; m.WriteByte((byte)(mat | (part ? 0x40 : 0) | (len > 1 ? 0x80 : 0))); if (part) m.WriteByte((byte)full); if (len > 1) m.WriteByte((byte)(len - 1)); at += len; }
                }
        return m.ToArray();
    }
    static int Down(int v) { return (int)Math.Floor(v / 32.0); }

    // The same mass from cubes four times as large, a little inside the real one.
    public void DrawFar(CityKit kit)
    {
        const int n = 4; Rock r = new Rock { NX = NX / n + 3, NY = NY / n + 3, NZ = NZ / n + 3, scale = n }; r.X0 = X0 - n * Cell; r.Y0 = Y0 - n * Cell; r.Z0 = Z0 - n * Cell; r.Full = new byte[r.NX * r.NY * r.NZ]; r.Kind = new byte[r.Full.Length];
        for (int j = 1; j < r.NY; j++) for (int k = 1; k < r.NZ; k++) for (int i = 1; i < r.NX; i++)
                {
                    int sum = 0; int[] kinds = new int[9]; for (int b = 0; b < n; b++) for (int c = 0; c < n; c++) for (int a = 0; a < n; a++) { int x = (i - 1) * n + a, y = (j - 1) * n + b, z = (k - 1) * n + c; if (x >= NX || y >= NY || z >= NZ) continue; int at = At(x, y, z); sum += Full[at]; if (Full[at] > 0) kinds[Kind[at]] += Kind[at] >= Grass ? 5 : 1; }
                    double full = sum / (250.0 * n * n * n); int to = r.At(i, j, k); r.Full[to] = (byte)(Math.Max(0, Math.Min(1, full * 1.15 - 0.3)) * 250); int best = 1; for (int q = 2; q < 9; q++) if (kinds[q] > kinds[best]) best = q; r.Kind[to] = (byte)(best == Soil ? Leaf : best);
                }
        CityKit raw = new CityKit(); r.Draw(raw); foreach (KeyValuePair<string, GltfMesh> e in OldUptown.Flat(raw).Meshes) kit.Meshes[e.Key] = e.Value;
    }
    int scale = 1;

    // The surface as a mesh, for the sketches: one point in every cube that the surface crosses.
    static readonly string[] Looks = { "FarRockMid", "FarRockMid", "FarRockDark", "FarRock", "Lawn", "Lawn", "Water", "Lawn", "FarRockMid" };
    public void Draw(CityKit kit)
    {
        int[] point = new int[Full.Length]; List<double[]> p = new List<double[]>(); int layer = NX * NZ; kit.F = KitFrame.Facing(0, 0, 0, 0, false);
        Func<int, double> v = delegate(int a) { return Full[a] / 250.0 - 0.5; };
        for (int j = 0; j + 1 < NY; j++) for (int k = 0; k + 1 < NZ; k++) for (int i = 0; i + 1 < NX; i++)
                {
                    int a = At(i, j, k), n = 0; double sx = 0, sy = 0, sz = 0; bool some = false, none = false; for (int b = 0; b < 8; b++) if (Full[a + (b & 1) + ((b >> 1) & 1) * layer + ((b >> 2) & 1) * NX] > 125) some = true; else none = true; if (!some || !none) continue;
                    for (int b = 0; b < 8; b++) for (int bit = 1; bit < 8; bit <<= 1) { if ((b & bit) != 0) continue; int e = b | bit; double q = v(a + (b & 1) + ((b >> 1) & 1) * layer + ((b >> 2) & 1) * NX), w = v(a + (e & 1) + ((e >> 1) & 1) * layer + ((e >> 2) & 1) * NX); if (q > 0 == w > 0) continue; double t = q / (q - w); sx += (b & 1) + (bit == 1 ? t : 0); sy += ((b >> 1) & 1) + (bit == 2 ? t : 0); sz += ((b >> 2) & 1) + (bit == 4 ? t : 0); n++; }
                    p.Add(new double[] { X0 + (i + 0.5 + sx / n) * Cell * scale, Y0 + (j + 0.5 + sy / n) * Cell * scale, Z0 + (k + 0.5 + sz / n) * Cell * scale }); point[a] = p.Count;
                }
        for (int j = 1; j + 1 < NY; j++) for (int k = 1; k + 1 < NZ; k++) for (int i = 1; i + 1 < NX; i++)
                {
                    int a = At(i, j, k); bool here = Full[a] > 125; for (int axis = 0; axis < 3; axis++)
                    {
                        int step = axis == 0 ? 1 : axis == 1 ? layer : NX, s1 = axis == 0 ? layer : axis == 1 ? NX : 1, s2 = axis == 0 ? NX : axis == 1 ? 1 : layer; bool there = Full[a + step] > 125; if (here == there) continue;
                        int q0 = point[a - s1 - s2], q1 = point[a - s2], q2 = point[a], q3 = point[a - s1]; if (q0 == 0 || q1 == 0 || q2 == 0 || q3 == 0) continue; double[][] f = here ? new double[][] { p[q0 - 1], p[q1 - 1], p[q2 - 1], p[q3 - 1] } : new double[][] { p[q3 - 1], p[q2 - 1], p[q1 - 1], p[q0 - 1] };
                        kit.Face(Looks[Kind[here ? a : a + step]], f[0], f[1], f[2]); kit.Face(Looks[Kind[here ? a : a + step]], f[0], f[2], f[3]);
                    }
                }
    }
}

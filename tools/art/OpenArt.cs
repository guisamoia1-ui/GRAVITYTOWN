// OpenArt: how a ward under the open sky looks (OpenTown.cs). References opened for it: WORLD-04 A (promenade with teal
// rail and bronze balls, retaining walls with arches and hanging green, viaduct, slate mansards), WORLD-04 B (stone stairs
// with a rail on a plinth, abutments that grow out of the rock) and WORLD-04 C (iron canopy lined with wood and glass,
// brass rings on the rail, shop fronts, slate paving). C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.IO;

public static partial class OldUptown
{
    // A frame on a side of a piece: its front looks out, its origin is on that side. turn: 0 front, 90 right, 180 back, -90 left.
    static KitFrame Side(KitFrame f, double x, double y, double z, double turn)
    {
        double a = turn * Math.PI / 180; double[] o = f.Point(V(x, y, z)), w = f.Turn(V(Math.Sin(a), 0, Math.Cos(a))); return new KitFrame(o[0], o[1], o[2], f.U, w);
    }

    // How many triangles each kind of piece costs; tools/weigh-art.ps1 prints it.
    public static readonly Dictionary<string, int> Weight = new Dictionary<string, int>();
    static int weighed;
    static void Weigh(CityKit k, string kind) { int n = 0; foreach (GltfMesh m in k.Meshes.Values) n += m.Triangles.Count; int was; Weight.TryGetValue(kind, out was); Weight[kind] = was + n - weighed; weighed = n; }

    static CityKit ShellOpen(WardPlan plan)
    {
        weighed = 0;
        CityKit k = new CityKit(); Style s = Styles[plan.StyleName]; k.Seed(plan.Id.Length * 77 + 5);
        foreach (WardPiece p in plan.Pieces)
        {
            if (WardPlan.Str(p.More, "isle", "") == "True") { if (p.Kind == "DRAW") { IsleArt(k, plan, p, s); Weigh(k, "shell " + p.Look); } continue; }
            k.F = p.F; double x = p.X, y = p.Y, z = p.Z; string mat = p.Material == null || p.Material == "" ? null : p.Material, look = p.Look ?? "";
            switch (p.Kind)
            {
                case "FLOOR":
                    if (look == "lawn") { k.Face("Lawn", V(-x, y - 0.35, z), V(x, y - 0.35, z), V(x, y - 0.35, -z), V(-x, y - 0.35, -z)); Verge(k, x, y - 0.35, z); break; }
                    if (look == "way") { Road(k, x, y, z, WardPlan.Num(p.More, "skirt", 3), mat ?? s.Floor, s); break; }
                    k.Box(mat ?? s.Floor, -x, -y, -z, x, y, z, "d"); if (x > 7 && z > 7 && mat == null) Bands(k, x, y, z, s.Trim); break;
                case "RAMP": if (p.More.ContainsKey("stairs")) Steps(k, p, mat ?? s.Floor, s); else Road(k, x, y, z, WardPlan.Num(p.More, "skirt", 3), mat ?? s.Floor, s); break;
                case "ROOF": Canopy(k, p, x, y, z, look, mat, s); break;
                case "WALL": if (look == "retain") Retain(k, p, x, y, z, s); else if (look == "room") RoomWall(k, p, x, y, z, mat ?? s.Wall, s); else WallOf(k, p, x, y, z, look, mat ?? s.Wall, s); break;
                case "RAIL": Balustrade(k, p, s); break;
                case "NET": WellGlass(k, x, y, z); break;
                case "BOX": if (look == "column") IronColumn(k, p, x, y, z, s); else if (look == "pillar") Pillar(k, p, x, y, z, s); else if (look == "attic") Attic(k, x, y, z, mat ?? s.Wall, s); else if (look != "") BoxOf(k, x, y, z, look, mat, s); break;
                case "SPAN": Viaduct(k, p, s); break;
                case "DRAW": Drawn(k, x, y, z, look, mat, s, p); break;
            }
            Weigh(k, "shell " + p.Kind + " " + (p.Kind == "BOX" || p.Kind == "ROOF" || p.Kind == "WALL" || p.Kind == "DRAW" || p.Kind == "FLOOR" ? look : ""));
        }
        FootShade(k, plan); Weigh(k, "shell shade");
        return Finish(k);
    }

    // --- the ground ---------------------------------------------------------------------------------------------------

    // The edge of a lawn: a kerb, and grass and flowers that grow against it and here and there in the middle.
    static void Verge(CityKit k, double x, double y, double z)
    {
        k.Box("Ashlar", -x, y - 0.3, z - 0.55, x, y + 0.42, z, "d"); k.Box("Ashlar", -x, y - 0.3, -z, x, y + 0.42, -z + 0.55, "d"); k.Box("Ashlar", -x, y - 0.3, -z + 0.55, -x + 0.55, y + 0.42, z - 0.55, "dfb"); k.Box("Ashlar", x - 0.55, y - 0.3, -z + 0.55, x, y + 0.42, z - 0.55, "dfb"); if (x < 2 || z < 2) return;
        bool was = k.Small; k.Small = true; int around = (int)((x + z) * 4 / 2.6); for (int i = 0; i < around; i++)
        {
            double t = (i + k.Next() * 0.8) / around * 4 * (x + z), u, w, inset = k.Lot(0.85, 1.5); if (t < 2 * x) { u = -x + t; w = z - inset; } else if (t < 4 * x) { u = -x + t - 2 * x; w = -z + inset; } else if (t < 4 * x + 2 * z) { u = -x + inset; w = -z + t - 4 * x; } else { u = x - inset; w = -z + t - 4 * x - 2 * z; }
            if (Math.Abs(u) > x - 0.7 || Math.Abs(w) > z - 0.7) continue; int kind = k.Pick(9); if (kind == 0) k.Bush(u, y, w, k.Lot(0.45, 0.7), Flowers[k.Pick(4)]); else if (kind == 1) k.Bush(u, y, w, k.Lot(0.45, 0.75), "#a9b6e6"); else k.Grass(u, y, w, k.Lot(0.6, 1.25), kind < 5 ? CityKit.Olive : CityKit.Fresh);
        }
        int inside = Math.Min(60, (int)(x * z / 14)); for (int i = 0; i < inside; i++) k.Grass(k.Lot(-x + 2, x - 2), y, k.Lot(-z + 2, z - 2), k.Lot(0.4, 0.75), i % 3 == 0 ? CityKit.Olive : CityKit.Fresh); k.Small = was;
    }

    // Lighter bands along the edges of a square, as in WORLD-04 C, and one across every 24 studs.
    static void Bands(CityKit k, double x, double y, double z, string trim)
    {
        double h = y + 0.03; Action<double, double, double, double> band = delegate(double a, double b, double c, double d) { k.Face(trim, V(a, h, d), V(b, h, d), V(b, h, c), V(a, h, c)); };
        band(-x + 1.6, x - 1.6, z - 2.8, z - 1.6); band(-x + 1.6, x - 1.6, -z + 1.6, -z + 2.8); band(-x + 1.6, -x + 2.8, -z + 2.8, z - 2.8); band(x - 2.8, x - 1.6, -z + 2.8, z - 2.8);
        int nx = (int)Math.Round((x * 2 - 5.6) / 24), nz = (int)Math.Round((z * 2 - 5.6) / 24);
        for (int i = 1; i < nx; i++) { double u = -x + 2.8 + (x * 2 - 5.6) * i / nx; band(u - 0.35, u + 0.35, -z + 2.8, z - 2.8); } for (int i = 1; i < nz; i++) { double w = -z + 2.8 + (z * 2 - 5.6) * i / nz; band(-x + 2.8, x - 2.8, w - 0.35, w + 0.35); }
    }

    // An avenue: paving, a stone kerb on each side, two narrow bands of brass, and stone flanks.
    static void Road(CityKit k, double x, double y, double z, double skirt, string mat, Style s)
    {
        k.Box(mat, -x, -y, -z, x, y, z, "dlr"); if (x < 3) { k.Box(s.Trim, -x, -y - skirt, -z, x, y - 0.02, z, "tfbd"); return; }
        foreach (double e in new double[] { -1, 1 }) { double a = e < 0 ? -x : x - 1.5, b = e < 0 ? -x + 1.5 : x; k.Box(s.Trim, a, y, -z, b, y + 0.05, z, "dfb"); double c = e * (x - 4.4); if (x > 8) k.Box(s.Trim, c - 0.25, y, -z, c + 0.25, y + 0.03, z, "dfb"); }
        k.Box("Ashlar", -x, -y - skirt, -z, x, y + 0.02, z, "tdfb"); foreach (double e in new double[] { -1, 1 }) k.Box(s.Trim, e < 0 ? -x - 0.35 : x - 0.2, y - 0.9, -z, e < 0 ? -x + 0.2 : x + 0.35, y + 0.1, z, "fb"); if (skirt < 5) k.Box("Ashlar", -x, -y - skirt, -z, x, -y - skirt + 0.1, z, "tfblr");
    }

    static void Steps(CityKit k, WardPiece p, string mat, Style s)
    {
        double rise = p.Tall, l = p.Z * 2, run = Math.Sqrt(Math.Max(0.01, l * l - rise * rise)); double[] w = p.F.W; double flat = Math.Sqrt(w[0] * w[0] + w[2] * w[2]), skirt = WardPlan.Num(p.More, "skirt", 3);
        double[] foot = p.F.Point(V(0, p.Y, -p.Z)); k.F = new KitFrame(foot[0], foot[1], foot[2], V(0, 1, 0), V(w[0] / flat, 0, w[2] / flat)); int n = Math.Max(2, (int)Math.Round(Math.Abs(rise) / 0.8));
        for (int i = 0; i < n; i++)
        {
            double v = rise * (i + 0.5) / n, w0 = run * i / n, w1 = run * (i + 1) / n; k.Box(mat, -p.X, v - 0.8, w0, p.X, v, w1, "lrd" + (rise > 0 ? "f" : "b")); k.Box(s.Trim, -p.X, v - 0.16, rise > 0 ? w0 - 0.12 : w1 - 0.1, p.X, v + 0.02, rise > 0 ? w0 + 0.5 : w1 + 0.12, "lrd" + (rise > 0 ? "f" : "b"));
        }
        foreach (double e in new double[] { -1, 1 }) // cheeks of stone, under the rail
        {
            double a = e < 0 ? -p.X - 0.3 : p.X - 0.7, b = e < 0 ? -p.X + 0.7 : p.X + 0.3, up = 0.6, low = -skirt; bool left = e < 0;
            k.Face(s.Trim, V(a, up, 0), V(b, up, 0), V(b, rise + up, run), V(a, rise + up, run)); if (rise < 0 || true) { double[][] top = { V(a, up, 0), V(a, rise + up, run), V(b, rise + up, run), V(b, up, 0) }; k.Face(s.Trim, top); }
            double o = left ? a : b; double[] q0 = V(o, up, 0), q1 = V(o, rise + up, run), q2 = V(o, rise + low, run), q3 = V(o, low, 0); if (left) k.Face("Ashlar", q3, q2, q1, q0); else k.Face("Ashlar", q0, q1, q2, q3);
            double i0 = left ? b : a; double[] r0 = V(i0, up, 0), r1 = V(i0, rise + up, run), r2 = V(i0, rise - 1, run), r3 = V(i0, -1, 0); if (left) k.Face(s.Trim, r0, r1, r2, r3); else k.Face(s.Trim, r3, r2, r1, r0);
        }
    }

    // --- rails ----------------------------------------------------------------------------------------------------------

    // A stone plinth, teal posts with bronze balls, a thick rail, a thin one, and brass rings to hold on to.
    static void Balustrade(CityKit k, WardPiece p, Style s)
    {
        bool along = p.X >= p.Z; double half = along ? p.X : p.Z, rise = p.Tall; double[] d = along ? p.F.R : p.F.W; double flat = Math.Sqrt(d[0] * d[0] + d[2] * d[2]), run = half * 2 * flat, tall = p.Y / (p.Tall == 0 ? 1 : flat);
        double[] a = p.F.Point(along ? V(-half, -p.Y, 0) : V(0, -p.Y, -half)); k.F = new KitFrame(a[0], a[1], a[2], V(0, 1, 0), V(d[0] / flat, 0, d[2] / flat)); double climb = rise == 0 ? 0 : d[1] / flat; bool white = s.Trim == "WhiteStone"; string post = white ? "WhiteStone" : CityKit.Petrol;
        Func<double, double> at = delegate(double w) { return climb * w; }; tall *= 2;
        double[] c0 = V(-0.55, 0, 0), c1 = V(0.55, 0, 0); // plinth
        for (int e = -1; e <= 1; e += 2) { double u = e * 0.5; double[] q0 = V(u, -0.3, 0), q1 = V(u, at(run) - 0.3, run), q2 = V(u, at(run) + 0.62, run), q3 = V(u, 0.62, 0); if (e < 0) k.Face(s.Trim, q0, q1, q2, q3); else k.Face(s.Trim, q3, q2, q1, q0); }
        k.Face(s.Trim, V(-0.5, 0.62, 0), V(-0.5, at(run) + 0.62, run), V(0.5, at(run) + 0.62, run), V(0.5, 0.62, 0)); if (run < 1) return;
        k.Face(s.Trim, V(-0.5, -0.3, 0), V(-0.5, 0.62, 0), V(0.5, 0.62, 0), V(0.5, -0.3, 0)); k.Face(s.Trim, V(-0.5, 0.62 + at(run), run), V(-0.5, -0.3 + at(run), run), V(0.5, -0.3 + at(run), run), V(0.5, 0.62 + at(run), run));
        k.Bar(CityKit.Petrol, V(0, tall - 0.2, 0), V(0, at(run) + tall - 0.2, run), 0.36); k.Bar(s.Edge == "BrassMetal" ? CityKit.Brass : CityKit.Petrol, V(0, tall * 0.55, 0), V(0, at(run) + tall * 0.55, run), 0.14);
        int n = Math.Max(1, (int)Math.Round(run / 10));
        for (int i = 0; i <= n; i++)
        {
            double w = Math.Max(0.45, Math.Min(run - 0.45, run * i / n)), v = at(w); k.Box(post, -0.42, v + 0.5, w - 0.42, 0.42, v + tall + 0.1, w + 0.42, "d"); k.Box(CityKit.Brass, -0.5, v + tall + 0.05, w - 0.5, 0.5, v + tall + 0.25, w + 0.5, "d"); k.Ball(CityKit.Brass, 0, v + tall + 0.65, w, 0.44, 0.44, 0.44, 6, 3);
            if (i == n || run < 6) continue; double step = run / n; for (int j = 1; j < 4; j++) { double m = Math.Min(run - 0.3, w + step * j / 4); k.Box(CityKit.Petrol, -0.1, at(m) + 0.6, m - 0.1, 0.1, at(m) + tall - 0.3, m + 0.1, "td"); }
            if (i % 2 == 0) { double m = w + step * 0.375; KitFrame f = k.F; foreach (double turn in new double[] { 90, -90 }) { k.F = Side(f, 0, at(m) + tall * 0.55 - 0.62, m, turn); k.Ring(CityKit.Brass, 0, 0, 0.36, 0.52, -0.06, 0.08, 0, 360, 7, 1); } k.F = f; }
        }
    }

    // --- retaining walls --------------------------------------------------------------------------------------------------

    static void Retain(CityKit k, WardPiece p, double x, double y, double z, Style s)
    {
        string out_ = WardPlan.Str(p.More, "out", "+z"); bool ends = out_[1] == 'x'; double sign = out_[0] == '+' ? 1 : -1, half = ends ? z : x, deep = ends ? x : z, tall = Math.Min(y * 2, 25); string stone = s.Trim == "WhiteStone" ? "WhiteAshlar" : "Ashlar";
        k.F = Side(p.F, ends ? sign * x : 0, y - tall, ends ? 0 : sign * z, ends ? sign * 90 : sign > 0 ? 0 : 180); // u along the wall, w out of it, v from the foot, or from where the hillside has covered it (Rock.Columns): lower down it would come out of the cliff again
        k.Box(s.Trim, -half, tall - 0.55, -deep * 2, half, tall + 1.02, 0.55, "td"); k.Box(s.Trim, -half, tall - 1.1, -0.2, half, tall - 0.55, 0.25, "tb"); if (tall < 2) return;
        if (tall < 7 || half < 5) { k.Face(stone, V(-half, 0, 0), V(half, 0, 0), V(half, tall - 0.5, 0), V(-half, tall - 0.5, 0)); Hang(k, half, tall, 0.05, tall); return; }
        int bays = Math.Max(1, (int)Math.Round(half * 2 / 15)); double bay = half * 2 / bays, pier = 1.5; List<Opening> holes = new List<Opening>(); bool arched = tall > 9.5 && bay > 9;
        if (arched) for (int i = 0; i < bays; i++) { double c = -half + bay * (i + 0.5), r = bay / 2 - pier - 0.6, rise = Math.Min(r, tall * 0.4); holes.Add(new Opening(c - r, c + r, 0, tall - 2.3, rise)); }
        if (distant) { k.Face(stone, V(-half, 0, 0), V(half, 0, 0), V(half, tall - 0.5, 0), V(-half, tall - 0.5, 0)); foreach (Opening h in holes) { double c = (h.U0 + h.U1) / 2, r = (h.U1 - h.U0) / 2; double[][] arch = new double[8][]; arch[0] = V(h.U0, 0, 0.12); arch[1] = V(h.U1, 0, 0.12); for (int i = 0; i < 6; i++) { double g = i * Math.PI / 5; arch[2 + i] = V(c + Math.Cos(g) * r, h.Spring + Math.Sin(g) * h.Rise, 0.12); } k.Face("Recess", arch); } }
        else k.Wall(stone, -half, 0, half, tall - 0.5, 0, holes);
        if (!distant) foreach (Opening h in holes) { k.Reveal(s.Trim, h, 0, 1.1, false); double[] q = { h.U0, h.U1 }; k.Face(stone, V(h.U0, 0, -1.1), V(h.U1, 0, -1.1), V(h.U1, tall - 1.4, -1.1), V(h.U0, tall - 1.4, -1.1)); double c = (h.U0 + h.U1) / 2, r = (h.U1 - h.U0) / 2; k.Ring(s.Trim, c, h.Spring, r, r + 0.75, 0, 0.22, 0, 180, 10, h.Rise / r); }
        for (int i = 0; i <= bays; i++) { double c = Math.Max(-half + pier * 0.5, Math.Min(half - pier * 0.5, -half + bay * i)); k.Box(stone, c - pier * 0.5, 0, 0, c + pier * 0.5, tall - 1.2, 0.75, "bdt"); if (!distant) k.Box(s.Trim, c - pier * 0.5 - 0.15, tall - 1.7, 0, c + pier * 0.5 + 0.15, tall - 1.1, 0.95, "b"); }
        Hang(k, half, tall, 0.35, tall * 0.8);
    }
    static bool distant; // drawn for the view from another ward
    // green that hangs over the coping
    static void Hang(CityKit k, double half, double tall, double w, double most)
    {
        for (double u = -half + k.Between(1, 9); u < half - 1.5; u += k.Between(7, 20)) { double wide = k.Between(2.2, 5); if (distant) { k.Ball(CityKit.Leaf, u, tall - 0.2, w + 0.35, wide * 0.6, k.Between(1.4, 2.6), 0.9, 5, 2); continue; } Overhang(k, u, tall + 0.5, w + 0.4, wide, Math.Min(most, k.Between(2.5, 8.5))); }
    }

    // --- covers -------------------------------------------------------------------------------------------------------------

    static void Canopy(CityKit k, WardPiece p, double x, double y, double z, string look, string mat, Style s)
    {
        if (look == "riser") { k.Box(s.Edge, -x, -y, -z, x, y, z, "td"); return; }
        if (look == "room" || look == "tower") { RoofOf(k, x, y, z, look, mat, s); return; }
        bool alongX = WardPlan.Str(p.More, "along", "") == "z" ? false : x >= z; if (!alongX) { k.F = Side(p.F, 0, 0, 0, 90); double t = x; x = z; z = t; } // now u runs along the cover
        if (look == "arcade")
        {
            // its underside is a boarded ceiling in stone mouldings: under pull UP people walk on it
            k.Box(s.Trim, -x, -y, -z, x, y, z, "td"); k.Face("WoodLight", V(-x, -y, -z), V(x, -y, -z), V(x, -y, z), V(-x, -y, z));
            int panels = Math.Max(1, (int)Math.Round(x * 2 / 5.0)); for (int n = 0; n <= panels; n++) { double u = -x + x * 2 * n / panels, w = n == 0 || n == panels ? 0.6 : 0.3; k.Box(s.Trim, Math.Max(-x, u - w), -y - 0.14, -z, Math.Min(x, u + w), -y, z, "t"); }
            foreach (double w in new double[] { -z + 0.45, z - 0.45 }) k.Box(s.Trim, -x, -y - 0.16, w - 0.45, x, -y, w + 0.45, "t");
            k.Face(s.Floor, V(-x, y, z), V(x, y, z), V(x, y, -z), V(-x, y, -z)); foreach (double e in new double[] { -1, 1 }) { double w = e * z; k.Box(s.Trim, -x, y - 0.3, e < 0 ? w - 0.45 : w - 0.3, x, y + 0.35, e < 0 ? w + 0.3 : w + 0.45, "d"); } return;
        }
        // a flat barrel of iron ribs: lined with wood towards the houses, glass towards the open (WORLD-04 C)
        const int parts = 6; double lift = Math.Min(2.1, z * 0.34); double[][] c = new double[parts + 1][]; for (int i = 0; i <= parts; i++) { double t = -1 + 2.0 * i / parts; c[i] = V(0, -y + 0.35 + lift * (1 - t * t), t * z); }
        bool clear = look == "glass"; for (int i = 0; i < parts; i++)
        {
            double[] a = c[i], b = c[i + 1]; bool glass = clear || i >= 1 && i <= 2 || i >= 4; string top = glass ? "Glass" : s.Top == "Glass" ? "RoofTeal" : "RoofTeal";
            k.Face(top, V(-x, b[1] + 0.12, b[2]), V(x, b[1] + 0.12, b[2]), V(x, a[1] + 0.12, a[2]), V(-x, a[1] + 0.12, a[2])); if (!glass) k.Face("WoodLight", V(-x, a[1], a[2]), V(x, a[1], a[2]), V(x, b[1], b[2]), V(-x, b[1], b[2])); else k.Face("GlassBelow", V(-x, a[1], a[2]), V(x, a[1], a[2]), V(x, b[1], b[2]), V(-x, b[1], b[2]));
        }
        int ribs = Math.Max(1, (int)Math.Round(x * 2 / 4.7)); for (int n = 0; n <= ribs; n++) { double u = -x + x * 2 * n / ribs; double thick = n == 0 || n == ribs ? 0.36 : 0.2; for (int i = 0; i < parts; i++) k.Bar(s.Beam, V(u, c[i][1] - 0.05, c[i][2]), V(u, c[i + 1][1] - 0.05, c[i + 1][2]), thick); if (n == 0 || n == ribs) k.Bar(s.Beam, V(u, -y + 0.15, -z), V(u, -y + 0.15, z), 0.22); }
        for (int i = 1; i < parts; i += 2) k.Bar(s.Beam, V(-x, c[i][1] - 0.02, c[i][2]), V(x, c[i][1] - 0.02, c[i][2]), 0.16);
        foreach (double e in new double[] { -1, 1 }) { double w = e * z; k.Box(s.Beam, -x, -y - 0.15, w - 0.22, x, -y + 0.55, w + 0.22); k.Box(CityKit.Copper, -x, -y + 0.45, w - 0.32, x, -y + 0.68, w + 0.32, "d"); if (x < 200) for (double u = -x + 0.6; u < x - 0.3; u += 1.2) k.Face(CityKit.Copper, e < 0 ? new double[][] { V(u + 0.5, -y - 0.1, w - 0.24), V(u - 0.5, -y - 0.1, w - 0.24), V(u, -y - 0.75, w - 0.24) } : new double[][] { V(u - 0.5, -y - 0.1, w + 0.24), V(u + 0.5, -y - 0.1, w + 0.24), V(u, -y - 0.75, w + 0.24) }); }
    }

    // A teal column on a stone foot, with curved arms along the cover and into it.
    static void IronColumn(CityKit k, WardPiece p, double x, double y, double z, Style s)
    {
        string beam = s.Beam; k.Box(s.Trim, -0.75, -y, -0.75, 0.75, -y + 1.3, 0.75, "d"); k.Tube(beam, V(0, -y + 1.3, 0), V(0, -y + 2.4, 0), 0.5, 0.33, 6, false); k.Tube(beam, V(0, -y + 2.4, 0), V(0, y, 0), 0.3, 0.26, 6, false);
        foreach (double v in new double[] { -y + 2.4, y - 3.4 }) k.Tube(CityKit.Brass, V(0, v, 0), V(0, v + 0.24, 0), 0.42, 0.42, 6, true); k.Box(beam, -0.45, y - 0.5, -0.45, 0.45, y, 0.45, "t");
        bool alongX = WardPlan.Str(p.More, "axis", "x") == "x"; string into = WardPlan.Str(p.More, "in", ""); List<double[]> arms = new List<double[]>(); arms.Add(alongX ? V(1, 0, 0) : V(0, 0, 1)); arms.Add(alongX ? V(-1, 0, 0) : V(0, 0, -1)); if (into != "") { double e = into[0] == '+' ? 1 : -1; arms.Add(into[1] == 'x' ? V(e, 0, 0) : V(0, 0, e)); }
        foreach (double[] a in arms) { double[] last = V(0, y - 3.2, 0); for (int i = 1; i <= 3; i++) { double g = i * Math.PI / 6, r = 2.7; double[] now = V(a[0] * r * (1 - Math.Cos(g)), y - 3.2 + 3.0 * Math.Sin(g), a[2] * r * (1 - Math.Cos(g))); k.Bar(beam, last, now, 0.17); last = now; } }
    }

    // A stone pillar with half an arch to each side.
    static void Pillar(CityKit k, WardPiece p, double x, double y, double z, Style s)
    {
        string stone = s.Trim == "WhiteStone" ? "WhiteAshlar" : "Ashlar"; k.Box(stone, -x, -y, -z, x, y, z, "td"); k.Box(s.Trim, -x - 0.3, -y, -z - 0.3, x + 0.3, -y + 1.2, z + 0.3, "d"); bool alongX = WardPlan.Str(p.More, "axis", "x") == "x"; if (!alongX) k.F = Side(p.F, 0, 0, 0, 90); double half = alongX ? z : x; string end = WardPlan.Str(p.More, "end", "");
        double reach = Math.Max(0.5, p.Tall / 2 - 0.9), rise = Math.Min(reach, 4.6), spring = y - rise - 0.5; k.Box(s.Trim, -1.15, spring - 0.5, -half - 0.25, 1.15, spring, half + 0.25);
        // in this frame u runs along the cover; when it was turned, plus and minus change places
        for (int e = -1; e <= 1; e += 2)
        {
            if (end == (e < 0 == alongX ? "-" : "+")) continue; double[] from = V(e * 0.9, spring, 0);
            for (int i = 0; i < 4; i++)
            {
                double g0 = i * Math.PI / 8, g1 = (i + 1) * Math.PI / 8, u0 = e * (0.9 + reach * (1 - Math.Cos(g0))), u1 = e * (0.9 + reach * (1 - Math.Cos(g1))), v0 = spring + rise * Math.Sin(g0), v1 = spring + rise * Math.Sin(g1);
                foreach (double w in new double[] { -half, half }) { double[] a = V(u0, v0, w), b = V(u1, v1, w), c = V(u1, y, w), d = V(u0, y, w); if (e > 0 == w > 0) k.Face(stone, a, b, c, d); else k.Face(stone, d, c, b, a); }
                double[] m = V(u0, v0, -half), n = V(u1, v1, -half), o = V(u1, v1, half), q = V(u0, v0, half); if (e > 0) k.Face(s.Trim, m, n, o, q); else k.Face(s.Trim, q, o, n, m);
            }
        }
    }

    // --- rooms -----------------------------------------------------------------------------------------------------------------

    static void RoomWall(CityKit k, WardPiece p, double x, double y, double z, string mat, Style s)
    {
        k.Box(mat, -x, -y, -z, x, y, z); double t = 0.08; string face = WardPlan.Str(p.More, "face", ""); if (y > 3) k.Box("WoodDark", -x - (x < z ? t : 0), -y, -z - (x < z ? 0 : t), x + (x < z ? t : 0), -y + 2.6, z + (x < z ? 0 : t), "dt"); if (face == "") { RoomBack(k, p, x, y, z, s); return; }
        bool ends = face[1] == 'x'; double sign = face[0] == '+' ? 1 : -1, half = ends ? z : x; k.F = Side(p.F, ends ? sign * x : 0, -y, ends ? 0 : sign * z, ends ? sign * 90 : sign > 0 ? 0 : 180); double tall = y * 2;
        string wood = WardPlan.Str(p.More, "front", "") == "True" ? CityKit.Petrol : WardPlan.Str(p.More, "front", CityKit.Petrol);
        k.Box(wood, -half, tall - 2.6, 0, half, tall - 0.3, 0.5, "b"); k.Box(CityKit.Brass, -half, tall - 2.75, 0, half, tall - 2.55, 0.62, "b"); k.Box(s.Trim, -half, tall - 0.4, -0.2, half, tall + 1, 0.9, "b"); if (tall < 5) return; // the lintel over the door
        k.Box(wood, -half, 0, 0, half, 2.5, 0.35, "bd"); foreach (double e in new double[] { -1, 1 }) { double a = e < 0 ? -half : half - 0.9; k.Box(wood, a, 0, 0, a + 0.9, tall - 2.6, 0.6, "bd"); k.Box(CityKit.Brass, a + 0.1, 2.5, 0.55, a + 0.8, 2.7, 0.7, "b"); }
        if (half < 2) return; double u0 = -half + 1.1, u1 = half - 1.1, v0 = 2.6, v1 = tall - 2.9; int panes = Math.Max(1, (int)Math.Round((u1 - u0) / 3)); for (int i = 0; i < panes; i++) { double a = u0 + (u1 - u0) * i / panes, b = u0 + (u1 - u0) * (i + 1) / panes; k.Picture("WindowLit_" + "ABC"[i % 3], V(a, v0, 0.12), V(b, v0, 0.12), V(b, v1, 0.12), V(a, v1, 0.12)); k.Box(wood, a - 0.12, v0, 0.1, a + 0.12, v1, 0.34, "bdt"); } k.Box(wood, u0, v1 - 1.6, 0.1, u1, v1 - 1.4, 0.32, "b");
    }

    // The other walls of a room, seen from the street or the garden: a stone foot, windows with round heads and a green thing.
    static void RoomBack(CityKit k, WardPiece p, double x, double y, double z, Style s)
    {
        string face = WardPlan.Str(p.More, "out", ""); if (face == "" || y < 4) return; bool ends = face[1] == 'x'; double sign = face[0] == '+' ? 1 : -1, half = ends ? z : x, tall = y * 2; KitFrame was = k.F;
        k.F = Side(p.F, ends ? sign * x : 0, -y, ends ? 0 : sign * z, ends ? sign * 90 : sign > 0 ? 0 : 180); k.Box("IvoryStone", -half, 0, 0, half, 2.7, 0.32, "bd"); k.Box(s.Trim, -half, 2.7, 0, half, 3, 0.45, "b"); if (half < 3) { k.F = was; return; }
        int n = Math.Max(1, (int)Math.Round(half * 2 / 8)); for (int i = 0; i < n; i++) { double c = -half + half * 2 * (i + 0.5) / n; int kind = (i + (int)Math.Abs(p.F.O[0] + p.F.O[2])) % 3; if (kind == 1) { k.Ring(s.Trim, c, tall * 0.5, 1.7, 2.1, 0, 0.3, 0, 180, 9, 1); k.Box(s.Trim, c - 2.1, 3, 0, c - 1.7, tall * 0.5, 0.3, "b"); k.Box(s.Trim, c + 1.7, 3, 0, c + 2.1, tall * 0.5, 0.3, "b"); k.Ivy(c, tall * 0.76, 0.3, tall * 0.62, 3); } else LancetWindow(k, c, 3.6, 2.6, Math.Min(6, tall - 5), kind == 0 ? "WindowLit_A" : "GlassDark"); }
        foreach (double e in new double[] { -1, 1 }) for (double v = 3; v < tall - 1.6; v += 1.5) k.Box("IvoryStone", e < 0 ? -half : half - 0.9, v, 0, e < 0 ? -half + 0.9 : half, v + 1.3, 0.16, "bd"); k.F = was;
    }

    // The house above a room that has no other: a storey of windows and a mansard on four sides.
    static void Attic(CityKit k, double x, double y, double z, string mat, Style s)
    {
        k.Box(mat, -x, -y, -z, x, y, z, "td"); KitFrame f = k.F;
        for (int side = 0; side < 4; side++)
        {
            double half = side % 2 == 0 ? x : z, off = side % 2 == 0 ? z : x; k.F = Side(f, side == 1 ? x : side == 3 ? -x : 0, -y, side == 0 ? z : side == 2 ? -z : 0, side == 3 ? -90 : side * 90); int n = Math.Max(1, (int)(half * 2 / 5));
            for (int i = 0; i < n; i++) { double c = -half + half * 2 * (i + 0.5) / n; Pane(k, c - 1.1, c + 1.1, 1.8, y * 2 - 2.2, 0, k.Next() < 0.6 ? "WindowLit_" + "ABC"[k.Pick(3)] : "GlassDark"); } k.Cornice(-half - 0.3, half + 0.3, y * 2 - 0.6, 0, 0.9, false);
            double lean = Math.Min(3.4, off * 0.5), high = 6; k.Face("RoofBlue", V(-half - 0.4, y * 2 + 0.3, 0.4), V(half + 0.4, y * 2 + 0.3, 0.4), V(half - lean, y * 2 + high, -lean), V(-half + lean, y * 2 + high, -lean));
            for (int i = 0; i < n; i++) if (n < 3 || i % 2 == 0) { double c = -half + half * 2 * (i + 0.5) / n; if (Math.Abs(c) > half - 3.2) continue; k.Box(CityKit.Stone, c - 1.2, y * 2 + 0.6, -2.4, c + 1.2, y * 2 + 3.7, 0.1, "bd"); k.Picture("WindowLit_A", V(c - 0.8, y * 2 + 1, 0.14), V(c + 0.8, y * 2 + 1, 0.14), V(c + 0.8, y * 2 + 3.2, 0.14), V(c - 0.8, y * 2 + 3.2, 0.14)); k.Box("RoofBlue", c - 1.5, y * 2 + 3.7, -2.6, c + 1.5, y * 2 + 4.1, 0.4, "d"); }
        }
        k.F = f; double q = Math.Min(3.4, Math.Min(x, z) * 0.5); k.Face("RoofBlue", V(-x + q, y + 6, z - q), V(x - q, y + 6, z - q), V(x - q, y + 6, -z + q), V(-x + q, y + 6, -z + q)); k.Box(CityKit.Copper, -x + q, y + 5.9, -z + q, x - q, y + 6.25, z - q, "dt"); k.F = Side(f, 0, 0, 0, 0); k.Chimney(x * 0.5, y + 4, -z * 0.4, 5);
    }

    // --- gravity wells: iron hoops with glass between ------------------------------------------------------------------------------

    static void WellGlass(CityKit k, double x, double y, double z)
    {
        if (y <= 0.51 && y < Math.Min(x, z)) // the lid and the foot: a fine iron grid, dark, seen through
        {
            for (double u = -x; u <= x + 0.01; u += Math.Max(0.5, x * 2 / Math.Round(x * 2 / 1.6))) k.Bar(CityKit.Iron, V(u, 0, -z), V(u, 0, z), 0.09); for (double w = -z; w <= z + 0.01; w += Math.Max(0.5, z * 2 / Math.Round(z * 2 / 1.6))) k.Bar(CityKit.Iron, V(-x, 0, w), V(x, 0, w), 0.09);
            foreach (double e in new double[] { -1, 1 }) { k.Bar(CityKit.Petrol, V(-x, 0, e * z), V(x, 0, e * z), 0.6); k.Bar(CityKit.Petrol, V(e * x, 0, -z), V(e * x, 0, z), 0.6); } return;
        }
        bool along = x >= z; double half = along ? x : z; Func<double, double, double, double[]> at = delegate(double a, double v, double w) { return along ? V(a, v, w) : V(w, v, a); };
        k.Face("GlassBelow", at(-half, -y, 0), at(half, -y, 0), at(half, y, 0), at(-half, y, 0)); k.Face("GlassBelow", at(half, -y, 0), at(-half, -y, 0), at(-half, y, 0), at(half, y, 0));
        for (double v = -y; v <= y + 0.01; v += Math.Max(2, y * 2 / Math.Max(1, Math.Round(y * 2 / 9)))) k.Bar(CityKit.Brass, at(-half, v, 0), at(half, v, 0), 0.34); int n = Math.Max(1, (int)Math.Round(half * 2 / 6)); for (int i = 0; i <= n; i++) k.Bar(CityKit.Petrol, at(-half + half * 2 * i / n, -y, 0), at(-half + half * 2 * i / n, y, 0), i == 0 || i == n ? 0.6 : 0.22);
    }

    // --- viaducts and bridges ----------------------------------------------------------------------------------------------------------

    static void Viaduct(CityKit k, WardPiece p, Style s)
    {
        List<double[]> line = (List<double[]>)p.More["line"]; double foot = WardPlan.Num(p.More, "foot", -40), span = WardPlan.Num(p.More, "span", 40), length = WardPlan.Num(p.More, "length", 100), half = p.X - 0.5; string stone = s.Trim == "WhiteStone" ? "WhiteAshlar" : "Ashlar";
        double[] o = p.F.Point(V(0, -p.Y, -p.Z)); double low = p.Y * 2 - 1, climb = line[line.Count - 1][1]; double[] start = p.F.Point(V(0, -p.Y + (climb < 0 ? low - 0 : 1), -p.Z)); k.F = new KitFrame(start[0], climb < 0 ? o[1] + 1 - climb : o[1] + 1, start[2], p.F.U, p.F.W); // y 0 is the paving at the near end
        Func<double, double> deck = delegate(double z) { for (int i = 1; i < line.Count; i++) if (z <= line[i][0]) return line[i - 1][1] + (line[i][1] - line[i - 1][1]) * (z - line[i - 1][0]) / Math.Max(0.01, line[i][0] - line[i - 1][0]); return climb; };
        int bays = Math.Max(1, (int)Math.Round(length / span)); double bay = length / bays, pier = Math.Min(3.6, bay * 0.11); int steps = distant ? 6 : 12;
        for (int b = 0; b < bays; b++)
        {
            double z0 = bay * b + pier, z1 = bay * (b + 1) - pier, r = (z1 - z0) / 2, crown = Math.Min(deck(z0), deck(z1)) - 3, rise = Math.Min(r, bay > 90 ? r * 0.55 : r * 0.9); double spring = crown - rise, mid = (z0 + z1) / 2;
            for (int i = 0; i < steps; i++)
            {
                double g0 = Math.PI - Math.PI * i / steps, g1 = Math.PI - Math.PI * (i + 1) / steps, a = mid + Math.Cos(g0) * r, c = mid + Math.Cos(g1) * r, va = spring + Math.Sin(g0) * rise, vc = spring + Math.Sin(g1) * rise;
                foreach (double e in new double[] { -1, 1 })
                {
                    double u = e * half; double[] q0 = V(u, va, a), q1 = V(u, vc, c), q2 = V(u, deck(c) - 0.9, c), q3 = V(u, deck(a) - 0.9, a); if (e < 0) k.Face(stone, q0, q1, q2, q3); else k.Face(stone, q3, q2, q1, q0);
                    double t = 1.3, ua = u + e * 0.3, oa = mid + Math.Cos(g0) * (r + t), oc = mid + Math.Cos(g1) * (r + t), ha = spring + Math.Sin(g0) * (rise + t), hc = spring + Math.Sin(g1) * (rise + t); double[] m0 = V(ua, va, a), m1 = V(ua, vc, c), m2 = V(ua, hc, oc), m3 = V(ua, ha, oa); if (e < 0) k.Face(s.Trim, m0, m1, m2, m3); else k.Face(s.Trim, m3, m2, m1, m0);
                }
                k.Face(s.Trim, V(-half - 0.3, va, a), V(half + 0.3, va, a), V(half + 0.3, vc, c), V(-half - 0.3, vc, c));
            }
        }
        for (int b = 0; b <= bays; b++)
        {
            double z = bay * b, a = b == 0 ? 0 : z - pier, c = b == bays ? length : z + pier, top = deck(z) - 0.9, r = (bay - pier * 2) / 2, crownL = Math.Min(deck(Math.Max(0, z - bay + pier)), deck(z)) - 3, crownR = Math.Min(deck(z), deck(Math.Min(length, z + bay - pier))) - 3, spring = Math.Min(b == 0 ? 1e9 : crownL, b == bays ? 1e9 : crownR) - Math.Min(r, bay > 90 ? r * 0.55 : r * 0.9);
            double bottom = Math.Min(Math.Max(foot, deck(z) - WardPlan.PierDeep), spring - 8); k.Box(stone, -half, bottom, a, half, top, c, "td"); k.Box(s.Trim, -half - 0.5, spring - 1.2, a - (b == 0 ? 0 : 0.4), half + 0.5, spring, c + (b == bays ? 0 : 0.4)); k.Box(stone, -half - 0.9, bottom, a - 0.2, half + 0.9, spring - 7, c + 0.2, "d"); if (spring - 7 < bottom) continue; k.Box(s.Trim, -half - 1.1, spring - 7.4, a - 0.4, half + 1.1, spring - 6.8, c + 0.4);
        }
        foreach (double e in new double[] { -1, 1 }) Hang2(k, e, half, length, deck);
    }
    static void Hang2(CityKit k, double e, double half, double length, Func<double, double> deck) { KitFrame f = k.F; for (double z = k.Between(4, 30); z < length - 4; z += k.Between(26, 60)) { k.F = Side(f, e * (half + 0.5), deck(z) - 0.6, z, e * 90); if (distant) { k.Ball(CityKit.Leaf, 0, -1, 0.2, 2.6, 2, 0.8, 5, 3); continue; } Overhang(k, 0, 0, 0.25, k.Between(3, 5.5), k.Between(3, 9)); } k.F = f; }

    // --- things that are only drawn ----------------------------------------------------------------------------------------------------------

    static void Drawn(CityKit k, double x, double y, double z, string look, string mat, Style s, WardPiece p)
    {
        bool alongX = x >= z; if (look == "rails") // tram rails let into the paving
        {
            if (!alongX) { k.F = Side(p.F, 0, 0, 0, 90); double t = x; x = z; z = t; } foreach (double w in new double[] { -2.4, 2.4 }) { k.Box("SteelRail", -x, y - 0.05, w - 0.16, x, y + 0.06, w + 0.16, "d"); k.Box(CityKit.Iron, -x, y - 0.05, w + (w < 0 ? 0.16 : -0.42), x, y + 0.025, w + (w < 0 ? 0.42 : -0.16), "d"); }
            k.Box("WoodDark", -x, y - 0.05, -3.3, x, y + 0.02, -2.9, "d"); k.Box("WoodDark", -x, y - 0.05, 2.9, x, y + 0.02, 3.3, "d");
        }
        else if (look == "medallion") // a round pattern in the paving
        {
            KitFrame f = k.F; double[] o = f.Point(V(0, y, 0)); k.F = new KitFrame(o[0], o[1], o[2], V(0, 0, -1), V(0, 1, 0)); double r = Math.Min(x, z); int n = 40; k.Ring(s.Trim, 0, 0, r - 1.2, r, 0, 0.05, 0, 360, n, 1); k.Ring(CityKit.Brass, 0, 0, r - 1.7, r - 1.4, 0, 0.06, 0, 360, n, 1); k.Ring(s.Trim, 0, 0, r * 0.55, r * 0.6, 0, 0.05, 0, 360, n, 1);
            for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4, c = Math.Cos(g), d = Math.Sin(g), l = r * (i % 2 == 0 ? 0.96 : 0.7), w = r * 0.09; k.Face(i % 2 == 0 ? CityKit.Petrol : CityKit.Copper, V(c * l, d * l, 0.045), V(-d * w + c * r * 0.18, c * w + d * r * 0.18, 0.045), V(0, 0, 0.045), V(d * w + c * r * 0.18, -c * w + d * r * 0.18, 0.045)); } k.F = f;
        }
        else if (look == "water") Water(k, x, y, z, s.Trim);
        else if (look == "fall" && y > 60) SkyFall(k, 0, y, z, 0, x * 2, y * 2, "Fall"); else if (look == "fall") Cascade(k, -x, x, y, z, y * 2, 0.8);
        else k.Box(mat ?? s.Trim, -x, -y, -z, x, y, z);
    }

    // Water that leaves an edge: broad at its lip, narrow and torn at its end.
    static void SkyFall(CityKit k, double x, double y, double z, double turn, double wide, double drop, string m) { KitFrame f = k.F; k.F = Side(f, x, y, z, turn); const int n = 5; double[] w = { 0.5, 0.52, 0.44, 0.34, 0.2, 0.05 }, o = { 0, 0.05, 0.07, 0.08, 0.085, 0.09 }; for (int s = 0; s < 3; s++) { double c = (s - 1) * wide * 0.3, part = s == 1 ? 1 : 0.62; for (int i = 0; i < n; i++) { double a = drop * part * i / n, b = drop * part * (i + 1) / n; k.Face(m, V(c - wide * w[i + 1] * 0.62, -b, o[i + 1] * drop), V(c + wide * w[i + 1] * 0.62, -b, o[i + 1] * drop), V(c + wide * w[i] * 0.62, -a, o[i] * drop), V(c - wide * w[i] * 0.62, -a, o[i] * drop)); } } k.F = f; }
}

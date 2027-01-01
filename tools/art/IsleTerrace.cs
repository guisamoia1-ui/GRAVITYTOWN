// IsleTerrace: the steep gardens of the town are held by masonry (GT-M03-S06.1, boards GT-S061-V01, V03 and V04). Where the plan
// says so ("terraces" of isle.json) the hill goes up in levels; the line between two of them is a contour of the hill, and along it
// stand the bays of tools/blender/hillwalls.py with a walk on their top. Steep ground stays rock, and near streets, houses and water
// the ground lies as it lay before. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public class IsleWall { public string Model, Ward; public double[] P; /* on the line of its face, at its foot */ public double Yaw, Wide, Half; }

public partial class Isle
{
    public List<IsleWall> Walls = new List<IsleWall>(); public int WallLines; public double WallStuds;
    public const double WallHigh = 10, WallDeep = 6.6; const double Bay = 14;

    void Terraces()
    {
        object said; if (!Raw.TryGetValue("terraces", out said)) return; Dictionary<string, object> o = (Dictionary<string, object>)said; double step = WallHigh / 0.8; HashSet<string> stepped = new HashSet<string>(); foreach (object w in List(o, "wards")) stepped.Add((string)w);
        int cols = NX * NZ; double[] f = (double[])Height.Clone(); for (int round = 0; round < 10; round++) { double[] n = (double[])f.Clone(); for (int k = 1; k + 1 < NZ; k++) for (int i = 1; i + 1 < NX; i++) { int c = k * NX + i; if (fixedAt[c] < 8) continue; n[c] = (f[c] * 4 + f[c - 1] + f[c + 1] + f[c - NX] + f[c + NX]) / 8; } f = n; }
        double[] other = Distance(delegate(int c) { return !stepped.Contains(WardOf[c]); }), share = new double[cols];
        for (int k = 1; k + 1 < NZ; k++) for (int i = 1; i + 1 < NX; i++)
            {
                int c = k * NX + i; if (!Land[c] || fixedAt[c] < 8 || Inner[c] < 9) continue; double gx = (f[c + 1] - f[c - 1]) / (2 * Cell), gz = (f[c + NX] - f[c - NX]) / (2 * Cell), g = Math.Sqrt(gx * gx + gz * gz); if (Hollowed(X0 + (i + 0.5) * Cell, Z0 + (k + 0.5) * Cell)) continue;
                share[c] = Ease((Away[c] - 3.5) / 6) * Ease((Inner[c] - 9) / 10) * Ease((1.95 - g) / 0.3) * Ease((other[c] - 2) / 10);
            }
        double low = 1e9, high = -1e9; for (int c = 0; c < cols; c++) if (share[c] > 0) { low = Math.Min(low, f[c]); high = Math.Max(high, f[c]); } List<List<double[]>> kept = new List<List<double[]>>(); List<double> feet = new List<double>(); List<double[]> lost = new List<double[]>();
        for (int n = (int)Math.Floor(low / step) - 1; n <= high / step + 1; n++) foreach (List<double[]> line in Contours(f, share, step * (n + 0.5), 0.3))
            {
                List<double[]> p = Even(line, 2); bool ring = Far2(line[0], line[line.Count - 1]) < 1; for (int round = 0; round < 4; round++) p = Softer(p, ring); double foot = step * n + 0.1 * step; List<IsleWall> bays = BaysOn(p, foot, ring);
                if (bays == null) { lost.AddRange(p); continue; } kept.Add(p); feet.Add(foot); Walls.AddRange(bays); WallLines++; foreach (IsleWall b in bays) WallStuds += b.Half * 2;
            }
        // the ground: level gardens, each wall with its two sides, and a slope as before where no wall stands
        double[] side = new double[cols], near = new double[cols], lack = new double[cols]; int[] by = new int[cols]; for (int c = 0; c < cols; c++) near[c] = lack[c] = 1e9;
        Action<double[], double, Action<int, double, double>> around = delegate(double[] p, double r, Action<int, double, double> what) { for (int k = Math.Max(0, (int)((p[1] - r - Z0) / Cell)); k <= Math.Min(NZ - 1, (int)((p[1] + r - Z0) / Cell)); k++) for (int i = Math.Max(0, (int)((p[0] - r - X0) / Cell)); i <= Math.Min(NX - 1, (int)((p[0] + r - X0) / Cell)); i++) what(k * NX + i, X0 + (i + 0.5) * Cell - p[0], Z0 + (k + 0.5) * Cell - p[1]); };
        foreach (double[] p in lost) around(p, 18, delegate(int c, double dx, double dz) { lack[c] = Math.Min(lack[c], Math.Sqrt(dx * dx + dz * dz)); });
        for (int l = 0; l < kept.Count; l++) { int line = l; List<double[]> p = kept[l]; for (int i = 0; i < p.Count; i++) { double[] a = p[Math.Max(0, i - 1)], b = p[Math.Min(p.Count - 1, i + 1)]; double ux = b[0] - a[0], uz = b[1] - a[1], u = Math.Sqrt(ux * ux + uz * uz); ux /= u; uz /= u; around(p[i], 12, delegate(int c, double dx, double dz) { double d = Math.Sqrt(dx * dx + dz * dz); if (d >= near[c]) return; near[c] = d; by[c] = line; side[c] = dx * uz - dz * ux; /* uphill is on the left hand */ }); } }
        double[] made = (double[])Height.Clone(); for (int c = 0; c < cols; c++)
        {
            if (share[c] <= 0) continue; double q = Math.Round(f[c] / step) * step, y = q + 0.2 * (f[c] - q), t = share[c]; if (near[c] < 12) { double foot = feet[by[c]], top = foot + WallHigh; if (side[c] > 4.2) y = Math.Max(top - 0.3, Math.Min(top + 0.9, y)); else y = Math.Min(foot + 0.3, Math.Max(foot - 1.4, y)); t = Math.Max(t, near[c] < 7 ? Ease(t * 1.5) : t); } else if (lack[c] < 18) t *= Ease((lack[c] - 4) / 14);
            made[c] = Height[c] * (1 - t) + y * t;
        }
        Height = made; Report.Add(string.Format(System.Globalization.CultureInfo.InvariantCulture, "terraces: {0} walls, {1:0} studs, {2} bays", WallLines, WallStuds, Walls.Count));
    }

    // The lines on which the field is `level`, with the higher ground on the left hand of who walks along them; only where `share`
    // is more than `least`.
    List<List<double[]>> Contours(double[] f, double[] share, double level, double least)
    {
        Dictionary<int, int> next = new Dictionary<int, int>(); HashSet<int> ends = new HashSet<int>(); Dictionary<int, double[]> at = new Dictionary<int, double[]>();
        for (int k = 0; k + 1 < NZ; k++) for (int i = 0; i + 1 < NX; i++)
            {
                int c = k * NX + i; int[] q = { c, c + 1, c + NX + 1, c + NX }; bool all = true; int over = 0; for (int e = 0; e < 4; e++) { if (share[q[e]] <= least) all = false; if (f[q[e]] >= level) over++; } if (!all || over == 0 || over == 4) continue;
                List<int> into = new List<int>(), outof = new List<int>(); for (int e = 0; e < 4; e++) { int a = q[e], b = q[(e + 1) % 4]; bool ha = f[a] >= level, hb = f[b] >= level; if (ha == hb) continue; int key = e == 0 ? a * 2 : e == 1 ? a * 2 + 1 : e == 2 ? b * 2 : b * 2 + 1; if (!at.ContainsKey(key)) { double t = (level - f[a]) / (f[b] - f[a]); at[key] = new double[] { X0 + (a % NX + 0.5 + (b % NX - a % NX) * t) * Cell, Z0 + (a / NX + 0.5 + (b / NX - a / NX) * t) * Cell }; } if (ha) into.Add(key); else outof.Add(key); }
                // going round a cell east, south, west, north: where the corners go from high to low the line leaves with the high ground on its left
                for (int e = 0; e < into.Count; e++) { next[outof[e]] = into[e]; ends.Add(into[e]); }
            }
        List<List<double[]>> all_ = new List<List<double[]>>(); Func<int, List<double[]>> follow = delegate(int from) { List<double[]> l = new List<double[]>(); int p = from, to; l.Add(at[p]); while (next.TryGetValue(p, out to)) { next.Remove(p); l.Add(at[to]); p = to; } return l; };
        List<int> heads = new List<int>(); foreach (int key in next.Keys) if (!ends.Contains(key)) heads.Add(key); heads.Sort(); foreach (int key in heads) all_.Add(follow(key)); while (next.Count > 0) { int first = int.MaxValue; foreach (int key in next.Keys) first = Math.Min(first, key); all_.Add(follow(first)); }
        all_.RemoveAll(delegate(List<double[]> l) { return l.Count < 3; }); return all_;
    }
    static List<double[]> Even(List<double[]> line, double step) { List<double[]> r = new List<double[]>(); r.Add(line[0]); double left = step; for (int i = 0; i + 1 < line.Count; i++) { double[] a = line[i], b = line[i + 1]; double l = Math.Sqrt(Far2(a, b)), s = 0; while (l - s >= left) { s += left; r.Add(new double[] { a[0] + (b[0] - a[0]) * s / l, a[1] + (b[1] - a[1]) * s / l }); left = step; } left -= l - s; } return r; }
    static List<double[]> Softer(List<double[]> p, bool ring) { int n = p.Count; List<double[]> r = new List<double[]>(); for (int i = 0; i < n; i++) { int reach = ring ? 5 : Math.Min(5, Math.Min(i, n - 1 - i)); double x = 0, z = 0; for (int d = -reach; d <= reach; d++) { double[] q = p[(i + d + n) % n]; x += q[0]; z += q[1]; } r.Add(new double[] { x / (reach * 2 + 1), z / (reach * 2 + 1) }); } return r; }

    // The bays of one line, null when it is too short or turns too sharply to be built.
    List<IsleWall> BaysOn(List<double[]> p, double foot, bool ring)
    {
        double all = (p.Count - 1) * 2; int n = (int)Math.Round(all / Bay); if (n < 2) return null; List<IsleWall> r = new List<IsleWall>(); double[][] joint = new double[n + 1][]; for (int i = 0; i <= n; i++) { double a = (p.Count - 1) * (double)i / n; int k = Math.Min(p.Count - 2, (int)a); joint[i] = new double[] { p[k][0] + (p[k + 1][0] - p[k][0]) * (a - k), p[k][1] + (p[k + 1][1] - p[k][1]) * (a - k) }; }
        string ward = WardOf[CellAt(joint[n / 2][0], joint[n / 2][1])]; bool green = ward == "GLASSHOUSE_TERRACES" || ward == "APOTHECARY_WALK" || ward == "KITE_GREEN"; double seed = Math.Floor(p[0][0]) * 0.17 + Math.Floor(p[0][1]) * 0.29; string last = ""; int stair = -1;
        if (n >= 5) { double best = 0.995; for (int i = 1; i + 3 <= n; i++) { double[] a = joint[i], b = joint[i + 1], c = joint[i + 2]; double l1 = Math.Sqrt(Far2(a, b)), l2 = Math.Sqrt(Far2(b, c)), dot = ((b[0] - a[0]) * (c[0] - b[0]) + (b[1] - a[1]) * (c[1] - b[1])) / l1 / l2; if (l1 + l2 < 26 || l1 + l2 > 31) continue; double ux = (c[0] - a[0]) / (l1 + l2), uz = (c[1] - a[1]) / (l1 + l2); bool free = true; for (double s = -14; s <= 14; s += 4) for (double d = 2; d <= 9; d += 3.5) { double x = b[0] + ux * s - uz * d, z = b[1] + uz * s + ux * d; int q = CellAt(x, z); if (q < 0 || Away[q] < 3 || Wet[q] != 0) free = false; } if (free && dot > best) { best = dot; stair = i; } } }
        for (int i = 0; i < n; i++)
        {
            double[] a = joint[i], b = joint[i + 1]; string model; if (i == stair) { b = joint[i + 2]; model = "HillStair"; } else { double h = Hash(seed + i * 3.1, 1.7); string[] pool = green ? new string[] { "HillGreen", "HillPlain", "HillGreen", "HillArch", "HillNiche" } : new string[] { "HillArch", "HillPlain", "HillArch", "HillGreen", "HillNiche" }; model = pool[h < 0.3 ? 0 : h < 0.55 ? 1 : h < 0.74 ? 2 : h < 0.91 ? 3 : 4]; if (model == "HillNiche" && last == model) model = pool[1]; }
            // who looks at the face has the line running from the right hand to the left: uphill is behind it
            double dx = b[0] - a[0], dz = b[1] - a[1], l = Math.Sqrt(dx * dx + dz * dz), base_ = model == "HillStair" ? 28 : Bay; r.Add(new IsleWall { Model = model, Ward = WardOf[CellAt((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)], P = new double[] { (a[0] + b[0]) / 2, foot, (a[1] + b[1]) / 2 }, Yaw = Math.Atan2(-dz, dx) * 180 / Math.PI, Wide = Math.Round(l / base_, 3), Half = l / 2 }); last = model; if (i == stair) i++;
        }
        if (!ring) for (int e = 0; e < 2; e++) { double[] a = e == 0 ? joint[0] : joint[n]; IsleWall by = e == 0 ? r[0] : r[r.Count - 1]; r.Add(new IsleWall { Model = "HillEnd", Ward = by.Ward, P = new double[] { a[0], foot, a[1] }, Yaw = by.Yaw, Wide = 1, Half = 1.7 }); }
        return r;
    }
    // Whether something would stand in or on a wall of the terraces.
    public bool Walled(double x, double z, double room) { foreach (IsleWall w in Walls) { double dx = x - w.P[0], dz = z - w.P[2]; if (dx * dx + dz * dz > 900) continue; double a = w.Yaw * Math.PI / 180, u = dx * Math.Cos(a) - dz * Math.Sin(a), v = dx * Math.Sin(a) + dz * Math.Cos(a); /* v: outwards, before the face */ if (Math.Abs(u) < w.Half + room && v < (w.Model == "HillStair" ? 6 : 1) + room && v > -WallDeep - room) return true; } return false; }
}

public partial class WardPlan
{
    void HillWalls()
    {
        foreach (IsleWall w in Land.Walls)
        {
            if (w.Ward != Id) continue; Here(w.P[0], w.P[1], w.P[2], w.Yaw); Modules.Add(new WardModule { Name = w.Model, P = w.P, Yaw = w.Yaw, S = new double[] { w.Wide, 1, 1 } });
            if (w.Model == "HillStair") { foreach (double[] b in Blend.Solids(w.Model)) Stone(b); continue; } bool end = w.Model == "HillEnd"; Dictionary<string, object> said = Said("isle", "True");
            Lay("BOX", "Terrace", At(0, (Isle.WallHigh - 6) / 2 + (end ? 1.4 : 0), -Isle.WallDeep / 2, 0), w.Half + 0.3, (Isle.WallHigh + 6) / 2 + (end ? 1.4 : 0), Isle.WallDeep / 2, 0, said); if (!end) Lay("BOX", "Terrace", At(0, Isle.WallHigh + 1.7, -0.35, 0), w.Half, 1.7, 0.6, 0, said);
        }
    }
}

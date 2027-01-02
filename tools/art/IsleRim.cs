// IsleRim: the cliffs of the island (GT-RESET-02, boards 01 MASTER and 02 VIEWS). The coast that Isle.cs finds becomes a chain of
// straight pieces, and before each of them hangs a curtain of rock from Blender (tools/blender/rock.py: CliffA to CliffC), leaning with
// the rim, so that three models clothe the whole island. Below it hang free stalactites. The walkable mass behind the curtains stays
// Roblox Terrain (Rock.cs). C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public class IsleCrag { public double[] A, B; /* the rim from A to B, with the land on the right hand: x, y, z */ public string Model, Ward; public double Yaw, Roll, Wide, Tall; public double[] P; }

public partial class Isle
{
    public List<double[]> Springs = new List<double[]>(); // small falls out of the grass of the rim: x, y, z, yaw, which
    public List<IsleCrag> Crags = new List<IsleCrag>(); public List<double[]> Spikes = new List<double[]>(); // x, y, z, yaw, size, which
    static readonly double[] Deep = { 150, 96, 225 }; // of CliffA to CliffC

    // The outlines of the land, counted so that the land is on the right hand of who walks along them.
    List<List<double[]>> Outlines()
    {
        Dictionary<int, List<int>> next = new Dictionary<int, List<int>>(); int w = NX + 1; Action<int, int, int, int> edge = delegate(int a, int b, int c, int d) { int from = b * w + a; List<int> l; if (!next.TryGetValue(from, out l)) next[from] = l = new List<int>(); l.Add(d * w + c); }; Func<int, int, bool> land = delegate(int i, int k) { return i >= 0 && k >= 0 && i < NX && k < NZ && Land[k * NX + i]; };
        for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { if (!land(i, k)) continue; if (!land(i, k - 1)) edge(i, k, i + 1, k); if (!land(i + 1, k)) edge(i + 1, k, i + 1, k + 1); if (!land(i, k + 1)) edge(i + 1, k + 1, i, k + 1); if (!land(i - 1, k)) edge(i, k + 1, i, k); }
        List<List<double[]>> all = new List<List<double[]>>(); while (next.Count > 0)
        {
            int first = 0; foreach (int key in next.Keys) { first = key; break; } int at = first, was = -1; List<double[]> loop = new List<double[]>(); do { List<int> l = next[at]; int pick = 0; if (l.Count > 1 && was >= 0) { int dx = at % w - was % w, dz = at / w - was / w; for (int q = 0; q < l.Count; q++) if (l[q] % w - at % w == -dz && l[q] / w - at / w == dx) pick = q; } int to = l[pick]; l.RemoveAt(pick); if (l.Count == 0) next.Remove(at); loop.Add(new double[] { X0 + at % w * Cell, Z0 + at / w * Cell }); was = at; at = to; } while (at != first && next.ContainsKey(at)); all.Add(loop);
        }
        return all;
    }

    // Makes the coast a chain of straight pieces of at most 78 studs and the land what they enclose.
    void Coastline()
    {
        List<List<double[]>> chains = new List<List<double[]>>(); foreach (List<double[]> raw in Outlines())
        {
            int n = raw.Count; double area = 0; for (int i = 0; i < n; i++) { double[] a = raw[i], b = raw[(i + 1) % n]; area += a[0] * b[1] - b[0] * a[1]; } if (n * Cell < 170) continue; // a crumb or a pinhole: gone
            List<double[]> p = raw; for (int round = 0; round < 3; round++) { List<double[]> s = new List<double[]>(); for (int i = 0; i < n; i++) { double x = 0, z = 0; for (int d = -3; d <= 3; d++) { double[] q = p[(i + d + n) % n]; x += q[0]; z += q[1]; } s.Add(new double[] { x / 7, z / 7 }); } p = s; }
            List<int> cut = new List<int>(); cut.Add(0); int at = 0; while (at < n)
            {
                int best = Math.Min(n, at + 6); for (int to = at + 6; to <= n; to++) { double[] a = p[at], b = p[to % n]; double dx = b[0] - a[0], dz = b[1] - a[1], l = Math.Sqrt(dx * dx + dz * dz); if (l > 78) break; double off = 0; for (int i = at; i < to; i++) off = Math.Max(off, Math.Abs((p[i % n][0] - a[0]) * dz - (p[i % n][1] - a[1]) * dx) / Math.Max(1, l)); if (off > 5) break; best = to; }
                at = best; if (at < n) cut.Add(at);
            }
            if (cut.Count > 3 && Far2(p[cut[cut.Count - 1]], p[0]) < 26 * 26) cut.RemoveAt(cut.Count - 1); List<double[]> chain = new List<double[]>(); int m = cut.Count;
            for (int i = 0; i < m; i++) { double[] a = p[cut[(i + m - 1) % m]], b = p[cut[i]], c = p[cut[(i + 1) % m]]; double dx = c[0] - a[0], dz = c[1] - a[1], l = Math.Sqrt(dx * dx + dz * dz); chain.Add(new double[] { b[0] + dz / l * 2.5, b[1] - dx / l * 2.5 }); } chains.Add(chain);
        }
        for (int k = 0; k < NZ; k++) for (int i = 0; i < NX; i++) { double x = X0 + (i + 0.5) * Cell, z = Z0 + (k + 0.5) * Cell; bool inside = false; foreach (List<double[]> c in chains) if (Inside(c, x, z)) inside = !inside; Land[k * NX + i] = inside; }
        foreach (List<double[]> c in chains) for (int i = 0; i < c.Count; i++) { double[] a = c[i], b = c[(i + 1) % c.Count]; Crags.Add(new IsleCrag { A = new double[] { a[0], 0, a[1] }, B = new double[] { b[0], 0, b[1] } }); }
    }
    static double Far2(double[] a, double[] b) { return (a[0] - b[0]) * (a[0] - b[0]) + (a[1] - b[1]) * (a[1] - b[1]); }

    const double Sunk = 3.4; // studs
    // Where the ground is taken away under something that brings its own floor ("carve" of isle.json): nothing grows there.
    public bool Hollowed(double x, double z)
    {
        object carve; if (Raw.TryGetValue("carve", out carve)) foreach (object item in (object[])carve) { double[] b = Row(item); if (x > b[0] - 3 && x < b[1] + 3 && z > b[4] - 3 && z < b[5] + 3) return true; }
        return false;
    }

    // The rim lies as the ground behind it does, evenly from corner to corner; the free ground near it follows.
    void Rims()
    {
        int was = -1; for (int n = 0; n < Crags.Count; n++)
        {
            IsleCrag g = Crags[n]; double dx = g.B[0] - g.A[0], dz = g.B[2] - g.A[2], l = Math.Sqrt(dx * dx + dz * dz), nx = dz / l, nz = -dx / l; dx /= l; dz /= l; double s0 = 0, s1 = 0, s2 = 0, sy = 0, sty = 0; Dictionary<string, int> wards = new Dictionary<string, int>(); double wide = 0;
            for (double t = 2; t < l; t += 4) for (double e = 5; e < 14; e += 4) { double x = g.A[0] + dx * t - nx * e, z = g.A[2] + dz * t - nz * e; if (!LandAt(x, z)) continue; int c = CellAt(x, z); double y = HeightAt(x, z), k = t / l - 0.5; if (Wet[c] != 0) y = WaterY[c] + 0.8; s0++; s1 += k; s2 += k * k; sy += y; sty += k * y; int q; wards.TryGetValue(WardOf[c], out q); wards[WardOf[c]] = q + 1; }
            for (double e = 10; e < 200; e += 10) { double x = (g.A[0] + g.B[0]) / 2 - nx * e, z = (g.A[2] + g.B[2]) / 2 - nz * e; if (!LandAt(x, z)) break; wide = e; }
            if (s0 == 0) { g.Model = null; continue; } double mean = sy / s0, bar = s1 / s0, lean = s2 - s1 * bar < 1e-6 ? 0 : (sty - bar * sy) / (s2 - s1 * bar); lean = Math.Max(-0.55 * l, Math.Min(0.55 * l, lean)); g.A[1] = mean + lean * (-0.5 - bar); g.B[1] = mean + lean * (0.5 - bar);
            foreach (KeyValuePair<string, int> w in wards) if (g.Ward == null || w.Value > wards[g.Ward]) g.Ward = w.Key; double deep = 0; for (double e = 14; e < 64; e += 12) deep = Math.Max(deep, Root((g.A[0] + g.B[0]) / 2 - nx * e, (g.A[2] + g.B[2]) / 2 - nz * e)); double want = Math.Max(72, Math.Min(270, 62 + Math.Min(40, wide * 0.5) + deep * 0.8 + 44 * (Hash(g.A[0] * 0.01, g.A[2] * 0.01) - 0.4))); int pick = 0; double best = 1e9; for (int q = 0; q < Deep.Length; q++) { double off = Math.Abs(Math.Log(want / Deep[q])) + 0.4 * Hash(g.A[0] * 0.013 + q * 7.7, g.A[2] * 0.017) + (q == was ? 0.45 : 0); if (off < best) { best = off; pick = q; } } was = pick;
            g.Model = "Cliff" + "ABC"[pick]; g.Tall = Math.Max(0.6, Math.Min(1.25, want / Deep[pick])); g.Wide = (l + 14) / 84; g.Yaw = Math.Atan2(nx, nz) * 180 / Math.PI; g.Roll = Math.Atan2(g.A[1] - g.B[1], l) * 180 / Math.PI; g.P = new double[] { (g.A[0] + g.B[0]) / 2 - nx * 4, (g.A[1] + g.B[1]) / 2, (g.A[2] + g.B[2]) / 2 - nz * 4 };
        }
        Crags.RemoveAll(delegate(IsleCrag g) { return g.Model == null; });
        foreach (IsleCrag g in Crags) foreach (IsleCrag h in Crags) if (g != h && Far2(new double[] { g.B[0], g.B[2] }, new double[] { h.A[0], h.A[2] }) < 1) { g.B[1] = h.A[1] = (g.B[1] + h.A[1]) / 2; break; } // two neighbours meet at one height: no slab stands out of the lawn on its edge
        foreach (IsleCrag g in Crags) { double l = Math.Sqrt(Far2(new double[] { g.A[0], g.A[2] }, new double[] { g.B[0], g.B[2] })); g.P[1] = (g.A[1] + g.B[1]) / 2; g.Roll = Math.Atan2(g.A[1] - g.B[1], l) * 180 / Math.PI; }
        foreach (IsleCrag g in Crags) { bool under = false; for (double t = 0; t <= 1; t += 0.05) { double x = g.A[0] + (g.B[0] - g.A[0]) * t, z = g.A[2] + (g.B[2] - g.A[2]) * t; if (!Hollowed(x, z)) continue; under = true; } if (under) g.P[1] -= Sunk; } // its crown of grass stays under the floor that covers it
        Bury(); double[] most = new double[NX * NZ];
        foreach (IsleCrag g in Crags)
        {
            if (chamber != null && Shaft((g.A[0] + g.B[0]) / 2, (g.A[2] + g.B[2]) / 2, 0) < 1.2) { g.A[1] = g.B[1] = g.P[1] = chamber[6] + 1; g.Roll = 0; continue; } // around the chamber the rock begins at the foot of its lower arcade
            double dx = g.B[0] - g.A[0], dz = g.B[2] - g.A[2], l = Math.Sqrt(dx * dx + dz * dz); dx /= l; dz /= l; int i0 = (int)((Math.Min(g.A[0], g.B[0]) - 18 - X0) / Cell), i1 = (int)((Math.Max(g.A[0], g.B[0]) + 18 - X0) / Cell), k0 = (int)((Math.Min(g.A[2], g.B[2]) - 18 - Z0) / Cell), k1 = (int)((Math.Max(g.A[2], g.B[2]) + 18 - Z0) / Cell);
            for (int k = Math.Max(0, k0); k <= Math.Min(NZ - 1, k1); k++) for (int i = Math.Max(0, i0); i <= Math.Min(NX - 1, i1); i++) { int c = k * NX + i; if (!Land[c] || fixedAt[c] < 0.5 || Wet[c] != 0) continue; double x = X0 + (i + 0.5) * Cell - g.A[0], z = Z0 + (k + 0.5) * Cell - g.A[2], t = (x * dx + z * dz) / l, d = -x * dz + z * dx; if (t < 0 || t > 1 || d < -4 || d > 18) continue; double near = 1 - Ease((d - 6) / 12); if (near <= most[c]) continue; double y = g.A[1] + (g.B[1] - g.A[1]) * t - 0.5; Height[c] = Height[c] * (1 - near) + y * near; most[c] = near; }
        }
    }

    // Where an avenue or a square goes over the rim, no rock and no lawn of the curtain may come up through its paving.
    double PavedAt(double x, double z)
    {
        double low = double.NaN; foreach (IsleNode n in Nodes.Values) if ((n.X - x) * (n.X - x) + (n.Z - z) * (n.Z - z) < n.R * n.R) low = n.Y;
        foreach (IsleStreet s in Streets) { double at, d = s.Line.Near(x, z, out at); if (d > s.Wide / 2 + 0.6) continue; double y = s.Line.At(at)[1]; if (double.IsNaN(low) || y < low) low = y; } return low;
    }
    void Bury()
    {
        Dictionary<string, List<double[]>> shapes = new Dictionary<string, List<double[]>>(); foreach (IsleCrag g in Crags)
        {
            List<double[]> all; if (!shapes.TryGetValue(g.Model, out all)) { shapes[g.Model] = all = new List<double[]>(); HashSet<long> seen = new HashSet<long>(); foreach (double[] p in Blend.Points(g.Model)) if (p[1] > -26 && seen.Add((long)(p[0] * 2 + 4000) * 100000000 + (long)(p[1] * 2 + 4000) * 10000 + (long)(p[2] * 2 + 4000))) all.Add(p); }
            // the end that is nearer to the place goes down more, until nothing of the crown is above the paving
            double l2 = Far2(new double[] { g.A[0], g.A[2] }, new double[] { g.B[0], g.B[2] }), sunk = g.P[1] - (g.A[1] + g.B[1]) / 2; for (int round = 0; round < 12; round++)
            {
                double[] worst; double need = Over(g, all, out worst); if (worst == null) break; if (round == 11) { Console.WriteLine("problem: a cliff of {0} stands {1:0.0} over the paving at {2:0}, {3:0}, {4:0}", g.Ward, need, worst[0], worst[1], worst[2]); break; }
                double t = Math.Max(0, Math.Min(1, ((worst[0] - g.A[0]) * (g.B[0] - g.A[0]) + (worst[2] - g.A[2]) * (g.B[2] - g.A[2])) / l2)), k = (need + 0.1) / ((1 - t) * (1 - t) + t * t); g.A[1] -= k * (1 - t); g.B[1] -= k * t; g.P[1] = (g.A[1] + g.B[1]) / 2 + sunk; g.Roll = Math.Atan2(g.A[1] - g.B[1], Math.Sqrt(l2)) * 180 / Math.PI;
            }
        }
    }
    // How far the crown of a curtain stands out of a paving (or lies less than 0.9 under it), and where.
    double Over(IsleCrag g, List<double[]> all, out double[] worst)
    {
        KitFrame f = KitFrame.Facing(g.P[0], g.P[1], g.P[2], g.Yaw, false); double a = g.Roll * Math.PI / 180, need = 0; f = new KitFrame(f.O[0], f.O[1], f.O[2], f.Turn(new double[] { -Math.Sin(a), Math.Cos(a), 0 }), f.W); worst = null;
        foreach (double[] p in all) { double[] w = f.Point(new double[] { p[0] * g.Wide, p[1] * g.Tall, p[2] }); if (w[1] < g.P[1] - 24) continue; double y = PavedAt(w[0], w[2]); if (double.IsNaN(y) || w[1] - y + 0.9 <= need) continue; need = w[1] - y + 0.9; worst = w; } return need;
    }

    // How deep the rock goes under a place that is `inner` studs from the rim; Rock.cs shapes it, the stalactites hang from it.
    // Between the roots (isle.json: [x, z, radius, depth]) the island is thin, so that the sky shows through under it and every mass
    // ends in a point of its own.
    public double Keel(double x, double z, double height, double inner, double most) { double t = Math.Min(1, inner / most), lumps = 0.84 + 0.3 * Noise(x / 74, z / 74, 1.5) + 0.2 * Noise(x / 31, z / 31, 4.5); return Math.Min(30, 10 + inner * 2.2) + (30 * Math.Pow(t, 0.6) + Root(x, z) * Math.Min(1, 0.25 + inner / 46)) * Math.Max(0.4, lumps); }
    List<double[]> roots;
    public double Root(double x, double z)
    {
        if (roots == null) { roots = new List<double[]>(); foreach (object item in List(Raw, "roots")) roots.Add(Row(item)); } double best = 0, bend = 14 * Noise(x / 47, z / 47, 3.3);
        foreach (double[] r in roots) { double d = (Math.Sqrt((r[0] - x) * (r[0] - x) + (r[1] - z) * (r[1] - z)) + bend) / r[2]; if (d < 1) best = Math.Max(best, r[3] * Math.Pow(1 - Math.Max(0, d), 0.78)); } return best;
    }
    public double Refer(double height) { return Math.Min(height, 128 + (height - 128) * 0.6); }
    public double Most() { double m = 1; foreach (double d in Inner) m = Math.Max(m, d); return m; }
    void Hang()
    {
        const double step = 58; double most = Most(); for (double z = Z0; z < Z0 + NZ * Cell; z += step) for (double x = X0; x < X0 + NX * Cell; x += step)
            {
                double h1 = Hash(x * 0.11, z * 0.19), h2 = Hash(x * 0.23 + 3, z * 0.05), px = x + (h1 - 0.5) * step * 0.7, pz = z + (h2 - 0.5) * step * 0.7; int c = CellAt(px, pz); if (c < 0 || !Land[c] || Inner[c] < 20) continue; double root = Root(px, pz); if (root < 30 && h1 > 0.3 || root < 80 && h2 > 0.74) continue; /* the necks stay clean, and the rock between them shows */ double y = Refer(Height[c]) - Keel(px, pz, Height[c], Inner[c], most); Spikes.Add(new double[] { px, y + 24, pz, h1 * 360, Math.Min(2.1, 0.46 + 0.95 * Math.Pow(h2, 2.4) + root / 230), (int)(h1 * 7) % 3 });
            }
    }
}

public partial class WardPlan
{
    // What of the rim and of the underside is this ward's to draw.
    void Rims()
    {
        foreach (IsleCrag g in Land.Crags) if (g.Ward == Id) Modules.Add(new WardModule { Name = g.Model, P = g.P, Yaw = g.Yaw, Roll = g.Roll, S = new double[] { Math.Round(g.Wide, 3), Math.Round(g.Tall, 3), 1 } });
        foreach (double[] s in Land.Spikes) { int c = Land.CellAt(s[0], s[2]); if (c >= 0 && Land.WardOf[c] == Id) Modules.Add(new WardModule { Name = "Spike" + "ABC"[(int)s[5]], P = new double[] { s[0], s[1], s[2] }, Yaw = s[3], S = new double[] { s[4], s[4], s[4] } }); }
    }
}

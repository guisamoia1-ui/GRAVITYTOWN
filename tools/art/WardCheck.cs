// WardCheck: proves two things about a plan before anybody opens Studio.
//   1. Closed: nobody of an avatar's size gets out of the ward, whatever gravity does. From the checkpoints and rings,
//      the air is filled cube by cube; it must never reach the empty sky. The gates count as closed.
//   2. Reachable: from the first gate, every other gate, terminal and checkpoint can be walked to under cover alone, so
//      it works in both phases.
// The walked ways are kept: the route tests in Studio drive the avatar along them. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;

public class WardRoute { public string To; public List<double[]> Points; public double Length; }

public class WardCheck
{
    const double Step = 0.75;
    readonly WardPlan plan; readonly List<WardPiece> solids = new List<WardPiece>(); readonly List<WardPiece> zones = new List<WardPiece>();
    double[] low = { 1e9, 1e9, 1e9 }, high = { -1e9, -1e9, -1e9 }; int nx, ny, nz; byte[] grid;
    public List<string> Problems = new List<string>(); public List<WardRoute> Routes = new List<WardRoute>(); public long Air; Dictionary<int, int> reached;

    // `around`: solid boxes of what stands next to the ward (Clockgate).
    public WardCheck(WardPlan p, List<WardPiece> around)
    {
        plan = p;
        foreach (WardPiece q in p.Pieces) { if (q.Solid) { solids.Add(q); double[] r = q.Reach(0); for (int a = 0; a < 3; a++) { low[a] = Math.Min(low[a], q.F.O[a] - r[a]); high[a] = Math.Max(high[a], q.F.O[a] + r[a]); } } if (q.Kind == "ZONE") zones.Add(q); }
        for (int a = 0; a < 3; a++) { low[a] -= 8; high[a] += 8; }
        if (around != null) solids.AddRange(around);
        nx = (int)((high[0] - low[0]) / Step) + 1; ny = (int)((high[1] - low[1]) / Step) + 1; nz = (int)((high[2] - low[2]) / Step) + 1;
        if ((long)nx * ny * nz > 1500000000L) throw new InvalidOperationException("the ward is too large to check in one go");
        grid = new byte[(long)nx * ny * nz];
    }

    int At(int i, int j, int k) { return (j * nz + k) * nx + i; }
    double[] Middle(int c) { int i = c % nx, r = c / nx, k = r % nz, j = r / nz; return new double[] { low[0] + (i + 0.5) * Step, low[1] + (j + 0.5) * Step, low[2] + (k + 0.5) * Step }; }
    int Cell(double[] p) { return At((int)((p[0] - low[0]) / Step), (int)((p[1] - low[1]) / Step), (int)((p[2] - low[2]) / Step)); }

    void Mark(WardPiece p, double side, double up, byte value)
    {
        double[] r = p.Reach(Math.Max(side, up)); int[] a = new int[3], b = new int[3]; int[] n = { nx, ny, nz };
        for (int i = 0; i < 3; i++) { a[i] = Math.Max(0, (int)((p.F.O[i] - r[i] - low[i]) / Step)); b[i] = Math.Min(n[i] - 1, (int)((p.F.O[i] + r[i] - low[i]) / Step)); }
        for (int j = a[1]; j <= b[1]; j++) for (int k = a[2]; k <= b[2]; k++) for (int i = a[0]; i <= b[0]; i++)
                {
                    double[] q = p.Local(new double[] { low[0] + (i + 0.5) * Step, low[1] + (j + 0.5) * Step, low[2] + (k + 0.5) * Step });
                    if (Math.Abs(q[0]) <= p.X + side && Math.Abs(q[1]) <= p.Y + up && Math.Abs(q[2]) <= p.Z + side) grid[At(i, j, k)] = value;
                }
    }

    static string Text(double[] p) { return string.Format(CultureInfo.InvariantCulture, "({0:0.0}, {1:0.0}, {2:0.0})", p[0], p[1], p[2]); }

    // People stand where gravity never lifts them: under a roof that is a stable zone.
    public void Residents()
    {
        foreach (WardPoint p in plan.Points) if (p.Kind == "PERSON")
            {
                bool safe = false;
                foreach (WardPiece z in plan.Pieces) if (z.Kind == "ZONE") { double[] q = z.Local(new double[] { p.P[0], p.P[1] + 3, p.P[2] }); safe = safe || (Math.Abs(q[0]) <= z.X && Math.Abs(q[1]) <= z.Y && Math.Abs(q[2]) <= z.Z); }
                if (!safe) Problems.Add("PERSON " + p.Id + " stands in the open " + Text(p.P));
            }
    }

    // --- 1. closed ------------------------------------------------------------------------------------------------------

    public void Closed()
    {
        Array.Clear(grid, 0, grid.Length);
        foreach (WardPiece s in solids) Mark(s, 0.9, 0.9, 1);
        foreach (WardGate g in plan.Gates) Mark(g.Box, 0.2, 0.2, 1);
        List<int> queue = new List<int>(), parent = new List<int>();
        foreach (WardPoint p in plan.Points) if (p.Kind == "CHECKPOINT" || p.Kind == "ANCHOR" || p.Kind == "TERMINAL")
            {
                int c = Cell(new double[] { p.P[0], p.P[1] + (p.Kind == "ANCHOR" ? 0 : 3), p.P[2] });
                if (grid[c] == 1 && p.Kind == "ANCHOR") c += nx * nz; // its own post ends right below it
                if (grid[c] == 1) { Problems.Add(p.Kind + " " + p.Id + " is inside something solid"); continue; }
                if (grid[c] == 0) { grid[c] = 2; queue.Add(c); parent.Add(-1); }
            }
        int row = nx, layer = nx * nz;
        for (int head = 0; head < queue.Count; head++)
        {
            int c = queue[head], i = c % nx, r = c / nx, k = r % nz, j = r / nz;
            if (i == 0 || j == 0 || k == 0 || i == nx - 1 || j == ny - 1 || k == nz - 1)
            {
                List<double[]> way = new List<double[]>(); for (int q = head; q >= 0; q = parent[q]) way.Add(Middle(queue[q]));
                way.Reverse(); StringBuilder s = new StringBuilder("one can get out:"); double[] last = null;
                foreach (double[] p in way) if (last == null || Math.Abs(p[0] - last[0]) + Math.Abs(p[1] - last[1]) + Math.Abs(p[2] - last[2]) > 5) { s.Append(" ").Append(Text(p)); last = p; }
                Problems.Add(s.ToString()); return;
            }
            Go(c - 1, head, queue, parent); Go(c + 1, head, queue, parent); Go(c - row, head, queue, parent); Go(c + row, head, queue, parent); Go(c - layer, head, queue, parent); Go(c + layer, head, queue, parent);
        }
        Air = queue.Count;
    }
    void Go(int c, int from, List<int> queue, List<int> parent) { if (grid[c] == 0) { grid[c] = 2; queue.Add(c); parent.Add(from); } }

    // --- 2. reachable ---------------------------------------------------------------------------------------------------

    const byte Solid = 1, Stand = 4, Seen = 8;

    public void Reachable()
    {
        Array.Clear(grid, 0, grid.Length);
        foreach (WardPiece s in solids) Mark(s, 1.15, 0.9, Solid);
        // where one can stand under cover: something below, room for the head above
        int layer = nx * nz, tall = (int)Math.Ceiling(3.4 / Step);
        bool[] covered = new bool[grid.Length];
        foreach (WardPiece z in zones)
        {
            double[] r = z.Reach(0); int[] a = new int[3], b = new int[3]; int[] n = { nx, ny, nz };
            for (int i = 0; i < 3; i++) { a[i] = Math.Max(0, (int)((z.F.O[i] - r[i] - low[i]) / Step)); b[i] = Math.Min(n[i] - 1, (int)((z.F.O[i] + r[i] - low[i]) / Step)); }
            for (int j = a[1]; j <= b[1]; j++) for (int k = a[2]; k <= b[2]; k++) for (int i = a[0]; i <= b[0]; i++)
                    {
                        double[] q = z.Local(new double[] { low[0] + (i + 0.5) * Step, low[1] + (j + 0.5) * Step + 1.6, low[2] + (k + 0.5) * Step }); // the middle of the body
                        if (Math.Abs(q[0]) <= z.X && Math.Abs(q[1]) <= z.Y && Math.Abs(q[2]) <= z.Z) covered[At(i, j, k)] = true;
                    }
        }
        for (int c = layer; c < grid.Length - layer * (tall + 1); c++)
        {
            if (grid[c] == Solid || !covered[c] || (grid[c - layer] & Solid) == 0) continue;
            bool room = true; for (int t = 1; t <= tall && room; t++) room = grid[c + layer * t] != Solid;
            if (room) grid[c] |= Stand;
        }
        List<KeyValuePair<string, double[]>> targets = new List<KeyValuePair<string, double[]>>();
        foreach (WardGate g in plan.Gates) targets.Add(new KeyValuePair<string, double[]>(g.Id, g.From == plan.Id ? g.A : g.B));
        foreach (WardPoint p in plan.Points) if (p.Kind == "TERMINAL" || p.Kind == "CHECKPOINT") targets.Add(new KeyValuePair<string, double[]>(p.Id, p.P));
        if (targets.Count == 0) { Problems.Add("no gate, terminal or checkpoint"); return; }
        for (int first = 0; first < targets.Count; first++)
        {
            int start = Foot(targets[first].Value); if (start < 0) { Problems.Add(targets[first].Key + " is not on a covered floor " + Text(targets[first].Value)); if (first == 0) return; continue; }
            Dictionary<int, int> from = Spread(start); if (first == 0) reached = from;
            for (int n = first == 0 ? 0 : first + 1; n < targets.Count; n++)
            {
                int end = Foot(targets[n].Value); if (end < 0) continue;
                if (!from.ContainsKey(end)) { if (first == 0) Problems.Add(targets[n].Key + " cannot be reached under cover from " + targets[0].Key + Nearest(from, targets[n].Value)); continue; }
                List<int> cells = new List<int>(); for (int c = end; c >= 0; c = from[c]) cells.Add(c); cells.Reverse();
                WardRoute route = new WardRoute { To = targets[n].Key, Points = new List<double[]>() }; int at = 0; route.Points.Add(Floor(cells[0]));
                while (at < cells.Count - 1) { int far = at + 1; for (int t = Math.Min(cells.Count - 1, at + 160); t > at + 1; t--) if (Straight(cells[at], cells[t])) { far = t; break; } route.Points.Add(Floor(cells[far])); at = far; }
                for (int i = 1; i < route.Points.Count; i++) { double[] a = route.Points[i - 1], b = route.Points[i]; route.Length += Math.Sqrt(Math.Pow(a[0] - b[0], 2) + Math.Pow(a[1] - b[1], 2) + Math.Pow(a[2] - b[2], 2)); }
                if (first == 0) Routes.Add(route); int before = -1; foreach (double[] p in route.Points) { int node = Node(p); if (before >= 0 && node != before) { long key = (long)Math.Min(before, node) * 100000 + Math.Max(before, node); if (!edges.Contains(key)) { edges.Add(key); } } before = node; }
            }
        }
    }

    // The streets of the ward as a graph, for the guide in the game: the shortest covered ways between all its addresses.
    readonly List<double[]> nodes = new List<double[]>(); readonly List<long> edges = new List<long>();
    int Node(double[] p) { for (int i = 0; i < nodes.Count; i++) if (Math.Abs(nodes[i][0] - p[0]) + Math.Abs(nodes[i][2] - p[2]) < 2.6 && Math.Abs(nodes[i][1] - p[1]) < 2) return i; nodes.Add(p); return nodes.Count - 1; }
    public string GraphLuau()
    {
        StringBuilder s = new StringBuilder("\t\tnodes = { "); foreach (double[] p in nodes) s.Append(string.Format(CultureInfo.InvariantCulture, "Vector3.new({0:0.#}, {1:0.#}, {2:0.#}), ", p[0], p[1], p[2]));
        s.Append("},\n\t\tedges = { "); foreach (long e in edges) s.Append(e / 100000 + 1).Append(", ").Append(e % 100000 + 1).Append(", "); return s.Append("},\n").ToString();
    }

    Dictionary<int, int> Spread(int start)
    {
        Dictionary<int, int> from = new Dictionary<int, int>(); Queue<int> queue = new Queue<int>(); queue.Enqueue(start); from[start] = -1; int layer = nx * nz; int[] sides = { -1, 1, -nx, nx };
        while (queue.Count > 0)
        {
            int c = queue.Dequeue();
            foreach (int side in sides) for (int up = -1; up <= 1; up++) { int t = c + side + up * layer; if (t < 0 || t >= grid.Length || (grid[t] & Stand) == 0 || from.ContainsKey(t)) continue; from[t] = c; queue.Enqueue(t); }
        }
        return from;
    }

    public string Probe(double x, double z) // what the walked field looks like in one column, for whoever writes a plan
    {
        StringBuilder s = new StringBuilder(); int i = (int)((x - low[0]) / Step), k = (int)((z - low[2]) / Step); for (int j = 0; j < ny; j++) { byte v = grid[At(i, j, k)]; if ((v & Stand) != 0) s.Append(string.Format(CultureInfo.InvariantCulture, "{0:0.0}{1} ", low[1] + (j + 0.5) * Step - 0.9 - Step / 2, reached != null && reached.ContainsKey(At(i, j, k)) ? "*" : "")); } return s.ToString();
    }
    double[] Floor(int c) { double[] p = Middle(c); p[1] -= 0.9 + Step / 2; return p; }
    string Nearest(Dictionary<int, int> from, double[] p) { double best = 1e9; double[] at = null; foreach (int c in from.Keys) { double[] q = Floor(c); double d = Math.Pow(q[0] - p[0], 2) + Math.Pow(q[1] - p[1], 2) + Math.Pow(q[2] - p[2], 2); if (d < best) { best = d; at = q; } } return at == null ? "" : ", nearest " + Text(at); }

    int Foot(double[] p)
    {
        int best = -1; double near = 1e9;
        for (int dx = -3; dx <= 3; dx++) for (int dz = -3; dz <= 3; dz++) for (int dy = -1; dy <= 4; dy++)
                {
                    double[] q = { p[0] + dx * Step, p[1] + 0.9 + dy * Step, p[2] + dz * Step }; bool inside = true; for (int a = 0; a < 3; a++) inside &= q[a] > low[a] + Step && q[a] < high[a] - Step; if (!inside) continue;
                    int c = Cell(q); if ((grid[c] & Stand) == 0) continue; double d = dx * dx + dz * dz + Math.Abs(dy); if (d < near) { near = d; best = c; }
                }
        return best;
    }

    // Can one walk from a to b in a straight line?
    bool Straight(int a, int b)
    {
        double[] p = Middle(a), q = Middle(b); double dx = q[0] - p[0], dz = q[2] - p[2], flat = Math.Sqrt(dx * dx + dz * dz); int steps = (int)Math.Ceiling(flat / (Step * 0.5)); if (steps == 0) return false; int layer = nx * nz, j = a / layer;
        for (int s = 1; s <= steps; s++)
        {
            int i = (int)((p[0] + dx * s / steps - low[0]) / Step), k = (int)((p[2] + dz * s / steps - low[2]) / Step); bool ok = false;
            foreach (int up in new int[] { 0, 1, -1 }) if (j + up > 0 && j + up < ny && (grid[At(i, j + up, k)] & Stand) != 0) { j += up; ok = true; break; }
            if (!ok) return false;
        }
        double slope = (q[1] - p[1]) / flat;
        return Math.Abs(j - b / layer) <= 1 && (Math.Abs(slope) < 0.02 || flat < 40);
    }

    public string RoutesLuau()
    {
        StringBuilder s = new StringBuilder(); s.Append("\t").Append(plan.Id).Append(" = {\n");
        foreach (WardRoute r in Routes)
        {
            s.Append("\t\t{ to = \"").Append(r.To).Append("\", length = ").Append(r.Length.ToString("0", CultureInfo.InvariantCulture)).Append(", points = { "); foreach (double[] p in r.Points) s.Append(string.Format(CultureInfo.InvariantCulture, "Vector3.new({0:0.0}, {1:0.0}, {2:0.0}), ", p[0], p[1], p[2])); s.Append("} },\n");
        }
        return s.Append("\t},\n").ToString();
    }
}

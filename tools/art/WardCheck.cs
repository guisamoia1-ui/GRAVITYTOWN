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

public partial class WardCheck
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
        if (p.OnIsle && p.Land != null) { HashSet<string> own = new HashSet<string>(); foreach (WardPiece q in p.Pieces) if (q.Name == "Column") own.Add(Text(q.F.O)); foreach (WardPiece q in WardPlan.Columns(p.Land)) if (!own.Contains(Text(q.F.O)) && q.F.O[0] > low[0] && q.F.O[0] < high[0] && q.F.O[1] > low[1] && q.F.O[1] < high[1] && q.F.O[2] > low[2] && q.F.O[2] < high[2]) solids.Add(q); } // those of the next ward, at the gates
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

    // People stand where gravity never lifts them: under a roof that is a stable zone, or made fast to a post at their back.
    public void Residents()
    {
        foreach (WardPoint p in plan.Points) if (p.Kind == "PERSON")
            {
                bool safe = false;
                foreach (WardPiece z in plan.Pieces) if (z.Kind == "ZONE") { double[] q = z.Local(new double[] { p.P[0], p.P[1] + 3, p.P[2] }); safe = safe || (Math.Abs(q[0]) <= z.X && Math.Abs(q[1]) <= z.Y && Math.Abs(q[2]) <= z.Z); }
                foreach (WardModule m in plan.Modules) if (m.Name == "MooringPost" && Math.Abs(m.P[1] - p.P[1]) < 1 && Math.Pow(m.P[0] - p.P[0], 2) + Math.Pow(m.P[2] - p.P[2], 2) < 4) safe = true;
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
        Air = queue.Count; Limits(queue);
    }
    // Wherever one can be is inside the limits of the ward, or the game brings one back to safety from there.
    void Limits(List<int> queue)
    {
        double[] a = { 1e9, 1e9, 1e9 }, b = { -1e9, -1e9, -1e9 }; int count = 0;
        foreach (int c in queue)
        {
            double[] p = Middle(c); bool inside = false;
            foreach (WardPiece v in plan.Bounds) { double[] q = v.Local(p); if (Math.Abs(q[0]) <= v.X && Math.Abs(q[1]) <= v.Y && Math.Abs(q[2]) <= v.Z) { inside = true; break; } }
            if (inside) continue; count++; for (int i = 0; i < 3; i++) { a[i] = Math.Min(a[i], p[i]); b[i] = Math.Max(b[i], p[i]); }
        }
        if (count > 0) Problems.Add(count + " places are outside the limits, from " + Text(a) + " to " + Text(b));
    }
    void Go(int c, int from, List<int> queue, List<int> parent) { if (grid[c] == 0) { grid[c] = 2; queue.Add(c); parent.Add(from); } }

    // --- 2. reachable ---------------------------------------------------------------------------------------------------

    const byte Solid = 1, Stand = 4, Slope = 16, Tight = 8; // Tight: one can stand here, but shoulder to shoulder with something
    // Marks what is within `side` of a piece at the height of a body.
    void Narrow(WardPiece p, double side, double up, byte flag)
    {
        double[] r = p.Reach(side); int[] a = new int[3], b = new int[3]; int[] n = { nx, ny, nz };
        for (int i = 0; i < 3; i++) { a[i] = Math.Max(0, (int)((p.F.O[i] - r[i] - low[i]) / Step)); b[i] = Math.Min(n[i] - 1, (int)((p.F.O[i] + r[i] - low[i]) / Step)); }
        for (int j = a[1]; j <= b[1]; j++) for (int k = a[2]; k <= b[2]; k++) for (int i = a[0]; i <= b[0]; i++)
                {
                    double[] q = p.Local(new double[] { low[0] + (i + 0.5) * Step, low[1] + (j + 0.5) * Step, low[2] + (k + 0.5) * Step });
                    if (Math.Abs(q[0]) <= p.X + side && Math.Abs(q[1]) <= p.Y + up && Math.Abs(q[2]) <= p.Z + side) grid[At(i, j, k)] |= flag;
                }
    }
    // The body of somebody who stands there: 2 by 5 by 1.4 studs, as in the place.
    static WardPiece Body(WardPoint p) { return new WardPiece { Kind = "BOX", Name = p.Id, F = KitFrame.Facing(p.P[0], p.P[1] + 2.5, p.P[2], p.Yaw, false), X = 1, Y = 2.5, Z = 0.7 }; }

    public void Reachable()
    {
        Array.Clear(grid, 0, grid.Length);
        List<WardPiece> all = new List<WardPiece>(solids); foreach (WardPoint p in plan.Points) if (p.Kind == "PERSON") all.Add(Body(p)); else if (p.Kind == "ANCHOR" && plan.OnIsle) all.Add(new WardPiece { Kind = "BOX", Name = p.Id, F = KitFrame.Facing(p.P[0], p.P[1] - 1.8, p.P[2], 0, false), X = 1, Y = 2.7, Z = 1 }); // and the post of a ring
        foreach (WardPiece s in all) Mark(s, 1.15, 0.9, Solid);
        foreach (WardPiece s in all) if (s.Kind != "FLOOR" && s.Kind != "RAMP") { Narrow(s, 2, 0, Tight); bodies.Add(s); } else if (s.Kind == "RAMP") Narrow(s, 2.5, 2.5, Slope); // its end is a lip of cubes that is not there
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
            if ((grid[c] & Solid) != 0 || !covered[c] || (grid[c - layer] & Solid) == 0) continue;
            bool room = true; for (int t = 1; t <= tall && room; t++) room = (grid[c + layer * t] & Solid) == 0;
            if (room) grid[c] |= Stand;
        }
        List<KeyValuePair<string, double[]>> targets = new List<KeyValuePair<string, double[]>>();
        foreach (WardGate g in plan.Gates) if (!g.Leap) targets.Add(new KeyValuePair<string, double[]>(g.Id, g.From == plan.Id ? g.A : g.B));
        foreach (WardPoint p in plan.Points) if (p.Kind == "TERMINAL" || p.Kind == "CHECKPOINT" && !p.More.ContainsKey("afar")) targets.Add(new KeyValuePair<string, double[]>(p.Id, p.P)); // afar: on a model that brings its own floor, off the streets
        int must = targets.Count; // the rest gets a street if there is one: where quick ways start and end
        foreach (WardGate g in plan.Gates) if (g.Leap) targets.Add(new KeyValuePair<string, double[]>(g.Id, g.From == plan.Id ? g.A : g.B));
        foreach (WardPoint q in plan.Points) if (q.Kind == "SHORTCUT") foreach (double[] end in new double[][] { q.P, q.S })
                if (end[0] > low[0] + 4 && end[0] < high[0] - 4 && end[1] > low[1] + 4 && end[1] < high[1] - 8 && end[2] > low[2] + 4 && end[2] < high[2] - 4) targets.Add(new KeyValuePair<string, double[]>("quick way", end));
        foreach (WardPoint p in plan.Points) if (p.Kind == "PERSON" && !Host(p))
            { double[] spot = Talking(p); if (spot != null) targets.Add(new KeyValuePair<string, double[]>(p.Id, spot)); }
        if (must == 0) { Problems.Add("no gate, terminal or checkpoint"); return; }
        // on the island a ward may be in two parts that meet in a neighbour's street: each part needs a gate of its own (Isle joins them)
        HashSet<int> adrift = new HashSet<int>(); int doors = plan.Gates.FindAll(delegate(WardGate g) { return !g.Leap; }).Count;
        for (int first = 0; first < targets.Count; first++)
        {
            int start = Foot(targets[first].Value); if (start < 0) { if (first < must) Problems.Add(targets[first].Key + " is not on a covered floor " + Text(targets[first].Value)); if (first == 0) return; continue; }
            Dictionary<int, int> from = Spread(start);
            if (first == 0) { reached = from; for (int n = must; n < targets.Count; n++) if (Foot(targets[n].Value) < 0) { double[] step = Doorstep(targets[n].Value); if (step != null) targets[n] = new KeyValuePair<string, double[]>(targets[n].Key, step); } }
            for (int n = first == 0 ? 0 : first + 1; n < targets.Count; n++)
            {
                int end = Foot(targets[n].Value); if (end < 0) continue;
                if (!from.ContainsKey(end)) { if (first == 0 && n < must) { if (plan.OnIsle) adrift.Add(n); else Problems.Add(targets[n].Key + " cannot be reached under cover from " + targets[0].Key + Nearest(from, targets[n].Value)); } continue; }
                bool away = first < doors && adrift.Remove(n) | adrift.Remove(first); if (away && first > 0) foreach (KeyValuePair<int, int> c in from) if (!reached.ContainsKey(c.Key)) reached.Add(c.Key, c.Value);
                List<int> cells = new List<int>(); for (int c = end; c >= 0; c = from[c]) cells.Add(c); cells.Reverse();
                WardRoute route = new WardRoute { To = targets[n].Key, Points = new List<double[]>() }; int at = 0; route.Points.Add(Floor(cells[0]));
                while (at < cells.Count - 1) { int far = at + 1; for (int t = Math.Min(cells.Count - 1, at + 160); t > at + 1; t--) if (Straight(cells[at], cells[t], 2 * Squeezed(cells, at, t)) && Passes(Floor(cells[at]), Floor(cells[t]))) { far = t; break; } route.Points.Add(Floor(cells[far])); at = far; }
                for (int i = 1; i < route.Points.Count; i++) { double[] a = route.Points[i - 1], b = route.Points[i]; route.Length += Math.Sqrt(Math.Pow(a[0] - b[0], 2) + Math.Pow(a[1] - b[1], 2) + Math.Pow(a[2] - b[2], 2)); }
                if ((first == 0 || away) && n < must) Routes.Add(route); int before = -1;
                for (int i = 0; i < route.Points.Count; i++) { int node = Node(route.Points[i], before, i + 1 < route.Points.Count ? route.Points[i + 1] : null); if (before >= 0 && node != before) { long key = (long)Math.Min(before, node) * 100000 + Math.Max(before, node); if (!edges.Contains(key)) { edges.Add(key); } } before = node; }
            }
        }
        foreach (int n in adrift) Problems.Add(targets[n].Key + " cannot be reached under cover from any gate" + Nearest(reached, targets[n].Value));
        InsideLimits();
    }

    // The guide looks for streets in the wards whose limits hold the courier: a street outside its own ward would be lost.
    void InsideLimits()
    {
        foreach (long e in edges)
        {
            double[] a = nodes[(int)(e / 100000)], b = nodes[(int)(e % 100000)]; int steps = 1 + (int)(Math.Abs(a[0] - b[0]) + Math.Abs(a[2] - b[2])) / 3;
            for (int t = 0; t <= steps; t++)
            {
                double[] body = { a[0] + (b[0] - a[0]) * t / steps, a[1] + (b[1] - a[1]) * t / steps + 3, a[2] + (b[2] - a[2]) * t / steps }; bool held = false;
                foreach (WardPiece limit in plan.Bounds) { double[] q = limit.Local(body); held |= Math.Abs(q[0]) < limit.X && Math.Abs(q[1]) < limit.Y && Math.Abs(q[2]) < limit.Z; }
                if (!held) { Problems.Add("a street leaves the limits of the ward at " + Text(body)); return; }
            }
        }
    }
    // Somebody who looks at a counter from close by stands behind it, and is met on its other side.
    bool Host(WardPoint person)
    {
        double yaw = person.Yaw * Math.PI / 180;
        foreach (WardPoint t in plan.Points)
        {
            double x = t.P[0] - person.P[0], z = t.P[2] - person.P[2], far = Math.Sqrt(x * x + z * z);
            if (t.Kind == "TERMINAL" && Math.Abs(t.P[1] - person.P[1]) < 3 && far < 10 && -x * Math.Sin(yaw) - z * Math.Cos(yaw) > 0.8 * far) return true;
        }
        return false;
    }
    // Where one stands to talk to somebody: in front, or else beside or behind them, wherever there is a covered floor.
    double[] Talking(WardPoint person)
    {
        KitFrame f = KitFrame.Facing(person.P[0], person.P[1], person.P[2], person.Yaw, false);
        foreach (double[] at in new double[][] { new double[] { 0, 0, -4 }, new double[] { 3, 0, -3 }, new double[] { -3, 0, -3 }, new double[] { 4, 0, 0 }, new double[] { -4, 0, 0 }, new double[] { 0, 0, 4 } }) { double[] p = f.Point(at); if (Foot(p) >= 0) return p; }
        return null;
    }

    // The streets of the ward as a graph, for the guide in the game: the shortest covered ways between all its addresses.
    readonly List<double[]> nodes = new List<double[]>(); readonly List<long> edges = new List<long>();
    // A corner close to one that is known becomes that one, unless the way before or after it would then cut through something.
    int Node(double[] p, int before, double[] next)
    {
        for (int i = 0; i < nodes.Count; i++)
        {
            double away = Math.Abs(nodes[i][0] - p[0]) + Math.Abs(nodes[i][2] - p[2]); if (away >= 2.6 || Math.Abs(nodes[i][1] - p[1]) >= 2) continue;
            if (away < 0.01 || (before < 0 || before == i || Free(nodes[before], nodes[i])) && (next == null || Free(nodes[i], next))) return i;
        }
        nodes.Add(p); return nodes.Count - 1;
    }
    bool Free(double[] a, double[] b) { return Straight(Foot(a), Foot(b), 1 << 20) && Passes(a, b) || Math.Abs(a[0] - b[0]) + Math.Abs(a[2] - b[2]) < 0.01; }
    // The same for the pieces themselves instead of cubes: a body of 1.05 studs to each side along the line.
    bool Passes(double[] a, double[] b)
    {
        double dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2]; int steps = Math.Max(1, (int)(Math.Sqrt(dx * dx + dz * dz) / 0.5));
        foreach (WardPiece s in bodies)
        {
            double[] r = s.Reach(1.1); bool near = true; for (int i = 0; i < 3; i++) near &= s.F.O[i] + r[i] + 5 > Math.Min(a[i], b[i]) && s.F.O[i] - r[i] - 5 < Math.Max(a[i], b[i]); if (!near) continue;
            for (int t = 0; t <= steps; t++)
            {
                double[] q = s.Local(new double[] { a[0] + dx * t / steps, a[1] + dy * t / steps + 3.6, a[2] + dz * t / steps });
                if (Math.Abs(q[0]) < s.X + 1.05 && Math.Abs(q[1]) < s.Y + 1.2 && Math.Abs(q[2]) < s.Z + 1.05) return false;
            }
        }
        return true;
    }
    List<WardPiece> bodies = new List<WardPiece>();
    int Squeezed(List<int> cells, int from, int to) { int n = 0; for (int i = from; i <= to; i++) if ((grid[cells[i]] & Tight) != 0) n++; return n; }
    public string GraphLuau()
    {
        StringBuilder s = new StringBuilder("\t\tnodes = { "); foreach (double[] p in nodes) s.Append(string.Format(CultureInfo.InvariantCulture, "Vector3.new({0:0.#}, {1:0.#}, {2:0.#}), ", p[0], p[1], p[2]));
        s.Append("},\n\t\tedges = { "); foreach (long e in edges) s.Append(e / 100000 + 1).Append(", ").Append(e % 100000 + 1).Append(", "); return s.Append("},\n").ToString();
    }

    Dictionary<int, int> Spread(int start)
    {
        // the shortest way, where a step beside a wall or a person counts as three: people walk in the middle of the street
        Dictionary<int, int> from = new Dictionary<int, int>(), far = new Dictionary<int, int>(); Queue<int>[] line = { new Queue<int>(), new Queue<int>(), new Queue<int>(), new Queue<int>() };
        line[0].Enqueue(start); from[start] = -1; far[start] = 0; int layer = nx * nz, open = 1; int[] sides = { -1, 1, -nx, nx };
        for (int d = 0; open > 0; d++)
            while (line[d % 4].Count > 0)
            {
                int c = line[d % 4].Dequeue(); open--; if (far[c] != d) continue;
                int most = (grid[c] & Slope) != 0 ? 2 : 1;
                foreach (int side in sides) for (int up = -most; up <= most; up++)
                    {
                        int t = c + side + up * layer, known; if (t < 0 || t >= grid.Length || (grid[t] & Stand) == 0) continue;
                        int then = d + ((grid[t] & Tight) != 0 ? 3 : 1); if (far.TryGetValue(t, out known) && known <= then) continue;
                        from[t] = c; far[t] = then; line[then % 4].Enqueue(t); open++;
                    }
            }
        return from;
    }

    public string Probe(double x, double z) // what the walked field looks like in one column, for whoever writes a plan
    {
        StringBuilder s = new StringBuilder(); int i = (int)((x - low[0]) / Step), k = (int)((z - low[2]) / Step); for (int j = 0; j < ny; j++) { byte v = grid[At(i, j, k)]; if ((v & Stand) != 0) s.Append(string.Format(CultureInfo.InvariantCulture, "{0:0.0}{1} ", low[1] + (j + 0.5) * Step - 0.9 - Step / 2, reached != null && reached.ContainsKey(At(i, j, k)) ? "*" : "")); } return s.ToString();
    }
    double[] Floor(int c) { double[] p = Middle(c); p[1] -= 0.9 + Step / 2; return p; }
    string Nearest(Dictionary<int, int> from, double[] p) { double best = 1e9; double[] at = null; foreach (int c in from.Keys) { double[] q = Floor(c); double d = Math.Pow(q[0] - p[0], 2) + Math.Pow(q[1] - p[1], 2) + Math.Pow(q[2] - p[2], 2); if (d < best) { best = d; at = q; } } return at == null ? "" : ", nearest " + Text(at); }

    // Where one steps from the covered street into the open shaft around `p`, in a straight line and past nothing solid.
    double[] Doorstep(double[] p)
    {
        const double reach = 14; double best = 1e9; double[] at = null;
        foreach (int c in reached.Keys)
        {
            double[] q = Floor(c); double d = Math.Sqrt(Math.Pow(q[0] - p[0], 2) + Math.Pow(q[2] - p[2], 2)); if (Math.Abs(q[1] - p[1]) > 1.6 || d > reach) continue;
            if ((grid[c] & Tight) != 0) d += 3; if (d < best && Passes(q, p)) { best = d; at = q; }
        }
        return at;
    }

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
    // tight: in how many places (half a step each) it may brush past something; a shortcut must not brush past more than the way it replaces
    bool Straight(int a, int b, int tight)
    {
        if (a < 0 || b < 0) return false;
        double[] p = Middle(a), q = Middle(b); double dx = q[0] - p[0], dz = q[2] - p[2], flat = Math.Sqrt(dx * dx + dz * dz); int steps = (int)Math.Ceiling(flat / (Step * 0.5)); if (steps == 0) return false; int layer = nx * nz, j = a / layer;
        for (int s = 1; s <= steps; s++)
        {
            int i = (int)((p[0] + dx * s / steps - low[0]) / Step), k = (int)((p[2] + dz * s / steps - low[2]) / Step); bool ok = false;
            foreach (int up in new int[] { 0, 1, -1, 2, -2 }) if ((Math.Abs(up) < 2 || (grid[At(i, j, k)] & Slope) != 0) && j + up > 0 && j + up < ny && (grid[At(i, j + up, k)] & Stand) != 0 && ((grid[At(i, j + up, k)] & Tight) == 0 || --tight >= 0)) { j += up; ok = true; break; }
            if (!ok) return false;
        }
        double slope = (q[1] - p[1]) / flat;
        return Math.Abs(j - b / layer) <= 1 && (Math.Abs(slope) < 0.02 || flat < 40);
    }

    // Open wards stand on their own plans: what one builds must not stand in the streets of another. A box of one ward that
    // reaches into the room above a floor of the other is told, once for every pair of names.
    public static List<string> Overlaps(List<WardPlan> plans)
    {
        List<string> said = new List<string>(); HashSet<string> seen = new HashSet<string>();
        for (int a = 0; a < plans.Count; a++) for (int b = 0; b < plans.Count; b++)
            {
                if (a == b) continue; WardPlan p = plans[a], q = plans[b];
                foreach (WardPiece f in q.Pieces)
                {
                    if (f.Kind != "FLOOR") continue; double[] r = f.Reach(0); double top = f.F.O[1] + r[1];
                    foreach (WardPiece s in p.Pieces)
                    {
                        if (!s.Solid) continue; double[] t = s.Reach(0); double dx = r[0] + t[0] - Math.Abs(f.F.O[0] - s.F.O[0]), dz = r[2] + t[2] - Math.Abs(f.F.O[2] - s.F.O[2]); if (dx < 1.5 || dz < 1.5) continue;
                        double lo = s.F.O[1] - t[1], hi = s.F.O[1] + t[1]; if (s.Kind == "RAMP") { double[] l = s.Local(new double[] { f.F.O[0], s.F.O[1], f.F.O[2] }); if (Math.Abs(l[0]) > s.X + f.X && Math.Abs(l[2]) > s.Z + f.Z) continue; }
                        if (hi < top + 0.6 || lo > top + 8) continue; string key = p.Id + " " + s.Name + " in " + q.Id + " " + f.Name; if (seen.Add(key)) said.Add("overlap: " + key + " " + Text(new double[] { Math.Max(f.F.O[0] - r[0], s.F.O[0] - t[0]), Math.Max(top, lo), Math.Max(f.F.O[2] - r[2], s.F.O[2] - t[2]) }) + " " + dx.ToString("0", CultureInfo.InvariantCulture) + " x " + dz.ToString("0", CultureInfo.InvariantCulture));
                    }
                }
            }
        return said;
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

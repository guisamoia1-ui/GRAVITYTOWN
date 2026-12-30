// Walks: where the people of the town may go (D-ART-04). A net of points about nine studs apart over every floor one can
// stand on, with the straight ways between them that a body can walk past nothing solid. Each point knows whether it lies
// under cover: the open ones are only for the time when gravity is DOWN. The client walks its townspeople along this net
// (Citizens.luau), so nobody needs path finding while the game runs, and nobody walks through a wall or off a terrace.
// The net comes from the same boxes the rules use, like the map and the guide. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;

public partial class WardCheck
{
    const byte Loose = 32; // one can stand here, covered or not
    const int Block = 12;  // cubes from one point to the next
    readonly List<double[]> steps = new List<double[]>(); readonly List<bool> under = new List<bool>(); readonly List<int> cubes = new List<int>(); readonly List<string> doors = new List<string>(); readonly List<int[]> links = new List<int[]>();
    public int WalkCount { get { return steps.Count; } }

    // For the founding ward, which has no plan: its solid boxes and stable zones out of the files of the build.
    public static WardCheck OfBoxes(string id, List<WardPiece> boxes, List<WardPiece> stable, double[] from, double[] to)
    {
        WardPlan plan = new WardPlan(); plan.Id = id; List<WardPiece> kept = new List<WardPiece>();
        foreach (WardPiece p in boxes)
        {
            double[] r = p.Reach(0); bool inside = true; for (int a = 0; a < 3; a++) inside &= p.F.O[a] + r[a] > from[a] && p.F.O[a] - r[a] < to[a]; if (!inside) continue;
            bool flat = Math.Abs(p.F.U[1]) > 0.999; if (flat && p.Y <= 1.6 && p.X >= 2.5 && p.Z >= 2.5) p.Kind = "FLOOR"; else if (!flat && Math.Abs(p.F.U[1]) > 0.8) p.Kind = "RAMP"; kept.Add(p);
        }
        WardPiece size = new WardPiece { Kind = "BOX", Name = "Size", F = KitFrame.Facing((from[0] + to[0]) / 2, (from[1] + to[1]) / 2, (from[2] + to[2]) / 2, 0, false), X = (to[0] - from[0]) / 2, Y = (to[1] - from[1]) / 2, Z = (to[2] - from[2]) / 2 };
        plan.Pieces.Add(size); foreach (WardPiece z in stable) { z.Kind = "ZONE"; plan.Pieces.Add(z); }
        WardCheck c = new WardCheck(plan, null); c.solids.Clear(); c.solids.AddRange(kept); return c;
    }

    // The founding ward: Clockgate and the Grand Terminal.
    public static WardCheck OfClockgate(string build, List<WardGate> gates)
    {
        List<WardPiece> boxes = WardPlan.SolidsOf(Path.Combine(build, "world.model.json")); boxes.AddRange(WardPlan.SolidsOf(Path.Combine(build, "lab.model.json"))); boxes.AddRange(WardPlan.SolidsOf(Path.Combine(build, "play.model.json")));
        List<WardPiece> stable = ZonesOf(Path.Combine(build, "play.model.json")); stable.AddRange(ZonesOf(Path.Combine(build, "lab.model.json")));
        WardCheck c = OfBoxes("CLOCKGATE", boxes, stable, new double[] { -100, -30, -130 }, new double[] { 110, 50, 320 }); foreach (WardGate g in gates) if (g.From == "CLOCKGATE" || g.To == "CLOCKGATE") c.plan.Gates.Add(g); return c;
    }

    public void Walks()
    {
        int layer = nx * nz, tall = (int)Math.Ceiling(4.6 / Step);
        if (bodies.Count == 0) // Reachable has not run
        {
            Array.Clear(grid, 0, grid.Length); foreach (WardPiece s in solids) Mark(s, 1.15, 0.9, Solid);
            foreach (WardPiece s in solids) if (s.Kind != "FLOOR" && s.Kind != "RAMP") { Narrow(s, 2, 0, Tight); bodies.Add(s); } else if (s.Kind == "RAMP") Narrow(s, 2.5, 2.5, Slope);
        }
        for (int c = layer; c < grid.Length - layer * (tall + 1); c++)
        {
            if ((grid[c] & Solid) != 0 || (grid[c - layer] & Solid) == 0) continue; bool room = true; for (int t = 1; t <= tall && room; t++) room = (grid[c + layer * t] & Solid) == 0; if (room) grid[c] |= Loose;
        }
        List<double[]> holes = new List<double[]>(); foreach (WardPoint p in plan.Points) if (p.Kind == "SHORTCUT") { holes.Add(p.P); holes.Add(p.S); } // nobody strolls into a gravity well
        Dictionary<long, List<int>> at = new Dictionary<long, List<int>>(); List<int> order = new List<int>(); for (int n = 0; n < Block * Block; n++) order.Add(n);
        order = order.OrderBy(delegate(int n) { return Math.Pow(n % Block - Block / 2 + 0.5, 2) + Math.Pow(n / Block - Block / 2 + 0.5, 2); }).ToList();
        for (int bk = 0; bk * Block < nz; bk++) for (int bi = 0; bi * Block < nx; bi++)
            {
                List<int> here = new List<int>();
                foreach (int n in order)
                {
                    int i = bi * Block + n % Block, k = bk * Block + n / Block; if (i >= nx || k >= nz) continue;
                    for (int j = 1; j < ny - tall - 1; j++)
                    {
                        int c = At(i, j, k); if ((grid[c] & (Loose | Tight | Solid)) != Loose) continue; bool known = false; foreach (int o in here) known |= Math.Abs(cubes[o] / layer - j) * Step < 6; if (known) continue;
                        double[] p = Floor(c); bool hole = false; foreach (double[] h in holes) hole |= Math.Abs(h[1] - p[1]) < 8 && Math.Abs(h[0] - p[0]) < 6 && Math.Abs(h[2] - p[2]) < 6; if (hole) continue;
                        here.Add(Step2(c, "")); 
                    }
                }
                at[(long)bk * 100000 + bi] = here;
            }
        for (int bk = 0; bk * Block < nz; bk++) for (int bi = 0; bi * Block < nx; bi++)
                foreach (int a in at[(long)bk * 100000 + bi]) foreach (int[] d in new int[][] { new int[] { 1, 0 }, new int[] { 0, 1 }, new int[] { 1, 1 }, new int[] { -1, 1 } })
                    { List<int> there; if (at.TryGetValue((long)(bk + d[1]) * 100000 + bi + d[0], out there)) foreach (int b in there) Link(a, b, 9); }
        foreach (WardGate g in plan.Gates) if (!g.Leap)
            {
                double[] p = g.From == plan.Id ? g.A : g.B; int c = Foot(p); if (c < 0) continue; int own = Step2(c, g.Id);
                for (int n = 0; n < own; n++) if (Math.Abs(steps[n][0] - steps[own][0]) < 16 && Math.Abs(steps[n][2] - steps[own][2]) < 16) Link(own, n, 9);
            }
        Join();
    }
    int Step2(int c, string door) { steps.Add(Floor(c)); cubes.Add(c); under.Add((grid[c] & Stand) != 0 || Roofed(Floor(c))); doors.Add(door); return steps.Count - 1; }
    bool Roofed(double[] p) { foreach (WardPiece z in zones) { double[] q = z.Local(new double[] { p[0], p[1] + 3, p[2] }); if (Math.Abs(q[0]) <= z.X && Math.Abs(q[1]) <= z.Y && Math.Abs(q[2]) <= z.Z) return true; } return false; }
    void Link(int a, int b, double rise) { if (Math.Abs(steps[a][1] - steps[b][1]) < rise && Strolls(cubes[a], cubes[b]) && Passes(steps[a], steps[b])) links.Add(new int[] { a, b }); }

    // Can one stroll from a to b: a floor under every step, and never shoulder to shoulder with something solid?
    bool Strolls(int a, int b)
    {
        double[] p = Middle(a), q = Middle(b); double dx = q[0] - p[0], dz = q[2] - p[2], flat = Math.Sqrt(dx * dx + dz * dz); int count = (int)Math.Ceiling(flat / (Step * 0.5)); if (count == 0) return false; int layer = nx * nz, j = a / layer;
        for (int s = 1; s <= count; s++)
        {
            int i = (int)((p[0] + dx * s / count - low[0]) / Step), k = (int)((p[2] + dz * s / count - low[2]) / Step); bool ok = false;
            foreach (int up in new int[] { 0, 1, -1, 2, -2 }) if ((Math.Abs(up) < 2 || (grid[At(i, j, k)] & Slope) != 0) && j + up > 0 && j + up < ny && (grid[At(i, j + up, k)] & (Loose | Tight)) == Loose) { j += up; ok = true; break; }
            if (!ok) return false;
        }
        return Math.Abs(j - b / layer) <= 1;
    }

    // Lone corners, roofs and ledges that lead nowhere are not for strolling: only large pieces of the net stay.
    void Join()
    {
        int[] root = new int[steps.Count]; for (int i = 0; i < root.Length; i++) root[i] = i; Func<int, int> find = null; find = delegate(int i) { while (root[i] != i) { root[i] = root[root[i]]; i = root[i]; } return i; };
        foreach (int[] l in links) root[find(l[0])] = find(l[1]); Dictionary<int, int> size = new Dictionary<int, int>(); for (int i = 0; i < root.Length; i++) { int r = find(i), n; size.TryGetValue(r, out n); size[r] = n + 1; }
        int[] now = new int[steps.Count]; List<double[]> s2 = new List<double[]>(); List<bool> u2 = new List<bool>(); List<string> d2 = new List<string>();
        for (int i = 0; i < now.Length; i++) { if (size[find(i)] < 14) { now[i] = -1; continue; } now[i] = s2.Count; s2.Add(steps[i]); u2.Add(under[i]); d2.Add(doors[i]); }
        List<int[]> l2 = new List<int[]>(); foreach (int[] l in links) if (now[l[0]] >= 0 && now[l[1]] >= 0) l2.Add(new int[] { now[l[0]], now[l[1]] });
        steps.Clear(); steps.AddRange(s2); under.Clear(); under.AddRange(u2); doors.Clear(); doors.AddRange(d2); links.Clear(); links.AddRange(l2);
    }

    // points: x,y,z in tenths of a stud, c for cover or o for open, and the name of its gate; after a bar the links: pairs of numbers.
    public string WalksText()
    {
        CultureInfo inv = CultureInfo.InvariantCulture; StringBuilder s = new StringBuilder();
        for (int i = 0; i < steps.Count; i++) s.Append(Math.Round(steps[i][0] * 10).ToString(inv)).Append(",").Append(Math.Round(steps[i][1] * 10).ToString(inv)).Append(",").Append(Math.Round(steps[i][2] * 10).ToString(inv)).Append(under[i] ? "c" : "o").Append(doors[i]).Append(";");
        s.Append("|"); foreach (int[] l in links) s.Append(l[0] + 1).Append("-").Append(l[1] + 1).Append(";");
        return s.ToString();
    }

    // The stable zones of a model file of the build.
    public static List<WardPiece> ZonesOf(string path)
    {
        JavaScriptSerializer json = new JavaScriptSerializer(); json.MaxJsonLength = int.MaxValue; json.RecursionLimit = 200; List<WardPiece> list = new List<WardPiece>(); Gather(json.DeserializeObject(File.ReadAllText(path, Encoding.UTF8)) as Dictionary<string, object>, list); return list;
    }
    static void Gather(Dictionary<string, object> node, List<WardPiece> list)
    {
        if (node == null) return; object v, tags, size, frame; Dictionary<string, object> p = node.TryGetValue("properties", out v) ? v as Dictionary<string, object> : null;
        if (p != null && p.TryGetValue("Tags", out tags) && tags is object[] && ((object[])tags).Contains("StableZone") && p.TryGetValue("Size", out size) && p.TryGetValue("CFrame", out frame))
        {
            double[] c = ((object[])frame).Select(delegate(object o) { return Convert.ToDouble(o, CultureInfo.InvariantCulture); }).ToArray(), s = ((object[])size).Select(delegate(object o) { return Convert.ToDouble(o, CultureInfo.InvariantCulture); }).ToArray();
            list.Add(new WardPiece { Kind = "ZONE", Name = "Zone", F = new KitFrame(c[0], c[1], c[2], new double[] { c[4], c[7], c[10] }, new double[] { c[5], c[8], c[11] }), X = s[0] / 2, Y = s[1] / 2, Z = s[2] / 2 });
        }
        if (node.TryGetValue("children", out v) && v is object[]) foreach (object child in (object[])v) Gather(child as Dictionary<string, object>, list);
    }
}

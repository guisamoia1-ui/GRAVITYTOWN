// FarArt: what an open ward looks like from the other side of the city. The same masses in the same colours, with windows,
// roofs, arches and avenues, but none of what cannot be told apart from there: one painted mesh and the lights of its windows.
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    // The great things that make the skyline are drawn in full; of the others only what is large.
    static readonly HashSet<string> Skyline = new HashSet<string>(new string[] { "GreatClock", "SortingHall", "AscentGate", "GlobeTower", "GravityCrane", "InstitutePortal", "GlassDome", "GreatGlasshouse", "WhitePalace", "Observatory", "Hangar", "HarborCrane", "Airship", "SkyLift", "WindmillSmall", "WaterTower", "Lighthouse", "GrandStation", "StabiliserRing", "BellTower", "WhiteTower", "GreatFall", "Colonnade", "TriumphArch", "HeadHouse", "RailStation", "GreatChimney", "Rotunda", "Institute", "CrossingRing", "OrbitFountain", "SkyShip" });

    static CityKit FarOpen(WardPlan plan) { distant = true; try { return FarOpenOf(plan); } finally { distant = false; } }
    static CityKit FarOpenOf(WardPlan plan)
    {
        CityKit k = new CityKit(); Style s = Styles[plan.StyleName]; k.Seed(plan.Id.Length * 13 + 1); string stone = s.Trim == "WhiteStone" ? "WhiteAshlar" : "Ashlar";
        weighed = 0; foreach (WardPiece p in plan.Pieces)
        {
            if (WardPlan.Str(p.More, "isle", "") == "True")
            {
                Villa v; if (p.Kind == "DRAW") IsleArt(k, plan, p, s); else if (p.Kind == "HOUSE" && p.More.ContainsKey("home")) { if (Blend.HasFar(p.Look)) Painted(k, p.Look + ".far", (KitFrame)p.More["home"], (double[])p.More["by"], (string)p.More["tint"]); } else if (p.Kind == "HOUSE" && Villa.Kinds.TryGetValue(p.Look ?? "", out v)) { double foot = p.Y * 2 - v.Top; k.F = Side(p.F, 0, foot - p.Y, 0, 0); FarVilla(k, v, p.X, p.Z, foot); } Weigh(k, "far " + p.Kind + " " + p.Look); continue;
            }
            k.F = p.F; double x = p.X, y = p.Y, z = p.Z, size = Math.Max(x, z) * 2; string look = p.Look ?? "", mat = p.Material == null || p.Material == "" ? null : p.Material;
            switch (p.Kind)
            {
                case "HOUSE": FarHouse(k, p, s); break;
                case "FLOOR": case "RAMP": if (look == "lawn") k.Box("Lawn", -x, -y, -z, x, y - 0.4, z, "dtfblr".Replace("t", "")); else k.Box(mat ?? s.Floor, -x, p.Kind == "RAMP" || look == "way" ? -y - Math.Min(9, WardPlan.Num(p.More, "skirt", 3)) : -y, -z, x, y, z); break;
                case "WALL": if (look == "retain") Retain(k, p, x, y, z, s); else if (size > 9) k.Box(mat ?? s.Wall, -x, -y, -z, x, y, z, "d"); break;
                case "ROOF": if (look == "riser" || size < 12) break; k.Box(look == "arcade" ? s.Trim : "RoofTeal", -x, -y, -z, x, y + (look == "arcade" ? 0 : 0.8), z); break;
                case "BOX": if (look == "attic") FarHouse(k, p, s); else if (look == "pillar" && size > 1) k.Box(stone, -x, -y, -z, x, y, z, "td"); break;
                case "RAIL": if (Math.Max(x, z) > 6) k.Box(p.Tall == 0 ? CityKit.Petrol : s.Trim, -Math.Max(0.35, x), -y, -Math.Max(0.35, z), Math.Max(0.35, x), y, Math.Max(0.35, z), "d"); break;
                case "SPAN": Viaduct(k, p, s); break;
                case "DRAW": if (look == "water" || look == "fall") Drawn(k, x, y, z, look, mat, s, p); break;
            }
            Weigh(k, "far " + p.Kind + " " + (p.Kind == "HOUSE" ? "" : look));
        }
        foreach (WardModule m in plan.Modules)
        {
            if (m.Live) continue; k.F = KitFrame.Facing(m.P[0], m.P[1], m.P[2], m.Yaw, false); if (m.Roll != 0) k.F = Rolled(k.F, m.Roll); double w = m.S[0], h = m.S[1];
            if (Blend.Has(m.Name)) { if (Blend.HasFar(m.Name) && !Villa.Kinds.ContainsKey(m.Name)) Shape(k, m.Name + ".far", k.F, m.S, Coarse.Beyond(m.Name)); else if (m.Name.StartsWith("Fall")) Shape(k, m.Name, k.F, m.S); Weigh(k, "far module " + m.Name); continue; }
            if (m.Name.StartsWith("Wild")) { if (m.Name.StartsWith("WildRock") || m.Name == "WildFlowers" || m.Name == "WildGrass") continue; FarTree(k, "Tree" + m.Name.Substring(4), w * 1.1, h); Weigh(k, "far module Wild"); continue; }
            if (m.Name.StartsWith("Tree")) { FarTree(k, m.Name, w, h); Weigh(k, "far module " + m.Name); continue; }
            if (m.Name == "PalmPot" || m.Name == "LanternTree") { k.Box(CityKit.Wood, -0.4 * w, 0, -0.4 * w, 0.4 * w, 6 * h, 0.4 * w, "td"); k.Ball(CityKit.Leaf, 0, 9 * h, 0, 4.6 * w, 3.2 * h, 4.6 * w, 6, 4); }
            else if (Skyline.Contains(m.Name)) { CityKit from = Module(m.Name); foreach (KeyValuePair<string, GltfMesh> e in from.Meshes) Take(k, e.Key, e.Value, k.F, m.S); if (m.Name == "WindmillSmall") foreach (KeyValuePair<string, GltfMesh> e in Module("MillSails").Meshes) Take(k, e.Key, e.Value, Side(k.F, 0, 11.4 * h, 4.2 * w, 0), new double[] { 1, 1, 1 }); }
            Weigh(k, "far module " + m.Name);
        }
        return Flat(Finish(k));
    }

    // Three clumps in the colour of the species, or a cypress.
    static void FarTree(CityKit k, string kind, double w, double h)
    {
        string dark = kind == "TreeRose" ? "#cf8f9b" : kind == "TreeGold" ? "#b8954a" : kind == "TreeOlive" ? "#87935f" : kind == "TreeDeep" || kind == "TreeClipped" ? "#5c7d48" : kind == "TreeCypress" ? "#46663f" : "#7a9c50"; k.Colour(dark);
        if (kind == "TreeCypress") { k.Tube(CityKit.Paint, V(0, 1.5 * h, 0), V(0, 6 * h, 0), 0.9 * w, 1.35 * w, 6, false); k.Tube(CityKit.Paint, V(0, 6 * h, 0), V(0, 13 * h, 0), 1.35 * w, 0.1 * w, 6, false); return; }
        k.Box(CityKit.Wood, -0.35 * w, 0, -0.35 * w, 0.35 * w, 6.5 * h, 0.35 * w, "td"); if (kind == "TreeClipped") { k.Ball(CityKit.Paint, 0, 8 * h, 0, 2.2 * w, 2.1 * h, 2.2 * w, 7, 5); return; }
        k.Ball(CityKit.Paint, 0, 9.4 * h, 0, 2.6 * w, 2.2 * h, 2.6 * w, 6, 4); k.Dim(0.86); k.Ball(CityKit.Paint, 2.2 * w, 8 * h, 1.1 * w, 2.1 * w, 1.6 * h, 2.1 * w, 6, 4); k.Ball(CityKit.Paint, -1.9 * w, 7.8 * h, -1.4 * w, 2.2 * w, 1.6 * h, 2.2 * w, 6, 4);
    }

    // Four walls with windows on two of them and the mansard roof.
    static void FarHouse(CityKit k, WardPiece p, Style s)
    {
        House h; HouseTypes.TryGetValue(p.Look ?? "", out h); double x = p.X, y = p.Y, z = p.Z; string wall = h == null ? (string.IsNullOrEmpty(p.Material) ? s.Wall : p.Material) : h.Wall; k.Box(wall, -x, -y, -z, x, y, z, "td"); KitFrame f = k.F; bool flat = h != null && h.Roof == "flat";
        for (int side = 0; side < 4; side++)
        {
            double half = side % 2 == 0 ? x : z, off = side % 2 == 0 ? z : x; k.F = Side(f, side == 1 ? x : side == 3 ? -x : 0, -y, side == 0 ? z : side == 2 ? -z : 0, side == 3 ? -90 : side * 90);
            k.Box(CityKit.Stone, -half - 0.4, y * 2 - 0.9, 0, half + 0.4, y * 2 + 0.3, 0.8, "b"); if (side % 2 == 0) { int n = Math.Max(2, (int)Math.Round(half * 2 / 4.6)), rows = Math.Max(1, (int)((y * 2 - 9) / 6.3)); for (int r = 0; r < rows; r++) for (int i = 0; i < n; i++) { double c = -half + half * 2 * (i + 0.5) / n, v = 10 + r * 6.3; bool lit = k.Next() < 0.55; k.Colour(lit ? "#ffc777" : "#34474f"); k.Face(lit ? "Glow" : CityKit.Paint, V(c - 1.1, v, 0.1), V(c + 1.1, v, 0.1), V(c + 1.1, v + 3.8, 0.1), V(c - 1.1, v + 3.8, 0.1)); } k.Box(CityKit.Petrol, -half + 0.6, 0, 0, half - 0.6, 7.4, 0.3, "bd"); }
            if (!flat) { double lean = Math.Min(3, off * 0.5); k.Face(s.Top == "Glass" ? "RoofTeal" : "RoofBlue", V(-half, y * 2, 0), V(half, y * 2, 0), V(half - lean, y * 2 + 4.5, -lean), V(-half + lean, y * 2 + 4.5, -lean)); }
        }
        k.F = f; double q = flat ? 0 : Math.Min(3, Math.Min(x, z) * 0.5), up = flat ? 0.2 : 4.5; k.Face("RoofBlue", V(-x + q, y + up, z - q), V(x - q, y + up, z - q), V(x - q, y + up, -z + q), V(-x + q, y + up, -z + q));
    }

    // Copies a mesh of a module to where it stands.
    static KitFrame Rolled(KitFrame f, double roll) { double a = roll * Math.PI / 180; return new KitFrame(f.O[0], f.O[1], f.O[2], f.Turn(V(-Math.Sin(a), Math.Cos(a), 0)), f.W); }
    // A model of Blender as it is, somewhere in a bigger drawing.
    static readonly Dictionary<string, CityKit> shapes = new Dictionary<string, CityKit>();
    static CityKit ShapeOf(string name) { CityKit from; if (!shapes.TryGetValue(name, out from)) { from = new CityKit(); from.F = KitFrame.Facing(0, 0, 0, 0, false); Blend.Into(from, name); shapes[name] = from; } return from; }
    static void Shape(CityKit k, string name, KitFrame f, double[] s) { Shape(k, name, f, s, 0); }
    static void Shape(CityKit k, string name, KitFrame f, double[] s, double cube)
    {
        CityKit from = ShapeOf(name); if (cube > 0) { string key = name + "~"; if (!shapes.ContainsKey(key)) shapes[key] = Coarse.Of(from, cube); from = shapes[key]; }
        foreach (KeyValuePair<string, GltfMesh> e in from.Meshes) Take(k, e.Key, e.Value, f, s);
    }
    // A house in the colours of its ward: its walls and its roofs (RoofPaint) are painted apart, as WardArt.luau does close by.
    public const string OwnRoof = "#3a8084"; // of a house that no palette says anything about
    static void Painted(CityKit k, string name, KitFrame f, double[] s, string tint)
    {
        string[] both = tint == "" ? new string[] { "#ffffff", OwnRoof } : tint.Split('|'); foreach (KeyValuePair<string, GltfMesh> e in ShapeOf(name).Meshes)
        {
            GltfMesh m = e.Value; bool roof = e.Key == "RoofPaint"; if (roof || e.Key == CityKit.Paint) { double[] c = WardPlan.Rgb(both[roof ? 1 : 0]); m = new GltfMesh { HasColor = true, HasAlpha = m.HasAlpha }; m.Positions.AddRange(e.Value.Positions); m.Normals.AddRange(e.Value.Normals); m.Uvs.AddRange(e.Value.Uvs); m.Triangles.AddRange(e.Value.Triangles); foreach (byte[] q in e.Value.Colors) m.Colors.Add(new byte[] { (byte)(q[0] * c[0] / 255), (byte)(q[1] * c[1] / 255), (byte)(q[2] * c[2] / 255), q[3] }); }
            Take(k, roof ? CityKit.Paint : e.Key, m, f, s);
        }
    }
    static void Take(CityKit k, string material, GltfMesh from, KitFrame f, double[] s)
    {
        GltfMesh to; if (!k.Meshes.TryGetValue(material, out to)) { to = new GltfMesh(); to.HasColor = from.HasColor; k.Meshes[material] = to; } to.HasAlpha |= from.HasAlpha; int first = to.Positions.Count;
        for (int i = 0; i < from.Positions.Count; i++) { float[] p = from.Positions[i], n = from.Normals[i]; double[] q = f.Point(V(p[0] * s[0], p[1] * s[1], p[2] * s[2])); double[] r = f.R, u = f.U, w = f.W; to.Positions.Add(new float[] { (float)q[0], (float)q[1], (float)q[2] }); to.Normals.Add(new float[] { (float)(r[0] * n[0] + u[0] * n[1] + w[0] * n[2]), (float)(r[1] * n[0] + u[1] * n[1] + w[1] * n[2]), (float)(r[2] * n[0] + u[2] * n[1] + w[2] * n[2]) }); to.Uvs.Add(from.Uvs[i]); if (from.HasColor) to.Colors.Add(from.Colors[i]); }
        foreach (int[] t in from.Triangles) to.Triangles.Add(new int[] { t[0] + first, t[1] + first, t[2] + first });
    }

    // Everything in the middle colour of its material: one mesh, one draw call. Lit windows stay lit.
    public static CityKit Flat(CityKit from)
    {
        CityKit k = new CityKit(); KitFrame none = KitFrame.Facing(0, 0, 0, 0, false); double[] one = { 1, 1, 1 };
        foreach (KeyValuePair<string, GltfMesh> e in from.Meshes)
        {
            string name = e.Key; if (name == "Mist" || name == "GlassBelow" || name == "Boughs" || name == "BoughsB" || name == "Shade") continue; if (name == "FarBoughs" || name.StartsWith("FarRock") || name == "Glow" || name == "LampLit" || name.StartsWith("WindowLit")) { Take(k, name, e.Value, none, one); continue; }
            byte[] c; if (name == "Glass") c = new byte[] { 132, 176, 178, 255 }; else if (name == "Recess") c = new byte[] { 118, 106, 90, 255 }; else if (!CityKit.Colours.TryGetValue(name, out c)) c = new byte[] { 190, 180, 165, 255 };
            // up close the grain of a material takes some of its light away; without that a far ward is a white cut-out
            double dim = name == "WhiteStone" || name == "WhiteAshlar" ? 0.8 : name == "Stone" || name == "Ashlar" ? 0.88 : 0.93; c = name == "Fall" ? new byte[] { 226, 242, 247, 255 } : new byte[] { (byte)(c[0] * dim), (byte)(c[1] * dim), (byte)(c[2] * Math.Min(1, dim + 0.02)), 255 };
            GltfMesh m = e.Value; if (!m.HasColor) { m.HasColor = true; m.Colors.Clear(); for (int i = 0; i < m.Positions.Count; i++) m.Colors.Add(c); } if (name == "Fall") { m = Large(m, 200); if (m.Triangles.Count > 0) Take(k, name, m, none, one); continue; } /* the great falls stay water, with soft borders */ Take(k, CityKit.Paint, Large(m, 3), none, one);
        }
        return k;
    }

    // Without the pieces of less than so many square studs: rivets, mouldings and glazing bars that no eye finds from there.
    static GltfMesh Large(GltfMesh from, double least)
    {
        int[] of = new int[from.Positions.Count]; for (int i = 0; i < of.Length; i++) of[i] = i; Func<int, int> root = null; root = delegate(int i) { while (of[i] != i) { of[i] = of[of[i]]; i = of[i]; } return i; };
        foreach (int[] t in from.Triangles) { int a = root(t[0]); of[root(t[1])] = a; of[root(t[2])] = a; } double[] area = new double[of.Length];
        foreach (int[] t in from.Triangles) { float[] a = from.Positions[t[0]], b = from.Positions[t[1]], c = from.Positions[t[2]]; double ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2], vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2], x = uy * vz - uz * vy, y = uz * vx - ux * vz, z = ux * vy - uy * vx; area[root(t[0])] += Math.Sqrt(x * x + y * y + z * z) / 2; }
        from.Triangles.RemoveAll(delegate(int[] t) { return area[root(t[0])] < least; }); return from;
    }
}

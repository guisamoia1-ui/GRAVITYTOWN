// Ivory: the houses of Gravity Town (GT-RESET-01). Boards opened for them: GT-DPLAY08 (ivory walls, teal hipped roofs,
// striped awnings, arches, balconies with flowers) and GT-DPLAY04 (white town with teal domes on terraces, cypresses).
// A villa stands free: four fronts, a real roof whose slopes are solid (wedges, not a box in the air) and a foot that goes
// into the hillside. One list of kinds; who needs a size, a collider, a mesh or a far silhouette asks here.
//   VA  town houses with a shop or an arcade    VB  houses of the lanes, lower and warmer
//   VC  palazzi around the great places         VT  what stands above a room one can enter
// The front is at w = 0 and looks along +w; u = 0 is its middle; the house goes back to w = -Deep. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public class Villa
{
    public string Name, Wall = "Ivory", Ground = "shop", Roof = "hip", Goods = "bread", Canvas = "CanvasStripeTeal", Flower = "#e9a0b4", Door = "#1f5f63"; public double Wide, Deep, Foot; public int Floors, Turret, Dormers, Seed; public bool Balcony, Shutters, Arched = true, Quoins;
    public const double Storey = 7;
    public double Base { get { return Ground == "none" ? 0 : Ground == "shop" || Ground == "arcade" ? 10 : 8.4; } }
    public double Top { get { return Base + Floors * Storey + 0.8; } } // the eaves
    public double Rise { get { return Roof == "terrace" || Roof == "dome" ? 0 : (Math.Min(Wide, Deep) / 2 + 1) * (Roof == "steep" ? 1.05 : 0.66); } }

    public static readonly Dictionary<string, Villa> Kinds = new Dictionary<string, Villa>();
    static void Add(string name, double wide, double deep, int floors, string ground, string roof, string wall, Action<Villa> more) { Villa v = new Villa { Name = name, Wide = wide, Deep = deep, Floors = floors, Ground = ground, Roof = roof, Wall = wall, Seed = Kinds.Count * 7 + 3, Foot = ground == "none" ? 0 : 9 }; if (more != null) more(v); Kinds[name] = v; }
    static Villa()
    {
        Add("VA1", 15, 14, 2, "shop", "hip", "Ivory", delegate(Villa v) { v.Balcony = true; v.Dormers = 1; });
        Add("VA2", 13, 13, 3, "shop", "hip", "IvorySand", delegate(Villa v) { v.Canvas = "CanvasStripeCopper"; v.Shutters = true; v.Dormers = 2; v.Goods = "fruit"; });
        Add("VA3", 20, 15, 2, "arcade", "hip", "Ivory", delegate(Villa v) { v.Balcony = true; v.Quoins = true; v.Dormers = 2; });
        Add("VA4", 17, 14, 2, "door", "terrace", "Ivory", delegate(Villa v) { v.Balcony = true; v.Flower = "#f3ead6"; });
        Add("VA5", 16, 15, 3, "shop", "hip", "Ivory", delegate(Villa v) { v.Turret = 1; v.Goods = "flowers"; v.Balcony = true; });
        Add("VA6", 21, 16, 2, "arcade", "dome", "Ivory", delegate(Villa v) { v.Quoins = true; });
        Add("VA7", 13, 13, 2, "door", "hip", "IvoryBlush", delegate(Villa v) { v.Shutters = true; v.Dormers = 1; v.Flower = "#f0c35a"; });
        Add("VA8", 17, 14, 2, "shop", "terrace", "IvorySand", delegate(Villa v) { v.Turret = -1; v.Goods = "clocks"; });
        Add("VB1", 13, 12, 1, "door", "hip", "Ivory", delegate(Villa v) { v.Shutters = true; v.Dormers = 1; v.Flower = "#d9567a"; });
        Add("VB2", 16, 12, 1, "door", "hip", "IvorySand", delegate(Villa v) { v.Balcony = true; v.Flower = "#f3ead6"; v.Door = "#8a4a2c"; });
        Add("VB3", 17, 14, 1, "arcade", "hip", "IvoryBlush", delegate(Villa v) { v.Dormers = 2; v.Goods = "jars"; });
        Add("VB4", 11, 11, 3, "door", "steep", "Ivory", delegate(Villa v) { v.Shutters = true; v.Flower = "#c9a4d8"; });
        Add("VC1", 28, 18, 2, "arcade", "dome", "IvoryStone", delegate(Villa v) { v.Balcony = true; v.Quoins = true; v.Turret = 2; });
        Add("VC2", 24, 17, 3, "arcade", "hip", "IvoryStone", delegate(Villa v) { v.Balcony = true; v.Quoins = true; v.Dormers = 3; });
        Add("VC3", 26, 18, 2, "arcade", "dome", "IvoryStone", delegate(Villa v) { v.Balcony = true; v.Quoins = true; });
        Add("VC4", 22, 16, 2, "arcade", "terrace", "IvoryStone", delegate(Villa v) { v.Balcony = true; v.Quoins = true; });
        Add("VD1", 18, 15, 2, "door", "terrace", "Ivory", delegate(Villa v) { v.Balcony = true; });
        Add("VD2", 15, 16, 2, "door", "terrace", "IvorySand", delegate(Villa v) { v.Balcony = true; v.Flower = "#c9a4d8"; });
        Add("VD3", 22, 15, 1, "arcade", "terrace", "Ivory", delegate(Villa v) { v.Balcony = true; v.Flower = "#f3ead6"; });
        Add("VD4", 14, 12, 2, "door", "terrace", "IvoryBlush", delegate(Villa v) { v.Balcony = true; v.Flower = "#f0c35a"; });
        // each a shape of its own (GT-M03-S06.1, tools/blender/houses_ve.py): tower, barrel hall, rotunda, two towers and a bridge, workshop, court, galleries, scholar
        Add("VE1", 14, 12, 3, "door", "steep", "Ivory", null);
        Add("VE2", 20, 17, 1, "door", "hip", "IvorySand", null);
        Add("VE3", 18, 17, 1, "door", "dome", "Ivory", null);
        Add("VE4", 20, 14, 3, "arcade", "steep", "IvoryStone", null);
        Add("VE5", 23, 17, 1, "shop", "hip", "IvorySand", null);
        Add("VE6", 22, 18, 1, "door", "hip", "Ivory", null);
        Add("VE7", 20, 14, 2, "shop", "terrace", "IvoryBlush", null);
        Add("VE8", 16, 16, 2, "door", "dome", "Ivory", null);
        Add("VT1", 24, 18, 2, "none", "hip", "Ivory", delegate(Villa v) { v.Balcony = true; v.Dormers = 2; v.Quoins = true; });
        Add("VT2", 24, 18, 1, "none", "terrace", "Ivory", delegate(Villa v) { v.Balcony = true; v.Flower = "#f0c35a"; });
        Add("VT3", 24, 18, 2, "none", "dome", "IvoryStone", delegate(Villa v) { v.Balcony = true; v.Quoins = true; });
        Add("VT4", 24, 18, 1, "none", "hip", "IvorySand", delegate(Villa v) { v.Shutters = true; v.Dormers = 2; v.Flower = "#d9567a"; });
    }
    public static double[] Size(string name) { Villa v; if (!Kinds.TryGetValue(name, out v)) throw new KeyNotFoundException("no villa " + name); return new double[] { v.Wide, v.Deep }; }

    // What is solid, each { shape, x, y, z of the middle, size x, y, z, turn }: shape 0 a box, 1 a wedge (its slope falls towards
    // +z of its own frame), 2 the corner of a hipped roof (highest at -x -z of its own frame, falling towards +x and +z).
    public List<double[]> Solids(double wide, double deep)
    {
        List<double[]> r = new List<double[]>(); double top = Top; r.Add(new double[] { 0, 0, (top - Foot) / 2, -deep / 2, wide, top + Foot, deep, 0 });
        double e = 1.0, x = wide / 2 + e, z = deep / 2 + e, tall = Rise;
        if (Roof == "hip" || Roof == "steep")
        {
            double slope = Math.Min(x, z); bool along = x >= z; double y = top + tall / 2 - 0.2;
            foreach (double sx in new double[] { -1, 1 }) foreach (double sz in new double[] { -1, 1 }) // the four corners: a square of the slope's own length
                { double turn = sx > 0 ? (sz > 0 ? 0 : 90) : (sz > 0 ? -90 : 180); r.Add(new double[] { 2, sx * (x - slope / 2), y, -deep / 2 + sz * (z - slope / 2), slope, tall, slope, turn }); }
            double rest = Math.Abs(x - z) * 2; if (rest > 0.1) foreach (double s in new double[] { -1, 1 }) if (along) r.Add(new double[] { 1, 0, y, -deep / 2 + s * slope / 2, rest, tall, slope, s > 0 ? 0 : 180 }); else r.Add(new double[] { 1, s * slope / 2, y, -deep / 2, rest, tall, slope, s > 0 ? 90 : -90 });
        }
        else if (Roof == "dome") { double q = DomeR(wide, deep); r.Add(new double[] { 0, 0, top + 1.4, -deep / 2, q * 1.9, 2.8, q * 1.9, 0 }); r.Add(new double[] { 0, 0, top + 2.8 + q * 0.3, -deep / 2, q * 1.6, q * 0.6, q * 1.6, 0 }); r.Add(new double[] { 0, 0, top + 2.8 + q * 0.7, -deep / 2, q * 1.1, q * 0.5, q * 1.1, 0 }); }
        if (Roof == "terrace") foreach (double[] w in new double[][] { new double[] { 0, 0, wide, 0.7 }, new double[] { 0, -deep, wide, 0.7 }, new double[] { -wide / 2, -deep / 2, 0.7, deep }, new double[] { wide / 2, -deep / 2, 0.7, deep } }) r.Add(new double[] { 0, w[0] + (w[2] < 1 ? -Math.Sign(w[0]) * 0.35 : 0), top + 0.9, w[1] + (w[3] < 1 ? (w[1] == 0 ? -0.35 : 0.35) : 0), w[2], 1.8, w[3], 0 });
        foreach (double s in Turrets()) r.Add(new double[] { 0, s * (wide / 2 - 1), (top + 5 - Foot) / 2, -1, 5.4, top + 5 + Foot, 5.4, 0 });
        return r;
    }
    public double DomeR(double wide, double deep) { return Math.Min(wide, deep) * 0.33; }
    public double[] Turrets() { return Turret == 2 ? new double[] { -1, 1 } : Turret == 0 ? new double[0] : new double[] { Turret }; }
}

public static partial class OldUptown
{
    // --- parts --------------------------------------------------------------------------------------------------------------

    // Brass ball inside a tilted ring: the sign of the town, on roofs, lamps and gates.
    static void OrbitFinial(CityKit k, double x, double y, double z, double s)
    {
        k.Tube(CityKit.Brass, V(x, y, z), V(x, y + 1.7 * s, z), 0.24 * s, 0.1 * s, 6, false); k.Ball(CityKit.Brass, x, y + 2.3 * s, z, 0.62 * s, 0.62 * s, 0.62 * s, 9, 6); TiltedRing(k, CityKit.Brass, x, y + 2.3 * s, z, 1.25 * s, 0.13 * s, 24, 0.42, 0.3);
    }
    // A ring of round bar whose plane is tilted by `tilt` around an axis turned by `turn` (radians).
    static void TiltedRing(CityKit k, string m, double x, double y, double z, double r, double half, int steps, double tilt, double turn)
    {
        double[][] p = new double[steps][]; for (int i = 0; i < steps; i++) { double g = i * 2 * Math.PI / steps, a = Math.Cos(g) * r, b = Math.Sin(g) * r, c = Math.Cos(tilt) * b, d = Math.Sin(tilt) * b; p[i] = V(x + a * Math.Cos(turn) + c * Math.Sin(turn), y + d, z - a * Math.Sin(turn) + c * Math.Cos(turn)); }
        for (int i = 0; i < steps; i++) k.Bar(m, p[i], p[(i + 1) % steps], half * 2);
    }

    // A hipped roof on a box of half sizes x and z whose eaves are at y: slopes with standing seams, brass on ridge and hips.
    static void HipRoof(CityKit k, string m, double x, double z, double y, double rise, bool seams)
    {
        double s = Math.Min(x, z), rx = x - s, rz = z - s, t = y + rise; double[] a = V(-x, y, z), b = V(x, y, z), c = V(x, y, -z), d = V(-x, y, -z), p = V(-rx, t, rz), q = V(rx, t, rz), r = V(rx, t, -rz), o = V(-rx, t, -rz);
        if (rx > 0.01) { k.Face(m, a, b, q, p); k.Face(m, c, d, o, r); k.Face(m, b, c, r); k.Face(m, d, a, p); } else if (rz > 0.01) { k.Face(m, a, b, q); k.Face(m, c, d, r); k.Face(m, b, c, r, q); k.Face(m, d, a, p, o); } else { k.Face(m, a, b, q); k.Face(m, b, c, q); k.Face(m, c, d, q); k.Face(m, d, a, q); }
        k.Face("Stone", V(-x, y - 0.02, -z), V(x, y - 0.02, -z), V(x, y - 0.02, z), V(-x, y - 0.02, z)); // the soffit
        if (seams) for (int side = 0; side < 4; side++)
            {
                double half = side % 2 == 0 ? x : z, off = side % 2 == 0 ? z : x, flat = side % 2 == 0 ? rx : rz; KitFrame f = k.F; k.F = Side(f, side == 1 ? x : side == 3 ? -x : 0, 0, side == 0 ? z : side == 2 ? -z : 0, side == 3 ? -90 : side * 90); int n = (int)Math.Round(half * 2 / 1.7);
                for (int i = 1; i < n; i++) { double u = -half + half * 2 * i / n, reach = Math.Abs(u) <= flat ? 1 : 1 - (Math.Abs(u) - flat) / Math.Max(0.01, half - flat); if (reach < 0.06) continue; k.Face(m, V(u - 0.08, y + 0.1, 0.02), V(u + 0.08, y + 0.1, 0.02), V(u + 0.08, y + 0.1 + rise * reach, -s * reach + 0.02), V(u - 0.08, y + 0.1 + rise * reach, -s * reach + 0.02)); k.Face(m, V(u + 0.08, y, 0), V(u + 0.08, y + rise * reach, -s * reach), V(u + 0.08, y + 0.1 + rise * reach, -s * reach + 0.02), V(u + 0.08, y + 0.1, 0.02)); k.Face(m, V(u - 0.08, y + 0.1, 0.02), V(u - 0.08, y + 0.1 + rise * reach, -s * reach + 0.02), V(u - 0.08, y + rise * reach, -s * reach), V(u - 0.08, y, 0)); }
                k.Box(CityKit.Petrol, -half, y - 0.55, -0.1, half, y + 0.06, 0.12, "b"); k.F = f; // the gutter
            }
        foreach (double[][] e in new double[][][] { new double[][] { a, p }, new double[][] { b, q }, new double[][] { c, r }, new double[][] { d, o }, new double[][] { p, q }, new double[][] { q, r } }) if (Math.Abs(e[0][0] - e[1][0]) + Math.Abs(e[0][2] - e[1][2]) > 0.2) k.Bar(CityKit.Copper, V(e[0][0], e[0][1] + 0.08, e[0][2]), V(e[1][0], e[1][1] + 0.08, e[1][2]), 0.32);
    }

    // A dormer with a round window on a slope that starts at (u, y) in the plane w and climbs with `pitch`.
    static void Dormer(CityKit k, double u, double y, double w, double pitch)
    {
        double h = 1.15, v = y + 0.9, top = v + 2.1, back = w - (top + 1.3 - y) / pitch, f = w - 0.6; k.Box("Ivory", u - h - 0.25, y, back, u + h + 0.25, top, f, "bd"); double[][] g = new double[9][]; for (int i = 0; i < 9; i++) { double a = Math.PI * i / 8; g[i] = V(u + Math.Cos(a) * h * 0.85, top - 0.95 + Math.Sin(a) * 0.95, f + 0.05); } k.Picture("WindowLit_A", V(u - h * 0.85, v, f + 0.05), V(u + h * 0.85, v, f + 0.05), V(u + h * 0.85, top - 0.95, f + 0.05), V(u - h * 0.85, top - 0.95, f + 0.05)); k.Colour("#ffc777"); k.Face("Glow", g);
        k.Ring("WhiteStone", u, top - 0.95, h * 0.85, h + 0.12, f, f + 0.2, 0, 180, 6, 1); k.Box(CityKit.Petrol, u - 0.07, v, f, u + 0.07, top, f + 0.16, "bdt"); k.Face("RoofTeal", V(u - h - 0.55, top - 0.1, f + 0.35), V(u, top + 1.25, f + 0.35), V(u, top + 1.25, back), V(u - h - 0.55, top - 0.1, back)); k.Face("RoofTeal", V(u, top + 1.25, f + 0.35), V(u + h + 0.55, top - 0.1, f + 0.35), V(u + h + 0.55, top - 0.1, back), V(u, top + 1.25, back)); k.Face("WhiteStone", V(u - h - 0.4, top - 0.1, f + 0.22), V(u + h + 0.4, top - 0.1, f + 0.22), V(u, top + 1.1, f + 0.22));
    }

    // One front of a villa: `half` its half width, `side` 0 front, 1 right, 2 back, 3 left.
    static void VillaFront(CityKit k, Villa v, double half, int side)
    {
        double b = v.Base, top = v.Top; string wall = v.Wall, trim = "WhiteStone"; bool front = side == 0, back = side == 2; List<Opening> holes = new List<Opening>(); List<int> tall = new List<int>(); double usable = half * 2 - 2.6; int bays = Math.Max(1, (int)Math.Round(usable / 4.7)); double step = usable / bays;
        // the ground floor
        if (v.Ground != "none")
        {
            if (front && v.Ground == "shop") { k.Shop(-half + 1.2, half - 1.2, 8, 0.02, v.Goods, v.Seed % 2 == 0); k.Box(trim, -half, 0, -0.4, -half + 1.2, b, 0.3, "bd"); k.Box(trim, half - 1.2, 0, -0.4, half, b, 0.3, "bd"); k.Face(wall, V(-half + 1.2, 8, 0), V(half - 1.2, 8, 0), V(half - 1.2, b, 0), V(-half + 1.2, b, 0)); k.Awning(v.Canvas, -half + 1.4, half - 1.4, 8.7, 0.3, 3.4, 1.5); }
            else if (front && v.Ground == "arcade")
            {
                int arches = half > 11 ? 5 : 3; double wide = (half * 2 - 1.2) / arches, pier = 1.3; List<Opening> a = new List<Opening>(); for (int i = 0; i < arches; i++) { double c = -half + 0.6 + wide * (i + 0.5), r = (wide - pier) / 2; a.Add(new Opening(c - r, c + r, 0, 8, Math.Min(r, 2.6))); } k.Wall("IvoryStone", -half, 0, half, b, 0.3, a);
                foreach (Opening o in a) { k.Reveal(trim, o, 0.3, 1.7, false); double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; k.Ring(trim, c, o.Spring, r, r + 0.5, 0.25, 0.5, 0, 180, 10, (o.Rise + 0.5) / (r + 0.5)); k.Box(trim, c - 0.35, o.V1 - 0.2, 0.3, c + 0.35, o.V1 + 0.9, 0.75, "b"); bool door = Math.Abs(c) < 0.5; k.Picture(door ? "WindowLit_B" : "WindowLit_C", V(o.U0, door ? 0 : 1.6, -1.4), V(o.U1, door ? 0 : 1.6, -1.4), V(o.U1, 8, -1.4), V(o.U0, 8, -1.4)); if (!door) k.Box(CityKit.Petrol, o.U0, 0, -1.4, o.U1, 1.7, -1.1, "bd"); foreach (double u in door ? new double[] { o.U0 + 0.6, c, o.U1 - 0.6 } : new double[] { c - r / 3, c + r / 3 }) k.Box(CityKit.Petrol, u - 0.12, 0, -1.4, u + 0.12, 8, -1.2, "bdt"); k.Box(CityKit.Petrol, o.U0, 5.5, -1.4, o.U1, 5.75, -1.18, "blr"); if (!door && v.Name != "VC1") Little(k, delegate { for (double u = o.U0 + 0.6; u < o.U1 - 0.3; u += 0.95) { k.Colour(new string[] { "#b5673a", "#c79a4b", "#6f8f5a", "#e9d9b6" }[k.Pick(4)]); k.Box(CityKit.Paint, u - 0.3, 1.7, -1.35, u + 0.3, 1.7 + k.Between(0.5, 1.1), -0.85, "bd"); } }); k.Lantern(c, o.V1, -0.6, 0.35, 0.5); }
            }
            else
            {
                Opening door = front ? new Opening(-1.5, 1.5, 0.35, 6.9, 1.5) : back ? new Opening(-1.2, 1.2, 0.2, 6.2, 0) : null; List<Opening> ground = new List<Opening>(); if (door != null) ground.Add(door); for (int i = 0; i < bays; i++) { double c = -usable / 2 + step * (i + 0.5); if (door != null && Math.Abs(c) < 2.9) continue; ground.Add(new Opening(c - 1.05, c + 1.05, 2.3, 6.3, front ? 1.05 : 0)); }
                k.Wall(wall, -half, 0, half, b, 0, ground); foreach (Opening o in ground) if (o != door) { k.Window(o, 0, CityKit.Petrol, 2, 2, true); if (front && v.Shutters) k.Shutters(o, 0.02); if (front) Little(k, delegate { k.FlowerBox(o.U0 - 0.1, o.U1 + 0.1, o.V0 - 0.7, 0.1, v.Flower); }); }
                if (door != null) { k.Reveal(trim, door, 0, 0.6, false); k.Colour(v.Door); k.Box(CityKit.Paint, door.U0, 0, -0.6, door.U1, door.Spring, -0.45, "b"); for (int p = 0; p < 2; p++) k.Box(CityKit.Petrol, -1.25 + p * 1.35, 0.9, -0.45, -0.1 + p * 1.35, 2.6, -0.36, "b"); k.Picture("WindowLit_B", V(-1.1, 3, -0.42), V(1.1, 3, -0.42), V(1.1, door.Spring - 0.2, -0.42), V(-1.1, door.Spring - 0.2, -0.42)); if (front) { double[][] fan = new double[9][]; for (int i = 0; i < 9; i++) { double g = Math.PI * i / 8; fan[i] = V(Math.Cos(g) * 1.5, door.Spring + Math.Sin(g) * 1.5, -0.42); } k.Colour("#ffc777"); k.Face("Glow", fan); k.Ring(trim, 0, door.Spring, 1.5, 2.05, -0.02, 0.35, 0, 180, 10, 1); k.Box(trim, -2.05, 0, 0, -1.5, door.Spring, 0.35, "bd"); k.Box(trim, 1.5, 0, 0, 2.05, door.Spring, 0.35, "bd"); k.Box(trim, -2.6, 0, 0, 2.6, 0.35, 1.7, "bd"); k.Ball(CityKit.Brass, 1.0, 3.3, -0.3, 0.16, 0.16, 0.16, 6, 4); foreach (double e in new double[] { -2.9, 2.9 }) { k.Bar(CityKit.Iron, V(e, 6.6, 0), V(e, 6.6, 1), 0.14); k.Lantern(e, 6.6, 0.9, 0.3, 0.75); } } }
            }
            if (!(front && (v.Ground == "shop" || v.Ground == "arcade"))) { k.Box("IvoryStone", -half - 0.15, -v.Foot, 0, half + 0.15, 1.3, 0.22, "bd"); }
            k.Box(trim, -half - 0.3, b - 0.55, -0.1, half + 0.3, b, 0.45, "b"); k.Box(trim, -half - 0.2, b - 0.95, -0.1, half + 0.2, b - 0.55, 0.25, "bt");
        }
        // the storeys
        for (int f = 0; f < v.Floors; f++)
        {
            double y = b + f * Villa.Storey; bool noble = f == 0; List<Opening> row = new List<Opening>(); bool middle = front && v.Balcony && noble; for (int i = 0; i < bays; i++) { double c = -usable / 2 + step * (i + 0.5), w = 1.1; bool centre = middle && Math.Abs(c) < step * (bays % 2 == 0 ? 1.01 : 0.51); if (side == 1 && v.Turret > 0 && i == 0) continue; double sill = centre ? 0.35 : noble ? 1.7 : 2.0, head = noble ? 6.0 : 5.6; row.Add(new Opening(c - w, c + w, y + sill, y + head, v.Arched && (noble || front && f == v.Floors - 1) ? w : 0)); }
            k.Wall(wall, -half, y, half, f == v.Floors - 1 ? top : y + Villa.Storey, 0, row);
            for (int i = 0; i < row.Count; i++) { Opening o = row[i]; bool low = o.V0 < y + 1; if (back || side != 0 && f > 1) { k.Reveal("Stone", o, 0, 0.4, true); k.Picture(k.Next() < 0.62 ? "WindowLit_" + "ABC"[k.Pick(3)] : "GlassDark", V(o.U0, o.V0, -0.4), V(o.U1, o.V0, -0.4), V(o.U1, o.V1, -0.4), V(o.U0, o.V1, -0.4)); k.Box(CityKit.Petrol, (o.U0 + o.U1) / 2 - 0.08, o.V0, -0.4, (o.U0 + o.U1) / 2 + 0.08, o.V1, -0.25, "bdt"); k.Box(CityKit.Petrol, o.U0, (o.V0 + o.Spring) / 2 - 0.07, -0.4, o.U1, (o.V0 + o.Spring) / 2 + 0.07, -0.25, "blr"); k.Box(trim, o.U0 - 0.25, o.V0 - 0.3, 0, o.U1 + 0.25, o.V0, 0.3, "b"); } else k.Window(o, 0, CityKit.Petrol, 2, low ? 3 : 2, true); if (front && v.Shutters && !low) k.Shutters(o, 0.02); if (front && !low && (i + f) % 2 == 0) { Opening p = o; Little(k, delegate { k.FlowerBox(p.U0 - 0.1, p.U1 + 0.1, p.V0 - 0.72, 0.1, v.Flower); }); } }
            if (middle) { double wide = bays % 2 == 0 ? step * 2 : Math.Max(step, 5); k.Balcony(-wide / 2, wide / 2, y + 0.3, 0.05, 2.1, v.Flower); }
            if (f > 0) { k.Box(trim, -half - 0.12, y - 0.1, -0.05, half + 0.12, y + 0.32, 0.2, "b"); }
        }
        // corners and eaves
        if (v.Quoins) { k.Quoins(-half, v.Ground == "none" ? 0.3 : 1.3, top - 1, 0, 1); k.Quoins(half, v.Ground == "none" ? 0.3 : 1.3, top - 1, 0, -1); } else foreach (double e in new double[] { -1, 1 }) { double a = e < 0 ? -half - 0.12 : half - 0.85; k.Box(trim, a, v.Ground == "none" ? 0 : 1.2, 0, a + 0.97, top - 0.8, 0.18, "bd"); }
        k.Cornice(-half - 0.35, half + 0.35, top - 0.95, 0, 0.95, front);
        if (front && v.Floors > 1 && v.Name != "VT3") { double u = half - 1.9; k.Bar(CityKit.Brass, V(u, top - 2, 0), V(u, top - 2, 2.1), 0.14); }
    }

    static void VillaHouse(CityKit k, Villa v)
    {
        k.Seed(v.Seed * 131 + 9); double x = v.Wide / 2, z = v.Deep / 2, top = v.Top; KitFrame f = k.F;
        for (int side = 0; side < 4; side++) { double half = side % 2 == 0 ? x : z; k.F = Side(f, side == 1 ? x : side == 3 ? -x : 0, 0, side == 0 ? 0 : side == 2 ? -v.Deep : -z, side == 3 ? -90 : side * 90); VillaFront(k, v, half, side); }
        k.F = Side(f, 0, 0, -z, 0); KitFrame middle = k.F;
        if (v.Roof == "hip" || v.Roof == "steep")
        {
            double rise = v.Rise, s = Math.Min(x, z) + 1, pitch = rise / s; HipRoof(k, "RoofTeal", x + 1, z + 1, top, rise, true); double rx = x + 1 - s;
            for (int side = 0; side < 3; side += 2) { k.F = Side(middle, 0, 0, side == 0 ? z + 1 : -z - 1, side * 90); for (int i = 0; i < v.Dormers && (side == 0 || i == 0); i++) { double u = v.Dormers == 1 || side > 0 ? 0 : -x * 0.5 + x * i / (v.Dormers - 1.0); Dormer(k, u, top + 1.1, -1.1 / pitch, pitch); } } k.F = middle;
            if (rx > 1.2) foreach (double e in new double[] { -1, 1 }) OrbitFinial(k, e * rx, top + rise, 0, 0.62); else OrbitFinial(k, 0, top + rise, 0, v.Roof == "steep" ? 1.1 : 0.85);
            double cx = x * 0.55, cz = -z * 0.35, foot = top + rise * 0.2; k.Box("IvoryStone", cx - 0.8, foot, cz - 0.7, cx + 0.8, top + rise + 1.4, cz + 0.7, "d"); k.Box("WhiteStone", cx - 1, top + rise + 1.4, cz - 0.9, cx + 1, top + rise + 1.8, cz + 0.9); foreach (double e in new double[] { -0.35, 0.35 }) k.Tube(CityKit.Copper, V(cx + e, top + rise + 1.8, cz), V(cx + e, top + rise + 2.6, cz), 0.24, 0.18, 7, false);
        }
        else
        {
            k.Face("StonePaving", V(-x + 0.7, top + 0.02, z - 0.7), V(x - 0.7, top + 0.02, z - 0.7), V(x - 0.7, top + 0.02, -z + 0.7), V(-x + 0.7, top + 0.02, -z + 0.7)); for (int side = 0; side < 4; side++) { double half = side % 2 == 0 ? x : z; k.F = Side(middle, side == 1 ? x : side == 3 ? -x : 0, top, side == 0 ? z : side == 2 ? -z : 0, side == 3 ? -90 : side * 90); int n = Math.Max(2, (int)Math.Round(half * 2 / 1.25)); k.Box("WhiteStone", -half, 0, -0.7, half, 0.35, 0.1, "d"); k.Box("WhiteStone", -half, 1.5, -0.75, half, 1.85, 0.15); for (int i = 1; i < n; i++) { double u = -half + half * 2 * i / n; bool post = i % 5 == 0; k.Box("WhiteStone", u - (post ? 0.35 : 0.17), 0.35, post ? -0.65 : -0.47, u + (post ? 0.35 : 0.17), 1.5, post ? 0.05 : -0.13, "dt"); } foreach (double e in new double[] { -1, 1 }) { double c = e * (half - 0.35); k.Box("WhiteStone", c - 0.45, 0, -0.8, c + 0.45, 2.1, 0.1, "d"); if (e > 0) k.Ball(CityKit.Brass, c, 2.5, -0.35, 0.4, 0.4, 0.4, 7, 5); } } k.F = middle;
            if (v.Roof == "dome") { double r = v.DomeR(v.Wide, v.Deep); k.Tube("IvoryStone", V(0, top, 0), V(0, top + 2.6, 0), r, r, 16, false); k.Ring0("WhiteStone", top + 2.2, r + 0.45, 0.6, 16); KitFrame q = k.F; k.F = Side(q, 0, top + 2.8, 0, 0); DomeOf(k, "RoofTeal", 0, r, r * 0.95, 8); OrbitFinial(k, 0, r * 0.93, 0, 1.15); k.F = q; for (int i = 0; i < 8; i++) { double g = (i + 0.5) * Math.PI / 4; k.F = new KitFrame(0, 0, 0, q.U, q.W); double[] at = q.Point(V(Math.Sin(g) * r, top + 0.6, Math.Cos(g) * r)), w = q.Turn(V(Math.Sin(g), 0, Math.Cos(g))); k.F = new KitFrame(at[0], at[1], at[2], q.U, w); k.Picture("WindowLit_A", V(-0.7, 0, 0.12), V(0.7, 0, 0.12), V(0.7, 1.5, 0.12), V(-0.7, 1.5, 0.12)); } k.F = q; }
            else
            {
                foreach (double e in new double[] { -1, 1 }) foreach (double g in new double[] { -1, 1 }) k.Box("WoodLight", e * (x - 3) - 0.22, top, -1 + g * (z - 4) - 0.22, e * (x - 3) + 0.22, top + 6.4, -1 + g * (z - 4) + 0.22, "dt"); // a pergola with something green on it
                foreach (double g in new double[] { -1, 1 }) k.Box("WoodLight", -x + 1.8, top + 6.4, -1 + g * (z - 4) - 0.2, x - 1.8, top + 6.9, -1 + g * (z - 4) + 0.2); for (double u = -x + 2.4; u < x - 2; u += 1.9) k.Box("WoodLight", u - 0.13, top + 6.9, -z + 1.6, u + 0.13, top + 7.25, z - 3.6); for (double u = -x + 3; u < x - 2.4; u += 2.6) k.Crown(u, top + 7.3, -1 + k.Lot(-2, 2), 1.7, 0.75, 1.9, 9, 0.9, CityKit.Fresh, 0);
                Little(k, delegate { foreach (double e in new double[] { -1, 1 }) { ClayPot(k, e * (x - 1.9), z - 1.9, 0.75, null); } }); k.Box("WoodDark", -2.4, top, -1.2, 2.4, top + 0.9, 0.2, "d");
            }
        }
        foreach (double s in v.Turrets()) // a round tower on the corner, with a dome of its own
        {
            double r = 2.9, u = s * (x - 1), w = z - 1, y0 = v.Ground == "none" ? 0 : -v.Foot, y1 = top + 4.6; k.Tube(v.Wall, V(u, y0, w), V(u, y1, w), r, r, 16, false); KitFrame q = k.F; k.F = Side(q, u, 0, w, 0); foreach (double y in new double[] { 1.2, v.Base, top }) k.Ring0("WhiteStone", y - 0.5, r + 0.3, 0.55, 16); k.Ring0("WhiteStone", y1 - 0.7, r + 0.55, 0.8, 16);
            for (int i = 0; i < 5; i++) { double g = s * (-20 + i * 45) * Math.PI / 180; double[] at = q.Point(V(u + Math.Sin(g) * r, 0, w + Math.Cos(g) * r)), dir = q.Turn(V(Math.Sin(g), 0, Math.Cos(g))); k.F = new KitFrame(at[0], at[1], at[2], q.U, dir); for (double y = v.Ground == "none" ? 1.8 : 3; y < y1 - 4; y += Villa.Storey) LancetPane(k, 0, y, 1.3, 3.8); } k.F = Side(q, u, y1, w, 0); DomeOf(k, "RoofTeal", 0, r + 0.35, r * 1.25, 6); OrbitFinial(k, 0, r * 1.2, 0, 0.8); k.F = q;
        }
        k.F = f;
    }
    // A narrow lit window with a round head, laid on a wall.
    static void LancetPane(CityKit k, double u, double v, double wide, double tall)
    {
        double r = wide / 2, spring = v + tall - r; k.Picture("WindowLit_A", V(u - r, v, 0.05), V(u + r, v, 0.05), V(u + r, spring, 0.05), V(u - r, spring, 0.05)); double[][] fan = new double[7][]; for (int i = 0; i < 7; i++) { double a = Math.PI * i / 6; fan[i] = V(u + Math.Cos(a) * r, spring + Math.Sin(a) * r, 0.05); } k.Colour("#ffc777"); k.Face("Glow", fan); k.Ring("WhiteStone", u, spring, r, r + 0.32, 0, 0.22, 0, 180, 6, 1); k.Box("WhiteStone", u - r - 0.32, v, 0, u - r, spring, 0.22, "bd"); k.Box("WhiteStone", u + r, v, 0, u + r + 0.32, spring, 0.22, "bd"); k.Box("WhiteStone", u - r - 0.45, v - 0.35, 0, u + r + 0.45, v, 0.4, "b"); k.Box(CityKit.Petrol, u - 0.06, v, 0.05, u + 0.06, v + tall, 0.16, "bdt");
    }

    // From far away: walls, rows of windows, the roof and its dome.
    static void FarVilla(CityKit k, Villa v, double x, double z, double foot)
    {
        double top = v.Top; k.Box(v.Wall, -x, -foot, -z, x, top, z, "td"); KitFrame f = k.F;
        for (int side = 0; side < 4; side++) { double half = side % 2 == 0 ? x : z; k.F = Side(f, side == 1 ? x : side == 3 ? -x : 0, 0, side == 0 ? z : side == 2 ? -z : 0, side == 3 ? -90 : side * 90); int n = Math.Max(1, (int)Math.Round((half * 2 - 2.6) / 4.7)); for (int r = v.Ground == "none" ? 0 : -1; r < v.Floors; r++) for (int i = 0; i < n; i++) { double c = -half + 1.3 + (half * 2 - 2.6) * (i + 0.5) / n, y = r < 0 ? 2 : v.Base + r * Villa.Storey + 1.8; bool lit = k.Next() < 0.5; k.Colour(lit ? "#ffc777" : "#3b525a"); k.Face(lit ? "Glow" : CityKit.Paint, V(c - 1.1, y, 0.12), V(c + 1.1, y, 0.12), V(c + 1.1, y + 4, 0.12), V(c - 1.1, y + 4, 0.12)); } if (side == 0 && v.Ground == "shop") k.Face(v.Canvas, V(-half + 1.4, 7.2, 3.6), V(half - 1.4, 7.2, 3.6), V(half - 1.4, 8.7, 0.2), V(-half + 1.4, 8.7, 0.2)); }
        k.F = f; k.Box("WhiteStone", -x - 0.6, top - 0.6, -z - 0.6, x + 0.6, top, z + 0.6); if (v.Roof == "hip" || v.Roof == "steep") HipRoof(k, "RoofTeal", x + 1, z + 1, top, v.Rise, false); else if (v.Roof == "dome") { double r = v.DomeR(x * 2, z * 2); k.Tube("IvoryStone", V(0, top, 0), V(0, top + 2.8, 0), r, r, 10, false); k.Ball("RoofTeal", 0, top + 2.8, 0, r, r * 0.95, r, 12, 6); } else k.Box("WhiteStone", -x, top, -z, x, top + 1.8, z, "d");
        foreach (double s in v.Turrets()) { k.Tube(v.Wall, V(s * (x - 1), -foot, z - 1), V(s * (x - 1), top + 4.6, z - 1), 2.9, 2.9, 8, false); k.Ball("RoofTeal", s * (x - 1), top + 4.6, z - 1, 3.2, 3.6, 3.2, 8, 6); }
    }
}

public partial class CityKit
{
    // A flat moulding around a round body that stands at u = 0, w = 0: from v up by `high`, `r` its outer radius.
    public void Ring0(string m, double v, double r, double high, int sides)
    {
        double q = r - 0.8; double[][] a = new double[sides][], b = new double[sides][]; for (int i = 0; i < sides; i++) { double g = i * 2 * Math.PI / sides; a[i] = V(Math.Sin(g) * r, 0, Math.Cos(g) * r); b[i] = V(Math.Sin(g) * q, 0, Math.Cos(g) * q); }
        for (int i = 0; i < sides; i++) { double[] p = a[i], n = a[(i + 1) % sides], s = b[i], t = b[(i + 1) % sides]; Face(m, V(p[0], v, p[2]), V(n[0], v, n[2]), V(n[0], v + high, n[2]), V(p[0], v + high, p[2])); Face(m, V(p[0], v + high, p[2]), V(n[0], v + high, n[2]), V(t[0], v + high, t[2]), V(s[0], v + high, s[2])); Face(m, V(s[0], v, s[2]), V(t[0], v, t[2]), V(n[0], v, n[2]), V(p[0], v, p[2])); }
    }
}

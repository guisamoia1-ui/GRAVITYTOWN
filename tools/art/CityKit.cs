// CityKit: a small architecture kit. It draws facades, arches, awnings, lamps and railings as plain geometry, one mesh per
// material, with the library's tiling textures at their real scale. Original work; no model is imported.
// The districts are composed in OldUptown.cs. Same code, same output: nothing here is random between runs.
//
// Everything is drawn in a frame: u to the right, v up and w out of a facade, all in studs. Turning the frame upside down
// gives the houses that hang under the upper street. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public class KitFrame
{
    public double[] O, R, U, W;

    // `up` and `front` are world directions; right follows from them, so a frame is never mirrored.
    public KitFrame(double x, double y, double z, double[] up, double[] front)
    {
        O = new double[] { x, y, z }; U = up; W = front;
        R = new double[] { up[1] * front[2] - up[2] * front[1], up[2] * front[0] - up[0] * front[2], up[0] * front[1] - up[1] * front[0] };
    }

    public static KitFrame Facing(double x, double y, double z, double yawDegrees, bool inverted)
    {
        double a = yawDegrees * Math.PI / 180;
        return new KitFrame(x, y, z, new double[] { 0, inverted ? -1 : 1, 0 }, new double[] { Math.Sin(a), 0, Math.Cos(a) });
    }

    public double[] Point(double[] p) { return new double[] { O[0] + R[0] * p[0] + U[0] * p[1] + W[0] * p[2], O[1] + R[1] * p[0] + U[1] * p[1] + W[1] * p[2], O[2] + R[2] * p[0] + U[2] * p[1] + W[2] * p[2] }; }
    public double[] Turn(double[] d) { return new double[] { R[0] * d[0] + U[0] * d[1] + W[0] * d[2], R[1] * d[0] + U[1] * d[1] + W[1] * d[2], R[2] * d[0] + U[2] * d[1] + W[2] * d[2] }; }
}

public class Opening
{
    public double U0, U1, V0, V1, Rise; // Rise > 0: the top is an arch that rises this much, up to V1
    public Opening(double u0, double u1, double v0, double v1, double rise) { U0 = u0; U1 = u1; V0 = v0; V1 = v1; Rise = rise; }
    public double Spring { get { return V1 - Rise; } }
}

public partial class CityKit
{
    public static Dictionary<string, double> StudsPerTile = new Dictionary<string, double>();

    public SortedDictionary<string, GltfMesh> Meshes = new SortedDictionary<string, GltfMesh>(StringComparer.Ordinal);
    public KitFrame F = KitFrame.Facing(0, 0, 0, 0, false);
    static readonly byte[] White = { 255, 255, 255, 255 };
    byte[] paint = { 255, 255, 255, 255 }, tint = { 255, 255, 255, 255 };
    public static Dictionary<string, byte[]> Colours = new Dictionary<string, byte[]>(); // the middle colour of every material
    // True while small things are drawn that nobody sees from afar: they go into one painted mesh, "Detail".
    public bool Small;
    public bool OwnLight; // and with this what glows on them stays a piece of its own, which the game may give another colour
    uint seed = 7;

    public const string Stone = "Stone", Petrol = "EnamelTeal", Iron = "IronDark", Copper = "CopperMetal", Brass = "BrassMetal", Wood = "WoodDark", Paint = "Paint", Glow = "Glow", Leaf = "Foliage";

    public void Seed(int value) { seed = (uint)(value * 2654435761u + 12345); }
    public double Next() { seed = seed * 1664525u + 1013904223u; return (seed >> 8) / 16777216.0; }
    public double Between(double a, double b) { return a + (b - a) * Next(); }
    public int Pick(int count) { return Math.Min(count - 1, (int)(Next() * count)); }

    public void Colour(string hex)
    {
        paint = new byte[] { Convert.ToByte(hex.Substring(1, 2), 16), Convert.ToByte(hex.Substring(3, 2), 16), Convert.ToByte(hex.Substring(5, 2), 16), 255 };
    }

    public void Mix(string a, string b, double t)
    {
        Colour(a); byte[] first = paint; Colour(b);
        for (int i = 0; i < 3; i++) paint[i] = (byte)Math.Round(first[i] + (paint[i] - first[i]) * t);
    }

    public void Dim(double t) { for (int i = 0; i < 3; i++) paint[i] = (byte)Math.Round(paint[i] * t); }

    GltfMesh Mesh(string material)
    {
        GltfMesh mesh; tint = paint;
        if (OwnLight && material == "GlowTeal") material = "GlowOwn";
        else if (Small) { if (material != Paint && !Colours.TryGetValue(material, out tint)) throw new KeyNotFoundException("no colour known for " + material); material = "Detail"; }
        if (!Meshes.TryGetValue(material, out mesh)) { mesh = new GltfMesh(); mesh.HasColor = material == Paint || material == "Mist" || material == "Detail"; Meshes[material] = mesh; }
        if (material != Paint && material != "Mist" && material != "Detail") tint = White; // the paint colours only what is painted, also where a model of Blender already gave this material shades
        return mesh;
    }

    static double[] V(double a, double b, double c) { return new double[] { a, b, c }; }
    static double[] Unit(double[] d) { double l = Math.Sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]); return l < 1e-9 ? V(0, 1, 0) : V(d[0] / l, d[1] / l, d[2] / l); }
    static double[] Normal(double[] a, double[] b, double[] c)
    {
        double x1 = b[0] - a[0], y1 = b[1] - a[1], z1 = b[2] - a[2], x2 = c[0] - a[0], y2 = c[1] - a[1], z2 = c[2] - a[2];
        return Unit(V(y1 * z2 - z1 * y2, z1 * x2 - x1 * z2, x1 * y2 - y1 * x2));
    }

    int Add(GltfMesh mesh, double[] point, double[] normal, double s, double t)
    {
        double[] p = F.Point(point), n = F.Turn(normal);
        mesh.Positions.Add(new float[] { (float)p[0], (float)p[1], (float)p[2] });
        mesh.Normals.Add(new float[] { (float)n[0], (float)n[1], (float)n[2] });
        mesh.Uvs.Add(new float[] { (float)s, (float)t });
        mesh.Colors.Add((byte[])tint.Clone());
        return mesh.Positions.Count - 1;
    }

    // --- faces ------------------------------------------------------------------------------------------------------

    // A flat polygon, counter-clockwise from the outside. The texture lies on it at its real scale.
    public void Face(string material, params double[][] points)
    {
        double[] n = Normal(points[0], points[1], points[2]);
        double tile; if (!StudsPerTile.TryGetValue(material, out tile)) tile = 4;
        int kind = Math.Abs(n[2]) >= Math.Abs(n[0]) && Math.Abs(n[2]) >= Math.Abs(n[1]) - 1e-6 ? 2 : Math.Abs(n[0]) >= Math.Abs(n[1]) ? 0 : 1;
        GltfMesh mesh = Mesh(material);
        int first = mesh.Positions.Count;
        foreach (double[] p in points)
        {
            double s = kind == 0 ? p[2] : p[0], t = kind == 1 ? p[2] : -p[1];
            Add(mesh, p, n, s / tile, t / tile);
        }
        for (int i = 1; i + 1 < points.Length; i++) mesh.Triangles.Add(new int[] { first, first + i, first + i + 1 });
    }

    // A quad with the whole texture on it (window panes). Order: bottom left, bottom right, top right, top left.
    public void Picture(string material, double[] a, double[] b, double[] c, double[] d)
    {
        double[] n = Normal(a, b, c);
        GltfMesh mesh = Mesh(material);
        int first = mesh.Positions.Count;
        Add(mesh, a, n, 0.02, 0.98); Add(mesh, b, n, 0.98, 0.98); Add(mesh, c, n, 0.98, 0.02); Add(mesh, d, n, 0.02, 0.02);
        mesh.Triangles.Add(new int[] { first, first + 1, first + 2 });
        mesh.Triangles.Add(new int[] { first, first + 2, first + 3 });
    }

    // --- solids -----------------------------------------------------------------------------------------------------

    // skip: letters of the faces that nobody sees: l r (sides), d t (down, top), b f (back, front).
    public void Box(string m, double u0, double v0, double w0, double u1, double v1, double w1, string skip)
    {
        if (skip.IndexOf('f') < 0) Face(m, V(u0, v0, w1), V(u1, v0, w1), V(u1, v1, w1), V(u0, v1, w1));
        if (skip.IndexOf('b') < 0) Face(m, V(u1, v0, w0), V(u0, v0, w0), V(u0, v1, w0), V(u1, v1, w0));
        if (skip.IndexOf('r') < 0) Face(m, V(u1, v0, w1), V(u1, v0, w0), V(u1, v1, w0), V(u1, v1, w1));
        if (skip.IndexOf('l') < 0) Face(m, V(u0, v0, w0), V(u0, v0, w1), V(u0, v1, w1), V(u0, v1, w0));
        if (skip.IndexOf('t') < 0) Face(m, V(u0, v1, w1), V(u1, v1, w1), V(u1, v1, w0), V(u0, v1, w0));
        if (skip.IndexOf('d') < 0) Face(m, V(u0, v0, w0), V(u1, v0, w0), V(u1, v0, w1), V(u0, v0, w1));
    }
    public void Box(string m, double u0, double v0, double w0, double u1, double v1, double w1) { Box(m, u0, v0, w0, u1, v1, w1, ""); }

    // A square bar between two points.
    public void Bar(string m, double[] a, double[] b, double size)
    {
        double[] d = Unit(V(b[0] - a[0], b[1] - a[1], b[2] - a[2]));
        double[] help = Math.Abs(d[1]) < 0.9 ? V(0, 1, 0) : V(1, 0, 0);
        double[] s = Unit(V(help[1] * d[2] - help[2] * d[1], help[2] * d[0] - help[0] * d[2], help[0] * d[1] - help[1] * d[0]));
        double[] t = V(d[1] * s[2] - d[2] * s[1], d[2] * s[0] - d[0] * s[2], d[0] * s[1] - d[1] * s[0]);
        double h = size / 2;
        double[][] c = new double[8][];
        double[,] k = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } };
        for (int i = 0; i < 4; i++)
            for (int e = 0; e < 2; e++)
            {
                double[] o = e == 0 ? a : b;
                c[i + e * 4] = V(o[0] + (s[0] * k[i, 0] + t[0] * k[i, 1]) * h, o[1] + (s[1] * k[i, 0] + t[1] * k[i, 1]) * h, o[2] + (s[2] * k[i, 0] + t[2] * k[i, 1]) * h);
            }
        for (int i = 0; i < 4; i++) { int j = (i + 1) % 4; Face(m, c[i], c[j], c[j + 4], c[i + 4]); }
    }

    // A round bar, or a cone when the radii differ. Open ends unless caps is true. Smooth shading.
    public void Tube(string m, double[] a, double[] b, double r0, double r1, int sides, bool caps)
    {
        double[] d = Unit(V(b[0] - a[0], b[1] - a[1], b[2] - a[2]));
        double[] help = Math.Abs(d[1]) < 0.9 ? V(0, 1, 0) : V(1, 0, 0);
        double[] s = Unit(V(help[1] * d[2] - help[2] * d[1], help[2] * d[0] - help[0] * d[2], help[0] * d[1] - help[1] * d[0]));
        double[] t = V(d[1] * s[2] - d[2] * s[1], d[2] * s[0] - d[0] * s[2], d[0] * s[1] - d[1] * s[0]);
        double length = Math.Sqrt((b[0] - a[0]) * (b[0] - a[0]) + (b[1] - a[1]) * (b[1] - a[1]) + (b[2] - a[2]) * (b[2] - a[2]));
        double tile; if (!StudsPerTile.TryGetValue(m, out tile)) tile = 4;
        double slope = length < 1e-6 ? 0 : (r0 - r1) / length;
        GltfMesh mesh = Mesh(m);
        int first = mesh.Positions.Count;
        for (int i = 0; i <= sides; i++)
        {
            double g = i * 2 * Math.PI / sides, x = Math.Cos(g), y = Math.Sin(g);
            double[] o = V(s[0] * x + t[0] * y, s[1] * x + t[1] * y, s[2] * x + t[2] * y);
            double[] n = Unit(V(o[0] + d[0] * slope, o[1] + d[1] * slope, o[2] + d[2] * slope));
            double around = (double)i / sides * Math.Max(1, Math.Round(2 * Math.PI * Math.Max(r0, r1) / tile));
            Add(mesh, V(a[0] + o[0] * r0, a[1] + o[1] * r0, a[2] + o[2] * r0), n, around, 0);
            Add(mesh, V(b[0] + o[0] * r1, b[1] + o[1] * r1, b[2] + o[2] * r1), n, around, length / tile);
        }
        for (int i = 0; i < sides; i++)
        {
            int k = first + i * 2;
            if (r0 > 1e-6) mesh.Triangles.Add(new int[] { k, k + 2, k + 1 });
            if (r1 > 1e-6) mesh.Triangles.Add(new int[] { k + 1, k + 2, k + 3 });
        }
        if (!caps) return;
        for (int e = 0; e < 2; e++)
        {
            double[] c = e == 0 ? a : b; double r = e == 0 ? r0 : r1;
            if (r < 1e-6) continue;
            double[][] ring = new double[sides][];
            for (int i = 0; i < sides; i++)
            {
                double g = (e == 0 ? -i : i) * 2 * Math.PI / sides, x = Math.Cos(g) * r, y = Math.Sin(g) * r;
                ring[i] = V(c[0] + s[0] * x + t[0] * y, c[1] + s[1] * x + t[1] * y, c[2] + s[2] * x + t[2] * y);
            }
            Face(m, ring);
        }
    }

    // A ball, or an egg: three radii.
    public void Ball(string m, double u, double v, double w, double ru, double rv, double rw, int sides, int rings)
    {
        GltfMesh mesh = Mesh(m); double tile; if (!StudsPerTile.TryGetValue(m, out tile)) tile = 4;
        double turns = Math.Max(2, Math.Round(Math.PI * (ru + rw) / tile)), rows = Math.Max(1, Math.PI * (ru + rv) / 2 / tile);
        int first = mesh.Positions.Count;
        for (int j = 0; j <= rings; j++)
            for (int i = 0; i <= sides; i++)
            {
                double g = i * 2 * Math.PI / sides, h = Math.PI * j / rings - Math.PI / 2;
                double x = Math.Cos(h) * Math.Sin(g), y = Math.Sin(h), z = Math.Cos(h) * Math.Cos(g);
                Add(mesh, V(u + x * ru, v + y * rv, w + z * rw), Unit(V(x / ru, y / rv, z / rw)), i * turns / sides, -j * rows / rings);
            }
        for (int j = 0; j < rings; j++)
            for (int i = 0; i < sides; i++)
            {
                int k = first + j * (sides + 1) + i, n = k + sides + 1;
                if (j > 0) mesh.Triangles.Add(new int[] { k, k + 1, n + 1 });
                if (j < rings - 1) mesh.Triangles.Add(new int[] { k, n + 1, n });
            }
    }

    // A turned shape. `profile` holds { radius, height } pairs along the axis from `at`: up on the outside, over the rim, down
    // on the inside. Smooth around, sharp between the pairs.
    public void Lathe(string m, double[] at, double[] axis, int sides, params double[][] profile)
    {
        double[] d = Unit(axis), help = Math.Abs(d[1]) < 0.9 ? V(0, 1, 0) : V(1, 0, 0);
        double[] s = Unit(V(help[1] * d[2] - help[2] * d[1], help[2] * d[0] - help[0] * d[2], help[0] * d[1] - help[1] * d[0]));
        double[] t = V(d[1] * s[2] - d[2] * s[1], d[2] * s[0] - d[0] * s[2], d[0] * s[1] - d[1] * s[0]);
        GltfMesh mesh = Mesh(m); double tile; if (!StudsPerTile.TryGetValue(m, out tile)) tile = 4;
        double widest = 0, run = 0; foreach (double[] ring in profile) widest = Math.Max(widest, ring[0]); double turns = Math.Max(1, Math.Round(2 * Math.PI * widest / tile)); // the texture at its real size
        for (int j = 0; j + 1 < profile.Length; j++)
        {
            double r0 = profile[j][0], h0 = profile[j][1], r1 = profile[j + 1][0], h1 = profile[j + 1][1], out_ = h1 - h0, up = r0 - r1, from = run / tile; run += Math.Sqrt(out_ * out_ + up * up);
            int first = mesh.Positions.Count;
            for (int i = 0; i <= sides; i++)
            {
                double g = i * 2 * Math.PI / sides, x = Math.Cos(g), y = Math.Sin(g);
                double[] o = V(s[0] * x + t[0] * y, s[1] * x + t[1] * y, s[2] * x + t[2] * y);
                double[] n = Unit(V(o[0] * out_ + d[0] * up, o[1] * out_ + d[1] * up, o[2] * out_ + d[2] * up));
                Add(mesh, V(at[0] + o[0] * r0 + d[0] * h0, at[1] + o[1] * r0 + d[1] * h0, at[2] + o[2] * r0 + d[2] * h0), n, i * turns / sides, from);
                Add(mesh, V(at[0] + o[0] * r1 + d[0] * h1, at[1] + o[1] * r1 + d[1] * h1, at[2] + o[2] * r1 + d[2] * h1), n, i * turns / sides, run / tile);
            }
            for (int i = 0; i < sides; i++)
            {
                int k = first + i * 2;
                if (r0 > 1e-6) mesh.Triangles.Add(new int[] { k, k + 2, k + 1 });
                if (r1 > 1e-6) mesh.Triangles.Add(new int[] { k + 1, k + 2, k + 3 });
            }
        }
    }

    // A bent bar along points, without gaps at the bends. `up` is a direction that is never along it; `high` and `wide` are the
    // two radii of its section, along `up` and across.
    public void Sweep(string m, double[][] points, double[] up, double high, double wide, int sides, bool closed)
    {
        GltfMesh mesh = Mesh(m); int count = points.Length, rings = closed ? count + 1 : count, first = mesh.Positions.Count;
        double tile, run = 0; if (!StudsPerTile.TryGetValue(m, out tile)) tile = 4; double turns = Math.Max(1, Math.Round(Math.PI * (high + wide) / tile));
        for (int j = 0; j < rings; j++)
        {
            if (j > 0) { double[] here = points[j % count], last = points[j - 1]; run += Math.Sqrt((here[0] - last[0]) * (here[0] - last[0]) + (here[1] - last[1]) * (here[1] - last[1]) + (here[2] - last[2]) * (here[2] - last[2])); }
            double[] p = points[j % count], a = points[closed ? (j + count - 1) % count : Math.Max(0, j - 1)], b = points[closed ? (j + 1) % count : Math.Min(count - 1, j + 1)];
            double[] d = Unit(V(b[0] - a[0], b[1] - a[1], b[2] - a[2])); double along = up[0] * d[0] + up[1] * d[1] + up[2] * d[2];
            double[] s = Unit(V(up[0] - d[0] * along, up[1] - d[1] * along, up[2] - d[2] * along)), t = V(d[1] * s[2] - d[2] * s[1], d[2] * s[0] - d[0] * s[2], d[0] * s[1] - d[1] * s[0]);
            for (int i = 0; i <= sides; i++)
            {
                double g = (i + 0.5) * 2 * Math.PI / sides, x = Math.Cos(g), y = Math.Sin(g);
                Add(mesh, V(p[0] + s[0] * x * high + t[0] * y * wide, p[1] + s[1] * x * high + t[1] * y * wide, p[2] + s[2] * x * high + t[2] * y * wide),
                    Unit(V(s[0] * x / high + t[0] * y / wide, s[1] * x / high + t[1] * y / wide, s[2] * x / high + t[2] * y / wide)), i * turns / sides, run / tile);
            }
        }
        for (int j = 0; j + 1 < rings; j++)
            for (int i = 0; i < sides; i++)
            {
                int k = first + j * (sides + 1) + i, n = k + sides + 1;
                mesh.Triangles.Add(new int[] { k, k + 1, n }); mesh.Triangles.Add(new int[] { n, k + 1, n + 1 });
            }
    }

    // Part of a ring that stands in the facade plane: arches, clock rims. Angles in degrees, 0 = right, 90 = up.
    public void Ring(string m, double cu, double cv, double inner, double outer, double w0, double w1, double from, double to, int steps, double squash)
    {
        double[][] p = new double[(steps + 1) * 4][];
        for (int i = 0; i <= steps; i++)
        {
            double g = (from + (to - from) * i / steps) * Math.PI / 180, x = Math.Cos(g), y = Math.Sin(g) * squash;
            p[i * 4] = V(cu + x * inner, cv + y * inner, w0); p[i * 4 + 1] = V(cu + x * inner, cv + y * inner, w1);
            p[i * 4 + 2] = V(cu + x * outer, cv + y * outer, w1); p[i * 4 + 3] = V(cu + x * outer, cv + y * outer, w0);
        }
        for (int i = 0; i < steps; i++)
        {
            int k = i * 4, n = k + 4;
            Face(m, p[k + 1], p[k + 2], p[n + 2], p[n + 1]); // front
            Face(m, p[k + 2], p[k + 3], p[n + 3], p[n + 2]); // outside
            Face(m, p[k], p[k + 1], p[n + 1], p[n]);         // inside
        }
    }

    public void Disc(string m, double cu, double cv, double w, double r, int sides)
    {
        double[][] ring = new double[sides][];
        for (int i = 0; i < sides; i++) { double g = i * 2 * Math.PI / sides; ring[i] = V(cu + Math.Cos(g) * r, cv + Math.Sin(g) * r, w); }
        Face(m, ring);
    }

    // --- walls ------------------------------------------------------------------------------------------------------

    static void Cut(List<double> cuts, double value) { foreach (double c in cuts) if (Math.Abs(c - value) < 1e-6) return; cuts.Add(value); }

    // A wall in the plane w with holes in it.
    public void Wall(string m, double u0, double v0, double u1, double v1, double w, List<Opening> openings)
    {
        List<double> vs = new List<double>(); Cut(vs, v0); Cut(vs, v1);
        foreach (Opening o in openings) { if (o.V0 > v0) Cut(vs, o.V0); if (o.V1 < v1) Cut(vs, o.V1); }
        vs.Sort();
        for (int j = 0; j + 1 < vs.Count; j++)
        {
            double a = vs[j], b = vs[j + 1], mid = (a + b) / 2;
            List<Opening> row = new List<Opening>();
            foreach (Opening o in openings) if (o.V0 < mid && o.V1 > mid) row.Add(o);
            row.Sort(delegate(Opening x, Opening y) { return x.U0.CompareTo(y.U0); });
            double at = u0;
            foreach (Opening o in row) { if (o.U0 > at + 1e-6) Face(m, V(at, a, w), V(o.U0, a, w), V(o.U0, b, w), V(at, b, w)); at = o.U1; }
            if (u1 > at + 1e-6) Face(m, V(at, a, w), V(u1, a, w), V(u1, b, w), V(at, b, w));
        }
        foreach (Opening o in openings)
        {
            if (o.Rise <= 0) continue;
            double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; int steps = Steps(r);
            for (int i = 0; i < steps; i++)
            {
                double g0 = Math.PI - Math.PI * i / steps, g1 = Math.PI - Math.PI * (i + 1) / steps;
                double x0 = c + Math.Cos(g0) * r, y0 = o.Spring + Math.Sin(g0) * o.Rise, x1 = c + Math.Cos(g1) * r, y1 = o.Spring + Math.Sin(g1) * o.Rise;
                if (y0 >= o.V1 - 1e-6) Face(m, V(x0, y0, w), V(x1, y1, w), V(x1, o.V1, w));
                else if (y1 >= o.V1 - 1e-6) Face(m, V(x0, y0, w), V(x1, y1, w), V(x0, o.V1, w));
                else Face(m, V(x0, y0, w), V(x1, y1, w), V(x1, o.V1, w), V(x0, o.V1, w));
            }
        }
    }

    public bool Coarse; // far away: fewer steps in every arch
    int Steps(double r) { return Coarse ? 7 : r > 4 ? 14 : r > 1.6 ? 10 : 6; }

    // The thickness of the wall around a hole, from the wall plane back to `depth`.
    public void Reveal(string m, Opening o, double w, double depth, bool sill)
    {
        double b = w - depth;
        Face(m, V(o.U0, o.V0, w), V(o.U0, o.V0, b), V(o.U0, o.Spring, b), V(o.U0, o.Spring, w));
        Face(m, V(o.U1, o.V0, b), V(o.U1, o.V0, w), V(o.U1, o.Spring, w), V(o.U1, o.Spring, b));
        if (sill) Face(m, V(o.U0, o.V0, w), V(o.U1, o.V0, w), V(o.U1, o.V0, b), V(o.U0, o.V0, b));
        if (o.Rise <= 0) { Face(m, V(o.U0, o.V1, b), V(o.U1, o.V1, b), V(o.U1, o.V1, w), V(o.U0, o.V1, w)); return; }
        double c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2; int steps = Steps(r);
        for (int i = 0; i < steps; i++)
        {
            double g0 = Math.PI - Math.PI * i / steps, g1 = Math.PI - Math.PI * (i + 1) / steps;
            double[] p = V(c + Math.Cos(g0) * r, o.Spring + Math.Sin(g0) * o.Rise, 0), q = V(c + Math.Cos(g1) * r, o.Spring + Math.Sin(g1) * o.Rise, 0);
            Face(m, V(p[0], p[1], b), V(q[0], q[1], b), V(q[0], q[1], w), V(p[0], p[1], w));
        }
    }

    // --- pieces of a street -----------------------------------------------------------------------------------------

    static readonly string[] Lit = { "WindowLit_A", "WindowLit_B", "WindowLit_C", "WindowLit_A", "GlassDark" };

    // A window in a hole of the wall: reveal, pane, glazing bars, sill, and a stone surround.
    public void Window(Opening o, double w, string frame, int columns, int rows, bool surround)
    {
        double back = w - 0.55, c = (o.U0 + o.U1) / 2, r = (o.U1 - o.U0) / 2;
        Reveal(Stone, o, w, 0.55, true);
        Picture(Lit[Pick(Lit.Length)], V(o.U0, o.V0, back), V(o.U1, o.V0, back), V(o.U1, o.V1, back), V(o.U0, o.V1, back));
        double f = back + 0.02, g = back + 0.16, t = 0.16;
        Box(frame, o.U0, o.V0, f, o.U0 + t, o.Spring, g, "bld"); Box(frame, o.U1 - t, o.V0, f, o.U1, o.Spring, g, "brd");
        Box(frame, o.U0, o.V0, f, o.U1, o.V0 + t, g, "bdlr");
        for (int i = 1; i < columns; i++) { double u = o.U0 + (o.U1 - o.U0) * i / columns, top = o.Rise > 0 ? o.Spring + o.Rise * Math.Sqrt(Math.Max(0, 1 - (u - c) * (u - c) / (r * r))) : o.V1; Box(frame, u - 0.06, o.V0, f, u + 0.06, top, g - 0.04, "bdt"); }
        for (int i = 1; i < rows; i++) { double v = o.V0 + (o.Spring - o.V0) * i / rows; Box(frame, o.U0, v - 0.06, f, o.U1, v + 0.06, g - 0.04, "blr"); }
        if (o.Rise > 0)
        {
            Box(frame, o.U0, o.Spring - 0.1, f, o.U1, o.Spring + 0.1, g, "blr");
            Ring(frame, c, o.Spring, r - t, r, f, g, 0, 180, Steps(r), o.Rise / r);
        }
        else Box(frame, o.U0, o.V1 - t, f, o.U1, o.V1, g, "btlr");
        Box(Stone, o.U0 - 0.25, o.V0 - 0.28, w, o.U1 + 0.25, o.V0, w + 0.32, "b");
        if (!surround) return;
        if (o.Rise > 0)
        {
            Ring(Stone, c, o.Spring, r, r + 0.42, w - 0.02, w + 0.16, 0, 180, Steps(r), (o.Rise + 0.42) / (r + 0.42));
            Box(Stone, c - 0.28, o.V1 - 0.12, w, c + 0.28, o.V1 + 0.72, w + 0.3, "b");
        }
        else Box(Stone, o.U0 - 0.3, o.V1, w, o.U1 + 0.3, o.V1 + 0.5, w + 0.18, "b");
    }

    public void Shutters(Opening o, double w)
    {
        double wide = (o.U1 - o.U0) / 2;
        for (int side = 0; side < 2; side++)
        {
            double a = side == 0 ? o.U0 - wide - 0.04 : o.U1 + 0.04;
            Box(Petrol, a, o.V0, w, a + wide, o.V1, w + 0.1, "b");
            for (int k = 0; k < 2; k++)
            {
                double v0 = o.V0 + 0.15 + k * (o.V1 - o.V0) / 2, v1 = v0 + (o.V1 - o.V0) / 2 - 0.3;
                Box(Petrol, a + 0.12, v0, w + 0.1, a + wide - 0.12, v1, w + 0.17, "b");
            }
        }
    }

    public void FlowerBox(double u0, double u1, double v, double w, string flower)
    {
        Box(Wood, u0, v, w, u1, v + 0.5, w + 0.6, "b");
        int n = Math.Max(1, (int)Math.Round((u1 - u0 - 0.2) / 1.05)); // few and full: a street has hundreds of them
        for (int i = 0; i < n; i++) Bush(u0 + 0.1 + (u1 - u0 - 0.2) * (i + 0.5) / n, v + 0.32, w + 0.32, 0.52, flower);
        int dense = 0; for (double u = u0 + 0.45; u < u1 - 0.2; u += 0.75) dense++; // how many they were: the draws they took keep every other window as it was
        for (int i = (dense - n) * (flower == null ? 9 : 17); i > 0; i--) Next();
    }

    // Railing in the facade plane: iron posts, a round copper hand rail.
    public void Railing(double u0, double u1, double v, double w, double height, double step)
    {
        int n = Math.Max(1, (int)Math.Round((u1 - u0) / step));
        for (int i = 0; i <= n; i++)
        {
            double u = u0 + (u1 - u0) * i / n;
            Box(Petrol, u - 0.13, v, w - 0.13, u + 0.13, v + height, w + 0.13, "dt");
            Ball(Brass, u, v + height + 0.12, w, 0.2, 0.2, 0.2, 6, 4);
        }
        Tube(Copper, V(u0, v + height - 0.08, w), V(u1, v + height - 0.08, w), 0.15, 0.15, 8, false);
        Tube(Petrol, V(u0, v + height * 0.55, w), V(u1, v + height * 0.55, w), 0.07, 0.07, 6, false);
        Tube(Petrol, V(u0, v + height * 0.2, w), V(u1, v + height * 0.2, w), 0.07, 0.07, 6, false);
    }

    public void Balcony(double u0, double u1, double v, double w, double deep, string flower)
    {
        Box(Stone, u0, v - 0.35, w, u1, v, w + deep, "b");
        Box(Stone, u0 + 0.5, v - 1.2, w, u0 + 0.9, v - 0.35, w + deep * 0.7, "bt"); Box(Stone, u1 - 0.9, v - 1.2, w, u1 - 0.5, v - 0.35, w + deep * 0.7, "bt");
        double f = w + deep - 0.15;
        for (double u = u0 + 0.1; u <= u1 - 0.05; u += (u1 - u0 - 0.2) / Math.Round((u1 - u0) / 0.6)) Box(Iron, u - 0.035, v, f - 0.035, u + 0.035, v + 2.2, f + 0.035, "dt");
        Box(Petrol, u0, v + 2.15, f - 0.1, u1, v + 2.32, f + 0.1);
        for (int side = 0; side < 2; side++) { double u = side == 0 ? u0 + 0.1 : u1 - 0.1; Box(Petrol, u - 0.08, v + 2.15, w, u + 0.08, v + 2.32, f, "bf"); for (double d = w + 0.4; d < f; d += 0.6) Box(Iron, u - 0.035, v, d - 0.035, u + 0.035, v + 2.2, d + 0.035, "dt"); }
        if (flower != null) FlowerBox(u0 + 0.5, u1 - 0.5, v + 1.3, f + 0.1, flower);
    }

    // Lantern that hangs from `top` (REF-U01): iron cap, warm glass, brass tip.
    public void Lantern(double u, double top, double w, double cord, double size)
    {
        double v = top - cord;
        Box(Iron, u - 0.04, v, w - 0.04, u + 0.04, top, w + 0.04, "dt");
        Tube(Iron, V(u, v - 0.45 * size, w), V(u, v, w), 0.62 * size, 0.1 * size, 6, false);
        // By day only the foot of the glass glows; above it the light fades into milk glass.
        Tube("LampLit", V(u, v - 1.35 * size, w), V(u, v - 1.13 * size, w), 0.3 * size, 0.339 * size, 6, false);
        Colour("#ffdc9c"); Tube(Paint, V(u, v - 1.13 * size, w), V(u, v - 0.91 * size, w), 0.339 * size, 0.378 * size, 6, false);
        Colour("#fbe8c2"); Tube(Paint, V(u, v - 0.91 * size, w), V(u, v - 0.45 * size, w), 0.378 * size, 0.46 * size, 6, false);
        for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3, x = Math.Cos(g), y = Math.Sin(g); Bar(Iron, V(u + x * 0.32 * size, v - 1.35 * size, w + y * 0.32 * size), V(u + x * 0.48 * size, v - 0.45 * size, w + y * 0.48 * size), 0.06 * size); }
        Tube(Iron, V(u, v - 1.5 * size, w), V(u, v - 1.35 * size, w), 0.2 * size, 0.36 * size, 6, true);
        Ball(Brass, u, v - 1.58 * size, w, 0.1 * size, 0.12 * size, 0.1 * size, 6, 4);
    }

    // Striped canvas with a scalloped edge, on iron arms.
    public void Awning(string canvas, double u0, double u1, double v, double w, double deep, double drop)
    {
        double f = w + deep, low = v - drop;
        Face(canvas, V(u0, low, f), V(u1, low, f), V(u1, v, w), V(u0, v, w));
        Face(canvas, V(u0, v - 0.05, w), V(u1, v - 0.05, w), V(u1, low - 0.05, f), V(u0, low - 0.05, f));
        double tile = StudsPerTile[canvas], stripe = tile / 8;
        int n = Math.Max(2, (int)Math.Round((u1 - u0) / stripe));
        double wide = (u1 - u0) / n;
        for (int i = 0; i < n; i++)
        {
            double a = u0 + i * wide, b = a + wide, c = (a + b) / 2;
            Face(canvas, V(a, low - 0.45, f), V(a + wide * 0.15, low - 0.68, f), V(c, low - 0.78, f), V(b - wide * 0.15, low - 0.68, f), V(b, low - 0.45, f), V(b, low, f), V(a, low, f));
            Face(canvas, V(b, low, f - 0.03), V(b, low - 0.45, f - 0.03), V(b - wide * 0.15, low - 0.68, f - 0.03), V(c, low - 0.78, f - 0.03), V(a + wide * 0.15, low - 0.68, f - 0.03), V(a, low - 0.45, f - 0.03), V(a, low, f - 0.03));
        }
        for (int side = 0; side < 2; side++)
        {
            double u = side == 0 ? u0 + 0.05 : u1 - 0.05;
            Bar(Iron, V(u, low, f - 0.1), V(u, v - drop * 1.6, w), 0.09); Bar(Iron, V(u, low, f - 0.1), V(u, v, w), 0.09);
        }
        Tube(Iron, V(u0, low, f - 0.05), V(u1, low, f - 0.05), 0.06, 0.06, 6, false);
    }

    // A shop: painted timber front, a lit room two studs deep with shelves, a door, and a plate for its name.
    public void Shop(double u0, double u1, double top, double w, string goods, bool doorLeft)
    {
        double door = 3.0, d0 = doorLeft ? u0 + 0.35 : u1 - 0.35 - door, s0 = doorLeft ? u0 + door + 0.7 : u0 + 0.35, s1 = doorLeft ? u1 - 0.35 : u1 - door - 0.7;
        double head = top - 1.5, back = w - 2.1, f = w + 0.22;
        // timber front around the show window and the door
        Box(Petrol, u0, 0, w - 0.3, u0 + 0.35, head, f, "bd"); Box(Petrol, u1 - 0.35, 0, w - 0.3, u1, head, f, "bd");
        double post = doorLeft ? d0 + door : s1; Box(Petrol, post, 0, w - 0.3, post + 0.35, head, f, "bd");
        Box(Petrol, s0, 0, w - 0.3, s1, 1.35, f, "bdlr");
        for (double u = s0 + 0.2; u + 1.1 < s1; u += 1.45) Box(Petrol, u, 0.25, f, u + 1.2, 1.1, f + 0.07, "b");
        Box(Stone, s0 - 0.1, 1.35, w - 0.35, s1 + 0.1, 1.55, f + 0.12, "b");
        Box(Petrol, u0 - 0.1, head, w - 0.3, u1 + 0.1, top, f + 0.1, "b");
        Box(Copper, u0 - 0.2, top, w - 0.2, u1 + 0.2, top + 0.18, f + 0.3, "b");
        int panes = Math.Max(2, (int)Math.Round((s1 - s0) / 2.1));
        for (int i = 1; i < panes; i++) { double u = s0 + (s1 - s0) * i / panes; Box(Petrol, u - 0.08, 1.55, w - 0.1, u + 0.08, head, w + 0.06, "dt"); }
        Box(Petrol, s0, head - 1.2, w - 0.1, s1, head - 1.06, w + 0.06, "lr");
        // the room
        Picture("WindowLit_C", V(s0 - 0.3, 1.35, back), V(s1 + 0.3, 1.35, back), V(s1 + 0.3, head, back), V(s0 - 0.3, head, back));
        Face(Wood, V(s0, 1.4, w), V(s1, 1.4, w), V(s1, 1.4, back), V(s0, 1.4, back));
        Face(Wood, V(s0, 1.4, w), V(s0, 1.4, back), V(s0, head, back), V(s0, head, w)); Face(Wood, V(s1, 1.4, back), V(s1, 1.4, w), V(s1, head, w), V(s1, head, back));
        Face(Wood, V(s0, head, back), V(s1, head, back), V(s1, head, w), V(s0, head, w));
        for (int row = 0; row < 3; row++)
        {
            double v = 1.45 + row * 1.35, deep = row == 0 ? 1.5 : 0.65;
            Small = true; if (row > 0) Box("WoodLight", s0, v - 0.1, back, s1, v, back + deep, "b");
            Goods(goods, s0 + 0.15, s1 - 0.15, v, back + 0.1, back + deep, row); Small = false;
        }
        Lantern((s0 + s1) / 2, head, w - 0.9, 0.25, 0.55);
        // the door
        double r = w - 0.45;
        Box(Petrol, d0, 0.1, r - 0.12, d0 + door, 7.0 < head ? 7.0 : head, r, "bd");
        Picture("WindowLit_A", V(d0 + 0.45, 2.7, r + 0.02), V(d0 + door - 0.45, 2.7, r + 0.02), V(d0 + door - 0.45, 6.4, r + 0.02), V(d0 + 0.45, 6.4, r + 0.02));
        Box(Petrol, d0 + door / 2 - 0.07, 2.7, r, d0 + door / 2 + 0.07, 6.4, r + 0.08, "bdt"); Box(Petrol, d0 + 0.5, 0.6, r, d0 + door - 0.5, 2.2, r + 0.08, "b");
        Ball(Brass, d0 + (doorLeft ? door - 0.3 : 0.3), 3.0, r + 0.14, 0.12, 0.12, 0.12, 6, 4);
        if (head > 7.05) Picture("WindowLit_B", V(d0, 7.0, r), V(d0 + door, 7.0, r), V(d0 + door, head, r), V(d0, head, r));
        Face(Stone, V(d0, 0.1, w + 0.5), V(d0 + door, 0.1, w + 0.5), V(d0 + door, 0.1, r), V(d0, 0.1, r)); Face(Stone, V(d0, 0, w + 0.5), V(d0 + door, 0, w + 0.5), V(d0 + door, 0.1, w + 0.5), V(d0, 0.1, w + 0.5));
        Face(Petrol, V(d0, 0.1, w), V(d0, 0.1, r), V(d0, head, r), V(d0, head, w)); Face(Petrol, V(d0 + door, 0.1, r), V(d0 + door, 0.1, w), V(d0 + door, head, w), V(d0 + door, head, r));
    }

    static readonly string[] Jars = { "#b5673a", "#1f5f63", "#c79a4b", "#8c4a34", "#e9d9b6", "#6f8f5a" };
    static readonly string[] Breads = { "#c98a48", "#b57236", "#dca760", "#a8612c" };
    static readonly string[] Fruits = { "#c4392c", "#e58a2c", "#d9b93a", "#7fa04a", "#b8322a" };
    static readonly string[] Blooms = { "#f3ead6", "#e58a5a", "#d9567a", "#f0c35a", "#c9a4d8" };

    void Goods(string kind, double u0, double u1, double v, double w0, double w1, int row)
    {
        double c = (w0 + w1) / 2;
        for (double u = u0 + 0.25; u < u1 - 0.2; u += Between(0.5, 0.95))
        {
            double s = Between(0.18, 0.3);
            if (kind == "bread") { Colour(Breads[Pick(4)]); Ball(Paint, u, v + s * 0.6, c, s * 1.5, s * 0.75, s, 6, 4); }
            else if (kind == "fruit") { Colour(Fruits[Pick(5)]); if (row == 0) for (int i = 0; i < 3; i++) Ball(Paint, u + i * 0.22 - 0.2, v + 0.2, w1 - 0.25 - i * 0.3, 0.2, 0.2, 0.2, 5, 3); else Box(Paint, u - s, v, c - s, u + s, v + s * 2, c + s, "bd"); }
            else if (kind == "flowers") { Bush(u, v, c, 0.45, Blooms[Pick(5)]); u += 0.35; }
            else if (kind == "clocks") { Clock(u + 0.1, v + 0.45, w0 + 0.15, 0.4, Between(0, 12), 0.1); u += 0.45; }
            else if (Pick(3) == 0) { Colour("#9a6a40"); Box(Paint, u - s, v, c - s, u + s, v + s * Between(1.4, 2.4), c + s, "bd"); }
            else { Colour(Jars[Pick(6)]); Tube(Paint, V(u, v, c), V(u, v + s * 2.6, c), s * 0.75, s * 0.6, 7, true); }
        }
    }

    // A clock face that looks out of the facade. hour: 0..12.
    public void Clock(double u, double v, double w, double r, double hour, double depth)
    {
        Tube(Copper, V(u, v, w), V(u, v, w + depth), r * 1.16, r * 1.16, r > 1 ? 24 : 12, false);
        Ring(Brass, u, v, r * 0.97, r * 1.16, w, w + depth + 0.06 * r, 0, 360, r > 1 ? 24 : 12, 1);
        Colour("#efe3c8"); Disc(Paint, u, v, w + depth, r, r > 1 ? 24 : 12);
        if (r < 0.6) { Hand(u, v, w + depth + 0.02, r * 0.55, hour / 12, 0.05); Hand(u, v, w + depth + 0.02, r * 0.8, hour % 1, 0.035); return; }
        Colour("#2a2723");
        for (int i = 0; i < 12; i++)
        {
            double g = i * Math.PI / 6, inner = r * (i % 3 == 0 ? 0.7 : 0.78), outer = r * 0.9, x = Math.Sin(g), y = Math.Cos(g), t = r * (i % 3 == 0 ? 0.045 : 0.025);
            Face(Paint, V(u + x * inner - y * t, v + y * inner + x * t, w + depth + 0.02), V(u + x * inner + y * t, v + y * inner - x * t, w + depth + 0.02), V(u + x * outer + y * t, v + y * outer - x * t, w + depth + 0.02), V(u + x * outer - y * t, v + y * outer + x * t, w + depth + 0.02));
        }
        Hand(u, v, w + depth + 0.04, r * 0.52, hour / 12, r * 0.05); Hand(u, v, w + depth + 0.05, r * 0.78, hour % 1, r * 0.035);
        Ball(Brass, u, v, w + depth + 0.03, r * 0.08, r * 0.08, r * 0.05, 8, 4);
    }

    void Hand(double u, double v, double w, double length, double turn, double half)
    {
        double g = turn * 2 * Math.PI, x = Math.Sin(g), y = Math.Cos(g);
        Colour("#2a2723");
        Face(Paint, V(u - x * length * 0.15 - y * half, v - y * length * 0.15 + x * half, w), V(u - x * length * 0.15 + y * half, v - y * length * 0.15 - x * half, w), V(u + x * length, v + y * length, w));
    }

    // Petrol cloth on a brass rod, with the couriers' ring and wings in cream.
    public void Banner(double u, double v, double w, double wide, double tall)
    {
        double h = wide / 2;
        Tube(Brass, V(u - h - 0.25, v, w), V(u + h + 0.25, v, w), 0.08, 0.08, 6, true);
        Ball(Brass, u - h - 0.3, v, w, 0.15, 0.15, 0.15, 6, 4); Ball(Brass, u + h + 0.3, v, w, 0.15, 0.15, 0.15, 6, 4);
        Colour("#1f5f63");
        Face(Paint, V(u - h, v - tall, w), V(u, v - tall - h * 0.7, w), V(u + h, v - tall, w), V(u + h, v, w), V(u - h, v, w));
        Face(Paint, V(u + h, v, w - 0.03), V(u + h, v - tall, w - 0.03), V(u, v - tall - h * 0.7, w - 0.03), V(u - h, v - tall, w - 0.03), V(u - h, v, w - 0.03));
        double c = v - tall * 0.5, r = wide * 0.15;
        Ring(Brass, u, c, r * 0.6, r, w, w + 0.03, 0, 360, 12, 1);
        Colour("#e9d9b6");
        for (int side = -1; side <= 1; side += 2)
            for (int k = 0; k < 3; k++)
            {
                double y = c + r * (0.55 - k * 0.5), x0 = u + side * r * 1.15, x1 = u + side * (r * 1.15 + h * (0.5 - k * 0.12));
                double[] a = V(x0, y, w + 0.02), b = V(x1, y + r * 0.4, w + 0.02), d = V(x0, y + r * 0.34, w + 0.02);
                if (side > 0) Face(Paint, a, b, d); else Face(Paint, a, d, b);
            }
    }

    public void Pipe(double u, double v0, double v1, double w, double r)
    {
        Tube(Copper, V(u, v0, w), V(u, v1, w), r, r, 8, false);
        for (double v = v0 + 1.5; v < v1; v += 5.5) { Tube(Copper, V(u, v, w), V(u, v + 0.35, w), r * 1.35, r * 1.35, 8, true); Box(Iron, u - r * 0.5, v + 0.05, w - 0.6, u + r * 0.5, v + 0.3, w, "fb"); }
    }

    // Stepped stone moulding with little brackets under it.
    public void Cornice(double u0, double u1, double v, double w, double size, bool brackets)
    {
        Box(Stone, u0, v, w - 0.1, u1, v + size * 0.45, w + size * 0.35, "b");
        Box(Stone, u0, v + size * 0.45, w - 0.1, u1, v + size, w + size * 0.8, "b");
        if (!brackets) return;
        int n = (int)Math.Round((u1 - u0) / 1.3);
        for (int i = 0; i < n; i++) { double u = u0 + (u1 - u0) * (i + 0.5) / n; Box(Stone, u - 0.2, v - size * 0.45, w, u + 0.2, v, w + size * 0.55, "bt"); }
    }

    public void Quoins(double u, double v0, double v1, double w, int side)
    {
        bool wide = true;
        for (double v = v0; v < v1 - 0.6; v += 1.3) { double l = wide ? 1.5 : 1.0; Box(Stone, side > 0 ? u : u - l, v, w, side > 0 ? u + l : u, v + 1.18, w + 0.16, "b"); wide = !wide; }
    }

    // Sloped roof behind the cornice, with lit dormers.
    public void Mansard(double u0, double u1, double v, double w, double tall, double lean, double deep, int dormers)
    {
        double t = v + tall, f = w - lean, b = w - deep;
        Face("RoofMetal", V(u0, v, w), V(u1, v, w), V(u1 - lean * 0.5, t, f), V(u0 + lean * 0.5, t, f));
        Face("RoofMetal", V(u1, v, w), V(u1, v, b), V(u1 - lean * 0.5, t, b), V(u1 - lean * 0.5, t, f)); Face("RoofMetal", V(u0, v, b), V(u0, v, w), V(u0 + lean * 0.5, t, f), V(u0 + lean * 0.5, t, b));
        Face("RoofMetal", V(u0 + lean * 0.5, t, f), V(u1 - lean * 0.5, t, f), V(u1 - lean * 0.5, t, b), V(u0 + lean * 0.5, t, b));
        Box(Copper, u0 + lean * 0.5, t - 0.1, f - 0.15, u1 - lean * 0.5, t + 0.2, f + 0.15);
        for (int i = 0; i < dormers; i++)
        {
            double c = u0 + (u1 - u0) * (i + 0.5) / dormers, h = 1.15, top = v + tall * 0.62, front = w - 0.25;
            Picture(Lit[Pick(4)], V(c - h, v + 0.5, front), V(c + h, v + 0.5, front), V(c + h, top, front), V(c - h, top, front));
            Box(Stone, c - h - 0.3, v + 0.2, front - 0.3, c - h, top, front + 0.15, "bd"); Box(Stone, c + h, v + 0.2, front - 0.3, c + h + 0.3, top, front + 0.15, "bd"); Box(Petrol, c - 0.06, v + 0.5, front, c + 0.06, top, front + 0.1, "bdt");
            Face(Stone, V(c - h - 0.5, top, front + 0.2), V(c + h + 0.5, top, front + 0.2), V(c, top + 1.2, front + 0.2));
            Face("RoofMetal", V(c + h + 0.5, top, front + 0.2), V(c + h + 0.5, top, front - lean), V(c, top + 1.2, front - lean), V(c, top + 1.2, front + 0.2)); Face("RoofMetal", V(c - h - 0.5, top, front - lean), V(c - h - 0.5, top, front + 0.2), V(c, top + 1.2, front + 0.2), V(c, top + 1.2, front - lean));
            Face(Stone, V(c + h + 0.3, v, front), V(c + h + 0.3, v, front - lean), V(c + h + 0.3, top, front - lean), V(c + h + 0.3, top, front)); Face(Stone, V(c - h - 0.3, v, front - lean), V(c - h - 0.3, v, front), V(c - h - 0.3, top, front), V(c - h - 0.3, top, front - lean));
        }
    }

    public void Chimney(double u, double v, double w, double tall)
    {
        Box("BrickRed", u - 0.9, v, w - 0.7, u + 0.9, v + tall, w + 0.7, "dt"); Box(Stone, u - 1.05, v + tall, w - 0.85, u + 1.05, v + tall + 0.35, w + 0.85);
        for (int i = -1; i <= 1; i += 2) Tube(Copper, V(u + i * 0.4, v + tall + 0.35, w), V(u + i * 0.4, v + tall + 1.3, w), 0.26, 0.2, 7, false);
    }
}

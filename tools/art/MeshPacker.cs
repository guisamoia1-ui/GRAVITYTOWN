// MeshPacker: draws in one call what differs only in colour. Teal enamel, iron, copper and brass share the grain of one
// texture and get their colours from the vertices; lit windows and lamps share one sheet. The town looks the same and a
// phone has about a third fewer meshes to draw (GT-004-U). C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class MeshPacker
{
    public const int TriangleLimit = 19000, VertexLimit = 58000; // an EditableMesh takes 20,000 and 60,000

    // --- colours ----------------------------------------------------------------------------------------------------

    static byte[] Pixels(byte[] file, int width, int height)
    {
        using (MemoryStream stream = new MemoryStream(file))
        using (Bitmap source = new Bitmap(stream))
        using (Bitmap target = new Bitmap(width, height, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(target))
            using (ImageAttributes wrap = new ImageAttributes())
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = PixelOffsetMode.HighQuality; g.CompositingMode = CompositingMode.SourceCopy;
                wrap.SetWrapMode(WrapMode.Tile);
                g.DrawImage(source, new Rectangle(0, 0, width, height), 0, 0, source.Width, source.Height, GraphicsUnit.Pixel, wrap);
            }
            return Read(target);
        }
    }

    static byte[] Read(Bitmap image)
    {
        BitmapData bits = image.LockBits(new Rectangle(0, 0, image.Width, image.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        byte[] result = new byte[image.Width * image.Height * 4]; Marshal.Copy(bits.Scan0, result, 0, result.Length); image.UnlockBits(bits);
        return result;
    }

    static byte[] ToFile(byte[] bgra, int width, int height)
    {
        using (Bitmap image = new Bitmap(width, height, PixelFormat.Format32bppArgb))
        using (MemoryStream stream = new MemoryStream())
        {
            BitmapData bits = image.LockBits(new Rectangle(0, 0, width, height), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); Marshal.Copy(bgra, 0, bits.Scan0, bgra.Length); image.UnlockBits(bits);
            image.Save(stream, ImageFormat.Png);
            return stream.ToArray();
        }
    }

    // The middle colour of a texture: red, green, blue.
    public static double[] Average(byte[] file)
    {
        byte[] px = Pixels(file, 64, 64); double[] sum = new double[3];
        for (int i = 0; i < px.Length; i += 4) for (int a = 0; a < 3; a++) sum[a] += px[i + 2 - a];
        for (int a = 0; a < 3; a++) sum[a] /= px.Length / 4;
        return sum;
    }

    // The grain of a texture without its colour. `level` (0..1) is its middle grey; the vertices bring the colour back.
    public static byte[] Grain(byte[] file, int size, double level)
    {
        byte[] px = Pixels(file, size, size); double mean = 0;
        for (int i = 0; i < px.Length; i += 4) mean += Light(px, i);
        mean /= px.Length / 4;
        for (int i = 0; i < px.Length; i += 4)
        {
            byte grey = (byte)Math.Max(0, Math.Min(255, Math.Round(255 * level * Light(px, i) / mean)));
            px[i] = px[i + 1] = px[i + 2] = grey; px[i + 3] = 255;
        }
        return ToFile(px, size, size);
    }

    static double Light(byte[] px, int i) { return px[i + 2] * 0.3 + px[i + 1] * 0.59 + px[i] * 0.11; }

    // The grey level that lets the brightest of these colours fit into a vertex.
    public static double Level(double[][] colours) { double most = 0; foreach (double[] c in colours) foreach (double v in c) most = Math.Max(most, v); return Math.Min(1, most / 255 + 0.02); }

    public static byte[] Tint(double[] colour, double level)
    {
        byte[] result = { 255, 255, 255, 255 };
        for (int a = 0; a < 3; a++) result[a] = (byte)Math.Max(0, Math.Min(255, Math.Round(colour[a] / level)));
        return result;
    }

    // Up to three pictures and a white corner on one sheet.
    public static byte[] Sheet(byte[][] files, int size)
    {
        byte[] sheet = new byte[size * size * 4]; int half = size / 2;
        for (int i = 0; i < sheet.Length; i++) sheet[i] = 255;
        for (int n = 0; n < files.Length; n++)
        {
            byte[] px = Pixels(files[n], half, half);
            for (int y = 0; y < half; y++) Array.Copy(px, y * half * 4, sheet, ((y + n / 2 * half) * size + n % 2 * half) * 4, half * 4);
        }
        return ToFile(sheet, size, size);
    }

    // --- meshes -----------------------------------------------------------------------------------------------------

    static GltfMesh Family(CityKit kit, string family)
    {
        GltfMesh mesh; if (!kit.Meshes.TryGetValue(family, out mesh)) { mesh = new GltfMesh(); kit.Meshes[family] = mesh; }
        mesh.HasColor = true; return mesh;
    }

    // Moves a material's mesh into its family. cell -1: tiling texture. 0..2: a picture of the sheet. 3: its white corner.
    public static void Join(CityKit kit, string material, string family, byte[] tint, int cell)
    {
        GltfMesh from; if (!kit.Meshes.TryGetValue(material, out from)) return;
        kit.Meshes.Remove(material);
        GltfMesh into = Family(kit, family); int first = into.Positions.Count;
        for (int i = 0; i < from.Positions.Count; i++)
        {
            byte[] own = from.HasColor ? from.Colors[i] : null; // the shade that a model brings with it
            into.Positions.Add(from.Positions[i]); into.Normals.Add(from.Normals[i]); into.Colors.Add(own == null ? tint : new byte[] { (byte)(tint[0] * own[0] / 255), (byte)(tint[1] * own[1] / 255), (byte)(tint[2] * own[2] / 255), 255 });
            float[] uv = from.Uvs[i];
            if (cell == 3) uv = new float[] { 0.75f, 0.75f };
            else if (cell >= 0) uv = new float[] { uv[0] / 2 + cell % 2 * 0.5f, uv[1] / 2 + cell / 2 * 0.5f };
            into.Uvs.Add(uv);
        }
        foreach (int[] t in from.Triangles) into.Triangles.Add(new int[] { t[0] + first, t[1] + first, t[2] + first });
    }

    // Cuts a mesh by the part of the block in which each triangle stands, so that a client can leave out what is far away.
    public static void Regions(CityKit kit, string name)
    {
        GltfMesh mesh; if (!kit.Meshes.TryGetValue(name, out mesh)) return;
        kit.Meshes.Remove(name);
        GltfMesh[] pieces = new GltfMesh[6];
        foreach (int[] t in mesh.Triangles)
        {
            double x = Middle(mesh, t, 0), z = Middle(mesh, t, 2); int cell = (x < -50 ? 0 : 3) + (z < -24.3 ? 0 : z < 26 ? 1 : 2);
            if (pieces[cell] == null) pieces[cell] = Copy(mesh); pieces[cell].Triangles.Add(t);
        }
        string[] places = { "NorthWest", "West", "SouthWest", "North", "Street", "South" };
        for (int i = 0; i < 6; i++) if (pieces[i] != null) kit.Meshes[name + places[i]] = pieces[i];
    }

    // Cuts what is over the limits in two, across its longest side, until every piece fits.
    public static void Split(CityKit kit)
    {
        foreach (string name in new List<string>(kit.Meshes.Keys))
        {
            List<GltfMesh> pieces = new List<GltfMesh>(); Cut(kit.Meshes[name], pieces);
            if (pieces.Count == 1) continue;
            kit.Meshes.Remove(name);
            for (int i = 0; i < pieces.Count; i++) kit.Meshes[name + (i + 1)] = pieces[i];
        }
    }

    static double Middle(GltfMesh mesh, int[] t, int axis) { return (mesh.Positions[t[0]][axis] + mesh.Positions[t[1]][axis] + mesh.Positions[t[2]][axis]) / 3.0; }

    static void Cut(GltfMesh mesh, List<GltfMesh> pieces)
    {
        HashSet<int> used = new HashSet<int>(); foreach (int[] t in mesh.Triangles) foreach (int v in t) used.Add(v);
        if (mesh.Triangles.Count <= TriangleLimit && used.Count <= VertexLimit) { pieces.Add(mesh); return; }
        int axis = 0; double widest = 0;
        for (int a = 0; a < 3; a++)
        {
            double low = double.MaxValue, high = double.MinValue; foreach (int v in used) { low = Math.Min(low, mesh.Positions[v][a]); high = Math.Max(high, mesh.Positions[v][a]); }
            if (high - low > widest) { widest = high - low; axis = a; }
        }
        List<double> middles = new List<double>(); foreach (int[] t in mesh.Triangles) middles.Add(Middle(mesh, t, axis)); middles.Sort();
        double at = middles[middles.Count / 2];
        GltfMesh[] halves = { Copy(mesh), Copy(mesh) };
        foreach (int[] t in mesh.Triangles) halves[Middle(mesh, t, axis) < at ? 0 : 1].Triangles.Add(t);
        if (halves[0].Triangles.Count == 0 || halves[1].Triangles.Count == 0) throw new InvalidDataException("a mesh that cannot be cut");
        Cut(halves[0], pieces); Cut(halves[1], pieces);
    }

    static GltfMesh Copy(GltfMesh mesh)
    {
        GltfMesh result = new GltfMesh(); // the same vertices; ToBlob keeps only those in use
        result.Positions = mesh.Positions; result.Normals = mesh.Normals; result.Uvs = mesh.Uvs; result.Colors = mesh.Colors; result.HasColor = mesh.HasColor; result.HasAlpha = mesh.HasAlpha;
        return result;
    }

    // Lets the feet of far things sink into the haze: from `top` down to `low` the colours turn into `hex`.
    public static void Haze(GltfMesh mesh, string hex, double top, double low, double most)
    {
        for (int i = 0; i < mesh.Positions.Count; i++)
        {
            double t = Math.Max(0, Math.Min(1, (top - mesh.Positions[i][1]) / (top - low))) * most; if (t <= 0) continue;
            byte[] c = (byte[])mesh.Colors[i].Clone();
            for (int a = 0; a < 3; a++) c[a] = (byte)Math.Round(c[a] + (Convert.ToByte(hex.Substring(1 + a * 2, 2), 16) - c[a]) * t);
            mesh.Colors[i] = c;
        }
    }
}

// GltfArt: turns the original .glb files into compact mesh and texture blobs that a place file can carry.
// Read-only on the sources. No package needed: .NET Framework 4.x that ships with Windows (C# 5 syntax).
//
// Mesh blob (little endian):  "GTM2", u16 vertexCount, u16 triangleCount, f32x3 center, f32x3 size,
//   f32x2 uvMin, f32x2 uvSize, u8 colours (0 none, 1 palette, 2 one for each vertex), u8 pad, u16 paletteCount,
//   vertexCount x { u16x3 position inside the box, u8x2 normal folded onto an octahedron, u16x2 uv },
//   [paletteCount x u8x3 colour, vertexCount x u8 which one] or [vertexCount x u8x3 colour],
//   3 x triangleCount corners. Vertices are stored in the order of their first use, so a corner says how far back its vertex
//   is from the next new one: 0 is that new one, 1 to 254 in one byte, 255 and then a u16 for anything further back.
//   GTM1 (up to build S) spent 6 bytes on a normal, 4 on a colour and 2 on a corner: the same meshes were a third larger.
// Texture blob: "GTT1", u16 width, u16 height, then BC1 blocks (8 bytes per 4x4 pixels, no alpha).
using System;
using System.Collections;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Web.Script.Serialization;

public class GltfMesh
{
    public List<float[]> Positions = new List<float[]>();
    public List<float[]> Normals = new List<float[]>();
    public List<float[]> Uvs = new List<float[]>();
    public List<byte[]> Colors = new List<byte[]>();
    public List<int[]> Triangles = new List<int[]>();
    public bool HasColor, HasAlpha; // HasAlpha: the fourth byte of the colours counts
    public double[] Center = new double[3];
    public double[] Size = new double[3];

    // Removes triangles by where their centre is. keep = null keeps everything; each box is {minX,minY,minZ,maxX,maxY,maxZ}.
    public void Filter(double[] keep, double[][] drop)
    {
        List<int[]> kept = new List<int[]>();
        foreach (int[] t in Triangles)
        {
            double[] c = new double[3];
            for (int a = 0; a < 3; a++) c[a] = (Positions[t[0]][a] + Positions[t[1]][a] + Positions[t[2]][a]) / 3.0;
            bool ok = keep == null || Inside(c, keep);
            if (ok && drop != null) foreach (double[] box in drop) if (Inside(c, box)) { ok = false; break; }
            if (ok) kept.Add(t);
        }
        Triangles = kept;
    }

    static bool Inside(double[] c, double[] b)
    {
        for (int a = 0; a < 3; a++) if (c[a] < b[a] || c[a] > b[a + 3]) return false;
        return true;
    }

    public byte[] ToBlob()
    {
        // Only the vertices still in use, in first-use order, so the output is the same on every run.
        Dictionary<int, int> map = new Dictionary<int, int>();
        List<int> used = new List<int>();
        foreach (int[] t in Triangles) foreach (int v in t) if (!map.ContainsKey(v)) { map[v] = used.Count; used.Add(v); }
        if (used.Count == 0) throw new InvalidDataException("empty mesh");
        if (used.Count > 60000 || Triangles.Count > 20000) throw new InvalidDataException("mesh over the EditableMesh limits");

        float[] min = { float.MaxValue, float.MaxValue, float.MaxValue }, max = { float.MinValue, float.MinValue, float.MinValue };
        float[] uvMin = { float.MaxValue, float.MaxValue }, uvMax = { float.MinValue, float.MinValue };
        foreach (int v in used)
        {
            for (int a = 0; a < 3; a++) { min[a] = Math.Min(min[a], Positions[v][a]); max[a] = Math.Max(max[a], Positions[v][a]); }
            for (int a = 0; a < 2; a++) { uvMin[a] = Math.Min(uvMin[a], Uvs[v][a]); uvMax[a] = Math.Max(uvMax[a], Uvs[v][a]); }
        }
        MemoryStream stream = new MemoryStream();
        BinaryWriter w = new BinaryWriter(stream);
        w.Write(Encoding.ASCII.GetBytes("GTM2"));
        w.Write((ushort)used.Count);
        w.Write((ushort)Triangles.Count);
        for (int a = 0; a < 3; a++) { Center[a] = (min[a] + max[a]) / 2.0; w.Write((float)Center[a]); }
        for (int a = 0; a < 3; a++) { Size[a] = max[a] - min[a]; w.Write((float)Size[a]); }
        for (int a = 0; a < 2; a++) w.Write(uvMin[a]);
        for (int a = 0; a < 2; a++) w.Write(uvMax[a] - uvMin[a]);
        Dictionary<int, int> palette = new Dictionary<int, int>(); List<byte[]> paints = new List<byte[]>();
        if (HasColor && HasAlpha) for (int step = 4; step <= 64; step *= 2) { HashSet<int> shades = new HashSet<int>(); foreach (int v in used) { byte[] c = Colors[v]; shades.Add(c[0] | c[1] << 8 | c[2] << 16 | c[3] << 24); } if (shades.Count <= 256) break; foreach (int v in used) { byte[] c = Colors[v]; for (int a = 0; a < 4; a++) c[a] = (byte)Math.Min(255, (c[a] + step / 2) / step * step); if (c[3] > 255 - step) c[3] = 255; } } // a see-through mesh has room for a palette only
        if (HasColor) foreach (int v in used) { byte[] c = Colors[v]; int key = c[0] | c[1] << 8 | c[2] << 16 | (HasAlpha ? c[3] << 24 : 0); if (!palette.ContainsKey(key)) { palette[key] = paints.Count; paints.Add(c); } }
        bool few = paints.Count <= 256; if (HasAlpha && !few) throw new InvalidDataException("too many shades in a see-through mesh");
        w.Write((byte)(!HasColor ? 0 : HasAlpha ? 3 : few ? 1 : 2)); w.Write((byte)0); w.Write((ushort)(few ? paints.Count : 0));
        foreach (int v in used)
        {
            for (int a = 0; a < 3; a++) w.Write(Quantize(Positions[v][a], min[a], max[a]));
            w.Write(Fold(Normals[v]));
            for (int a = 0; a < 2; a++) w.Write(Quantize(Uvs[v][a], uvMin[a], uvMax[a]));
        }
        if (HasColor && few)
        {
            foreach (byte[] c in paints) w.Write(c, 0, HasAlpha ? 4 : 3);
            foreach (int v in used) { byte[] c = Colors[v]; w.Write((byte)palette[c[0] | c[1] << 8 | c[2] << 16 | (HasAlpha ? c[3] << 24 : 0)]); }
        }
        else if (HasColor) foreach (int v in used) w.Write(Colors[v], 0, 3);
        int next = 0;
        foreach (int[] t in Triangles) foreach (int v in t)
        {
            int back = next - map[v]; if (back == 0) next++;
            if (back < 255) w.Write((byte)back); else { w.Write((byte)255); w.Write((ushort)back); }
        }
        w.Flush();
        return stream.ToArray();
    }

    // A direction on the eight faces of an octahedron, unfolded into a square: exact on the axes, within a degree elsewhere.
    static byte[] Fold(float[] n)
    {
        double sum = Math.Abs(n[0]) + Math.Abs(n[1]) + Math.Abs(n[2]); if (sum < 1e-9) return new byte[] { 127, 127 };
        double x = n[0] / sum, y = n[1] / sum;
        if (n[2] < 0) { double fx = (1 - Math.Abs(y)) * (x < 0 ? -1 : 1), fy = (1 - Math.Abs(x)) * (y < 0 ? -1 : 1); x = fx; y = fy; }
        return new byte[] { (byte)(Math.Round(x * 127) + 127), (byte)(Math.Round(y * 127) + 127) };
    }

    static ushort Quantize(float value, float min, float max)
    {
        if (max <= min) return 0;
        return (ushort)Math.Round((value - min) / (double)(max - min) * 65535.0);
    }
}

public class GltfFile
{
    readonly byte[] data;
    readonly int binStart;
    readonly Dictionary<string, object> json;

    // The \\?\ prefix lets Windows open paths longer than 260 characters.
    public static byte[] ReadFile(string path) { return File.ReadAllBytes(@"\\?\" + path); }

    public GltfFile(string path)
    {
        data = ReadFile(path);
        if (Encoding.ASCII.GetString(data, 0, 4) != "glTF") throw new InvalidDataException(path + " is not a .glb");
        int length = BitConverter.ToInt32(data, 12);
        JavaScriptSerializer serializer = new JavaScriptSerializer();
        serializer.MaxJsonLength = int.MaxValue;
        json = (Dictionary<string, object>)serializer.DeserializeObject(Encoding.UTF8.GetString(data, 20, length));
        binStart = 20 + length + 8;
    }

    static int Int(Dictionary<string, object> o, string key, int fallback) { object v; return o.TryGetValue(key, out v) ? Convert.ToInt32(v) : fallback; }
    Dictionary<string, object> Item(string list, int index) { return (Dictionary<string, object>)((object[])json[list])[index]; }

    float[] Floats(int accessorIndex, int width)
    {
        Dictionary<string, object> accessor = Item("accessors", accessorIndex);
        if (Int(accessor, "componentType", 0) != 5126) throw new NotSupportedException("only float attributes");
        Dictionary<string, object> view = Item("bufferViews", Int(accessor, "bufferView", -1));
        int stride = Int(view, "byteStride", width * 4), count = Int(accessor, "count", 0);
        int start = binStart + Int(view, "byteOffset", 0) + Int(accessor, "byteOffset", 0);
        float[] result = new float[count * width];
        for (int i = 0; i < count; i++) for (int a = 0; a < width; a++) result[i * width + a] = BitConverter.ToSingle(data, start + i * stride + a * 4);
        return result;
    }

    int[] Indices(int accessorIndex)
    {
        Dictionary<string, object> accessor = Item("accessors", accessorIndex);
        Dictionary<string, object> view = Item("bufferViews", Int(accessor, "bufferView", -1));
        int type = Int(accessor, "componentType", 0), count = Int(accessor, "count", 0);
        int start = binStart + Int(view, "byteOffset", 0) + Int(accessor, "byteOffset", 0);
        int[] result = new int[count];
        for (int i = 0; i < count; i++)
            result[i] = type == 5123 ? BitConverter.ToUInt16(data, start + i * 2) : type == 5125 ? (int)BitConverter.ToUInt32(data, start + i * 4) : data[start + i];
        return result;
    }

    // Adds one node's triangles, in asset space. origin is taken away from the result (to give a part its own pivot).
    public void AddNode(GltfMesh mesh, string nodeName, double[] origin, byte[] color)
    {
        object[] nodes = (object[])json["nodes"];
        foreach (object entry in nodes)
        {
            Dictionary<string, object> node = (Dictionary<string, object>)entry;
            if ((string)node["name"] != nodeName) continue;
            if (node.ContainsKey("rotation") || node.ContainsKey("scale") || node.ContainsKey("matrix")) throw new NotSupportedException(nodeName + ": only translated nodes");
            double[] move = { 0, 0, 0 };
            if (node.ContainsKey("translation")) { object[] t = (object[])node["translation"]; for (int a = 0; a < 3; a++) move[a] = Convert.ToDouble(t[a]); }
            for (int a = 0; a < 3; a++) move[a] -= origin[a];
            Dictionary<string, object> source = Item("meshes", Int(node, "mesh", -1));
            foreach (object p in (object[])source["primitives"])
            {
                Dictionary<string, object> primitive = (Dictionary<string, object>)p;
                Dictionary<string, object> attributes = (Dictionary<string, object>)primitive["attributes"];
                float[] position = Floats(Convert.ToInt32(attributes["POSITION"]), 3), normal = Floats(Convert.ToInt32(attributes["NORMAL"]), 3);
                float[] uv = attributes.ContainsKey("TEXCOORD_0") ? Floats(Convert.ToInt32(attributes["TEXCOORD_0"]), 2) : new float[position.Length / 3 * 2];
                int first = mesh.Positions.Count;
                for (int i = 0; i < position.Length / 3; i++)
                {
                    mesh.Positions.Add(new float[] { (float)(position[i * 3] + move[0]), (float)(position[i * 3 + 1] + move[1]), (float)(position[i * 3 + 2] + move[2]) });
                    mesh.Normals.Add(new float[] { normal[i * 3], normal[i * 3 + 1], normal[i * 3 + 2] });
                    mesh.Uvs.Add(new float[] { uv[i * 2], uv[i * 2 + 1] });
                    mesh.Colors.Add(color ?? new byte[] { 255, 255, 255, 255 });
                }
                if (color != null) mesh.HasColor = true;
                int[] index = Indices(Int(primitive, "indices", -1));
                for (int i = 0; i + 2 < index.Length; i += 3) mesh.Triangles.Add(new int[] { first + index[i], first + index[i + 1], first + index[i + 2] });
            }
            return;
        }
        throw new InvalidDataException("no node named " + nodeName);
    }

    // Where the node sits in the asset, for parts that should be placed by their own centre.
    public double[] Translation(string nodeName)
    {
        foreach (object entry in (object[])json["nodes"])
        {
            Dictionary<string, object> node = (Dictionary<string, object>)entry;
            if ((string)node["name"] != nodeName) continue;
            double[] result = { 0, 0, 0 };
            if (node.ContainsKey("translation")) { object[] t = (object[])node["translation"]; for (int a = 0; a < 3; a++) result[a] = Convert.ToDouble(t[a]); }
            return result;
        }
        throw new InvalidDataException("no node named " + nodeName);
    }

    public byte[] Image(string suffix)
    {
        foreach (object entry in (object[])json["images"])
        {
            Dictionary<string, object> image = (Dictionary<string, object>)entry;
            if (!((string)image["name"]).EndsWith(suffix)) continue;
            Dictionary<string, object> view = Item("bufferViews", Int(image, "bufferView", -1));
            byte[] bytes = new byte[Int(view, "byteLength", 0)];
            Array.Copy(data, binStart + Int(view, "byteOffset", 0), bytes, 0, bytes.Length);
            return bytes;
        }
        throw new InvalidDataException("no image ending in " + suffix);
    }
}

public static class Bc1
{
    public static byte[] Encode(byte[] imageFile, int size)
    {
        int width, height;
        byte[] bgra = Load(imageFile, size, out width, out height);
        MemoryStream stream = new MemoryStream();
        BinaryWriter w = new BinaryWriter(stream);
        w.Write(Encoding.ASCII.GetBytes("GTT1"));
        w.Write((ushort)width);
        w.Write((ushort)height);
        double[][] px = new double[16][];
        for (int by = 0; by < height; by += 4)
            for (int bx = 0; bx < width; bx += 4)
            {
                for (int i = 0; i < 16; i++)
                {
                    int at = ((by + i / 4) * width + bx + i % 4) * 4;
                    px[i] = new double[] { bgra[at + 2], bgra[at + 1], bgra[at] };
                }
                Block(px, w);
            }
        w.Flush();
        return stream.ToArray();
    }

    static byte[] Load(byte[] file, int size, out int width, out int height)
    {
        using (MemoryStream stream = new MemoryStream(file))
        using (Bitmap source = new Bitmap(stream))
        {
            width = Math.Min(size, source.Width); height = Math.Min(size, source.Height);
            using (Bitmap target = new Bitmap(width, height, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(target))
                using (ImageAttributes wrap = new ImageAttributes())
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    g.CompositingMode = CompositingMode.SourceCopy;
                    wrap.SetWrapMode(WrapMode.Tile); // tiling materials keep their seams
                    g.DrawImage(source, new Rectangle(0, 0, width, height), 0, 0, source.Width, source.Height, GraphicsUnit.Pixel, wrap);
                }
                BitmapData bits = target.LockBits(new Rectangle(0, 0, width, height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                byte[] result = new byte[width * height * 4];
                Marshal.Copy(bits.Scan0, result, 0, result.Length);
                target.UnlockBits(bits);
                return result;
            }
        }
    }

    // End points on the main axis of the block's colours, then two least-squares passes.
    static void Block(double[][] px, BinaryWriter w)
    {
        double[] mean = new double[3];
        foreach (double[] p in px) for (int a = 0; a < 3; a++) mean[a] += p[a] / 16;
        double[,] cov = new double[3, 3];
        foreach (double[] p in px) for (int a = 0; a < 3; a++) for (int b = 0; b < 3; b++) cov[a, b] += (p[a] - mean[a]) * (p[b] - mean[b]);
        double[] axis = { 0.577, 0.577, 0.577 };
        for (int k = 0; k < 8; k++)
        {
            double[] n = new double[3];
            for (int a = 0; a < 3; a++) for (int b = 0; b < 3; b++) n[a] += cov[a, b] * axis[b];
            double len = Math.Sqrt(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]);
            if (len < 1e-6) break;
            for (int a = 0; a < 3; a++) axis[a] = n[a] / len;
        }
        double lo = double.MaxValue, hi = double.MinValue;
        foreach (double[] p in px)
        {
            double d = 0;
            for (int a = 0; a < 3; a++) d += (p[a] - mean[a]) * axis[a];
            lo = Math.Min(lo, d); hi = Math.Max(hi, d);
        }
        double[] e0 = new double[3], e1 = new double[3];
        for (int a = 0; a < 3; a++) { e0[a] = mean[a] + axis[a] * hi; e1[a] = mean[a] + axis[a] * lo; }

        ushort best0 = 0, best1 = 0; uint bestBits = 0; double bestError = double.MaxValue;
        for (int pass = 0; pass < 3; pass++)
        {
            ushort c0 = Pack(e0), c1 = Pack(e1);
            if (c0 < c1) { ushort t = c0; c0 = c1; c1 = t; }
            double[][] palette = Palette(c0, c1);
            uint bits = 0; double error = 0;
            double aa = 0, ab = 0, bb = 0; double[] ax = new double[3], bx = new double[3];
            for (int i = 0; i < 16; i++)
            {
                int pick = 0; double pickError = double.MaxValue;
                for (int k = 0; k < (c0 == c1 ? 1 : 4); k++)
                {
                    double d = 0;
                    for (int a = 0; a < 3; a++) d += (px[i][a] - palette[k][a]) * (px[i][a] - palette[k][a]);
                    if (d < pickError) { pickError = d; pick = k; }
                }
                bits |= (uint)pick << (i * 2);
                error += pickError;
                double wa = pick == 0 ? 1 : pick == 1 ? 0 : pick == 2 ? 2 / 3.0 : 1 / 3.0, wb = 1 - wa;
                aa += wa * wa; ab += wa * wb; bb += wb * wb;
                for (int a = 0; a < 3; a++) { ax[a] += wa * px[i][a]; bx[a] += wb * px[i][a]; }
            }
            if (error < bestError) { bestError = error; best0 = c0; best1 = c1; bestBits = bits; }
            double det = aa * bb - ab * ab;
            if (Math.Abs(det) < 1e-6) break;
            for (int a = 0; a < 3; a++) { e0[a] = (ax[a] * bb - bx[a] * ab) / det; e1[a] = (bx[a] * aa - ax[a] * ab) / det; }
        }
        w.Write(best0); w.Write(best1); w.Write(bestBits);
    }

    static ushort Pack(double[] c)
    {
        int r = Clamp(c[0] * 31 / 255, 31), g = Clamp(c[1] * 63 / 255, 63), b = Clamp(c[2] * 31 / 255, 31);
        return (ushort)(r << 11 | g << 5 | b);
    }

    static int Clamp(double v, int max) { return Math.Max(0, Math.Min(max, (int)Math.Round(v))); }

    static double[][] Palette(ushort c0, ushort c1)
    {
        double[] a = Unpack(c0), b = Unpack(c1);
        double[] c = new double[3], d = new double[3];
        for (int i = 0; i < 3; i++) { c[i] = (2 * a[i] + b[i]) / 3; d[i] = (a[i] + 2 * b[i]) / 3; }
        return new double[][] { a, b, c, d };
    }

    static double[] Unpack(ushort v) { return new double[] { (v >> 11) * 255 / 31.0, (v >> 5 & 63) * 255 / 63.0, (v & 31) * 255 / 31.0 }; }
}

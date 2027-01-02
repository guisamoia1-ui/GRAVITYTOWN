// Blend: the models made with Blender (tools/blender, GT-RESET-02) as pieces of the kit. A file assets/gravity-town/models/<Name>.gtb
// is a deflated list of meshes, one for each material of catalog.json, with their contact shadows in the colours of the vertices;
// <Name>.far.gtb is the simple shape for the view from another ward, <Name>.solids.json its collision boxes. A module that has
// such a file is drawn from it and no longer by code. Original models only: every one has its script. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Text;
using System.Web.Script.Serialization;

public static class Blend
{
    public static string Folder = "assets/gravity-town/models"; // build-art.ps1 sets the full path
    static string At(string name) { return Path.Combine(Folder, name + ".gtb"); }
    public static bool Has(string name) { return File.Exists(At(name)); }

    // Pale stone keeps its warmth in the corners (boards 01-MASTER and GI-VIEWS: cream in the sun, soft mauve in the shade): the
    // contact shadows of the models are grey, and here they become lighter and lean to red. What carries a colour stays as it is.
    static readonly HashSet<string> Pale = new HashSet<string> { "WhiteStone", "IvoryStone", "WhiteAshlar", "Ivory", "IvorySand", "IvoryBlush", "Stone", "MarblePaving", "StonePaving", "PlasterCream" };
    static byte[] Shaded(bool pale, byte r, byte g, byte b)
    {
        if (!pale || Math.Max(r, Math.Max(g, b)) - Math.Min(r, Math.Min(g, b)) > 26) return new byte[] { r, g, b, 255 }; double shade = 1 - (r + g) / 510.0, left = 1 - 0.74 * shade;
        return new byte[] { (byte)(255 * Math.Min(1, left + 0.09 * shade)), (byte)(255 * left), (byte)(255 * Math.Min(1, left + 0.02 * shade)), 255 };
    }

    // Adds a model to a kit, in the frame that the kit has now.
    public static void Into(CityKit k, string name)
    {
        byte[] raw; using (FileStream file = File.OpenRead(At(name))) using (DeflateStream open = new DeflateStream(file, CompressionMode.Decompress)) using (MemoryStream all = new MemoryStream()) { open.CopyTo(all); raw = all.ToArray(); }
        if (Encoding.ASCII.GetString(raw, 0, 4) != "GTB1") throw new InvalidDataException(name + " is not a model of the kit"); int at = 8; KitFrame f = k.F; double[] r = f.R, u = f.U, w = f.W;
        for (int n = BitConverter.ToInt32(raw, 4); n > 0; n--)
        {
            int length = raw[at]; string material = Encoding.ASCII.GetString(raw, at + 1, length); bool moved = material == "Leaves"; if (moved) material = CityKit.Leaves; /* made for the first sheet of leaves */ at += 1 + length; int points = BitConverter.ToInt32(raw, at), faces = BitConverter.ToInt32(raw, at + 4); at += 8;
            GltfMesh to; if (!k.Meshes.TryGetValue(material, out to)) { to = new GltfMesh(); k.Meshes[material] = to; } if (!to.HasColor) { to.HasColor = true; while (to.Colors.Count < to.Positions.Count) to.Colors.Add(new byte[] { 255, 255, 255, 255 }); for (int i = 0; i < to.Colors.Count; i++) to.Colors[i] = new byte[] { 255, 255, 255, 255 }; } int first = to.Positions.Count;
            for (int i = 0; i < points; i++, at += 28)
            {
                double[] p = f.Point(new double[] { BitConverter.ToSingle(raw, at), BitConverter.ToSingle(raw, at + 4), BitConverter.ToSingle(raw, at + 8) }); double a = (sbyte)raw[at + 12] / 127.0, b = (sbyte)raw[at + 13] / 127.0, c = (sbyte)raw[at + 14] / 127.0;
                to.Positions.Add(new float[] { (float)p[0], (float)p[1], (float)p[2] }); to.Normals.Add(new float[] { (float)(r[0] * a + u[0] * b + w[0] * c), (float)(r[1] * a + u[1] * b + w[1] * c), (float)(r[2] * a + u[2] * b + w[2] * c) });
                to.Uvs.Add(moved ? CityKit.Moved(BitConverter.ToSingle(raw, at + 16), BitConverter.ToSingle(raw, at + 20), raw[at + 12] * 31 + raw[at + 13] * 17 + raw[at + 14] * 7) : new float[] { BitConverter.ToSingle(raw, at + 16), BitConverter.ToSingle(raw, at + 20) }); byte[] tone = Shaded(Pale.Contains(material), raw[at + 24], raw[at + 25], raw[at + 26]); if (raw[at + 27] < 255) { tone[3] = raw[at + 27]; to.HasAlpha = true; } to.Colors.Add(tone);
            }
            for (int i = 0; i < faces; i++, at += 12) to.Triangles.Add(new int[] { BitConverter.ToInt32(raw, at) + first, BitConverter.ToInt32(raw, at + 4) + first, BitConverter.ToInt32(raw, at + 8) + first });
        }
    }

    // The points of a model alone, in its own axes: for the plans, which ask where it would stand out.
    public static List<double[]> Points(string name)
    {
        byte[] raw; using (FileStream file = File.OpenRead(At(name))) using (DeflateStream open = new DeflateStream(file, CompressionMode.Decompress)) using (MemoryStream all = new MemoryStream()) { open.CopyTo(all); raw = all.ToArray(); }
        List<double[]> list = new List<double[]>(); int at = 8; for (int n = BitConverter.ToInt32(raw, 4); n > 0; n--)
        {
            at += 1 + raw[at]; int points = BitConverter.ToInt32(raw, at), faces = BitConverter.ToInt32(raw, at + 4); at += 8; for (int i = 0; i < points; i++, at += 28) list.Add(new double[] { BitConverter.ToSingle(raw, at), BitConverter.ToSingle(raw, at + 4), BitConverter.ToSingle(raw, at + 8) }); at += faces * 12;
        }
        return list;
    }

    // Its simple shape for far away, when it has one.
    public static bool HasFar(string name) { return Has(name + ".far"); }
    // Every model that has collision boxes tells the plans (WardPlan.Props) what of it is solid.
    public static void Tell(Dictionary<string, object[]> props)
    {
        if (!Directory.Exists(Folder)) return; foreach (string path in Directory.GetFiles(Folder, "*.solids.json")) { string name = Path.GetFileName(path); name = name.Substring(0, name.Length - 12); if (!Has(name)) continue; List<object> rows = new List<object>(); foreach (double[] b in Solids(name)) { object[] row = new object[b.Length]; for (int i = 0; i < row.Length; i++) row[i] = b[i]; rows.Add(row); } props[name] = rows.ToArray(); }
    }

    // Its collision boxes: { x, y, z of the middle, size x, y, z[, turn in degrees | the nine numbers of a turned box, row by row] },
    // in the axes of the game; none when it has none.
    public static List<double[]> Solids(string name)
    {
        List<double[]> all = new List<double[]>(); string path = Path.Combine(Folder, name + ".solids.json"); if (!File.Exists(path)) return all;
        foreach (object item in (object[])new JavaScriptSerializer { MaxJsonLength = 64000000 }.DeserializeObject(File.ReadAllText(path))) { object[] row = (object[])item; double[] b = new double[Math.Max(7, row.Length)]; for (int i = 0; i < row.Length; i++) b[i] = Convert.ToDouble(row[i]); all.Add(b); } return all;
    }
}

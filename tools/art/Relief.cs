// Relief: how a tiling surface stands out, packed for the client (Relief.luau): the slopes along both axes in blocks of
// 4 x 4 points with 8 levels each (as BC4), and its roughness the same way at a quarter of the size. The client unfolds it
// into a normal map and a roughness map that live in its memory: no uploaded picture, no asset id. C# 5, .NET Framework only.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

public static class ReliefArt
{
    static byte[] Pixels(string file, int size)
    {
        using (Bitmap source = new Bitmap(new MemoryStream(GltfFile.ReadFile(file)))) using (Bitmap target = new Bitmap(size, size, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(target)) using (ImageAttributes wrap = new ImageAttributes()) { g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = PixelOffsetMode.HighQuality; g.CompositingMode = CompositingMode.SourceCopy; wrap.SetWrapMode(WrapMode.Tile); g.DrawImage(source, new Rectangle(0, 0, size, size), 0, 0, source.Width, source.Height, GraphicsUnit.Pixel, wrap); }
            BitmapData bits = target.LockBits(new Rectangle(0, 0, size, size), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); byte[] px = new byte[size * size * 4]; Marshal.Copy(bits.Scan0, px, 0, px.Length); target.UnlockBits(bits); return px;
        }
    }

    // folder: a material of the library. depth: how much stronger than drawn. own: the slopes come from the brightness of
    // its colours (wood, whose normal map is flat).
    public static byte[] Encode(string folder, int size, double depth, bool own)
    {
        string name = Path.GetFileName(folder); byte[] x = new byte[size * size], y = new byte[size * size], rough = new byte[size * size / 16];
        if (own)
        {
            byte[] c = Pixels(Path.Combine(folder, name + "_Color.jpg"), size); Func<int, int, double> h = delegate(int u, int v) { int i = ((v + size) % size * size + (u + size) % size) * 4; return (c[i + 2] * 0.3 + c[i + 1] * 0.59 + c[i] * 0.11) / 255; };
            for (int v = 0; v < size; v++) for (int u = 0; u < size; u++) { double gx = (h(u + 1, v) - h(u - 1, v)) * depth, gy = (h(u, v + 1) - h(u, v - 1)) * depth, l = Math.Sqrt(gx * gx + gy * gy + 1); x[v * size + u] = Byte(127.5 - gx / l * 127.5); y[v * size + u] = Byte(127.5 + gy / l * 127.5); }
        }
        else
        {
            byte[] n = Pixels(Path.Combine(folder, name + "_Normal.jpg"), size);
            for (int i = 0; i < size * size; i++) { double nx = n[i * 4 + 2] / 127.5 - 1, ny = n[i * 4 + 1] / 127.5 - 1, nz = Math.Max(0.1, n[i * 4] / 127.5 - 1), sx = nx / nz * depth, sy = ny / nz * depth, l = Math.Sqrt(sx * sx + sy * sy + 1); x[i] = Byte(127.5 + sx / l * 127.5); y[i] = Byte(127.5 + sy / l * 127.5); }
        }
        byte[] r = Pixels(Path.Combine(folder, name + "_Roughness.jpg"), size / 4); for (int i = 0; i < rough.Length; i++) rough[i] = r[i * 4];
        MemoryStream stream = new MemoryStream(); BinaryWriter w = new BinaryWriter(stream); w.Write(Encoding.ASCII.GetBytes("GTR1")); w.Write((ushort)size); w.Write((ushort)(size / 4)); Blocks(x, size, w); Blocks(y, size, w); Blocks(rough, size / 4, w); w.Flush(); return stream.ToArray();
    }
    static byte Byte(double v) { return (byte)Math.Max(0, Math.Min(255, Math.Round(v))); }

    // For each 4 x 4 block its lowest and highest value and then 16 times 3 bits: how many sevenths of the way up.
    static void Blocks(byte[] of, int size, BinaryWriter w)
    {
        for (int by = 0; by < size; by += 4) for (int bx = 0; bx < size; bx += 4)
        {
            int low = 255, high = 0; for (int i = 0; i < 16; i++) { int v = of[(by + i / 4) * size + bx + i % 4]; low = Math.Min(low, v); high = Math.Max(high, v); } w.Write((byte)low); w.Write((byte)high); ulong bits = 0;
            for (int i = 0; i < 16; i++) { int v = of[(by + i / 4) * size + bx + i % 4]; int step = high == low ? 0 : (int)Math.Round((v - low) * 7.0 / (high - low)); bits |= (ulong)step << (i * 3); } for (int i = 0; i < 6; i++) w.Write((byte)(bits >> (i * 8)));
        }
    }
}

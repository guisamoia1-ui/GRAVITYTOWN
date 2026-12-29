// HallTextures: the two stones of the Grand Dispatch Terminal (GT-B01-WORLD-01 A), drawn by code: dressed blocks for its walls
// and tower, and polished slabs for its floor. Each gives a colour, a normal and a roughness map that tile without a seam.
// Original work, no photograph. Run through tools/draw-textures.ps1; the results are versioned in assets/uptown/materials.
// C# 5, .NET Framework only.
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class HallTextures
{
    const int N = 1024;
    static double[] lattice; static int cells;

    static void Seed(int seed, int count)
    {
        Random r = new Random(seed); cells = count; lattice = new double[count * count];
        for (int i = 0; i < lattice.Length; i++) lattice[i] = r.NextDouble();
    }

    // Smooth noise that repeats after one tile; x and y in 0..1.
    static double Noise(double x, double y, int scale, int shift)
    {
        double fx = x * scale, fy = y * scale; int ix = (int)Math.Floor(fx), iy = (int)Math.Floor(fy); double tx = fx - ix, ty = fy - iy;
        tx = tx * tx * (3 - 2 * tx); ty = ty * ty * (3 - 2 * ty);
        Func<int, int, double> at = delegate(int a, int b) { a = ((a % scale) + scale) % scale; b = ((b % scale) + scale) % scale; return lattice[((a * 7 + shift * 13) % cells + cells) % cells + cells * (((b * 11 + shift * 29) % cells + cells) % cells)]; };
        double p = at(ix, iy) * (1 - tx) + at(ix + 1, iy) * tx, q = at(ix, iy + 1) * (1 - tx) + at(ix + 1, iy + 1) * tx;
        return p * (1 - ty) + q * ty;
    }

    static double Cloud(double x, double y, int scale, int octaves, int shift)
    {
        double sum = 0, weight = 1, total = 0;
        for (int i = 0; i < octaves; i++) { sum += Noise(x, y, scale << i, shift + i) * weight; total += weight; weight *= 0.5; }
        return sum / total;
    }

    static double Step(double a, double b, double x) { double t = Math.Max(0, Math.Min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); }

    // rows of blocks; each row: how far its joints are shifted and where they are (parts of the tile)
    static void Lay(double x, double y, int rows, double[][] joints, double joint, out double edge, out double key)
    {
        int row = Math.Min(rows - 1, (int)(y * rows)); double inRow = y * rows - row, dy = Math.Min(inRow, 1 - inRow) / rows;
        double[] at = joints[row]; double dx = 1, left = at[at.Length - 1] - 1; int block = at.Length - 1;
        for (int i = 0; i < at.Length; i++) { if (x >= at[i]) { left = at[i]; block = i; } double d = Math.Abs(x - at[i]); dx = Math.Min(dx, Math.Min(d, 1 - d)); }
        edge = Math.Min(dx, dy) / joint; key = ((row * 37 + block * 101 + 17) % 97) / 97.0;
    }

    static void Write(string folder, string name, double[] light, double[] height, double[] rough, double[] tone, double depth, long quality)
    {
        Directory.CreateDirectory(Path.Combine(folder, name));
        byte[] colour = new byte[N * N * 4], normal = new byte[N * N * 4], dull = new byte[N * N * 4];
        for (int y = 0; y < N; y++)
            for (int x = 0; x < N; x++)
            {
                int i = y * N + x, o = i * 4;
                for (int c = 0; c < 3; c++) colour[o + 2 - c] = (byte)Math.Max(0, Math.Min(255, tone[c] * light[i]));
                double gx = (height[y * N + (x + 1) % N] - height[y * N + (x + N - 1) % N]) * depth, gy = (height[(y + 1) % N * N + x] - height[(y + N - 1) % N * N + x]) * depth, l = Math.Sqrt(gx * gx + gy * gy + 1);
                normal[o + 2] = (byte)(127.5 - gx / l * 127.5); normal[o + 1] = (byte)(127.5 + gy / l * 127.5); normal[o] = (byte)(127.5 + 127.5 / l);
                dull[o] = dull[o + 1] = dull[o + 2] = (byte)Math.Max(0, Math.Min(255, rough[i] * 255)); colour[o + 3] = normal[o + 3] = dull[o + 3] = 255;
            }
        Save(Path.Combine(folder, name, name + "_Color.jpg"), colour, quality); Save(Path.Combine(folder, name, name + "_Normal.jpg"), normal, quality); Save(Path.Combine(folder, name, name + "_Roughness.jpg"), dull, 80);
    }

    static void Save(string path, byte[] bgra, long quality)
    {
        using (Bitmap image = new Bitmap(N, N, PixelFormat.Format32bppArgb))
        {
            BitmapData bits = image.LockBits(new Rectangle(0, 0, N, N), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); Marshal.Copy(bgra, 0, bits.Scan0, bgra.Length); image.UnlockBits(bits);
            using (Bitmap flat = image.Clone(new Rectangle(0, 0, N, N), PixelFormat.Format24bppRgb))
            using (EncoderParameters how = new EncoderParameters(1))
            {
                how.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, quality);
                foreach (ImageCodecInfo codec in ImageCodecInfo.GetImageEncoders()) if (codec.MimeType == "image/jpeg") flat.Save(path, codec, how);
            }
        }
    }

    // Dressed blocks in even courses: 8 studs to a tile, four courses.
    public static void Ashlar(string folder)
    {
        Seed(4101, 64); double[] light = new double[N * N], height = new double[N * N], rough = new double[N * N];
        double[][] joints = { new double[] { 0.02, 0.41, 0.74 }, new double[] { 0.21, 0.56, 0.9 }, new double[] { 0.06, 0.36, 0.69 }, new double[] { 0.17, 0.52, 0.84 } };
        for (int j = 0; j < N; j++)
            for (int i = 0; i < N; i++)
            {
                double x = (double)i / N, y = (double)j / N, wave = (Cloud(x, y, 12, 3, 5) - 0.5) * 0.006, edge, key;
                Lay((x + wave + 1) % 1, (y + wave * 0.6 + 1) % 1, 4, joints, 0.011, out edge, out key);
                double face = Step(0.35, 1.5, edge), stain = Cloud(x, y, 4, 4, 9), grain = Cloud(x, y, 48, 3, 21), pits = Step(0.7, 0.86, Cloud(x, y, 40, 2, 31));
                double run = Step(0.45, 0.8, Cloud(x, y * 0.25, 16, 2, 41)) * 0.07;
                light[j * N + i] = (0.8 + key * 0.22 + (stain - 0.5) * 0.28 + (grain - 0.5) * 0.16 - pits * 0.1 - run) * (0.72 + 0.28 * face);
                height[j * N + i] = Step(0.2, 2.4, edge) * 1.0 + key * 0.12 + (grain - 0.5) * 0.16 - pits * 0.16;
                rough[j * N + i] = 0.86 - (stain - 0.5) * 0.1 + (1 - face) * 0.1;
            }
        Write(folder, "AshlarStone", light, height, rough, new double[] { 224, 192, 146 }, 6, 88);
    }

    // Large polished slabs, 8 studs to a tile, two by two with a narrow darker border around each.
    public static void Slab(string folder)
    {
        Seed(8803, 64); double[] light = new double[N * N], height = new double[N * N], rough = new double[N * N];
        double[][] joints = { new double[] { 0.0, 0.5 }, new double[] { 0.0, 0.5 } };
        for (int j = 0; j < N; j++)
            for (int i = 0; i < N; i++)
            {
                double x = (double)i / N, y = (double)j / N, edge, key; Lay(x, y, 2, joints, 0.0055, out edge, out key);
                double face = Step(0.4, 1.2, edge), cloud = Cloud(x, y, 3, 5, 3), fine = Cloud(x, y, 64, 2, 15), vein = 1 - Math.Abs(Cloud(x, y, 5, 4, 27) - 0.5) * 2; vein = Step(0.93, 1.0, vein);
                double worn = Step(0.55, 0.75, Cloud(x, y, 7, 3, 51));
                light[j * N + i] = (0.86 + (key - 0.5) * 0.16 + (cloud - 0.5) * 0.22 + (fine - 0.5) * 0.07 - vein * 0.09) * (0.42 + 0.58 * face);
                height[j * N + i] = face + key * 0.05 + (fine - 0.5) * 0.02;
                rough[j * N + i] = 0.3 + worn * 0.16 + (cloud - 0.5) * 0.14 + (1 - face) * 0.45;
            }
        Write(folder, "TerminalSlab", light, height, rough, new double[] { 196, 186, 172 }, 2.4, 88);
    }
}

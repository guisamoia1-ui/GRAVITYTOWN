// Raster: a small picture machine for whoever designs the town. It draws the same meshes that go into the place, with their
// colours, sun, shadows and haze, in a few seconds and without Studio. It is a sketch to judge shapes by, never evidence
// of how the game looks. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading.Tasks;

public class RasterLook
{
    public float R = 200, G = 200, B = 200, See = 1; public bool Glow, Both; /* Both: seen from both sides, with holes where the picture is clear */ public List<byte[]> Mips = new List<byte[]>(); public int Size;
    public void Texture(byte[] file, double[] tint)
    {
        using (MemoryStream s = new MemoryStream(file)) using (Bitmap a = new Bitmap(s))
            for (int size = 256; size >= 1; size /= 2)
                using (Bitmap b = new Bitmap(size, size, PixelFormat.Format32bppArgb))
                {
                    using (Graphics g = Graphics.FromImage(b)) { g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality; using (ImageAttributes w = new ImageAttributes()) { w.SetWrapMode(System.Drawing.Drawing2D.WrapMode.Tile); g.DrawImage(a, new Rectangle(0, 0, size, size), 0, 0, a.Width, a.Height, GraphicsUnit.Pixel, w); } }
                    BitmapData d = b.LockBits(new Rectangle(0, 0, size, size), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); byte[] px = new byte[size * size * 4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d); Mips.Add(px);
                }
        Size = 256; byte[] one = Mips[Mips.Count - 1]; if (tint == null) { R = one[2]; G = one[1]; B = one[0]; return; }
        for (int m = 0; m < Mips.Count; m++) for (int i = 0; i < Mips[m].Length; i += 4) { double light = (Mips[m][i + 2] * 0.3 + Mips[m][i + 1] * 0.59 + Mips[m][i] * 0.11) / Math.Max(1, one[2] * 0.3 + one[1] * 0.59 + one[0] * 0.11); for (int c = 0; c < 3; c++) Mips[m][i + 2 - c] = (byte)Math.Max(0, Math.Min(255, tint[c] * light)); }
        R = (float)tint[0]; G = (float)tint[1]; B = (float)tint[2];
    }
}

public class Raster
{
    class Item { public GltfMesh Mesh; public RasterLook Look; public float[] M; }
    readonly List<Item> items = new List<Item>(); public int Triangles;

    // yaw in degrees and a scale, as the client places clones
    public void Add(CityKit kit, Func<string, RasterLook> look, double[] at, double yaw, double[] scale)
    {
        double a = yaw * Math.PI / 180; float c = (float)Math.Cos(a), s = (float)Math.Sin(a);
        foreach (KeyValuePair<string, GltfMesh> m in kit.Meshes)
        {
            Item i = new Item { Mesh = m.Value, Look = look(m.Key), M = new float[] { c * (float)scale[0], 0, s * (float)scale[2], (float)at[0], 0, (float)scale[1], 0, (float)at[1], -s * (float)scale[0], 0, c * (float)scale[2], (float)at[2] } };
            items.Add(i); Triangles += m.Value.Triangles.Count;
        }
    }

    static float[] Unit(float x, float y, float z) { float l = (float)Math.Sqrt(x * x + y * y + z * z); return new float[] { x / l, y / l, z / l }; }

    public float[] Sun = Unit(0.45f, 0.72f, 0.42f); public double HazeFrom = 260, HazeTo = 2600;
    float[] shade; int shadeSize = 3072; float shadeHalf, shadeX, shadeY, shadeZ; float[] sr, su;

    void Shadows(double[] middle, double half)
    {
        shade = new float[shadeSize * shadeSize]; for (int i = 0; i < shade.Length; i++) shade[i] = float.MaxValue; shadeHalf = (float)half; shadeX = (float)middle[0]; shadeY = (float)middle[1]; shadeZ = (float)middle[2];
        sr = Unit(Sun[2], 0, -Sun[0]); su = new float[] { Sun[1] * sr[2] - Sun[2] * sr[1], Sun[2] * sr[0] - Sun[0] * sr[2], Sun[0] * sr[1] - Sun[1] * sr[0] };
        Parallel.ForEach(items, delegate(Item it)
        {
            if (it.Look.See < 0.95f || it.Look.Glow) return; float[] p = new float[it.Mesh.Positions.Count * 3]; float k = shadeSize / (2 * shadeHalf); bool any = false;
            for (int v = 0; v < it.Mesh.Positions.Count; v++) { float x, y, z; World(it, v, out x, out y, out z); x -= shadeX; y -= shadeY; z -= shadeZ; p[v * 3] = (x * sr[0] + y * sr[1] + z * sr[2]) * k + shadeSize / 2; p[v * 3 + 1] = (x * su[0] + y * su[1] + z * su[2]) * k + shadeSize / 2; p[v * 3 + 2] = -(x * Sun[0] + y * Sun[1] + z * Sun[2]); any |= p[v * 3] > 0 && p[v * 3] < shadeSize && p[v * 3 + 1] > 0 && p[v * 3 + 1] < shadeSize; }
            if (!any) return;
            foreach (int[] t in it.Mesh.Triangles)
            {
                int a = t[0] * 3, b = t[1] * 3, c = t[2] * 3; float area = (p[b] - p[a]) * (p[c + 1] - p[a + 1]) - (p[c] - p[a]) * (p[b + 1] - p[a + 1]); if (Math.Abs(area) < 1e-6f) continue;
                int x0 = Math.Max(0, (int)Math.Floor(Math.Min(p[a], Math.Min(p[b], p[c])))), x1 = Math.Min(shadeSize - 1, (int)Math.Ceiling(Math.Max(p[a], Math.Max(p[b], p[c])))), y0 = Math.Max(0, (int)Math.Floor(Math.Min(p[a + 1], Math.Min(p[b + 1], p[c + 1])))), y1 = Math.Min(shadeSize - 1, (int)Math.Ceiling(Math.Max(p[a + 1], Math.Max(p[b + 1], p[c + 1]))));
                for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++)
                    {
                        float px = x + 0.5f, py = y + 0.5f, w0 = ((p[b] - px) * (p[c + 1] - py) - (p[c] - px) * (p[b + 1] - py)) / area, w1 = ((p[c] - px) * (p[a + 1] - py) - (p[a] - px) * (p[c + 1] - py)) / area, w2 = 1 - w0 - w1; if (w0 < 0 || w1 < 0 || w2 < 0) continue;
                        float d = w0 * p[a + 2] + w1 * p[b + 2] + w2 * p[c + 2]; int at = y * shadeSize + x; if (d < shade[at]) shade[at] = d; // two threads may meet here: a sketch
                    }
            }
        });
    }
    static void World(Item it, int v, out float x, out float y, out float z) { float[] p = it.Mesh.Positions[v], m = it.M; x = m[0] * p[0] + m[1] * p[1] + m[2] * p[2] + m[3]; y = m[4] * p[0] + m[5] * p[1] + m[6] * p[2] + m[7]; z = m[8] * p[0] + m[9] * p[1] + m[10] * p[2] + m[11]; }

    float Lit(float x, float y, float z)
    {
        x -= shadeX; y -= shadeY; z -= shadeZ; float k = shadeSize / (2 * shadeHalf), u = (x * sr[0] + y * sr[1] + z * sr[2]) * k + shadeSize / 2, v = (x * su[0] + y * su[1] + z * su[2]) * k + shadeSize / 2, d = -(x * Sun[0] + y * Sun[1] + z * Sun[2]) - 0.35f - 1.2f / k; float sum = 0;
        for (int j = 0; j < 2; j++) for (int i = 0; i < 2; i++) { int a = (int)(u + i - 0.5f), b = (int)(v + j - 0.5f); if (a < 0 || b < 0 || a >= shadeSize || b >= shadeSize) { sum++; continue; } if (shade[b * shadeSize + a] >= d) sum++; } return sum / 4;
    }

    static void SkyAt(float up, out float r, out float g, out float b) { float t = Math.Max(0, Math.Min(1, up * 1.6f + 0.12f)); r = 190 + (74 - 190) * t; g = 216 + (138 - 216) * t; b = 240 + (222 - 240) * t; if (up < -0.05f) { float d = Math.Min(1, (-0.05f - up) * 2.2f); r += (214 - r) * d; g += (226 - g) * d; b += (240 - b) * d; } }

    public void Draw(string file, double[] eye, double[] to, double fov, int wide, int high, double shadowHalf)
    {
        Shadows(new double[] { eye[0] + (to[0] - eye[0]) * Math.Min(1, shadowHalf * 0.8 / Dist(eye, to)), eye[1] + (to[1] - eye[1]) * Math.Min(1, shadowHalf * 0.8 / Dist(eye, to)), eye[2] + (to[2] - eye[2]) * Math.Min(1, shadowHalf * 0.8 / Dist(eye, to)) }, shadowHalf);
        float[] f = Unit((float)(to[0] - eye[0]), (float)(to[1] - eye[1]), (float)(to[2] - eye[2])), r = Unit(-f[2], 0, f[0]), u = new float[] { r[1] * f[2] - r[2] * f[1], r[2] * f[0] - r[0] * f[2], r[0] * f[1] - r[1] * f[0] };
        camF = f; camR = r; camU = u;
        float focal = (float)(high / 2 / Math.Tan(fov * Math.PI / 360)), ex = (float)eye[0], ey = (float)eye[1], ez = (float)eye[2]; float[] depth = new float[wide * high]; float[] pix = new float[wide * high * 3]; for (int i = 0; i < depth.Length; i++) depth[i] = float.MaxValue;
        for (int y = 0; y < high; y++) for (int x = 0; x < wide; x++) { float a = (x - wide / 2f) / focal, b = (high / 2f - y) / focal; float dy = f[1] + r[1] * a + u[1] * b, l = (float)Math.Sqrt(1 + a * a + b * b); float R, G, B; SkyAt(dy / l, out R, out G, out B); int o = (y * wide + x) * 3; pix[o] = R; pix[o + 1] = G; pix[o + 2] = B; }
        for (int pass = 0; pass < 2; pass++)
        {
            List<float[]> all = new List<float[]>(); List<Item> of = new List<Item>(); object gate = new object();
            Parallel.ForEach(items, delegate(Item it)
            {
                if ((it.Look.See < 0.95f) != (pass == 1)) return; int n = it.Mesh.Positions.Count; float[] s = new float[n * 6]; bool any = false;
                for (int v = 0; v < n; v++) { float x, y, z; World(it, v, out x, out y, out z); s[v * 6 + 3] = x; s[v * 6 + 4] = y; s[v * 6 + 5] = z; x -= ex; y -= ey; z -= ez; float d = x * f[0] + y * f[1] + z * f[2]; s[v * 6 + 2] = d; if (d > 0.2f) { s[v * 6] = wide / 2f + (x * r[0] + y * r[1] + z * r[2]) / d * focal; s[v * 6 + 1] = high / 2f - (x * u[0] + y * u[1] + z * u[2]) / d * focal; any = true; } }
                if (any) lock (gate) { all.Add(s); of.Add(it); }
            });
            int bands = 16; Parallel.For(0, bands, delegate(int band)
            {
                int top = high * band / bands, bottom = high * (band + 1) / bands - 1;
                for (int n = 0; n < all.Count; n++) Paint(all[n], of[n], depth, pix, wide, high, top, bottom, focal, ex, ey, ez, pass == 1);
            });
        }
        using (Bitmap image = new Bitmap(wide, high, PixelFormat.Format32bppArgb))
        {
            byte[] px = new byte[wide * high * 4]; for (int i = 0; i < wide * high; i++) { for (int c = 0; c < 3; c++) px[i * 4 + 2 - c] = (byte)Math.Max(0, Math.Min(255, pix[i * 3 + c])); px[i * 4 + 3] = 255; }
            BitmapData d = image.LockBits(new Rectangle(0, 0, wide, high), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); Marshal.Copy(px, 0, d.Scan0, px.Length); image.UnlockBits(d); image.Save(file, file.EndsWith(".jpg") ? ImageFormat.Jpeg : ImageFormat.Png);
        }
    }
    static double Dist(double[] a, double[] b) { return Math.Max(1, Math.Sqrt((a[0] - b[0]) * (a[0] - b[0]) + (a[1] - b[1]) * (a[1] - b[1]) + (a[2] - b[2]) * (a[2] - b[2]))); }

    void Paint(float[] s, Item it, float[] depth, float[] pix, int wide, int high, int top, int bottom, float focal, float ex, float ey, float ez, bool glass)
    {
        RasterLook k = it.Look; GltfMesh m = it.Mesh; float hazeFrom = (float)HazeFrom, hazeTo = (float)HazeTo;
        foreach (int[] t in m.Triangles)
        {
            int a = t[0] * 6, b = t[1] * 6, c = t[2] * 6; if (s[a + 2] <= 0.3f || s[b + 2] <= 0.3f || s[c + 2] <= 0.3f) { if (s[a + 2] <= 0.3f && s[b + 2] <= 0.3f && s[c + 2] <= 0.3f) continue; if (s[a + 2] <= 0.3f || s[b + 2] <= 0.3f || s[c + 2] <= 0.3f) { Clip(s, t, it, depth, pix, wide, high, top, bottom, focal, ex, ey, ez, glass, hazeFrom, hazeTo); continue; } }
            Fill(s, a, b, c, t, it, depth, pix, wide, high, top, bottom, focal, ex, ey, ez, glass, hazeFrom, hazeTo);
        }
    }
    float[] camF, camR, camU;
    // What reaches behind the eye is cut at the near plane and painted as one or two smaller triangles.
    void Clip(float[] s, int[] t, Item it, float[] depth, float[] pix, int wide, int high, int top, int bottom, float focal, float ex, float ey, float ez, bool glass, float hazeFrom, float hazeTo)
    {
        const float near = 0.3f; GltfMesh from = it.Mesh, m = new GltfMesh(); List<float[]> world = new List<float[]>(); bool paint = from.Colors.Count > 0; m.HasColor = from.HasColor;
        for (int i = 0; i < 3; i++)
        {
            int p = t[i], q = t[(i + 1) % 3]; float dp = s[p * 6 + 2], dq = s[q * 6 + 2]; if (dp > near) Cut(from, m, world, s, p, q, 0, paint); if ((dp > near) != (dq > near)) Cut(from, m, world, s, p, q, (near + 0.001f - dp) / (dq - dp), paint);
        }
        if (world.Count < 3) return; float[] n = new float[world.Count * 6];
        for (int v = 0; v < world.Count; v++) { float[] w = world[v]; float x = w[0] - ex, y = w[1] - ey, z = w[2] - ez, d = x * camF[0] + y * camF[1] + z * camF[2]; n[v * 6] = wide / 2f + focal * (x * camR[0] + y * camR[1] + z * camR[2]) / d; n[v * 6 + 1] = high / 2f - focal * (x * camU[0] + y * camU[1] + z * camU[2]) / d; n[v * 6 + 2] = d; for (int c = 0; c < 3; c++) n[v * 6 + 3 + c] = w[c]; }
        Item part = new Item { Mesh = m, Look = it.Look, M = it.M }; for (int i = 1; i + 1 < world.Count; i++) { int[] tri = { 0, i, i + 1 }; Fill(n, 0, i * 6, (i + 1) * 6, tri, part, depth, pix, wide, high, top, bottom, focal, ex, ey, ez, glass, hazeFrom, hazeTo); }
    }
    static void Cut(GltfMesh from, GltfMesh to, List<float[]> world, float[] s, int p, int q, float t, bool paint)
    {
        float[] w = new float[3], n = new float[3], uv = new float[2]; for (int c = 0; c < 3; c++) { w[c] = s[p * 6 + 3 + c] + (s[q * 6 + 3 + c] - s[p * 6 + 3 + c]) * t; n[c] = from.Normals[p][c] + (from.Normals[q][c] - from.Normals[p][c]) * t; } for (int c = 0; c < 2; c++) uv[c] = from.Uvs[p][c] + (from.Uvs[q][c] - from.Uvs[p][c]) * t;
        world.Add(w); to.Normals.Add(n); to.Uvs.Add(uv); if (paint) to.Colors.Add(from.Colors[p]);
    }

    void Fill(float[] s, int a, int b, int c, int[] t, Item it, float[] depth, float[] pix, int wide, int high, int top, int bottom, float focal, float ex, float ey, float ez, bool glass, float hazeFrom, float hazeTo)
    {
        float area = (s[b] - s[a]) * (s[c + 1] - s[a + 1]) - (s[c] - s[a]) * (s[b + 1] - s[a + 1]); if (it.Look.Both && area > 0) { Fill(s, a, c, b, new int[] { t[0], t[2], t[1] }, it, depth, pix, wide, high, top, bottom, focal, ex, ey, ez, glass, hazeFrom, hazeTo); return; } if (area >= -1e-5f) return; // turned away
        int y0 = Math.Max(top, (int)Math.Floor(Math.Min(s[a + 1], Math.Min(s[b + 1], s[c + 1])))), y1 = Math.Min(bottom, (int)Math.Ceiling(Math.Max(s[a + 1], Math.Max(s[b + 1], s[c + 1])))); if (y0 > y1) return;
        int x0 = Math.Max(0, (int)Math.Floor(Math.Min(s[a], Math.Min(s[b], s[c])))), x1 = Math.Min(wide - 1, (int)Math.Ceiling(Math.Max(s[a], Math.Max(s[b], s[c])))); if (x0 > x1) return;
        GltfMesh m = it.Mesh; RasterLook k = it.Look; float ia = 1 / s[a + 2], ib = 1 / s[b + 2], ic = 1 / s[c + 2]; float[] ua = m.Uvs[t[0]], ub = m.Uvs[t[1]], uc = m.Uvs[t[2]], na = m.Normals[t[0]], nb = m.Normals[t[1]], nc = m.Normals[t[2]]; byte[] ca = null, cb = null, cc = null; if (m.HasColor) { ca = m.Colors[t[0]]; cb = m.Colors[t[1]]; cc = m.Colors[t[2]]; }
        int mip = 0; if (k.Mips.Count > 0) { float texels = Math.Abs((ub[0] - ua[0]) * (uc[1] - ua[1]) - (uc[0] - ua[0]) * (ub[1] - ua[1])) * k.Size * k.Size, per = texels / Math.Max(0.01f, -area); mip = Math.Max(0, Math.Min(k.Mips.Count - 1, (int)Math.Round(Math.Log(Math.Max(1, per), 4)))); }
        float[] M = it.M;
        for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++)
            {
                float px = x + 0.5f, py = y + 0.5f, w0 = ((s[b] - px) * (s[c + 1] - py) - (s[c] - px) * (s[b + 1] - py)) / area; if (w0 < 0) continue; float w1 = ((s[c] - px) * (s[a + 1] - py) - (s[a] - px) * (s[c + 1] - py)) / area; if (w1 < 0) continue; float w2 = 1 - w0 - w1; if (w2 < 0) continue;
                float iz = w0 * ia + w1 * ib + w2 * ic, z = 1 / iz; int at = y * wide + x; if (z >= depth[at]) continue; if (!glass && !k.Both) depth[at] = z; w0 *= ia * z; w1 *= ib * z; w2 *= ic * z; float see = m.HasAlpha ? (w0 * ca[3] + w1 * cb[3] + w2 * cc[3]) / 255 : k.See;
                float R = k.R, G = k.G, B = k.B;
                if (k.Mips.Count > 0) { int size = k.Size >> mip; float uu = w0 * ua[0] + w1 * ub[0] + w2 * uc[0], vv = w0 * ua[1] + w1 * ub[1] + w2 * uc[1]; int tx = (int)((uu - Math.Floor(uu)) * size), ty = (int)((vv - Math.Floor(vv)) * size); int q = (Math.Min(size - 1, ty) * size + Math.Min(size - 1, tx)) * 4; byte[] tex = k.Mips[mip]; if (k.Both) { if (tex[q + 3] < 110) continue; depth[at] = z; } R = tex[q + 2]; G = tex[q + 1]; B = tex[q]; }
                if (ca != null) { R = R * (w0 * ca[0] + w1 * cb[0] + w2 * cc[0]) / 255; G = G * (w0 * ca[1] + w1 * cb[1] + w2 * cc[1]) / 255; B = B * (w0 * ca[2] + w1 * cb[2] + w2 * cc[2]) / 255; }
                float wx = w0 * s[a + 3] + w1 * s[b + 3] + w2 * s[c + 3], wy = w0 * s[a + 4] + w1 * s[b + 4] + w2 * s[c + 4], wz = w0 * s[a + 5] + w1 * s[b + 5] + w2 * s[c + 5];
                if (!k.Glow)
                {
                    float lx = w0 * na[0] + w1 * nb[0] + w2 * nc[0], ly = w0 * na[1] + w1 * nb[1] + w2 * nc[1], lz = w0 * na[2] + w1 * nb[2] + w2 * nc[2], nx = M[0] * lx + M[2] * lz, nz = M[8] * lx + M[10] * lz, l = (float)Math.Sqrt(nx * nx + ly * ly + nz * nz); nx /= l; ly /= l; nz /= l;
                    float sun = Math.Max(0, nx * Sun[0] + ly * Sun[1] + nz * Sun[2]); if (sun > 0) sun *= Lit(wx, wy, wz); float sky = 0.5f + 0.5f * ly;
                    R *= 0.3f + 0.2f * sky + 0.86f * sun; G *= 0.32f + 0.22f * sky + 0.8f * sun; B *= 0.36f + 0.27f * sky + 0.68f * sun;
                }
                float far = Math.Max(0, Math.Min(1, (z - hazeFrom) / (hazeTo - hazeFrom))); far = 1 - (1 - far) * (1 - far); far *= 0.85f; float hr, hg, hb; SkyAt((wy - ey) / Math.Max(1, z), out hr, out hg, out hb); R += (hr - R) * far; G += (hg - G) * far; B += (hb - B) * far;
                int o = at * 3; if (glass) { pix[o] += (R - pix[o]) * see; pix[o + 1] += (G - pix[o + 1]) * see; pix[o + 2] += (B - pix[o + 2]) * see; } else { pix[o] = R; pix[o + 1] = G; pix[o + 2] = B; }
            }
    }
}

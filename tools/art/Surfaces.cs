// Surfaces: the tiling surfaces of Uptown, drawn from height fields so that joints, bevels and wear are real relief and not
// only paint: street slabs, two bricks, roof slates, deck planks, polished slabs, lawn, trowelled plaster, painted iron and
// aged bronze. Each gives colour, normal and roughness maps for assets/uptown/materials (tools/draw-surfaces.ps1).
// References opened for it: WORLD-04 C (varied slate paving with borders, bay fronts), WORLD-04 A (slate mansards, teal
// iron, bronze balls) and WORLD-04 B (freight deck of planks). Original work; nothing is copied. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading.Tasks;

public static class Surfaces
{
    const int S = 1024;

    // What a point of a surface is: its height in studs, its colour (0..1) and how rough it is.
    struct Spot { public double H, R, G, B, Rough; }
    delegate Spot Paint(double x, double y); // both in studs, 0 up to the size of the tile

    // --- noise that repeats ------------------------------------------------------------------------------------------

    static double Hash(int x, int y, int seed) { unchecked { uint h = (uint)(x * 374761393 + y * 668265263 + seed * 1442695041); h = (h ^ (h >> 13)) * 1274126177u; h ^= h >> 16; return h / 4294967296.0; } }
    static int Wrap(int a, int n) { a %= n; return a < 0 ? a + n : a; }
    static double Soft(double t) { return t * t * t * (t * (t * 6 - 15) + 10); }
    // Value noise 0..1 with `cells` cells along the tile.
    static double Noise(double u, double v, int cells, int seed)
    {
        u *= cells; v *= cells; int x = (int)Math.Floor(u), y = (int)Math.Floor(v); double fx = Soft(u - x), fy = Soft(v - y); int x0 = Wrap(x, cells), x1 = Wrap(x + 1, cells), y0 = Wrap(y, cells), y1 = Wrap(y + 1, cells);
        double a = Hash(x0, y0, seed), b = Hash(x1, y0, seed), c = Hash(x0, y1, seed), d = Hash(x1, y1, seed); return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy;
    }
    static double Cloud(double u, double v, int cells, int octaves, int seed) { double sum = 0, w = 0.5, all = 0; for (int i = 0; i < octaves; i++) { sum += Noise(u, v, cells << i, seed + i * 31) * w; all += w; w *= 0.5; } return sum / all; }
    // Different numbers of cells along the two axes: grain, brushed metal.
    static double Streak(double u, double v, int cu, int cv, int seed)
    {
        u *= cu; v *= cv; int x = (int)Math.Floor(u), y = (int)Math.Floor(v); double fx = Soft(u - x), fy = Soft(v - y); int x0 = Wrap(x, cu), x1 = Wrap(x + 1, cu), y0 = Wrap(y, cv), y1 = Wrap(y + 1, cv);
        double a = Hash(x0, y0, seed), b = Hash(x1, y0, seed), c = Hash(x0, y1, seed), d = Hash(x1, y1, seed); return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy;
    }
    static double Step(double a, double b, double t) { t = Math.Max(0, Math.Min(1, (t - a) / (b - a))); return t * t * (3 - 2 * t); }
    static double[] Hex(string hex) { return new double[] { Convert.ToInt32(hex.Substring(1, 2), 16) / 255.0, Convert.ToInt32(hex.Substring(3, 2), 16) / 255.0, Convert.ToInt32(hex.Substring(5, 2), 16) / 255.0 }; }
    static void Blend(ref Spot s, double[] c, double t) { s.R += (c[0] - s.R) * t; s.G += (c[1] - s.G) * t; s.B += (c[2] - s.B) * t; }
    static void Shade(ref Spot s, double t) { s.R *= t; s.G *= t; s.B *= t; }

    // --- writing -------------------------------------------------------------------------------------------------------

    static void Draw(string folder, string name, double studs, string material, string about, double strength, Paint paint)
    {
        Spot[] all = new Spot[S * S]; Parallel.For(0, S, delegate(int y) { for (int x = 0; x < S; x++) all[y * S + x] = paint((x + 0.5) / S * studs, (y + 0.5) / S * studs); });
        byte[] colour = new byte[S * S * 4], normal = new byte[S * S * 4], rough = new byte[S * S * 4]; double px = studs / S;
        Parallel.For(0, S, delegate(int y)
        {
            for (int x = 0; x < S; x++)
            {
                int i = y * S + x, o = i * 4; Spot s = all[i]; double gx = (all[y * S + Wrap(x + 1, S)].H - all[y * S + Wrap(x - 1, S)].H) / (2 * px) * strength, gy = (all[Wrap(y + 1, S) * S + x].H - all[Wrap(y - 1, S) * S + x].H) / (2 * px) * strength, l = Math.Sqrt(gx * gx + gy * gy + 1);
                // the light that a joint does not get: how deep a point lies under what is around it
                double around = 0; for (int k = 0; k < 8; k++) { double g = k * Math.PI / 4; around += all[Wrap(y + (int)Math.Round(Math.Sin(g) * 9), S) * S + Wrap(x + (int)Math.Round(Math.Cos(g) * 9), S)].H; } double shut = Math.Max(0.45, Math.Min(1.06, 1 - (around / 8 - s.H) * 5.5));
                colour[o] = Byte(s.B * shut); colour[o + 1] = Byte(s.G * shut); colour[o + 2] = Byte(s.R * shut); normal[o] = Byte(0.5 + 0.5 / l); normal[o + 1] = Byte(0.5 + gy / l * 0.5); normal[o + 2] = Byte(0.5 - gx / l * 0.5); rough[o] = rough[o + 1] = rough[o + 2] = Byte(s.Rough); colour[o + 3] = normal[o + 3] = rough[o + 3] = 255;
            }
        });
        string to = Path.Combine(folder, name); Directory.CreateDirectory(to); Save(colour, Path.Combine(to, name + "_Color.jpg"), 90); Save(normal, Path.Combine(to, name + "_Normal.jpg"), 92); Save(rough, Path.Combine(to, name + "_Roughness.jpg"), 85);
        File.WriteAllText(Path.Combine(to, name + ".json"), "{\n \"name\": \"UPT_" + name + "\",\n \"kind\": \"tile\",\n \"about\": \"" + about + "\",\n \"generator\": \"tools/art/Surfaces.cs\",\n \"studsPerTile\": " + studs.ToString("0.0", System.Globalization.CultureInfo.InvariantCulture) + ",\n \"resolution\": " + S + ",\n \"baseMaterial\": \"" + material + "\",\n \"maps\": [\n  \"" + name + "_Color.jpg\",\n  \"" + name + "_Normal.jpg\",\n  \"" + name + "_Roughness.jpg\"\n ]\n}\n");
    }
    static byte Byte(double v) { return (byte)Math.Max(0, Math.Min(255, Math.Round(v * 255))); }
    static void Save(byte[] px, string file, long quality)
    {
        using (Bitmap image = new Bitmap(S, S, PixelFormat.Format32bppArgb))
        {
            BitmapData bits = image.LockBits(new Rectangle(0, 0, S, S), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); Marshal.Copy(px, 0, bits.Scan0, px.Length); image.UnlockBits(bits);
            ImageCodecInfo codec = Array.Find(ImageCodecInfo.GetImageEncoders(), delegate(ImageCodecInfo c) { return c.MimeType == "image/jpeg"; }); EncoderParameters p = new EncoderParameters(1); p.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, quality); image.Save(file, codec, p);
        }
    }

    // --- blocks in courses ------------------------------------------------------------------------------------------------

    // Cuts a length into pieces between least and most, the same for the same seed; returns the edges, the last one = length.
    static double[] Cuts(double length, double least, double most, int seed) { List<double> w = new List<double>(); double sum = 0; int i = 0; while (sum < length) { double a = least + (most - least) * Hash(i++, 7, seed); w.Add(a); sum += a; } double[] at = new double[w.Count + 1]; for (int k = 0; k < w.Count; k++) at[k + 1] = at[k] + w[k] * length / sum; return at; }
    class Courses { public double[] Rows; public double[][] Cols; public double[] Shift; public double Size; }
    static Courses Lay(double size, double tall0, double tall1, double wide0, double wide1, int seed) { Courses c = new Courses { Size = size, Rows = Cuts(size, tall0, tall1, seed) }; int n = c.Rows.Length - 1; c.Cols = new double[n][]; c.Shift = new double[n]; for (int r = 0; r < n; r++) { c.Cols[r] = Cuts(size, wide0, wide1, seed + 101 + r * 17); c.Shift[r] = Hash(r, 3, seed) * size; } return c; }
    // The block at a point: its number, how far the nearest edge is, and where in it the point lies (-1..1).
    static int At(Courses c, double x, double y, out double edge, out double u, out double v)
    {
        x = (x % c.Size + c.Size) % c.Size; y = (y % c.Size + c.Size) % c.Size; int r = 0; while (r < c.Rows.Length - 2 && y >= c.Rows[r + 1]) r++; double sx = (x + c.Shift[r]) % c.Size; double[] q = c.Cols[r]; int k = 0; while (k < q.Length - 2 && sx >= q[k + 1]) k++;
        double wide = q[k + 1] - q[k], tall = c.Rows[r + 1] - c.Rows[r], a = sx - q[k], b = y - c.Rows[r]; edge = Math.Min(Math.Min(a, wide - a), Math.Min(b, tall - b)); u = a / wide * 2 - 1; v = b / tall * 2 - 1; return r * 64 + k;
    }

    // --- the surfaces -------------------------------------------------------------------------------------------------------

    static void Slabs(string folder)
    {
        const double n = 12; Courses lay = Lay(n, 1.5, 2.5, 1.7, 3.7, 5); double[][] tones = { Hex("#b6a88c"), Hex("#aa9d85"), Hex("#a19782"), Hex("#b9a37f"), Hex("#a8977c"), Hex("#ada08a") }; double[] moss = Hex("#66713f"), soil = Hex("#5a5044");
        Draw(folder, "StreetSlabs", n, "Pavement", "split street slabs with worn edges and moss in the joints, WORLD-04 C", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n, wx = (Cloud(u, v, 10, 3, 3) - 0.5) * 0.17, wy = (Cloud(u, v, 10, 3, 9) - 0.5) * 0.17, edge, a, b; int id = At(lay, x + wx, y + wy, out edge, out a, out b); double pick = Hash(id, 1, 77), tilt = Hash(id, 2, 77) - 0.5, tilt2 = Hash(id, 4, 77) - 0.5, high = Hash(id, 5, 77);
            double fine = Cloud(u, v, 48, 3, 21), broad = Cloud(u, v, 5, 4, 41), worn = Step(0.5, 0.78, Cloud(u, v, 14, 3, 61)), top = Step(0.035, 0.19, edge + (fine - 0.5) * 0.05); Spot s = new Spot(); double[] c = tones[(int)(pick * 5.99)]; s.R = c[0]; s.G = c[1]; s.B = c[2];
            double pits = Step(0.72, 0.86, Cloud(u, v, 60, 2, 5)); s.H = top * 0.13 + (tilt * a + tilt2 * b) * 0.03 * top + high * 0.03 * top + (fine - 0.5) * 0.024 + (broad - 0.5) * 0.03 - pits * 0.014 * top;
            Shade(ref s, 0.86 + 0.28 * broad + (fine - 0.5) * 0.18 + (Hash(id, 9, 5) - 0.5) * 0.16); Shade(ref s, 1 + worn * 0.07); Blend(ref s, soil, (1 - top) * 0.75); double green = (1 - Step(0.02, 0.24, edge)) * Step(0.5, 0.66, Cloud(u, v, 7, 3, 88)); Blend(ref s, moss, green * 0.7); s.Rough = 0.86 - worn * 0.3 * top - 0.08 * high; if (top < 0.5) s.Rough = 0.96; return s;
        });
    }

    static void Brick(string folder, string name, string[] hexes, string mortar, int seed)
    {
        const double n = 7.2; double[][] tones = Array.ConvertAll<string, double[]>(hexes, Hex); double[] lime = Hex(mortar);
        Draw(folder, name, n, "Brick", "hand-made brick with recessed joints, WORLD-04 A and C", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n, wx = (Cloud(u, v, 20, 2, seed) - 0.5) * 0.05, wy = (Cloud(u, v, 20, 2, seed + 5) - 0.5) * 0.04; double yy = ((y + wy) % n + n) % n; int row = (int)(yy / 0.4) % 18; double xx = ((x + wx + (row % 2) * 0.6 + (Hash(row, 0, seed) - 0.5) * 0.1) % n + n) % n; int col = (int)(xx / 1.2) % 6, id = row * 8 + col; double a = xx - col * 1.2, b = yy - row * 0.4, edge = Math.Min(Math.Min(a, 1.2 - a), Math.Min(b, 0.4 - b)) - 0.025;
            double fine = Cloud(u, v, 64, 3, seed + 9), broad = Cloud(u, v, 4, 4, seed + 15), top = Step(0, 0.05, edge + (fine - 0.5) * 0.03), pick = Hash(id, 1, seed); Spot s = new Spot(); double[] c = tones[(int)(pick * (tones.Length - 0.01))]; s.R = c[0]; s.G = c[1]; s.B = c[2]; Shade(ref s, 0.82 + 0.22 * Hash(id, 2, seed) + (fine - 0.5) * 0.24 + (broad - 0.5) * 0.2);
            s.H = top * (0.075 + (Hash(id, 3, seed) - 0.5) * 0.03 + (Hash(id, 4, seed) - 0.5) * 0.03 * (a / 0.6 - 1)) + (fine - 0.5) * 0.02 - Step(0.74, 0.86, Cloud(u, v, 70, 2, seed + 3)) * 0.014; double[] joint = { lime[0] * (0.8 + broad * 0.3), lime[1] * (0.8 + broad * 0.3), lime[2] * (0.8 + broad * 0.3) }; Blend(ref s, joint, 1 - top); Blend(ref s, lime, Step(0.66, 0.9, Cloud(u, v, 6, 4, seed + 60)) * 0.25); s.Rough = 0.9 - top * 0.12 * Hash(id, 6, seed); return s;
        });
    }

    static void Slates(string folder)
    {
        const double n = 6; double[] pale = Hex("#a9b0b2");
        Draw(folder, "RoofSlates", n, "Slate", "overlapping slates in courses, WORLD-04 A mansards", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n; int row = (int)(y / 0.75) % 8; double b = y - row * 0.75; double xx = ((x + (row % 2) * 0.5 + (Hash(row, 1, 3) - 0.5) * 0.16) % n + n) % n; int col = (int)xx % 6, id = row * 8 + col; double a = xx - col, drop = (Hash(id, 3, 12) - 0.5) * 0.08, corner = Math.Max(0, 0.16 - Math.Min(a, 1 - a)), low = 0.69 + drop - corner * 0.9; // the lower edge of this slate
            double fine = Cloud(u, v, 40, 3, 13), layer = Streak(u, v, 10, 60, 19), broad = Cloud(u, v, 4, 4, 23), side = Math.Min(a, 1 - a), on = Step(-0.02, 0.02, low - b) * Step(0, 0.035, side); Spot s = new Spot(); double tone = 0.78 + 0.34 * Hash(id, 1, 12) + (fine - 0.5) * 0.18 + (layer - 0.5) * 0.12 + (broad - 0.5) * 0.18; s.R = pale[0] * tone * (0.96 + 0.1 * Hash(id, 7, 1)); s.G = pale[1] * tone; s.B = pale[2] * tone * (0.96 + 0.1 * Hash(id, 8, 1));
            s.H = on * (0.05 + b * 0.09 + (Hash(id, 2, 12) - 0.5) * 0.03) + (layer - 0.5) * 0.014 + (fine - 0.5) * 0.012; if (on < 0.5) Shade(ref s, 0.6); Blend(ref s, Hex("#8b9270"), Step(0.68, 0.85, Cloud(u, v, 9, 3, 71)) * 0.35); s.Rough = 0.62 + 0.25 * fine + (1 - on) * 0.2; return s;
        });
    }

    static void Planks(string folder)
    {
        const double n = 9; double[][] tones = { Hex("#a9825a"), Hex("#9a7653"), Hex("#b08d66"), Hex("#8d7154"), Hex("#a48464") };
        Draw(folder, "DeckPlanks", n, "WoodPlanks", "weathered deck planks with iron nails, WORLD-04 B freight deck", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n; int row = (int)(y / 0.9) % 10; double b = y - row * 0.9, xx = ((x + Hash(row, 1, 8) * n) % n + n) % n, half = n / 2; int piece = (int)(xx / half) % 2, id = row * 4 + piece; double a = xx - piece * half, edge = Math.Min(Math.Min(b, 0.9 - b), Math.Min(a, half - a)); double du = u + Hash(id, 5, 8), dv = v + (Cloud(u, v, 5, 2, 14) - 0.5) * 0.02;
            double grain = Streak(du, dv, 5, 128, 31 + id % 7) * 0.6 + Streak(du, dv, 14, 256, 37) * 0.4, broad = Cloud(u, v, 4, 4, 51), top = Step(0.012, 0.075, edge), crack = Step(0.8, 0.9, Streak(du, dv, 4, 96, 71 + id % 5)); Spot s = new Spot(); double[] c = tones[(int)(Hash(id, 1, 8) * 4.99)]; s.R = c[0]; s.G = c[1]; s.B = c[2]; Shade(ref s, 0.74 + grain * 0.4 + (broad - 0.5) * 0.24 - crack * 0.25); Blend(ref s, Hex("#8e8a82"), 0.16 + broad * 0.16);
            s.H = top * (0.1 + (Hash(id, 2, 8) - 0.5) * 0.035 - Math.Pow(b / 0.45 - 1, 2) * 0.012) + (grain - 0.5) * 0.022 - crack * 0.02; if (top < 0.5) Shade(ref s, 0.35); s.Rough = 0.8 - 0.1 * grain;
            foreach (double na in new double[] { 0.3, half - 0.3 }) foreach (double nb in new double[] { 0.22, 0.68 }) { double d = Math.Sqrt((a - na) * (a - na) + (b - nb) * (b - nb)); double head = 1 - Step(0.045, 0.06, d); if (head > 0) { Blend(ref s, Hex("#4a4440"), head); s.H += head * 0.012; s.Rough += (0.5 - s.Rough) * head; } else if (d < 0.2) Shade(ref s, 0.84 + 0.8 * d); } return s;
        });
    }

    static void Marble(string folder)
    {
        const double n = 16; double[] pale = Hex("#e4dccb"), warm = Hex("#d3c4a8"), vein = Hex("#a99c89"), inlay = Hex("#8ba09b"), brass = Hex("#b28d52");
        Draw(folder, "MarbleSlabs", n, "Marble", "polished slabs with corner stones and brass strips, WORLD-04 C and WORLD-01 A", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n; int i = (int)(x / 4) % 4, j = (int)(y / 4) % 4, id = j * 8 + i; double a = x - i * 4 - 2, b = y - j * 4 - 2, edge = 2 - Math.Max(Math.Abs(a), Math.Abs(b)), cross = 4 - Math.Abs(a) - Math.Abs(b); double wx = Cloud(u, v, 6, 5, 3) - 0.5, wy = Cloud(u, v, 6, 5, 8) - 0.5, broad = Cloud(u, v, 4, 4, 17), fine = Cloud(u, v, 60, 2, 27);
            double line = Math.Abs(Cloud(u + wx * 0.25 + Hash(id, 1, 2), v + wy * 0.25, 5, 4, 33) - 0.5); double veins = (1 - Step(0, 0.03, line)) * 0.6 * Step(0.4, 0.7, broad); Spot s = new Spot(); bool stone = cross < 0.62; double[] c = stone ? inlay : (i + j) % 2 == 0 ? pale : warm; s.R = c[0]; s.G = c[1]; s.B = c[2]; Shade(ref s, 0.93 + 0.1 * Hash(id, 3, 2) + (broad - 0.5) * 0.14 + (fine - 0.5) * 0.05); if (!stone) Blend(ref s, vein, veins); s.Rough = 0.34 + 0.16 * broad + 0.06 * fine; double top = Step(0.012, 0.05, stone ? Math.Min(0.62 - cross, 9) * 0.7 : Math.Min(edge, (cross - 0.62) * 0.7));
            s.H = top * 0.03 + (broad - 0.5) * 0.02 + (Hash(id, 5, 2) - 0.5) * 0.008; if (top < 0.6) { Blend(ref s, stone || cross < 0.75 ? brass : Hex("#8f8573"), 0.8); s.Rough = stone || cross < 0.75 ? 0.36 : 0.8; } return s;
        });
    }

    // Blades of grass, laid one over the other in every direction.
    static void Lawn(string folder)
    {
        const double n = 8; double[] deep = Hex("#4a5c34"), mid = Hex("#6f8246"), tip = Hex("#a3ae6b"), dry = Hex("#b0a65e"); float[] high = new float[S * S], tone = new float[S * S], along = new float[S * S];
        for (int i = 0; i < 26000; i++)
        {
            double x = Hash(i, 1, 5) * S, y = Hash(i, 2, 5) * S, turn = Hash(i, 3, 5) * Math.PI * 2, bend = (Hash(i, 4, 5) - 0.5) * 0.05, length = 16 + Hash(i, 5, 5) * 26, level = 0.25 + 0.75 * i / 26000; float t = (float)Hash(i, 6, 5);
            for (double d = 0; d < length; d += 0.7) { double wide = 2.3 * (1 - d / length) + 0.5; turn += bend * 0.7; x += Math.Cos(turn) * 0.7; y += Math.Sin(turn) * 0.7; for (double w = -wide; w <= wide; w += 0.7) { int px = Wrap((int)(x - Math.Sin(turn) * w), S), py = Wrap((int)(y + Math.Cos(turn) * w), S), o = py * S + px; float h = (float)(level * (0.55 + 0.45 * d / length) * (1 - 0.4 * Math.Abs(w) / wide)); if (h < high[o]) continue; high[o] = h; tone[o] = t; along[o] = (float)(d / length); } }
        }
        Draw(folder, "LawnGrass", n, "Grass", "short lawn, blade by blade, with dry tips", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n; int o = Math.Min(S - 1, (int)(v * S)) * S + Math.Min(S - 1, (int)(u * S)); double broad = Cloud(u, v, 3, 4, 13), clump = Cloud(u, v, 14, 3, 29), h = high[o]; Spot s = new Spot(); s.R = deep[0]; s.G = deep[1]; s.B = deep[2]; Blend(ref s, mid, Step(0.15, 0.7, h)); Blend(ref s, tip, along[o] * 0.55 * Step(0.4, 0.9, h)); Blend(ref s, dry, (tone[o] > 0.86 ? 0.4 : 0) + Step(0.6, 0.85, broad) * 0.22); Shade(ref s, (0.72 + h * 0.4) * (0.86 + clump * 0.28)); s.H = h * 0.07 + clump * 0.04; s.Rough = 0.94 - 0.12 * h; return s;
        });
    }

    static void Plaster(string folder)
    {
        const double n = 9; double[] c = Hex("#d8cbb0"), bare = Hex("#a8937a");
        Draw(folder, "PlasterWorn", n, "Plaster", "trowelled lime plaster with hairline cracks and worn patches", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n, wx = Cloud(u, v, 5, 4, 3) - 0.5, wy = Cloud(u, v, 5, 4, 7) - 0.5, trowel = Cloud(u + wx * 0.12, v + wy * 0.04, 9, 3, 11), fine = Cloud(u, v, 70, 2, 19), broad = Cloud(u, v, 3, 4, 23), line = Math.Abs(Cloud(u + wx * 0.1, v + wy * 0.1, 4, 5, 37) - 0.5); double crack = (1 - Step(0.001, 0.007, line)) * Step(0.52, 0.68, broad), gone = Step(0.745, 0.78, Cloud(u + wx * 0.05, v, 7, 5, 47));
            Spot s = new Spot(); s.R = c[0]; s.G = c[1]; s.B = c[2]; Shade(ref s, 0.9 + (trowel - 0.5) * 0.16 + (broad - 0.5) * 0.18 + (fine - 0.5) * 0.06); Blend(ref s, bare, gone * 0.55 + crack * 0.6); s.H = trowel * 0.055 + (fine - 0.5) * 0.01 - crack * 0.03 - gone * 0.035; s.Rough = 0.84 + 0.1 * fine; return s;
        });
    }

    // Paint on iron: a little hammered, brushed on by hand, chipped here and there.
    static void Iron(string folder)
    {
        const double n = 5; double[] c = Hex("#8f9894"), chip = Hex("#6d5642");
        Draw(folder, "PaintedIron", n, "Metal", "brushed enamel on wrought iron, WORLD-04 A rails", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n, hammer = Cloud(u, v, 11, 2, 5), brush = Streak(u, v, 7, 110, 9), broad = Cloud(u, v, 3, 4, 13), chipped = Step(0.8, 0.82, Cloud(u, v, 17, 4, 23)); Spot s = new Spot(); s.R = c[0]; s.G = c[1]; s.B = c[2]; Shade(ref s, 0.9 + (broad - 0.5) * 0.2 + (brush - 0.5) * 0.1); Blend(ref s, chip, chipped * 0.65); s.H = hammer * 0.05 + (brush - 0.5) * 0.007 - chipped * 0.014; s.Rough = 0.42 + broad * 0.2 + (brush - 0.5) * 0.12 + chipped * 0.35; return s;
        });
    }

    static void Bronze(string folder)
    {
        const double n = 4; double[] c = Hex("#b0a392"), old = Hex("#6f8f80");
        Draw(folder, "AgedBronze", n, "Metal", "polished bronze with patina in the hollows, WORLD-04 A bronze balls", 1, delegate(double x, double y)
        {
            double u = x / n, v = y / n, dents = Cloud(u, v, 9, 3, 6), scratch = Streak(u, v, 5, 150, 16), broad = Cloud(u, v, 3, 5, 26), patina = Step(0.6, 0.78, Cloud(u, v, 6, 5, 36)); Spot s = new Spot(); s.R = c[0]; s.G = c[1]; s.B = c[2]; Shade(ref s, 0.88 + broad * 0.22 + (scratch - 0.5) * 0.12); Blend(ref s, old, patina * 0.35); s.H = dents * 0.045 + (scratch - 0.5) * 0.006; s.Rough = 0.3 + 0.18 * broad + (scratch - 0.5) * 0.14 + patina * 0.35; return s;
        });
    }

    public static void All(string folder)
    {
        Slabs(folder); Brick(folder, "BrickOldRed", new string[] { "#a3523c", "#964733", "#ad6146", "#85402f", "#9e5a45", "#7a4236" }, "#a48571", 3); Brick(folder, "BrickOldCream", new string[] { "#d8c3a0", "#ccb48f", "#e0cfb0", "#c3a683", "#d2bb9b", "#bea585" }, "#bfae92", 211);
        Slates(folder); Planks(folder); Marble(folder); Lawn(folder); Plaster(folder); Iron(folder); Bronze(folder);
    }
}

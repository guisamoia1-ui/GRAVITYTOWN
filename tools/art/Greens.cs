// Greens: leaves that look like leaves. A crown, a bush or a curtain of ivy is a dark core with cards around it, and every card
// shows one cell of a drawn sheet with cut-out edges: a spray of leaves, hanging ivy, a tuft of grass, a head of blossom. The
// sheet is grey; the vertices bring the colour and the shade, so the green of a whole ward is one mesh and one draw call.
// A bush of cards has fewer triangles than the three balls it replaces. Original drawing; nothing is imported.
// References opened for it: WORLD-04 A (round trees, cypresses, hydrangeas in stone planters, green over the walls) and
// WORLD-04 C (pots at the shop doors). C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public partial class CityKit
{
    public const string Leaves = "Boughs"; // the sheet of real leaves: assets/gravity-town/sheets/boughs.png (tools/blender/boughs.py), four cells in a row
    public const int Spray = 0, Strand = 1, Tuft = 2, Bloom = 3; // names for groups of its cells
    static readonly int[][] Cells = { new int[] { 0, 12, 13 }, new int[] { 11, 11, 11 }, new int[] { 6, 7, 6 }, new int[] { 14, 4, 14 } };
    // The corner (s, t) of a card of the first sheet, two cells in a row, on the sheet of today; `n` chooses among the cells that look alike.
    public static float[] Moved(float s, float t, int n)
    {
        int x = s > 0.5f ? 1 : 0, y = t > 0.5f ? 1 : 0, cell = Cells[y * 2 + x][(n & 0x7fffffff) % 3]; double a = Math.Max(0, Math.Min(1, (s - x * 0.5 - 0.004) / 0.492)), b = Math.Max(0, Math.Min(1, (t - y * 0.5 - 0.004) / 0.492));
        return new float[] { (float)((cell % 4 + 0.008 + a * 0.984) / 4), (float)((cell / 4 + 0.008 + b * 0.984) / 4) };
    }
    public static readonly string[] Fresh = { "#8dbb5c", "#7cae52", "#9cc56a", "#6fa04b" }, Deep = { "#6d9c54", "#5f8f4d", "#7aa65d", "#558146" }, Olive = { "#96ab70", "#889f66", "#a5b680", "#7b925d" },
        Rose = { "#f3b3bd", "#eda1b0", "#f7c6c9", "#e58fa2" }, Gold = { "#efc863", "#e4b650", "#f5d780", "#d6a344" }, Cypress = { "#6c9161", "#5f8557", "#789b6a", "#55784e" };

    uint dice = 90121; // of their own, so that every window and flower pot stays as it was drawn before
    double Roll() { dice = dice * 1664525u + 1013904223u; return (dice >> 8) / 16777216.0; }
    double Roll(double a, double b) { return a + (b - a) * Roll(); }

    static byte[] Rgb(string hex, double t) { byte[] c = new byte[4]; for (int i = 0; i < 3; i++) c[i] = (byte)Math.Max(0, Math.Min(255, Math.Round(Convert.ToByte(hex.Substring(1 + i * 2, 2), 16) * t))); c[3] = 255; return c; }
    static double[] Cross(double[] a, double[] b) { return V(a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]); }

    GltfMesh Cards() { GltfMesh mesh; if (!Meshes.TryGetValue(Leaves, out mesh)) { mesh = new GltfMesh(); mesh.HasColor = true; Meshes[Leaves] = mesh; } return mesh; }

    // One card. `light` is the direction it is lit from as if it were part of a round crown; low..high is the shade from its
    // lower to its upper edge; t0..t1 the part of the cell from top to bottom.
    public void Card(int cell, double[] at, double[] right, double[] up, double hu, double hv, double[] light, string hex, double low, double high, double t0, double t1)
    {
        GltfMesh mesh = Cards(); int first = mesh.Positions.Count; byte[] bottom = Rgb(hex, low), top = Rgb(hex, high); double[] n = Unit(light); cell = Cells[cell][first / 4 % 3];
        for (int i = 0; i < 4; i++)
        {
            double a = i == 0 || i == 3 ? -1 : 1, b = i < 2 ? -1 : 1; tint = b < 0 ? bottom : top;
            double s = (cell % 4 + 0.008 + (a + 1) / 2 * 0.984) / 4, t = (cell / 4 + 0.008 + (b < 0 ? t1 : t0) * 0.984) / 4;
            Add(mesh, V(at[0] + right[0] * a * hu + up[0] * b * hv, at[1] + right[1] * a * hu + up[1] * b * hv, at[2] + right[2] * a * hu + up[2] * b * hv), n, s, t);
        }
        mesh.Triangles.Add(new int[] { first, first + 1, first + 2 }); mesh.Triangles.Add(new int[] { first, first + 2, first + 3 });
    }

    static string CoreOf(string[] palette) { return palette == Rose ? "#8a4d5e" : palette == Gold ? "#a87d34" : palette == Olive ? "#5f6b48" : palette == Cypress ? "#35502f" : palette == Deep ? "#3b5a33" : "#4b6b31"; }

    // Cards all around an egg, over a dark core: the crown of a tree, a clipped hedge, a bush.
    public void Crown(double u, double v, double w, double ru, double rv, double rw, int count, double size, string[] palette, double core)
    {
        if (core > 0) { bool small = Small; Small = false; Colour(CoreOf(palette)); core *= 0.84; Ball(Paint, u, v, w, ru * core, rv * core, rw * core, 7, 5); Small = small; }
        for (int i = 0; i < count; i++)
        {
            double y = 1 - 2 * (i + 0.5) / count, h = Math.Sqrt(Math.Max(0, 1 - y * y)), g = i * 2.39996 + Roll(-0.35, 0.35), k = Roll(0.78, 1.04);
            double[] d = V(Math.Cos(g) * h, y, Math.Sin(g) * h), at = V(u + d[0] * ru * k, v + d[1] * rv * k, w + d[2] * rw * k);
            double[] face = Unit(V(d[0] + Roll(-0.7, 0.7), d[1] + Roll(-0.5, 0.7), d[2] + Roll(-0.7, 0.7))), help = Math.Abs(face[1]) > 0.9 ? V(1, 0, 0) : V(0, 1, 0), a = Unit(Cross(help, face)), b = Cross(face, a);
            double turn = Roll(0, 6.283), c = Math.Cos(turn), s = Math.Sin(turn), z = size * Roll(0.85, 1.2), shade = 0.62 + 0.38 * Math.Min(1, (y + 1) * 0.62);
            Card(Spray, at, V(a[0] * c + b[0] * s, a[1] * c + b[1] * s, a[2] * c + b[2] * s), V(b[0] * c - a[0] * s, b[1] * c - a[1] * s, b[2] * c - a[2] * s), z, z, V(d[0], d[1] + 0.35, d[2]), palette[i % palette.Length], shade * 0.94, shade, 0, 1);
        }
    }

    // Heads of blossom on the outside of a bush.
    public void Blossoms(double u, double v, double w, double r, int count, double size, string hex)
    {
        for (int i = 0; i < count; i++)
        {
            double g = i * 2.39996 + Roll(0, 0.8), y = Roll(0.15, 0.95), h = Math.Sqrt(1 - y * y); double[] d = V(Math.Cos(g) * h, y, Math.Sin(g) * h), help = Math.Abs(d[1]) > 0.9 ? V(1, 0, 0) : V(0, 1, 0), a = Unit(Cross(help, d)), b = Cross(d, a);
            double z = size * Roll(0.8, 1.15); Card(Bloom, V(u + d[0] * r * 1.06, v + d[1] * r * 0.95, w + d[2] * r * 1.06), a, b, z, z, V(d[0], d[1] + 0.3, d[2]), hex, Roll(0.86, 0.96), 1, 0, 1);
        }
    }

    // Leaves with a few flowers, on something that is already there.
    public void Bush(double u, double v, double w, double r, string flower)
    {
        for (int i = (r > 0.7 ? 4 : 3) * 3 + (flower == null ? 0 : 8); i > 0; i--) Next(); // the draws that the balls took
        Crown(u, v + r * 0.5, w, r * 0.82, r * 0.68, r * 0.82, r > 1.2 ? 15 : r > 0.7 ? 11 : 7, r * (r > 0.7 ? 0.62 : 0.74), Fresh, 0.8);
        if (flower != null) Blossoms(u, v + r * 0.5, w, r * 0.86, r > 1.2 ? 8 : r > 0.7 ? 6 : 4, r * 0.33, flower);
    }

    // Ivy that hangs down a wall, in two layers: the longer one lies on the stone, the shorter one stands off it.
    public void Ivy(double u, double v, double w, double drop, double wide)
    {
        for (int i = (int)Math.Ceiling(drop / 0.7); i > 0; i--) Next();
        double[] right = V(1, 0, 0), up = V(0, 1, 0), light = V(0, 0.45, 1);
        for (int layer = 0; layer < 2; layer++)
        {
            double long_ = drop * (layer == 0 ? 1 : 0.62), half = (wide * 0.5 + 0.45) * (layer == 0 ? 1 : 0.72), at = v + 0.35, off = w + 0.1 + layer * 0.24, mid = u + Roll(-0.25, 0.25) * wide * layer;
            string hex = (layer == 0 ? Deep : Fresh)[(int)(Roll() * 3.99)];
            while (long_ > half * 3) { double part = half * 1.5; Card(Strand, V(mid, at - part / 2, off), right, up, half, part / 2, light, hex, 0.86, 0.95, 0.06, 0.5); at -= part * 0.94; long_ -= part * 0.94; }
            Card(Strand, V(mid, at - long_ / 2, off + 0.03), right, up, half, long_ / 2, light, hex, 0.8, 0.96, 0.02, 1);
        }
    }

    public double Lot(double a, double b) { return Roll(a, b); }

    // A sheet of one colour that is more or less see-through at its corners.
    public void Veil(string material, byte[] colour, double[][] points, double[] cover)
    {
        GltfMesh mesh; if (!Meshes.TryGetValue(material, out mesh)) { mesh = new GltfMesh(); mesh.HasColor = mesh.HasAlpha = true; Meshes[material] = mesh; }
        double[] n = Normal(points[0], points[1], points[2]); int first = mesh.Positions.Count;
        for (int i = 0; i < points.Length; i++) { tint = new byte[] { colour[0], colour[1], colour[2], (byte)Math.Round(Math.Max(0, Math.Min(1, cover[i])) * 255) }; Add(mesh, points[i], n, 0, 0); }
        // cut along the diagonal that joins the more equal corners
        if (points.Length == 4 && Math.Abs(cover[1] - cover[3]) < Math.Abs(cover[0] - cover[2])) { mesh.Triangles.Add(new int[] { first + 1, first + 2, first + 3 }); mesh.Triangles.Add(new int[] { first + 1, first + 3, first }); }
        else for (int i = 1; i + 1 < points.Length; i++) mesh.Triangles.Add(new int[] { first, first + i, first + i + 1 });
    }

    // Three crossed tufts of grass.
    public void Grass(double u, double v, double w, double size, string[] palette)
    {
        for (int i = 0; i < 3; i++) { double g = i * Math.PI / 3 + Roll(-0.3, 0.3); Card(Tuft, V(u, v + size * 0.42, w), V(Math.Cos(g), 0, Math.Sin(g)), V(0, 1, 0), size * 0.62, size * 0.5, V(0, 1, 0.2), palette[(int)(Roll() * 3.99)], 0.66, 1, 0, 1); }
    }

    // A trunk with its branches, as deep as the crown needs them. Returns the top of the trunk.
    public double[] Trunk(double u, double v, double w, double tall, double r, double spread, int branches)
    {
        double lean = Roll(-0.06, 0.06) * tall; double[] a = V(u, v, w), b = V(u + lean * 0.4, v + tall * 0.42, w - lean * 0.3), c = V(u + lean, v + tall * 0.78, w - lean * 0.6);
        Tube(Wood, a, V(u + lean * 0.05, v + tall * 0.07, w), r * 1.55, r * 1.02, 9, false); Tube(Wood, V(u + lean * 0.05, v + tall * 0.07, w), b, r * 1.02, r * 0.78, 9, false); Tube(Wood, b, c, r * 0.78, r * 0.52, 8, false);
        for (int i = 0; i < branches; i++) { double g = i * 6.283 / branches + Roll(-0.4, 0.4), h = 0.5 + 0.28 * i / branches; double[] from = V(u + lean * h, v + tall * (h + 0.02), w - lean * h * 0.6), mid = V(from[0] + Math.Cos(g) * spread * 0.5, from[1] + tall * 0.2, from[2] + Math.Sin(g) * spread * 0.5), to = V(from[0] + Math.Cos(g) * spread, from[1] + tall * 0.36, from[2] + Math.Sin(g) * spread); Tube(Wood, from, mid, r * 0.42, r * 0.3, 6, false); Tube(Wood, mid, to, r * 0.3, r * 0.12, 6, false); }
        return c;
    }
}

public static class LeafArt
{
    const int Cell = 512; // drawn at twice the size at which it is used

    static GraphicsPath Leaf(double x, double y, double length, double wide, double angle)
    {
        GraphicsPath p = new GraphicsPath(); double c = Math.Cos(angle), s = Math.Sin(angle); Func<double, double, PointF> at = delegate(double u, double v) { return new PointF((float)(x + c * u - s * v), (float)(y + s * u + c * v)); };
        p.AddBezier(at(0, 0), at(length * 0.25, wide), at(length * 0.7, wide * 0.8), at(length, 0)); p.AddBezier(at(length, 0), at(length * 0.7, -wide * 0.8), at(length * 0.25, -wide), at(0, 0)); p.CloseFigure(); return p;
    }

    static void DrawLeaf(Graphics g, double x, double y, double length, double wide, double angle, double grey)
    {
        using (GraphicsPath path = Leaf(x, y, length, wide, angle))
        {
            PointF a = new PointF((float)(x - Math.Sin(angle) * wide), (float)(y + Math.Cos(angle) * wide)), b = new PointF((float)(x + Math.Sin(angle) * wide), (float)(y - Math.Cos(angle) * wide)); int lo = Clamp(grey * 0.78), hi = Clamp(grey * 1.06);
            using (LinearGradientBrush brush = new LinearGradientBrush(a, b, Color.FromArgb(255, lo, lo, lo), Color.FromArgb(255, hi, hi, hi))) { brush.WrapMode = WrapMode.TileFlipXY; g.FillPath(brush, path); }
            int edge = Clamp(grey * 0.62), rib = Clamp(grey * 1.18);
            using (Pen pen = new Pen(Color.FromArgb(120, edge, edge, edge), 2f)) g.DrawPath(pen, path); using (Pen pen = new Pen(Color.FromArgb(170, rib, rib, rib), 2f)) g.DrawLine(pen, (float)x, (float)y, (float)(x + Math.Cos(angle) * length * 0.88), (float)(y + Math.Sin(angle) * length * 0.88));
        }
    }
    static int Clamp(double v) { return (int)Math.Max(0, Math.Min(255, v)); }

    static Bitmap Draw(Action<Graphics, Random> paint, int seed)
    {
        Bitmap image = new Bitmap(Cell, Cell, PixelFormat.Format32bppArgb); using (Graphics g = Graphics.FromImage(image)) { g.SmoothingMode = SmoothingMode.AntiAlias; g.PixelOffsetMode = PixelOffsetMode.HighQuality; g.Clear(Color.FromArgb(0, 120, 120, 120)); paint(g, new Random(seed)); } return image;
    }

    static void PaintSpray(Graphics g, Random r)
    {
        for (int i = 0; i < 118; i++)
        {
            double t = i / 118.0, a = r.NextDouble() * 6.283, d = Math.Sqrt(r.NextDouble()) * (188 - 58 * t), length = 58 + r.NextDouble() * 34, x = 256 + Math.Cos(a) * d, y = 256 + Math.Sin(a) * d, turn = a + (r.NextDouble() - 0.5) * 2.0;
            DrawLeaf(g, x - Math.Cos(turn) * length * 0.4, y - Math.Sin(turn) * length * 0.4, length, length * 0.36, turn, 118 + 122 * t + (r.NextDouble() - 0.5) * 34);
        }
    }

    static void PaintStrands(Graphics g, Random r)
    {
        for (int layer = 0; layer < 2; layer++) for (int n = 0; n < 8; n++)
        {
            double x = 34 + n * 63 + (r.NextDouble() - 0.5) * 34, end = layer == 0 ? 210 + r.NextDouble() * 120 : (n % 3 == 0 ? 490 : 300 + r.NextDouble() * 150), sway = r.NextDouble() * 6.28;
            using (Pen pen = new Pen(Color.FromArgb(255, 96, 92, 86), 4f)) { PointF last = new PointF((float)x, 0); for (double y = 12; y < end - 16; y += 12) { PointF now = new PointF((float)(x + Math.Sin(y / 62 + sway) * 9), (float)y); g.DrawLine(pen, last, now); last = now; } }
            for (double y = 4; y < end; y += 17)
            {
                double fade = 1 - 0.42 * y / end, side = r.NextDouble() < 0.5 ? -1 : 1, length = (30 + r.NextDouble() * 18) * fade + 6, turn = Math.PI / 2 - side * (0.45 + r.NextDouble() * 0.85), px = x + Math.Sin(y / 62 + sway) * 9;
                DrawLeaf(g, px, y, length, length * 0.44, turn, 130 + layer * 52 + r.NextDouble() * 56); if (y < end * 0.6) DrawLeaf(g, px, y + 7, length * 0.86, length * 0.4, Math.PI / 2 + side * (0.4 + r.NextDouble() * 0.8), 142 + layer * 48 + r.NextDouble() * 48);
            }
        }
    }

    static void PaintTuft(Graphics g, Random r)
    {
        for (int i = 0; i < 74; i++)
        {
            double t = i / 74.0, x = 256 + (r.NextDouble() - 0.5) * 190, lean = (x - 256) / 95 * 0.55 + (r.NextDouble() - 0.5) * 0.5, tall = 250 + r.NextDouble() * 225 - Math.Abs(x - 256) * 0.7, wide = 6 + r.NextDouble() * 5; int grey = Clamp(120 + 110 * t + (r.NextDouble() - 0.5) * 40);
            using (GraphicsPath p = new GraphicsPath()) { PointF tip = new PointF((float)(x + lean * tall), (float)(510 - tall)); p.AddBezier(new PointF((float)(x - wide), 511), new PointF((float)(x - wide), (float)(510 - tall * 0.5)), new PointF((float)(x + lean * tall * 0.4 - wide * 0.5), (float)(510 - tall * 0.8)), tip); p.AddBezier(tip, new PointF((float)(x + lean * tall * 0.4 + wide * 0.5), (float)(510 - tall * 0.78)), new PointF((float)(x + wide), (float)(510 - tall * 0.5)), new PointF((float)(x + wide), 511)); p.CloseFigure(); using (SolidBrush b = new SolidBrush(Color.FromArgb(255, grey, grey, grey))) g.FillPath(b, p); }
        }
    }

    static void PaintBloom(Graphics g, Random r)
    {
        for (int i = 0; i < 74; i++)
        {
            double t = i / 74.0, a = r.NextDouble() * 6.283, d = Math.Sqrt(r.NextDouble()) * (196 - 40 * t), x = 256 + Math.Cos(a) * d, y = 256 + Math.Sin(a) * d, size = 30 + r.NextDouble() * 12, turn = r.NextDouble() * 1.57, grey = 176 + 70 * t + (r.NextDouble() - 0.5) * 26;
            for (int k = 0; k < 4; k++) { double q = turn + k * 1.5708; DrawPetal(g, x, y, size, q, grey - (k % 2) * 10); }
            using (SolidBrush b = new SolidBrush(Color.FromArgb(255, 176, 170, 140))) g.FillEllipse(b, (float)x - 5, (float)y - 5, 10, 10);
        }
    }
    static void DrawPetal(Graphics g, double x, double y, double size, double angle, double grey)
    {
        double cx = x + Math.Cos(angle) * size * 0.52, cy = y + Math.Sin(angle) * size * 0.52; int v = Clamp(grey), e = Clamp(grey * 0.8); GraphicsState s = g.Save(); g.TranslateTransform((float)cx, (float)cy); g.RotateTransform((float)(angle * 180 / Math.PI));
        using (SolidBrush b = new SolidBrush(Color.FromArgb(255, v, v, v))) g.FillEllipse(b, (float)(-size * 0.52), (float)(-size * 0.46), (float)(size * 1.04), (float)(size * 0.92)); using (Pen p = new Pen(Color.FromArgb(90, e, e, e), 2f)) g.DrawEllipse(p, (float)(-size * 0.52), (float)(-size * 0.46), (float)(size * 1.04), (float)(size * 0.92)); g.Restore(s);
    }

    // The sheet for the client (ArtDecoder.texture): tag GTT2, width, height, then one byte for a pixel with 5 bits of grey over 3 bits
    // of cover; after a pixel without cover follows how many of the same come in a row, up to 255.
    public static byte[] Encode() { return Encode(Sheet()); }
    public static byte[] Encode(byte[] png)
    {
        using (MemoryStream file = new MemoryStream(png)) using (Bitmap image = new Bitmap(file))
        {
            int w = image.Width, h = image.Height; BitmapData bits = image.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); byte[] px = new byte[w * h * 4]; Marshal.Copy(bits.Scan0, px, 0, px.Length); image.UnlockBits(bits);
            MemoryStream stream = new MemoryStream(); BinaryWriter o = new BinaryWriter(stream); o.Write(System.Text.Encoding.ASCII.GetBytes("GTT2")); o.Write((ushort)w); o.Write((ushort)h); Func<int, byte> code = delegate(int i) { return (byte)((int)Math.Round(px[i * 4] / 255.0 * 31) << 3 | (int)Math.Round(px[i * 4 + 3] / 255.0 * 7)); };
            for (int i = 0; i < w * h; ) { byte c = code(i); o.Write(c); if ((c & 7) != 0) { i++; continue; } int run = 1; while (run < 255 && i + run < w * h && code(i + run) == c) run++; o.Write((byte)run); i += run; }
            o.Flush(); return stream.ToArray();
        }
    }

    // The four cells, half their drawn size, with the grey of the leaves carried out into the empty pixels: no dark rim remains.
    public static byte[] Sheet()
    {
        Bitmap[] cells = { Draw(PaintSpray, 11), Draw(PaintStrands, 23), Draw(PaintTuft, 5), Draw(PaintBloom, 17) }; const int size = 512, half = size / 2; byte[] all = new byte[size * size * 4];
        for (int n = 0; n < 4; n++)
        {
            BitmapData bits = cells[n].LockBits(new Rectangle(0, 0, Cell, Cell), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); byte[] px = new byte[Cell * Cell * 4]; Marshal.Copy(bits.Scan0, px, 0, px.Length); cells[n].UnlockBits(bits); cells[n].Dispose();
            double[] grey = new double[half * half], cover = new double[half * half];
            for (int y = 0; y < half; y++) for (int x = 0; x < half; x++) { double sum = 0, a = 0; for (int k = 0; k < 4; k++) { int i = ((y * 2 + k / 2) * Cell + x * 2 + k % 2) * 4; sum += px[i] * px[i + 3]; a += px[i + 3]; } grey[y * half + x] = a > 0 ? sum / a : -1; cover[y * half + x] = a / 4; }
            for (int round = 0; round < 14; round++) { double[] next = (double[])grey.Clone(); for (int y = 0; y < half; y++) for (int x = 0; x < half; x++) { if (grey[y * half + x] >= 0) continue; double sum = 0; int c = 0; for (int k = 0; k < 9; k++) { int u = x + k % 3 - 1, v = y + k / 3 - 1; if (u < 0 || v < 0 || u >= half || v >= half || grey[v * half + u] < 0) continue; sum += grey[v * half + u]; c++; } if (c > 0) next[y * half + x] = sum / c; } grey = next; }
            for (int y = 0; y < half; y++) for (int x = 0; x < half; x++) { int i = ((y + n / 2 * half) * size + x + n % 2 * half) * 4; double v = grey[y * half + x]; byte b = (byte)Clamp(v < 0 ? 170 : v); all[i] = all[i + 1] = all[i + 2] = b; all[i + 3] = (byte)Clamp((cover[y * half + x] - 40) * 1.35); }
        }
        using (Bitmap image = new Bitmap(size, size, PixelFormat.Format32bppArgb)) using (MemoryStream stream = new MemoryStream()) { BitmapData bits = image.LockBits(new Rectangle(0, 0, size, size), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); Marshal.Copy(all, 0, bits.Scan0, all.Length); image.UnlockBits(bits); image.Save(stream, ImageFormat.Png); return stream.ToArray(); }
    }
}

public static partial class OldUptown
{
    // --- trees by species (D-ART-05: varied species and colours, not one round tree everywhere) ----------------------

    static readonly Dictionary<string, string[]> Groves = new Dictionary<string, string[]>
    {
        { "GRAVITY_TOWN", new string[] { "TreeRose", "TreeDeep", "Tree", "TreeOlive", "TreeRose", "TreeCypress" } },
        { "OLD_UPTOWN", new string[] { "Tree", "TreeDeep", "Tree", "TreeGold" } }, { "UPPER_DISTRICT", new string[] { "TreeGold", "TreeOlive", "Tree", "TreeCypress" } },
        { "HANGING_GARDENS", new string[] { "TreeRose", "TreeDeep", "TreeOlive", "TreeCypress", "TreeRose" } }, { "CLOUD_HARBOR", new string[] { "TreeOlive", "TreeCypress", "TreeDeep" } }, { "SKY_CAPITAL", new string[] { "TreeClipped", "TreeCypress", "TreeRose", "TreeClipped" } }
    };
    // Which tree a plan means with "Tree" at this place: the same place always gets the same one, and its collider is that of any tree.
    public static string TreeAt(string district, double[] p)
    {
        string[] of; if (!Groves.TryGetValue(district, out of)) return "Tree"; int n = Math.Abs((int)Math.Round(p[0] / 7) * 7 + (int)Math.Round(p[2] / 9) * 5 + (int)Math.Round(p[1] / 12) * 3); return of[n % of.Length];
    }

    // The crown and the trunk of a tree whose foot stands at (x, y, z); `size` 1 is about 14 studs tall.
    static void TreeOf(CityKit k, string kind, double x, double y, double z, double size)
    {
        double s = size;
        if (kind == "TreeCypress") // a dark flame
        {
            k.Trunk(x, y, z, 5 * s, 0.42 * s, 0.4, 0); double tall = 15.5 * s;
            k.Colour("#35502f"); for (int i = 0; i < 3; i++) { double v = 0.16 + i * 0.22, r = new double[] { 1.35, 1.5, 1.0 }[i] * s; k.Ball(CityKit.Paint, x, y + tall * v + 1.2 * s, z, r * 0.52, tall * 0.15, r * 0.52, 6, 5); }
            for (int i = 0; i < 6; i++) { double v = i / 5.6, r = new double[] { 1.3, 1.7, 1.6, 1.25, 0.85, 0.35 }[i] * s; k.Crown(x, y + (2.4 + v * 12.6) * s, z, r, 1.7 * s, r, 17 - i * 2, (1.15 - i * 0.12) * s, CityKit.Cypress, 0); }
            return;
        }
        if (kind == "TreeClipped") // a clipped ball on a bare stem, as in a formal garden
        {
            k.Tube(CityKit.Wood, V(x, y, z), V(x, y + 8 * s, z), 0.36 * s, 0.26 * s, 9, false); k.Colour("#3b5a33"); k.Ball(CityKit.Paint, x, y + 9.6 * s, z, 1.75 * s, 1.65 * s, 1.75 * s, 8, 6); k.Crown(x, y + 9.6 * s, z, 2.55 * s, 2.4 * s, 2.55 * s, 46, 0.95 * s, CityKit.Deep, 0);
            k.Colour("#3b5a33"); k.Ball(CityKit.Paint, x, y + 5.2 * s, z, 0.85 * s, 0.55 * s, 0.85 * s, 7, 5); k.Crown(x, y + 5.2 * s, z, 1.35 * s, 0.9 * s, 1.35 * s, 16, 0.75 * s, CityKit.Deep, 0); return;
        }
        string[] tones = kind == "TreeRose" ? CityKit.Rose : kind == "TreeGold" ? CityKit.Gold : kind == "TreeOlive" ? CityKit.Olive : kind == "TreeDeep" ? CityKit.Deep : CityKit.Fresh; string dark = kind == "TreeRose" ? "#8a4d5e" : kind == "TreeGold" ? "#a87d34" : kind == "TreeOlive" ? "#5f6b48" : kind == "TreeDeep" ? "#3b5a33" : "#4b6b31";
        bool wide = kind == "TreeOlive" || kind == "TreeRose"; double high = (wide ? 8.4 : kind == "TreeDeep" ? 10.8 : 9.6) * s; double[] top = k.Trunk(x, y, z, high, (wide ? 0.6 : 0.52) * s, (wide ? 3.2 : 2.6) * s, wide ? 5 : 4);
        // clumps of leaves at the ends of the branches, one on the crown; between them one sees the sky and the wood
        int n = wide ? 6 : 5; double out_ = (wide ? 3.2 : 2.4) * s, tallest = kind == "TreeDeep" ? 1.25 : 1;
        for (int i = 0; i <= n; i++)
        {
            double g = i * 2 * Math.PI / n + 0.5, d = i == n ? 0 : out_ * k.Lot(0.82, 1.15), r = (i == n ? 2.5 : k.Lot(1.75, 2.3)) * s, h = high * 0.98 + (i == n ? 2.1 * tallest : k.Lot(-0.5, 0.8)) * s; double cx = top[0] + Math.Cos(g) * d, cz = top[2] + Math.Sin(g) * d;
            k.Colour(dark); k.Ball(CityKit.Paint, cx, y + h, cz, r * 0.48, r * 0.36, r * 0.48, 6, 5); k.Crown(cx, y + h, cz, r, r * 0.76 * tallest, r, i == n ? 24 : 18, 1.12 * s, tones, 0);
        }
    }

    // A palm: a ringed stem and fronds that arch out and down.
    static void PalmOf(CityKit k, double x, double y, double z, double tall, double size)
    {
        k.Tube(CityKit.Wood, V(x, y, z), V(x + tall * 0.03, y + tall * 0.5, z), 0.42 * size, 0.3 * size, 8, false); k.Tube(CityKit.Wood, V(x + tall * 0.03, y + tall * 0.5, z), V(x + tall * 0.08, y + tall, z), 0.3 * size, 0.24 * size, 8, false); double cx = x + tall * 0.08, cy = y + tall;
        for (int i = 0; i < 11; i++)
        {
            double g = i * 2.4, lift = i < 5 ? 0.75 : 0.25, c = Math.Cos(g), s = Math.Sin(g), l = (i < 5 ? 2.0 : 2.5) * size; double[] side = V(-s, 0, c), up = V(c * (1 - lift * 0.4), lift, s * (1 - lift * 0.4)); double q = Math.Sqrt(up[0] * up[0] + up[1] * up[1] + up[2] * up[2]); up = V(up[0] / q, up[1] / q, up[2] / q); double[] down = V(c * 0.8, -0.6, s * 0.8);
            k.Card(CityKit.Tuft, V(cx + up[0] * l * 0.5, cy + up[1] * l * 0.5, z + up[2] * l * 0.5), side, up, l * 0.62, l * 0.55, V(c * 0.4, 1, s * 0.4), CityKit.Fresh[i % 4], 0.7, 1, 0.12, 1);
            k.Card(CityKit.Tuft, V(cx + up[0] * l * 0.98 + down[0] * l * 0.38, cy + up[1] * l * 0.98 + down[1] * l * 0.38, z + up[2] * l * 0.98 + down[2] * l * 0.38), side, down, l * 0.62, l * 0.45, V(c * 0.6, 0.8, s * 0.6), CityKit.Deep[i % 4], 0.85, 0.95, 0, 0.75);
        }
    }

    // Green over a coping: a cushion on the edge and curtains of ivy below it.
    static void Overhang(CityKit k, double u, double top, double w, double wide, double drop)
    {
        for (double a = -wide / 2; a <= wide / 2 + 0.01; a += 1.7) { double r = k.Lot(0.7, 1.05); k.Crown(u + a, top + 0.25, w - 0.1, r * 1.35, r * 0.62, r * 0.95, 7, 0.72 * r + 0.25, a > 0 ? CityKit.Fresh : CityKit.Olive, 0); }
        k.Ivy(u, top + 0.1, w + 0.05, drop, wide + 0.6); if (wide > 3) k.Ivy(u + k.Lot(-0.35, 0.35) * wide, top + 0.1, w + 0.22, drop * k.Lot(0.4, 0.75), wide * 0.5);
    }

    // --- contact shade ----------------------------------------------------------------------------------------------------
    // The dark that gathers where a thing stands on the ground and under an eave: a thin sheet whose edges fade out, so
    // that a crate, a tree or a house rests on its square instead of floating over it. One mesh for each model or ward.

    const string Shade = "Shade"; static readonly byte[] Dusk = { 46, 36, 34 };

    // Flat, facing up: dark inside u0..u1 x w0..w1 and nothing `fade` beyond.
    static void Blot(CityKit k, double u0, double w0, double u1, double w1, double v, double fade, double dark)
    {
        double[] us = { u0 - fade, u0, u1, u1 + fade }, ws = { w0 - fade, w0, w1, w1 + fade };
        for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) if (i != 1 || j != 1) { double[][] p = { V(us[i], v, ws[j + 1]), V(us[i + 1], v, ws[j + 1]), V(us[i + 1], v, ws[j]), V(us[i], v, ws[j]) }; bool[] on = { i == 1 && j == 0 || i == 1 && j == 1 || i == 2 && false, false, false, false }; for (int c = 0; c < 4; c++) { int a = c == 0 || c == 3 ? i : i + 1, b = c < 2 ? j + 1 : j; on[c] = (a == 1 || a == 2) && (b == 1 || b == 2); } k.Veil(Shade, Dusk, p, new double[] { on[0] ? dark : 0, on[1] ? dark : 0, on[2] ? dark : 0, on[3] ? dark : 0 }); }
        k.Veil(Shade, Dusk, new double[][] { V(u0, v, w1), V(u1, v, w1), V(u1, v, w0), V(u0, v, w0) }, new double[] { dark, dark, dark, dark });
    }

    // Under a module: over the box of what of it touches the ground.
    static void Ground(CityKit k)
    {
        double[] lo = { 1e9, 1e9 }, hi = { -1e9, -1e9 }; double top = -1e9; foreach (KeyValuePair<string, GltfMesh> e in k.Meshes) { if (e.Key == CityKit.Leaves) continue; foreach (float[] p in e.Value.Positions) { top = Math.Max(top, p[1]); if (p[1] > 0.6 || p[1] < -0.5) continue; lo[0] = Math.Min(lo[0], p[0]); hi[0] = Math.Max(hi[0], p[0]); lo[1] = Math.Min(lo[1], p[2]); hi[1] = Math.Max(hi[1], p[2]); } }
        double wide = Math.Min(hi[0] - lo[0], hi[1] - lo[1]); if (hi[0] < lo[0] || wide < 0.3 || hi[0] - lo[0] > 40 || hi[1] - lo[1] > 40) return; KitFrame f = k.F; k.F = KitFrame.Facing(0, 0, 0, 0, false); double fade = Math.Min(1.6, 0.5 + top * 0.12); Blot(k, lo[0] + 0.1, lo[1] + 0.1, hi[0] - 0.1, hi[1] - 0.1, 0.06, fade, 0.5); k.F = f;
    }

    // Along the foot of a wall, on whatever floor lies there; a strip that finds none is left out.
    static void FootShade(CityKit k, WardPlan plan)
    {
        List<WardPiece> floors = plan.Pieces.FindAll(delegate(WardPiece p) { return p.Kind == "FLOOR" && p.Look != "lawn" || p.Kind == "RAMP" && !p.More.ContainsKey("stairs"); }); KitFrame world = KitFrame.Facing(0, 0, 0, 0, false);
        foreach (WardPiece p in plan.Pieces)
        {
            bool wall = p.Kind == "HOUSE" || p.Kind == "WALL" || p.Kind == "BOX" && (p.Look == "pillar" || p.Look == "column" || p.Look == "attic" || p.Look == "planter" || p.Look == "counter" || p.Look == "storey" || p.Look == "block") || p.Kind == "RAIL" && p.Tall == 0; if (!wall || p.F.U[1] < 0.99) continue; double wide = p.Kind == "RAIL" ? 1.1 : Math.Min(3.4, 1 + p.Y * 0.35), dark = p.Kind == "RAIL" ? 0.34 : 0.46;
            for (int side = 0; side < 4; side++)
            {
                double half = side % 2 == 0 ? p.X : p.Z, out_ = side % 2 == 0 ? p.Z : p.X, a = side * Math.PI / 2; if (half < 0.6) continue; double[] n = V(Math.Sin(a), 0, Math.Cos(a)), r = V(Math.Cos(a), 0, -Math.Sin(a)); int parts = Math.Max(1, (int)Math.Round(half * 2 / 7));
                for (int i = 0; i < parts; i++)
                {
                    double u0 = -half + half * 2 * i / parts, u1 = -half + half * 2 * (i + 1) / parts, mid = (u0 + u1) / 2; double[] foot = p.F.Point(V(r[0] * mid + n[0] * (out_ + wide * 0.5), -p.Y, r[2] * mid + n[2] * (out_ + wide * 0.5))); double best = double.NaN; WardPiece on = null;
                    foreach (WardPiece f in floors) { double? t = WardPlan.TopAt(f, foot[0], foot[2]); if (t == null || t < foot[1] - 0.7 || t > foot[1] + 2.4) continue; if (double.IsNaN(best) || t > best) { best = t.Value; on = f; } } if (on == null) continue;
                    double[][] q = { V(r[0] * u0 + n[0] * (out_ + wide), 0, r[2] * u0 + n[2] * (out_ + wide)), V(r[0] * u1 + n[0] * (out_ + wide), 0, r[2] * u1 + n[2] * (out_ + wide)), V(r[0] * u1 + n[0] * (out_ - 0.2), 0, r[2] * u1 + n[2] * (out_ - 0.2)), V(r[0] * u0 + n[0] * (out_ - 0.2), 0, r[2] * u0 + n[2] * (out_ - 0.2)) };
                    bool whole = true; for (int c = 0; c < 4; c++) { double[] g = p.F.Point(q[c]); double? t = WardPlan.TopAt(on, g[0], g[2]); if (t == null) { double slope = best; t = c < 2 ? (double?)null : slope; if (t == null) { whole = false; break; } } q[c] = V(g[0], t.Value + 0.075, g[2]); } if (!whole) continue; k.F = world; k.Veil(Shade, Dusk, q, new double[] { 0, 0, dark, dark });
                }
            }
        }
    }
}

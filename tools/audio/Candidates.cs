// Candidates: the sounds of the first inversion (GT-M03 / S01) computed from nothing but arithmetic, as a proposal to listen to.
// No recording, no library, no generator of somebody else and no sound of another game is in them: sums of decaying
// partials for the bronze and the brass, filtered noise for air and cloth, and a small echo chamber for the open air.
// The same source always gives the same file, bit for bit. Briefs: FEEL-01 and 03-SFX-PRODUCTION of MASTER HANDOFF 03.
// They are CANDIDATES: nobody has approved them, nothing is uploaded, and the game does not use them (SoundBook.luau does).
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public static class Candidates
{
    const int Rate = 48000;
    static Random dice;

    delegate double Curve(double t);

    sealed class Track
    {
        public readonly double[] L, R;
        public Track(double seconds) { int n = (int)(seconds * Rate); L = new double[n]; R = new double[n]; }
        public void Add(int i, double left, double right) { if (i >= 0 && i < L.Length) { L[i] += left; R[i] += right; } }
    }

    static double Lerp(double a, double b, double t) { return a + (b - a) * Math.Max(0, Math.Min(1, t)); }
    static double Glide(double a, double b, double t) { return a * Math.Pow(b / a, Math.Max(0, Math.Min(1, t))); } // in pitch, not in Hz
    static double Smooth(double t) { t = Math.Max(0, Math.Min(1, t)); return t * t * (3 - 2 * t); }
    // Rises for `up`, falls to a thousandth in `t60`.
    static double Strike(double t, double up, double t60) { return t < 0 ? 0 : Math.Min(1, t / up) * Math.Exp(-6.91 * Math.Max(0, t - up) / t60); }
    // A hill from `from` to `to`, highest at `top`.
    static double Hill(double t, double from, double top, double to) { return t <= from || t >= to ? 0 : t < top ? Smooth((t - from) / (top - from)) : Smooth((to - t) / (to - top)); }

    static void Tone(Track o, double at, Curve hertz, Curve loud, double pan)
    {
        double phase = dice.NextDouble() * 2 * Math.PI, l = Math.Sqrt(0.5 * (1 - pan)), r = Math.Sqrt(0.5 * (1 + pan));
        for (int i = (int)(at * Rate); i < o.L.Length; i++)
        {
            double t = i / (double)Rate - at; phase += 2 * Math.PI * hertz(t) / Rate;
            double v = Math.Sin(phase) * loud(t); o.Add(i, v * l, v * r);
        }
    }

    // Noise through a resonant band that moves (state variable filter, run twice as fast as the sound so that it stays calm).
    static void Air(Track o, double at, double seconds, Curve hertz, double q, Curve loud, double wide)
    {
        for (int side = 0; side < 2; side++)
        {
            double low = 0, band = 0; double[] to = side == 0 ? o.L : o.R;
            Random own = new Random(dice.Next()), shared = new Random(7717);
            int from = (int)(at * Rate), n = (int)(seconds * Rate);
            for (int i = 0; i < n && from + i < to.Length; i++)
            {
                double t = i / (double)Rate, x = Lerp(shared.NextDouble(), own.NextDouble(), wide) * 2 - 1;
                double f = 2 * Math.Sin(Math.PI * Math.Min(hertz(t), 9000) / (2 * Rate));
                for (int k = 0; k < 2; k++) { low += f * band; double high = x - low - band / q; band += f * high; }
                to[from + i] += band / Math.Sqrt(q) * loud(t) * 0.7;
            }
        }
    }

    // A bell, struck at `at`. Hum, prime, minor third, fifth and nominal as founders tune them, each of them a close pair, which
    // is what makes a large bell breathe; above them the short clang of the clapper.
    static void Bell(Track o, double at, double prime, double loud, double length, double rim)
    {
        double[][] partials = {
            new double[] { 0.5, 0.62, 3.4 }, new double[] { 1, 0.74, 2.9 }, new double[] { 1.2, 0.5, 2.5 }, new double[] { 1.5, 0.2, 1.9 },
            new double[] { 2, 0.66, 2.1 }, new double[] { 2.51, 0.17, 1.4 }, new double[] { 2.99, 0.3, 1.35 }, new double[] { 4.17, 0.22, 0.95 },
            new double[] { 5.43, 0.13, 0.62 }, new double[] { 6.79, 0.09, 0.42 }, new double[] { 8.2, 0.06, 0.3 }, new double[] { 11.1, 0.045, 0.16 } };
        for (int i = 0; i < partials.Length; i++)
        {
            double ratio = partials[i][0], amp = partials[i][1] * loud * Math.Pow(ratio, rim), t60 = partials[i][2] * length, hz = prime * ratio;
            double beat = 0.35 + 0.12 * i, up = ratio < 1.1 ? 0.012 : 0.0025;
            Tone(o, at, delegate(double t) { return hz; }, delegate(double t) { return amp * 0.6 * Strike(t, up, t60); }, -0.12);
            Tone(o, at, delegate(double t) { return hz + beat; }, delegate(double t) { return amp * 0.4 * Strike(t, up, t60 * 0.92); }, 0.12);
        }
        Air(o, at, 0.12, delegate(double t) { return 1500; }, 1.1, delegate(double t) { return 0.5 * loud * Strike(t, 0.0008, 0.035); }, 0.3);
        Air(o, at, 0.3, delegate(double t) { return 240; }, 0.8, delegate(double t) { return 0.6 * loud * Strike(t, 0.002, 0.11); }, 0.2);
    }

    // A small piece of brass that is tapped.
    static void Tick(Track o, double at, double hz, double loud, double t60, double pan)
    {
        double[] ratios = { 1, 1.58, 2.41, 3.3 };
        for (int i = 0; i < ratios.Length; i++)
        {
            double f = hz * ratios[i], a = loud / (1 + i * 0.9), d = t60 / (1 + i * 0.7);
            Tone(o, at, delegate(double t) { return f; }, delegate(double t) { return a * Strike(t, 0.0006, d); }, pan);
        }
        Air(o, at, 0.03, delegate(double t) { return 5200; }, 0.9, delegate(double t) { return loud * 1.3 * Strike(t, 0.0003, 0.008); }, 0.2);
    }

    // The open air of a city of stone: eight combs and two all-pass filters for each side, darker with every return.
    static void Space(Track o, double share, double seconds)
    {
        int[] combs = { 1687, 1801, 1933, 2053, 2251, 2399, 2539, 2677 };
        for (int side = 0; side < 2; side++)
        {
            double[] x = side == 0 ? o.L : o.R; double[] wet = new double[x.Length];
            for (int c = 0; c < combs.Length; c++)
            {
                int n = combs[c] + side * 37; double back = Math.Pow(10, -3.0 * n / Rate / seconds), dark = 0; double[] line = new double[n];
                for (int i = 0; i < x.Length; i++) { double y = line[i % n]; dark += (y - dark) * 0.35; line[i % n] = x[i] + dark * back; wet[i] += y / combs.Length; }
            }
            foreach (int n in new int[] { 347 + side * 11, 113 + side * 5 })
            {
                double[] line = new double[n];
                for (int i = 0; i < wet.Length; i++) { double y = line[i % n], v = wet[i] + y * 0.6; wet[i] = y - v * 0.6; line[i % n] = v; }
            }
            for (int i = 0; i < x.Length; i++) x[i] = x[i] * (1 - share * 0.35) + wet[i] * share;
        }
    }

    static void Finish(Track o, double peak, double fadeOut)
    {
        int n = o.L.Length, last = (int)(fadeOut * Rate); double most = 1e-9, l = 0, r = 0;
        for (int i = 0; i < n; i++) // what moves slower than 25 Hz is no sound, only a loss of headroom
        {
            l += (o.L[i] - l) * 0.0033; r += (o.R[i] - r) * 0.0033; o.L[i] -= l; o.R[i] -= r;
            double g = Math.Min(1, (n - i) / (double)Math.Max(1, last)) * Math.Min(1, i / 24.0); o.L[i] *= g; o.R[i] *= g;
            most = Math.Max(most, Math.Max(Math.Abs(o.L[i]), Math.Abs(o.R[i])));
        }
        for (int i = 0; i < n; i++) { o.L[i] *= peak / most; o.R[i] *= peak / most; }
    }

    static Track Shift(bool up)
    {
        Track o = new Track(1.45);
        double swell = up ? 0.2 : 0.06, end = up ? 1.3 : 0.98;
        // the pressure: everything is drawn in
        Air(o, 0, 0.34, delegate(double t) { return Glide(up ? 950 : 1500, up ? 130 : 700, t / 0.3); }, 1.2, delegate(double t) { return 0.9 * Hill(t, 0, 0.17, 0.34); }, 0.5);
        Tone(o, 0, delegate(double t) { return Glide(up ? 92 : 70, up ? 46 : 58, t / 0.3); }, delegate(double t) { return 0.5 * Hill(t, 0, 0.14, 0.42); }, 0);
        // and the sweep: air, and the same bronze as the bell, a fifth apart
        Curve way = delegate(double t) { return up ? Glide(260, 3400, t / 1.0) : Glide(3000, 210, t / 0.86); };
        Air(o, swell, end - swell, way, 2.6, delegate(double t) { return 1.15 * Hill(t, 0, up ? 0.42 : 0.2, end - swell); }, 0.85);
        Air(o, swell, end - swell, delegate(double t) { return way(t) * 2.02; }, 4, delegate(double t) { return 0.4 * Hill(t, 0.05, up ? 0.5 : 0.25, end - swell); }, 1);
        double[] tones = { 329, 493.5, 658, 987 };
        for (int i = 0; i < tones.Length; i++)
        {
            double hz = tones[i], a = 0.16 / (1 + i * 0.5), late = i * 0.035; double side = (i % 2 == 0 ? -1 : 1) * 0.35;
            Tone(o, swell + late, delegate(double t) { return Glide(up ? hz : hz * 1.5, up ? hz * 1.5 : hz * 0.75, Smooth(t / 0.85)) * (1 + 0.0018 * Math.Sin(t * 31)); },
                delegate(double t) { return a * Hill(t, 0, up ? 0.5 : 0.16, end - swell - late); }, side);
        }
        if (!up) // and it settles on something
        {
            Tone(o, 0.9, delegate(double t) { return Glide(104, 47, t / 0.16); }, delegate(double t) { return 0.85 * Strike(t, 0.006, 0.42); }, 0);
            Air(o, 0.9, 0.3, delegate(double t) { return 260; }, 0.9, delegate(double t) { return 0.5 * Strike(t, 0.004, 0.14); }, 0.4);
        }
        Space(o, 0.3, 1.1); Finish(o, 0.7, 0.2); return o;
    }

    static void Cloth(Track o, double at, double seconds, double loud)
    {
        // folds: grains of noise that come thick and then thin out
        double t = 0;
        while (t < seconds)
        {
            double a = loud * (0.35 + 0.65 * dice.NextDouble()) * Math.Pow(1 - t / seconds, 0.8), hz = 900 + 2600 * dice.NextDouble(), d = 0.018 + 0.03 * dice.NextDouble();
            Air(o, at + t, d * 2.2, delegate(double s) { return hz; }, 0.8, delegate(double s) { return a * Hill(s, 0, d * 0.5, d * 2.2); }, 0.5);
            t += 0.006 + 0.014 * dice.NextDouble();
        }
    }

    static Track Make(string id)
    {
        Track o;
        switch (id)
        {
            case "GT_BELL_WARN": o = new Track(3.4); Bell(o, 0, 164.8, 0.5, 1, 0); Space(o, 0.34, 2.2); Finish(o, 0.84, 1.1); return o;
            case "GT_BELL_CONFIRM": o = new Track(1.6); Bell(o, 0, 164.8, 0.5, 0.46, 0.42); Space(o, 0.24, 1.2); Finish(o, 0.84, 0.5); return o;
            case "GT_SHIFT_UP": return Shift(true);
            case "GT_SHIFT_DOWN": return Shift(false);
            case "GT_ASCEND":
                o = new Track(0.78); Cloth(o, 0, 0.3, 0.32);
                Tone(o, 0.01, delegate(double t) { return Glide(120, 64, t / 0.12); }, delegate(double t) { return 0.5 * Strike(t, 0.01, 0.24); }, 0);
                Air(o, 0.02, 0.7, delegate(double t) { return Glide(330, 1900, t / 0.6); }, 1.5, delegate(double t) { return 1.1 * Hill(t, 0, 0.16, 0.7); }, 0.7);
                Space(o, 0.14, 0.6); Finish(o, 0.6, 0.14); return o;
            case "GT_STABILIZER_ON":
                o = new Track(0.86);
                Tick(o, 0, 2350, 0.5, 0.07, -0.1); Tick(o, 0.062, 3120, 0.62, 0.09, 0.1); // the bayonet: in, and round
                Tone(o, 0.004, delegate(double t) { return Glide(230, 150, t / 0.05); }, delegate(double t) { return 0.5 * Strike(t, 0.002, 0.08); }, 0); // leather behind it
                for (int i = 1; i <= 3; i++)
                {
                    int k = i; // the gyroscope comes up to speed
                    Tone(o, 0.1, delegate(double t) { return k * Glide(310, 784, Smooth(t / 0.45)); }, delegate(double t) { return 0.12 / k * Hill(t, 0, 0.34, 0.74) * (0.72 + 0.28 * Math.Sin(2 * Math.PI * (14 * t + 26 * t * t))); }, 0.15 * (k - 2));
                }
                Air(o, 0.16, 0.6, delegate(double t) { return Glide(620, 1500, t / 0.4); }, 1.3, delegate(double t) { return 0.5 * Hill(t, 0, 0.14, 0.6); }, 0.8);
                Tone(o, 0.46, delegate(double t) { return 1568; }, delegate(double t) { return 0.13 * Strike(t, 0.004, 0.34); }, -0.1);
                Tone(o, 0.46, delegate(double t) { return 2352; }, delegate(double t) { return 0.07 * Strike(t, 0.004, 0.26); }, 0.1);
                Space(o, 0.14, 0.7); Finish(o, 0.6, 0.12); return o;
            case "GT_AIR_DASH":
                o = new Track(0.48);
                Air(o, 0, 0.05, delegate(double t) { return 3600; }, 0.8, delegate(double t) { return 1.1 * Strike(t, 0.0012, 0.03); }, 0.4);
                Tone(o, 0, delegate(double t) { return Glide(170, 58, t / 0.09); }, delegate(double t) { return 0.8 * Strike(t, 0.003, 0.15); }, 0);
                Air(o, 0.004, 0.45, delegate(double t) { return Glide(3300, 430, t / 0.26); }, 1.4, delegate(double t) { return 1.5 * Strike(t, 0.014, 0.62); }, 0.9);
                Space(o, 0.1, 0.5); Finish(o, 0.7, 0.1); return o;
            case "GT_AIR_GLIDE":
                Track w = new Track(5); // made a second longer than it is: the end is laid over the beginning
                Air(w, 0, 5, delegate(double t) { return 520 + 130 * Math.Sin(2 * Math.PI * t / 4) + 60 * Math.Sin(2 * Math.PI * t / 1.333 + 1); }, 0.9, delegate(double t) { return 0.7 + 0.16 * Math.Sin(2 * Math.PI * t / 2); }, 0.8);
                Air(w, 0, 5, delegate(double t) { return 1900 + 300 * Math.Sin(2 * Math.PI * t / 2 + 2); }, 1.6, delegate(double t) { return 0.16 + 0.07 * Math.Sin(2 * Math.PI * t / 1 + 1); }, 1);
                o = new Track(4);
                double most = 0;
                for (int i = 0; i < o.L.Length; i++)
                {
                    double t = Math.Min(1, i / (double)Rate), a = Math.Sin(t * Math.PI / 2), b = Math.Cos(t * Math.PI / 2); int over = i + o.L.Length;
                    o.L[i] = w.L[i] * a + (over < w.L.Length ? w.L[over] * b : 0); o.R[i] = w.R[i] * a + (over < w.R.Length ? w.R[over] * b : 0);
                    most = Math.Max(most, Math.Max(Math.Abs(o.L[i]), Math.Abs(o.R[i])));
                }
                for (int i = 0; i < o.L.Length; i++) { o.L[i] *= 0.4 / most; o.R[i] *= 0.4 / most; }
                return o;
        }
        throw new ArgumentException("no sound named " + id);
    }

    public static readonly string[] Ids = { "GT_BELL_WARN", "GT_BELL_CONFIRM", "GT_SHIFT_UP", "GT_SHIFT_DOWN", "GT_ASCEND", "GT_STABILIZER_ON", "GT_AIR_DASH", "GT_AIR_GLIDE" };

    // Writes every candidate as 16-bit stereo WAV and returns one line for each: name, seconds, peak and loudness in dB.
    public static string[] Write(string folder, string version)
    {
        List<string> said = new List<string>();
        foreach (string id in Ids)
        {
            int seed = 17; foreach (char c in id) seed = seed * 31 + c; dice = new Random(seed);
            Track o = Make(id); int n = o.L.Length; double most = 0, sum = 0;
            using (BinaryWriter w = new BinaryWriter(File.Create(Path.Combine(folder, id + "_" + version + ".wav"))))
            {
                w.Write(Encoding.ASCII.GetBytes("RIFF")); w.Write(36 + n * 4); w.Write(Encoding.ASCII.GetBytes("WAVEfmt ")); w.Write(16); w.Write((short)1); w.Write((short)2);
                w.Write(Rate); w.Write(Rate * 4); w.Write((short)4); w.Write((short)16); w.Write(Encoding.ASCII.GetBytes("data")); w.Write(n * 4);
                for (int i = 0; i < n; i++)
                {
                    w.Write((short)Math.Round(o.L[i] * 32767)); w.Write((short)Math.Round(o.R[i] * 32767));
                    most = Math.Max(most, Math.Max(Math.Abs(o.L[i]), Math.Abs(o.R[i]))); sum += (o.L[i] * o.L[i] + o.R[i] * o.R[i]) / 2;
                }
            }
            said.Add(string.Format(System.Globalization.CultureInfo.InvariantCulture, "{0} {1:0.00} s, peak {2:0.0} dB, mean {3:0.0} dB", id, n / (double)Rate, 20 * Math.Log10(most), 10 * Math.Log10(sum / n)));
        }
        return said.ToArray();
    }
}

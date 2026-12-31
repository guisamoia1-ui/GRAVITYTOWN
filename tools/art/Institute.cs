// Institute: the plan of the great chamber of the Gravity Institute (GT-RESET-02). Its drawing and its collision boxes come from
// tools/blender/institute*.py; here is what they mean: which box is a floor, where the air is calm while the town is turned
// over, where one stands again after a fall, who waits there and what gives light.
// Local axes: x east, z south (the portal), y up; origin in the middle of the clear ellipse at the level of the entry, as in
// shared/TrainingRules.luau. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public partial class WardPlan
{
    const double HallX = 124, HallZ = 98; // half axes of the clear ellipse
    // The five rings of the flight trial (TrainingRules.Flight.rings), and the way through each.
    static readonly double[][] Orbits = { new double[] { -50, 16, 42, 130 }, new double[] { -29, 27, 20, 130 }, new double[] { -4, 38, 0, 124 }, new double[] { 24, 47, -16, 113 }, new double[] { 52, 50, -24, 95 } };

    void Academy(double[] at, double turn)
    {
        Here(at[0], at[1], at[2], turn); Dictionary<string, object> bare = Said("solid", new object[0]);
        foreach (string part in new string[] { "Institute", "InstituteHall", "InstituteDecks" }) { Module(part, 0, 0, 0, 0, bare); foreach (double[] b in Blend.Solids(part)) Stone(b); }
        Module("InstituteCore", 0, 112, -8, 0, null); Run(new object[] { "live", "InstituteHoops", 0.0, 112.0, -8.0, 0.0, null });
        foreach (double[] r in Orbits) Module("InstituteRing", r[0], r[1], r[2], r[3], bare);
        // the chamber is in the world, down to where nothing is left to catch a fall
        Bounds.Add(new WardPiece { Kind = "BOUNDS", Name = "Chamber", F = At(0, 75, 0, 0), X = HallX + 6, Y = 119, Z = HallZ + 6 });
        CalmOfHall(); LightOfHall();
        Run(new object[] { "checkpoint", "CP_ATRIUM", 0.0, 0.1, 84.0, 6.0, 6.0 });
        double[] q = Wall.At(205, -5.5); Run(new object[] { "checkpoint", "CP_VECTORS", q[0], 26.1, q[1], 6.0, 6.0 }); q = Wall.At(150, -4.5); Run(new object[] { "person", "Instructor", "TownsfolkSimple", q[0], 26.0, q[1], q[2] + 180, Said("groups", new object[] { "Person1" }) });
        Run(new object[] { "person", "Vesper", "TownsfolkSimple", 13.0, 0.0, 88.0, -150.0, Said("groups", new object[] { "Person4" }) }); Run(new object[] { "person", "Cadet", "TownsfolkSimple", -17.0, 0.0, 66.0, 120.0, Said("groups", new object[] { "Person2" }) });
    }

    // What the lamps in the drawing throw on the stone around them: warm from the globe, the strips and the lancets, the light of
    // the training from its arrows and landing rings.
    void Shine(double x, double y, double z, double range, double bright, bool cool) { Run(new object[] { "light", x, y, z, range, bright, cool ? Said("cool", "True") : Said("warm", "True") }); }
    void LightOfHall()
    {
        Shine(0, 96, -8, 54, 4, false); Shine(80, 86, -6, 38, 1.6, false); Shine(84, 17, -12, 36, 4, false); Shine(0, -8, 72, 32, 4, false);
        Shine(84, 32, -12, 26, 0.9, true); Shine(-72, 6, 60, 18, 0.9, true); foreach (double z in new double[] { -27, 0, 27 }) Shine(z == 0 ? -111 : -107, 27, z, 24, 0.7, true);
        foreach (double s in new double[] { 272, 312, 352, 392 }) { double[] p = Wall.At(s, -9); Shine(p[0], 38, p[1], 30, 2.6, false); }
        foreach (double x in new double[] { -40, 0, 40 }) Shine(x, -24, 74 - Math.Abs(x) * 0.12, 30, 4.5, false); Shine(-13, 13, 91, 22, 3.5, false); Shine(13, 13, 91, 22, 3.5, false);
    }

    // One box of the model: a floor or a ramp if one can walk on it, a rail, a part of the roof, or just stone.
    void Stone(double[] b)
    {
        KitFrame f = Leaning(At(0, 0, 0, 0), yaw, b); double[][] axis = { f.R, f.U, f.W }; double[] half = { b[3] / 2, b[4] / 2, b[5] / 2 }; int up = 0; for (int i = 1; i < 3; i++) if (Math.Abs(axis[i][1]) > Math.Abs(axis[up][1])) up = i;
        double rise = Math.Abs(axis[up][1]), a = half[(up + 1) % 3], c = half[(up + 2) % 3]; string kind = "BOX"; Dictionary<string, object> o = Said("isle", "True");
        if (b[1] > 114) { kind = "ROOF"; o["look"] = "arcade"; } else if (rise > 0.8 && half[up] <= 2.4 && Math.Min(a, c) >= 1.2 && b[1] < 100) kind = rise > 0.9995 ? "FLOOR" : "RAMP"; else if (Math.Min(half[0], half[2]) <= 0.4 && half[1] <= 2.6) kind = "RAIL"; else if (half[1] > 9) { kind = "WALL"; o["look"] = "wall"; }
        Lay(kind, "Institute", f, half[0], half[1], half[2], 0, o);
    }

    // Where the town's minute does not reach: along the ways one walks, never over the middle, the landing or the inverted deck.
    void Calm(string name, KitFrame f, double x, double y, double z) { Lay("ZONE", name, f, x, y, z, 0, null); }
    void CalmOfHall()
    {
        Calm("Entry", At(0, 6.5, 73, 0), 28, 8, 26); Calm("Launch", At(-72, 6.5, 60, 0), 13.5, 8, 13.5); Calm("Launch", At(-60, 6.5, 71, 0), 20, 8, 9);
        Calm("Court", At(0, -8, 162, 0), 40, 10, 16); // from the arcade of the square to the foot of the stair
        for (int i = 0; i < 4; i++) { double z = 104 + i * 14, y = StairAt(z); Calm("Stair", At(0, y + 5, z, 0), 24, 10, 7.6); } // the great stair and the portal
        for (int i = 0; i < 23; i++) { double s = Wall.East0 + 5 + i * 10.6, h = Wall.Level(s); Way("Walk", s, 11.6, h, 13.4, 14); } // up to the gallery
        for (double s = 266; s < Wall.West + 6; s += 13) { Way("Gallery", s, 14.4, 44, 13.6, 14); if (s > Wall.High - 4) Way("Upper", s, 14.4, 74, 11.6, 13); }
        double[] turn = Wall.At(Wall.Winding, -16.2); Calm("Winding", At(turn[0], 43, turn[1], turn[2]), 15, 45.5, 15);
        for (double s = Wall.Winding + 18; s < Wall.Round - Wall.East0; s += 14) Way("Walk", s, 15.4, 0, 13.4, 14);
    }
    void Way(string name, double s, double along, double floor, double wide, double high) { double[] p = Wall.At(s, 0.8 - wide / 2); Calm(name, At(p[0], floor + high / 2 - 1.6, p[1], p[2]), along / 2, high / 2, wide / 2); }
    static double StairAt(double z) { return z < 111 ? 0 : Math.Max(-14, -(z - 111) * 14 / 43.0); }
}

// The line of the chamber's wall as tools/blender/institute_shape.py has it: s runs along the ellipse from the south over east and north.
static class Wall
{
    const double A = 124, B = 98; const int N = 7200; static readonly double[] S = new double[N + 1];
    public static readonly double Round, East0, West, High, Winding = 436; static readonly double[][] Flights;
    static Wall()
    {
        double x = 0, z = B; for (int i = 1; i <= N; i++) { double t = -Math.PI / 2 + i * 2 * Math.PI / N, u = A * Math.Cos(t), w = -B * Math.Sin(t); S[i] = S[i - 1] + Math.Sqrt((u - x) * (u - x) + (w - z) * (w - z)); x = u; z = w; }
        Round = S[N]; East0 = Of(-Math.Acos(27 / A)); West = Winding - 14.5; High = Of(Math.Acos(60 / A));
        double e0 = Of(-Math.Acos(30.5 / A)), e3 = Of(Math.Asin(-52 / B)), e7 = Of(Math.Asin(52 / B)); List<double[]> f = new List<double[]>();
        for (int i = 0; i < 4; i++) { double m = i < 3 ? e0 + (e3 - e0) * (i + 0.5) / 3 : e3 + (e7 - e3) / 8; f.Add(new double[] { m - 7.7, 6.5 * i, m + 7.7, 6.5 * (i + 1) }); }
        f.Add(new double[] { 222, 26, 239, 35 }); f.Add(new double[] { 244.5, 35, 261.5, 44 }); Flights = f.ToArray();
    }
    static double Of(double t) { double k = (t + Math.PI / 2) / (2 * Math.PI) * N; int i = Math.Max(0, Math.Min(N - 1, (int)k)); return S[i] + (S[i + 1] - S[i]) * (k - i); }
    public static double Level(double s) { double h = 0; foreach (double[] f in Flights) { if (s >= f[2]) h = f[3]; else if (s > f[0]) return f[1] + (f[3] - f[1]) * (s - f[0]) / (f[2] - f[0]); } return h; }
    // Where a point `off` studs outside the line is (x, z), and the turn that lays x along the wall and z out of it.
    public static double[] At(double s, double off)
    {
        s = (s % Round + Round) % Round; int i = Array.BinarySearch(S, s); if (i < 0) i = ~i - 1; i = Math.Max(0, Math.Min(N - 1, i)); double t = -Math.PI / 2 + (i + (s - S[i]) / (S[i + 1] - S[i])) * 2 * Math.PI / N;
        double nx = B * Math.Cos(t), nz = -A * Math.Sin(t), l = Math.Sqrt(nx * nx + nz * nz); nx /= l; nz /= l; return new double[] { A * Math.Cos(t) + nx * off, -B * Math.Sin(t) + nz * off, Math.Atan2(nx, nz) * 180 / Math.PI };
    }
}

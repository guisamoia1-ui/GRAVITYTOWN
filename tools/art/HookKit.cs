// HookKit: the Gravity Hook launcher of GT-B02, drawn after REF-004 A (green body, brass cage around a drum of rope, leather
// grip, a claw with two flukes) and the enamel and brass of GT-B01-FLOW-02. Original work.
//
// The launcher points along -z, its grip hangs down along -y, all in studs. "GearHook" is the launcher, "GearHookClaw" its
// claw with the eye at the origin, "GearHookHolster" what carries both on the right thigh (upper leg 1 x 1.2 x 1).
// C# 5, .NET Framework only.
using System;

public static partial class OldUptown
{
    static string HookGreen = "#2f5a45", HookGreenWorn = "#6f977d", HookGreenDark = "#1d392c", Rope = "#a88a62", RopeDark = "#7c6244";

    static bool DrawHook(CityKit k, string name)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        switch (name)
        {
            case "GearHook": HookLauncher(k); return true;
            case "GearHookClaw": HookClaw(k); return true;
            case "GearHookHolster": HookHolster(k); return true;
            default: return false;
        }
    }

    // A band around the barrel, between two places on it.
    static void BarrelBand(CityKit k, string colour, string light, double z0, double z1, double inner, double outer)
    {
        double b = Math.Min(0.02, (z1 - z0) * 0.3);
        k.Colour(colour); k.Lathe(P, V(0, 0, z0), V(0, 0, 1), 16, V(inner, 0, 0), V(outer - b, 0, 0));
        k.Colour(light); k.Lathe(P, V(0, 0, z0), V(0, 0, 1), 16, V(outer - b, 0, 0), V(outer, b, 0));
        k.Colour(colour); k.Lathe(P, V(0, 0, z0), V(0, 0, 1), 16, V(outer, b, 0), V(outer, z1 - z0 - b, 0));
        k.Colour(light); k.Lathe(P, V(0, 0, z0), V(0, 0, 1), 16, V(outer, z1 - z0 - b, 0), V(outer - b, z1 - z0, 0));
        k.Colour(colour); k.Lathe(P, V(0, 0, z0), V(0, 0, 1), 16, V(outer - b, z1 - z0, 0), V(inner, z1 - z0, 0));
    }

    static void HookLauncher(CityKit k)
    {
        const double back = 0.62, front = 0.12, cage = -0.52;
        // the rope on its drum
        k.Colour(RopeDark); k.Tube(P, V(0, 0, cage), V(0, 0, front), 0.235, 0.235, 14, false);
        for (int i = 0; i < 11; i++) { double z = cage + 0.05 + i * 0.054; k.Mix(Rope, RopeDark, i % 2 * 0.35); k.Lathe(P, V(0, 0, z), V(0, 0, 1), 14, V(0.235, 0, 0), V(0.272, 0.014, 0), V(0.272, 0.036, 0), V(0.235, 0.05, 0)); }
        // the cage: bands, and rods between them
        BarrelBand(k, Gold, GoldLight, front - 0.03, front + 0.06, 0.1, 0.345); BarrelBand(k, Gold, GoldLight, cage - 0.02, cage + 0.05, 0.1, 0.345);
        BarrelBand(k, SteelDark, Steel, cage - 0.1, cage - 0.02, 0.1, 0.325); BarrelBand(k, Gold, GoldLight, cage - 0.17, cage - 0.1, 0.08, 0.3);
        for (int i = 0; i < 4; i++) { double a = (45 + i * 90) * Math.PI / 180, c = Math.Cos(a) * 0.315, s = Math.Sin(a) * 0.315; k.Colour(Gold); k.Tube(P, V(c, s, cage), V(c, s, front), 0.028, 0.028, 6, false); }
        // the nose
        k.Colour(SteelDark); k.Lathe(P, V(0, 0, cage - 0.17), V(0, 0, -1), 12, V(0.21, 0, 0), V(0.19, 0.06, 0), V(0.12, 0.13, 0), V(0.105, 0.24, 0), V(0.06, 0.24, 0));
        k.Colour(Gold); k.Lathe(P, V(0, 0, cage - 0.33), V(0, 0, -1), 12, V(0.108, 0, 0), V(0.135, 0.015, 0), V(0.135, 0.055, 0), V(0.108, 0.07, 0));
        // the body
        k.Colour(HookGreen); k.Box(P, -0.21, -0.2, front, 0.21, 0.2, back, ""); k.Colour(HookGreenWorn);
        foreach (double x in new double[] { -0.21, 0.21 }) foreach (double y in new double[] { -0.2, 0.2 }) k.Bar(P, V(x, y, front), V(x, y, back), 0.035);
        k.Colour(HookGreenDark); foreach (double s in new double[] { -1, 1 }) for (int i = 0; i < 4; i++) k.Box(P, s > 0 ? 0.205 : -0.218, -0.02 + 0.0, 0.2 + i * 0.055, s > 0 ? 0.218 : -0.205, 0.13, 0.226 + i * 0.055, "");
        k.Colour(HookGreen); k.Box(P, -0.17, -0.33, 0.2, 0.17, -0.18, back - 0.04, "");
        CapBand(k, back - 0.02, back + 0.05);
        // the crank on both sides
        foreach (double s in new double[] { -1, 1 })
        {
            double[] axis = V(s, 0, 0); k.Colour(Gold); k.Lathe(P, V(s * 0.2, -0.07, 0.48), axis, 14, V(0.15, 0, 0), V(0.15, 0.05, 0)); k.Colour(GoldLight); k.Lathe(P, V(s * 0.2, -0.07, 0.48), axis, 14, V(0.15, 0.05, 0), V(0.125, 0.075, 0));
            k.Colour(Gold); k.Lathe(P, V(s * 0.2, -0.07, 0.48), axis, 14, V(0.125, 0.075, 0), V(0.07, 0.08, 0)); k.Colour(GoldDark); k.Lathe(P, V(s * 0.2, -0.07, 0.48), axis, 10, V(0.07, 0.08, 0), V(0.06, 0.12, 0), V(0, 0.12, 0));
            k.Colour(Gold); k.Bar(P, V(s * 0.29, -0.07, 0.48), V(s * 0.29, -0.25, 0.16), 0.06); k.Colour(GoldLight); k.Ball(P, s * 0.29, -0.25, 0.16, 0.05, 0.05, 0.05, 7, 5);
        }
        // the handle on top
        k.Colour(Gold); k.Bar(P, V(0, 0.2, 0.44), V(0, 0.42, 0.36), 0.075); k.Bar(P, V(0, 0.42, 0.36), V(0, 0.45, -0.1), 0.085); k.Bar(P, V(0, 0.45, -0.1), V(0, 0.33, -0.2), 0.075);
        k.Colour(GoldLight); foreach (double[] at in new double[][] { V(0, 0.42, 0.36), V(0, 0.45, -0.1) }) k.Ball(P, at[0], at[1], at[2], 0.06, 0.06, 0.06, 7, 5);
        // the grip, bound in leather
        double[] top = V(0, -0.28, 0.46), foot = V(0, -0.86, 0.68);
        k.Colour(LeatherDark); k.Bar(P, top, foot, 0.24);
        for (int i = 0; i < 5; i++) { double t = 0.1 + i * 0.18; k.Mix(Leather, LeatherEdge, i % 2 * 0.25); k.Bar(P, Plus(top, Plus(foot, top, -1), t), Plus(top, Plus(foot, top, -1), t + 0.13), 0.275); }
        k.Colour(Gold); k.Bar(P, Plus(top, Plus(foot, top, -1), 0.98), Plus(top, Plus(foot, top, -1), 1.1), 0.3); k.F = KitFrame.Facing(0, 0, 0, 90, false); k.Ring(P, -0.72, -1.0, 0.06, 0.105, -0.03, 0.03, 0, 360, 12, 1); k.F = KitFrame.Facing(0, 0, 0, 0, false);
        // the guard and the trigger
        k.Colour(Gold); k.Bar(P, V(0, -0.33, 0.2), V(0, -0.53, 0.24), 0.05); k.Bar(P, V(0, -0.53, 0.24), V(0, -0.55, 0.5), 0.05); k.Colour(SteelDark); k.Bar(P, V(0, -0.33, 0.36), V(0, -0.46, 0.32), 0.05);
    }

    // The brass cap behind the body, with its knob.
    static void CapBand(CityKit k, double z0, double z1)
    {
        k.Colour(Gold); k.Box(P, -0.225, -0.215, z0, 0.225, 0.215, z1, ""); k.Colour(GoldLight); k.Tube(P, V(-0.13, 0.12, z1 + 0.03), V(0.13, 0.12, z1 + 0.03), 0.075, 0.075, 10, true);
        k.Colour(GoldDark); k.Tube(P, V(-0.15, 0.12, z1 + 0.03), V(0.15, 0.12, z1 + 0.03), 0.04, 0.04, 8, true);
    }

    // One piece of a fluke, thinner at its end. `side` is its flat width along x.
    static void Fluke(CityKit k, double[] a, double[] b, double[] outA, double[] outB, double thickA, double thickB, double sideA, double sideB)
    {
        double[] a0 = Plus(a, outA, -thickA), a1 = Plus(a, outA, thickA), b0 = Plus(b, outB, -thickB), b1 = Plus(b, outB, thickB);
        double[] x = V(1, 0, 0);
        foreach (double s in new double[] { -1, 1 }) { k.Colour(Steel); Toward(k, V(s, 0, 0), Plus(a0, x, s * sideA), Plus(a1, x, s * sideA * 0.6), Plus(b1, x, s * sideB * 0.6), Plus(b0, x, s * sideB)); }
        k.Colour(SteelLight); Toward(k, outA, Plus(a1, x, -sideA * 0.6), Plus(a1, x, sideA * 0.6), Plus(b1, x, sideB * 0.6), Plus(b1, x, -sideB * 0.6));
        k.Colour(SteelDark); Toward(k, V(-outA[0], -outA[1], -outA[2]), Plus(a0, x, -sideA), Plus(a0, x, sideA), Plus(b0, x, sideB), Plus(b0, x, -sideB));
    }

    static void HookClaw(CityKit k)
    {
        k.Colour(Gold); k.F = KitFrame.Facing(0, 0, 0, 90, false); k.Ring(P, 0, 0, 0.035, 0.085, -0.03, 0.03, 0, 360, 12, 1); k.F = KitFrame.Facing(0, 0, 0, 0, false);
        k.Colour(SteelDark); k.Tube(P, V(0, 0, -0.07), V(0, 0, -0.52), 0.055, 0.06, 10, true);
        k.Colour(Gold); k.Lathe(P, V(0, 0, -0.1), V(0, 0, -1), 12, V(0.055, 0, 0), V(0.105, 0.015, 0), V(0.105, 0.11, 0), V(0.055, 0.125, 0));
        k.Colour(SteelDark); k.Lathe(P, V(0, 0, -0.36), V(0, 0, -1), 10, V(0.06, 0, 0), V(0.12, 0.05, 0), V(0.12, 0.13, 0), V(0.055, 0.19, 0), V(0, 0.36, 0));
        // two flukes: out, back, and a point
        double[][] line = { V(0, 0.06, -0.44), V(0, 0.24, -0.5), V(0, 0.42, -0.44), V(0, 0.55, -0.28), V(0, 0.6, -0.06), V(0, 0.56, 0.12) };
        double[] thick = { 0.075, 0.08, 0.075, 0.06, 0.035, 0.004 }, wide = { 0.055, 0.055, 0.05, 0.042, 0.028, 0.004 };
        foreach (double s in new double[] { -1, 1 })
            for (int i = 0; i + 1 < line.Length; i++)
            {
                double[] a = V(0, line[i][1] * s, line[i][2]), b = V(0, line[i + 1][1] * s, line[i + 1][2]);
                double[] outA = OutOf(line, i, s), outB = OutOf(line, i + 1, s); Fluke(k, a, b, outA, outB, thick[i], thick[i + 1], wide[i], wide[i + 1]);
            }
    }

    // Away from the inside of the curve of a fluke.
    static double[] OutOf(double[][] line, int i, double s)
    {
        double[] run = One(Plus(line[Math.Min(i + 1, line.Length - 1)], line[Math.Max(i - 1, 0)], -1));
        return V(0, -run[2] * s, run[1]);
    }

    static void HookHolster(CityKit k)
    {
        foreach (double y in new double[] { 0.3, -0.22 })
        {
            double[][] at = { V(0.51, y, 0.51), V(0.51, y, -0.51), V(-0.51, y, -0.51), V(-0.51, y, 0.51) }; double d = Math.Sqrt(0.5);
            double[][] outs = { V(d, 0, d), V(d, 0, -d), V(-d, 0, -d), V(-d, 0, d) }; double[] side = V(0, 0.065, 0); Strap(k, Leather, at, outs, new double[][] { side, side, side, side }, 0.03, true, 5);
            Block(k, Gold, GoldLight, -0.09, y - 0.09, 0.52, 0.09, y + 0.09, 0.575);
        }
        k.Colour(LeatherDark); k.Box(P, 0.52, -0.36, -0.3, 0.57, 0.42, 0.3, ""); k.Colour(LeatherEdge); foreach (double z in new double[] { -0.3, 0.3 }) k.Bar(P, V(0.55, -0.36, z), V(0.55, 0.42, z), 0.05);
        foreach (double z in new double[] { -0.24, 0.24 }) foreach (double y in new double[] { -0.3, 0.36 }) { k.Colour(GoldLight); k.Ball(P, 0.58, y, z, 0.025, 0.03, 0.03, 6, 4); }
    }
}

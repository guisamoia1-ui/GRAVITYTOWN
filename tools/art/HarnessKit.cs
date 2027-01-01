// HarnessKit: the Gravity Lock Harness, the belt that every courier wears to hang on a ring of the city (D-SND-01 A, FLOW-02).
// Drawn for a waist of 2 x 0.4 x 1 studs, its middle at the origin, the back towards +z. "GearHarness" is the belt with its
// buckle, reel, pouch and tether; "GearHarnessClip" the carabiner at the end of the tether, its eye at the origin and the
// gate down: HarnessLook on each client sends it to the ring. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    static bool DrawHarness(CityKit k, string name)
    {
        if (name == "GearHarness") Harness(k); else if (name == "GearHarnessClip") HarnessClip(k); else if (name == "GearStabilizer") Stabilizer(k); else return false;
        return true;
    }

    // Three feathers on each side of a ring: the badge of the couriers.
    static void Badge(CityKit k, double u, double v, double w, double r)
    {
        k.Colour(GoldLight); k.Ring(P, u, v, r * 0.62, r, w, w + 0.018, 0, 360, 14, 1);
        foreach (double e in new double[] { -1, 1 }) for (int i = 0; i < 3; i++)
            {
                double y = v + r * (0.5 - i * 0.42), length = r * (2.5 - i * 0.55), h = r * 0.17; double[] a = V(u + e * r * 1.12, y - h, w + 0.012), b = V(u + e * (r * 1.12 + length), y + h * 1.7, w + 0.012), c = V(u + e * (r * 1.12 + length * 0.9), y + h * 2.6, w + 0.012), d = V(u + e * r * 1.12, y + h, w + 0.012);
                Toward(k, V(0, 0, 1), a, b, c, d);
            }
    }

    static void Harness(CityKit k)
    {
        double[] x = V(1, 0, 0), z = V(0, 0, 1);
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        // a padded band of teal cloth, on it the brown strap that carries the load, with its seams
        Loop(k, TealDark, x, z, V(0, 0.24, 0), 1.03, 0.53, 0.13, 0.04, 0); Loop(k, Leather, x, z, V(0, 0.155, 0), 1.075, 0.575, 0.13, 0.045, 12);
        k.Colour(TealWorn); foreach (double v in new double[] { -0.235, 0.235 }) foreach (double w in new double[] { -0.572, 0.572 }) k.Bar(P, V(-0.88, v, w), V(0.88, v, w), 0.022);

        // Front: the safety buckle, wide enough to be read across a square, its two release tabs, the tongue with eyelets.
        k.F = KitFrame.Facing(0, 0, 0, 180, false);
        Plate(k, GoldDark, Gold, 0, 0, 0.3, 0.235, 0.07, 0.6, 0.675, 0.03); Plate(k, Teal, TealWorn, 0, 0, 0.225, 0.165, 0.05, 0.67, 0.705, 0.02); Badge(k, 0, 0.005, 0.705, 0.062);
        foreach (double e in new double[] { -1, 1 })
        {
            Block(k, Gold, GoldLight, e * 0.36 - 0.045, -0.12, 0.61, e * 0.36 + 0.045, 0.12, 0.7); k.Colour(GoldDark); foreach (double v in new double[] { -0.06, 0, 0.06 }) k.Bar(P, V(e * 0.36 - 0.03, v, 0.703), V(e * 0.36 + 0.03, v, 0.703), 0.016);
            foreach (double v in new double[] { -0.17, 0.17 }) Screw(k, e * 0.225, v, 0.668, 0.024);
        }
        Block(k, Leather, LeatherEdge, 0.42, -0.115, 0.6, 0.86, 0.115, 0.645); foreach (double u in new double[] { 0.52, 0.62, 0.72, 0.8 }) { k.Colour(Gold); k.Ring(P, u, 0, 0.018, 0.04, 0.645, 0.655, 0, 360, 9, 1); k.Colour(LeatherDark); k.Disc(P, u, 0, 0.648, 0.018, 7); }
        Block(k, LeatherDark, LeatherEdge, 0.45, -0.2, 0.6, 0.53, 0.2, 0.675);
        // a pouch for slips and stamps on the other side
        Block(k, Leather, LeatherEdge, -0.9, -0.36, 0.58, -0.48, 0.1, 0.78); Plate(k, LeatherDark, LeatherEdge, -0.69, 0.02, 0.225, 0.12, 0.05, 0.6, 0.805, 0.02); k.Colour(Thread); foreach (double u in new double[] { -0.87, -0.51 }) k.Bar(P, V(u, -0.33, 0.782), V(u, -0.12, 0.782), 0.01); k.Bar(P, V(-0.87, -0.33, 0.782), V(-0.51, -0.33, 0.782), 0.01); Screw(k, -0.69, -0.045, 0.803, 0.03);

        // Back: what whoever plays sees all the time. The plate with the badge, the reel at the left hip, the ring for the clip at the right.
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        Plate(k, Teal, TealWorn, 0, 0.01, 0.23, 0.19, 0.07, 0.58, 0.665, 0.025); Badge(k, 0, 0.02, 0.665, 0.07); foreach (double u in new double[] { -0.185, 0.185 }) foreach (double v in new double[] { -0.12, 0.14 }) Screw(k, u, v, 0.655, 0.02);
        Block(k, LeatherDark, LeatherEdge, 0.46, -0.235, 0.58, 0.7, 0.2, 0.655); Block(k, Gold, GoldLight, 0.5, -0.13, 0.65, 0.66, -0.05, 0.69); k.Colour(Gold); k.Sweep(P, Arc(V(0.58, -0.16, 0.695), x, V(0, 1, 0), 0.075, 0.09, 0, 360, 12), z, 0.018, 0.018, 5, false); Screw(k, 0.58, 0.13, 0.655, 0.026);

        // The reel: a leather cup on a brass foot, the drum of cable in it, a cap with spokes and a small crank.
        double a = 12 * Math.PI / 180; k.F = new KitFrame(-0.6, 0.01, 0.54, V(0, 1, 0), V(-Math.Sin(a), 0, Math.Cos(a))); double[] o = V(0, 0, 0);
        Block(k, Gold, GoldLight, -0.24, -0.2, 0, 0.24, 0.2, 0.06); foreach (double u in new double[] { -0.2, 0.2 }) foreach (double v in new double[] { -0.155, 0.155 }) Screw(k, u, v, 0.06, 0.02);
        k.Colour(LeatherDark); k.Lathe(P, o, z, 16, V(0.245, 0.05, 0), V(0.265, 0.1, 0)); k.Colour(Leather); k.Lathe(P, o, z, 16, V(0.265, 0.1, 0), V(0.265, 0.2, 0)); k.Colour(LeatherEdge); k.Lathe(P, o, z, 16, V(0.265, 0.2, 0), V(0.225, 0.215, 0));
        Ridges(k, Canvas, CanvasDark, V(0, 0, 0.2), z, 0.2, 0.02, 0.08, 3, 14);
        k.Colour(GoldDark); k.Lathe(P, o, z, 16, V(0.2, 0.27, 0), V(0.25, 0.28, 0)); k.Colour(Gold); k.Lathe(P, o, z, 16, V(0.25, 0.28, 0), V(0.25, 0.32, 0)); k.Colour(GoldLight); k.Lathe(P, o, z, 16, V(0.25, 0.32, 0), V(0.225, 0.34, 0), V(0.19, 0.34, 0)); k.Colour(TealDark); k.Lathe(P, o, z, 16, V(0.19, 0.335, 0), V(0.04, 0.335, 0));
        for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3; k.Colour(Gold); k.Bar(P, V(Math.Cos(g) * 0.05, Math.Sin(g) * 0.05, 0.342), V(Math.Cos(g) * 0.19, Math.Sin(g) * 0.19, 0.342), 0.026); }
        k.Colour(GoldLight); k.Lathe(P, V(0, 0, 0.335), z, 9, V(0.06, 0, 0), V(0.05, 0.055, 0), V(0, 0.06, 0)); k.Colour(Gold); k.Bar(P, V(0, 0, 0.385), V(0.13, -0.09, 0.385), 0.035); k.Colour(Leather); k.Tube(P, V(0.13, -0.09, 0.37), V(0.13, -0.09, 0.47), 0.034, 0.03, 7, true);

        // The tether, from the reel to the clip: a woven strap that hangs through, two loops of the belt hold it.
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Colour(Canvas); k.Sweep(P, new double[][] { V(-0.52, -0.2, 0.74), V(-0.36, -0.31, 0.74), V(-0.14, -0.37, 0.71), V(0.14, -0.38, 0.7), V(0.38, -0.33, 0.7), V(0.56, -0.24, 0.7) }, V(0, 1, 0), 0.03, 0.022, 6, false);
        foreach (double u in new double[] { -0.3, 0.3 }) { k.Colour(LeatherDark); k.Bar(P, V(u, -0.2, 0.62), V(u, -0.4, 0.72), 0.045); k.Colour(Gold); k.Ball(P, u, -0.37, 0.73, 0.05, 0.05, 0.05, 7, 5); }
    }

    // The stabilizer S0 (board GT-R03-FEEL-02, 4): a round case of brass, a dial of teal with two wings of gold, and between them
    // a broken ring of light, which turns while it holds its wearer upright (GearLook). Flat at z = 0, its face towards -z.
    static void Stabilizer(CityKit k)
    {
        double[] o = V(0, 0, 0), z = V(0, 0, 1); k.F = KitFrame.Facing(0, 0, 0, 180, false); k.OwnLight = true; // the ring is a mesh of its own, "GlowOwn"
        k.Colour(LeatherDark); k.Lathe(P, o, z, 24, V(0.3, 0, 0), V(0.3, 0.05, 0));
        k.Colour(GoldDark); k.Lathe(P, o, z, 24, V(0.33, 0.04, 0), V(0.37, 0.07, 0), V(0.37, 0.12, 0));
        k.Colour(Gold); k.Lathe(P, o, z, 24, V(0.37, 0.12, 0), V(0.35, 0.17, 0), V(0.31, 0.185, 0)); k.Colour(GoldLight); k.Lathe(P, o, z, 24, V(0.31, 0.185, 0), V(0.285, 0.185, 0), V(0.28, 0.15, 0));
        k.Colour(Ink); k.Lathe(P, o, z, 24, V(0.28, 0.14, 0), V(0.2, 0.14, 0));
        for (int i = 0; i < 3; i++) k.Ring("GlowTeal", 0, 0, 0.222, 0.266, 0.14, 0.172, i * 120 + 12, i * 120 + 104, 8, 1);
        k.Colour(Gold); k.Lathe(P, o, z, 20, V(0.208, 0.14, 0), V(0.208, 0.19, 0), V(0.18, 0.2, 0)); k.Colour(Teal); k.Lathe(P, o, z, 20, V(0.18, 0.196, 0), V(0.1, 0.21, 0), V(0, 0.214, 0));
        foreach (double e in new double[] { -1, 1 }) for (int i = 0; i < 2; i++) { k.Colour(i == 0 ? GoldLight : Gold); double v = 0.02 - i * 0.05, l = 0.13 - i * 0.035; Toward(k, z, V(e * 0.014, v - 0.03, 0.224), V(e * l, v + 0.055, 0.218), V(e * l * 0.86, v + 0.078, 0.218), V(e * 0.014, v + 0.012, 0.224)); }
        k.Colour(GoldLight); k.Ball(P, 0, 0.0, 0.214, 0.026, 0.026, 0.02, 8, 5);
        for (int i = 0; i < 4; i++) { double a = (45 + i * 90) * Math.PI / 180; k.Colour(GoldDark); k.Ball(P, Math.Cos(a) * 0.335, Math.Sin(a) * 0.335, 0.172, 0.022, 0.022, 0.014, 6, 4); }
        // the clip that bites on the belt
        k.Colour(GoldDark); foreach (double e in new double[] { -1, 1 }) k.Box(P, e * 0.2 - 0.05, -0.3, -0.03, e * 0.2 + 0.05, 0.3, 0.05);
    }

    // A pear of brass with a teal gate, the eye that swivels above it.
    static void HarnessClip(CityKit k)
    {
        double[] z = V(0, 0, 1); k.F = KitFrame.Facing(0, 0, 0, 0, false);
        k.Colour(GoldLight); k.Sweep(P, Arc(V(0, 0, 0), V(1, 0, 0), V(0, 1, 0), 0.055, 0.055, 0, 360, 10), z, 0.02, 0.02, 5, false); k.Tube(P, V(0, -0.05, 0), V(0, -0.12, 0), 0.05, 0.042, 8, true);
        k.Colour(Gold); k.Sweep(P, new double[][] { V(-0.045, -0.12, 0), V(0.045, -0.12, 0), V(0.105, -0.2, 0), V(0.135, -0.33, 0), V(0.105, -0.45, 0), V(0.02, -0.5, 0), V(-0.07, -0.46, 0), V(-0.115, -0.34, 0), V(-0.095, -0.2, 0) }, z, 0.032, 0.034, 7, true);
        k.Colour(Teal); k.Tube(P, V(0.108, -0.21, 0), V(0.135, -0.34, 0), 0.05, 0.05, 8, true); k.Colour(TealWorn); k.Tube(P, V(0.118, -0.25, 0), V(0.127, -0.29, 0), 0.056, 0.056, 8, true);
        k.Colour(GoldLight); k.Tube(P, V(-0.098, -0.22, 0), V(-0.113, -0.32, 0), 0.043, 0.043, 7, true);
    }
}

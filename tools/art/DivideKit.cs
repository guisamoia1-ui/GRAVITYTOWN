// DivideKit: what only The Divide has. Neutral ground belongs to neither side, so its things are of pale stone, dark iron and
// brass, and the ward that stands in the chasm gets them in the materials of Downtown (LowerCity.Skin).
// References: REF-003 A (lattice lift against the cliff), REF-003 D (watch towers with teal roofs, iron arch), REF-006 A
// (freight basket under a green ring), REF-008 A, B and D (rings, marked edges, nets). C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    static bool ThingDivide(CityKit k, string name)
    {
        switch (name)
        {
            // the mouth of a shaft, for the upper side what HazardEdge and ShaftRing are for the lower one
            case "MarkEdge":
                k.Box(Hazard, -7, 0.02, -0.7, 7, 0.07, 0.7, "d");
                foreach (double u in new double[] { -7.2, 7.2 }) { k.Box(CityKit.Petrol, u - 0.35, 0, -0.35, u + 0.35, 9.6, 0.35, "d"); k.Box(CityKit.Brass, u - 0.5, 0, -0.5, u + 0.5, 0.8, 0.5, "d"); k.Box(CityKit.Glow, u - 0.42, 7.4, -0.42, u + 0.42, 8.4, 0.42); k.Ball(CityKit.Brass, u, 10.5, 0, 0.4, 0.4, 0.4, 8, 6); }
                k.Box(CityKit.Petrol, -7.6, 9.4, -0.4, 7.6, 10.2, 0.4); return true;
            case "ShaftHoop":
                foreach (double e in new double[] { -6.7, 6.7 }) { k.Box(CityKit.Petrol, -7, -0.4, e - 0.3, 7, 0.4, e + 0.3); k.Box(CityKit.Petrol, e - 0.3, -0.4, -7, e + 0.3, 0.4, 7); double i = e * 0.95; k.Box(CityKit.Glow, -6.2, -0.14, i - 0.08, 6.2, 0.14, i + 0.08); k.Box(CityKit.Glow, i - 0.08, -0.14, -6.2, i + 0.08, 0.14, 6.2); }
                foreach (double u in new double[] { -6.9, 6.9 }) foreach (double w in new double[] { -6.9, 6.9 }) k.Ball(CityKit.Brass, u, 0, w, 0.55, 0.55, 0.55, 8, 6); return true;
            case "WatchTower": WatchTower(k); return true;
            case "Counterweight": Counterweight(k); return true;
            case "SpanArch": SpanArch(k); return true;
            case "PlumbFrame":
                foreach (double u in new double[] { -1, 1 }) foreach (double w in new double[] { -1, 1 })
                    {
                        k.Box(CityKit.Stone, u * 5.6 - 0.9, 0, w * 5.6 - 0.9, u * 5.6 + 0.9, 1.1, w * 5.6 + 0.9, "d"); k.Bar(CityKit.Petrol, V(u * 5.6, 1, w * 5.6), V(u * 1.9, 13, w * 1.9), 0.62);
                        k.Box(CityKit.Brass, u * 5.6 - 0.55, 1.1, w * 5.6 - 0.55, u * 5.6 + 0.55, 1.5, w * 5.6 + 0.55); k.Bar(CityKit.Brass, V(u * 3.75, 7, w * 3.75), V(u * 3.75, 7, -w * 3.75), 0.16); k.Bar(CityKit.Brass, V(u * 3.75, 7, w * 3.75), V(-u * 3.75, 7, w * 3.75), 0.16);
                    }
                Hoop(k, CityKit.Petrol, 0, 13, 0, 2.7, 0.5); Hoop(k, CityKit.Brass, 0, 12, 0, 1.5, 0.22); foreach (double u in new double[] { -1, 1 }) k.Bar(CityKit.Brass, V(u * 1.5, 12, 0), V(u * 2.6, 12.9, 0), 0.24);
                Hoop(k, CityKit.Brass, 0, 0.05, 0, 4.4, 0.16); Hoop(k, CityKit.Brass, 0, 0.05, 0, 1.6, 0.16); for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6; k.Bar(CityKit.Brass, V(Math.Cos(g) * 3.8, 0.05, Math.Sin(g) * 3.8), V(Math.Cos(g) * 4.4, 0.05, Math.Sin(g) * 4.4), i % 3 == 0 ? 0.3 : 0.14); }
                return true;
            case "PlumbBob": // hangs from the origin; the client turns it when gravity turns (LiveProps.luau)
                k.Tube(CityKit.Iron, V(0, 0, 0), V(0, -2.6, 0), 0.13, 0.13, 8, true); k.Ball(CityKit.Brass, 0, 0, 0, 0.42, 0.42, 0.42, 10, 8); k.Tube(CityKit.Copper, V(0, -2.5, 0), V(0, -3.1, 0), 0.75, 0.95, 14, true);
                k.Tube(CityKit.Brass, V(0, -3.1, 0), V(0, -4.3, 0), 1.15, 1.15, 16, true); k.Tube(CityKit.Brass, V(0, -4.3, 0), V(0, -7.4, 0), 1.15, 0.08, 16, true); k.Tube(CityKit.Petrol, V(0, -3.5, 0), V(0, -3.9, 0), 1.2, 1.2, 16, true); return true;
            case "LiftFrame": // 40.4 studs of the mast, around a shaft of 14 by 14; the side towards +x stays open to look out
                foreach (double u in new double[] { -7.9, 7.9 }) foreach (double w in new double[] { -7.9, 7.9 }) k.Box(CityKit.Petrol, u - 0.5, 0, w - 0.5, u + 0.5, 40.4, w + 0.5, "td");
                for (int i = 0; i < 2; i++)
                {
                    double v = i * 20.2; foreach (double e in new double[] { -7.9, 7.9 }) { k.Box(CityKit.Petrol, -7.9, v, e - 0.35, 7.9, v + 0.9, e + 0.35, "lr"); k.Box(CityKit.Petrol, e - 0.35, v, -7.9, e + 0.35, v + 0.9, 7.9, "bf"); k.Bar(CityKit.Copper, V(-7.6, v + 1, e), V(7.6, v + 20, e), 0.26); k.Bar(CityKit.Copper, V(7.6, v + 1, e), V(-7.6, v + 20, e), 0.26); }
                    k.Bar(CityKit.Copper, V(-7.9, v + 1, -7.6), V(-7.9, v + 20, 7.6), 0.26); k.Bar(CityKit.Copper, V(-7.9, v + 1, 7.6), V(-7.9, v + 20, -7.6), 0.26);
                    foreach (double w in new double[] { -7.9, 7.9 }) { k.Box(CityKit.Brass, 7.2, v - 0.1, w - 0.7, 8.6, v + 1.1, w + 0.7); k.Box(CityKit.Glow, 7.6, v + 9.6, w - 0.6, 8.2, v + 10.8, w + 0.6); }
                }
                return true;
            case "LiftWheel":
                Hoop(k, CityKit.Petrol, 0, 6, 0, 10, 1.1); Hoop(k, CityKit.Brass, 0, 6.8, 0, 10, 0.3); Hoop(k, CityKit.Brass, 0, 5.2, 0, 10, 0.3); for (int i = 0; i < 4; i++) { double g = i * Math.PI / 2 + Math.PI / 4, c = Math.Cos(g), s = Math.Sin(g); k.Bar(CityKit.Petrol, V(c * 2, 6, s * 2), V(c * 10, 6, s * 10), 0.8); k.Bar(CityKit.Petrol, V(c * 11.1, 0, s * 11.1), V(c * 10, 6, s * 10), 0.9); k.Box(CityKit.Brass, c * 10 - 0.9, 5, s * 10 - 0.9, c * 10 + 0.9, 7, s * 10 + 0.9); }
                k.Tube(CityKit.Brass, V(0, 3.4, 0), V(0, 8, 0), 1.7, 1.7, 14, true); k.Tube(CityKit.Iron, V(-3, 9.6, 0), V(3, 9.6, 0), 2.4, 2.4, 16, true); foreach (double u in new double[] { -3, 3 }) { k.Tube(CityKit.Copper, V(u - 0.2, 9.6, 0), V(u + 0.2, 9.6, 0), 3, 3, 16, true); k.Bar(CityKit.Petrol, V(u * 1.2, 6, 0), V(u * 1.2, 10, 0), 0.7); } return true;
            case "LiftCar": LiftCar(k); return true;
        }
        return ThingGuild(k, name);
    }

    // A guard tower on a stone corbel: it hangs beside the way and never stands in it (REF-003 D).
    static void WatchTower(CityKit k)
    {
        const string body = "BrickCream", roof = "RoofMetal"; const double r = 4.4;
        k.Box(body, -r, -10, -r, r, 22, r, "td"); foreach (double u in new double[] { -r, r }) foreach (double w in new double[] { -r, r }) for (double v = -10; v < 21; v += 3.2) { double t = ((int)((v + 10) / 3.2)) % 2 == 0 ? 0.95 : 0.6; k.Box(CityKit.Stone, u - t, v, w - t, u + t, v + 2.9, w + t, "td"); }
        double[] tip = V(0, -26, 0); double[][] c = { V(-r - 0.4, -10, r + 0.4), V(r + 0.4, -10, r + 0.4), V(r + 0.4, -10, -r - 0.4), V(-r - 0.4, -10, -r - 0.4) }; for (int i = 0; i < 4; i++) k.Face(CityKit.Stone, tip, c[(i + 1) % 4], c[i]); k.Tube(CityKit.Brass, V(0, -26, 0), V(0, -28.4, 0), 0.7, 0.1, 8, true);
        foreach (double v in new double[] { -10.4, 6, 21 }) k.Box(CityKit.Stone, -r - 0.8, v, -r - 0.8, r + 0.8, v + 1, r + 0.8);
        KitFrame f = k.F;
        for (int side = 0; side < 4; side++)
        {
            double a = side * Math.PI / 2; double[] w = f.Turn(V(Math.Sin(a), 0, Math.Cos(a))), at = f.Point(V(Math.Sin(a) * r, 0, Math.Cos(a) * r)); k.F = new KitFrame(at[0], at[1], at[2], f.U, w);
            Pane(k, -1.2, 1.2, 10.4, 15.2, 0, "WindowLit_A"); Pane(k, -1.2, 1.2, -5, -0.6, 0, "WindowLit_B"); for (int i = -1; i <= 1; i++) k.Box(CityKit.Stone, i * 3.3 - 0.8, 22, -0.4, i * 3.3 + 0.8, 24.2, 0.8, "d");
            k.Box(CityKit.Iron, -0.15, 8.6, 0, 0.15, 8.9, 1.8); k.Lantern(0, 8.7, 1.7, 0.4, 1.3); k.F = f;
        }
        foreach (double u in new double[] { -3.7, 3.7 }) foreach (double w in new double[] { -3.7, 3.7 }) k.Box(CityKit.Wood, u - 0.35, 22, w - 0.35, u + 0.35, 28.6, w + 0.35, "td");
        const double e = 6; double[] top = V(0, 34.6, 0); double[][] q = { V(-e, 28.4, e), V(e, 28.4, e), V(e, 28.4, -e), V(-e, 28.4, -e) }; k.Box(CityKit.Wood, -e, 28, -e, e, 28.4, e); for (int i = 0; i < 4; i++) { k.Face(roof, q[i], q[(i + 1) % 4], top); k.Bar(CityKit.Copper, q[i], top, 0.4); }
        k.Tube(CityKit.Brass, V(0, 34.2, 0), V(0, 37.4, 0), 0.22, 0.12, 8, true); k.Ball(CityKit.Brass, 0, 35.4, 0, 0.6, 0.6, 0.6, 10, 8); k.Lantern(0, 28, 0, 1.4, 1.8);
    }

    // What balances the lift and the bridge: stone in iron straps on two chains, and its sheave far above.
    static void Counterweight(CityKit k)
    {
        k.Box(CityKit.Stone, -3, -9, -2, 3, 0, 2); foreach (double v in new double[] { -8.2, -4.9, -1.5 }) k.Box(CityKit.Iron, -3.15, v, -2.15, 3.15, v + 0.7, 2.15); foreach (double u in new double[] { -2, 2 }) k.Box(CityKit.Copper, u - 0.45, -9.15, -2.25, u + 0.45, 0.15, 2.25);
        k.Colour("#c9a24a"); k.Box(CityKit.Paint, -1.1, -6.6, 2.02, 1.1, -3.4, 2.12); k.Box(CityKit.Iron, -3.2, 0, -0.5, 3.2, 0.8, 0.5); foreach (double u in new double[] { -2.3, 2.3 }) { k.Bar(CityKit.Iron, V(u, 0.6, 0), V(u, 52, 0), 0.22); for (double v = 3; v < 51; v += 3) k.Box(CityKit.Iron, u - 0.26, v, -0.26, u + 0.26, v + 0.9, 0.26); }
        k.Tube(CityKit.Petrol, V(-3.1, 52, 0), V(3.1, 52, 0), 0.5, 0.5, 10, true); foreach (double u in new double[] { -2.3, 2.3 }) { k.Tube(CityKit.Copper, V(u - 0.3, 52, 0), V(u + 0.3, 52, 0), 2.2, 2.2, 18, true); k.Tube(CityKit.Brass, V(u - 0.42, 52, 0), V(u + 0.42, 52, 0), 0.8, 0.8, 12, true); }
        k.Box(CityKit.Petrol, -3.6, 51.4, -0.6, -3, 58, 0.6); k.Box(CityKit.Petrol, 3, 51.4, -0.6, 3.6, 58, 0.6);
    }

    // The iron arch under the bridge, 62 studs from springer to springer; the origin lies in the middle under the floor.
    static void SpanArch(CityKit k)
    {
        const int n = 14; const double half = 31, drop = 21; Func<int, double[]> at = delegate(int i) { double t = 2.0 * i / n - 1; return V(t * half, -2.4 - drop * t * t, 0); };
        foreach (double w in new double[] { -9, 9 })
        {
            k.Box(CityKit.Petrol, -half, -1.6, w - 0.6, half, -0.2, w + 0.6); k.Box(CityKit.Copper, -half, -1.75, w - 0.75, half, -1.45, w + 0.75);
            for (int i = 0; i < n; i++)
            {
                double[] a = at(i), b = at(i + 1); k.Bar(CityKit.Petrol, V(a[0], a[1], w), V(b[0], b[1], w), 1.15); k.Bar(CityKit.Copper, V(a[0], a[1] - 0.7, w), V(b[0], b[1] - 0.7, w), 0.4); if (i > 0) k.Bar(CityKit.Petrol, V(a[0], a[1], w), V(a[0], -1, w), 0.4);
                if (i > 0 && i < n - 1) k.Bar(CityKit.Iron, V(a[0], a[1], w), V(b[0], -1, w), 0.22);
            }
        }
        for (int i = 1; i < n; i += 2) { double[] a = at(i); k.Bar(CityKit.Iron, V(a[0], a[1], -9), V(a[0], a[1], 9), 0.4); }
        foreach (double u in new double[] { -half, half }) { k.Box(CityKit.Stone, u - 2.4, -28, -11, u + 2.4, -0.4, 11, "t"); k.Box("BrickCream", u - 1.9, -40, -10.4, u + 1.9, -28, 10.4, "t"); k.Box(CityKit.Stone, u - 2.8, -24, -11.4, u + 2.8, -22.6, 11.4); foreach (double w in new double[] { -11.2, 11.2 }) k.Box(CityKit.Glow, u - 0.5, -14, w - 0.3, u + 0.5, -12.4, w + 0.3); }
    }

    // The basket of the public lift (REF-006 A): a floor of 11 by 11, mesh on the sides, doors to +z and +x.
    static void LiftCar(CityKit k)
    {
        const double r = 5.6; k.Box(CityKit.Wood, -r, -0.9, -r, r, 0, r); foreach (double e in new double[] { -r, r }) { k.Box(CityKit.Brass, -r - 0.3, -1.3, e - 0.35, r + 0.3, -0.1, e + 0.35); k.Box(CityKit.Brass, e - 0.35, -1.3, -r, e + 0.35, -0.1, r); }
        k.Box(Hazard, -4.4, 0.01, r - 1, 4.4, 0.05, r, "d"); k.Box(Hazard, r - 1, 0.01, -4.4, r, 0.05, 4.4, "d"); Hoop(k, CityKit.Brass, 0, 0.04, 0, 3.4, 0.14);
        foreach (double u in new double[] { -r, r }) foreach (double w in new double[] { -r, r }) { k.Box(CityKit.Petrol, u - 0.35, 0, w - 0.35, u + 0.35, 10, w + 0.35, "td"); k.Ball(CityKit.Brass, u, 10.3, w, 0.5, 0.5, 0.5, 8, 6); k.Bar(CityKit.Iron, V(u, 10, w), V(0, 13.6, 0), 0.2); }
        foreach (int side in new int[] { 0, 1 }) // the two closed sides: -x and -z
        {
            Func<double, double, double[]> at = delegate(double u, double v) { return side == 0 ? V(-r, v, u) : V(u, v, -r); }; foreach (double v in new double[] { 0.6, 4 }) k.Bar(CityKit.Petrol, at(-r, v), at(r, v), 0.3); for (int i = -4; i <= 4; i++) { k.Bar(CityKit.Brass, at(i * 1.2 - 0.6, 0.6), at(i * 1.2 + 0.6, 4), 0.08); k.Bar(CityKit.Brass, at(i * 1.2 + 0.6, 0.6), at(i * 1.2 - 0.6, 4), 0.08); }
        }
        foreach (double e in new double[] { -r, r }) { k.Box(CityKit.Petrol, -r, 9.4, e - 0.25, r, 10, e + 0.25); k.Box(CityKit.Petrol, e - 0.25, 9.4, -r, e + 0.25, 10, r); }
        k.Box("RoofMetal", -r - 0.4, 10, -r - 0.4, r + 0.4, 10.3, r + 0.4); k.Tube(CityKit.Brass, V(0, 10.2, 0), V(0, 14.6, 0), 0.9, 0.7, 12, true); foreach (double w in new double[] { -2, 2 }) k.Lantern(w, 10, w, 0.6, 1.1);
        k.Box(CityKit.Petrol, -r + 0.3, 0, -1.2, -r + 1.6, 3.2, 1.2, "d"); k.Bar(CityKit.Iron, V(-r + 1, 3.2, 0), V(-r + 1.8, 4.6, 0), 0.18); k.Ball(CityKit.Brass, -r + 1.8, 4.7, 0, 0.3, 0.3, 0.3, 8, 6); // its lever
    }
}

// EquipmentKit: the six pieces of equipment of GT-U06 and the two kinds of cargo that look different, drawn with CityKit.
// Reference: references/boards/REF-K01-uptown-equipment.png (petrol enamel, brass, stitched leather, canvas, amber lamps).
// Original work; what the board shows and what a limb of an avatar can carry is told apart in development/ASSET_REGISTER.md.
//
// Every model stands in the space of the limb that wears it, for the plain R15 body: lower arm 1 x 1 x 1, lower torso
// 2 x 0.4 x 1, upper torso 2 x 1.6 x 1, front along -z, all in studs. GearArt.luau stretches it to other bodies. All of it
// is painted geometry in one mesh ("Detail"); only glass is a second one. Lamps and signs are parts the game itself lights.
// C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    public static readonly string[] Equipment = { "GearMk2", "GearMk3", "GearLinekeeper", "GearCradle", "GearFreight", "GearFreightPack", "GearWindrunner", "GearWindrunnerRings", "CrateFragile", "CrateGlass", "CrateHeavy", "ParcelFragile", "ParcelGlass", "GearScrapDial", "GearRivetline", "GearDualCoil", "GearShockCrate", "GearRailHarness", "GearRailPack", "GearTether", "GearTetherRings", "GearHook", "GearHookClaw", "GearHookHolster", "GearHarness", "GearHarnessClip", "GearStabilizer", "TrialRing", "TrialDisc", "DriftlingCore", "DriftlingShard", "DriftlingChip", "GuardianCore", "GuardianRing", "GuardianPlate", "TrialsLectern" };

    const string P = CityKit.Paint;
    static string Teal = "#38717a", TealWorn = "#84b2ae", TealDark = "#234d52", Gold = "#c39544", GoldLight = "#ecca80", GoldDark = "#83602a";
    static string Leather = "#5e3b28", LeatherEdge = "#8a5a3b", LeatherDark = "#3a2318", Thread = "#d9bf8f", Canvas = "#b39a72", CanvasDark = "#8d7755";
    static string Steel = "#8f9291", SteelLight = "#bfc3c1", SteelDark = "#4d5153", Ivory = "#efe4ca", Ink = "#2b2824", Needle = "#dd6a20", Coil = "#c46a34", Unlit = "#7d4a17";

    public static CityKit DrawEquipment(string name)
    {
        CityKit k = new CityKit(); k.Small = true; if (Blend.Has(name)) { k.F = KitFrame.Facing(0, 0, 0, 0, false); Blend.Into(k, name); return k; }
        k.OwnLight = name.StartsWith("Driftling"); // painted while the game runs, as the guardian is
        switch (name)
        {
            case "GearMk2": Controller(k, false); break;
            case "GearMk3": Controller(k, true); break;
            case "GearLinekeeper": Linekeeper(k); break;
            case "GearCradle": Cradle(k); break;
            case "GearFreight": Freight(k); break;
            case "GearFreightPack": FreightPack(k); break;
            case "GearWindrunner": Windrunner(k); break;
            case "GearWindrunnerRings": WindrunnerRings(k); break;
            case "CrateFragile": CrateFragile(k, false); break;
            case "CrateGlass": CrateFragile(k, true); break;
            case "CrateHeavy": CrateHeavy(k); break;
            case "ParcelFragile": Seedling(k, 0, 0, 0, 1.0, 3); break;
            case "ParcelGlass": Lens(k, 0, 0, 0, 1.0); break;
            default: if (!DrawHook(k, name) && !DrawHarness(k, name) && !DrawLowEquipment(k, name) && !DrawAdventure(k, name)) throw new ArgumentException("no equipment named " + name); break;
        }
        return k;
    }

    // --- shapes that repeat -----------------------------------------------------------------------------------------

    static double[] Plus(double[] a, double[] b, double t) { return V(a[0] + b[0] * t, a[1] + b[1] * t, a[2] + b[2] * t); }
    static double[] Cross(double[] a, double[] b) { return V(a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]); }
    static double Dot(double[] a, double[] b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
    static double[] One(double[] a) { double l = Math.Sqrt(Dot(a, a)); return V(a[0] / l, a[1] / l, a[2] / l); }

    // A flat face that looks towards `to`, whatever the order of its corners.
    static void Toward(CityKit k, double[] to, params double[][] c)
    {
        double[] n = Cross(Plus(c[1], c[0], -1), Plus(c[2], c[1], -1));
        if (Dot(n, to) < 0) Array.Reverse(c);
        k.Face(P, c);
    }

    // A plate with cut corners and a worn edge, standing out along w.
    static void Plate(CityKit k, string colour, string edge, double u, double v, double hu, double hv, double cut, double w0, double w1, double bevel)
    {
        double[][] rim = new double[8][], top = new double[8][], foot = new double[8][];
        for (int pass = 0; pass < 2; pass++)
        {
            double a = hu - (pass == 0 ? 0 : bevel), b = hv - (pass == 0 ? 0 : bevel), c = pass == 0 ? cut : cut * 0.9, w = pass == 0 ? w1 - bevel : w1;
            double[][] ring = { V(u + a, v - b + c, w), V(u + a, v + b - c, w), V(u + a - c, v + b, w), V(u - a + c, v + b, w), V(u - a, v + b - c, w), V(u - a, v - b + c, w), V(u - a + c, v - b, w), V(u + a - c, v - b, w) };
            if (pass == 0) rim = ring; else top = ring;
        }
        for (int i = 0; i < 8; i++) foot[i] = V(rim[i][0], rim[i][1], w0);
        k.Colour(colour); k.Face(P, top);
        k.Mix(colour, "#101010", 0.18); for (int i = 0; i < 8; i++) { int j = (i + 1) % 8; k.Face(P, foot[i], foot[j], rim[j], rim[i]); }
        k.Colour(edge); for (int i = 0; i < 8; i++) { int j = (i + 1) % 8; k.Face(P, rim[i], rim[j], top[j], top[i]); }
    }

    // A block whose front edge is lit, for brass and steel.
    static void Block(CityKit k, string colour, string light, double u0, double v0, double w0, double u1, double v1, double w1)
    {
        double b = Math.Min(0.025, Math.Min(u1 - u0, v1 - v0) * 0.25), m = w1 - b;
        k.Mix(colour, "#101010", 0.15); k.Box(P, u0, v0, w0, u1, v1, m, "bf");
        k.Colour(light);
        k.Face(P, V(u0, v0, m), V(u1, v0, m), V(u1 - b, v0 + b, w1), V(u0 + b, v0 + b, w1)); k.Face(P, V(u1, v0, m), V(u1, v1, m), V(u1 - b, v1 - b, w1), V(u1 - b, v0 + b, w1));
        k.Face(P, V(u1, v1, m), V(u0, v1, m), V(u0 + b, v1 - b, w1), V(u1 - b, v1 - b, w1)); k.Face(P, V(u0, v1, m), V(u0, v0, m), V(u0 + b, v0 + b, w1), V(u0 + b, v1 - b, w1));
        k.Colour(colour); k.Face(P, V(u0 + b, v0 + b, w1), V(u1 - b, v0 + b, w1), V(u1 - b, v1 - b, w1), V(u0 + b, v1 - b, w1));
    }

    static void Screw(CityKit k, double u, double v, double w, double r)
    {
        k.Colour(GoldLight); k.Lathe(P, V(u, v, w), V(0, 0, 1), 6, V(r, 0, 0), V(r * 0.75, r * 0.7, 0), V(0, r * 0.7, 0));
        k.Colour(GoldDark); k.Face(P, V(u - r * 0.55, v - r * 0.2, w + r * 0.74), V(u - r * 0.4, v - r * 0.35, w + r * 0.74), V(u + r * 0.55, v + r * 0.2, w + r * 0.74), V(u + r * 0.4, v + r * 0.35, w + r * 0.74));
    }

    // A strap that lies on something: `at` its middle line, `out` where it looks, `side` half its width, for every point.
    static void Strap(CityKit k, string colour, double[][] at, double[][] outs, double[][] side, double thick, bool closed, int stitches)
    {
        int n = at.Length;
        for (int i = 0; i < (closed ? n : n - 1); i++)
        {
            int j = (i + 1) % n; double[] a = Plus(at[i], outs[i], thick), b = Plus(at[j], outs[j], thick), face = Plus(outs[i], outs[j], 1);
            k.Colour(colour); Toward(k, face, Plus(a, side[i], -1), Plus(a, side[i], 1), Plus(b, side[j], 1), Plus(b, side[j], -1));
            k.Colour(LeatherEdge);
            for (int s = -1; s <= 1; s += 2) Toward(k, V(side[i][0] * s, side[i][1] * s, side[i][2] * s), Plus(a, side[i], s), Plus(b, side[j], s), Plus(at[j], side[j], s), Plus(at[i], side[i], s));
            double[] run = Plus(b, a, -1); double length = Math.Sqrt(Dot(run, run));
            int marks = Math.Min(stitches, (int)(length / 0.1)); if (marks < 1) continue;
            k.Colour(Thread); double[] dir = One(run), up = One(face);
            for (int s = -1; s <= 1; s += 2)
                for (int q = 0; q < marks; q++)
                {
                    double t = (q + 0.5) / marks; double[] mid = Plus(Plus(Plus(a, run, t), side[i], s * 0.8), up, 0.006), across = One(side[i]);
                    double half = Math.Min(0.035, length / marks * 0.32);
                    Toward(k, up, Plus(Plus(mid, dir, -half), across, -0.009), Plus(Plus(mid, dir, half), across, -0.009), Plus(Plus(mid, dir, half), across, 0.009), Plus(Plus(mid, dir, -half), across, 0.009));
                }
        }
    }

    // A strap all the way round a limb, in the plane of two axes; `side` is half its width along the third.
    static void Loop(CityKit k, string colour, double[] a, double[] b, double[] side, double ha, double hb, double round, double thick, int stitches)
    {
        List<double[]> at = new List<double[]>(), outs = new List<double[]>(), sides = new List<double[]>();
        for (int q = 0; q < 4; q++)
            for (int i = 0; i <= 2; i++)
            {
                double g = (q * 90 + i * 45) * Math.PI / 180, x = Math.Cos(g), y = Math.Sin(g);
                double ca = (q == 0 || q == 3 ? 1 : -1) * (ha - round), cb = (q < 2 ? 1 : -1) * (hb - round);
                double[] o = V(a[0] * x + b[0] * y, a[1] * x + b[1] * y, a[2] * x + b[2] * y);
                at.Add(V(a[0] * ca + b[0] * cb + o[0] * round, a[1] * ca + b[1] * cb + o[1] * round, a[2] * ca + b[2] * cb + o[2] * round)); outs.Add(o); sides.Add(side);
            }
        Strap(k, colour, at.ToArray(), outs.ToArray(), sides.ToArray(), thick, true, stitches);
    }

    // A square buckle that lies in the plane of the frame, with its prong.
    static void Buckle(CityKit k, double u, double v, double w, double hu, double hv, double bar, bool prongUp)
    {
        k.Colour(Gold); k.Sweep(P, new double[][] { V(u - hu, v - hv, w), V(u + hu, v - hv, w), V(u + hu, v + hv, w), V(u - hu, v + hv, w) }, V(0, 0, 1), bar * 0.7, bar, 4, true);
        k.Colour(GoldLight); if (prongUp) k.Bar(P, V(u, v - hv, w + bar * 0.6), V(u, v + hv * 1.05, w + bar * 0.8), bar * 0.7); else k.Bar(P, V(u - hu, v, w + bar * 0.6), V(u + hu * 1.05, v, w + bar * 0.8), bar * 0.7);
    }

    static double[][] Arc(double[] middle, double[] a, double[] b, double ra, double rb, double from, double to, int steps)
    {
        double[][] p = new double[steps + 1][];
        for (int i = 0; i <= steps; i++) { double g = (from + (to - from) * i / steps) * Math.PI / 180; p[i] = Plus(Plus(middle, a, Math.Cos(g) * ra), b, Math.Sin(g) * rb); }
        return p;
    }

    // Cream dial with ticks, one or two needles and a hub, inside a brass bezel.
    static void Gauge(CityKit k, double u, double v, double w, double r, int sides, int ticks, double angle, bool second)
    {
        double[] at = V(u, v, w), up = V(0, 0, 1);
        k.Colour(Gold); k.Lathe(P, at, up, sides, V(r * 1.36, 0, 0), V(r * 1.36, r * 0.24, 0)); k.Colour(GoldLight); k.Lathe(P, at, up, sides, V(r * 1.36, r * 0.24, 0), V(r * 1.22, r * 0.42, 0));
        k.Colour(Gold); k.Lathe(P, at, up, sides, V(r * 1.22, r * 0.42, 0), V(r * 1.05, r * 0.42, 0)); k.Colour(GoldDark); k.Lathe(P, at, up, sides, V(r * 1.05, r * 0.42, 0), V(r, r * 0.1, 0));
        double face = w + r * 0.12; k.Colour(Ivory); k.Disc(P, u, v, face, r * 1.01, sides);
        k.Colour(Ink);
        for (int i = 0; i < ticks; i++)
        {
            double g = (i * 360.0 / ticks + 90) * Math.PI / 180, c = Math.Cos(g), s = Math.Sin(g), inner = i % 3 == 0 ? 0.72 : 0.82, t = r * (i % 3 == 0 ? 0.032 : 0.02);
            k.Face(P, V(u + c * r * inner + s * t, v + s * r * inner - c * t, face + 0.004), V(u + c * r * 0.93 + s * t, v + s * r * 0.93 - c * t, face + 0.004), V(u + c * r * 0.93 - s * t, v + s * r * 0.93 + c * t, face + 0.004), V(u + c * r * inner - s * t, v + s * r * inner + c * t, face + 0.004));
        }
        if (second) { k.Colour(SteelDark); k.Ring(P, u, v, r * 0.5, r * 0.62, face, face + r * 0.05, 0, 360, 14, 1); Hand(k, u, v, face + r * 0.09, r * 0.86, r * 0.055, 250); }
        Hand(k, u, v, face + r * 0.14, r * 0.88, r * 0.075, angle);
        k.Colour(Gold); k.Lathe(P, V(u, v, face), up, 8, V(r * 0.2, 0, 0), V(r * 0.17, r * 0.2, 0), V(0, r * 0.24, 0));
    }

    static void Hand(CityKit k, double u, double v, double w, double length, double half, double angle)
    {
        double g = angle * Math.PI / 180, c = Math.Cos(g), s = Math.Sin(g); double[] tip = V(u + c * length, v + s * length, w), a = V(u + s * half, v - c * half, w), b = V(u - s * half, v + c * half, w), ridge = V(u, v, w + half * 0.8);
        k.Colour(Needle); k.Face(P, a, tip, ridge); k.Colour("#f08c3c"); k.Face(P, ridge, tip, b);
    }

    // The frame of a lamp and its dead glass; the game puts the light in front of it (GearArt.luau).
    static void Lamp(CityKit k, double u, double v, double w, double hu, double hv)
    {
        Block(k, Gold, GoldLight, u - hu - 0.03, v - hv - 0.03, w, u + hu + 0.03, v + hv + 0.03, w + 0.03);
        k.Colour(Unlit); k.Face(P, V(u - hu, v - hv, w + 0.032), V(u + hu, v - hv, w + 0.032), V(u + hu, v + hv, w + 0.032), V(u - hu, v + hv, w + 0.032));
    }

    static void Slots(CityKit k, double u0, double u1, double v0, double v1, double w, int count)
    {
        k.Colour(Ink); double step = (v1 - v0) / count;
        for (int i = 0; i < count; i++) k.Face(P, V(u0, v0 + step * (i + 0.2), w), V(u1, v0 + step * (i + 0.2), w), V(u1, v0 + step * (i + 0.8), w), V(u0, v0 + step * (i + 0.8), w));
    }

    // A spring, a coil or a wound cable: ridges along an axis.
    static void Ridges(CityKit k, string high, string low, double[] at, double[] axis, double r, double depth, double length, int count, int sides)
    {
        double step = length / count;
        for (int i = 0; i < count; i++)
        {
            k.Colour(high); k.Lathe(P, at, axis, sides, V(r - depth, step * i, 0), V(r, step * (i + 0.5), 0));
            k.Colour(low); k.Lathe(P, at, axis, sides, V(r, step * (i + 0.5), 0), V(r - depth, step * (i + 1), 0));
        }
    }

    // --- 01 and 03: the controllers ---------------------------------------------------------------------------------

    // On the outside of the right lower arm: w = +x away from the body, v = +z, u = +y towards the elbow. The strap runs
    // round the arm, so the top of the dial looks backwards, to the player's own camera.
    static void Controller(CityKit k, bool third)
    {
        k.F = new KitFrame(0, 0, 0, V(0, 0, 1), V(1, 0, 0));
        double hu = third ? 0.45 : 0.37, hv = third ? 0.47 : 0.42, face = third ? 0.74 : 0.7;
        Loop(k, Leather, V(0, 1, 0), V(0, 0, 1), V(0.22, 0, 0), 0.515, 0.515, 0.14, 0.05, 6);
        if (!third) Loop(k, LeatherDark, V(0, 1, 0), V(0, 0, 1), V(0.055, 0, 0), 0.565, 0.565, 0.14, 0.02, 0);
        Plate(k, Teal, TealWorn, 0, 0, hu, hv, 0.13, 0.5, face, 0.045);
        foreach (double s in new double[] { -1, 1 }) { Block(k, Teal, TealWorn, -0.25, s > 0 ? hv - 0.03 : -hv - 0.1, 0.5, 0.25, s > 0 ? hv + 0.1 : -hv + 0.03, 0.62); }
        // The buckle sits on the back of the arm, where the strap closes.
        KitFrame watch = k.F; k.F = new KitFrame(0, 0, 0, V(0, 1, 0), V(0, 0, 1));
        Buckle(k, -0.22, 0, 0.6, 0.13, 0.27, 0.035, false); Block(k, Leather, LeatherEdge, -0.46, -0.24, 0.55, -0.38, 0.24, 0.62);
        k.F = watch;
        if (!third)
        {
            Gauge(k, 0, 0.07, face, 0.225, 18, 12, 48, false);
            Lamp(k, 0, -0.32, face, 0.1, 0.035);
            foreach (double[] c in new double[][] { V(-0.27, 0.32, 0), V(0.27, 0.32, 0), V(-0.27, -0.27, 0), V(0.27, -0.27, 0) }) Screw(k, c[0], c[1], face, 0.042);
            foreach (double[] g in new double[][] { V(0.12, 0.33, 0), V(-0.13, 0.08, 0), V(-0.36, -0.17, 0) }) Block(k, Gold, GoldLight, hu - 0.02, g[0], 0.52, hu + 0.085, g[1], 0.68);
            foreach (double[] g in new double[][] { V(0.14, 0.32, 0), V(-0.34, -0.14, 0) }) Block(k, Gold, GoldLight, -hu - 0.075, g[0], 0.52, -hu + 0.02, g[1], 0.67);
            k.Colour(GoldDark); k.Face(P, V(-0.1, -0.075, face + 0.036), V(0.1, -0.075, face + 0.036), V(0.075, -0.045, face + 0.036), V(-0.075, -0.045, face + 0.036));
            return;
        }
        Gauge(k, -0.1, 0.12, face, 0.225, 18, 12, 40, true);
        // The pod with the coil: the part that tells a Mk III from a Mk II at a glance.
        Plate(k, Teal, TealWorn, 0.38, 0.0, 0.17, 0.4, 0.07, 0.5, 0.82, 0.035);
        k.Colour(Ink); k.Face(P, V(0.28, -0.2, 0.823), V(0.48, -0.2, 0.823), V(0.48, 0.14, 0.823), V(0.28, 0.14, 0.823));
        Ridges(k, "#e08a4c", Coil, V(0.38, -0.19, 0.83), V(0, 1, 0), 0.075, 0.022, 0.32, 5, 8);
        k.Colour(GoldLight); k.Sweep(P, new double[][] { V(0.27, -0.21, 0.83), V(0.49, -0.21, 0.83), V(0.49, 0.15, 0.83), V(0.27, 0.15, 0.83) }, V(0, 0, 1), 0.03, 0.022, 4, true);
        k.Colour(Gold); k.Lathe(P, V(0.38, -0.25, 0.8), V(0, 1, 0), 10, V(0, 0, 0), V(0.11, 0, 0), V(0.11, 0.04, 0), V(0.05, 0.05, 0));
        k.Sweep(P, new double[][] { V(0.38, -0.24, 0.82), V(0.37, -0.33, 0.84), V(0.3, -0.39, 0.82), V(0.2, -0.4, 0.8), V(0.15, -0.44, 0.74), V(0.14, -0.5, 0.62) }, V(0, 0, 1), 0.032, 0.032, 6, false);
        // The lever, folded back over the pod.
        Block(k, Gold, GoldLight, 0.27, 0.22, 0.8, 0.49, 0.36, 0.86); k.Colour(GoldDark); k.Tube(P, V(0.26, 0.29, 0.9), V(0.5, 0.29, 0.9), 0.035, 0.035, 6, true);
        double[] low = V(0.38, 0.29, 0.9), high = V(0.38, 0.55, 1.0); k.Colour(Gold); k.Sweep(P, new double[][] { low, V(0.38, 0.4, 0.95), high }, V(0, -0.36, 0.93), 0.022, 0.075, 4, false);
        k.Colour(GoldLight); for (int i = 0; i < 4; i++) { double t = 0.42 + i * 0.16; double[] c = Plus(low, Plus(high, low, -1), t); k.Bar(P, V(0.33, c[1] - 0.01, c[2] + 0.03), V(0.43, c[1] - 0.01, c[2] + 0.03), 0.018); }
        Block(k, Gold, GoldLight, -0.27, -0.4, face, 0.05, -0.19, face + 0.03); Slots(k, -0.22, 0.0, -0.27, -0.2, face + 0.033, 2); Lamp(k, -0.11, -0.335, face + 0.02, 0.09, 0.03);
        foreach (double[] c in new double[][] { V(-0.36, 0.38, 0), V(0.14, 0.4, 0), V(-0.36, -0.33, 0) }) Screw(k, c[0], c[1], face, 0.042);
        foreach (double[] g in new double[][] { V(0.12, 0.3, 0), V(-0.24, -0.06, 0) }) Block(k, Gold, GoldLight, -0.53, g[0], 0.52, -0.43, g[1], 0.69);
    }

    // --- 02: the belt with the line ---------------------------------------------------------------------------------

    static void Linekeeper(CityKit k)
    {
        double[] x = V(1, 0, 0), z = V(0, 0, 1);
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        Loop(k, Leather, x, z, V(0, 0.2, 0), 1.02, 0.52, 0.12, 0.05, 9); Loop(k, LeatherDark, x, z, V(0, 0.06, 0), 1.07, 0.57, 0.12, 0.025, 0);
        // Front, as everybody else sees it: canvas, the plaque that says what the line does, a slider and a petrol clip.
        k.F = KitFrame.Facing(0, 0, 0, 180, false);
        Block(k, Canvas, "#cdb68d", -0.42, -0.235, 0.55, 0.3, 0.235, 0.62); Plate(k, Teal, TealWorn, -0.06, 0, 0.31, 0.12, 0.03, 0.6, 0.66, 0.02);
        k.Colour(SteelLight); k.Face(P, V(-0.33, -0.075, 0.663), V(0.09, -0.075, 0.663), V(0.09, 0.075, 0.663), V(-0.33, 0.075, 0.663)); Lamp(k, 0.17, 0, 0.655, 0.035, 0.055);
        Block(k, Teal, TealWorn, -0.66, -0.22, 0.56, -0.5, 0.22, 0.63); foreach (double v in new double[] { -0.15, 0.15 }) Screw(k, -0.58, v, 0.63, 0.025);
        Buckle(k, -0.82, 0, 0.63, 0.09, 0.2, 0.028, true); Buckle(k, 0.62, 0, 0.63, 0.1, 0.2, 0.028, true); Block(k, Canvas, "#cdb68d", 0.74, -0.22, 0.55, 0.92, 0.22, 0.61);
        // Back: canvas, the ring in the middle, the hook on the right and the reel on the left hip, where the arm does not reach.
        k.F = KitFrame.Facing(0, 0, 0, 0, false);
        Block(k, Canvas, "#cdb68d", -0.18, -0.225, 0.55, 0.26, 0.225, 0.61); Block(k, Gold, GoldLight, -0.05, -0.02, 0.6, 0.13, 0.13, 0.66);
        k.Colour(Gold); k.Sweep(P, Arc(V(0.04, -0.07, 0.67), x, V(0, 1, 0), 0.075, 0.11, 0, 324, 9), z, 0.02, 0.02, 5, true);
        Block(k, Leather, LeatherEdge, 0.5, -0.24, 0.56, 0.66, 0.12, 0.66); Block(k, Gold, GoldLight, 0.52, -0.08, 0.65, 0.64, -0.02, 0.69);
        // The hook: a pear of brass with a petrol gate.
        k.Colour(Gold); k.Sweep(P, new double[][] { V(0.55, -0.24, 0.67), V(0.61, -0.24, 0.67), V(0.65, -0.3, 0.67), V(0.68, -0.43, 0.67), V(0.65, -0.53, 0.67), V(0.58, -0.57, 0.67), V(0.51, -0.53, 0.67), V(0.48, -0.43, 0.67), V(0.51, -0.3, 0.67) }, z, 0.028, 0.03, 6, true);
        k.Colour(Teal); k.Tube(P, V(0.655, -0.31, 0.67), V(0.675, -0.41, 0.67), 0.042, 0.042, 6, true); k.Colour(GoldLight); k.Tube(P, V(0.5, -0.32, 0.67), V(0.48, -0.42, 0.67), 0.038, 0.038, 6, true);
        // The reel.
        double a = 14 * Math.PI / 180; k.F = new KitFrame(-0.6, 0.03, 0.53, V(0, 1, 0), V(-Math.Sin(a), 0, Math.Cos(a)));
        double[] o = V(0, 0, 0);
        Block(k, Gold, GoldLight, -0.2, -0.22, 0.0, 0.26, 0.2, 0.07); foreach (double v in new double[] { -0.15, 0.13 }) Screw(k, 0.22, v, 0.07, 0.025);
        k.Colour(Gold); k.Lathe(P, o, z, 14, V(0.27, 0.06, 0), V(0.27, 0.1, 0), V(0.18, 0.11, 0));
        Ridges(k, SteelLight, "#6d7172", V(0, 0, 0.1), z, 0.215, 0.022, 0.16, 5, 12);
        k.Colour(GoldDark); k.Lathe(P, o, z, 14, V(0.18, 0.25, 0), V(0.28, 0.26, 0)); k.Colour(Gold); k.Lathe(P, o, z, 14, V(0.28, 0.26, 0), V(0.28, 0.32, 0)); k.Colour(GoldLight); k.Lathe(P, o, z, 14, V(0.28, 0.32, 0), V(0.25, 0.35, 0), V(0.215, 0.35, 0));
        k.Colour(Teal); k.Lathe(P, o, z, 14, V(0.215, 0.345, 0), V(0.05, 0.355, 0)); k.Colour(TealWorn); k.Lathe(P, o, z, 14, V(0.225, 0.352, 0), V(0.2, 0.352, 0));
        for (int i = 0; i < 5; i++) { double g = (i * 72 + 18) * Math.PI / 180; k.Colour(GoldLight); k.Disc(P, Math.Cos(g) * 0.16, Math.Sin(g) * 0.16, 0.36, 0.018, 5); }
        k.Colour(Gold); k.Sweep(P, new double[][] { V(0, 0, 0.385), V(-0.09, -0.13, 0.385), V(-0.13, -0.19, 0.385) }, z, 0.018, 0.035, 4, false); k.Colour(GoldLight); k.Lathe(P, V(0, 0, 0.34), z, 8, V(0.055, 0, 0), V(0.045, 0.07, 0), V(0, 0.075, 0)); k.Lathe(P, V(-0.13, -0.19, 0.37), z, 6, V(0.035, 0, 0), V(0.03, 0.07, 0), V(0, 0.075, 0));
        k.Colour(Gold); foreach (double g in new double[] { 60, 120 }) { double c = Math.Cos(g * Math.PI / 180) * 0.285, s = Math.Sin(g * Math.PI / 180) * 0.285; k.Bar(P, V(c, s, 0.05), V(c, s, 0.31), 0.045); }
        // The line, from the reel to the hook.
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Colour(Steel);
        k.Sweep(P, new double[][] { V(-0.5, -0.17, 0.74), V(-0.36, -0.25, 0.73), V(-0.14, -0.3, 0.7), V(0.12, -0.31, 0.69), V(0.34, -0.27, 0.68), V(0.5, -0.25, 0.67) }, V(0, 1, 0), 0.026, 0.026, 6, false);
        Block(k, Gold, GoldLight, -0.29, -0.32, 0.66, -0.2, -0.22, 0.76); Block(k, Gold, GoldLight, 0.2, -0.34, 0.64, 0.28, -0.24, 0.73);
    }

    // --- 04 and 05: what the back carries ---------------------------------------------------------------------------

    // Two shoulder straps with their buckles, on the front and over the shoulders. w = out of the back.
    static void ShoulderStraps(CityKit k, double u, double half, double low)
    {
        foreach (double s in new double[] { -1, 1 })
        {
            double[][] at = { V(s * u, 0.45, 0.515), V(s * u, 0.77, 0.515), V(s * u, 0.815, 0.44), V(s * u, 0.815, -0.44), V(s * u, 0.77, -0.515), V(s * u, low, -0.515) };
            double r = Math.Sqrt(0.5); double[][] outs = { V(0, 0, 1), V(0, r, r), V(0, 1, 0.1), V(0, 1, -0.1), V(0, r, -r), V(0, 0, -1) };
            double[] side = V(half, 0, 0); Strap(k, Leather, at, outs, new double[][] { side, side, side, side, side, side }, 0.05, false, 8);
            KitFrame before = k.F; k.F = KitFrame.Facing(0, 0, 0, 180, false);
            Buckle(k, s * u, 0.12, 0.585, half + 0.035, 0.1, 0.028, true); Block(k, LeatherDark, LeatherEdge, s * u - half - 0.02, -0.12, 0.53, s * u + half + 0.02, -0.03, 0.59); Block(k, Gold, GoldLight, s * u - half - 0.01, low - 0.02, 0.53, s * u + half + 0.01, low + 0.06, 0.585);
            k.F = before;
        }
        k.Colour(Leather); k.F = KitFrame.Facing(0, 0, 0, 180, false); Block(k, Leather, LeatherEdge, -u, 0.27, 0.53, u, 0.38, 0.6); Buckle(k, 0, 0.325, 0.61, 0.08, 0.085, 0.024, false); k.F = KitFrame.Facing(0, 0, 0, 0, false);
    }

    static void Cradle(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false); double[] up = V(0, 1, 0), z = V(0, 0, 1); double[] foot = V(0, -0.62, 1.0);
        ShoulderStraps(k, 0.52, 0.11, -0.5);
        Block(k, Canvas, "#cdb68d", -0.5, -0.56, 0.51, 0.5, 0.62, 0.6); Block(k, LeatherDark, LeatherEdge, -0.52, -0.36, 0.51, 0.52, -0.22, 0.62);
        // The foot: a petrol drum with a brass rim, on two pipes.
        k.Colour(TealDark); k.Lathe(P, foot, up, 18, V(0, 0, 0), V(0.3, 0, 0), V(0.37, 0.05, 0)); k.Colour(Teal); k.Lathe(P, foot, up, 18, V(0.37, 0.05, 0), V(0.37, 0.24, 0));
        k.Colour(Gold); k.Lathe(P, foot, up, 18, V(0.37, 0.2, 0), V(0.405, 0.22, 0), V(0.405, 0.29, 0)); k.Colour(GoldLight); k.Lathe(P, foot, up, 18, V(0.405, 0.29, 0), V(0.35, 0.315, 0));
        Block(k, Teal, TealWorn, -0.3, -0.58, 0.58, 0.3, -0.32, 0.8);
        // The cushion, sewn in eight.
        k.Colour("#d8c6a2"); k.Lathe(P, foot, up, 16, V(0.345, 0.31, 0), V(0.34, 0.4, 0)); k.Colour("#efe0c0"); k.Lathe(P, foot, up, 16, V(0.34, 0.4, 0), V(0.27, 0.45, 0), V(0.2, 0.42, 0)); k.Colour("#bfa983"); k.Lathe(P, foot, up, 16, V(0.2, 0.42, 0), V(0.17, 0.35, 0), V(0, 0.35, 0));
        k.Colour("#a08a66"); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4 + 0.39, c = Math.Cos(g), s = Math.Sin(g); k.Bar(P, V(c * 0.342, -0.3, 1.0 + s * 0.342), V(c * 0.335, -0.215, 1.0 + s * 0.335), 0.014); k.Bar(P, V(c * 0.335, -0.215, 1.0 + s * 0.335), V(c * 0.265, -0.166, 1.0 + s * 0.265), 0.014); }
        // Dampers on both sides, and the arches they carry over the glass.
        foreach (double s in new double[] { -1, 1 })
        {
            double u = s * 0.47;
            foreach (double w in new double[] { 1.16 })
            {
                double[] at = V(u, -0.4, w);
                k.Colour(Gold); k.Lathe(P, at, up, 8, V(0.055, -0.03, 0), V(0.085, 0.0, 0), V(0.085, 0.09, 0), V(0.06, 0.1, 0)); k.Colour(Teal); k.Lathe(P, at, up, 8, V(0.062, 0.1, 0), V(0.062, 0.17, 0));
                Ridges(k, GoldLight, GoldDark, V(u, -0.23, w), up, 0.062, 0.024, 0.24, 5, 8);
                k.Colour(Gold); k.Lathe(P, V(u, 0.01, w), up, 8, V(0.05, 0, 0), V(0.066, 0.01, 0), V(0.066, 0.06, 0), V(0.03, 0.07, 0)); k.Colour(Steel); k.Tube(P, V(u, 0.07, w), V(u, 0.24, w), 0.032, 0.032, 7, false);
                k.Colour(Gold); k.Sweep(P, new double[][] { V(u, -0.42, w), V(u, -0.52, w), V(s * 0.43, -0.59, w - 0.02), V(s * 0.3, -0.6, w - 0.04) }, z, 0.036, 0.036, 6, false);
            }
            Block(k, Gold, GoldLight, u - 0.06, 0.2, 0.62, u + 0.06, 0.27, 1.23); Block(k, Gold, GoldLight, u - 0.05, -0.38, 0.6, u + 0.05, -0.31, 1.2);
        }
        foreach (double w in new double[] { 0.76, 1.17 }) { k.Colour(Gold); k.Sweep(P, Arc(V(0, 0.24, w), V(1, 0, 0), up, 0.47, 0.34, 0, 180, 10), z, 0.036, 0.036, 6, false); }
        // The head with the lamp.
        Block(k, Gold, GoldLight, -0.2, 0.52, 0.7, 0.2, 0.6, 1.26); Block(k, Gold, GoldLight, -0.15, 0.6, 0.76, 0.15, 0.74, 1.22); Lamp(k, 0, 0.67, 1.215, 0.09, 0.032); k.Colour(GoldLight); k.Lathe(P, V(0, 0.73, 0.98), up, 10, V(0.09, 0, 0), V(0.08, 0.04, 0), V(0, 0.045, 0));
        foreach (double u in new double[] { -0.27, 0.27 }) { double w = 1.0 + Math.Sqrt(0.37 * 0.37 - u * u); Screw(k, u, -0.5, w - 0.01, 0.032); }
        k.Colour(GoldLight); k.Lathe(P, V(0, -0.365, 1.4), z, 10, V(0.06, 0, 0), V(0.045, 0.035, 0), V(0, 0.045, 0));
        // The dome: the only thing here that is not painted.
        k.Small = false; k.Lathe("Glass", foot, up, 18, V(0.352, 0.3, 0), V(0.352, 0.78, 0), V(0.315, 0.96, 0), V(0.21, 1.08, 0), V(0, 1.13, 0)); k.Small = true;
    }

    static void Freight(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false); double[] up = V(0, 1, 0), z = V(0, 0, 1);
        ShoulderStraps(k, 0.54, 0.13, -0.5);
        k.Colour(LeatherDark); k.Box(P, -0.44, -0.42, 0.51, 0.44, 0.5, 0.56, "b");
        // The frame: one bent tube, three rungs, and a sledge that stands on the ground.
        k.Colour(Steel); k.Sweep(P, new double[][] { V(-0.48, -0.56, 0.62), V(0.48, -0.56, 0.62), V(0.55, -0.49, 0.62), V(0.55, 0.7, 0.62), V(0.48, 0.77, 0.62), V(-0.48, 0.77, 0.62), V(-0.55, 0.7, 0.62), V(-0.55, -0.49, 0.62) }, z, 0.045, 0.045, 7, true);
        foreach (double v in new double[] { -0.2, 0.16, 0.52 }) k.Tube(P, V(-0.55, v, 0.62), V(0.55, v, 0.62), 0.032, 0.032, 6, false);
        k.Colour(SteelLight); foreach (double s in new double[] { -1, 1 }) k.Sweep(P, new double[][] { V(s * 0.36, 0.77, 0.62), V(s * 0.36, 0.9, 0.66), V(s * 0.36, 0.95, 0.76), V(s * 0.36, 0.9, 0.86), V(s * 0.36, 0.77, 0.9) }, V(1, 0, 0), 0.036, 0.036, 6, false);
        k.Colour(Steel); k.Tube(P, V(-0.36, 0.78, 0.9), V(0.36, 0.78, 0.9), 0.036, 0.036, 6, true); k.Colour(Leather); k.Tube(P, V(-0.18, 0.78, 0.9), V(0.18, 0.78, 0.9), 0.052, 0.052, 8, true); Block(k, Gold, GoldLight, -0.04, 0.73, 0.9, 0.04, 0.83, 0.97);
        k.Colour(Steel); k.Sweep(P, new double[][] { V(-0.45, -0.56, 0.62), V(-0.45, -0.61, 1.0), V(-0.44, -0.62, 1.36), V(-0.36, -0.62, 1.44), V(0.36, -0.62, 1.44), V(0.44, -0.62, 1.36), V(0.45, -0.61, 1.0), V(0.45, -0.56, 0.62) }, V(0, 1, 0.05), 0.042, 0.042, 7, false);
        // The tray: petrol plates with brass corners, and the ends of the straps.
        k.Colour(TealDark); k.Box(P, -0.54, -0.56, 0.66, 0.54, -0.42, 1.36, "f"); Block(k, Teal, TealWorn, -0.56, -0.57, 1.34, 0.56, -0.36, 1.41);
        foreach (double s in new double[] { -1, 1 })
        {
            KitFrame before = k.F; k.F = KitFrame.Facing(0, 0, 0, s * 90, false); double inner = s > 0 ? -1.36 : 0.66; Block(k, Teal, TealWorn, inner, -0.57, 0.52, inner + 0.7, -0.36, 0.57); Block(k, Gold, GoldLight, s > 0 ? -0.86 : 0.58, -0.6, 0.55, s > 0 ? -0.58 : 0.86, -0.33, 0.61); Block(k, Gold, GoldLight, s > 0 ? -0.74 : 0.56, 0.24, 0.57, s > 0 ? -0.56 : 0.74, 0.46, 0.63); Screw(k, s > 0 ? -0.65 : 0.65, 0.35, 0.63, 0.032); k.F = before;
            foreach (double v in new double[] { -0.52, -0.41 }) { Screw(k, s * 0.5, v, 1.41, 0.024); Screw(k, s * 0.17, v, 1.41, 0.02); }
            Block(k, Leather, LeatherEdge, s * 0.3 - 0.08, -0.6, 1.4, s * 0.3 + 0.08, -0.34, 1.445);
        }
    }

    // What the frame carries when nobody gave it a crate: the canvas roll of the board.
    static void FreightPack(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 0, false); double u = 0.5, v0 = -0.38, v1 = 0.66, w0 = 0.68, w1 = 1.3, r = 0.09;
        k.Colour(Canvas); double[][] front = { V(-u + r, v0 + r, w1), V(u - r, v0 + r, w1), V(u - r, v1 - r, w1), V(-u + r, v1 - r, w1) }, rim = { V(-u, v0, w1 - r), V(u, v0, w1 - r), V(u, v1, w1 - r), V(-u, v1, w1 - r) };
        k.Face(P, front); for (int i = 0; i < 4; i++) { int j = (i + 1) % 4; k.Mix(Canvas, i == 2 ? "#e6d3ab" : CanvasDark, i == 2 ? 0.5 : 0.35); k.Face(P, rim[i], rim[j], front[j], front[i]); }
        k.Mix(Canvas, CanvasDark, 0.45); k.Box(P, -u, v0, w0, u, v1, w1 - r, "fbt"); k.Mix(Canvas, "#e6d3ab", 0.35); k.Box(P, -u, v0, w0, u, v1, w1 - r, "fblrd");
        k.Colour(CanvasDark); foreach (double s in new double[] { -1, 1 }) k.Bar(P, V(s * (u - 0.05), v0 + 0.1, w1 - 0.03), V(s * (u - 0.05), v1 - 0.1, w1 - 0.03), 0.018);
        foreach (double s in new double[] { -1, 1 })
        {
            double c = s * 0.27; double[] side = V(0.075, 0, 0);
            Strap(k, Leather, new double[][] { V(c, v1 + 0.005, w0), V(c, v1 + 0.005, w1 - r), V(c, v1 - r, w1 + 0.005), V(c, v0, w1 + 0.005) }, new double[][] { V(0, 1, 0), V(0, 0.7, 0.7), V(0, 0.7, 0.7), V(0, 0, 1) }, new double[][] { side, side, side, side }, 0.03, false, 7);
            Buckle(k, c, 0.28, w1 + 0.06, 0.105, 0.11, 0.028, true); Block(k, Gold, GoldLight, c - 0.085, -0.26, w1 + 0.02, c + 0.085, -0.17, w1 + 0.055);
        }
        foreach (double v in new double[] { 0.28, -0.1 }) { double[] side = V(0, 0.065, 0); Strap(k, Leather, new double[][] { V(-u - 0.005, v, w0), V(-u - 0.005, v, w1 - r), V(-u + r, v, w1 + 0.002), V(u - r, v, w1 + 0.002), V(u + 0.005, v, w1 - r), V(u + 0.005, v, w0) }, new double[][] { V(-1, 0, 0), V(-0.7, 0, 0.7), V(-0.7, 0, 0.7), V(0.7, 0, 0.7), V(0.7, 0, 0.7), V(1, 0, 0) }, new double[][] { side, side, side, side, side, side }, 0.022, false, 6); }
    }

    // --- 06: the core on the chest ----------------------------------------------------------------------------------

    const double CoreX = 0.4, CoreY = 0.3; // in the frame of the chest: towards the courier's left arm, over the heart

    static void Windrunner(CityKit k)
    {
        double[] z = V(0, 0, 1); k.F = KitFrame.Facing(0, 0, 0, 180, false);
        // One strap over the shoulder, across the back and round the ribs, as on the board.
        double r = Math.Sqrt(0.5), h = 0.095; double[] slant = V(h * 0.45, -h * 0.9, 0), flat = V(h, 0, 0), rib = V(0, -h, 0), behind = V(h * 0.45, -h * 0.9, 0);
        Strap(k, Leather, new double[][] { V(0.2, 0.08, 0.565), V(-0.9, -0.5, 0.565), V(-1.05, -0.58, 0.45), V(-1.05, -0.58, -0.4), V(-0.95, -0.52, -0.515), V(0.55, 0.72, -0.515), V(0.6, 0.83, -0.42), V(0.6, 0.875, 0.42), V(0.56, 0.78, 0.565), V(0.46, 0.5, 0.565) },
            new double[][] { z, V(-0.2, 0, 1), V(-1, 0, 0.3), V(-1, 0, -0.3), V(-0.2, 0, -1), V(0, 0.4, -1), V(0, 1, -0.4), V(0, 1, 0.4), V(0, 0.5, 1), z }, new double[][] { slant, slant, rib, rib, behind, behind, flat, flat, flat, flat }, 0.045, false, 8);
        KitFrame chest = k.F; k.F = new KitFrame(chest.O[0] + chest.R[0] * -0.45, -0.262, -0.6, V(0.46 * chest.R[0] * -1, 0.888, 0), V(0, 0, -1)); Buckle(k, 0, 0, 0.03, 0.12, 0.13, 0.026, false); k.F = chest;
        double u = CoreX, v = CoreY, b = 0.56;
        // The housing: a petrol ring round a dark well, on a back plate.
        Plate(k, TealDark, Teal, u, v - 0.12, 0.33, 0.5, 0.14, b - 0.05, b + 0.05, 0.02);
        double[] at = V(u, v, b + 0.04); k.Colour(Teal); k.Lathe(P, at, z, 18, V(0.35, 0, 0), V(0.35, 0.12, 0)); k.Colour(TealWorn); k.Lathe(P, at, z, 18, V(0.35, 0.12, 0), V(0.32, 0.155, 0)); k.Colour(Teal); k.Lathe(P, at, z, 18, V(0.32, 0.155, 0), V(0.275, 0.155, 0)); k.Colour(Ink); k.Lathe(P, at, z, 18, V(0.275, 0.155, 0), V(0.26, 0.03, 0), V(0, 0.03, 0));
        k.Colour("#ece4d6"); k.Ball(P, u, v, b + 0.22, 0.17, 0.17, 0.17, 14, 8);
        k.Colour(Gold); k.Sweep(P, Arc(V(u, v, b + 0.2), V(1, 0, 0), V(0, 1, 0), 0.29, 0.29, 0, 342, 19), z, 0.022, 0.022, 4, true);
        // Cap, side plates and handles.
        k.Colour(Gold); k.Lathe(P, V(u, v + 0.3, b + 0.14), V(0, 1, 0), 12, V(0.05, 0, 0), V(0.15, 0.03, 0), V(0.14, 0.06, 0), V(0.06, 0.08, 0)); k.Colour(GoldLight); k.Lathe(P, V(u, v + 0.38, b + 0.14), V(0, 1, 0), 8, V(0.05, 0, 0), V(0.05, 0.06, 0), V(0, 0.075, 0));
        foreach (double s in new double[] { -1, 1 })
        {
            Block(k, Gold, GoldLight, u + s * 0.38 - 0.045, v - 0.14, b, u + s * 0.38 + 0.045, v + 0.12, b + 0.15);
            k.Colour(Gold); k.Sweep(P, new double[][] { V(u + s * 0.25, v - 0.3, b + 0.06), V(u + s * 0.28, v - 0.33, b + 0.15), V(u + s * 0.28, v - 0.5, b + 0.15), V(u + s * 0.25, v - 0.53, b + 0.06) }, V(1, 0, 0), 0.026, 0.026, 6, false); Screw(k, u + s * 0.25, v + 0.27, b + 0.05, 0.025);
        }
        // The face below: gauge, lamp and grille.
        Plate(k, Teal, TealWorn, u, v - 0.44, 0.2, 0.24, 0.05, b, b + 0.2, 0.025); Gauge(k, u, v - 0.34, b + 0.2, 0.062, 12, 6, 50, false); Lamp(k, u, v - 0.475, b + 0.195, 0.055, 0.02);
        k.Colour(Ink); k.Face(P, V(u - 0.09, v - 0.63, b + 0.203), V(u + 0.09, v - 0.63, b + 0.203), V(u + 0.09, v - 0.535, b + 0.203), V(u - 0.09, v - 0.535, b + 0.203)); k.Colour(Gold); for (int i = 0; i < 4; i++) k.Bar(P, V(u - 0.066 + i * 0.044, v - 0.63, b + 0.208), V(u - 0.066 + i * 0.044, v - 0.535, b + 0.208), 0.016);
    }

    // The two rings that turn while the core lifts; their middle is the origin of the model.
    static void WindrunnerRings(CityKit k)
    {
        k.F = KitFrame.Facing(0, 0, 0, 180, false); double[] x = V(1, 0, 0), y = V(0, 1, 0), z = V(0, 0, 1), o = V(0, 0, 0);
        k.Colour(Gold); k.Sweep(P, Arc(o, x, z, 0.225, 0.225, 0, 342, 19), y, 0.03, 0.013, 4, true); k.Colour(GoldLight); k.Sweep(P, Arc(o, y, z, 0.205, 0.205, 0, 342, 19), x, 0.028, 0.012, 4, true);
    }

    // --- cargo ------------------------------------------------------------------------------------------------------

    // A young plant in a clay pot. Its foot is at (x, y, z).
    static void Seedling(CityKit k, double x, double y, double z, double s, int seed)
    {
        KitFrame before = k.F; k.F = KitFrame.Facing(x, y, z, seed * 47, false); double[] o = V(0, 0, 0), up = V(0, 1, 0);
        k.Colour("#b4633c"); k.Lathe(P, o, up, 10, V(0.09 * s, 0, 0), V(0.125 * s, 0.16 * s, 0)); k.Colour("#cf7d52"); k.Lathe(P, o, up, 10, V(0.14 * s, 0.16 * s, 0), V(0.14 * s, 0.21 * s, 0), V(0.115 * s, 0.21 * s, 0)); k.Colour("#3b2a1e"); k.Lathe(P, o, up, 10, V(0.115 * s, 0.19 * s, 0), V(0, 0.2 * s, 0));
        k.Colour("#5f8b3e"); k.Bar(P, V(0, 0.19 * s, 0), V(0.01, 0.46 * s, 0.01), 0.022 * s);
        for (int i = 0; i < 7; i++)
        {
            double g = i * 2.4 + seed, c = Math.Cos(g), n = Math.Sin(g), v = (0.27 + i * 0.032) * s, l = (0.17 - i * 0.011) * s; k.Mix("#4d7f38", "#a5c763", i / 7.0);
            double[] stem = V(0, v, 0), tip = V(c * l, v + 0.06 * s, n * l), left = V(c * l * 0.5 - n * 0.055 * s, v + 0.075 * s, n * l * 0.5 + c * 0.055 * s), right = V(c * l * 0.5 + n * 0.055 * s, v + 0.075 * s, n * l * 0.5 - c * 0.055 * s);
            Toward(k, up, stem, left, tip, right); k.Dim(0.7); Toward(k, V(0, -1, 0), stem, left, tip, right);
        }
        k.F = before;
    }

    // A lens in a brass ring on a little foot. Its foot is at (x, y, z).
    static void Lens(CityKit k, double x, double y, double z, double s)
    {
        KitFrame before = k.F; k.F = KitFrame.Facing(x, y, z, 0, false); double[] o = V(0, 0, 0), up = V(0, 1, 0), mid = V(0, 0.33 * s, 0), ahead = V(0, 0, 1);
        k.Colour(GoldDark); k.Lathe(P, o, up, 10, V(0.13 * s, 0, 0), V(0.13 * s, 0.04 * s, 0), V(0.035 * s, 0.07 * s, 0), V(0.035 * s, 0.13 * s, 0));
        k.Colour(Gold); k.Lathe(P, mid, ahead, 16, V(0.17 * s, -0.04 * s, 0), V(0.215 * s, -0.04 * s, 0), V(0.215 * s, 0.04 * s, 0), V(0.17 * s, 0.04 * s, 0));
        foreach (double side in new double[] { -1, 1 }) { k.Colour("#a9dcd8"); k.Lathe(P, mid, V(0, 0, side), 16, V(0.18 * s, 0.01 * s, 0), V(0.11 * s, 0.045 * s, 0)); k.Colour("#e2f7f4"); k.Lathe(P, mid, V(0, 0, side), 16, V(0.11 * s, 0.045 * s, 0), V(0, 0.06 * s, 0)); }
        k.F = before;
    }

    // One pane on its edge between corks, with the light running over it. The middle of its lower edge is at (0, y, z).
    static void Pane(CityKit k, double y, double z, double half, double high)
    {
        const double thin = 0.022;
        k.Colour("#d9f4f0"); k.Box(P, -half, y, z - thin, half, y + high, z + thin, "bf");
        foreach (double side in new double[] { -1, 1 })
        {
            double at = z + side * (thin + 0.002); k.F = KitFrame.Facing(0, 0, 0, side > 0 ? 0 : 180, false); double w = side * at;
            k.Colour("#86c6c4"); k.Face(P, V(-half, y, w), V(half, y, w), V(half, y + high, w), V(-half, y + high, w));
            k.Colour("#c9eeea"); foreach (double u in new double[] { -0.3, -0.08 }) { double g = u < -0.2 ? 0.13 : 0.05; k.Face(P, V(u, y, w + 0.003), V(u + g, y, w + 0.003), V(u + g + 0.28, y + high, w + 0.003), V(u + 0.28, y + high, w + 0.003)); }
            k.F = KitFrame.Facing(0, 0, 0, 0, false);
        }
        foreach (double s in new double[] { -1, 1 }) { k.Colour("#b88a55"); k.Box(P, s * half - 0.07, y + high - 0.12, z - 0.05, s * half + 0.07, y + high + 0.03, z + 0.05); }
    }

    // An open crate of slats and straw with plants or panes of glass in it: everybody sees why it must not fall. The middle
    // of its box is the origin.
    static void CrateFragile(CityKit k, bool glass)
    {
        double u = 0.66, h = 0.42, w = 0.5;
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Colour("#6f5133"); k.Box(P, -u, -h, -w, u, -h + 0.05, w, "t"); k.Colour("#d9bd72"); k.Box(P, -u + 0.05, -h, -w + 0.05, u - 0.05, h - 0.12, w - 0.05, "dlrbf");
        for (int side = 0; side < 4; side++)
        {
            double a = side % 2 == 0 ? u : w, f = side % 2 == 0 ? w : u; k.F = KitFrame.Facing(0, 0, 0, side * 90, false);
            k.Colour("#c79f5e"); k.Face(P, V(-a + 0.02, -h, f - 0.05), V(a - 0.02, -h, f - 0.05), V(a - 0.02, h - 0.13, f - 0.05), V(-a + 0.02, h - 0.13, f - 0.05));
            for (int i = 0; i < 3; i++) { k.Mix("#b98a55", "#d6ab72", i / 2.0); k.Box(P, -a, -h + 0.03 + i * 0.28, f - 0.03, a, -h + 0.22 + i * 0.28, f + 0.02, "b"); }
            foreach (double s in new double[] { -1, 1 }) Block(k, Gold, GoldLight, s * (a - 0.06) - 0.06, -h, f, s * (a - 0.06) + 0.06, h, f + 0.04);
            // A glass in red: the sign for fragile, painted, on the two long sides.
            if (side % 2 == 0) { k.Colour(Ivory); k.Face(P, V(0.24, -0.18, f + 0.024), V(0.5, -0.18, f + 0.024), V(0.5, 0.16, f + 0.024), V(0.24, 0.16, f + 0.024)); k.Colour("#b5402c"); k.Face(P, V(0.31, 0.12, f + 0.028), V(0.33, 0.0, f + 0.028), V(0.41, 0.0, f + 0.028), V(0.43, 0.12, f + 0.028)); k.Face(P, V(0.36, 0.0, f + 0.028), V(0.36, -0.12, f + 0.028), V(0.38, -0.12, f + 0.028), V(0.38, 0.0, f + 0.028)); k.Face(P, V(0.31, -0.12, f + 0.028), V(0.31, -0.145, f + 0.028), V(0.43, -0.145, f + 0.028), V(0.43, -0.12, f + 0.028)); }
        }
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Seed(5); for (int i = 0; i < 16; i++) { double a = k.Between(-u + 0.12, u - 0.12), c = k.Between(-w + 0.12, w - 0.12), g = k.Between(0, 6.28); k.Mix("#c9a650", "#efd894", k.Next()); k.Bar(P, V(a, h - 0.13, c), V(a + Math.Cos(g) * 0.14, h - 0.04, c + Math.Sin(g) * 0.14), 0.018); }
        if (glass) { for (int i = 0; i < 4; i++) Pane(k, h - 0.3, -0.27 + i * 0.18, 0.46 - (i % 2) * 0.04, 0.62 + (i % 3) * 0.05); return; }
        Seedling(k, -0.38, h - 0.2, 0.12, 0.95, 1); Seedling(k, 0.02, h - 0.2, -0.14, 1.1, 2); Seedling(k, 0.4, h - 0.2, 0.14, 0.9, 4);
    }

    // A crate bound in iron, with a plate that says so: it looks as heavy as it steers.
    static void CrateHeavy(CityKit k)
    {
        double s = 0.56, h = 0.54, w = 0.42;
        for (int side = 0; side < 4; side++)
        {
            double a = side % 2 == 0 ? s : w, f = side % 2 == 0 ? w : s; k.F = KitFrame.Facing(0, 0, 0, side * 90, false);
            for (int i = 0; i < 3; i++) { k.Mix("#5d4129", "#7a5636", (i + side) % 3 / 2.0); k.Face(P, V(-a, -h + i * h * 2 / 3, f), V(a, -h + i * h * 2 / 3, f), V(a, -h + (i + 1) * h * 2 / 3, f), V(-a, -h + (i + 1) * h * 2 / 3, f)); }
            k.Colour("#3a2818"); for (int i = 1; i < 3; i++) k.Face(P, V(-a, -h + i * h * 2 / 3 - 0.012, f + 0.003), V(a, -h + i * h * 2 / 3 - 0.012, f + 0.003), V(a, -h + i * h * 2 / 3 + 0.012, f + 0.003), V(-a, -h + i * h * 2 / 3 + 0.012, f + 0.003));
            foreach (double v in new double[] { -h, h - 0.13 }) Block(k, SteelDark, Steel, -a - 0.03, v, f - 0.01, a + 0.03, v + 0.13, f + 0.04);
            foreach (double e in new double[] { -1, 1 }) { Block(k, SteelDark, Steel, e * (a - 0.05) - 0.07, -h, f, e * (a - 0.05) + 0.07, h, f + 0.045); foreach (double v in new double[] { -h + 0.065, h - 0.065, 0 }) { k.Colour(SteelLight); k.Lathe(P, V(e * (a - 0.05), v, f + 0.045), V(0, 0, 1), 5, V(0.026, 0, 0), V(0, 0.022, 0)); } }
            if (side == 0) { Plate(k, Gold, GoldLight, 0, 0, 0.2, 0.15, 0.03, f, f + 0.035, 0.015); k.Colour(Ink); k.Face(P, V(-0.075, -0.09, f + 0.037), V(0.075, -0.09, f + 0.037), V(0.05, 0.03, f + 0.037), V(-0.05, 0.03, f + 0.037)); k.Ring(P, 0, 0.055, 0.018, 0.035, f + 0.035, f + 0.039, 0, 360, 8, 1); }
            if (side % 2 == 1) { k.Colour(Steel); k.Sweep(P, new double[][] { V(-0.12, 0.06, f + 0.02), V(-0.12, -0.02, f + 0.09), V(0.12, -0.02, f + 0.09), V(0.12, 0.06, f + 0.02) }, V(0, 0, 1), 0.022, 0.022, 5, false); }
        }
        k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Colour("#6b4a2e"); k.Face(P, V(-s, h, w), V(s, h, w), V(s, h, -w), V(-s, h, -w)); k.Face(P, V(-s, -h, -w), V(s, -h, -w), V(s, -h, w), V(-s, -h, w));
        foreach (double u in new double[] { -0.28, 0.28 }) { double[] side = V(0.06, 0, 0); Strap(k, Leather, new double[][] { V(u, h + 0.005, -w), V(u, h + 0.005, w), V(u, h - 0.05, w + 0.045), V(u, -h, w + 0.045) }, new double[][] { V(0, 1, 0), V(0, 0.8, 0.6), V(0, 0.2, 1), V(0, 0, 1) }, new double[][] { side, side, side, side }, 0.02, false, 7); Buckle(k, u, 0.26, w + 0.09, 0.09, 0.09, 0.024, true); }
    }
}

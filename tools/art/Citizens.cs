// Citizens: the people who walk through Uptown (D-ART-04; dress after GT-B01-WORLD-01 A and T2A-WORLD-04 C: vests, brass,
// caps, long coats, bonnets). Drawn by code like the porters of the terminal, in the proportions of an avatar, front along
// -z, feet at 0: body, head, arms and legs are meshes of their own, so that they can walk (Citizens.luau).
// Eight roles, each in two sets of colours. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static partial class OldUptown
{
    public const int CitizenKinds = 16; // kind % 8: the role; kind / 8: the colours
    public static readonly string[] CitizenLimbs = { "Body", "Head", "ArmL", "ArmR", "LegL", "LegR" };
    public static double[] CitizenPivot(string limb) { return limb == "Head" ? V(0, 4, 0) : limb == "ArmL" ? V(-1.48, 3.8, 0) : limb == "ArmR" ? V(1.48, 3.8, 0) : limb == "LegL" ? V(-0.5, 2.05, 0) : limb == "LegR" ? V(0.5, 2.05, 0) : V(0, 3, 0); }

    static readonly string[] CitizenSkin = { "#d9a06b", "#e8bd93", "#c98d5c", "#8a5a3a", "#e3b184", "#6b4430", "#b87c50", "#f0cba6", "#8a5a3a", "#6b4430", "#e8bd93", "#d9a06b", "#7a4e33", "#e0ab7c", "#c98d5c", "#94623f" };
    static readonly string[] CitizenHair = { "#4a2f1c", "#8b4d22", "#2a1f18", "#1d1714", "#c9a14f", "#1d1714", "#5d3a22", "#b5722f", "#1d1714", "#241812", "#d3b46a", "#7a4526", "#1a1412", "#93908a", "#3b2618", "#1d1714" };

    public static CityKit Citizen(int kind, string limb)
    {
        CityKit k = new CityKit(); k.Small = true; int role = kind % 8; bool two = kind >= 8;
        string skin = CitizenSkin[kind], hair = CitizenHair[kind];
        string[] mains = { "#27504d", "#7a2f3a", "#26364f", "#e6dbc2", "#315c94", "#e3dcc8", "#efe8d8", "#48785a" }, mains2 = { "#5f2227", "#315c94", "#3c3328", "#d8c49c", "#8a3f2c", "#8f4a33", "#e8dcc0", "#6a7f45" };
        string[] legs = { "#30363a", "#3a2620", "#2a2d33", "#4a3b2d", "#2c3a4a", "#4b4032", "#d9cfbf", "#48785a" }, legs2 = { "#3a3430", "#2b2f3a", "#4a4238", "#33302c", "#3a3028", "#2f3a40", "#38507a", "#6a7f45" };
        string main = two ? mains2[role] : mains[role], leg = two ? legs2[role] : legs[role], shirt = role == 3 ? "#e9dfc8" : role == 5 ? main : role == 7 ? "#d9b98c" : "#ece2cd", brass = "#c39a4e", leather = "#5e3b28", dark = "#2a211b";
        Action<string, double, double, double, double, double, double> b = delegate(string c, double x0, double y0, double z0, double x1, double y1, double z1) { k.Colour(c); k.Box(CityKit.Paint, x0, y0, z0, x1, y1, z1); };
        Action<string, double, double[][]> turn = delegate(string c, double y, double[][] profile) { k.Colour(c); k.Lathe(CityKit.Paint, V(0, y, 0), V(0, 1, 0), 16, profile); };
        if (limb == "LegL" || limb == "LegR")
        {
            double s = limb == "LegL" ? -1 : 1, x0 = s < 0 ? -0.97 : 0.03, x1 = s < 0 ? -0.03 : 0.97;
            b(leg, x0, 0.5, -0.47, x1, 2.05, 0.47); b(role == 6 ? "#6b4a2c" : dark, x0 - 0.02, 0, -0.66, x1 + 0.02, 0.56, 0.5); b(role == 5 || role == 7 ? leather : brass, x0 - 0.03, 0.52, -0.5, x1 + 0.03, 0.66, 0.5); b("#17120f", x0 - 0.03, 0, -0.68, x1 + 0.03, 0.12, 0.52);
            if (role == 7) b("#c9a34e", x0 + 0.2, 1.1, -0.52, x1 - 0.2, 1.5, -0.46); // a patch on the knee
        }
        else if (limb == "ArmL" || limb == "ArmR")
        {
            double s = limb == "ArmL" ? -1 : 1, x0 = s < 0 ? -1.94 : 1.03, x1 = s < 0 ? -1.03 : 1.94; bool rolled = role == 3 || role == 7; string sleeve = role == 0 || rolled ? shirt : main;
            b(sleeve, x0, rolled ? 2.95 : 2.5, -0.46, x1, 4.0, 0.46); if (rolled) { b(skin, x0 + 0.08, 2.45, -0.38, x1 - 0.08, 3, 0.38); b(shirt, x0 - 0.04, 2.9, -0.5, x1 + 0.04, 3.12, 0.5); }
            else b(role == 6 || role == 4 ? brass : role == 2 || role == 1 ? "#efe6d2" : role == 0 ? leather : "#d8d2c0", x0 - 0.03, 2.42, -0.5, x1 + 0.03, 2.66, 0.5);
            b(role == 5 ? leather : role == 6 ? "#f6f1e6" : skin, x0 + 0.04, 2.0, -0.42, x1 - 0.04, 2.48, 0.42);
            if (role == 5) for (int i = 0; i < 3; i++) b("#33506e", x0 - 0.02, 2.8 + i * 0.4, -0.48, x1 + 0.02, 2.98 + i * 0.4, 0.48);
            if (role == 4 || role == 6) b(brass, x0 - 0.05, 3.9, -0.5, x1 + 0.05, 4.04, 0.5); // epaulettes
        }
        else if (limb == "Body")
        {
            b(shirt, -1, 2.0, -0.48, 1, 4.0, 0.48); b(leather, -1.03, 2.0, -0.54, 1.03, 2.22, 0.54); b(brass, -0.18, 1.98, -0.6, 0.18, 2.24, -0.52);
            switch (role)
            {
                case 0: // a porter: vest, tie, bag across the shoulder
                    foreach (double s in new double[] { -1, 1 }) b(main, s < 0 ? -1.04 : 0.24, 2.14, -0.55, s < 0 ? -0.24 : 1.04, 3.98, 0.54); b(main, -0.3, 2.14, -0.53, 0.3, 3.2, -0.3); b("#7a2028", -0.14, 3.2, -0.57, 0.14, 3.9, -0.47); foreach (double y in new double[] { 2.45, 2.8, 3.1 }) b(brass, -0.05, y, -0.6, 0.05, y + 0.1, -0.52);
                    k.Colour("#6b4a2c"); foreach (double z in new double[] { -0.6, 0.58 }) k.Bar(CityKit.Paint, V(-0.9, 4.02, z), V(0.95, 2.3, z), 0.18); b("#7a5633", 0.98, 1.5, -0.5, 1.36, 2.5, 0.5); b("#5e4025", 1.0, 2.1, -0.55, 1.42, 2.55, 0.55); break;
                case 1: // a lady: fitted jacket, a wide skirt to the boots, a lace collar and a brooch
                    b(main, -1.03, 2.2, -0.53, 1.03, 4.0, 0.53); b("#efe6d2", -0.5, 3.75, -0.58, 0.5, 4.06, 0.56); b(brass, -0.1, 3.62, -0.62, 0.1, 3.8, -0.54); foreach (double y in new double[] { 2.5, 2.85, 3.2 }) b("#efe6d2", -0.05, y, -0.58, 0.05, y + 0.1, -0.5);
                    turn(main, 0, new double[][] { new double[] { 0, 0.42 }, new double[] { 1.42, 0.42 }, new double[] { 1.34, 0.8 }, new double[] { 1.02, 1.9 }, new double[] { 0.9, 2.34 }, new double[] { 0, 2.34 } }); turn("#efe6d2", 0, new double[][] { new double[] { 1.3, 0.36 }, new double[] { 1.46, 0.38 }, new double[] { 1.44, 0.56 }, new double[] { 1.36, 0.6 } }); turn(brass, 0, new double[][] { new double[] { 0.94, 2.2 }, new double[] { 1.0, 2.24 }, new double[] { 0.94, 2.38 } }); break;
                case 2: // a gentleman: frock coat with tails, waistcoat, cravat, a watch on its chain
                    foreach (double s in new double[] { -1, 1 }) { b(main, s < 0 ? -1.05 : 0.36, 1.5, -0.56, s < 0 ? -0.36 : 1.05, 4.0, 0.56); b(two ? "#5a4c3a" : "#1b2740", s < 0 ? -0.62 : 0.36, 3.0, -0.61, s < 0 ? -0.36 : 0.62, 3.98, -0.53); } b(main, -0.5, 2.1, 0.2, 0.5, 4.0, 0.56); foreach (double s in new double[] { -1, 1 }) b(main, s < 0 ? -0.98 : 0.06, 0.95, 0.28, s < 0 ? -0.06 : 0.98, 2.1, 0.58);
                    b("#8a5a2c", -0.36, 2.2, -0.54, 0.36, 3.5, -0.3); b("#f2ead8", -0.24, 3.45, -0.6, 0.24, 3.98, -0.46); k.Colour(brass); k.Bar(CityKit.Paint, V(-0.3, 2.62, -0.58), V(0.34, 2.72, -0.58), 0.07); k.Ball(CityKit.Paint, 0.34, 2.6, -0.6, 0.12, 0.12, 0.06, 10, 6); break;
                case 3: // a baker or grocer: apron to the knee, braces, a pencil
                    b("#b5562f", -1.03, 3.72, -0.52, 1.03, 4.02, 0.52); b("#f0e7d2", -0.86, 0.95, -0.66, 0.86, 2.4, -0.54); b("#f0e7d2", -0.66, 2.3, -0.6, 0.66, 3.6, -0.5); b(main, -0.5, 1.5, -0.7, 0.5, 2.0, -0.64); foreach (double s in new double[] { -1, 1 }) b("#f0e7d2", s * 0.55 - 0.1, 3.4, -0.58, s * 0.55 + 0.1, 4.05, 0.54); b("#f0e7d2", -1.05, 2.18, -0.55, 1.05, 2.42, 0.56); b("#d3a13c", 0.32, 2.9, -0.66, 0.4, 3.5, -0.58); break;
                case 4: // a messenger: short coat with two rows of buttons, scarf, satchel
                    b(main, -1.05, 1.75, -0.56, 1.05, 4.0, 0.56); foreach (double s in new double[] { -1, 1 }) foreach (double y in new double[] { 2.4, 2.8, 3.2 }) b(brass, s * 0.42 - 0.07, y, -0.62, s * 0.42 + 0.07, y + 0.13, -0.54); b(brass, -1.07, 1.72, -0.58, 1.07, 1.84, 0.58); b("#c9803a", -0.62, 3.72, -0.64, 0.62, 4.1, 0.6); b("#c9803a", 0.1, 2.9, -0.68, 0.42, 3.8, -0.56);
                    k.Colour(leather); foreach (double z in new double[] { -0.64, 0.62 }) k.Bar(CityKit.Paint, V(0.9, 4.02, z), V(-0.95, 2.1, z), 0.18); b("#7a5633", -1.5, 1.2, -0.6, -1.02, 2.3, 0.6); b("#5e4025", -1.56, 1.8, -0.66, -1.02, 2.36, 0.66); b(brass, -1.6, 1.72, -0.12, -1.54, 1.94, 0.12); break;
                case 5: // a docker: striped jumper, braces, a coil of rope
                    for (int i = 0; i < 4; i++) b("#33506e", -1.02, 2.4 + i * 0.4, -0.5, 1.02, 2.6 + i * 0.4, 0.5); foreach (double s in new double[] { -1, 1 }) foreach (double z in new double[] { -0.55, 0.47 }) b(leather, s * 0.55 - 0.12, 2.1, z, s * 0.55 + 0.12, 4.03, z + 0.08); k.Colour("#c9ac74"); foreach (double z in new double[] { -0.62, 0.6 }) k.Bar(CityKit.Paint, V(-0.95, 4.02, z), V(0.95, 2.3, z), 0.26); break;
                case 6: // a clerk of the capital: long ivory coat, blue sash, gold hem
                    b(main, -1.05, 1.0, -0.56, 1.05, 4.0, 0.56); b(brass, -1.08, 0.96, -0.59, 1.08, 1.12, 0.59); b(brass, -0.05, 1.1, -0.6, 0.05, 4.0, -0.52); k.Colour(two ? "#7a2f3a" : "#315c94"); foreach (double z in new double[] { -0.62, 0.6 }) k.Bar(CityKit.Paint, V(-0.9, 4.0, z), V(0.95, 2.1, z), 0.34); b(two ? "#7a2f3a" : "#315c94", -1.08, 2.05, -0.6, 1.08, 2.32, 0.6); b(brass, 0.6, 1.98, -0.66, 0.96, 2.38, -0.58); b("#f6f1e6", -0.45, 3.85, -0.6, 0.45, 4.12, 0.56); break;
                default: // a gardener: dungarees, straw, a neckerchief, shears in the pocket
                    b(main, -1.03, 2.0, -0.54, 1.03, 2.7, 0.54); b(main, -0.62, 2.6, -0.58, 0.62, 3.6, -0.46); foreach (double s in new double[] { -1, 1 }) foreach (double z in new double[] { -0.56, 0.46 }) b(main, s * 0.52 - 0.13, 2.6, z, s * 0.52 + 0.13, 4.04, z + 0.1); b("#33553f", -0.34, 2.75, -0.63, 0.34, 3.2, -0.56); b("#b0432e", -0.5, 3.8, -0.58, 0.5, 4.08, 0.54); b("#8f9291", 0.1, 3.1, -0.68, 0.18, 3.5, -0.6); break;
            }
        }
        else if (limb == "Head")
        {
            turn(skin, 4, new double[][] { new double[] { 0, 0 }, new double[] { 0.46, 0 }, new double[] { 0.59, 0.12 }, new double[] { 0.62, 1.0 }, new double[] { 0.5, 1.16 }, new double[] { 0, 1.2 } });
            foreach (double s in new double[] { -1, 1 }) { b("#1d1a18", s * 0.21 - 0.06, 4.52, -0.64, s * 0.21 + 0.06, 4.74, -0.55); b(hair, s * 0.21 - 0.1, 4.82, -0.63, s * 0.21 + 0.1, 4.88, -0.54); } b(role == 1 ? "#a8443c" : "#1d1a18", -0.15, 4.27, -0.62, 0.15, 4.32, -0.54);
            k.Colour(hair); k.Lathe(CityKit.Paint, V(0, 4.55, 0.07), V(0, 1, 0), 16, new double[] { 0.6, 0 }, new double[] { 0.66, 0.1 }, new double[] { 0.64, 0.5 }); if (role == 1) { k.Ball(CityKit.Paint, 0, 4.55, 0.62, 0.36, 0.36, 0.3, 12, 8); foreach (double s in new double[] { -1, 1 }) k.Ball(CityKit.Paint, s * 0.56, 4.5, -0.1, 0.16, 0.42, 0.22, 10, 6); }
            if (role == 2 || role == 3) foreach (double s in new double[] { -1, 1 }) b(hair, s < 0 ? -0.3 : 0.02, 4.36, -0.68, s < 0 ? -0.02 : 0.3, 4.46, -0.56); if (role == 5) k.Ball(CityKit.Paint, 0, 4.22, -0.36, 0.42, 0.28, 0.3, 12, 8);
            string felt = two ? mains2[role] : mains[role];
            if (role == 1) { turn(two ? "#ead9b0" : "#d9c08a", 4.95, new double[][] { new double[] { 0.6, 0 }, new double[] { 1.12, -0.04 }, new double[] { 1.14, 0.04 }, new double[] { 0.6, 0.12 }, new double[] { 0.56, 0.46 }, new double[] { 0.36, 0.58 }, new double[] { 0, 0.6 } }); turn(main, 5.03, new double[][] { new double[] { 0.6, 0 }, new double[] { 0.63, 0.02 }, new double[] { 0.6, 0.18 } }); foreach (double[] f in new double[][] { V(0.5, 5.2, -0.34), V(0.36, 5.26, -0.5), V(0.62, 5.16, -0.14) }) { k.Colour("#e88fa0"); k.Ball(CityKit.Paint, f[0], f[1], f[2], 0.16, 0.14, 0.16, 8, 5); } }
            else if (role == 2) { turn(two ? "#4a4034" : "#1b2230", 4.98, new double[][] { new double[] { 0.55, 0 }, new double[] { 0.94, -0.02 }, new double[] { 0.96, 0.05 }, new double[] { 0.62, 0.09 }, new double[] { 0.58, 0.85 }, new double[] { 0.66, 0.98 }, new double[] { 0, 1.0 } }); turn("#8a5a2c", 5.08, new double[][] { new double[] { 0.61, 0 }, new double[] { 0.64, 0.01 }, new double[] { 0.61, 0.18 } }); }
            else if (role == 5) { turn(two ? "#b0432e" : "#315c94", 4.9, new double[][] { new double[] { 0.68, 0 }, new double[] { 0.72, 0.04 }, new double[] { 0.7, 0.26 }, new double[] { 0.6, 0.5 }, new double[] { 0.34, 0.68 }, new double[] { 0, 0.72 } }); }
            else if (role == 6) { turn("#f3ecdc", 4.98, new double[][] { new double[] { 0.66, 0 }, new double[] { 0.7, 0.5 }, new double[] { 0.6, 0.56 }, new double[] { 0, 0.58 } }); turn(brass, 4.98, new double[][] { new double[] { 0.67, 0 }, new double[] { 0.71, 0.02 }, new double[] { 0.71, 0.14 }, new double[] { 0.67, 0.16 } }); b(brass, -0.12, 5.18, -0.78, 0.12, 5.42, -0.68); }
            else if (role == 7) { turn("#dcbf7c", 4.98, new double[][] { new double[] { 0.58, 0 }, new double[] { 1.28, -0.14 }, new double[] { 1.3, -0.07 }, new double[] { 0.62, 0.1 }, new double[] { 0.52, 0.5 }, new double[] { 0, 0.56 } }); turn("#b0432e", 5.07, new double[][] { new double[] { 0.62, 0 }, new double[] { 0.65, 0.01 }, new double[] { 0.6, 0.16 } }); }
            else // a cap with a peak
            {
                string cap = role == 3 ? (two ? "#6b5a45" : "#5a6a63") : role == 4 ? main : two ? "#3b1d20" : "#24433f"; turn(cap, 4.96, new double[][] { new double[] { 0.68, 0 }, new double[] { 0.7, 0.18 }, new double[] { role == 3 ? 0.86 : 0.92, 0.32 }, new double[] { 0.84, 0.48 }, new double[] { 0.48, 0.62 }, new double[] { 0, 0.66 } }); b(role == 4 ? dark : cap, -0.44, 4.95, -1.02, 0.44, 5.03, -0.5);
                if (role != 3) { b(brass, -0.12, 5.06, -0.78, 0.12, 5.26, -0.68); turn(brass, 4.98, new double[][] { new double[] { 0.7, 0.02 }, new double[] { 0.73, 0.04 }, new double[] { 0.71, 0.12 } }); }
                if (role == 0) foreach (double s in new double[] { -1, 1 }) { k.Colour(brass); k.Tube(CityKit.Paint, V(s * 0.24, 5.4, -0.74), V(s * 0.24, 5.37, -0.96), 0.2, 0.2, 10, true); k.Colour("#7fb0a8"); k.Tube(CityKit.Paint, V(s * 0.24, 5.37, -0.95), V(s * 0.24, 5.365, -0.98), 0.14, 0.14, 10, true); }
            }
        }
        else if (limb == "Crate") { b("#a97c4b", -0.95, -0.7, -0.75, 0.95, 0.7, 0.75); foreach (double y in new double[] { -0.72, 0.52 }) b("#7a5633", -1, y, -0.8, 1, y + 0.2, 0.8); foreach (double x in new double[] { -1.0, 0.8 }) b("#7a5633", x, -0.7, -0.8, x + 0.2, 0.7, 0.8); b("#efe6d0", -0.3, -0.2, -0.79, 0.3, 0.25, -0.75); }
        else if (limb == "Parcel") { b("#c79a63", -0.8, -0.6, -0.6, 0.8, 0.2, 0.6); b("#b98450", -0.6, 0.2, -0.5, 0.55, 0.75, 0.45); b("#7a2f3a", -0.12, -0.62, -0.62, 0.12, 0.77, 0.62); b("#7a2f3a", -0.82, -0.25, -0.62, 0.82, -0.12, 0.62); }
        else throw new ArgumentException("no limb named " + limb);
        return k;
    }
}

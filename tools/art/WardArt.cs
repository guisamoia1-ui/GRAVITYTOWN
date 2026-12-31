// WardArt: how the pieces of a plan look. Three things come out of it:
//   the shell       floors, walls, roofs, rails, nets, stairs and piers of one ward, drawn from the very pieces that are solid
//   the library     houses (src/gt002/art/ward-kit.json) and things of the street, each drawn once for the whole city;
//                   the client places copies, and forty copies cost no more to draw than one (measured)
//   the silhouette  the ward from afar, a few hundred triangles in one mesh
// References: REF-U01, REF-001 A-D, REF-003 A, REF-006 A, REF-008 A-D and the UPtown films. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public static partial class OldUptown
{
    class Style { public string Floor, Wall, Trim, Top, Under, Beam, Edge, Pier; public string Far; }
    public static string FloorOf(string style) { return Styles[style].Floor; }
    static readonly Dictionary<string, Style> Styles = new Dictionary<string, Style>
    {
        { "GRAVITY_TOWN", new Style { Floor = "StonePaving", Wall = "Ivory", Trim = "WhiteStone", Top = "RoofTeal", Under = "WoodLight", Beam = "EnamelTeal", Edge = "BrassMetal", Pier = "IvoryStone", Far = "#ece0c8" } },
        { "OLD_UPTOWN", new Style { Floor = "StonePaving", Wall = "BrickRed", Trim = "Stone", Top = "RoofMetal", Under = "WoodLight", Beam = "EnamelTeal", Edge = "CopperMetal", Pier = "BrickRed", Far = "#a5644a" } },
        { "UPPER_DISTRICT", new Style { Floor = "StonePaving", Wall = "BrickCream", Trim = "Stone", Top = "RoofMetal", Under = "WoodLight", Beam = "EnamelTeal", Edge = "CopperMetal", Pier = "BrickCream", Far = "#c9a783" } },
        { "HANGING_GARDENS", new Style { Floor = "StonePaving", Wall = "PlasterTeal", Trim = "Stone", Top = "Glass", Under = null, Beam = "EnamelTeal", Edge = "BrassMetal", Pier = "BrickCream", Far = "#8fa88a" } },
        { "CLOUD_HARBOR", new Style { Floor = "DeckPlanks", Wall = "PlasterOchre", Trim = "Stone", Top = "RoofMetal", Under = "WoodDark", Beam = "IronDark", Edge = "BrassMetal", Pier = "WoodDark", Far = "#a98d68" } },
        { "SKY_CAPITAL", new Style { Floor = "MarblePaving", Wall = "WhiteStone", Trim = "WhiteStone", Top = "CopperMetal", Under = "PlasterCream", Beam = "BrassMetal", Edge = "BrassMetal", Pier = "WhiteStone", Far = "#e6ddd0" } },
        // Downtown (LowerCity.cs)
        { "SCRAPMARKET", new Style { Floor = "LowPaving", Wall = "LowBrick", Trim = "LowTrim", Top = "LowSheet", Under = "WoodDark", Beam = "LowIron", Edge = "LowRust", Pier = "LowRock", Far = "#5e3a34" } },
        { "RUST_DISTRICT", new Style { Floor = "LowPaving", Wall = "LowSheet", Trim = "LowTrim", Top = "LowSheetWine", Under = "WoodDark", Beam = "LowIron", Edge = "LowRust", Pier = "LowBrickDark", Far = "#6a4436" } },
        { "BLACK_RAIL", new Style { Floor = "LowTrim", Wall = "LowBrickDark", Trim = "LowIron", Top = "LowSheet", Under = "LowIron", Beam = "LowIron", Edge = "LowRust", Pier = "LowBrickDark", Far = "#4a3a38" } },
        { "THE_HOLLOWS", new Style { Floor = "LowPaving", Wall = "LowRockDark", Trim = "LowTrim", Top = "LowSheetTeal", Under = "WoodDark", Beam = "LowIron", Edge = "BrassMetal", Pier = "LowRock", Far = "#46424a" } },
        // neutral ground (DivideKit.cs): stone and brass at the top, brick and iron at the bottom, by the `style` of the plan
        { "DIVIDE_HIGH", new Style { Floor = "StonePaving", Wall = "BrickCream", Trim = "Stone", Top = "RoofMetal", Under = "WoodLight", Beam = "IronDark", Edge = "BrassMetal", Pier = "Stone", Far = "#a59d8c" } },
        { "DIVIDE_SPAN", new Style { Floor = "StonePaving", Wall = "Stone", Trim = "IronDark", Top = "RoofMetal", Under = "WoodDark", Beam = "IronDark", Edge = "CopperMetal", Pier = "Stone", Far = "#857d72" } },
        { "DIVIDE_LOW", new Style { Floor = "LowPaving", Wall = "LowBrickDark", Trim = "LowTrim", Top = "LowSheetTeal", Under = "WoodDark", Beam = "LowIron", Edge = "LowCopper", Pier = "LowRock", Far = "#544a48" } }
    };

    // --- the kit file -----------------------------------------------------------------------------------------------

    static readonly Dictionary<string, House> HouseTypes = new Dictionary<string, House>();
    static readonly Dictionary<string, string> HouseBacks = new Dictionary<string, string>();

    public static void LoadKit(string path)
    {
        Dictionary<string, object> kit = (Dictionary<string, object>)new JavaScriptSerializer().DeserializeObject(File.ReadAllText(path, Encoding.UTF8)); int seed = 200;
        foreach (KeyValuePair<string, object> entry in (Dictionary<string, object>)kit["props"]) WardPlan.Props[entry.Key] = (object[])entry.Value; Blend.Tell(WardPlan.Props);
        foreach (KeyValuePair<string, object> entry in (Dictionary<string, object>)kit["houses"])
        {
            Dictionary<string, object> o = (Dictionary<string, object>)entry.Value; seed++;
            House h = new House
            {
                Wide = WardPlan.Num(o, "wide", 12), Wall = WardPlan.Str(o, "wall", "BrickRed"), Floors = (int)WardPlan.Num(o, "floors", 3), Bays = (int)WardPlan.Num(o, "bays", 3), Arched = WardPlan.Str(o, "arched", "True") == "True",
                DoorLeft = WardPlan.Str(o, "doorLeft", "False") == "True", Shutters = WardPlan.Str(o, "shutters", "False") == "True", Shop = WardPlan.Str(o, "shop", null), Canvas = WardPlan.Str(o, "canvas", "CanvasStripeTeal"), Flower = WardPlan.Str(o, "flower", "#f3ead6"),
                Roof = WardPlan.Str(o, "roof", "mansard"), Balcony = (int)WardPlan.Num(o, "balcony", 0), FloorHeight = WardPlan.Num(o, "floorHeight", 6.3), Seed = (int)WardPlan.Num(o, "seed", seed), Low = WardPlan.Str(o, "low", "") != ""
            };
            HouseTypes[entry.Key] = h; HouseBacks[entry.Key] = WardPlan.Str(o, "door", ""); WardPlan.Houses[entry.Key] = new double[] { h.Wide, Height(h) }; WardPlan.Roofs[entry.Key] = h.Low ? "" : h.Roof;
        }
    }

    // "House<type>_<depth>" or the name of a thing.
    public static CityKit Module(string name)
    {
        if (Coarse.Is(name)) return Coarse.Of(Module(Coarse.From(name)), Coarse.Cube(Coarse.From(name)));
        CityKit k = new CityKit(); k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Seed(name.Length * 31 + name[0]);
        string from = name.EndsWith("Far") ? name.Substring(0, name.Length - 3) + ".far" : name; if (Blend.Has(from)) { Blend.Into(k, from); return Finish(k); }
        if (name.StartsWith("House")) { House h = HouseTypes[name.Substring(5)]; HouseModule(k, h, HouseBacks[name.Substring(5)], 16); if (h.Low) Skin(k); }
        else if (Villa.Kinds.ContainsKey(name)) VillaHouse(k, Villa.Kinds[name]);
        else if (name.StartsWith("Low")) { if (!ThingLow(k, name.Substring(3)) && !ThingDivide(k, name.Substring(3))) Thing(k, name.Substring(3)); Skin(k); }
        else if (!OrbitThing(k, name) && !Landmark(k, name) && !Monument(k, name) && !ThingDivide(k, name)) Thing(k, name);
        if (!name.StartsWith("House") && !Villa.Kinds.ContainsKey(name)) Ground(k);
        return Finish(k);
    }

    // A house one can walk around: the drawn front, plain sides, a back with windows and a flat roof behind the slope.
    static void HouseModule(CityKit k, House h, string door, double deep)
    {
        if (h.Low) DrawLow(k, h); else Draw(k, h); double top = Height(h);
        Behind(k, h, deep);
        if (door != "") // a home: a door and its step instead of a shop
        {
            double c = h.Wide / 2; k.Colour(door); k.Box(CityKit.Paint, c - 1.5, 0.5, 0, c + 1.5, 6.6, 0.25, "bd"); k.Box(CityKit.Stone, c - 2.1, 0, 0, c - 1.5, 7.2, 0.5, "bd"); k.Box(CityKit.Stone, c + 1.5, 0, 0, c + 2.1, 7.2, 0.5, "bd"); k.Box(CityKit.Stone, c - 2.3, 7.0, 0, c + 2.3, 7.7, 0.75, "b");
            k.Box(CityKit.Stone, c - 2.2, 0, 0, c + 2.2, 0.5, 1.2, "bd"); k.Picture("WindowLit_B", V(c - 1.0, 4.4, 0.27), V(c + 1.0, 4.4, 0.27), V(c + 1.0, 6.0, 0.27), V(c - 1.0, 6.0, 0.27)); k.Ball(CityKit.Brass, c + 1.0, 3.2, 0.35, 0.16, 0.16, 0.16, 6, 4);
            k.Lantern(c + 2.8, 7.6, 0.9, 0.3, 0.8); k.Bar(CityKit.Iron, V(c + 2.8, 7.6, 0), V(c + 2.8, 7.6, 1.0), 0.12);
        }
        BackWindows(k, h, deep);
    }

    // The walls of a house behind its drawn front, and its flat roof.
    static void Behind(CityKit k, House h, double deep)
    {
        double top = Height(h);
        k.Box(h.Wall, 0, 0, -deep, h.Wide, top, -3, "ftd"); k.Box("RoofMetal", 0, top - 0.1, -deep, h.Wide, top + 0.1, -3, "blrd"); k.Box(CityKit.Stone, -0.1, top - 0.3, -deep - 0.15, h.Wide + 0.1, top + 0.9, -deep + 0.35, "d");
    }

    // Windows in the back, and flat ones in the upper storeys of the sides, which show above a lower neighbour or at the end
    // of a row. The frame of the front is the one in use; it is another one afterwards.
    static void BackWindows(CityKit k, House h, double deep)
    {
        KitFrame front = k.F; double top = Height(h); double[] a = front.Point(V(h.Wide, 0, -deep)), left = front.Point(V(0, 0, -deep)), right = front.Point(V(h.Wide, 0, 0));
        k.F = new KitFrame(a[0], a[1], a[2], front.U, V(-front.W[0], -front.W[1], -front.W[2])); int bays = Math.Max(2, (int)(h.Wide / 5));
        for (int f = 0; f < 6; f++) { double v = 3 + f * 6.3; if (v + 4 > top) break; for (int b = 0; b < bays; b++) { double c = h.Wide * (b + 0.5) / bays; Pane(k, c - 1.1, c + 1.1, v, v + 3.6, 0, k.Next() < 0.7 ? "WindowLit_" + "ABC"[k.Pick(3)] : "GlassDark"); } }
        k.Pipe(0.6, 0, top, 0.3, 0.2);
        if (!h.Low) foreach (bool east in new bool[] { false, true })
            {
                double[] o = east ? right : left; double sign = east ? 1 : -1; k.F = new KitFrame(o[0], o[1], o[2], front.U, V(front.R[0] * sign, front.R[1] * sign, front.R[2] * sign));
                k.Box(CityKit.Stone, 0.3, 0, 0, deep - 0.6, 1.5, 0.22, "bd"); k.Box(CityKit.Stone, 0.3, 7.5, 0, deep - 0.6, 8, 0.25, "b"); // a foot and a course, where a row of houses ends
                for (int f = 1; f < 6; f++) { double v = 3 + f * 6.3; if (v + 4.4 > top) break; foreach (double c in new double[] { deep * 0.34, deep * 0.7 }) { k.Face(CityKit.Stone, V(c - 1.5, v - 0.5, 0.05), V(c + 1.5, v - 0.5, 0.05), V(c + 1.5, v + 4.1, 0.05), V(c - 1.5, v + 4.1, 0.05)); k.Picture(k.Next() < 0.6 ? "WindowLit_" + "ABC"[k.Pick(3)] : "GlassDark", V(c - 1.1, v, 0.1), V(c + 1.1, v, 0.1), V(c + 1.1, v + 3.6, 0.1), V(c - 1.1, v + 3.6, 0.1)); k.Box(CityKit.Stone, c - 1.7, v - 0.7, 0, c + 1.7, v - 0.35, 0.45, "b"); } }
            }
        k.F = front;
    }

    // The cheap window of walls that nobody stands in front of.
    static void Pane(CityKit k, double u0, double u1, double v0, double v1, double w, string glass)
    {
        k.Box(CityKit.Stone, u0 - 0.35, v0 - 0.4, w, u1 + 0.35, v0, w + 0.4, "b"); k.Box(CityKit.Stone, u0 - 0.25, v1, w, u1 + 0.25, v1 + 0.45, w + 0.3, "b"); k.Box(CityKit.Petrol, u0 - 0.15, v0, w, u0, v1, w + 0.2, "bdt"); k.Box(CityKit.Petrol, u1, v0, w, u1 + 0.15, v1, w + 0.2, "bdt");
        k.Picture(glass, V(u0, v0, w + 0.08), V(u1, v0, w + 0.08), V(u1, v1, w + 0.08), V(u0, v1, w + 0.08)); double c = (u0 + u1) / 2; k.Box(CityKit.Petrol, c - 0.06, v0, w + 0.08, c + 0.06, v1, w + 0.2, "bdt");
    }

    // --- the shell ----------------------------------------------------------------------------------------------------

    public static CityKit Shell(WardPlan plan)
    {
        if (plan.Open) return ShellOpen(plan); CityKit k = new CityKit(); Style s = Styles[plan.StyleName]; k.Seed(plan.Id.Length * 77 + 5);
        foreach (WardPiece p in plan.Pieces)
        {
            k.F = p.F; double x = p.X, y = p.Y, z = p.Z; string mat = p.Material == null || p.Material == "" ? null : p.Material, look = p.Look ?? "";
            switch (p.Kind)
            {
                case "CLIFF": Cliff(k, x, y, z, WardPlan.Num(p.More, "lights", 0.05)); break;
                case "FLOOR": if (mat == "Net") { y -= 0.02; NetOf(k, p, x, y, z, ""); foreach (double e in new double[] { -1, 1 }) { k.Box(s.Beam, -x, -y - 0.6, e > 0 ? z - 0.5 : -z, x, y, e > 0 ? z : -z + 0.5); k.Box(s.Beam, e > 0 ? x - 0.5 : -x, -y - 0.6, -z, e > 0 ? x : -x + 0.5, y, z); } break; } if (look == "hall") y -= 0.03; k.Box(mat ?? s.Floor, -x, -y, -z, x, y, z, "blrd"); k.Box(s.Trim, -x - 0.12, -y, -z - 0.12, x + 0.12, y - 0.06, z + 0.12, "t"); break;
                case "RAMP": Stairs(k, p, mat ?? s.Floor, s); break;
                case "ROOF": RoofOf(k, x, y, z, look, mat, s); break;
                case "WALL": WallOf(k, p, x, y, z, look, mat ?? s.Wall, s); break;
                case "RAIL": RailOf(k, x, y, z); break;
                case "NET": NetOf(k, p, x, y, z, look); break;
                case "PIER": k.Box(mat ?? s.Pier, -x, -y, -z, x, y, z, "td"); k.Box(s.Trim, -x - 0.6, y - 2.4, -z - 0.6, x + 0.6, y, z + 0.6); k.Box(s.Trim, -x - 0.35, y - 26, -z - 0.35, x + 0.35, y - 24.6, z + 0.35); break;
                case "BOX": if (look != "") BoxOf(k, x, y, z, look, mat, s); break;
            }
        }
        return Finish(plan.Below ? Skin(k) : k);
    }

    // water in a channel or a basin: flat stone along the banks, and small crescents that lie across the stream
    static void Water(CityKit k, double x, double y, double z, string bank)
    {
        bool east = x >= z; double length = east ? x : z, half = east ? z : x;
        double deep = Math.Min(y * 2 - 0.02, 0.24); k.Colour("#23484a"); k.Box(CityKit.Paint, -x, -y, -z, x, y - deep, z, "b"); k.Face("Water", V(-x, y, z), V(x, y, z), V(x, y, -z), V(-x, y, -z));
        foreach (double at in new double[] { -half, half - 0.7 }) if (east) k.Box(bank, -x, y, at, x, y + 0.05, at + 0.7, "b"); else k.Box(bank, at, y, -z, at + 0.7, y + 0.05, z, "b");
        // leaves of water lilies near the banks, some with a flower; the light on the water is the work of the client (Waters.luau)
        if (half < 1.6) return; string[] pads = { "#5f8a4a", "#6f9a52", "#4f7a44" };
        Little(k, delegate
        {
            for (double u = -length + 2.5; u < length - 2; u += k.Between(3.5, 9))
            {
                double side = k.Pick(2) == 0 ? -1 : 1; for (int i = 0, n = 2 + k.Pick(3); i < n; i++)
                {
                    double a = u + k.Between(-1.2, 1.2), b = side * (half - 1.2 - k.Between(0.2, Math.Max(0.3, Math.Min(2.2, half * 0.5)))), r = k.Between(0.28, 0.5), turn = k.Between(0, 6.28), px = east ? a : b, pz = east ? b : a, h = y + 0.02 + i * 0.004; double[][] leaf = new double[9][]; leaf[0] = V(px, h, pz);
                    for (int c = 0; c < 8; c++) { double g = turn - c * 5.6 / 7; leaf[c + 1] = V(px + Math.Cos(g) * r, h, pz + Math.Sin(g) * r); } k.Colour(pads[k.Pick(3)]); for (int c = 1; c < 8; c++) k.Face(CityKit.Paint, leaf[0], leaf[c], leaf[c + 1]);
                    if (i == 0 && k.Pick(3) == 0) { k.Colour(k.Pick(2) == 0 ? "#f0d3da" : "#f6efe2"); for (int c = 0; c < 5; c++) { double g = c * 1.257; k.Ball(CityKit.Paint, px + Math.Cos(g) * 0.13, h + 0.12, pz + Math.Sin(g) * 0.13, 0.09, 0.13, 0.09, 5, 3); } k.Colour("#e2b04a"); k.Ball(CityKit.Paint, px, h + 0.13, pz, 0.07, 0.09, 0.07, 5, 3); }
                }
            }
        });
    }

    static void BoxOf(CityKit k, double x, double y, double z, string look, string mat, Style s)
    {
        if (look == "post") { k.Box(s.Beam, -x, -y, -z, x, y, z, "td"); k.Box(s.Trim, -x - 0.2, -y, -z - 0.2, x + 0.2, -y + 0.7, z + 0.2, "d"); k.Box(CityKit.Brass, -x - 0.12, y - 1.1, -z - 0.12, x + 0.12, y - 0.8, z + 0.12); }
        else if (look == "block" || look == "blank") { k.Box(mat ?? s.Wall, -x, -y, -z, x, y, z); k.Box(s.Trim, -x - 0.3, y - 1, -z - 0.3, x + 0.3, y + 0.2, z + 0.3); k.Box(s.Trim, -x - 0.2, -y, -z - 0.2, x + 0.2, -y + 0.6, z + 0.2); if (look == "block") Windows(k, x, y, z); }
        else if (look == "storey")
        {
            BoxOf(k, x, y, z, "blank", mat, s); KitFrame f0 = k.F; // the only windows are the ones below
            for (int side = 0; side < 4; side++)
            {
                double half = side % 2 == 0 ? x : z, out_ = side % 2 == 0 ? z : x, a = side * Math.PI / 2; if (half < 3) continue;
                double[] w = f0.Turn(V(Math.Sin(a), 0, Math.Cos(a))), at = f0.Point(V(Math.Sin(a) * out_, -y, Math.Cos(a) * out_)); k.F = new KitFrame(at[0], at[1], at[2], f0.U, w); int n = (int)(half / 2.6);
                for (double v = 1.6; v + 4.4 < y * 2; v += 6) for (int i = 0; i < n; i++) { double c = -half + half * 2 * (i + 0.5) / n; Pane(k, c - 1.1, c + 1.1, v, v + 3.4, 0, i % 3 == 1 ? "GlassDark" : "WindowLit_" + "ABC"[(i + side) % 3]); }
            }
            k.F = f0;
        }
        else if (look == "water") Water(k, x, y, z, s.Trim);
        else if (look == "counter") { k.Box(mat ?? "WoodDark", -x, -y, -z, x, y - 0.2, z, "dt"); k.Box("WoodLight", -x - 0.2, y - 0.2, -z - 0.2, x + 0.2, y, z + 0.2); k.Box(CityKit.Copper, -x - 0.05, -y, -z - 0.05, x + 0.05, -y + 0.35, z + 0.05, "dt"); }
        else if (look == "planter") { k.Box(mat ?? "BrickCream", -x, -y, -z, x, y, z, "d"); k.Box(s.Trim, -x - 0.15, y - 0.25, -z - 0.15, x + 0.15, y, z + 0.15); for (double u = -x + 0.9; u < x; u += 2.2) for (double w = -z + 0.9; w < z; w += 2.2) k.Bush(u, y - 0.2, w, 1.15, Flowers[k.Pick(4)]); }
        else k.Box(mat ?? s.Trim, -x, -y, -z, x, y, z);
    }

    // Lit panes on all four sides of a block.
    static void Windows(CityKit k, double x, double y, double z)
    {
        KitFrame f = k.F;
        for (int side = 0; side < 4; side++)
        {
            double half = side % 2 == 0 ? x : z, off = side % 2 == 0 ? z : x; double[] w = side == 0 ? f.W : side == 1 ? f.R : side == 2 ? V(-f.W[0], -f.W[1], -f.W[2]) : V(-f.R[0], -f.R[1], -f.R[2]);
            k.F = new KitFrame(f.O[0], f.O[1], f.O[2], f.U, w); if (half < 2.5) continue; int bays = Math.Max(1, (int)(half * 2 / 5.5));
            for (double v = -y + 2.6; v + 4.6 < y; v += 6.3) for (int b = 0; b < bays; b++) { double c = -half + half * 2 * (b + 0.5) / bays; Pane(k, c - 1.1, c + 1.1, v, v + 3.6, off, "WindowLit_" + "ABC"[k.Pick(3)]); }
        }
        k.F = f;
    }

    static void WallOf(CityKit k, WardPiece p, double x, double y, double z, string look, string mat, Style s)
    {
        if (look == "bare") return;
        k.Box(mat, -x, -y, -z, x, y, z, look == "tower" ? "d" : "");
        if (look == "room") { double t = 0.08; k.Box("WoodDark", -x - (x < z ? t : 0), -y, -z - (x < z ? 0 : t), x + (x < z ? t : 0), -y + 2.6, z + (x < z ? 0 : t), "dt"); return; }
        if (look == "shaft") { KitFrame f0 = k.F; for (double v = -y + 3.75; v < y; v += 7.5) k.Box(CityKit.Copper, -x - 0.12, v, -z - 0.12, x + 0.12, v + 0.3, z + 0.12); k.F = f0; return; }
        if (y < 3) return;
        for (double v = -y + 15; v < y - 4; v += 15) k.Box(s.Trim, -x - 0.18, v, -z - 0.18, x + 0.18, v + 0.7, z + 0.18);
        KitFrame f = k.F; double long_ = Math.Max(x, z), thin = Math.Min(x, z); if (long_ < 2.6) return; string side = WardPlan.Str(p.More, "out", ""); // which side people outside see
        int bays = Math.Max(1, (int)(long_ * 2 / 7.5));
        for (int turn = -1; turn <= 1; turn += 2)
        {
            if (side != "" && (side[0] == '+' ? 1 : -1) != turn) continue; double[] w = x < z ? f.R : f.W; k.F = new KitFrame(f.O[0], f.O[1], f.O[2], f.U, V(w[0] * turn, w[1] * turn, w[2] * turn));
            for (double v = -y + 4; v + 5 < y; v += 7.5) for (int b = 0; b < bays; b++) { double c = -long_ + long_ * 2 * (b + 0.5) / bays; Pane(k, c - 1.1, c + 1.1, v, v + 4, thin, "WindowLit_" + "ABC"[k.Pick(3)]); }
        }
        k.F = f;
    }

    static void RoofOf(CityKit k, double x, double y, double z, string look, string mat, Style s)
    {
        string top = mat ?? (look == "glass" ? "Glass" : look == "room" || look == "tower" ? "RoofMetal" : s.Top);
        if (look == "riser") { k.Box(s.Edge, -x, -y, -z, x, y, z); return; }
        if (top == "Glass")
        {
            k.Face("Glass", V(-x, y, z), V(x, y, z), V(x, y, -z), V(-x, y, -z)); k.Face("GlassBelow", V(-x, y - 0.06, -z), V(x, y - 0.06, -z), V(x, y - 0.06, z), V(-x, y - 0.06, z));
        }
        else { k.Box(top, -x, -y + 0.35, -z, x, y, z, "blrfd"); k.Face(look == "room" ? "PlasterCream" : s.Under ?? "WoodLight", V(-x, -y + 0.35, -z), V(x, -y + 0.35, -z), V(x, -y + 0.35, z), V(-x, -y + 0.35, z)); }
        foreach (double w in new double[] { -z, z - 0.35 }) { k.Box(s.Beam, -x, -y, w, x, y - 0.2, w + 0.35, "lr"); k.Box(s.Edge, -x - 0.1, y - 0.25, w - 0.1, x + 0.1, y + 0.12, w + 0.45, "d"); }
        foreach (double u in new double[] { -x, x - 0.35 }) { k.Box(s.Beam, u, -y, -z, u + 0.35, y - 0.2, z, "bf"); k.Box(s.Edge, u - 0.1, y - 0.25, -z, u + 0.45, y + 0.12, z, "dbf"); }
        if (x >= z) { int n = (int)(x * 2 / 7); for (int i = 1; i < n; i++) { double u = -x + x * 2 * i / n; k.Box(s.Beam, u - 0.14, -y + 0.02, -z, u + 0.14, y - 0.3, z, "bft"); } }
        else { int n = (int)(z * 2 / 7); for (int i = 1; i < n; i++) { double w = -z + z * 2 * i / n; k.Box(s.Beam, -x, -y + 0.02, w - 0.14, x, y - 0.3, w + 0.14, "lrt"); } }
    }

    static void RailOf(CityKit k, double x, double y, double z)
    {
        bool along = x >= z; double half = along ? x : z; int n = Math.Max(1, (int)Math.Round(half * 2 / 5)); Func<double, double, double, double[]> at = delegate(double a, double v, double w) { return along ? V(a, v, w) : V(w, v, a); };
        for (int i = 0; i <= n; i++) { double a = -half + half * 2 * i / n; double[] c = at(a, 0, 0); k.Box(CityKit.Petrol, c[0] - 0.13, -y, c[2] - 0.13, c[0] + 0.13, y, c[2] + 0.13, "d"); k.Box(CityKit.Brass, c[0] - 0.19, y, c[2] - 0.19, c[0] + 0.19, y + 0.3, c[2] + 0.19, "d"); }
        k.Bar(CityKit.Copper, at(-half, y - 0.12, 0), at(half, y - 0.12, 0), 0.28); foreach (double v in new double[] { 0.15, -0.55 }) k.Bar(CityKit.Petrol, at(-half, y * v, 0), at(half, y * v, 0), 0.12);
    }

    // The golden net (REF-008 A, VHS-01B): two families of diagonals and a rope along the edge.
    static void NetOf(CityKit k, WardPiece p, double x, double y, double z, string look)
    {
        double[] n = { x, y, z }; int thin = x <= y && x <= z ? 0 : z <= x && z <= y ? 2 : 1; int ia = thin == 0 ? 2 : 0, ib = thin == 1 ? 2 : 1; double a = n[ia], b = n[ib]; // plane axes
        double height = thin == 1 ? y - 0.15 : 0, step = thin == 1 ? 3.4 : 2.6; if (thin == 1 && look == "low") height = -y + 0.15;
        Func<double, double, double[]> at = delegate(double u, double v) { double[] q = new double[3]; q[ia] = u; q[ib] = v; q[thin] = height; return q; };
        for (int way = -1; way <= 1; way += 2)
            for (double c = -a - b + step * 0.5; c < a + b; c += step * 1.4142)
            {
                // the line v = way * u + c, cut at the edges
                double u0 = Math.Max(-a, way > 0 ? -b - c : c - b), u1 = Math.Min(a, way > 0 ? b - c : c + b); if (u1 - u0 < 0.2) continue;
                k.Bar(CityKit.Brass, at(u0, way * u0 + c), at(u1, way * u1 + c), thin == 1 ? 0.12 : 0.07);
            }
        double r = thin == 1 ? 0.32 : 0.16; k.Bar(CityKit.Brass, at(-a, b), at(a, b), r); if (thin == 1) { k.Bar(CityKit.Brass, at(-a, -b), at(a, -b), r); k.Bar(CityKit.Brass, at(-a, -b), at(-a, b), r); k.Bar(CityKit.Brass, at(a, -b), at(a, b), r); }
    }

    static void Stairs(CityKit k, WardPiece p, string mat, Style s)
    {
        double rise = p.Tall, l = p.Z * 2, run = Math.Sqrt(Math.Max(0.01, l * l - rise * rise)); double[] w = p.F.W; double flat = Math.Sqrt(w[0] * w[0] + w[2] * w[2]);
        k.Box(s.Trim, -p.X, -p.Y, -p.Z, p.X, p.Y - (rise / run > 0.2 || rise / run < -0.2 ? 0.45 : 0), p.Z); if (Math.Abs(rise / run) < 0.2) { k.Box(mat, -p.X, p.Y, -p.Z, p.X, p.Y + 0.02, p.Z, "blrfd"); return; }
        double[] foot = p.F.Point(V(0, p.Y, -p.Z)); k.F = new KitFrame(foot[0], foot[1], foot[2], V(0, 1, 0), V(w[0] / flat, 0, w[2] / flat)); int n = Math.Max(2, (int)Math.Round(Math.Abs(rise) / 0.75));
        for (int i = 0; i < n; i++)
        {
            double v = rise * (i + 0.5) / n, w0 = run * i / n, w1 = run * (i + 1) / n; k.Box(mat, -p.X, v - 0.45, w0, p.X, v, w1, "lrd" + (rise > 0 ? "f" : "b")); k.Box(CityKit.Brass, -p.X, v - 0.12, rise > 0 ? w0 - 0.03 : w1 - 0.02, p.X, v + 0.01, rise > 0 ? w0 + 0.12 : w1 + 0.03, "lrd");
        }
        foreach (double u in new double[] { -p.X, p.X }) k.Bar(CityKit.Petrol, V(u, -0.3, 0), V(u, rise - 0.3, run), 0.7);
    }

    // --- the silhouette -------------------------------------------------------------------------------------------------

    public static CityKit Silhouette(WardPlan plan)
    {
        if (plan.Open) return FarOpen(plan); CityKit k = new CityKit(); Style s = Styles[plan.StyleName]; k.Seed(plan.Id.Length * 13); string[] roofs = plan.Below ? new string[] { "#4a3a34", "#5c2a30", "#3f4a48", "#3a302c" } : new string[] { "#a85a3f", "#8f4a38", "#5f7f7c", "#7a5648" }; string air = plan.Below ? "#4a5058" : "#c6b9c0";
        foreach (WardPiece p in plan.Pieces)
        {
            k.F = p.F; double x = p.X, y = p.Y, z = p.Z; double size = Math.Max(x, Math.Max(y, z)) * 2;
            if (p.Kind == "HOUSE") { k.Mix(WallColour(p.Look, s.Far), air, 0.12); k.Box(CityKit.Paint, -x, -y, -z, x, y, z, "td"); k.Mix(plan.District == "SKY_CAPITAL" ? "#b5673a" : roofs[k.Pick(4)], air, 0.14); double r = Math.Min(x, z) * 0.45; k.Face(CityKit.Paint, V(-x, y, z), V(x, y, z), V(x, y + 4.5, z - r), V(-x, y + 4.5, z - r)); k.Face(CityKit.Paint, V(x, y, -z), V(-x, y, -z), V(-x, y + 4.5, -z + r), V(x, y + 4.5, -z + r)); k.Face(CityKit.Paint, V(-x, y + 4.5, z - r), V(x, y + 4.5, z - r), V(x, y + 4.5, -z + r), V(-x, y + 4.5, -z + r)); k.Face(CityKit.Paint, V(x, y, z), V(x, y, -z), V(x, y + 4.5, -z + r), V(x, y + 4.5, z - r)); k.Face(CityKit.Paint, V(-x, y, -z), V(-x, y, z), V(-x, y + 4.5, z - r), V(-x, y + 4.5, -z + r)); }
            else if (p.Kind == "FLOOR" && size > 14) { k.Mix(plan.Below ? "#4d4540" : "#b9a48e", air, 0.15); k.Box(CityKit.Paint, -x, -y - 1.5, -z, x, y, z); }
            else if (p.Kind == "WALL" && size > 9 && p.Look != "shaft" && p.Look != "room") { k.Mix(s.Far, air, 0.12); k.Box(CityKit.Paint, -x, -y, -z, x, y, z, "d"); }
            else if (p.Kind == "ROOF" && size > 12 && p.Look != "riser") { k.Mix(plan.Below ? "#4a3d38" : p.Look == "glass" || s.Top == "Glass" ? "#a9c4bd" : "#6f8482", air, 0.15); k.Box(CityKit.Paint, -x, -y, -z, x, y, z); }
            else if (p.Kind == "CLIFF") { k.Mix("#413d40", air, 0.3); k.Box(CityKit.Paint, -x + 2, -y, -z + 2, x - 2, y, z - 2, "d"); }
            else if (p.Kind == "PIER") { k.Mix(s.Far, air, 0.25); k.Dim(0.9); k.Box(CityKit.Paint, -x, -y, -z, x, y, z, "td"); }
            else if (p.Kind == "BOX" && p.Look == "block") { k.Mix(s.Far, air, 0.12); k.Box(CityKit.Paint, -x, -y, -z, x, y, z, "d"); }
        }
        return Finish(k);
    }
    static string WallColour(string type, string fallback) { House h; if (type == null || !HouseTypes.TryGetValue(type, out h)) return fallback; return h.Low ? (h.Wall == "LowBrick" ? "#6e3b34" : h.Wall == "LowSheetWine" ? "#5c2a30" : h.Wall == "LowSheetTeal" ? "#3d5552" : "#5a4740") : h.Wall == "BrickRed" ? "#a5644a" : h.Wall == "BrickCream" ? "#cdb08c" : h.Wall == "PlasterTeal" ? "#5f9690" : h.Wall == "PlasterOchre" ? "#c99b5c" : h.Wall == "WhiteStone" ? "#ebe3d6" : h.Wall == "WhiteAshlar" ? "#ddd3c0" : "#dccaa8"; }

    // --- things of the street ----------------------------------------------------------------------------------------------

    static void Sack(CityKit k, double x, double y, double z, double r, string hex) { k.Colour(hex); k.Ball(CityKit.Paint, x, y + r * 0.8, z, r, r * 0.95, r * 0.85, 8, 6); k.Tube(CityKit.Paint, V(x, y + r * 1.5, z), V(x, y + r * 2.0, z), r * 0.28, r * 0.45, 7, true); }
    static void Spool(CityKit k, double x, double y, double z, double r, double wide, string rope)
    {
        k.Tube(CityKit.Wood, V(x - wide / 2, y + r, z), V(x - wide / 2 + 0.18, y + r, z), r, r, 14, true); k.Tube(CityKit.Wood, V(x + wide / 2 - 0.18, y + r, z), V(x + wide / 2, y + r, z), r, r, 14, true);
        k.Colour(rope); for (int i = 0; i < 3; i++) { double a = x - wide / 2 + 0.18 + (wide - 0.36) * i / 3, b = a + (wide - 0.36) / 3; k.Tube(CityKit.Paint, V(a, y + r, z), V((a + b) / 2, y + r, z), r * 0.66, r * 0.76, 12, false); k.Tube(CityKit.Paint, V((a + b) / 2, y + r, z), V(b, y + r, z), r * 0.76, r * 0.66, 12, false); }
    }
    static void Shelves(CityKit k, double wide, double tall, Action<double, double> goods)
    {
        foreach (double u in new double[] { -wide / 2, wide / 2 - 0.25 }) k.Box(CityKit.Wood, u, 0, -1.6, u + 0.25, tall, 0, "d"); k.Box(CityKit.Wood, -wide / 2, 0, -1.65, wide / 2, tall, -1.6, "bdt");
        for (double v = 0.6; v < tall - 1; v += 2.6) { k.Box("WoodLight", -wide / 2, v, -1.6, wide / 2, v + 0.18, 0, "b"); for (double u = -wide / 2 + 0.9; u < wide / 2 - 0.6; u += 1.5) goods(u, v + 0.18); }
    }
    static void Wheel(CityKit k, double u, double v, double w, double r, int spokes, string metal) { k.Ring(metal, u, v, r * 0.86, r, w - 0.15, w + 0.15, 0, 360, 24, 1); for (int i = 0; i < spokes; i++) { double g = i * Math.PI * 2 / spokes; k.Bar(metal, V(u, v, w), V(u + Math.Cos(g) * r * 0.9, v + Math.Sin(g) * r * 0.9, w), 0.18); } k.Tube(CityKit.Brass, V(u, v, w - 0.3), V(u, v, w + 0.3), r * 0.14, r * 0.14, 10, true); }
    static void Dome(CityKit k, string m, double x, double y, double z, double r, double tall, int sides) { for (int i = 0; i < 6; i++) { double a = i * Math.PI / 12, b = (i + 1) * Math.PI / 12; k.Tube(m, V(x, y + Math.Sin(a) * tall, z), V(x, y + Math.Sin(b) * tall, z), Math.Cos(a) * r, Math.Max(0.02, Math.Cos(b) * r), sides, false); } }
    static void Spire(CityKit k, double x, double y, double z, double half, double tall) { double[][] c = { V(x - half, y, z + half), V(x + half, y, z + half), V(x + half, y, z - half), V(x - half, y, z - half) }; double[] top = V(x, y + tall, z); for (int i = 0; i < 4; i++) k.Face("RoofMetal", c[i], c[(i + 1) % 4], top); k.Bar(CityKit.Brass, V(x, y + tall - 0.6, z), V(x, y + tall + 4, z), 0.22); k.Ball(CityKit.Brass, x, y + tall + 0.4, z, 0.5, 0.5, 0.5, 8, 6); }
    static void VaneOn(CityKit k, double x, double y, double z, double s) { k.Bar(CityKit.Iron, V(x, y, z), V(x, y + 4 * s, z), 0.16 * s); k.Bar(CityKit.Brass, V(x - 2 * s, y + 3 * s, z), V(x + 2 * s, y + 3 * s, z), 0.14 * s); k.Face(CityKit.Brass, V(x + 2.6 * s, y + 3 * s, z + 0.03), V(x + 1.7 * s, y + 3.6 * s, z + 0.03), V(x + 1.7 * s, y + 2.4 * s, z + 0.03)); k.Face(CityKit.Brass, V(x + 1.7 * s, y + 3.6 * s, z - 0.03), V(x + 2.6 * s, y + 3 * s, z - 0.03), V(x + 1.7 * s, y + 2.4 * s, z - 0.03)); k.Box(CityKit.Brass, x - 2.6 * s, y + 2.5 * s, z - 0.04, x - 1.5 * s, y + 3.7 * s, z + 0.04); }

    static void Hoop(CityKit k, string m, double x, double y, double z, double r, double size) { for (int i = 0; i < 20; i++) { double a = i * Math.PI / 10, b = (i + 1) * Math.PI / 10; k.Bar(m, V(x + Math.Cos(a) * r, y, z + Math.Sin(a) * r), V(x + Math.Cos(b) * r, y, z + Math.Sin(b) * r), size); } }

    // REF-006 B: a courier airship at its berth. Bow at -x, the pier at +z; its freight deck is level with a floor at y = 9.
    static void Airship(CityKit k)
    {
        const double cy = 20, half = 23, r = 7.5; Func<double, double> at = delegate(double u) { return r * Math.Sqrt(Math.Max(0, 1 - u * u / (half * half))); };
        k.Colour("#efe0c2"); k.Ball(CityKit.Paint, 0, cy, 0, half, r, r, 20, 14);
        for (int gore = 0; gore < 10; gore++) for (int part = 0; part < 8; part++)
            {
                bool green = part == 0 || (part == 2 && gore % 5 < 2) || (part == 5 && gore % 5 == 3) || (part == 4 && gore % 5 == 1); if (!green) continue;
                double u0 = -20 + part * 5.0, u1 = u0 + 5; k.Colour("#2f5d49");
                for (int s = 0; s < 2; s++) { double a = (gore + s * 0.5) * Math.PI / 5, b = (gore + s * 0.5 + 0.5) * Math.PI / 5, p = at(u0) * 1.012, q = at(u1) * 1.012; k.Face(CityKit.Paint, V(u0, cy + Math.Sin(a) * p, Math.Cos(a) * p), V(u1, cy + Math.Sin(a) * q, Math.Cos(a) * q), V(u1, cy + Math.Sin(b) * q, Math.Cos(b) * q), V(u0, cy + Math.Sin(b) * p, Math.Cos(b) * p)); }
            }
        foreach (double u in new double[] { -20, -15, -10, -5, 0, 5, 10, 15 }) k.Tube(CityKit.Copper, V(u - 0.16, cy, 0), V(u + 0.16, cy, 0), at(u) * 1.03, at(u) * 1.03, 20, false);
        k.Tube(CityKit.Copper, V(-24.2, cy, 0), V(-20.6, cy, 0), 0.4, at(-20.6) * 1.05, 14, true);
        foreach (double g in new double[] { 0, 90, 180, 270 }) { double c = Math.Cos(g * Math.PI / 180), s = Math.Sin(g * Math.PI / 180); double[] a = V(14, cy + s * 4.6, c * 4.6), b = V(22, cy + s * 1.4, c * 1.4), d = V(24, cy + s * 7.4, c * 7.4), e = V(18, cy + s * 8.4, c * 8.4); k.Colour("#2f5d49"); k.Face(CityKit.Paint, a, b, d, e); k.Face(CityKit.Paint, e, d, b, a); k.Bar(CityKit.Copper, a, e, 0.26); k.Bar(CityKit.Copper, e, d, 0.26); k.Bar(CityKit.Copper, d, b, 0.2); }
        // the cabin in front, the freight deck behind it
        k.Box(CityKit.Wood, -13, 5.6, -2.6, 13, 8.8, 2.6); k.Box(CityKit.Copper, -13.3, 8.6, -2.8, 13.3, 9, 2.8); k.Box(CityKit.Copper, -12, 5.1, -1.6, 12, 5.6, 1.6);
        k.Box(CityKit.Petrol, -13, 9, -2.5, -4, 12.4, 2.5); k.Box(CityKit.Copper, -13.4, 12.4, -2.9, -3.6, 12.9, 2.9); k.Tube(CityKit.Petrol, V(-13, 5.6, 0), V(-13, 12.4, 0), 2.5, 2.5, 14, true); k.Tube(CityKit.Copper, V(-13, 12.4, 0), V(-13, 12.9, 0), 2.9, 2.9, 14, true);
        for (int i = 0; i < 3; i++) foreach (double w in new double[] { -2.56, 2.5 }) k.Box(CityKit.Glow, -11.6 + i * 2.6, 9.7, w, -9.8 + i * 2.6, 11.6, w + 0.06); foreach (double w in new double[] { -1.1, 0.2 }) k.Box(CityKit.Glow, -15.56, 9.7, w, -15.4, 11.6, w + 0.9);
        foreach (double w in new double[] { -2.6, 2.6 }) { for (int i = 0; i < 6; i++) k.Bar(CityKit.Brass, V(-2.6 + i * 3, 9, w), V(-2.6 + i * 3, 11.2, w), 0.18); k.Bar(CityKit.Brass, V(-3.6, 11.2, w), V(12.6, 11.2, w), 0.2); k.Bar(CityKit.Brass, V(-3.6, 10.1, w), V(12.6, 10.1, w), 0.12); }
        for (int i = 0; i < 4; i++) k.Box(i % 2 == 0 ? CityKit.Wood : "WoodLight", -2 + i * 3.6, 9, -1.6 + (i % 2) * 0.7, 0.6 + i * 3.6, 11.4 - (i % 3) * 0.5, 0.9 + (i % 2) * 0.7);
        foreach (double u in new double[] { -11, -4, 4, 12 }) foreach (double w in new double[] { -2.5, 2.5 }) k.Bar(CityKit.Iron, V(u, 9, w), V(u * 1.05, cy - 3.4, w * 2.4), 0.14);
        k.Colour("#c9a05a"); foreach (double u in new double[] { -13, 13 }) k.Bar(CityKit.Paint, V(u * 0.95, 8.8, 2.6), V(u, 10.6, 16.4), 0.16); k.Tube(CityKit.Glow, V(-15.8, 7.4, 0), V(-15.8, 8.6, 0), 0.4, 0.4, 8, true); k.Bar(CityKit.Brass, V(-15.8, 8.6, 0), V(-15.0, 9.2, 0), 0.16);
        k.Tube(CityKit.Brass, V(13, 7, 0), V(14, 7, 0), 0.4, 0.4, 8, true); foreach (double g in new double[] { 0, 60, 120 }) { double c = Math.Cos(g * Math.PI / 180) * 2, s = Math.Sin(g * Math.PI / 180) * 2; k.Bar(CityKit.Wood, V(13.8, 7 - s, -c), V(13.8, 7 + s, c), 0.3); }
    }

    static void Thing(CityKit k, string name)
    {
        if (Craft(k, name)) return; switch (name)
        {
            // everywhere
            case "RingPost": RingPost(k, 0, 0); break;
            case "LampPost": LampPost(k, 0, 0, 0); break;
            case "Lantern": k.Lantern(0, 0, 0, 0.8, 1.1); break;
            case "Bench": Bench(k, 0, 0, 0); break;
            case "Crate": Crate(k, 0, 0, 0, 1, 0); break;
            case "CrateStack": Crate(k, -1.1, 0, 0, 1.0, 8); Crate(k, 1.2, 0, 0.2, 0.85, -12); Crate(k, 0, 1.8, 0, 0.8, 30); break;
            case "Barrels": Barrel(k, -1, 0, 0.95, false); Barrel(k, 1.05, 0.3, 0.85, false); Barrel(k, 0.1, -1.6, 0.9, true); break;
            case "Planter": Planter(k, 0, 0); break;
            case "Tree": case "TreeDeep": case "TreeOlive": case "TreeRose": case "TreeGold": case "TreeCypress": case "TreeClipped": SquareTree(k, 0, 0, 0.8, name); break;
            case "Cart": Cart(k, 0, 0, 0); break;
            case "StallFruit": Stall(k, 0, 0, 0, "CanvasStripeTeal", "fruit", 8); break;
            case "StallFlowers": Stall(k, 0, 0, 0, "CanvasStripeCopper", "flowers", 8); break;
            case "StallGoods": Stall(k, 0, 0, 0, "CanvasStripeTeal", "goods", 8); break;
            case "CafeTable": CafeTable(k, 0, 0); break;
            case "Sacks": Sack(k, -0.9, 0, 0, 0.9, "#c9b48a"); Sack(k, 0.9, 0, 0.2, 0.85, "#b99f72"); Sack(k, 0, 1.2, 0, 0.8, "#d8c7a0"); break;
            case "Board": k.Box(CityKit.Petrol, -3.6, 1.2, -0.15, 3.6, 7.4, 0.1); k.Box(CityKit.Copper, -3.8, 7.3, -0.2, 3.8, 7.7, 0.25); foreach (double u in new double[] { -3.4, 3.15 }) k.Box(CityKit.Petrol, u, 0, -0.15, u + 0.25, 1.2, 0.1, "d"); for (int i = 0; i < 9; i++) { k.Colour(i % 4 == 0 ? "#e8c98a" : "#f3ead6"); double u = -2.9 + (i % 3) * 2.1, v = 5.2 - (i / 3) * 1.8; k.Box(CityKit.Paint, u, v, 0.1, u + 1.6, v + 1.4, 0.16, "b"); k.Ball(CityKit.Brass, u + 0.8, v + 1.3, 0.2, 0.09, 0.09, 0.06, 6, 4); } break;
            case "Clothesline": foreach (double u in new double[] { -6, 6 }) { k.Bar(CityKit.Wood, V(u, 0, 0), V(u, 8.6, 0), 0.3); k.Bar(CityKit.Wood, V(u, 8.2, -0.9), V(u, 8.2, 0.9), 0.2); } foreach (double w in new double[] { -0.8, 0.8 }) { k.Bar(CityKit.Brass, V(-6, 8.2, w), V(6, 8.2, w), 0.05); for (double u = -5; u < 5; u += 2.1) { k.Colour(new string[] { "#e9dcc0", "#5f9690", "#c9785a", "#d9b56a", "#f3ead6" }[k.Pick(5)]); double t = k.Between(2.2, 3.6); k.Box(CityKit.Paint, u, 8.2 - t, w - 0.05, u + 1.6, 8.2, w + 0.05, "t"); } } break;
            case "Bush": k.Bush(0, 0.2, 0, 1.6, Flowers[1]); break;
            case "FlowerBed": k.Box("BrickCream", -4, 0, -1.4, 4, 1.2, 1.4, "d"); k.Box(CityKit.Stone, -4.15, 1.1, -1.55, 4.15, 1.35, 1.55); for (int i = 0; i < 6; i++) k.Bush(-3.3 + i * 1.32, 1.2, i % 2 == 0 ? 0.4 : -0.4, 0.95, Flowers[i % 4]); break;
            case "Bunting": for (int i = 0; i < 12; i++) { double a = -12 + i * 2, y = -1.6 * Math.Sin(Math.PI * i / 12.0), y2 = -1.6 * Math.Sin(Math.PI * (i + 1) / 12.0); k.Bar(CityKit.Brass, V(a, y, 0), V(a + 2, y2, 0), 0.05); k.Colour(new string[] { "#c9785a", "#1f6a6e", "#d9b56a" }[i % 3]); k.Face(CityKit.Paint, V(a + 0.3, y, 0.02), V(a + 1.0, y - 1.5, 0.02), V(a + 1.7, y2, 0.02)); k.Face(CityKit.Paint, V(a + 1.7, y2, -0.02), V(a + 1.0, y - 1.5, -0.02), V(a + 0.3, y, -0.02)); } break;
            case "GateClosed": // a road that is not open yet says so: a barrier with lamps, never a wall that looks finished
                foreach (double u in new double[] { -5.6, 5.0 }) k.Box(CityKit.Petrol, u, 0, -0.3, u + 0.6, 11, 0.3, "d"); k.Box(CityKit.Petrol, -5.8, 10.4, -0.4, 5.8, 11.2, 0.4); for (int i = 0; i < 4; i++) k.Box("WoodLight", -5.2, 1 + i * 1.5, -0.12, 5.2, 1.9 + i * 1.5, 0.12); k.Bar(CityKit.Wood, V(-5, 0.6, 0.2), V(5, 7.2, 0.2), 0.5); k.Bar(CityKit.Wood, V(-5, 7.2, 0.2), V(5, 0.6, 0.2), 0.5); foreach (double u in new double[] { -5.3, 5.3 }) k.Lantern(u, 10.2, 0.8, 0.3, 0.9); break;
            case "ShopSign": k.Bar(CityKit.Iron, V(0, 0, 0), V(0, 0, 2.6), 0.14); k.Bar(CityKit.Iron, V(0, -1.4, 0), V(0, 0, 1.6), 0.1); k.Tube(CityKit.Copper, V(-0.1, -1.5, 1.7), V(0.1, -1.5, 1.7), 1.15, 1.15, 16, true); k.Tube(CityKit.Petrol, V(-0.16, -1.5, 1.7), V(0.16, -1.5, 1.7), 0.95, 0.95, 16, true); break;
            // Upper District: rope, wind, chimneys, kites
            case "Spools": Spool(k, -1.6, 0, 0, 1.4, 1.6, "#d8b878"); Spool(k, 0.5, 0, 0.2, 1.1, 1.4, "#c9a05a"); Spool(k, 2.4, 0, -0.2, 1.3, 1.5, "#b98a55"); break;
            case "RopeShelf": Shelves(k, 8, 11, delegate(double u, double v) { k.Colour(k.Pick(2) == 0 ? "#d8b878" : "#b98a55"); k.Ring(CityKit.Paint, u, v + 0.75, 0.34, 0.68, -0.75, -0.15, 0, 360, 10, 1); }); break;
            case "GoodsShelf": Shelves(k, 8, 9, delegate(double u, double v) { k.Colour(new string[] { "#b5673a", "#1f5f63", "#d9b56a", "#e9d9b6" }[k.Pick(4)]); double h = k.Between(0.9, 1.7), r = k.Between(0.35, 0.55); if (k.Pick(2) == 0) k.Tube(CityKit.Paint, V(u, v, -0.8), V(u, v + h, -0.8), r, r * 0.8, 8, true); else k.Box(CityKit.Paint, u - r, v, -1.2, u + r, v + h, -0.3, "d"); }); break;
            case "Vane": VaneOn(k, 0, 0, 0, 1.6); break;
            case "Windsock": k.Bar(CityKit.Iron, V(0, 0, 0), V(0, 12, 0), 0.28); k.Ring(CityKit.Brass, 0, 11.4, 0.6, 0.75, 0.2, 0.3, 0, 360, 12, 1); for (int i = 0; i < 4; i++) { k.Colour(i % 2 == 0 ? "#c9553a" : "#f3ead6"); k.Tube(CityKit.Paint, V(0.4 + i * 1.3, 11.4 - i * 0.2, 0), V(1.7 + i * 1.3, 11.2 - i * 0.2, 0), 0.75 - i * 0.1, 0.65 - i * 0.1, 10, false); } break;
            case "Winch": foreach (double u in new double[] { -2.2, 2.2 }) { k.Bar(CityKit.Petrol, V(u, 0, -1.6), V(u, 3, 0), 0.4); k.Bar(CityKit.Petrol, V(u, 0, 1.6), V(u, 3, 0), 0.4); } k.Tube(CityKit.Wood, V(-2, 3, 0), V(2, 3, 0), 1.1, 1.1, 14, true); k.Colour("#c9a05a"); k.Tube(CityKit.Paint, V(-1.4, 3, 0), V(1.4, 3, 0), 1.35, 1.35, 14, true); k.F = KitFrame.Facing(0, 0, 0, 90, false); Gear(k, 0, 3, 2.6, 1.5, 14, CityKit.Brass); break;
            case "Hoist": k.Bar(CityKit.Petrol, V(0, 0, 0), V(0, 15, 0), 0.7); k.Bar(CityKit.Petrol, V(0, 14.4, -2), V(0, 14.4, 9), 0.5); k.Bar(CityKit.Petrol, V(0, 9, 0), V(0, 14.4, 6), 0.32); k.Bar(CityKit.Brass, V(0, 14.2, 8.4), V(0, 8, 8.4), 0.08); Crate(k, 0, 6.2, 8.4, 1, 0); break;
            case "Chimney": k.Box("BrickRed", -1.4, 0, -1.4, 1.4, 14, 1.4, "d"); k.Box(CityKit.Stone, -1.8, 13.2, -1.8, 1.8, 14.2, 1.8); foreach (double u in new double[] { -0.7, 0.7 }) k.Tube("BrickRed", V(u, 14.2, 0), V(u, 16.4, 0), 0.5, 0.42, 9, true); break;
            case "GreatChimney": k.Box("BrickRed", -3.6, 0, -3.6, 3.6, 6, 3.6, "d"); k.Box(CityKit.Stone, -4, 6, -4, 4, 6.9, 4); k.Tube("BrickRed", V(0, 6.9, 0), V(0, 46, 0), 3.1, 2.1, 16, false); for (int i = 0; i < 4; i++) k.Tube(CityKit.Iron, V(0, 14 + i * 9, 0), V(0, 14.7 + i * 9, 0), 3.0 - i * 0.22, 3.0 - i * 0.22, 16, false); k.Tube(CityKit.Stone, V(0, 46, 0), V(0, 48.5, 0), 2.7, 2.9, 16, true); break;
            case "Oven": k.Box("BrickRed", -3, 0, -3, 3, 4, 0, "d"); Dome(k, "BrickRed", 0, 4, -1.6, 2.9, 2.4, 14); k.Colour("#2a1c16"); k.Box(CityKit.Paint, -1.1, 1.7, 0, 1.1, 3.5, 0.06, "b"); k.Box(CityKit.Glow, -0.8, 1.8, 0.05, 0.8, 2.5, 0.1, "b"); k.Ring(CityKit.Stone, 0, 3.0, 1.1, 1.6, 0, 0.3, 0, 180, 12, 0.8); k.Box(CityKit.Stone, -2.2, 1.2, 0, 2.2, 1.6, 1.2, "b"); k.Tube(CityKit.Iron, V(0, 6, -1.6), V(0, 11, -1.6), 0.5, 0.5, 10, false); break;
            case "BreadRack": Shelves(k, 7, 8, delegate(double u, double v) { k.Colour(k.Pick(2) == 0 ? "#c98a45" : "#b5702f"); k.Ball(CityKit.Paint, u, v + 0.35, -0.8, 0.62, 0.38, 0.45, 8, 5); }); break;
            case "Anvil": k.Tube(CityKit.Wood, V(0, 0, 0), V(0, 1.5, 0), 0.9, 0.8, 10, true); k.Box(CityKit.Iron, -0.9, 1.5, -0.45, 0.9, 2.5, 0.45); k.Tube(CityKit.Iron, V(0.9, 2.2, 0), V(2.0, 2.3, 0), 0.32, 0.05, 8, false); k.Box(CityKit.Iron, -1.2, 2.3, -0.5, 1.0, 2.65, 0.5); break;
            case "Kite": k.Bar(CityKit.Wood, V(0, -3, 0), V(0, 2, 0), 0.12); k.Bar(CityKit.Wood, V(-2, 0, 0), V(2, 0, 0), 0.12); string[] q = { "#c9553a", "#1f6a6e", "#e8c25a", "#f3ead6" }; double[][] e = { V(0, 2, 0), V(2, 0, 0), V(0, -3, 0), V(-2, 0, 0) }; for (int i = 0; i < 4; i++) { double[] a = e[i], b = e[(i + 1) % 4]; k.Colour(q[i]); k.Face(CityKit.Paint, V(0, 0, 0.05), b, a); k.Face(CityKit.Paint, V(0, 0, -0.05), a, b); } for (int i = 0; i < 5; i++) { double y = -3 - i * 1.1; k.Bar(CityKit.Brass, V(Math.Sin(i) * 0.4, y, 0), V(Math.Sin(i + 1.0) * 0.4, y - 1.1, 0), 0.05); k.Colour(q[i % 4]); k.Box(CityKit.Paint, Math.Sin(i) * 0.4 - 0.45, y - 0.2, -0.04, Math.Sin(i) * 0.4 + 0.45, y + 0.15, 0.04); } break;
            case "KiteFrame": k.Box(CityKit.Wood, -4, 0, -0.2, -3.6, 9, 0.2, "d"); k.Box(CityKit.Wood, 3.6, 0, -0.2, 4, 9, 0.2, "d"); k.Box(CityKit.Wood, -4, 8.6, -0.2, 4, 9, 0.2); for (int i = 0; i < 3; i++) { double c = -2.4 + i * 2.4; k.Colour(new string[] { "#c9553a", "#e8c25a", "#1f6a6e" }[i]); k.Face(CityKit.Paint, V(c, 2, 0.05), V(c + 1.1, 5, 0.05), V(c, 7.6, 0.05), V(c - 1.1, 5, 0.05)); k.Face(CityKit.Paint, V(c - 1.1, 5, -0.05), V(c, 7.6, -0.05), V(c + 1.1, 5, -0.05), V(c, 2, -0.05)); k.Bar(CityKit.Brass, V(c, 7.6, 0), V(c, 8.6, 0), 0.05); } break;
            case "VegBed": k.Box(CityKit.Wood, -4, 0, -2, 4, 1.1, 2, "d"); k.Colour("#5a3f2a"); k.Box(CityKit.Paint, -3.8, 1.0, -1.8, 3.8, 1.15, 1.8, "d"); for (int i = 0; i < 12; i++) { double u = -3.2 + (i % 6) * 1.28, w = i < 6 ? -0.8 : 0.8; if (i % 4 == 1) k.Grass(u, 1.1, w, 1.2, CityKit.Olive); else k.Bush(u, 1.05, w, 0.62, null); if (i % 3 == 0) { k.Colour("#c9553a"); k.Ball(CityKit.Paint, u + 0.2, 1.85, w + 0.2, 0.2, 0.2, 0.2, 6, 4); } } break;
            case "WindmillSmall": k.Bar(CityKit.Wood, V(0, 0, 0), V(0, 13, 0), 0.6); k.Box(CityKit.Wood, -0.7, 12.2, -1.2, 0.7, 13.6, 0.8); for (int i = 0; i < 6; i++) { double g = i * Math.PI / 3, c = Math.Cos(g), s = Math.Sin(g); k.Bar(CityKit.Wood, V(0, 13, 1), V(c * 5, 13 + s * 5, 1), 0.16); k.Colour(i % 2 == 0 ? "#f3ead6" : "#1f6a6e"); k.Face(CityKit.Paint, V(c * 1, 13 + s * 1, 1.05), V(c * 5, 13 + s * 5, 1.05), V(c * 4.6 - s * 1.5, 13 + s * 4.6 + c * 1.5, 1.05), V(c * 1.2 - s * 0.7, 13 + s * 1.2 + c * 0.7, 1.05)); } break;
            // Old Uptown: trams, mill, steps
            case "Tram": Tram(k, 0, 0); break;
            case "Track": for (double u = -10; u < 10; u += 2.5) k.Box(CityKit.Wood, u + 0.8, 0, -1.9, u + 1.7, 0.12, 1.9, "d"); foreach (double w in new double[] { -1.3, 1.3 }) k.Box(CityKit.Iron, -10, 0, w - 0.13, 10, 0.32, w + 0.13, "dlr"); break;
            case "Buffer": k.Box(CityKit.Iron, -2, 0, -0.6, 2, 2.6, 0, "d"); foreach (double u in new double[] { -1.1, 1.1 }) k.Tube(CityKit.Copper, V(u, 2, 0), V(u, 2, 0.9), 0.35, 0.5, 10, true); k.Colour("#c9553a"); k.Box(CityKit.Paint, -2, 2.6, -0.6, 2, 3.0, 0.02); break;
            case "Conveyor": k.Box(CityKit.Petrol, -8, 1.8, -1.4, 8, 2.3, 1.4); k.Colour("#2f3336"); k.Box(CityKit.Paint, -7.9, 2.3, -1.1, 7.9, 2.42, 1.1, "d"); for (double u = -7; u <= 7; u += 3.5) foreach (double w in new double[] { -1.2, 1.2 }) k.Box(CityKit.Iron, u - 0.15, 0, w - 0.15, u + 0.15, 1.8, w + 0.15, "dt"); foreach (double u in new double[] { -7.9, 7.9 }) k.Tube(CityKit.Brass, V(u, 2.05, -1.5), V(u, 2.05, 1.5), 0.36, 0.36, 10, true); Crate(k, -4, 2.42, 0, 0.75, 6); Crate(k, 1, 2.42, 0, 0.6, -10); PostBox(k, 4.7, 2.42, 0, 0.7, 1.08, 0.6, 8); break;
            case "SortShelf": Shelves(k, 10, 10, delegate(double u, double v) { k.Colour(new string[] { "#b98a55", "#a87848", "#d8c7a0" }[k.Pick(3)]); double r = k.Between(0.4, 0.62); k.Box(CityKit.Paint, u - r, v, -1.3, u + r, v + r * 1.9, -0.2, "d"); k.Colour("#f3ead6"); k.Box(CityKit.Paint, u - 0.2, v + 0.3, -0.2, u + 0.25, v + 0.7, -0.17, "b"); }); break;
            case "Hides": k.Box(CityKit.Wood, -4.2, 0, -0.2, -3.8, 8, 0.2, "d"); k.Box(CityKit.Wood, 3.8, 0, -0.2, 4.2, 8, 0.2, "d"); k.Bar(CityKit.Wood, V(-4.4, 7.6, 0), V(4.4, 7.6, 0), 0.3); for (int i = 0; i < 3; i++) { double c = -2.5 + i * 2.5; k.Colour(new string[] { "#a8683a", "#8a4f2c", "#c08a58" }[i]); k.Face(CityKit.Paint, V(c - 0.8, 1.9, 0.12), V(c + 0.7, 2.2, 0.12), V(c + 1.05, 5, 0.12), V(c + 0.9, 7.6, 0.12), V(c - 0.9, 7.6, 0.12), V(c - 1.1, 4.8, 0.12)); k.Face(CityKit.Paint, V(c + 0.7, 2.2, -0.12), V(c - 0.8, 1.9, -0.12), V(c - 1.1, 4.8, -0.12), V(c - 0.9, 7.6, -0.12), V(c + 0.9, 7.6, -0.12), V(c + 1.05, 5, -0.12)); } break;
            case "Vat": k.Tube(CityKit.Wood, V(0, 0, 0), V(0, 2.8, 0), 1.9, 2.1, 14, false); foreach (double v in new double[] { 0.4, 2.1 }) k.Tube(CityKit.Copper, V(0, v, 0), V(0, v + 0.25, 0), 2.08, 2.12, 14, false); k.Colour("#8a4f2c"); k.Tube(CityKit.Paint, V(0, 2.4, 0), V(0, 2.5, 0), 1.95, 1.95, 14, true); break;
            case "Waterwheel": Wheel(k, 0, 0, -1.4, 11, 8, CityKit.Wood); Wheel(k, 0, 0, 1.4, 11, 8, CityKit.Wood); for (int i = 0; i < 16; i++) { double g = i * Math.PI / 8, c = Math.Cos(g), s = Math.Sin(g); k.Face("WoodLight", V(c * 9.4, s * 9.4, 1.5), V(c * 11.6, s * 11.6, 1.5), V(c * 11.6, s * 11.6, -1.5), V(c * 9.4, s * 9.4, -1.5)); k.Face("WoodLight", V(c * 9.4, s * 9.4, -1.5), V(c * 11.6, s * 11.6, -1.5), V(c * 11.6, s * 11.6, 1.5), V(c * 9.4, s * 9.4, 1.5)); } k.Bar(CityKit.Iron, V(0, 0, -4), V(0, 0, 4), 0.8); break;
            case "Millstone": k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 1.6, 0), 2.8, 2.8, 18, true); k.Tube(CityKit.Stone, V(0, 1.7, 0), V(0, 2.7, 0), 2.5, 2.5, 18, true); k.Bar(CityKit.Iron, V(0, 2.7, 0), V(0, 10, 0), 0.4); k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Tube(CityKit.Wood, V(0, 6.5, 0), V(0, 7.1, 0), 2.2, 2.2, 14, true); break;
            case "Waterfall": Cascade(k, -3, 3, 0, 0, 30, 0.9); break;
            // Hanging Gardens
            case "GlassVault": // ten studs of greenhouse roof, twelve wide, standing on the walls
                for (int i = 0; i <= 2; i++) k.Ring(CityKit.Petrol, 0, 0, 5.8, 6.05, -5 + i * 5 - 0.12, -5 + i * 5 + 0.12, 0, 180, 12, 1); for (int i = 0; i < 6; i++) { double a = i * Math.PI / 6, b = (i + 1) * Math.PI / 6; double[] p = V(Math.Cos(a) * 6, Math.Sin(a) * 6, 5), r = V(Math.Cos(b) * 6, Math.Sin(b) * 6, 5); k.Face("Glass", p, V(p[0], p[1], -5), V(r[0], r[1], -5), r); k.Face("GlassBelow", r, V(r[0], r[1], -5), V(p[0], p[1], -5), p); k.Bar(i == 3 ? CityKit.Copper : CityKit.Petrol, p, V(p[0], p[1], -5), 0.16); } break;
            case "PlantBed": k.Box("BrickCream", -4, 0, -1.6, 4, 1.8, 1.6, "d"); k.Box(CityKit.Brass, -4.12, 1.6, -1.72, 4.12, 1.85, 1.72); for (int i = 0; i < 5; i++) { double u = -3.2 + i * 1.6, h = k.Between(1.4, 3.6); k.Bar(CityKit.Wood, V(u, 1.7, 0), V(u, 1.7 + h, 0), 0.14); k.Crown(u, 2.2 + h, 0, 1.05, 0.9, 1.05, 14, 0.75, i % 2 == 0 ? CityKit.Deep : CityKit.Olive, 0.8); k.Bush(u + 0.5, 1.8, 0.8, 0.6, Flowers[k.Pick(4)]); } break;
            case "PalmPot": k.Tube(CityKit.Copper, V(0, 0, 0), V(0, 1.8, 0), 1.0, 1.35, 12, true); PalmOf(k, 0, 1.7, 0, 5.8, 1); k.Bush(0.3, 1.6, 0.2, 0.75, null); break;
            case "IvyWall": k.F = KitFrame.Facing(0, 0, 0, 0, false); for (int i = 0; i < 4; i++) k.Ivy(-4.5 + i * 3, 0, 0.15, k.Between(6, 10), 2.6); break;
            case "Fountain": k.Tube(CityKit.Stone, V(0, 0, 0), V(0, 1.4, 0), 5, 5, 20, false); k.Tube(CityKit.Stone, V(0, 1.4, 0), V(0, 1.7, 0), 5.2, 5.2, 20, true); k.Colour("#5fa9ad"); k.Tube(CityKit.Paint, V(0, 1.7, 0), V(0, 1.72, 0), 4.6, 4.6, 20, true); k.Tube(CityKit.Stone, V(0, 1.7, 0), V(0, 5, 0), 0.7, 0.45, 10, false); k.Tube(CityKit.Copper, V(0, 5, 0), V(0, 5.8, 0), 0.6, 2.3, 16, true); k.Colour("#bfe3de"); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4; k.Bar(CityKit.Paint, V(Math.Cos(g) * 2.2, 5.8, Math.Sin(g) * 2.2), V(Math.Cos(g) * 3.0, 1.8, Math.Sin(g) * 3.0), 0.16); } k.Ball(CityKit.Brass, 0, 6.8, 0, 0.7, 0.9, 0.7, 10, 7); break;
            case "JarShelf": Shelves(k, 8, 10, delegate(double u, double v) { k.Colour(new string[] { "#7fa04a", "#d9675a", "#e8c25a", "#5f9ab0", "#a878b0" }[k.Pick(5)]); double h = k.Between(0.8, 1.5); k.Tube(CityKit.Paint, V(u, v, -0.8), V(u, v + h, -0.8), 0.4, 0.4, 8, false); k.Tube(CityKit.Brass, V(u, v + h, -0.8), V(u, v + h + 0.25, -0.8), 0.34, 0.3, 8, true); }); break;
            case "Still": k.Ball(CityKit.Copper, 0, 2.6, 0, 1.7, 1.9, 1.7, 14, 10); k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 0.9, 0), 1.3, 1.1, 10, false); k.Tube(CityKit.Copper, V(0, 4.3, 0), V(0, 6.2, 0), 0.5, 0.3, 9, false); k.Bar(CityKit.Copper, V(0, 6.1, 0), V(2.6, 5.4, 0), 0.4); k.Bar(CityKit.Copper, V(2.6, 5.5, 0), V(2.9, 1.8, 0), 0.34); k.Tube(CityKit.Brass, V(2.9, 0, 0), V(2.9, 1.8, 0), 0.7, 0.7, 10, true); break;
            case "WaterGate": foreach (double u in new double[] { -5, 4.2 }) k.Box(CityKit.Stone, u, 0, -0.6, u + 0.8, 10, 0.6, "d"); k.Box(CityKit.Petrol, -5, 9.4, -0.7, 5, 10.4, 0.7); for (int i = 0; i < 5; i++) k.Box(CityKit.Petrol, -4.2, 0.4 + i * 1.3, -0.15, 4.2, 1.5 + i * 1.3, 0.15); Wheel(k, 0, 8, 0.8, 1.5, 6, CityKit.Brass); break;
            // Cloud Harbor
            case "Crane": k.Box(CityKit.Petrol, -2.4, 0, -2.4, 2.4, 2, 2.4, "d"); foreach (double u in new double[] { -1.6, 1.6 }) foreach (double w in new double[] { -1.6, 1.6 }) k.Bar(CityKit.Petrol, V(u, 2, w), V(u * 0.6, 26, w * 0.6), 0.45); for (int i = 0; i < 5; i++) { double y = 2 + i * 4.8, s = 1.6 - i * 0.13; k.Bar(CityKit.Petrol, V(-s, y, s), V(s, y + 4.6, s), 0.2); k.Bar(CityKit.Petrol, V(-s, y, -s), V(s, y + 4.6, -s), 0.2); k.Bar(CityKit.Petrol, V(s, y, -s), V(s, y + 4.6, s), 0.2); k.Bar(CityKit.Petrol, V(-s, y, -s), V(-s, y + 4.6, s), 0.2); } k.Box(CityKit.Copper, -2, 25.6, -2, 2, 28.6, 2); k.Bar(CityKit.Petrol, V(0, 28, -8), V(0, 28, 22), 0.9); k.Bar(CityKit.Petrol, V(0, 33, 0), V(0, 28.4, 20), 0.24); k.Bar(CityKit.Petrol, V(0, 28, 0), V(0, 33, 0), 0.5); k.Bar(CityKit.Petrol, V(0, 33, 0), V(0, 28.4, -7), 0.24); k.Box(CityKit.Iron, -1.4, 25.6, -9, 1.4, 28, -6); k.Bar(CityKit.Brass, V(0, 27.6, 19), V(0, 14, 19), 0.12); Crate(k, 0, 10.4, 19, 1.6, 20); break;
            case "Bollard": k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 1.8, 0), 0.7, 0.5, 10, false); k.Tube(CityKit.Iron, V(0, 1.8, 0), V(0, 2.3, 0), 0.85, 0.75, 10, true); k.Colour("#d8b878"); for (int i = 0; i < 3; i++) k.Tube(CityKit.Paint, V(0, 0.7 + i * 0.3, 0), V(0, 0.95 + i * 0.3, 0), 0.82, 0.82, 10, true); break;
            case "Mast": k.Tube(CityKit.Wood, V(0, 0, 0), V(0, 34, 0), 0.7, 0.35, 10, false); foreach (double y in new double[] { 14, 24 }) k.Bar(CityKit.Wood, V(-6, y, 0), V(6, y, 0), 0.4); foreach (double u in new double[] { -6, 6 }) { k.Bar(CityKit.Brass, V(u * 0.6, 0, 0), V(u, 14, 0), 0.08); k.Bar(CityKit.Brass, V(u, 14, 0), V(0, 32, 0), 0.08); } k.Colour("#c9553a"); k.Face(CityKit.Paint, V(0.3, 33.5, 0.02), V(0.3, 31, 0.02), V(5, 32.2, 0.02)); k.Face(CityKit.Paint, V(5, 32.2, -0.02), V(0.3, 31, -0.02), V(0.3, 33.5, -0.02)); break;
            case "Skiff": k.Colour("#efe0c2"); k.Ball(CityKit.Paint, 0, 12, 0, 15, 5, 5, 16, 10); foreach (double u in new double[] { -7, 0, 7 }) { double r = 5.08 * Math.Sqrt(1 - u * u / 225); k.Tube(CityKit.Petrol, V(u - 0.4, 12, 0), V(u + 0.4, 12, 0), r, r, 16, false); } k.Box(CityKit.Wood, -6, 2.4, -1.8, 6, 4.6, 1.8); k.Box(CityKit.Copper, -6.2, 4.6, -2, 6.2, 5, 2); for (int i = -2; i <= 2; i++) foreach (double w in new double[] { -1.86, 1.8 }) k.Box(CityKit.Glow, i * 2.2 - 0.5, 3.0, w, i * 2.2 + 0.5, 4.0, w + 0.06); foreach (double u in new double[] { -5, 5 }) foreach (double w in new double[] { -1.7, 1.7 }) k.Bar(CityKit.Brass, V(u, 5, w), V(u * 0.9, 8, w * 1.4), 0.12); k.Colour("#1f5f63"); k.Box(CityKit.Paint, 11, 11.7, -5.4, 16, 12.2, 5.4); k.Box(CityKit.Paint, 11, 8, -0.25, 16, 17, 0.25); break;
            case "Lashed": Crate(k, -1.8, 0, 0, 1.4, 0); Crate(k, 1.4, 0, 0, 1.3, 4); Crate(k, -0.4, 2.5, 0, 1.1, -8); k.Colour("#d8b878"); foreach (double u in new double[] { -1.8, 1.4 }) k.Bar(CityKit.Paint, V(u, 0, 1.7), V(-0.2, 4.6, 0), 0.12); break;
            case "NetHang": for (int i = 0; i < 9; i++) { k.Bar(CityKit.Brass, V(-4 + i, 0, 0), V(-4 + i, -7 + Math.Abs(i - 4) * 0.5, 0), 0.06); if (i < 7) k.Bar(CityKit.Brass, V(-4, -i, 0), V(4, -i, 0), 0.06); } for (int i = 0; i < 4; i++) { k.Colour("#c9553a"); k.Ball(CityKit.Paint, -3 + i * 2, -6, 0.1, 0.4, 0.4, 0.4, 7, 5); } break;
            // Sky Capital
            case "Airship": Airship(k); break;
            case "SkyLift":
                Hoop(k, CityKit.Brass, 0, 0.06, 1.8, 4.6, 0.12);
                foreach (double u in new double[] { -1.5, 1.5 }) { k.Box(CityKit.Petrol, u - 0.5, 0, -5.4, u + 0.5, 17, -4.2); k.Box(CityKit.Brass, u - 0.7, 0, -5.6, u + 0.7, 1.4, -4.0); k.Box(CityKit.Brass, u - 0.6, 15.6, -5.5, u + 0.6, 16.4, -4.1); }
                for (int i = 0; i < 3; i++) k.Bar(CityKit.Petrol, V(-1.2, 3 + i * 4.2, -4.8), V(1.2, 6.6 + i * 4.2, -4.8), 0.24);
                k.Box(CityKit.Petrol, -0.6, 16, -5.4, 0.6, 17.4, 6); k.Tube(CityKit.Iron, V(-1.6, 2.4, -3.2), V(1.6, 2.4, -3.2), 0.9, 0.9, 12, true); k.Box(CityKit.Petrol, -2.2, 0, -4, 2.2, 1.6, -2.4);
                Hoop(k, CityKit.Petrol, 0, 15.6, 1.8, 5.2, 0.45); Hoop(k, CityKit.Brass, 0, 16.15, 1.8, 5.2, 0.14);
                k.Tube(CityKit.Brass, V(0, 13.4, 1.8), V(0, 16, 1.8), 0.6, 0.6, 10, true); foreach (double u in new double[] { -2.3, 2.3 }) foreach (double w in new double[] { -1.7, 1.7 }) { k.Bar(CityKit.Iron, V(0, 13.4, 1.8), V(u, 10.2, 1.8 + w), 0.1); k.Box(CityKit.Brass, u - 0.2, 6, 1.8 + w - 0.2, u + 0.2, 10.4, 1.8 + w + 0.2); }
                k.Box(CityKit.Petrol, -2.3, 6, 0.1, 2.3, 8.6, 3.5); k.Box(CityKit.Wood, -1.9, 8.6, 0.5, 0.2, 10.4, 2.6); k.Box(CityKit.Wood, 0.4, 8.6, 0.9, 1.9, 9.8, 3.1); k.Box(CityKit.Brass, -2.45, 8.4, -0.05, 2.45, 8.75, 3.65); break;
            case "Scales":
                k.Box(CityKit.Iron, -2.3, 0, -1.7, 2.3, 0.6, 1.7); k.Box(CityKit.Brass, -2.1, 0.6, -1.2, 2.1, 0.7, 1.5); k.Box(CityKit.Petrol, -0.4, 0.6, -1.7, 0.4, 4.2, -1.1);
                k.Tube(CityKit.Brass, V(0, 5, -1.7), V(0, 5, -1.0), 1.2, 1.2, 16, true); k.Colour("#f3ead6"); k.Tube(CityKit.Paint, V(0, 5, -1.02), V(0, 5, -0.96), 1.0, 1.0, 16, true); k.Bar(CityKit.Iron, V(0, 5, -0.93), V(0.5, 5.7, -0.93), 0.08); break;
            case "Column": k.Box("WhiteStone", -1.3, 0, -1.3, 1.3, 0.8, 1.3, "d"); k.Tube("WhiteStone", V(0, 0.8, 0), V(0, 13, 0), 0.95, 0.8, 14, false); k.Tube(CityKit.Brass, V(0, 1.0, 0), V(0, 1.3, 0), 1.05, 1.05, 14, false); k.Box("WhiteStone", -1.2, 13, -1.2, 1.2, 14, 1.2); break;
            case "Statue": k.Box("WhiteStone", -2.2, 0, -2.2, 2.2, 3.4, 2.2, "d"); k.Box(CityKit.Brass, -2.35, 3.2, -2.35, 2.35, 3.6, 2.35); k.Tube(CityKit.Copper, V(0, 3.6, 0), V(0, 8, 0), 1.2, 0.75, 10, false); k.Ball(CityKit.Copper, 0, 9, 0, 0.75, 0.9, 0.75, 10, 7); k.Bar(CityKit.Copper, V(0.7, 7.6, 0), V(2.0, 10.8, 0.4), 0.45); k.Bar(CityKit.Copper, V(-0.7, 7.6, 0), V(-1.3, 5.4, 0.9), 0.45); k.Box(CityKit.Brass, 1.4, 10.6, -0.4, 2.8, 11.6, 1.0); break;
            case "Obelisk": k.Box("WhiteStone", -3, 0, -3, 3, 2, 3, "d"); double[][] o = { V(-1.6, 2, 1.6), V(1.6, 2, 1.6), V(1.6, 2, -1.6), V(-1.6, 2, -1.6) }; for (int i = 0; i < 4; i++) { double[] a = o[i], b = o[(i + 1) % 4]; k.Face("WhiteStone", a, b, V(b[0] * 0.55, 30, b[2] * 0.55), V(a[0] * 0.55, 30, a[2] * 0.55)); k.Face(CityKit.Brass, V(a[0] * 0.55, 30, a[2] * 0.55), V(b[0] * 0.55, 30, b[2] * 0.55), V(0, 33, 0)); } break;
            case "GreatDome": k.Tube("WhiteStone", V(0, 0, 0), V(0, 12, 0), 14, 14, 24, false); for (int i = 0; i < 12; i++) { double g = i * Math.PI / 6; k.Tube("WhiteStone", V(Math.Cos(g) * 14.6, 0, Math.Sin(g) * 14.6), V(Math.Cos(g) * 14.6, 12, Math.Sin(g) * 14.6), 0.7, 0.6, 8, false); } k.Tube(CityKit.Brass, V(0, 12, 0), V(0, 13, 0), 15.6, 15.6, 24, true); Dome(k, CityKit.Copper, 0, 13, 0, 14.4, 13, 24); k.Tube("WhiteStone", V(0, 25.6, 0), V(0, 30, 0), 2.2, 2.0, 12, true); Dome(k, CityKit.Brass, 0, 30, 0, 2.3, 2.4, 12); k.Bar(CityKit.Brass, V(0, 32, 0), V(0, 38, 0), 0.3); break;
            case "Telescope": k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 2, 0), 3, 2.4, 16, true); foreach (double u in new double[] { -1.7, 1.7 }) k.Box(CityKit.Petrol, u - 0.35, 2, -0.8, u + 0.35, 7, 0.8, "d"); k.Tube(CityKit.Brass, V(0, 3.5, -5), V(0, 10.5, 7), 1.0, 1.35, 16, true); foreach (double t in new double[] { 0.15, 0.5, 0.85 }) k.Tube(CityKit.Copper, V(0, 3.5 + 7 * t, -5 + 12 * t), V(0, 3.7 + 7 * t, -4.6 + 12 * t), 1.15 + 0.3 * t, 1.15 + 0.3 * t, 16, true); break;
            case "BookShelf": Shelves(k, 9, 14, delegate(double u, double v) { for (int i = 0; i < 4; i++) { k.Colour(new string[] { "#7a2f2a", "#1f4f53", "#8a6a34", "#4a3a5a", "#c9b48a" }[k.Pick(5)]); k.Box(CityKit.Paint, u - 0.6 + i * 0.34, v, -1.3, u - 0.3 + i * 0.34, v + k.Between(1.3, 2.0), -0.3, "db"); } }); break;
            case "Desk": k.Box("WoodDark", -2.6, 0, -1.3, 2.6, 2.7, 1.3, "d"); k.Box("WoodLight", -2.8, 2.7, -1.5, 2.8, 2.95, 1.5); k.Colour("#f3ead6"); k.Box(CityKit.Paint, -1.6, 2.95, -0.6, -0.3, 3.0, 0.8, "d"); k.Colour("#7a2f2a"); k.Box(CityKit.Paint, 0.5, 2.95, -0.7, 1.6, 3.4, 0.5, "d"); k.Tube(CityKit.Brass, V(2.1, 2.95, -0.8), V(2.1, 4.4, -0.8), 0.12, 0.1, 6, false); k.Ball(CityKit.Glow, 2.1, 4.6, -0.8, 0.35, 0.3, 0.35, 8, 5); break;
            case "Orrery": k.Tube(CityKit.Iron, V(0, 0, 0), V(0, 1, 0), 2.4, 1.8, 16, true); k.Bar(CityKit.Brass, V(0, 1, 0), V(0, 7, 0), 0.4); k.Ball(CityKit.Glow, 0, 7.6, 0, 1.0, 1.0, 1.0, 12, 8); for (int i = 0; i < 4; i++) { double g = i * 1.9, r = 2.4 + i * 1.2; k.F = new KitFrame(0, 7.6, 0, V(0, 0, -1), V(0, 1, 0)); k.Ring(CityKit.Brass, 0, 0, r - 0.06, r + 0.06, -0.05, 0.05, 0, 360, 24, 1); k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Colour(new string[] { "#c9785a", "#5f9ab0", "#e8c25a", "#8fa88a" }[i]); k.Ball(CityKit.Paint, Math.Cos(g) * r, 7.6, Math.Sin(g) * r, 0.35 + i * 0.08, 0.35 + i * 0.08, 0.35 + i * 0.08, 9, 6); } break;
            case "Banner": k.Bar(CityKit.Brass, V(-1.8, 0, 0), V(1.8, 0, 0), 0.2); k.Colour("#1f5f63"); k.Box(CityKit.Paint, -1.5, -9, -0.06, 1.5, 0, 0.06); k.Colour("#e8c98a"); k.Box(CityKit.Paint, -1.5, -8.4, -0.08, 1.5, -8.0, 0.08); k.Ring(CityKit.Brass, 0, -3.6, 0.7, 1.0, -0.1, 0.1, 0, 360, 16, 1); break;
            // one of a kind
            case "WindlassHead": k.Box("BrickCream", -6, 0, -6, 6, 9, 6, "dt"); for (int side = 0; side < 4; side++) { k.F = KitFrame.Facing(0, 0, 0, side * 90, false); Pane(k, -3.4, -1.0, 2, 6.6, 6, "WindowLit_A"); Pane(k, 1.0, 3.4, 2, 6.6, 6, "WindowLit_C"); } k.F = KitFrame.Facing(0, 0, 0, 0, false); k.Box(CityKit.Stone, -6.6, 9, -6.6, 6.6, 10, 6.6); Spire(k, 0, 10, 0, 6.6, 12); VaneOn(k, 0, 25, 0, 1.4); k.Bar(CityKit.Petrol, V(6, 5, 0), V(20, 8, 0), 0.8); k.Bar(CityKit.Petrol, V(6, 0.6, 0), V(16, 7, 0), 0.5); Wheel(k, 19, 6.2, 0, 2, 6, CityKit.Brass); break;
            case "RooflightHead": k.Box("BrickCream", -6, 0, -6, 6, 14, 6, "dt"); k.Box(CityKit.Stone, -6.5, 13.4, -6.5, 6.5, 14.6, 6.5); for (int side = 0; side < 4; side++) { k.F = KitFrame.Facing(0, 0, 0, side * 90, false); k.Clock(0, 8.4, 6.1, 3.2, 10.2, 0.5); } k.F = KitFrame.Facing(0, 0, 0, 0, false); for (int i = 0; i < 8; i++) { double g = i * Math.PI / 4 + Math.PI / 8; k.Bar(CityKit.Petrol, V(Math.Cos(g) * 4.4, 14.6, Math.Sin(g) * 4.4), V(Math.Cos(g) * 4.4, 22, Math.Sin(g) * 4.4), 0.5); } k.Tube(CityKit.Glow, V(0, 15, 0), V(0, 20, 0), 1.4, 1.4, 12, true); k.Tube(CityKit.Copper, V(0, 22, 0), V(0, 23, 0), 5.4, 5.4, 16, true); Dome(k, "RoofMetal", 0, 23, 0, 5.2, 6, 16); VaneOn(k, 0, 28.8, 0, 1.3); break;
            case "CisternTank": foreach (double u in new double[] { -5, 5 }) foreach (double w in new double[] { -5, 5 }) k.Bar(CityKit.Petrol, V(u * 1.15, 0, w * 1.15), V(u * 0.9, 16, w * 0.9), 0.8); foreach (double w in new double[] { -5, 5 }) { k.Bar(CityKit.Petrol, V(-5.5, 1, w), V(4.6, 15, w), 0.3); k.Bar(CityKit.Petrol, V(5.5, 1, w), V(-4.6, 15, w), 0.3); } k.Tube(CityKit.Wood, V(0, 16, 0), V(0, 29, 0), 7.2, 7.2, 20, false); for (int i = 0; i < 4; i++) k.Tube(CityKit.Copper, V(0, 17 + i * 3.4, 0), V(0, 17.5 + i * 3.4, 0), 7.35, 7.35, 20, false); k.Tube("RoofMetal", V(0, 29, 0), V(0, 34, 0), 7.9, 0.2, 20, false); k.Tube(CityKit.Wood, V(0, 15.6, 0), V(0, 16, 0), 7.2, 7.2, 20, true); k.Tube(CityKit.Copper, V(0, 0, 0), V(0, 16, 0), 0.5, 0.5, 8, false); break;
            default: if (!ThingLow(k, name)) throw new ArgumentException("no thing named " + name); break; // a machine of the lower city, in the materials of this one
        }
    }
}

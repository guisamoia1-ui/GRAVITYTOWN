// MapPlan: the ground plan of the city for the round map of the HUD and for the large plan (CityStreets.luau). It is the
// same list of pieces that the ward plans turn into solid boxes, seen from above, so a street on the map is a street under
// the feet. The founding block and the terminal are drawn by hand at world coordinates: their district files say the same
// thing in a "map" list, { "k": "floor|house|stair|track|rail|lawn|water|cover|span", "y": 0, "r": [x0, z0, x1, z1] } ("h":
// height of a house, "to": the y a stair climbs to). C# 5, .NET Framework only.
//
// floor: paved ground on the rock. span: a bridge or a landing, with air under it. cover: a covered way, where both phases
// are safe, by the street under the roof.
//
// One piece is eight numbers: kind, y, rise, x, z, half width, half depth, turn (degrees, clockwise seen from above, -45..45).
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public static class MapPlan
{
    const int Floor = 1, House = 2, Stair = 3, Track = 4, Rail = 5, Lawn = 6, Water = 7, Cover = 8, Span = 9, Ground = 10; // Ground: open country
    static readonly string[] Names = { "", "floor", "house", "stair", "track", "rail", "lawn", "water", "cover", "span" };
    const double Headroom = 11; // studs from the street to the roof of a covered way, about
    const double Least = 1.2; // studs: thinner than this is a kerb or a counter, not a place
    const string HomeWard = "CLOCKGATE"; // HomeWard.luau: the block of the district files

    static string N(double v) { return Math.Round(v, 1).ToString("0.#", CultureInfo.InvariantCulture); }

    static void Add(StringBuilder s, int kind, double y, double rise, double x, double z, double hx, double hz, double turn)
    {
        while (turn > 45) { turn -= 90; double t = hx; hx = hz; hz = t; }
        while (turn <= -45) { turn += 90; double t = hx; hx = hz; hz = t; }
        double[] row = { kind, y, rise, x, z, hx, hz, turn };
        foreach (double v in row) s.Append(N(v) == "-0" ? "0" : N(v)).Append(", ");
    }

    // One ward: floors, stairs and houses, in that order, so that what is drawn last lies on top.
    static string Ward(WardPlan plan)
    {
        StringBuilder floors = new StringBuilder(), stairs = new StringBuilder(), covers = new StringBuilder(), houses = new StringBuilder();
        foreach (WardPiece p in plan.Pieces)
        {
            if (Math.Min(p.X, p.Z) < Least) continue;
            double turn = Math.Atan2(p.F.R[2], p.F.R[0]) * 180 / Math.PI, y = p.F.O[1];
            if (p.Kind == "FLOOR") Add(floors, p.Look == "lawn" ? Lawn : plan.Open && (p.More == null || !p.More.ContainsKey("rock")) ? Span : Floor, y + p.Y, 0, p.F.O[0], p.F.O[2], p.X, p.Z, turn);
            else if (p.Kind == "DRAW" && p.Look == "water") Add(floors, Water, y + p.Y, 0, p.F.O[0], p.F.O[2], p.X, p.Z, turn);
            else if (p.Kind == "ROOF" && plan.Open && p.Look != "riser" && p.Look != "tower" && p.Look != "room" && Math.Min(p.X, p.Z) > 2)
            {
                double flat = Math.Sqrt(p.F.W[0] * p.F.W[0] + p.F.W[2] * p.F.W[2]), climb = Math.Abs(p.F.W[1]) * 2 * p.Z;
                Add(covers, Cover, y - p.Y - Headroom - climb / 2, climb, p.F.O[0], p.F.O[2], p.X, p.Z * flat, turn);
            }
            else if (p.Kind == "ZONE" && !plan.Open && p.Y < 12) Add(covers, Cover, y - p.Y + 1, 0, p.F.O[0], p.F.O[2], p.X, p.Z, turn);
            else if (p.Kind == "RAMP")
            {
                double flat = Math.Sqrt(p.F.W[0] * p.F.W[0] + p.F.W[2] * p.F.W[2]), climb = Math.Abs(p.Tall); // its long side leans
                Add(stairs, Stair, y - climb / 2, climb, p.F.O[0], p.F.O[2], p.X, p.Z * flat, turn);
            }
            else if (p.Kind == "HOUSE" || p.Kind == "BOX" && (p.Look == "storey" || p.Look == "block"))
                Add(houses, House, y - p.Y, p.Y * 2, p.F.O[0], p.F.O[2], p.X, p.Z, turn);
        }
        return floors.Append(stairs).Append(covers).Append(houses).ToString();
    }

    // The "map" list of one district file, or nothing when it has none.
    static string District(string path)
    {
        JavaScriptSerializer json = new JavaScriptSerializer(); json.MaxJsonLength = int.MaxValue; object list;
        Dictionary<string, object> file = (Dictionary<string, object>)json.DeserializeObject(File.ReadAllText(path, Encoding.UTF8));
        if (!file.TryGetValue("map", out list)) return "";
        StringBuilder[] layers = { new StringBuilder(), new StringBuilder(), new StringBuilder(), new StringBuilder(), new StringBuilder() }; object zones;
        if (file.TryGetValue("stableZones", out zones)) foreach (object item in (object[])zones)
            {
                Dictionary<string, object> o = (Dictionary<string, object>)item; object[] c = (object[])o["position"], d = (object[])o["size"]; Func<object, double> v = delegate(object n) { return Convert.ToDouble(n, CultureInfo.InvariantCulture); };
                Add(layers[3], Cover, Math.Round(v(c[1]) - v(d[1]) / 2), 0, v(c[0]), v(c[2]), v(d[0]) / 2, v(d[2]) / 2, 0);
            }
        foreach (object item in (object[])list)
        {
            Dictionary<string, object> o = (Dictionary<string, object>)item; string name = WardPlan.Str(o, "k", "");
            int kind = Array.IndexOf(Names, name);
            if (kind < 1) throw new InvalidDataException(Path.GetFileName(path) + ": the map has no \"" + name + "\"");
            object[] r = (object[])o["r"]; double[] v = new double[4]; for (int i = 0; i < 4; i++) v[i] = Convert.ToDouble(r[i], CultureInfo.InvariantCulture);
            double y = WardPlan.Num(o, "y", 0), rise = kind == House ? WardPlan.Num(o, "h", 24) : 0;
            if (kind == Stair) { double to = WardPlan.Num(o, "to", y); rise = Math.Abs(to - y); y = Math.Min(y, to); }
            Add(layers[kind == House ? 4 : kind == Stair ? 1 : kind == Track ? 2 : kind == Rail || kind == Cover ? 3 : 0], kind, y, rise, (v[0] + v[2]) / 2, (v[1] + v[3]) / 2, Math.Abs(v[2] - v[0]) / 2, Math.Abs(v[3] - v[1]) / 2, 0);
        }
        StringBuilder all = new StringBuilder(); foreach (StringBuilder layer in layers) all.Append(layer); return all.ToString();
    }

    // The whole module. `wards` and `districts` are the paths of the plans; WardPlan.Houses must be loaded (OldUptown.LoadKit).
    public static string CityStreets(string[] wards, string[] districts)
    {
        StringBuilder s = new StringBuilder("--!strict\n-- Generated by tools/build-art.ps1 (MapPlan.cs) from the plans in src/gt002/art. Change the plans, not this file.\n-- kind, y, rise, x, z, half width, half depth, turn\nreturn {\n");
        StringBuilder home = new StringBuilder(); foreach (string path in districts) home.Append(District(path));
        string isle = wards.Length > 0 ? Path.GetDirectoryName(Path.GetDirectoryName(Path.GetFullPath(wards[0]))) : null; bool land = isle != null && File.Exists(Path.Combine(isle, "isle.json")), done = false;
        if (land) Line(s, "GROUND", Country(Isle.Of(isle)));
        foreach (string path in wards) { WardPlan plan = WardPlan.Load(path); bool first = plan.Id == HomeWard; done |= first; Line(s, plan.Id, (first ? home.ToString() : "") + Ward(plan)); }
        if (!done) Line(s, HomeWard, home.ToString());
        return s.Append("}\n").ToString();
    }
    // The open country of the island: grass and rock as few large boxes, and its lakes and rivers.
    static string Country(Isle isle)
    {
        StringBuilder s = new StringBuilder(); Boxes(s, isle, 4, Ground, delegate(int c) { return isle.Land[c]; }); Boxes(s, isle, 2, Water, delegate(int c) { return isle.Land[c] && isle.Wet[c] == 1; }); return s.ToString();
    }
    static void Boxes(StringBuilder s, Isle isle, int step, int kind, Func<int, bool> on)
    {
        int nx = isle.NX / step, nz = isle.NZ / step; bool[] used = new bool[nx * nz]; Func<int, int, bool> at = delegate(int i, int k) { return i < nx && k < nz && !used[k * nx + i] && on((k * step + step / 2) * isle.NX + i * step + step / 2); }; double size = Isle.Cell * step;
        for (int k = 0; k < nz; k++) for (int i = 0; i < nx; i++)
            {
                if (!at(i, k)) continue; int wide = 1, deep = 1; while (at(i + wide, k)) wide++; for (; ; deep++) { bool all = true; for (int q = 0; q < wide && all; q++) all = at(i + q, k + deep); if (!all) break; }
                for (int b = 0; b < deep; b++) for (int a = 0; a < wide; a++) used[(k + b) * nx + i + a] = true; int mid = Math.Min(isle.NZ - 1, (k + deep / 2) * step) * isle.NX + Math.Min(isle.NX - 1, (i + wide / 2) * step);
                Add(s, kind, kind == Water ? isle.WaterY[mid] : isle.Height[mid], 0, isle.X0 + (i + wide / 2.0) * size, isle.Z0 + (k + deep / 2.0) * size, wide * size / 2, deep * size / 2, 0);
            }
    }
    static void Line(StringBuilder s, string id, string numbers) { s.Append("\t").Append(id).Append(" = { ").Append(numbers.TrimEnd(' ', ',')).Append(" },\n"); }
}

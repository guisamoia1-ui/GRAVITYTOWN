// Preview: puts models, wards and districts before the lens of Raster.cs. Used by tools/look-art.ps1 only.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public static class Preview
{
    static readonly double[] One = { 1, 1, 1 };
    static double[] Row(object v) { object[] a = (object[])v; double[] r = new double[a.Length]; for (int i = 0; i < r.Length; i++) r[i] = Convert.ToDouble(a[i], CultureInfo.InvariantCulture); return r; }
    public static void Run(string root, Dictionary<string, RasterLook> looks, string file, string[] modules, string[] wards, string[] compositions, bool districts, bool far, bool rock, double[] eye, double[] to, double field, int wide, int high, double shade, double cell, int columns, string shots)
    {
        Raster r = new Raster(); Dictionary<string, CityKit> known = new Dictionary<string, CityKit>();
        Func<string, RasterLook> look = delegate(string name) { RasterLook l; if (looks.TryGetValue(name, out l)) return l; return new RasterLook { R = 255, G = 255, B = 255 }; };
        Func<string, CityKit> module = delegate(string name) { CityKit k; if (!known.TryGetValue(name, out k)) { k = Array.IndexOf(OldUptown.Equipment, name) >= 0 ? OldUptown.DrawEquipment(name) : OldUptown.Module(name); known[name] = k; } return k; };
        if (modules != null && modules.Length > 0)
        {
            int rows = (modules.Length + columns - 1) / columns; CityKit floor = new CityKit(); floor.Colour("#b9b2a4"); floor.Face("Paint", new double[] { -cell, 0, rows * cell * 1.3 }, new double[] { columns * cell, 0, rows * cell * 1.3 }, new double[] { columns * cell, 0, -cell }, new double[] { -cell, 0, -cell }); r.Add(floor, look, new double[] { 0, 0, 0 }, 0, One);
            for (int i = 0; i < modules.Length; i++) { CityKit k = module(modules[i]); int n = 0; foreach (GltfMesh m in k.Meshes.Values) n += m.Triangles.Count; Console.WriteLine(modules[i] + " " + n + " triangles, " + k.Meshes.Count + " meshes"); r.Add(k, look, new double[] { i % columns * cell, 0, i / columns * cell * 1.3 }, 0, One); }
            if (eye == null) { double w = columns * cell; eye = new double[] { w / 2 - cell / 2, w * 0.55 + 20, rows * cell * 1.3 + w * 0.55 }; to = new double[] { w / 2 - cell / 2, 6, (rows - 1) * cell * 0.65 }; }
        }
        if (districts) foreach (string path in Directory.GetFiles(Path.Combine(root, "src/gt002/art/districts"), "*.json"))
            {
                JavaScriptSerializer json = new JavaScriptSerializer(); json.MaxJsonLength = int.MaxValue; Dictionary<string, object> d = (Dictionary<string, object>)json.DeserializeObject(File.ReadAllText(path, Encoding.UTF8));
                foreach (object item in (object[])d["placements"])
                {
                    Dictionary<string, object> p = (Dictionary<string, object>)item; string asset = (string)p["asset"]; CityKit k; if (!known.TryGetValue(asset, out k)) { try { k = OldUptown.Build(asset); } catch (Exception) { k = null; } known[asset] = k; }
                    if (k == null) continue; double s = WardPlan.Num(p, "scale", 1); r.Add(k, look, Row(p["position"]), WardPlan.Num(p, "yaw", 0), new double[] { s, s, s });
                }
            }
        if (compositions != null) foreach (string name in compositions) r.Add(OldUptown.Build(name), look, new double[] { 0, 0, 0 }, 0, One);
        if (wards != null) foreach (string id in wards)
            {
                WardPlan plan = WardPlan.Load(Path.Combine(root, "src/gt002/art/wards/" + id.ToLowerInvariant().Replace('_', '-') + ".json"));
                if (far) { r.Add(OldUptown.Silhouette(plan), look, new double[] { 0, 0, 0 }, 0, One); continue; }
                r.Add(OldUptown.Shell(plan), look, new double[] { 0, 0, 0 }, 0, One);
                foreach (WardModule m in plan.Modules) if (!m.Live) r.Add(module(m.Name), look, m.P, m.Yaw, m.S);
            }
        if (rock)
        {
            List<WardPlan> open = new List<WardPlan>(), others = new List<WardPlan>(); foreach (string path in Directory.GetFiles(Path.Combine(root, "src/gt002/art/wards"), "*.json")) { WardPlan plan = WardPlan.Load(path); (plan.Open ? open : others).Add(plan); }
            others.RemoveAll(delegate(WardPlan p) { return p.District != "THE_DIVIDE" && !p.Below; }); System.Diagnostics.Stopwatch clock = System.Diagnostics.Stopwatch.StartNew(); Rock mass = Rock.Grow(root, open, others); CityKit k = new CityKit(); mass.Draw(k); r.Add(k, look, new double[] { 0, 0, 0 }, 0, One);
            Console.WriteLine(string.Format("rock: {0} x {1} x {2} cubes, {3} solid, {4} bytes, {5} ms", mass.NX, mass.NY, mass.NZ, mass.Solid, mass.SmoothGrid().Length, clock.ElapsedMilliseconds));
        }
        Console.WriteLine(r.Triangles + " triangles");
        List<string> all = new List<string>(); if (shots != null && shots != "") all.AddRange(File.ReadAllLines(shots)); else all.Add("");
        foreach (string line in all)
        {
            string target = file; if (line != "") { string[] t = line.Split(' '); if (t.Length < 7) continue; double[] n = new double[t.Length]; for (int i = 1; i < t.Length; i++) n[i] = double.Parse(t[i], CultureInfo.InvariantCulture); target = Path.Combine(file, t[0] + ".jpg"); eye = new double[] { n[1], n[2], n[3] }; to = new double[] { n[4], n[5], n[6] }; if (t.Length > 7) field = n[7]; }
            r.Draw(target, eye, to, field, wide, high, shade);
        }
    }
}

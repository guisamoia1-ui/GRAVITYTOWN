// Coarse: the same shape with fewer triangles, for whoever stands further away (GT-RESET-03, phase D). All points of one small
// cube become one point, so walls stay closed and the outline keeps its place to less than half a cube; what becomes a line
// goes away. Colours, which carry the contact shadows, are averaged for each side of a surface. C# 5, .NET Framework only.
using System;
using System.Collections.Generic;

public static class Coarse
{
    const string Suffix = "Mid";
    // The middle distance is for houses and landmarks; street furniture and trees have their own two shapes.
    public static string MidOf(string name) { return Villa.Kinds.ContainsKey(name) || Array.IndexOf(Grand, name) >= 0 ? name + Suffix : null; }
    static readonly string[] Grand = { "WhitePalace", "GlobeTower", "GravityCrane", "InstitutePortal", "GardenHouse", "WaterMill", "WorksShed", "CableWorks", "DyeYard", "GreatGlasshouse", "GlassDome", "Observatory", "Hangar", "RailStation", "OrbitFountain", "LowerGallery", "Institute", "InstituteHall", "InstituteDecks" };
    // Rock and houses also have their simplest shape (<Name>.far) for the far end of a large ward.
    public static bool HasEnd(string name) { return (Villa.Kinds.ContainsKey(name) || name.StartsWith("Cliff") || name.StartsWith("RockIslet") || name.StartsWith("Hill") || name == "WindmillSmall" || name == "BeaconPillar") && Blend.HasFar(name); }
    public static bool Is(string name) { return name.EndsWith(Suffix) && MidOf(name.Substring(0, name.Length - Suffix.Length)) != null; }
    public static string From(string name) { return name.Substring(0, name.Length - Suffix.Length); }
    // How large the cubes are: nobody comes nearer to these shapes than WardArt.MID_STUDS.
    public static double Cube(string name) { return name.StartsWith("Institute") ? 1.6 : Villa.Kinds.ContainsKey(name) ? 0.75 : 0.9; }
    // The trees on a hill in another ward are half as fine as those at the end of one's own street.
    public static double Beyond(string name) { return name == "WildCypress" || name == "TreeCypress" ? 2.4 : name.StartsWith("Wild") || name.StartsWith("Tree") ? 4 : 0; }

    public static CityKit Of(CityKit from, double cube) { CityKit k = new CityKit(); foreach (KeyValuePair<string, GltfMesh> e in from.Meshes) { GltfMesh m = Of(e.Value, cube); if (m.Triangles.Count > 0) k.Meshes[e.Key] = m; } return k; }

    public static GltfMesh Of(GltfMesh from, double cube)
    {
        int count = from.Positions.Count; int[] cell = new int[count], side = new int[count]; Dictionary<string, int> cells = new Dictionary<string, int>(), sides = new Dictionary<string, int>(); List<double[]> middle = new List<double[]>(), sum = new List<double[]>(); List<int> first = new List<int>(), of = new List<int>();
        bool[] used = new bool[count]; foreach (int[] t in from.Triangles) foreach (int v in t) used[v] = true;
        for (int i = 0; i < count; i++)
        {
            if (!used[i]) continue; float[] p = from.Positions[i], n = from.Normals[i]; string at = Math.Round(p[0] / cube) + "," + Math.Round(p[1] / cube) + "," + Math.Round(p[2] / cube); int c; if (!cells.TryGetValue(at, out c)) { c = middle.Count; cells[at] = c; middle.Add(new double[4]); }
            double[] m = middle[c]; m[0] += p[0]; m[1] += p[1]; m[2] += p[2]; m[3]++; cell[i] = c; string way = c + "/" + Math.Round(n[0] * 1.4) + "," + Math.Round(n[1] * 1.4) + "," + Math.Round(n[2] * 1.4); int s; if (!sides.TryGetValue(way, out s)) { s = sum.Count; sides[way] = s; sum.Add(new double[8]); first.Add(i); of.Add(c); }
            double[] q = sum[s]; q[0] += n[0]; q[1] += n[1]; q[2] += n[2]; q[3]++; if (from.HasColor) { byte[] k = from.Colors[i]; for (int a = 0; a < 4; a++) q[4 + a] += k[a]; } side[i] = s;
        }
        GltfMesh to = new GltfMesh(); to.HasColor = from.HasColor; to.HasAlpha = from.HasAlpha;
        for (int s = 0; s < sum.Count; s++)
        {
            double[] q = sum[s], m = middle[of[s]]; double l = Math.Sqrt(q[0] * q[0] + q[1] * q[1] + q[2] * q[2]); to.Positions.Add(new float[] { (float)(m[0] / m[3]), (float)(m[1] / m[3]), (float)(m[2] / m[3]) });
            to.Normals.Add(l > 1e-6 ? new float[] { (float)(q[0] / l), (float)(q[1] / l), (float)(q[2] / l) } : from.Normals[first[s]]); to.Uvs.Add(from.Uvs[first[s]]); if (from.HasColor) to.Colors.Add(new byte[] { (byte)(q[4] / q[3]), (byte)(q[5] / q[3]), (byte)(q[6] / q[3]), (byte)(q[7] / q[3]) });
        }
        HashSet<string> seen = new HashSet<string>();
        foreach (int[] t in from.Triangles)
        {
            int a = cell[t[0]], b = cell[t[1]], c = cell[t[2]]; if (a == b || b == c || a == c) continue; int[] r = { side[t[0]], side[t[1]], side[t[2]] };
            string name = a < b && a < c ? a + "," + b + "," + c : b < c ? b + "," + c + "," + a : c + "," + a + "," + b; if (seen.Add(name)) to.Triangles.Add(r);
        }
        return to;
    }
}

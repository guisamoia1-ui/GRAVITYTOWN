// sky_noise: one 256^3 tile of noise. R, G, B: round bumps (the caps of a crowd of spheres) in three sizes, 8, 17 and 37 to
// the side; A: soft gradient noise in four octaves.

uvec3 mixUp(uvec3 v)
{
  v = v * 1664525u + 1013904223u;
  v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
  v ^= v >> 16u;
  v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
  return v;
}

vec3 hash3(ivec3 c, int period, uint seed)
{
  ivec3 w = (c + period) % period; // the remainder of a negative number is anybody's guess
  return vec3(mixUp(uvec3(w) + uvec3(seed, seed * 7u, seed * 13u))) / 4294967295.0;
}

float bumps(vec3 at, int period, uint seed)
{
  vec3 p = at * float(period);
  ivec3 c = ivec3(floor(p));
  vec3 f = p - vec3(c);
  float nearest = 9.0;
  for (int z = -1; z <= 1; z++)
    for (int y = -1; y <= 1; y++)
      for (int x = -1; x <= 1; x++) {
        ivec3 o = ivec3(x, y, z);
        vec3 h = hash3(c + o, period, seed);
        vec3 r = vec3(o) + 0.08 + 0.84 * h - f;
        nearest = min(nearest, dot(r, r));
      }
  return clamp(1.0 - nearest, 0.0, 1.0);
}

float gradient(vec3 at, int period, uint seed)
{
  vec3 p = at * float(period);
  ivec3 c = ivec3(floor(p));
  vec3 f = p - vec3(c);
  vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  float sum = 0.0;
  for (int i = 0; i < 8; i++) {
    ivec3 o = ivec3(i & 1, (i >> 1) & 1, (i >> 2) & 1);
    vec3 g = hash3(c + o, period, seed) * 2.0 - 1.0;
    vec3 w = mix(1.0 - u, u, vec3(o));
    sum += dot(g, f - vec3(o)) * w.x * w.y * w.z;
  }
  return sum;
}

void main()
{
  ivec3 cell = ivec3(gl_GlobalInvocationID) + ivec3(0, 0, slice);
  vec3 at = (vec3(cell) + 0.5) / 256.0;
  float soft = 0.0, weight = 0.55;
  int period = 5;
  for (int i = 0; i < 4; i++) {
    soft += gradient(at, period, uint(40 + i)) * weight;
    weight *= 0.5;
    period *= 2;
  }
  imageStore(tile, cell, vec4(bumps(at, 8, 1u), bumps(at, 17, 2u), bumps(at, 37, 3u), clamp(0.5 + soft * 0.9, 0.0, 1.0)));
}

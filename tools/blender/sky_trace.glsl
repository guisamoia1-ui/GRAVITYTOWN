// sky_trace: follows light through the clouds of the place that sky.py composes, one path per pixel and pass. Lengths are the
// units of that place, the eye is at 0, y is up, the axes are those of the game. Light is linear; a white wall in the sun is 1.
//
// A cloud is a heap of balls (a distance, baked by sky_volume) that swells and creases by several sizes of round bumps, dense
// right behind its skin. The light in it is not guessed: a path scatters from droplet to droplet until it finds the sky, and at
// each droplet the sun is asked for. That is where the white, the blue shade and the golden rims come from.

const vec3 SUN = vec3(-0.420725, 0.661139, 0.621070);
const vec3 SUNLIGHT = vec3(1.0, 0.935, 0.80) * 2.75;
const float FAR = 1100.0;
const float SEA_TOP = 18.0;   // of the volume of the sea, over its foot
const int SCATTERINGS = 90;
const vec3 SHADE = vec3(0.12, 0.155, 0.235); // no fold is darker than the blue of the boards
const vec3 KEPT = vec3(0.9915, 0.994, 0.9972);

// The sampler repeats along two axes only: the third is wrapped here, and the volume ends with a copy of its first slice.
vec4 noisy(vec3 a) { return textureLod(noise, vec3(a.xy, (fract(a.z - 0.5 / 256.0) * 256.0 + 0.5) / 257.0), 0.0); }

int act[10];
vec2 span[10];
int acts = 0;

uvec4 luck;

float random()
{
  luck = luck * 1664525u + 1013904223u;
  luck.x += luck.y * luck.w; luck.y += luck.z * luck.x; luck.z += luck.x * luck.y; luck.w += luck.y * luck.z;
  luck ^= luck >> 16u;
  luck.x += luck.y * luck.w; luck.y += luck.z * luck.x; luck.z += luck.x * luck.y; luck.w += luck.y * luck.z;
  return float(luck.x >> 8u) / 16777216.0;
}

vec4 one(int i, int k) { return texelFetch(things, ivec2(k, i), 0); }
float ramp(float a, float b, float x) { return smoothstep(a, b, x); }

// ---------------------------------------------------------------------------------------------------- the air

// The light that the picture shows as this colour, once `develop` in sky.py has bent it.
vec3 srgb(float r, float g, float b)
{
  vec3 y = pow((vec3(r, g, b) / 255.0 + 0.055) / 1.055, vec3(2.4));
  vec3 bent = KNEE - (TOP - KNEE) * log(max(1.0 - (y - KNEE) / (TOP - KNEE), vec3(0.02)));
  return mix(y, bent, step(vec3(KNEE), y));
}

vec3 air(vec3 dir)
{
  float h = dir.y;
  float toSun = dot(normalize(dir.xz + 1e-5), normalize(SUN.xz)) * 0.5 + 0.5; // 1 under the sun, 0 opposite
  vec3 gold = mix(srgb(243.0, 246.0, 238.0), srgb(254.0, 247.0, 227.0), toSun);
  if (h < 0.0) { // under the horizon the depth of the world
    vec3 near = mix(srgb(206.0, 230.0, 240.0), srgb(236.0, 236.0, 226.0), toSun);
    vec3 c = mix(gold, near, ramp(0.02, 0.09, -h));
    c = mix(c, srgb(134.0, 188.0, 236.0), ramp(0.06, 0.24, -h));
    c = mix(c, srgb(76.0, 132.0, 210.0), ramp(0.18, 0.5, -h));
    return mix(c, srgb(50.0, 96.0, 176.0), ramp(0.44, 0.96, -h));
  }
  vec3 c = srgb(58.0, 104.0, 180.0);
  c = mix(srgb(72.0, 124.0, 202.0), c, ramp(0.42, 0.95, h));
  c = mix(srgb(104.0, 158.0, 224.0), c, ramp(0.2, 0.55, h));
  c = mix(srgb(148.0, 198.0, 238.0), c, ramp(0.075, 0.31, h));
  c = mix(mix(srgb(170.0, 221.0, 241.0), srgb(194.0, 229.0, 236.0), toSun), c, ramp(0.035, 0.165, h));
  return mix(gold, c, ramp(-0.03, 0.075, h));
}

vec3 aroundSun(vec3 dir, vec3 c)
{
  float s = max(dot(dir, SUN), 0.0);
  c = mix(c, srgb(140.0, 194.0, 240.0), 0.42 * pow(s, 9.0));
  c = mix(c, srgb(236.0, 240.0, 232.0), 0.55 * pow(s, 70.0));
  return mix(c, srgb(255.0, 249.0, 226.0) * 1.15, 0.9 * pow(s, 800.0));
}

float soft(vec2 q, float w) { return noisy(vec3(q, w)).a; }

// Brushed ice high up: long fibres that curl where they fall, in a few fields and not everywhere.
float fibres(vec2 q, float w)
{
  float slow = soft(q * 0.0009, w) - 0.5, slower = soft(q * 0.00042 + 0.3, w + 0.4) - 0.5;
  float turn = 0.62 + 0.7 * slower;
  vec2 along = vec2(cos(turn), sin(turn)), across = vec2(-along.y, along.x);
  vec2 v = q + along * slow * 40.0 + across * (slow * 14.0 + slower * 90.0);
  float a = dot(v, along), b = dot(v, across);
  float field = soft(vec2(a * 0.0011, b * 0.0021), w + 0.13) * 0.62 + soft(vec2(a * 0.0034, b * 0.0072), w + 0.57) * 0.38;
  float hair = soft(vec2(a * 0.0021, b * 0.019), w + 0.21) * 0.42 + soft(vec2(a * 0.0048, b * 0.061), w + 0.43) * 0.31
    + soft(vec2(a * 0.0105, b * 0.17), w + 0.91) * 0.18 + soft(vec2(a * 0.031, b * 0.44), w + 0.05) * 0.09;
  float body = ramp(0.51, 0.78, field);
  return body * (0.42 * body + 0.58 * ramp(0.28, 0.84, hair + 0.45 * (field - 0.52)));
}

vec3 ice(vec3 dir, vec3 back)
{
  if (dir.y < 0.05) return back;
  vec2 q = dir.xz / (dir.y + 0.06) * 190.0;
  float c = 0.44 * fibres(q + vec2(210.0, -130.0), 0.0);
  c = 1.0 - (1.0 - c) * (1.0 - 0.34 * fibres(q * 1.45 + vec2(-905.0, 377.0), 0.37));
  c *= ramp(0.1, 0.34, dir.y);
  float s = max(dot(dir, SUN), 0.0);
  vec3 light = mix(srgb(224.0, 239.0, 254.0), srgb(255.0, 250.0, 236.0), pow(s, 3.0)) * (1.0 + 0.3 * pow(s, 12.0));
  return mix(back, light, c);
}

// ---------------------------------------------------------------------------------------------------- bodies
// 0 and up: a cloud of the list. -1: the sea. -2: a second sea, far under the first.

const float SEA_BUMP = 1.9, LOW_BUMP = 2.8;

float bumpOf(int i) { return i == -1 ? SEA_BUMP : i == -2 ? LOW_BUMP : one(i, 2).w; }

float relief(vec3 p, float size, float px, out float wisp)
{
  vec3 a = p / (8.0 * size);
  vec4 broad = noisy(a * 0.37 + 0.37);
  wisp = broad.a;
  a += (vec3(broad.a, noisy(a * 0.41 + 0.71).a, 1.0 - broad.a) - 0.5) * 0.07;
  vec4 n = noisy(a);
  float strong = 0.55 + 0.9 * ramp(0.3, 0.7, wisp); // here a rough head, there a calm flank
  float d = (n.r - 0.62) * 0.5 * strong + (0.5 - broad.a) * 0.9;
  d += (n.g - 0.62) * 0.33 * strong * ramp(3.0, 8.0, size * 0.47 / px);
  d += (n.b - 0.62) * 0.17 * ramp(3.0, 8.0, size * 0.216 / px);
  float fine = ramp(3.0, 8.0, size * 0.092 / px);
  if (fine > 0.0) {
    vec4 m = noisy(a.yzx * 5.1 + 0.19);
    d += ((m.g - 0.62) * 0.085 + (m.b - 0.62) * 0.045 * ramp(3.0, 8.0, size * 0.042 / px)) * fine;
  }
  return d * size;
}

float seaOf(vec3 p, float foot, float scale, vec2 where)
{
  vec3 q = vec3(p.x, p.y - foot, p.z) / scale;
  float over = max(max(q.y - SEA_TOP + 0.3, 0.3 - q.y), 0.0);
  vec3 u = vec3(q.x / SEA_SIDE, clamp(q.y / SEA_TOP, 0.02, 0.98), q.z / SEA_SIDE);
  float d = textureLod(sea, u.xzy, 0.0).r + over;
  vec4 m = texture(ground, (p.xz + where) / CHART + 0.5);
  return (d + (1.0 - m.r) * 2.6) * scale - m.g;
}

float bodyOf(int i, vec3 p)
{
  if (i == -1) return seaOf(p, -DEEP - 4.0, SEA_SCALE, vec2(0.0));
  if (i == -2) return seaOf(p.zyx + vec3(61.0, 0.0, 37.0), -DEEP * 4.6, 1.2, vec2(260.0, -170.0));
  vec4 at = one(i, 0), turn = one(i, 1), box = one(i, 2);
  vec3 q = (p - at.xyz) / at.w;
  q.xz = vec2(q.x * turn.x - q.z * turn.y, q.x * turn.y + q.z * turn.x);
  vec3 full = box.xyz * vec3(2.0, 1.0, 2.0);
  vec3 u = q / full + vec3(0.5, 0.0, 0.5);
  vec3 c = clamp(u, 0.006, 0.994);
  float outside = length((u - c) * full);
  return (textureLod(bodies, vec3(c.xy, (turn.z + c.z) / float(MODELS)), 0.0).r + outside) * at.w;
}

// How dense cloud i is here, 0 to 1, when its body is `skin` away.
float denseAt(int i, vec3 p, float size, float px, float skin)
{
  if (skin > size * 0.6) return 0.0;
  float base = i < 0 ? -99.0 : one(i, 3).x, up = 1.0, scale = 1.0;
  if (base > -50.0) { // a flat, frayed foot
    scale = one(i, 0).w;
    up = (p.y - one(i, 0).y) / scale - base;
    if (up < -0.12) return 0.0;
  }
  if (skin < -size * 1.1 && up > 0.3) return 1.0;
  float wisp;
  float d = skin - relief(p, size, px, wisp);
  float edge = size * (0.05 + 0.4 * ramp(0.52, 0.8, wisp)) + px * 0.8;
  if (base > -50.0) {
    d = max(d, ((wisp - 0.5) * 0.3 - up) * scale * 0.6);
    edge = mix(edge * 2.2, edge, ramp(0.0, 0.14, up));
  }
  return clamp(-d / edge, 0.0, 1.0);
}

float thickOf(float size, float px) { return min(12.0 / size, 1.6 / px); }

void meet(vec3 o, vec3 d)
{
  acts = 0;
  for (int i = 0; i < count && acts < 10; i++) {
    vec4 at = one(i, 0), turn = one(i, 1), box = one(i, 2);
    float pad = box.w * 0.6;
    vec3 half_ = vec3(box.x * at.w + pad, (box.y * at.w + pad) * 0.5, box.z * at.w + pad);
    vec3 q = o - at.xyz;
    q.xz = vec2(q.x * turn.x - q.z * turn.y, q.x * turn.y + q.z * turn.x);
    q.y -= half_.y;
    vec3 v = d;
    v.xz = vec2(v.x * turn.x - v.z * turn.y, v.x * turn.y + v.z * turn.x);
    vec3 inv = 1.0 / (v + vec3(1e-7));
    vec3 a = -q * inv, b = abs(inv) * half_;
    float t0 = max(max(a.x - b.x, a.y - b.y), max(a.z - b.z, 0.0)), t1 = min(a.x + b.x, min(a.y + b.y, a.z + b.z));
    if (t1 > t0) { act[acts] = i; span[acts] = vec2(t0, t1); acts++; }
  }
}

// What is here: how far one may go without looking again, the densest cloud and how much of it, times its thickness.
void probe(vec3 p, vec3 d, float t, float px, bool withSea, out float next, out float thick, out float most, out int which)
{
  next = 1e4; thick = 0.0; most = 0.0; which = -9;
  for (int j = 0; j < acts; j++) {
    if (t < span[j].x) { next = min(next, span[j].x - t + 1e-3); continue; }
    if (t > span[j].y) continue;
    float size = bumpOf(act[j]), skin = bodyOf(act[j], p);
    if (skin > size * 0.6) { next = min(next, (skin - size * 0.55) * 0.9); continue; }
    float m = thickOf(size, px), v = denseAt(act[j], p, size, px, skin) * m;
    most = max(most, m);
    if (v > thick) { thick = v; which = act[j]; }
  }
  if (!withSea) return;
  for (int i = -1; i >= -2; i--) {
    float foot = i == -1 ? -DEEP - 4.0 : -DEEP * 4.6, top = foot + SEA_TOP * (i == -1 ? SEA_SCALE : 1.2) + 3.7;
    if (p.y > top) { if (d.y < 0.0) next = min(next, (p.y - top) / -d.y + 1e-3); continue; }
    if (p.y < foot) { if (d.y > 0.0) next = min(next, (foot - p.y) / d.y + 1e-3); continue; }
    float size = bumpOf(i), skin = bodyOf(i, p);
    if (skin > size * 0.6) { next = min(next, (skin - size * 0.55) * 0.75); continue; }
    float m = thickOf(size, px), v = denseAt(i, p, size, px, skin) * m;
    most = max(most, m);
    if (v > thick) { thick = v; which = i; }
  }
}

// Flies until a droplet is met. False: out into the sky.
bool fly(vec3 o, vec3 d, float cone, float start, bool withSea, int looks, out float t, out int which)
{
  t = 0.0;
  meet(o, d);
  float reach = start > 0.0 ? 260.0 : FAR;
  for (int k = 0; k < looks; k++) {
    if (t > reach) return false;
    vec3 p = o + d * t;
    float px = max(cone * (start + t), 2e-3);
    float next, thick, most;
    probe(p, d, t, px, withSea, next, thick, most, which);
    if (most <= 0.0) {
      if (next > 9e3) return false;
      t += max(next, 1e-3);
      continue;
    }
    if (thick > 0.0 && random() * most < thick) return true;
    t += min(-log(1.0 - random()) / most, max(next, 0.02));
  }
  return false;
}

// How much of the sun gets to p.
float sunAt(vec3 p, float px, bool withSea)
{
  float t = 0.0, depth = 0.0, stretch = 1.0;
  meet(p, SUN);
  for (int k = 0; k < 46; k++) {
    vec3 q = p + SUN * t;
    float next, thick, most;
    int which;
    probe(q, SUN, t, max(px, 0.02 * t), withSea, next, thick, most, which);
    if (most <= 0.0) {
      if (next > 9e3) break;
      t += max(next, 1e-3);
      continue;
    }
    float stride = min(stretch * (0.35 + 0.9 * random()) / most, max(next, 0.03));
    depth += thick * stride;
    if (depth > 9.0) return 0.0;
    stretch *= 1.22;
    t += stride;
    if (t > 240.0) break;
  }
  return exp(-depth);
}

float lobe(float c, float g) { return (1.0 - g * g) / (12.566371 * pow(max(1.0 + g * g - 2.0 * g * c, 1e-4), 1.5)); }

vec3 scatter(vec3 d, float g)
{
  float u = random(), c;
  if (abs(g) < 1e-3) c = 1.0 - 2.0 * u;
  else { float s = (1.0 - g * g) / (1.0 - g + 2.0 * g * u); c = clamp((1.0 + g * g - s * s) / (2.0 * g), -1.0, 1.0); }
  float turn = 6.2831853 * random(), r = sqrt(max(0.0, 1.0 - c * c));
  vec3 a = normalize(abs(d.y) < 0.9 ? cross(d, vec3(0.0, 1.0, 0.0)) : cross(d, vec3(1.0, 0.0, 0.0)));
  return normalize(d * c + (a * cos(turn) + cross(d, a) * sin(turn)) * r);
}

void main()
{
  ivec2 local = ivec2(gl_GlobalInvocationID.xy);
  if (local.x >= window.z || local.y >= window.w) return;
  ivec2 pixel = local + window.xy;
  luck = uvec4(uint(pixel.x), uint(pixel.y), uint(pass_), 77u);
  for (int k = 0; k < 3; k++) random();
  vec2 uv = (vec2(pixel) + vec2(random(), random())) / vec2(size_) * 2.0 - 1.0;
  vec3 dir, eye = vec3(0.0);
  float cone; // the width of a pixel, per length
  bool open = card == 0;
  if (open) {
    dir = normalize(ahead.xyz + side.xyz * uv.x + down.xyz * uv.y);
    cone = 2.0 * length(side.xyz) / float(size_.x);
  } else { // a card: one cloud alone, seen from far away
    dir = normalize(ahead.xyz);
    eye = side.xyz * uv.x + down.xyz * uv.y + vec3(ahead.w, side.w, down.w) - dir * 60.0;
    cone = 2.0 * length(side.xyz) / float(size_.x) / 60.0;
  }

  float t;
  int which;
  vec3 light;
  float body = 0.0;
  if (!fly(eye, dir, cone, 0.0, open, 700, t, which)) {
    light = open ? ice(dir, aroundSun(dir, air(dir))) : vec3(0.0);
  } else {
    body = 1.0;
    light = vec3(0.0);
    int which0 = which;
    vec3 p = eye + dir * t, d = dir;
    float px = max(cone * t, 2e-3), g = 0.78;
    vec3 kept = vec3(1.0);
    vec3 sun = SUNLIGHT * mix(vec3(1.0), vec3(1.32, 1.02, 0.66), ramp(0.05, 0.9, dot(dir, SUN))); // gold against the light
    for (int k = 0; k < SCATTERINGS; k++) {
      float skin = bodyOf(which, p), size = bumpOf(which);
      if (skin > -size * 0.45 - 9.0 / thickOf(size, px))
        light += kept * min(sun * sunAt(p, px, open) * (0.85 * lobe(dot(d, SUN), g) + 0.15 * lobe(dot(d, SUN), -0.3)), vec3(9.0));
      d = scatter(d, random() < 0.85 ? g : -0.3);
      g = max(g * 0.8, 0.25);
      float s;
      if (!fly(p, d, 0.004, max(px / 0.004, 1e-3), open, 260, s, which)) {
        light += kept * (air(d) * SKYLIGHT + srgb(150.0, 184.0, 240.0) * 0.24);
        break;
      }
      p += d * s;
      kept *= KEPT; // what a droplet gives back: a little less of the red, which makes the folds blue
      if (k == SCATTERINGS - 1) light += kept * vec3(0.16, 0.2, 0.28);
    }
    if (!open) light += SHADE * exp(-4.5 * dot(light, vec3(0.3, 0.55, 0.15)));
    light *= min(1.0, 2.6 / max(max(light.r, light.g), max(light.b, 1e-4))); // no lone sparks
    { // the boards' shade: white cloud with a pale lavender in it, not the full blue of the sky that lights it
      float bright = dot(light, vec3(0.3, 0.55, 0.15)), shaded = 1.0 - ramp(0.3, 1.25, bright);
      light = mix(light, bright * vec3(0.95, 0.985, 1.17), 0.46 * shaded) * (1.0 + 0.42 * shaded);
    }
    if (open) {
      if (which0 == -1) { // the folds between the heaps of the sea lie in the light of the sky alone
        float up = (eye.y + dir.y * t + DEEP + 4.0) / (SEA_TOP * SEA_SCALE);
        light *= mix(vec3(0.66, 0.78, 0.95), vec3(1.0), ramp(0.12, 0.6, up));
      }
      light += SHADE * exp(-4.5 * dot(light, vec3(0.3, 0.55, 0.15)));
      vec3 horizon = mix(srgb(206.0, 228.0, 243.0), srgb(243.0, 240.0, 230.0), ramp(-0.2, 1.0, dot(normalize(dir.xz), normalize(SUN.xz))));
      vec3 blue = mix(srgb(128.0, 172.0, 234.0), air(dir), ramp(0.12, 0.5, -dir.y));
      vec3 seen = exp(-vec3(t) / vec3(400.0, 480.0, 660.0));
      light = mix(mix(blue, horizon, ramp(90.0, 560.0, t)), light, seen);
      if (which0 == -2) light = mix(mix(blue, air(dir), 0.7), light, vec3(0.2, 0.27, 0.42) * ramp(0.02, 0.25, -dir.y)); // the thick air of the depth
      light = mix(light, air(dir), 0.85 * ramp(480.0, FAR, t));
    }
  }
  vec4 old = pass_ == 0 ? vec4(0.0) : imageLoad(sum, pixel);
  imageStore(sum, pixel, old + vec4(light, body));
}

// sky_volume: the distance to a heap of balls, which is the body of a cloud. The balls lie in a picture, one per texel, the
// large ones first. `flat_` lays the volume down: its third axis is the height.

float join(float a, float b, float k)
{
  float h = max(k - abs(a - b), 0.0) / k;
  return min(a, b) - h * h * k * 0.25;
}

// The sampler repeats along two axes only: the third is wrapped here, and the volume ends with a copy of its first slice.
vec4 noisy(vec3 a) { return textureLod(noise, vec3(a.xy, (fract(a.z - 0.5 / 256.0) * 256.0 + 0.5) / 257.0), 0.0); }

// A slow stir, so that nothing stays a ball. x: how wide its swirls are, y: how far it moves things.
vec3 stirred(vec3 p)
{
  vec3 sum = vec3(0.0);
  float wide = swirl.x, far = swirl.y;
  for (int k = 0; k < 3; k++) {
    vec3 a = p / (wide * 5.0);
    sum += (vec3(noisy(a + 0.13).a, noisy(a + 0.47).a, noisy(a + 0.81).a) - 0.5) * 2.0 * far;
    wide *= 0.5;
    far *= 0.55;
  }
  return p + sum * vec3(1.0, 0.6, 1.0);
}

void main()
{
  ivec3 cell = ivec3(gl_GlobalInvocationID);
  vec3 p = vec3(cell + ivec3(0, 0, slice)) + 0.5;
  p = corner + (flat_ == 1 ? p.xzy : p) * pace;
  p = stirred(p);
  float d = 40.0;
  for (int i = 0; i < count; i++) {
    vec4 ball = texelFetch(balls, ivec2(i % 128, i / 128), 0);
    float one = length(p - ball.xyz) - ball.w;
    if (one < d + ball.w)
      d = join(d, one, ball.w * 0.5);
  }
  if (flat_ == 1) d = min(d, 6.0); // farther balls were left out of this part of the sea
  imageStore(body, cell + first + ivec3(0, 0, slice), vec4(d));
}

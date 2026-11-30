#include <flutter/runtime_effect.glsl>

// Nebbia (雾笺) single-pass procedural window scene.
// Blueprint: nebbiaSceneGlsl.ts / nebbiaSpotGlsl.ts / nebbiaShaders.ts fog.
// Ported to one fragment pass: rainy street + wet road + slant rain +
// two follow spotlights + fog haze + vignette. Multi-pass FBO effects
// (fog pre-render, mask, droplets) are approximated in Dart CustomPainter.

uniform vec2 uSize;   // engine-set scalars 0-1
uniform vec4 uParams; // 2-5: time(sec), energy(0..1), night(0/1), rain(0..1)
uniform vec4 uSpotA;  // 6-9:  x, y, radius, strength
uniform vec4 uSpotB;  // 10-13: x, y, radius, strength
uniform vec4 uFog;    // 14-17: r, g, b, density
uniform vec4 uNeon;   // 18-21: r, g, b, haze

out vec4 fragColor;

float hash21(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float vnoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));
  return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float beam(vec2 uv, vec4 s, float aspect) {
  if (s.w <= 0.001) return 0.0;
  vec2 d = uv - s.xy;
  d.x *= aspect;
  float core = exp(-dot(d, d) / (s.z * s.z));
  return core * s.w;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float aspect = uSize.x / uSize.y;
  float t = uParams.x;
  float energy = uParams.y;
  float night = uParams.z;
  float rain = uParams.w;

  vec3 col = mix(vec3(0.40, 0.44, 0.50), vec3(0.04, 0.05, 0.08), night);

  // Two parallax building layers (SCENERY_BITS buildings|lights).
  for (int layer = 0; layer < 2; layer++) {
    float fl = float(layer);
    float cols = layer == 0 ? 8.0 : 13.0;
    float speed = layer == 0 ? 0.008 : 0.018;
    float x = uv.x * cols + t * speed + fl * 2.7;
    float idx = floor(x);
    float h = 0.22 + 0.30 * hash21(vec2(idx, fl + 1.0));
    float ground = 1.0 - h;
    float b = smoothstep(ground + 0.006, ground - 0.006, uv.y);
    vec3 bcol = mix(vec3(0.16, 0.18, 0.24), vec3(0.09, 0.10, 0.15), fl);
    col = mix(col, bcol, b * (layer == 0 ? 0.65 : 0.85));
    vec2 wc = vec2(fract(x) * 5.0, (uv.y - ground) * 18.0);
    float win = step(0.72, hash21(floor(wc) + vec2(idx * 7.0, fl * 3.0)))
              * step(0.20, fract(wc.x)) * step(fract(wc.x), 0.80)
              * step(0.25, fract(wc.y)) * step(fract(wc.y), 0.75) * b;
    col += win * uNeon.rgb * (0.30 + 0.30 * energy);
  }

  // Wet road reflection (road bit) + car streaks (cars bit).
  float road = smoothstep(0.76, 0.86, uv.y);
  float refl = vnoise(vec2(uv.x * 7.0, uv.y * 26.0 - t * 0.5));
  col = mix(col, col * 0.55 + uNeon.rgb * refl * 0.30, road * 0.75);
  float horizon = 0.74;
  float car = exp(-pow((uv.y - horizon) * 110.0, 2.0))
            * step(0.62, fract(uv.x * 2.5 - t * 0.22 + 0.5));
  col += car * vec3(1.0, 0.72, 0.38) * 0.55;

  // Slant rain (RAIN_BITS slant), amount follows energy.
  float rx = uv.x + uv.y * 0.05;
  float rainCell = hash21(vec2(floor(rx * 150.0), floor(uv.y * 90.0 - t * 22.0)));
  col += step(0.988, rainCell) * rain * vec3(0.62, 0.72, 0.90) * 0.35;

  // Follow spotlights: exp(-perp^2 / w^2), nebbiaSpotGlsl.ts:5-21.
  float beams = beam(uv, uSpotA, aspect) + beam(uv, uSpotB, aspect);
  col += beams * mix(vec3(0.92, 0.96, 1.0), uNeon.rgb, 0.40);

  // Fog haze (day [0.86,0.89,0.92] / night [0.07,0.08,0.10]).
  float fogN = vnoise(uv * vec2(4.0, 3.2) + vec2(t * 0.035, -t * 0.025));
  vec3 fogCol = mix(vec3(0.86, 0.89, 0.92), vec3(0.07, 0.08, 0.10), night);
  float fogAmt = clamp(uFog.w * (0.55 + 0.45 * fogN), 0.0, 1.0);
  col = mix(col, mix(fogCol, uFog.rgb, 0.40), fogAmt);

  col += uNeon.rgb * uNeon.w * (0.08 + 0.06 * energy);

  vec2 cc = uv - 0.5;
  cc.x *= aspect;
  col *= clamp(1.0 - 0.45 * dot(cc, cc), 0.55, 1.0);

  fragColor = vec4(clamp(col, 0.0, 1.0), 0.94);
}

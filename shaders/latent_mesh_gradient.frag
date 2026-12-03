#include <flutter/runtime_effect.glsl>

// Folia latent (隐现) background — mesh gradient layer.
// Ported from @paper-design/shaders@0.0.80 MeshGradient fragment source;
// evidence: folia-sonnet-research LatentBackground.tsx:366-387 and the
// blueprint's recorded GLSL ES 100 algorithm. Flutter's FragmentProgram is
// a GLSL ES 100 subset: no vertex stage, no reserved words such as
// "active". Uniform float slots (uSize is engine-set at 0-1):
//   uTime=2, uColors[10]=3..32, uColorsCount=33, uDistortion=34,
//   uSwirl=35, uGrainMixer=36, uGrainOverlay=37.
uniform vec2 uSize;
uniform float uTime;
uniform vec3 uColors[10];
uniform float uColorsCount;
uniform float uDistortion;
uniform float uSwirl;
uniform float uGrainMixer;
uniform float uGrainOverlay;

out vec4 fragColor;

mat2 rotate2d(float a) {
  float c = cos(a);
  float s = sin(a);
  return mat2(c, s, -s, c);
}

float hash21(vec2 p) {
  p = fract(p * vec2(0.3183099, 0.3678794)) + 0.1;
  p += dot(p, p + 19.19);
  return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 s = f * f * (3.0 - 2.0 * f);
  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));
  return mix(mix(a, b, s.x), mix(c, d, s.x), s.y);
}

vec2 spotPosition(float index, float t) {
  float a = index * 0.37;
  float b = 0.6 + fract(index / 3.0) * 0.9;
  float c = 0.8 + fract((index + 1.0) / 4.0);
  return 0.5 + 0.5 * vec2(sin(t * b + a), cos(t * c + a * 1.5));
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float t = 0.5 * (uTime + 41.5);
  float radius = smoothstep(0.0, 1.0, length(uv - 0.5));

  // Two distortion waves, damped toward the frame edge.
  for (int i = 1; i <= 2; i++) {
    float fi = float(i);
    uv.x += uDistortion * (1.0 - radius) / fi
      * sin(t + fi * 0.4 * smoothstep(0.0, 1.0, uv.y))
      * cos(0.2 * t + fi * 2.4 * smoothstep(0.0, 1.0, uv.y));
    uv.y += uDistortion * (1.0 - radius) / fi
      * cos(t + fi * 2.0 * smoothstep(0.0, 1.0, uv.x));
  }

  // Swirl around the frame centre.
  float angle = 3.0 * uSwirl * radius;
  vec2 uvRotated = rotate2d(-angle) * (uv - 0.5) + 0.5;

  vec3 color = vec3(0.0);
  float opacity = 0.0;
  float totalWeight = 0.0;
  int count = int(clamp(uColorsCount, 1.0, 10.0));
  for (int i = 0; i < 10; i++) {
    if (i >= count) break;
    vec2 pos = spotPosition(float(i), t);
    float weight = 1.0 / (pow(length(uvRotated - pos), 3.5) + 0.001);
    color += uColors[i] * weight;
    opacity += weight;
    totalWeight += weight;
  }
  color /= max(0.0001, totalWeight);
  opacity /= max(0.0001, totalWeight);

  float grain = valueNoise(uv * 1000.0);
  float mixerGrain = 0.4 * uGrainMixer * (grain - 0.5);
  color += mixerGrain;

  // Two rotated grain layers, blended and sharpened (blueprint grainOverlay).
  vec2 grainUV = FlutterFragCoord().xy / uSize;
  float g1 = valueNoise(rotate2d(1.0) * grainUV + vec2(3.0));
  float g2 = valueNoise(rotate2d(2.0) * grainUV - vec2(1.0));
  float grainLayer = mix(g1, g2, 0.5);
  grainLayer = pow(grainLayer, 1.3);
  float overlayStrength = pow(uGrainOverlay * abs(grainLayer), 0.8);
  color = mix(color, vec3(step(0.0, grainLayer)), 0.35 * overlayStrength);
  opacity += 0.5 * overlayStrength;

  fragColor = vec4(color, clamp(opacity, 0.0, 1.0));
}

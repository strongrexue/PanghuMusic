#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uPixelRatio;
uniform float uTime;
uniform float uFlow;
uniform float uGrain;
uniform float uDot;
uniform float uAngle;
uniform float uFlood;
uniform float uInvert;
uniform float uSeed;
uniform float uSeeThrough;
uniform vec3 uPaper;
uniform vec3 uInk;
uniform vec3 uAccent;
uniform vec3 uTone;
uniform sampler2D uField;
uniform sampler2D uTint;

out vec4 fragColor;

float hash21(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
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

float smoothBand(float value, float center, float edge) {
  return smoothstep(center - edge, center + edge, value);
}

void main() {
  vec2 frag = FlutterFragCoord().xy / uPixelRatio;
  vec2 vUv = FlutterFragCoord().xy / uSize;
  float aspect = uSize.x / max(uSize.y, 1.0);
  vec2 p = vec2(vUv.x * aspect, vUv.y);
  float tq = floor(uTime * 8.0) / 8.0;
  float beat = floor(uTime * 6.0);

  vec2 warp = vec2(
      vnoise(p * 3.2 + vec2(0.0, tq * 0.16)),
      vnoise(p * 3.2 + vec2(17.3, -tq * 0.13)) - 0.5) * 0.024;
  warp += vec2(
      vnoise(p * 9.0 + vec2(tq * 0.3, 3.0)),
      vnoise(p * 9.0 + vec2(31.7, -tq * 0.27)) - 0.5) * 0.007;
  warp *= uFlow;
  warp.x /= aspect;

  vec2 sampleUv = vUv + warp;
#ifdef IMPELLER_TARGET_OPENGLES
  sampleUv.y = 1.0 - sampleUv.y;
#endif
  vec4 field = texture(uField, sampleUv);
  vec4 tint = texture(uTint, sampleUv);
  vec3 accentColor = tint.a > 0.002 ? clamp(tint.rgb / tint.a, 0.0, 1.0) : uAccent;

  float rough = (vnoise(frag * 0.45 + uSeed * 91.0) - 0.5) * 0.16 +
      (hash21(floor(frag * 0.9) + uSeed * 13.0) - 0.5) * 0.08;
  float threshold = 0.5 + rough * uGrain;
  float inkField = field.r + uFlood;

  vec2 texel = 1.0 / max(uSize, vec2(1.0));
  float inkDx = abs(texture(uField, sampleUv + vec2(texel.x, 0.0)).r -
                    texture(uField, sampleUv - vec2(texel.x, 0.0)).r);
  float inkDy = abs(texture(uField, sampleUv + vec2(0.0, texel.y)).r -
                    texture(uField, sampleUv - vec2(0.0, texel.y)).r);
  float accentDx = abs(texture(uField, sampleUv + vec2(texel.x, 0.0)).b -
                       texture(uField, sampleUv - vec2(texel.x, 0.0)).b);
  float accentDy = abs(texture(uField, sampleUv + vec2(0.0, texel.y)).b -
                       texture(uField, sampleUv - vec2(0.0, texel.y)).b);
  float inkEdge = max(max(inkDx, inkDy) * 0.75, 0.0001);
  float accentEdge = max(max(accentDx, accentDy) * 0.75, 0.0001);
  float ink = smoothBand(inkField, threshold, inkEdge);
  float accent = smoothBand(field.b, threshold, accentEdge);

  float vignette = smoothstep(0.42, 1.0, length(vUv - 0.5) * 1.3);
  float tone = clamp(field.g * 0.9 + (field.r + field.b) * 0.5 + vignette * 0.3, 0.0, 1.0);
  float ca = cos(uAngle);
  float sa = sin(uAngle);
  vec2 grid = vec2(frag.x * ca - frag.y * sa, frag.x * sa + frag.y * ca) / max(uDot, 1.0);
  float radius = sqrt(max(tone, 0.0)) * 0.58;
  float soft = 0.9 / max(uDot, 1.0);
  float dots = (1.0 - smoothBand(length(fract(grid) - 0.5), radius, soft)) * step(0.015, tone);

  vec3 paper = mix(uPaper, uInk, uInvert);
  vec3 inkColor = mix(uInk, uPaper, uInvert);
  vec3 color = mix(paper, mix(paper, uTone, 0.82), dots);
  color = mix(color, accentColor, accent);
  color = mix(color, mix(accentColor, inkColor, 0.4), dots * accent * smoothstep(0.85, 1.0, field.g));
  color = mix(color, inkColor, ink);

  vec2 cssSize = uSize / uPixelRatio;
  vec2 edge = min(frag, cssSize - frag);
  float markX = max(step(abs(edge.x - 18.0), 0.75) * step(18.0, edge.y) * step(edge.y, 34.0), 0.0);
  float markY = max(step(abs(edge.y - 18.0), 0.75) * step(18.0, edge.x) * step(edge.x, 34.0), 0.0);
  float mark = max(markX, markY);
  color = mix(color, inkColor, mark * 0.85);

  float fine = hash21(floor(frag / 1.4) + beat * 7.13 + uSeed * 3.0);
  float mottle = vnoise(frag * 0.12 + uSeed * 50.0);
  float speck = step(0.988, hash21(floor(frag / 2.2) + beat * 3.7 + 0.5));
  color *= 1.0 + ((fine - 0.5) * 0.22 + (mottle - 0.5) * 0.1) * uGrain;
  color = mix(color, mix(inkColor, paper, ink), speck * 0.55 * min(uGrain, 1.5));

  float coverage = max(max(ink, accent), max(max(dots * 0.82, mark), uInvert));
  float alpha = mix(1.0, coverage, uSeeThrough);
  fragColor = vec4(clamp(color, 0.0, 1.0) * alpha, alpha);
}

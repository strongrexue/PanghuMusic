#include <flutter/runtime_effect.glsl>

// Scene-wide post-process for the Sonnet (商籁) stage: lens distortion,
// radial chromatic dispersion, RGB shift and halftone share one pass.
// Formulas follow the web blueprint (sonnetLensFilter.ts,
// sonnetPrintFilters.ts). Grain, contrast and vignette live in
// sonnet_stage.dart. Every amount is 0 = pass-through.

uniform vec2 uSize; // logical pixel size of the bound texture
uniform float uRgbShift; // 0..1 uniform chromatic offset
uniform float uLensDistortion; // 0..2 radial barrel distortion
uniform float uLensDispersion; // 0..1 radial chromatic dispersion
uniform float uHalftone; // 0..1 print-style dot pattern
uniform sampler2D uTexture;

out vec4 fragColor;

// sonnetPrintFilters.ts:54-61 — classic CMYK screen angles, per channel.
float dotScreen(vec2 fragCoord, float angle, float value, float cellSize, float edge) {
  float c = cos(angle);
  float s = sin(angle);
  vec2 rotated = mat2(c, s, -s, c) * fragCoord;
  float dist = length(fract(rotated / cellSize) - 0.5) * cellSize;
  float radius = sqrt(clamp(value, 0.0, 1.0)) * cellSize * 0.62;
  return 1.0 - smoothstep(radius - edge, radius + edge, dist);
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 uv = fragCoord / uSize;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  float aspect = uSize.x / uSize.y;

  // ---- Lens distortion + dispersion (sonnetLensFilter.ts:33-63) ----
  vec2 centered = uv - 0.5;
  centered.x *= aspect;
  float r2 = dot(centered, centered);
  float curvature = uLensDistortion * 0.32;
  float radialScale = 1.0 - curvature * r2 + curvature * 0.16 * r2 * r2;
  vec2 lensCentered = centered * radialScale;
  lensCentered.x /= aspect;
  vec2 lensUv = lensCentered + 0.5;

  float radius = sqrt(r2);
  vec2 radialDirection = radius > 0.0001 ? centered / radius : vec2(0.0);
  float edgeWeight = smoothstep(0.12, 0.9, radius);
  vec2 dispersion = radialDirection * uLensDispersion * 0.012 * edgeWeight;
  dispersion.x /= aspect;

  // RGB shift is a second, uniform offset (sonnetPrintFilters.ts:29).
  // A single pass cannot read the lens pass' output texture, so both
  // offsets are composed into one three-point sample; each effect
  // reduces exactly to the blueprint formula when the other is 0.
  vec2 rgbOffset = vec2(0.9063, 0.4226) * uRgbShift * 3.0 / uSize;

  vec4 center = texture(uTexture, lensUv);
  vec4 redSample = texture(uTexture, lensUv + dispersion + rgbOffset);
  vec4 blueSample = texture(uTexture, lensUv - dispersion - rgbOffset);
  float alpha = max(center.a, max(redSample.a, blueSample.a));
  float weight = max(uLensDispersion, uRgbShift);
  float coreWeight = 0.84 - clamp(weight, 0.0, 1.0) * 0.18;
  vec3 core = center.rgb * coreWeight;
  vec3 separated = vec3(redSample.r, center.g, blueSample.b);
  // Neutral core for thin strokes: transparent offset samples must not
  // collapse a white line into a green-only one.
  vec3 color = max(core, separated);

  // ---- Halftone (sonnetPrintFilters.ts:54-82) ----
  if (uHalftone > 0.0) {
    vec4 c = vec4(color, alpha);
    if (c.a > 0.0) {
      c.rgb /= c.a; // unpremultiply before screening
    }
    // uSize is logical pixels and FlutterFragCoord() is logical pixels,
    // so density = 1: cell = 5 CSS px, dot edge = 1.2 px.
    float edge = 1.2;
    float cellSize = 5.0;
    vec3 screened = vec3(
      dotScreen(fragCoord, radians(15.0), c.r, cellSize, edge),
      dotScreen(fragCoord, radians(75.0), c.g, cellSize, edge),
      dotScreen(fragCoord, radians(0.0), c.b, cellSize, edge)
    );
    c.rgb = mix(c.rgb, screened, uHalftone);
    c.rgb *= c.a; // repremultiply for the framebuffer
    color = c.rgb;
    alpha = c.a;
  }

  fragColor = vec4(color, alpha);
}

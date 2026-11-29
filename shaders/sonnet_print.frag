#include <flutter/runtime_effect.glsl>

// Pass B of the Sonnet (商籁) scene post-process chain: print-style
// RGB shift, CMYK halftone and the analytic vignette. Port of the
// blueprint's sonnetPrintFilters.ts, which runs AFTER the lens filter
// and the grading passes (sonnetPostProcess.ts:100-141).
//
// These three effects are purely pointwise (they sample the input at
// the current fragment only), so they fuse losslessly into one pass.
// RGB shift itself is a 3-tap sample with a fixed neutral core; the
// lens dispersion (Pass A) is a separate 3-tap sample at *warped*
// coordinates — fusing the two would need 9 samples and would no
// longer be mathematically equivalent. Keeping them as two chained
// ImageFiltered.shader passes preserves the blueprint exactly.
// 0 = pass-through for every effect.

uniform vec2 uSize;            // bound texture size, set by the engine (slots 0-1)
uniform float uRgbShift;       // slot 2, 0..1
uniform float uHalftone;       // slot 3, 0..1
uniform float uVignette;       // slot 4, 0..2
uniform sampler2D uTexture;

out vec4 fragColor;

// sonnetPrintFilters.ts:54-61 — classic screen angles, per channel.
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

  // ---- RGB shift (sonnetPrintFilters.ts:28-40) ----
  // Fixed ~1.25px offset along a 25-degree axis, expressed in UVs
  // as offset = vec2(0.9063, 0.4226) * amount * 3.0 / uSize.
  vec4 color;
  if (uRgbShift > 0.0) {
    vec2 offset = vec2(0.9063, 0.4226) * uRgbShift * 3.0 / uSize;
    vec4 center = texture(uTexture, uv);
    vec4 redSample = texture(uTexture, uv + offset);
    vec4 blueSample = texture(uTexture, uv - offset);
    float alpha = max(center.a, max(redSample.a, blueSample.a));
    float coreWeight = 0.84 - clamp(uRgbShift, 0.0, 1.0) * 0.18;
    vec3 core = center.rgb * coreWeight;
    vec3 separated = vec3(redSample.r, center.g, blueSample.b);
    color = vec4(max(core, separated), alpha);
  } else {
    color = texture(uTexture, uv);
  }

  // ---- Halftone (sonnetPrintFilters.ts:54-83) ----
  if (uHalftone > 0.0) {
    if (color.a > 0.0) color.rgb /= color.a; // un-premultiply
    vec3 screened = vec3(
      dotScreen(fragCoord, radians(15.0), color.r, 5.0, 1.2),
      dotScreen(fragCoord, radians(75.0), color.g, 5.0, 1.2),
      dotScreen(fragCoord, radians(0.0), color.b, 5.0, 1.2)
    );
    color.rgb = mix(color.rgb, screened, uHalftone);
    color.rgb *= color.a; // re-premultiply
  }

  // ---- Vignette (sonnetPrintFilters.ts:98-107) ----
  // Analytic smoothstep(0.52, 1.08, len) * amount * 0.6 with
  // aspect-corrected centred coords — no 7-stop radial approximation,
  // no landscape-only assumption (portrait uses the same formula).
  if (uVignette > 0.0) {
    vec2 centered = uv - 0.5;
    centered.x *= aspect;
    float vignette = clamp(
      smoothstep(0.52, 1.08, length(centered)) * uVignette * 0.6,
      0.0, 1.0
    );
    color = mix(color, vec4(0.0, 0.0, 0.0, 1.0), vignette);
  }

  fragColor = color;
}

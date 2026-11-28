#include <flutter/runtime_effect.glsl>

// Scene-wide post-process for the Sonnet (商籁) stage: RGB shift,
// lens distortion, lens dispersion and halftone share one pass.
// Every uniform is 0 at the blueprint default except lens
// distortion (0.3) and dispersion (0.6); 0 means that effect is a
// pass-through. The master switch (postProcessEnabled) and the
// widget-level passes (grain, contrast, vignette) live in
// sonnet_stage.dart; this shader only runs when at least one of its
// four amounts is > 0 and the program loaded (same fallback as the
// glitch shader: null program skips the pass).
//
// Effect magnitudes are calibrated estimates (the blueprint runs
// these as PixiJS filters): RGB shift ≤ ~3px at 1.0, dispersion
// ≤ ~7px at the frame edge at 1.0, distortion is a barrel warp
// around the centre, halftone uses 6px print dots. Verify on
// device like the glitch shader.

uniform vec2 uSize; // set by the engine to the bound texture size
uniform float uRgbShift; // 0..1 uniform chromatic offset
uniform float uLensDistortion; // 0..2 radial barrel distortion
uniform float uLensDispersion; // 0..1 radial chromatic dispersion
uniform float uHalftone; // 0..1 print-style dot pattern
uniform sampler2D uTexture;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif

  // Barrel distortion around the centre (0 = identity).
  vec2 centered = uv - 0.5;
  float r2 = dot(centered, centered);
  vec2 distorted = uv + centered * r2 * uLensDistortion * 0.1;

  // Chromatic separation: a uniform shift (RGB shift) plus a
  // radial one that grows towards the edges (dispersion).
  vec2 dir = r2 > 0.000001 ? centered / sqrt(r2) : vec2(0.0);
  float radial = uLensDispersion * r2 * 0.03;
  float shift = uRgbShift * 0.004;
  vec2 rUv = distorted + dir * radial + vec2(shift, 0.0);
  vec2 bUv = distorted - dir * radial - vec2(shift, 0.0);
  vec3 color = vec3(
    texture(uTexture, rUv).r,
    texture(uTexture, distorted).g,
    texture(uTexture, bUv).b,
  );

  // Halftone: dot radius follows darkness (print behaviour:
  // bright paper stays white, dark areas fill with ink dots).
  if (uHalftone > 0.0) {
    float lum = dot(color, vec3(0.299, 0.587, 0.114));
    vec2 cell = fract(FlutterFragCoord().xy / 6.0) - 0.5;
    float radius = (1.0 - lum) * 0.5;
    float ink = 1.0 - smoothstep(radius - 0.05, radius + 0.05, length(cell));
    vec3 halftone = mix(vec3(1.0), vec3(0.0), ink);
    color = mix(color, halftone, uHalftone);
  }

  fragColor = vec4(color, 1.0);
}

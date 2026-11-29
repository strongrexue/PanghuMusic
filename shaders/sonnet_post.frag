#include <flutter/runtime_effect.glsl>

// Pass A of the Sonnet (商籁) scene post-process chain: radial lens distortion
// plus screen-space chromatic dispersion. Port of the blueprint's
// sonnetLensFilter.ts (single pass), which runs FIRST in the chain so the later
// grading and print passes follow the warped frame.
//
// Distortion bends UVs inward (barrel); dispersion splits R/B by a radial
// amount that fades to zero in the centre (smoothstep 0.12..0.9) and keeps a
// neutral core for thin MG strokes. 0 = pass-through for both amounts.

uniform vec2 uSize;            // bound texture size, set by the engine (slots 0-1)
uniform float uLensDistortion; // slot 2, 0..2
uniform float uLensDispersion; // slot 3, 0..1
uniform sampler2D uTexture;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  float aspect = uSize.x / uSize.y;

  // Aspect-corrected centred coords (sonnetLensFilter.ts:33-35).
  vec2 centered = uv - 0.5;
  centered.x *= aspect;
  float r2 = dot(centered, centered);

  // Barrel warp (sonnetLensFilter.ts:37-45) — bends inward, preserves the low end.
  float curvature = uLensDistortion * 0.32;
  float radialScale = 1.0 - curvature * r2 + curvature * 0.16 * r2 * r2;
  vec2 lensCentered = centered * radialScale;
  lensCentered.x /= aspect;
  vec2 lensUv = lensCentered + 0.5;

  // Radial chromatic dispersion (sonnetLensFilter.ts:47-51).
  float radius = sqrt(r2);
  vec2 radialDirection = radius > 0.0001 ? centered / radius : vec2(0.0);
  float edgeWeight = smoothstep(0.12, 0.9, radius);
  vec2 dispersion = radialDirection * uLensDispersion * 0.012 * edgeWeight;
  dispersion.x /= aspect;

  vec4 center = texture(uTexture, lensUv);
  vec4 redSample = texture(uTexture, lensUv + dispersion);
  vec4 blueSample = texture(uTexture, lensUv - dispersion);

  // Premultiplied-alpha blend with a neutral core (sonnetLensFilter.ts:56-66).
  float alpha = max(center.a, max(redSample.a, blueSample.a));
  float coreWeight = 0.84 - clamp(uLensDispersion, 0.0, 1.0) * 0.18;
  vec3 core = center.rgb * coreWeight;
  vec3 separated = vec3(redSample.r, center.g, blueSample.b);
  fragColor = vec4(max(core, separated), alpha);
}

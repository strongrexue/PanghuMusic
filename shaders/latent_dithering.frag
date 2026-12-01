#include <flutter/runtime_effect.glsl>

// Folia latent (隐现) background — 4x4 warp dithering layer.
// Ported from @paper-design/shaders@0.0.80 Dithering fragment source;
// evidence: folia-sonnet-research LatentBackground.tsx:389-415 (shape warp,
// type 4x4 maps to u_type=3 — NOT 8x8). Flutter FragmentProgram uniforms:
// uSize is engine-set at 0-1; float slots:
//   uTime=2, uPxSize=3, uPixelRatio=4, uResolution=5-6,
//   uColorBack=7-9, uColorFront=10-12, uShape=13, uType=14.
uniform vec2 uSize;
uniform float uTime;
uniform float uPxSize;
uniform float uPixelRatio;
uniform vec2 uResolution;
uniform vec3 uColorBack;
uniform vec3 uColorFront;
uniform float uShape;
uniform float uType;

out vec4 fragColor;

// 4x4 Bayer matrix row-major, divided by 16. Computed arithmetically
// (recursive 2x2 form) to avoid dynamic array indexing, which SkSL rejects.
// M2(a,b) = 2a + 3b - 4ab  for a,b in {0,1}.
float bayer4x4(float x, float y) {
  float ax = mod(x, 2.0);
  float ay = mod(y, 2.0);
  float bx = floor(x * 0.5);
  float by = floor(y * 0.5);
  float low = 2.0 * ax + 3.0 * ay - 4.0 * ax * ay;
  float high = 2.0 * bx + 3.0 * by - 4.0 * bx * by;
  return (4.0 * low + high) / 16.0;
}

void main() {
  float t = 0.5 * uTime;
  float pxSize = uPxSize * uPixelRatio;
  vec2 pxSizeUV = (FlutterFragCoord().xy - 0.5 * uResolution) / pxSize;
  vec2 canvasPixelizedUV = (floor(pxSizeUV) + 0.5) * pxSize;
  vec2 normalizedUV = (canvasPixelizedUV + 0.5 * uResolution) / uResolution;

  vec2 shapeUV = normalizedUV;
  if (abs(uShape - 2.0) < 0.5) {
    // warp: iterative domain warp, five steps.
    shapeUV *= 0.003;
    for (int i = 1; i <= 5; i++) {
      float fi = float(i);
      shapeUV.x += 0.6 / fi * cos(fi * 2.5 * shapeUV.y + t);
      shapeUV.y += 0.6 / fi * cos(fi * 1.5 * shapeUV.x + t);
    }
    float shape = 0.15 / max(0.001, abs(sin(t - shapeUV.y - shapeUV.x)));
    shapeUV = vec2(smoothstep(0.02, 1.0, shape));
  }

  float x = mod(floor(pxSizeUV.x), 4.0);
  float y = mod(floor(pxSizeUV.y), 4.0);
  float dithering = 0.0;
  if (abs(uType - 3.0) < 0.5) {
    dithering = bayer4x4(x, y) - 0.5;
  }

  float result = step(0.5, shapeUV.x + dithering);
  vec3 color = mix(uColorBack, uColorFront, result);
  fragColor = vec4(color, 1.0);
}

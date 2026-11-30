#include <flutter/runtime_effect.glsl>

// Lumiere (绘光) light field — fragment-shader port of the blueprint's
// src/components/visualizer/lumiere/light/lightFieldShader.ts:39-287.
//
// Every formula below is a line-for-line translation: hash/noise, fbm fog with
// domain warp, gobo window patterns, the beam cross-section mask, spectral
// dispersion, the caustic iteration, interference/diffraction patterns, glare,
// hue-preserving compression and the premultiplied composite.
//
// Three mechanical changes only, all forced by Flutter runtime effects:
//   - the blueprint's full-screen quad vertex stage is gone (a Paint shader on
//     drawRect already covers the rect), so vPos becomes FlutterFragCoord().xy
//     and vAlpha becomes uScene.x;
//   - `uniform vec4 uBeamA[MAX_BEAMS]` arrays are unpacked into six explicit
//     slots (uBeamA0..uBeamA5, …): the six-beam loop is bounded anyway, and
//     explicit slots avoid uniform-array indexing differences between the Skia
//     and Impeller backends. The maths is unchanged;
//   - every colour uniform is a vec4 rather than a vec3 so that the uniform
//     block stays 16-byte friendly on both backends (the blueprint's RGB values
//     live in .rgb, .a is unused).
//
// Uniform slots (flat float offsets, tight packing): uSize 0-1, uFrame 2-5,
// uScene 6-9, uFogA 10-13, uFogB 14-17, uFogColor 18-21, uGlare 22-25,
// uGlareB 26-29, uGlareColor 30-33, uDark 34-37, uCaustic 38-41,
// uCausticFloor 42-45, uCausticB 46-49, uWave 50-53, uWaveB 54-57,
// uShield 58-61, uShieldB 62-65, beams 66-209 (six slots × six vec4).

precision highp float;

uniform vec2 uSize;         // viewport size in logical pixels
uniform vec4 uFrame;        // width, height, time, beamCount
uniform vec4 uScene;        // x: scene alpha (blueprint vAlpha)
uniform vec4 uFogA;         // density, tyndallBase, scale, warp
uniform vec4 uFogB;         // driftX, driftY, ambient, octaves
uniform vec4 uFogColor;     // rgb
uniform vec4 uGlare;        // x, y, radius, intensity
uniform vec4 uGlareB;       // streak
uniform vec4 uGlareColor;   // rgb
uniform vec4 uDark;         // premultiplied dark floor rgb + alpha
uniform vec4 uCaustic;      // scale, speed, inBeam, enabled
uniform vec4 uCausticFloor; // cx, cy, rx, ry (height units)
uniform vec4 uCausticB;     // floor brightness
uniform vec4 uWave;         // mode, frequency, speed, strength
uniform vec4 uWaveB;        // cx, cy, radius, separation (height units)
uniform vec4 uShield;       // text region cx, cy, rx, ry
uniform vec4 uShieldB;      // x: how much the stripes dim inside the text region

// Per beam: origin xy + direction, cross-section, shading, colour, gobo, spectrum.
uniform vec4 uBeamA0;    // ox, oy, dx, dy
uniform vec4 uBeamB0;    // halfWidth, tanSpread, softness, length
uniform vec4 uBeamC0;    // intensity, streaks, streakFreq, streakPhase
uniform vec4 uBeamD0;    // r, g, b, core
uniform vec4 uBeamE0;    // gobo: pattern, frequency, duty, phase
uniform vec4 uBeamF0;    // spectrum, reach, 0, 0
uniform vec4 uBeamA1;
uniform vec4 uBeamB1;
uniform vec4 uBeamC1;
uniform vec4 uBeamD1;
uniform vec4 uBeamE1;
uniform vec4 uBeamF1;
uniform vec4 uBeamA2;
uniform vec4 uBeamB2;
uniform vec4 uBeamC2;
uniform vec4 uBeamD2;
uniform vec4 uBeamE2;
uniform vec4 uBeamF2;
uniform vec4 uBeamA3;
uniform vec4 uBeamB3;
uniform vec4 uBeamC3;
uniform vec4 uBeamD3;
uniform vec4 uBeamE3;
uniform vec4 uBeamF3;
uniform vec4 uBeamA4;
uniform vec4 uBeamB4;
uniform vec4 uBeamC4;
uniform vec4 uBeamD4;
uniform vec4 uBeamE4;
uniform vec4 uBeamF4;
uniform vec4 uBeamA5;
uniform vec4 uBeamB5;
uniform vec4 uBeamC5;
uniform vec4 uBeamD5;
uniform vec4 uBeamE5;
uniform vec4 uBeamF5;

out vec4 fragColor;

float hash11(float x) {
    float p = fract(x * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float valueNoise1(float x) {
    float i = floor(x);
    float f = x - i;
    float u = f * f * (3.0 - 2.0 * f);
    return mix(hash11(i), hash11(i + 1.0), u);
}

float valueNoise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = p - i;
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p, float octaves) {
    float sum = 0.0;
    float amp = 0.5;
    float norm = 0.0;
    mat2 rot = mat2(0.8, -0.6, 0.6, 0.8);
    for (int i = 0; i < 6; i++) {
        if (float(i) >= octaves) break;
        sum += amp * valueNoise2(p);
        norm += amp;
        p = rot * p * 2.03 + vec2(17.1, 9.2);
        amp *= 0.5;
    }
    return sum / max(norm, 1e-4);
}

float fog(vec2 p, float t) {
    vec2 drift = uFogB.xy * t;
    vec2 q = (p - drift) * uFogA.z;
    float octaves = uFogB.w;
    vec2 w = vec2(
        fbm(q + vec2(0.0, t * 0.07), 3.0),
        fbm(q + vec2(5.2, 1.3) - vec2(t * 0.05, 0.0), 3.0)
    );
    float n = fbm(q + uFogA.w * (w - 0.5) * 2.0, octaves);
    // Pull the contrast apart: smoke comes in wisps, not an even grey.
    return smoothstep(0.28, 0.82, n);
}

// Light-transmitting strip: 1 where fract(x) falls inside [0, duty), softened
// edges (same as band() in rig.ts).
float band(float x, float duty) {
    float f = fract(x);
    return min(1.0, 1.0 - smoothstep(duty - 0.06, duty + 0.06, f) + smoothstep(0.94, 1.0, f));
}

// Window-shadow pattern: u is the cross-section position, v the distance along
// the beam.
float goboPattern(vec4 E, float u, float v) {
    float pattern = E.x;
    if (pattern < 1.5) return band(u * E.y * 0.5 + E.w, E.z);
    if (pattern < 2.5) return smoothstep(E.z * 0.5, E.z * 0.5 + 0.08, abs(u));
    if (pattern < 3.5) {
        return min(1.0, band(u * E.y * 0.5 + v * E.y * 0.8 + E.w, E.z))
            * min(1.0, band(u * E.y * 0.5 - v * E.y * 0.8 - E.w, E.z));
    }
    return smoothstep(E.z - 0.12, E.z + 0.12, valueNoise2(vec2(u * E.y, v * E.y * 0.6 + E.w)));
}

// Window shadow (same as goboMask in rig.ts): 12% of the scattered light still
// leaks through the shadow.
float goboMask(vec4 E, float u, float v) {
    if (E.x < 0.5) return 1.0;
    return 0.12 + 0.88 * goboPattern(E, u, v);
}

// Returns (intensity, signed cross-section position).
vec2 beamMask(vec4 A, vec4 B, vec4 C, float coreAmount, vec4 E, float reach, vec2 p) {
    vec2 d = p - A.xy;
    float along = dot(d, A.zw);
    if (along <= 0.0) return vec2(0.0);
    float signedPerp = d.x * -A.w + d.y * A.z;
    // Absolute value: a converging beam fans out again past its focus.
    float half_ = abs(B.x + along * B.y) + 1e-4;
    float s = abs(signedPerp) / half_;
    float edge = smoothstep(1.0, 1.0 - max(B.z, 0.02), s);
    if (edge <= 0.0) return vec2(0.0);
    float signedS = s * sign(signedPerp);
    float streak = 1.0 - C.y + C.y * valueNoise1(signedS * C.z + C.w);
    float core = 1.0 - coreAmount + coreAmount * (1.0 - s * s);
    float falloff = exp(-along / max(B.w, 0.001));
    float reachMask = reach > 0.0 ? 1.0 - smoothstep(reach - max(0.04, half_ * 2.5), reach, along) : 1.0;
    float start = smoothstep(0.0, abs(B.x) * 2.0 + 0.01, along);
    return vec2(edge * streak * core * falloff * goboMask(E, signedS, along) * reachMask * start * C.x, signedS);
}

// Dispersion: cross-section position -> spectral colour.
vec3 spectrumColor(float u) {
    float h = clamp(0.5 + 0.5 * u, 0.0, 1.0) * 0.8;
    vec3 k = clamp(abs(fract(vec3(h) + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
    return mix(vec3(1.0), k, 0.85);
}

// Caustics (the classic iterative water pattern, without the modulo, so it
// stays seamless).
float causticField(vec2 p, float t) {
    vec2 q = p * uCaustic.x * 6.2831853 - 250.0;
    vec2 i = q;
    float c = 1.0;
    float inten = 0.005;
    for (int n = 0; n < 4; n++) {
        float tt = t * (1.0 - (3.5 / float(n + 1)));
        i = q + vec2(cos(tt - i.x) + sin(tt + i.y), sin(tt - i.y) + cos(tt + i.x));
        c += 1.0 / length(vec2(q.x / (sin(i.x + tt) / inten), q.y / (cos(i.y + tt) / inten)));
    }
    c /= 4.0;
    c = 1.17 - pow(c, 1.4);
    return clamp(pow(abs(c), 8.0), 0.0, 3.0);
}

// Interference and diffraction: glowing fringes inside a circular region.
float wavePattern(vec2 p, float t) {
    vec2 d = p - uWaveB.xy;
    float radius = max(uWaveB.z, 1e-3);
    float r = length(d) / radius;
    float mask = smoothstep(1.0, 0.55, r);
    float mode = uWave.x;
    float f = uWave.y;
    float phase = t * uWave.z;
    float v;
    if (mode < 1.5) {
        v = 0.5 + 0.5 * cos(r * r * f * 6.0 - phase);
    } else if (mode < 2.5) {
        // Double slit: the fringes bend further from the centre (hyperbolic),
        // the envelope is an ellipse, not a rectangle.
        float x = d.x / radius;
        float y = d.y / radius;
        float xc = x * (1.0 + 0.35 * y * y);
        v = pow(cos(xc * f * 3.0 - phase * 0.3), 2.0) * exp(-xc * xc * 2.5);
        mask = smoothstep(1.0, 0.25, length(vec2(x * 0.85, y * 1.5)));
    } else if (mode < 3.5) {
        vec2 s1 = vec2(-uWaveB.w * 0.5, 0.0);
        float d1 = length(d - s1);
        float d2 = length(d + s1);
        v = (0.5 + 0.5 * cos((d1 - d2) * f * 20.0)) * (0.5 + 0.5 * cos((d1 + d2) * f * 6.0 - phase));
    } else {
        float x = r * f * 4.0 + 1e-3;
        float sc = sin(x) / x;
        v = min(sc * sc * 4.0, 1.5);
    }
    // Dim inside the text region so lyrics stay legible over the fringes.
    vec2 q = (p - uShield.xy) / max(uShield.zw, vec2(1e-3));
    float shield = 1.0 - uShieldB.x * smoothstep(1.0, 0.35, length(q));
    return v * mask * shield * uWave.w;
}

// One beam's colour contribution. Returns the spectrum-tinted colour scaled by
// the mask, so the six slots can be summed without an array.
vec3 beamColor(vec4 A, vec4 B, vec4 C, vec4 D, vec4 E, vec4 F, vec2 p, float beamEnabled) {
    vec2 m = beamMask(A, B, C, D.w, E, F.y, p);
    vec3 color = D.rgb;
    float spectrum = F.x;
    if (spectrum > 0.0) {
        color = mix(color, spectrumColor(m.y) * max(max(color.r, color.g), color.b), spectrum);
    }
    return color * (m.x * beamEnabled);
}

void main(void) {
    float H = uFrame.y;
    float t = uFrame.z;
    vec2 p = FlutterFragCoord().xy / H;

    float density = fog(p, t);
    float tyndall = uFogA.y + (1.0 - uFogA.y) * density * uFogA.x;

    float caustic = uCaustic.w > 0.5 ? causticField(p, t * uCaustic.y + 23.0) : 0.0;
    float causticLift = mix(1.0, 0.25 + 1.5 * caustic, uCaustic.w > 0.5 ? uCaustic.z : 0.0);

    float count = uFrame.w;
    vec3 light = vec3(0.0);
    light += beamColor(uBeamA0, uBeamB0, uBeamC0, uBeamD0, uBeamE0, uBeamF0, p, step(0.5, count));
    light += beamColor(uBeamA1, uBeamB1, uBeamC1, uBeamD1, uBeamE1, uBeamF1, p, step(1.5, count));
    light += beamColor(uBeamA2, uBeamB2, uBeamC2, uBeamD2, uBeamE2, uBeamF2, p, step(2.5, count));
    light += beamColor(uBeamA3, uBeamB3, uBeamC3, uBeamD3, uBeamE3, uBeamF3, p, step(3.5, count));
    light += beamColor(uBeamA4, uBeamB4, uBeamC4, uBeamD4, uBeamE4, uBeamF4, p, step(4.5, count));
    light += beamColor(uBeamA5, uBeamB5, uBeamC5, uBeamD5, uBeamE5, uBeamF5, p, step(5.5, count));
    light *= tyndall * causticLift;

    // Caustic pool spots on the floor: lit directly, not through the haze.
    if (uCaustic.w > 0.5 && uCausticB.x > 0.0) {
        vec2 e = (p - uCausticFloor.xy) / max(uCausticFloor.zw, vec2(1e-3));
        light += uFogColor.rgb * caustic * uCausticB.x * smoothstep(1.0, 0.6, length(e));
    }
    // Interference fringes.
    if (uWave.x > 0.5) light += uFogColor.rgb * wavePattern(p, t);

    // Haze outside the beams: very faint, only to give the dark field depth.
    light += uFogColor.rgb * density * uFogB.z;

    // Light-source glare: bright core + wide soft halo + horizontal streak.
    if (uGlare.w > 0.0) {
        vec2 g = p - uGlare.xy;
        float r = max(uGlare.z, 1e-3);
        float dist = length(g);
        float glare = exp(-dist / r) * 0.55 + exp(-(dist * dist) / (r * r * 0.03));
        float streak = exp(-abs(g.y) / (r * 0.035)) * exp(-abs(g.x) / (r * 7.0)) * uGlareB.x;
        light += uGlareColor.rgb * (glare + streak) * uGlare.w;
    }

    // Hue-preserving compression: scale by the peak channel into 0..1 and only
    // whiten at the very top (per-channel compression would turn gold white).
    float peak = max(max(light.r, light.g), light.b);
    float mapped = 1.0 - exp(-peak);
    vec3 c = peak > 1e-5 ? light / peak * mapped : vec3(0.0);
    c = mix(c, vec3(mapped), 0.3 * mapped * mapped * mapped);
    // Dither so dark gradients do not band in 8-bit video (per pixel, deterministic).
    c += (hash12(FlutterFragCoord().xy) - 0.5) / 255.0;
    c = clamp(c, 0.0, 1.0);
    float a = max(max(c.r, c.g), c.b);

    // Over the dark floor (premultiplied over).
    vec3 rgb = c + uDark.rgb * (1.0 - a);
    float alpha = a + uDark.a * (1.0 - a);
    fragColor = vec4(rgb, alpha) * uScene.x;
}

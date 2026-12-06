#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// MARK: - Noise helpers

static float hash21(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

static float valueNoise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    float a = hash21(i);
    float b = hash21(i + float2(1, 0));
    float c = hash21(i + float2(0, 1));
    float d = hash21(i + float2(1, 1));
    float2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

static float fbm(float2 p) {
    float value = 0.0;
    float amplitude = 0.5;
    for (int i = 0; i < 4; i++) {
        value += amplitude * valueNoise(p);
        p *= 2.03;
        amplitude *= 0.5;
    }
    return value;
}

/// Distance in points to the nearest edge of the surface.
static float edgeDistance(float2 position, float2 size) {
    return min(min(position.x, size.x - position.x), min(position.y, size.y - position.y));
}

/// Smooth Hann-window envelope (`sin²(π·t)`). Strictly zero at `progress <= 0`
/// and `progress >= 1` so Live Photos start and end identically to static rest.
static float sweepEnvelope(float progress) {
    if (progress <= 0.0 || progress >= 1.0) { return 0.0; }
    float s = sin(progress * M_PI_F);
    return s * s;
}

/// Gaussian band travelling along `coord` from -0.35 to 1.35.
static float gaussianBand(float coord, float center, float width) {
    float x = (coord - center) / width;
    return exp(-x * x);
}

// MARK: - Per-Skin Live Sweep Shaders

/// Sharp multi-band refractive specular + micro-glint (`gold24k` & `acrylic`).
static float3 applyRefractiveSweep(
    float3 c, float2 uv, float2 position, float edge, float sweep, float env, float3 accent, bool isAcrylic
) {
    float diag = uv.x * 0.58 + uv.y * 0.42;
    float center = mix(-0.28, 1.28, sweep);

    float primary = gaussianBand(diag, center, 0.048);
    float harmonic = gaussianBand(diag, center - 0.115, 0.024) * 0.58;
    float leading = gaussianBand(diag, center + 0.055, 0.032) * 0.35;

    // Fine anisotropic micro-glint sparkle strictly inside the primary specular core
    float h = hash21(floor(position * 0.35));
    float h2 = h * h;
    float h4 = h2 * h2;
    float h8 = h4 * h4;
    float sparkle = h8 * h8 * primary * 1.4;

    float3 primaryTint = isAcrylic ? float3(1.0, 1.0, 1.0) : mix(accent, float3(1.0, 0.98, 0.88), 0.55);
    float3 fringeTint = isAcrylic ? float3(0.76, 0.90, 1.0) : float3(1.0, 0.86, 0.46);

    float3 result = mix(c, primaryTint, clamp((primary * 0.72 + sparkle) * env, 0.0, 1.0));
    result = mix(result, fringeTint, clamp((harmonic + leading) * 0.45 * env, 0.0, 1.0));

    if (isAcrylic) {
        float bevel = 1.0 - smoothstep(0.0, 12.0, edge);
        result += float3(0.72, 0.92, 1.0) * bevel * primary * 0.45 * env;
    }
    return result;
}

/// Soft warm angled morning-light glide (`matteBlack` & `walnut`).
static float3 applyMorningLightSweep(float3 c, float2 uv, float sweep, float env, float strength) {
    float angled = uv.x * 0.72 + uv.y * 0.28;
    float center = mix(-0.32, 1.32, sweep);
    float broad = gaussianBand(angled, center, 0.24);
    float core = gaussianBand(angled, center + 0.04, 0.11) * 0.45;
    float3 warmSun = float3(1.0, 0.91, 0.76);
    return mix(c, warmSun, clamp((broad * 0.75 + core) * strength * env, 0.0, 1.0));
}

/// Soft champagne-silk diagonal sheen over pebbled cream leather (`creamWhite`).
static float3 applyChampagneSilkSweep(float3 c, float2 uv, float2 position, float sweep, float env) {
    float diag = uv.x * 0.54 + uv.y * 0.46;
    float center = mix(-0.30, 1.30, sweep);
    float silk = gaussianBand(diag, center, 0.20);
    float pebble = 0.88 + 0.12 * valueNoise(position * 0.22);
    float3 champagne = float3(1.0, 0.97, 0.90);
    return mix(c, champagne, clamp(silk * pebble * 0.36 * env, 0.0, 1.0));
}

/// Dual-tone cyan / magenta neon scanline pulse (`cyberGradient`).
static float3 applyCyberScanlineSweep(float3 c, float2 uv, float2 position, float sweep, float env) {
    float leadY = mix(-0.14, 1.14, sweep);
    float trailY = leadY - 0.085;
    float cyanBand = gaussianBand(uv.y, leadY, 0.042);
    float magentaBand = gaussianBand(uv.y, trailY, 0.048);
    float scanlines = 0.68 + 0.32 * sin(position.y * 1.35);

    float3 cyan = float3(0.17, 0.82, 1.0);
    float3 magenta = float3(1.0, 0.24, 0.67);
    float3 result = c;
    result += cyan * cyanBand * scanlines * 0.65 * env;
    result += magenta * magentaBand * scanlines * 0.52 * env;
    return result;
}

// MARK: - Material

/// Programmatic cabinet materials.
///
/// kind: 0 matte lacquer, 1 wood, 2 brushed metal, 3 frosted acrylic, 4 cyber neon.
/// base / accent meaning depends on the kind (see SkinMaterials.swift).
/// sweep: 0 for stills, 0...1 drives the per-skin light sweep for Live Photos.
[[ stitchable ]] half4 cabinetMaterial(
    float2 position, half4 color, float2 size, float kind, half4 base, half4 accent, float sweep
) {
    float2 uv = position / max(size, float2(1.0));
    float3 c = float3(base.rgb);
    float3 a = float3(accent.rgb);
    int k = int(kind + 0.5);
    float edge = edgeDistance(position, size);

    if (k == 0) {
        // Matte lacquer: fine grain and a soft top light.
        float grain = hash21(floor(position * 2.0)) - 0.5;
        c *= 1.0 + grain * 0.045;
        c *= mix(1.05, 0.93, uv.y);
        // Soft diagonal sheen so dark lacquer doesn't read as a flat fill.
        float sheen = exp(-pow((uv.x - uv.y * 0.4 - 0.15) / 0.35, 2.0));
        c = mix(c, a, sheen * 0.35 + smoothstep(0.0, 1.0, 1.0 - uv.y) * 0.1);
    } else if (k == 1) {
        // Wood: irregular vertical grain with warped growth lines.
        float warp = fbm(float2(uv.x * 3.0, uv.y * 0.9)) * 10.0;
        float lines = 0.5 + 0.5 * sin(uv.x * 22.0 + warp + fbm(float2(uv.x * 12.0, uv.y * 4.0)) * 3.0);
        float fibers = valueNoise(float2(position.x * 0.9, position.y * 0.02));
        float t = smoothstep(0.45, 1.0, lines) * 0.6 + fibers * 0.4;
        c = mix(c, a, t * 0.38);
        c *= mix(1.06, 0.92, uv.y);
    } else if (k == 2) {
        // Brushed metal: horizontal streaks plus anisotropic highlight bands.
        float streak = valueNoise(float2(position.x * 0.012, position.y * 1.1));
        float fine = hash21(float2(floor(position.y * 2.0), 7.0)) - 0.5;
        c *= 0.9 + streak * 0.2 + fine * 0.05;
        float band1 = exp(-pow((uv.y - 0.28) / 0.13, 2.0));
        float band2 = exp(-pow((uv.y - 0.72) / 0.2, 2.0)) * 0.5;
        c = mix(c, a, clamp(band1 * 0.6 + band2 * 0.4, 0.0, 1.0));
    } else if (k == 3) {
        // Frosted acrylic: milky body, bright polished bevel.
        float frost = hash21(floor(position * 1.5)) - 0.5;
        c *= 1.0 + frost * 0.035;
        c = mix(c, float3(1.0), smoothstep(0.0, 1.0, 1.0 - uv.y) * 0.18);
        float bevel = 1.0 - smoothstep(0.0, 9.0, edge);
        c = mix(c, a, bevel * 0.75);
    } else {
        // Cyber: deep gradient with neon edge glow.
        float3 bottom = c * 0.18 + float3(0.02, 0.03, 0.12);
        c = mix(c, bottom, smoothstep(0.0, 1.0, uv.y));
        float glow = exp(-edge / 10.0);
        c += a * glow * 0.85;
        float scan = 0.5 + 0.5 * sin(position.y * 0.6);
        c *= 0.97 + scan * 0.03;
    }

    // Strictly zero sweep contribution at rest (`sweep <= 0` or `sweep >= 1`).
    float env = sweepEnvelope(sweep);
    if (env > 0.0) {
        if (k == 0) {
            float luma = dot(float3(base.rgb), float3(0.299, 0.587, 0.114));
            if (luma > 0.55) {
                c = applyChampagneSilkSweep(c, uv, position, sweep, env);
            } else {
                c = applyMorningLightSweep(c, uv, sweep, env, 0.34);
            }
        } else if (k == 1) {
            c = applyMorningLightSweep(c, uv, sweep, env, 0.32);
        } else if (k == 2) {
            c = applyRefractiveSweep(c, uv, position, edge, sweep, env, a, false);
        } else if (k == 3) {
            c = applyRefractiveSweep(c, uv, position, edge, sweep, env, a, true);
        } else {
            c = applyCyberScanlineSweep(c, uv, position, sweep, env);
        }
    }

    c = clamp(c, 0.0, 1.0);
    return half4(half3(c) * color.a, color.a);
}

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

/// Gaussian light band travelling diagonally from top-left (progress 0) to
/// bottom-right (progress 1). Exactly zero at both ends so Live Photos
/// start and end on the still frame.
static float sweepBand(float2 uv, float progress, float width) {
    if (progress <= 0.0 || progress >= 1.0) { return 0.0; }
    float diagonal = (uv.x + uv.y) * 0.5;
    float center = mix(-0.35, 1.35, progress);
    float x = (diagonal - center) / width;
    float envelope = sin(progress * M_PI_F);
    return exp(-x * x) * envelope;
}

// MARK: - Material

/// Programmatic cabinet materials.
///
/// kind: 0 matte lacquer, 1 wood, 2 brushed metal, 3 frosted acrylic, 4 cyber neon.
/// base / accent meaning depends on the kind (see SkinMaterials.swift).
/// sweep: 0 for stills, 0...1 drives the light sweep for Live Photos.
[[ stitchable ]] half4 cabinetMaterial(
    float2 position, half4 color, float2 size, float kind, half4 base, half4 accent, float sweep
) {
    float2 uv = position / max(size, float2(1.0));
    float3 c = float3(base.rgb);
    float3 a = float3(accent.rgb);
    int k = int(kind + 0.5);
    float edge = edgeDistance(position, size);
    float3 sweepColor = float3(1.0);
    float sweepStrength = 0.35;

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
        sweepColor = float3(1.0, 0.92, 0.78);
        sweepStrength = 0.25;
    } else if (k == 2) {
        // Brushed metal: horizontal streaks plus anisotropic highlight bands.
        float streak = valueNoise(float2(position.x * 0.012, position.y * 1.1));
        float fine = hash21(float2(floor(position.y * 2.0), 7.0)) - 0.5;
        c *= 0.9 + streak * 0.2 + fine * 0.05;
        float band1 = exp(-pow((uv.y - 0.28) / 0.13, 2.0));
        float band2 = exp(-pow((uv.y - 0.72) / 0.2, 2.0)) * 0.5;
        c = mix(c, a, clamp(band1 * 0.6 + band2 * 0.4, 0.0, 1.0));
        sweepColor = a;
        sweepStrength = 0.7;
    } else if (k == 3) {
        // Frosted acrylic: milky body, bright polished bevel.
        float frost = hash21(floor(position * 1.5)) - 0.5;
        c *= 1.0 + frost * 0.035;
        c = mix(c, float3(1.0), smoothstep(0.0, 1.0, 1.0 - uv.y) * 0.18);
        float bevel = 1.0 - smoothstep(0.0, 9.0, edge);
        c = mix(c, a, bevel * 0.75);
        sweepStrength = 0.6;
    } else {
        // Cyber: deep gradient with neon edge glow.
        float3 bottom = c * 0.18 + float3(0.02, 0.03, 0.12);
        c = mix(c, bottom, smoothstep(0.0, 1.0, uv.y));
        float glow = exp(-edge / 10.0);
        c += a * glow * 0.85;
        float scan = 0.5 + 0.5 * sin(position.y * 0.6);
        c *= 0.97 + scan * 0.03;
        sweepColor = a;
        sweepStrength = 0.55;
    }

    float band = sweepBand(uv, sweep, 0.12);
    c = mix(c, sweepColor, band * sweepStrength);

    c = clamp(c, 0.0, 1.0);
    return half4(half3(c) * color.a, color.a);
}

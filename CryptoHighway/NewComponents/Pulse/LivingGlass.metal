//
//  LivingGlass.metal
//  CryptoHighway
//
//  UFUK IZGARASI — v2 (Görsel Devrim · Yama 1.1 · HUKUM K15-c).
//  ------------------------------------------------------------------
//  v1 "nefes alan cam" HÜKÜMLE ÇÖPE GİTTİ: "açık renkli sisler var gibi…
//  kimse bunun için bedel ödemez." DERS (YASAKLAR): kontrastsız yumuşak
//  noise bu oyunun dili değil — dil KESKİNDİR (Matrix kolonları, hairline,
//  monospace). Yeni zemin İCAT DEĞİL MİRAS: oyunun adı CryptoHighway —
//  nötr odanın zemini GECE OTOYOLU UFKU: koyu zeminde ufka akan ince neon
//  ızgara, ufukta RDL nefesiyle (faz Swift'ten gelir) salınan parıltı
//  şeridi, çizgiler yavaşça İLERİ akar (yolda ilerleme = her gün geri
//  dönüş). Maliyet: birkaç fract/smoothstep — v1 noise'ından UCUZ (K15-d).
//
//  Köprü imzası v1 ile AYNI (LivingGlassLayer değişmeden çalışır):
//  (position, bounds, time, energy, breath, tint).
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// İnce keskin çizgi: d = merkezden uzaklık (0..0.5, fract uzayı), w = yarı genişlik.
static float lg_line(float d, float w) {
    float dist = min(d, 1.0 - d);            // fract sarmalı — iki kenara da bak
    return 1.0 - smoothstep(w * 0.35, w, dist);
}

[[ stitchable ]] half4 livingGlass(
    float2 position, float4 bounds,
    float time, float energy, float breath, half4 tint
) {
    float2 size = max(bounds.zw, float2(1.0, 1.0));
    float2 uv = (position - bounds.xy) / size;

    const float HORIZON = 0.38;              // ufuk yüksekliği (kartların arkası zemin)
    float e = clamp(energy, 0.0, 1.0);
    float amp = mix(0.72, 1.0, clamp(breath, 0.0, 1.0));   // nefes — söner değil, salınır

    float glow = 0.0;

    if (uv.y > HORIZON) {
        // ── ZEMİN: perspektif ızgara ─────────────────────────────────────
        float depth = uv.y - HORIZON;                    // 0 (ufuk) → 0.62 (ön)
        float persp = 1.0 / max(depth, 0.015);           // ufka doğru sonsuza

        // Dikey şeritler — ufka toplanan yol çizgileri.
        float lanesX = (uv.x - 0.5) * persp * 0.9;
        float vLine = lg_line(fract(lanesX), 0.035);

        // Yatay basamaklar — İLERİ AKIŞ: time ile bize doğru akar (yolculuk).
        float rows = persp * 0.5 + time * 0.55;
        float hLine = lg_line(fract(rows), 0.05);

        // Ufka doğru çizgiler sıklaşır → doğal solma; öne doğru güçlenir.
        float depthFade = smoothstep(0.0, 0.10, depth) * (0.35 + 0.65 * depth);
        // Yan kenarlarda sahne sakinleşir (kartlar merkezde nefes alsın).
        float edgeFade = 1.0 - smoothstep(0.30, 0.52, fabs(uv.x - 0.5));

        float grid = max(vLine, hLine * 0.8);
        glow += grid * depthFade * edgeFade * (0.06 + 0.16 * e) * amp;

        // Ufuk parıltı şeridi — yolun sonundaki şehir ışığı; nefesle salınır.
        float horizonBand = 1.0 - smoothstep(0.0, 0.05, depth);
        glow += horizonBand * (0.10 + 0.18 * e) * amp;
    } else {
        // ── GÖK: derin karanlık + ufka inen çok hafif ışıma ──────────────
        float skyDrop = smoothstep(HORIZON - 0.16, HORIZON, uv.y);
        glow += skyDrop * (0.03 + 0.06 * e) * amp;
    }

    float a = clamp(glow, 0.0, 0.28);
    half3 col = tint.rgb * half(a);
    return half4(col, half(a));              // premultiplied — temiz katman
}

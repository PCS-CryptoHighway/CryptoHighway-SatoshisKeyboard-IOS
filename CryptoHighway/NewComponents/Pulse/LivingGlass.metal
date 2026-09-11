//
//  LivingGlass.metal
//  CryptoHighway
//
//  UFUK IZGARASI — v2.1 (Görsel Devrim · Yama 1.1 · HUKUM K16-c).
//  ------------------------------------------------------------------
//  K15-c: v1 "sis" hükümle çöpe gitti. K16-c: ızgara yönü ONAYLANDI
//  ("daha anlamlı, karakteristik") ama doz düşüktü ("vay be dedirtmiyor").
//  v2.1 güçlendirmesi — maliyet sınıfı AYNI (fract/smoothstep):
//   • İKİ-TON NEON: yakın plan tint (cyan), ufuk tint2 (mor) — retrowave
//     imzası; renkler KANONDAN gelir (shader renk icat etmez).
//   • IŞIK KAPISI: ufkun merkezinde nefesle salınan dikey sütun — yolun
//     sonundaki hedef (THE GATE'e selam).
//   • GEÇİŞ PARLAMASI: öne akan yatay çizgi yakın plana girerken parlar
//     (yol hissi: şeritler altından kayıyor).
//  Nefes fazı Swift'ten (RDL kanonu); köprü imzasına tint2 eklendi.
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// İnce keskin çizgi: d = fract uzayında konum, w = yarı genişlik.
static float lg_line(float d, float w) {
    float dist = min(d, 1.0 - d);
    return 1.0 - smoothstep(w * 0.35, w, dist);
}

[[ stitchable ]] half4 livingGlass(
    float2 position, float4 bounds,
    float time, float energy, float breath,
    half4 tint, half4 tint2
) {
    float2 size = max(bounds.zw, float2(1.0, 1.0));
    float2 uv = (position - bounds.xy) / size;

    // K17 vitrin bulgusu: 0.38 ufuk, amblemin (y≈0.34) içinden geçiyordu —
    // bant+halka çakışması gürültünün parçasıydı. Aşağı alındı.
    const float HORIZON = 0.46;
    float e = clamp(energy, 0.0, 1.0);
    float amp = mix(0.72, 1.0, clamp(breath, 0.0, 1.0));

    float3 nearCol = float3(tint.rgb);
    float3 farCol = float3(tint2.rgb);

    float3 acc = float3(0.0);

    if (uv.y > HORIZON) {
        // ── ZEMİN: perspektif ızgara (iki-ton) ──────────────────────────
        float depth = uv.y - HORIZON;                    // 0 ufuk → 0.62 ön
        float persp = 1.0 / max(depth, 0.015);

        float lanesX = (uv.x - 0.5) * persp * 0.9;
        float vLine = lg_line(fract(lanesX), 0.040);

        float rowPhase = persp * 0.5 + time * 0.55;
        float hLine = lg_line(fract(rowPhase), 0.055);

        float depthFade = smoothstep(0.0, 0.10, depth) * (0.35 + 0.65 * depth);
        float edgeFade = 1.0 - smoothstep(0.34, 0.55, fabs(uv.x - 0.5));

        // K16-c doz ↑ — çizgi enerjisi belirgin, "vay" için kontrast.
        float grid = max(vLine, hLine * 0.85);
        float gridGlow = grid * depthFade * edgeFade * (0.10 + 0.24 * e) * amp;

        // GEÇİŞ PARLAMASI — yakın plandaki yatay şerit altımızdan kayarken
        // hafifçe yanar (hız hissi); K17: doz kısıldı (gürültü hükmü).
        float passing = hLine * smoothstep(0.30, 0.55, depth)
            * (0.07 + 0.10 * e) * amp;

        // Renk: ufka doğru MOR, öne doğru CYAN (retrowave iki-tonu).
        float depthMix = smoothstep(0.0, 0.45, depth);
        float3 gridCol = mix(farCol, nearCol, depthMix);
        acc += gridCol * (gridGlow + passing);

        // Ufuk şeridi — K17: "mor bant ekranı bölüyordu" → İNCE ve sakin
        // bir ufuk çizgisine indirildi (şehir ışığı fısıltısı, kuşak değil).
        float horizonBand = 1.0 - smoothstep(0.0, 0.028, depth);
        acc += farCol * horizonBand * (0.06 + 0.10 * e) * amp;
    } else {
        // ── GÖK: derin karanlık + ufka inen çok hafif mor ışıma ─────────
        float skyDrop = smoothstep(HORIZON - 0.14, HORIZON, uv.y);
        acc += farCol * skyDrop * (0.03 + 0.05 * e) * amp;
    }

    // K17 — IŞIK KAPISI ÇÖPE: amblem halkalarıyla çakışıyordu, "gürültüyü
    // artırmışsın" hükmünün ana kaynağıydı. Tek güçlü fikir yasası: zemin
    // = IZGARA + ince ufuk. (YASAKLAR: gürültüyle güçlendirme.)

    float a = clamp(max(max(acc.r, acc.g), acc.b), 0.0, 0.34);
    return half4(half3(acc), half(a));       // premultiplied — temiz katman
}

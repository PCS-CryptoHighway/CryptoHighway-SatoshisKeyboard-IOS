//
//  LivingGlass.metal
//  CryptoHighway
//
//  LIVING GLASS — NEFES ALAN EKRAN (Görsel Devrim · Yama 1 · VIZYON-GORSEL §5).
//  ------------------------------------------------------------------
//  Balatro dersi: tam-ekran arkaplan shader'ı tek başına oyun kimliği olur.
//  Bu doku GPU'da yaşar — StarfieldBackdrop'un CPU-Canvas donma dersine
//  takılmaz (per-frame iş fragment shader'da, ana thread'e maliyeti sıfıra
//  yakın). SwiftUI köprüsü: Rectangle().fill(ShaderLibrary.livingGlass(...)).
//
//  Nefes kanonu: RDLMotion.breathPeriod = 4.0 s (≈15 nefes/dk, sakin idle).
//  Shader'a hazır faz (breath 0…1) DIŞARIDAN gelir — süre sözlüğü Swift'te
//  tek kaynakta kalır, metal sayı icat etmez (RDL yasası).
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// ── küçük gürültü çekirdeği ────────────────────────────────────────────────
// Klasik hash tabanlı value-noise; 2 oktav yeter (arkaplan, yıldız değil).
static float lg_hash(float2 p) {
    return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453123);
}

static float lg_noise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    float a = lg_hash(i);
    float b = lg_hash(i + float2(1.0, 0.0));
    float c = lg_hash(i + float2(0.0, 1.0));
    float d = lg_hash(i + float2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// ── LIVING GLASS ───────────────────────────────────────────────────────────
// position : piksel uzayı (fill ShapeStyle)
// bounds   : .boundingRect (x, y, w, h)
// time     : saniye (yavaş akış için)
// energy   : 0…1 — dokunun genel canlılığı (faz/etkileşim yükseltir)
// breath   : 0…1 — nefes fazı (Swift RDLMotion.breathPeriod'dan üretir)
// tint     : doku rengi (nötr oda: brandCyan; doktrin dünyaları kendi rengini
//            geçebilir — shader renk İCAT ETMEZ, kanon Swift'ten gelir)
[[ stitchable ]] half4 livingGlass(
    float2 position, float4 bounds,
    float time, float energy, float breath, half4 tint
) {
    float2 size = max(bounds.zw, float2(1.0, 1.0));
    float2 uv = (position - bounds.xy) / size;

    // İki katman yavaş akış — cam arkasında süzülen ışık.
    float2 drift1 = float2(time * 0.016, time * -0.011);
    float2 drift2 = float2(time * -0.009, time * 0.013);
    float n1 = lg_noise(uv * 3.0 + drift1);
    float n2 = lg_noise(uv * 7.0 + drift2 + n1 * 0.6);
    float glass = n1 * 0.65 + n2 * 0.35;

    // Nefes — doku genliği 0.72…1.0 arası salınır (asla sönmez, asla bağırmaz).
    float amp = mix(0.72, 1.0, breath);

    // Odak merkezi hafif aydınlık, kenarlar sakin (mevcut vinyetle kavga etmez).
    float2 centered = uv - float2(0.5, 0.42);
    float focus = 1.0 - smoothstep(0.15, 0.85, length(centered) * 1.6);

    // Toplam ışıma — energy tavanı düşük tutar: bu bir ZEMİN, havai fişek değil.
    float glow = glass * amp * (0.05 + energy * 0.16) * (0.55 + focus * 0.45);

    // İnce cam damarları — yüksek oktavın keskin ucu, çok seyrek parlar.
    float vein = smoothstep(0.78, 0.98, n2) * energy * 0.10 * amp;

    float a = clamp(glow + vein, 0.0, 0.30);
    half3 col = tint.rgb * half(a);
    return half4(col, half(a));   // premultiplied — plusLighter'sız temiz katman
}

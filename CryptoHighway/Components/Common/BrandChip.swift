//
//  BrandChip.swift
//  CryptoHighway
//
//  RDL mikro-çip TEK reçetesi (dalga 3 eliminasyonunun komponent hali):
//  fill accent.opacity(0.12) + strokeBorder accent.opacity(0.4) 0.5pt.
//  Codebase'de üç ayrı çip reçetesi gezmişti — değerler dalga 3'te
//  normalize edildi; yeni çipler BU komponenti kullanır, mevcutlar
//  fırsat buldukça geçirilir.
//
//  RDL KURALI: kart/modal başına en fazla 2 çip (süs envanteri şişmesin);
//  mikro-etiket tipografisi = mono (gövde Inter'de kalır); brandGold çip
//  YALNIZ kazanılmış şeyler için (dolu-gold unvan kapsülü ayrı kalıptır,
//  bu komponent değil).
//
//  ═══ 🔒 GÖÇ SAYIMI KAPANDI (2026-08-17) — "kalan ~12 site" ÖLÇÜLDÜ ═══════
//  Envanter kalemi [191] bu göçü *"kalan ~12 site"* diye taşıyordu ve kendi
//  itirafıyla **liste İSİMSİZDİ**, yani iş tanımlanamıyordu. Sayıldı:
//  `Capsule()` + `fill(…opacity(0.12))` deseni **8 site** (bu dosyanın 2
//  isabeti hariç) — 12 değil. Ve sekizin sınıflandırması göç programının
//  premisini ÇÜRÜTTÜ:
//
//   · ÇİP ŞEKLİNDE olan yalnız 2 site, ve İKİSİ DE bu komponente SIĞMIYOR:
//       — `LFAOmegatsuResultHost:916` → `fill(cyan)` + `stroke(lineAccent)`
//         = İKİ AYRI RENK; BrandChip tek `accent` alır → yapısal olarak
//         ifade edilemez (geçirmek görüntüyü DEĞİŞTİRİR).
//       — `PackRevealHost:356` → padding 14/7; bu komponentin iki boyutu
//         6/2 (.small) ve 10/5 (.regular) → geçirmek GÖRÜNÜR bir boyut
//         değişimi olurdu. *(Değeri yine de düzeltildi, aşağıya bak.)*
//     Yani siteler "tembellikten" elle yazılmamış; komponentin kapsamı
//     onları KARŞILAMIYOR.
//   · `LFAOmegatsuResultHost:591` → değerleri BİREBİR aynı (0.12 / 0.4 /
//     0.5) ama korumalı tören yüzeyinde; geçiş salt tekrar-temizliği olur,
//     kazanç < risk → BIRAKILDI, gerekçesi burada yazılı.
//   · 3 site ÇİP DEĞİL, SEGMENT/FİLTRE butonu (`AchievementsView:178,204` ·
//     `Inventory:286` — `isSelected ? renk : renk.opacity(0.12)`, stroke YOK,
//     seçili hâli VAR). Bu komponentin seçili durumu yok ve daima stroke
//     çizer → geçirmek onları BOZAR. Onların kanonik öğesi planda ayrıca
//     ilan edilmiş: **`TabBarItem`** ("4 el-yapımı segment varyantının
//     kanonik öğesi"). Yanlış kovaya konmuşlardı.
//   · 1 site düz zemin (`CharacterHeroCard:667` — stroke yok,
//     `allowsHitTesting(false)`) ve o dosya korumalı emsal ("SAĞLAM sınıfı,
//     DOKUNULMAZ, emsal alınır").
//
//  ⚖ TEK GERÇEK SAPMA DÜZELTİLDİ: `PackRevealHost:356` stroke `0.35` →
//  **`0.4`** (kanonik). Gerekçesi olmayan tek değer sapmasıydı — "üç ayrı
//  çip reçetesi" kalıntısı. Komponente geçirilmedi (padding), yalnız değer
//  hizalandı: 0.5pt kenarda 0.05 alfa = algı-altı, tören karakteri
//  değişmiyor.
//
//  ⚖ SEALED-by-design: `RankUserScore:254` ("YOU" rozeti) stroke 0.7 / 1pt
//  ile bilerek AYRIKTIR — dosyanın yorumu *"kendi satırın kimlik işareti
//  ('kendini tanı'), yalnız isCurrentUser'da çizilir"* diyor. Tek işi GÖZE
//  ÇARPMAK olan bir işareti jenerik çip reçetesine indirmek onu zayıflatır.
//  Aynı istisna sınıfı yukarıdaki "dolu-gold unvan kapsülü" notuyla aynıdır.
//
//  Bir sonraki denetim "~12 site" derse: sayım YAPILDI, listesi yukarıda,
//  geriye açık göç KALMADI.
//

import SwiftUI

struct BrandChip<Content: View>: View {
    enum Size {
        case small      // satır-içi rozet (9pt bağlamı)
        case regular    // footer pill (10-11pt bağlamı)
    }

    let accent: Color
    var size: Size = .small
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, normalizeWidth(size == .small ? 6 : 10))
            .padding(.vertical, normalizeHeight(size == .small ? 2 : 5))
            .background(
                Capsule()
                    .fill(accent.opacity(0.12))
                    .overlay(
                        Capsule()
                            .strokeBorder(accent.opacity(0.4), lineWidth: 0.5)
                    )
            )
    }
}

extension BrandChip where Content == Text {
    /// Standart metin çipi — mono/black/tracking reçetesi gömülü.
    init(_ text: String, accent: Color, size: Size = .small) {
        self.accent = accent
        self.size = size
        self.content = {
            Text(text)
                .font(.system(
                    size: normalize(size == .small ? 9 : 10),
                    weight: .black,
                    design: .monospaced
                ))
                .foregroundStyle(accent)
                .tracking(0.8)
        }
    }
}

extension View {
    /// RDL çip arka planı — fill accent 0.12 + strokeBorder accent 0.4 0.5pt.
    /// BrandChip komponentinin kullanılamadığı çip-benzeri yüzeyler için
    /// (çip-spesifik padding/içerik korunur — dinamik countdown, ikon+metin,
    /// bonus etiket vb.); yalnız reçete DEĞERLERİ tek kaynağa iner. Görsel
    /// çıktı birebir aynı, elle tekrarlanan Capsule().fill(0.12)+stroke(0.4)
    /// blokları tekilleşir.
    func brandChipBackground(accent: Color) -> some View {
        background(
            Capsule()
                .fill(accent.opacity(0.12))
                .overlay(Capsule().strokeBorder(accent.opacity(0.4), lineWidth: 0.5))
        )
    }
}

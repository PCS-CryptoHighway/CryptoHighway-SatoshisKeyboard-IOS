//
//  SKRozet.swift
//  CryptoHighway · Satoshi's Keyboard · rozet rolünün TEK geometrisi (M1-E · E-1)
//
//  ═══ ROL (plan §0.3 rol tablosu) ══════════════════════════════════════════
//  *"Rozet 700 · 10 px · 0,15 em · büyük harf · 18 px."*
//  Yazı yarısı `RDLYaziRolu.rozet`te zaten yaşıyordu; 18 px'lik BOY hiçbir
//  yerde uygulanmıyordu (DENETIM-M1B #10): on bir dosya `.rdlYazi(.rozet)`
//  çağırıp boyu, yatay payı ve çerçeveyi kendi elle çiziyordu — üç ayrı
//  köşe yarıçapı, iki ayrı yatay pay, bazısında boy yok. Aynı rol, on bir
//  görünüm. Rol kuralı "aynı rol = aynı görünüm" der; bileşen bunu YAPISAL
//  yapar: rozetin boyu ve payı burada, çağıran yalnız metin ve renk verir.
//
//  ═══ ÜÇ BİÇİM, TEK BOY ═════════════════════════════════════════════════════
//   · `.cerceve` — saç teli çerçeve, dolgu yok (GUIDE · LIVE · CARAVAN · OFFICIAL)
//   · `.dolgu`   — rengin kendisi dolgu, üstünde mürekkep (RANKED · FUN seçili)
//   · `.ciplak`  — yalnız yazı (OFFLINE · "…" bağlanıyor)
//  Köşe: `RDLOlcu.cipKosesi` (4) — ray çipiyle aynı aile; Capsule DEĞİL
//  (M0 taslağında rozetler köşeli, kapsül yalnız alt navigatör).
//
//  ⚠ MÜREKKEP KURALI: `.dolgu` biçiminde yazı rengi ÇAĞIRAN TARAFINDAN
//    seçilmez — dolgu `rdlVurgu` ise `rdlVurguUstu`, kimlik dolgusu (altın,
//    doktrin) ise `inkOnGold` (G6). Çağıran `murekkep:` vermezse vurgu
//    üstü varsayılır; altın dolgu için açıkça `inkOnGold` verir.
//
//  Nöbet: `rozet_geometri_guard` — `.rdlYazi(.rozet)` bu dosya dışında ham
//  `Capsule`/`frame(height:)` ile birleşirse kırmızı.
//

import SwiftUI

struct SKRozet: View {
    enum Bicim { case cerceve, dolgu, ciplak }

    let metin: String
    var renk: Color = .rdlSoluk
    var bicim: Bicim = .cerceve
    /// Yalnız `.dolgu`: dolgunun üstündeki mürekkep. Varsayılan vurgu üstü.
    var murekkep: Color = .rdlVurguUstu
    /// İsteğe bağlı önek glifi — `● LIVE`nin noktası gibi. Renk rozetin rengi.
    var nokta: Bool = false
    /// İsteğe bağlı SF Symbol (RDL: ham piktograf yok — P02 sonuç dizisi ✓/✕ `checkmark`/`xmark`, Brif 548).
    /// Yazı rolünün boyunda, rozetin renginde; `metin` boşsa yalnız sembol. Varsayılan `nil` = bugünkü rozet birebir.
    var sembol: String? = nil

    var body: some View {
        HStack(spacing: normalize(4)) {
            if nokta {
                Circle().fill(renk).frame(width: normalize(6), height: normalize(6))
            }
            if let sembol {
                Image(systemName: sembol)
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .accessibilityHidden(true)
            }
            // Rozet çarpan taşıyabilir ("RARE 3x"): kasa x'i büyütmesin —
            // tek yol `RDLCarpanliMetin` (KARAR 62 b; çarpansız metinde aynı çıktı).
            if !metin.isEmpty || sembol == nil {
                // #458 (AX1 ref402: «SEN» / «AD YOK» %87'ye küçülüyordu): adlı sözleşme `skSatirSarar(dogalEn: true)` —
                // tek satır, DOĞAL en; ölçek tabanı yok.
                // Rozet içinde sözcük bölünmez; sığmazsa rozet büyür (dış `fixedSize`), satırı sarmak çağıranın işi.
                RDLCarpanliMetin(metin)
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
            }
        }
        .foregroundStyle(bicim == .dolgu ? murekkep : renk)
        .rdlTusIcBoslugu(.rozet, 6)
        // #458: boy TABAN (L'de 18 pt, bugünkü rozet aynı); AX1'de yazı 18 pt'ye sığmayınca sabit boy yazıyı
        // küçültüyordu (`skTekSatir` ölçek tabanı) — şimdi rozet yazıyla büyür.
        .frame(minHeight: RDLOlcu.rozetYuksekligi)
        // Dolgu KART MALZEMESİ değildir (`kap_zemini_guard` Z1 kart kabını
        // sayar); rozet rengin kendisini giyer — `background(_:in:)` idiomu.
        .background(bicim == .dolgu ? renk : .clear,
                    in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .overlay {
            if bicim == .cerceve {
                RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                    .stroke(renk.opacity(0.6), lineWidth: 1)
            }
        }
        .fixedSize()
    }
}

//
//  SKDunyaKoku.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Bir dünyanın (ve pil tarafının) KÖK EKRANI.
//
//  ═══ ON PİL TARAFININ BEŞİ BUGÜN GERÇEK, BEŞİ HENÜZ YOK ═══════════════════
//  Ölçüldü, tahmin edilmedi:
//    · Train · Dōjō      → `LFAPlayView`  (resmi CH LFA)      ✅ var
//    · Keyboard · Wshop  → SK Inventory   (M2)                 ✕ yok
//    · Signal · Signals  → `Signal`       (resmi CH Signal)   ✅ var
//    · Pro               → `CryptoView`   (resmi CH Pro)      ✅ var
//    · Fun / Ranked      → SK CryptoTerminal (M1-D)            ✕ yok
//    · Train · Lessons   → Train (içerik hattı)                ✕ yok
//    · Keyboard · Legend → Legend (M3)                         ✕ yok
//    · Signal · SK·AI    → SK·AI (M1-D)                        ✕ yok
//
//  ⚠ OLMAYAN BİR EKRANIN YERİNE YAKIN BİR EKRAN KONMADI. "Fun terminali"
//    yerine CH'nin Item Terminal'ini göstermek kareyi doldururdu ve bir
//    karneyi YALANLARDI: ölçen kişi o dünyanın yapıldığını sanırdı. Boş olan
//    boş görünür ve hangi kilometre taşında doğacağını söyler.
//
//  ⚠ "Oyuncu ekranında inşaatçı notu bulunmaz" (§0.3) kuralıyla çelişmez:
//    `KabukModu` varsayılanı `.classic`, yani bu yüzeyi bugün hiçbir oyuncu
//    görmüyor. Ekran doğduğu gün bu bekleme kartı KENDİLİĞİNDEN düşer —
//    `SKDunyaKoku` o dalı gerçek görünümle doldurur.
//

import SwiftUI

struct SKDunyaKoku: View {
    let dunya: SKDunya
    let pilDegeri: String

    var body: some View {
        switch (dunya, pilDegeri) {
        case (.train, "dojo"):
            LFAPlayView()
        case (.signal, "signals"):
            Signal(onOpenMarket: {})
        case (.pro, _):
            CryptoView()
        default:
            SKBekleyenDunya(dunya: dunya, pilDegeri: pilDegeri)
        }
    }
}

// MARK: - Bekleyen dünya

/// Henüz yazılmamış bir dünyanın kökü. Sahte veri YOK, örnek kart YOK:
/// yalnız dünyanın adı, hangi kilometre taşında doğacağı ve orada YAŞAYACAK
/// çiplerin listesi — yani rayın kendisi, dürüstçe "henüz yok" diyerek.
struct SKBekleyenDunya: View {
    let dunya: SKDunya
    let pilDegeri: String

    private var tas: String {
        // Rayın ilk çipi bu dünyanın köküdür ve `.kok` taşır; kilometre taşı
        // bilgisi rayın İKİNCİ çipinden okunmaz — dünyanın kendi tablosundan
        // gelir. Tek yer: aşağıdaki eşleme.
        switch (dunya, pilDegeri) {
        case (.terminal, _):    return "M1-D"
        case (.train, _):       return AppLocale.t("sk.pending.content", value: "content line")
        case (.keyboard, "workshop"): return "M2"
        case (.keyboard, _):    return "M3"
        case (.signal, _):      return "M1-D"
        case (.pro, _):         return "M1-E"
        }
    }

    /// Rayın ilk çipi bu dünyanın köküdür (plan §0.3).
    private var kok: SKCip {
        dunya.ray(pilDegeri).first
            ?? SKCip(ad: dunya.rawValue, hedef: .henuzYok(tas))
    }

    var body: some View {
        VStack(spacing: normalize(12)) {
            Spacer(minLength: 0)

            Text(AppLocale.t(kok.dilAnahtari, value: kok.ad))
                .rdlYazi(.bolum)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("sk.pending.title", value: "NOT BUILT YET") + " · " + tas)
                .rdlYazi(.etiket)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)

            VStack(spacing: normalize(4)) {
                ForEach(dunya.ray(pilDegeri).dropFirst()) { cip in
                    Text(AppLocale.t(cip.dilAnahtari, value: cip.ad))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            .padding(.top, normalize(8))

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin)
    }
}

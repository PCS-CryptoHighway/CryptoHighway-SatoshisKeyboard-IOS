//
//  LFACost.swift
//  CryptoHighway
//
//  LFA'NIN OYUNCUYA GÖSTERİLEN SAYILARI — TEK KAYNAK.
//
//  ─────────────────────────────────────────────────────────────────────────────
//  NEDEN VAR (V15, 2026-08-17)
//
//  `LFAPlayView`in alt-etiket bloğunda şu yorum duruyordu:
//
//      "İki hâl, iki GERÇEK: kapalıyken bedeli (1M P1X), açıkken
//       pencereyi (BOSS · 3.7s) söyler. Sayılar sunucu config'inden."
//
//  🔴 SON CÜMLE YANLIŞTI. Sayılar sunucudan gelmiyordu; DÖRT yerde elle
//  yazılmıştı ve otorite başka bir repodaydı:
//
//    | Oyuncunun gördüğü | Elle yazıldığı yer                      | GERÇEK otorite |
//    |---|---|---|
//    | "1M P1X"          | en.lproj:1439 + tr.lproj:1447            | `lfa.service.ts:23` ONEGETSU_P1X_COST |
//    | "…(1M required)"  | `LFAStore.swift` reject toast'ı (İngilizce cümlenin İÇİNDE gömülü) | aynı |
//    | "BOSS · 3.7s"     | en.lproj:1440 + tr.lproj:1448            | `lfa.config.ts:3` OMEGATSU_PHASE_MS |
//
//  Yani sunucu bedeli değiştirirse istemci **üç yüzeyde birden yalan söyler**
//  ve hiçbir kapı bunu yakalamaz. Bu, §4.14.A turnusol-1'in (GERÇEK: *"ekrandaki
//  her sayı kod/veri kaynaklı mı"*) tam ihlali — ve en sinsi biçimi, çünkü
//  yanındaki yorum sayının kaynaklı olduğunu İDDİA ediyordu.
//
//  ⚠ BU DOSYA SAYIYI SUNUCUDAN ÇEKMEZ, AYNALAR — ve farkı bilerek yazıyorum.
//  Gerçek çözüm sayıyı `lfa:state_update` payload'ına eklemekti; ama LFA
//  MEKANİKLERİ DONUK ve protokole alan eklemek mekanik değişikliktir. O yüzden:
//  tek yerde ayna + sunucu tarafında o değeri ÇİVİLEYEN test
//  (`tests/lfa/onegetsu-cost-mirror.test.ts`). Sunucu değeri değişirse test
//  kırılır ve bu dosyanın güncellenmesi gerektiğini ADIYLA söyler.
//

import Foundation

enum LFACost {
    /// Onegetsu'nun P1X bedeli.
    /// 🔗 SUNUCU AYNASI: `src/features/lfa/lfa.service.ts:23`
    ///    `const ONEGETSU_P1X_COST = 1_000_000;`
    static let onegetsuP1X = 1_000_000

    /// Omegatsu (boss) fazının süresi, milisaniye.
    /// 🔗 SUNUCU AYNASI: `src/features/lfa/lfa.config.ts:3`
    ///    `OMEGATSU_PHASE_MS: 3700`
    static let omegatsuPhaseMs = 3_700

    /// Alt-etikette görünen kısa biçim ("1M"). Formatlayıcı depoda zaten var —
    /// yeni bir sayı biçimi İCAT EDİLMİYOR.
    /// dalga-8 (h.34 + KARAR 52): bedel P1X'tir, oyuncu SANAL $ görür
    /// (÷100): 1.000.000 P1X → "$10K" / "$10 B". Ad nöbet çapası için kaldı.
    static var onegetsuP1XShort: String { P1XSymbol.kisaBedel(Double(onegetsuP1X), dil: AppLocale.paraDili) }

    /// GEREK-0084 — UYARI metni bir FACT'tir ("yetersiz P1X" toast'ı): orada
    /// "1M" değil "1,000,000" yazılır. Kısa biçim yalnız PERFORMANS SÜRERKEN
    /// (R1 · oyun tuşunun alt etiketi) meşru kalır.
    /// dalga-8: tam sanal $ — "$10,000.00" / "$10.000,00".
    static var onegetsuP1XExact: String { P1XSymbol.dolar(Double(onegetsuP1X), dil: AppLocale.paraDili) }

    /// "3.7" / "3,7" — ondalık ayırıcı UYGULAMANIN diline uyar (TR virgül;
    /// KARAR 52 b: cihaz bölgesi değil — eskiden `Locale.current` okuyordu,
    /// TR bölgeli cihazda EN metne "3,7" basıyordu). Tek biçimleyici `SKSayi`
    /// (K6 · I-K6-7). Sayının KENDİSİ tek kaynaktan gelir, yalnız sunumu yerelleşir.
    static var omegatsuPhaseSecondsText: String {
        SKSayi.sayi(Double(omegatsuPhaseMs) / 1000, hane: 1, dil: AppLocale.paraDili)
    }
}

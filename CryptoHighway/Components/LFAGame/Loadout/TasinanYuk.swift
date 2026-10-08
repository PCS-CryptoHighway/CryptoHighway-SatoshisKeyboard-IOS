//
//  TasinanYuk.swift
//  CryptoHighway
//
//  TAŞINAN YÜK — ekipman kartının kendi sözünü tuttuğu yer (2026-09-15 · 21.206)
//  ============================================================================
//
//  ═══ KUSUR NEYDİ ═════════════════════════════════════════════════════════
//  Sayfanın başlığı aynen şunu vaat ediyor:
//
//        "Loadout & Stats.  Earned gear. SHARPER CHAINS."
//
//  Ama sayfa üç eşyayı YALITIK birer sayıyla gösteriyordu (+11,070% ·
//  11,010 APS · ×11,020) ve zincire ne olduğunu HİÇBİR YERDE söylemiyordu.
//  Yan yana duran üç sayı bir ENVANTERDİR. Bir LOADOUT ise sonucu olan bir
//  YAPILANDIRMADIR — ve bu sayfa sonucunu hiç kurmuyordu.
//
//  Üstteki "STATS" bloğu da yardım etmiyor: SCORE · COMBO · MR senin
//  GEÇMİŞİNİ söyler, kuşandığın şeyin GELECEĞE ne yaptığını değil.
//
//  ⇒ Sayfa, iddia ettiği şey DEĞİLDİ. Düzeltmek "daha iyi göstermek" değil,
//    eksik olan CÜMLEYİ kurmaktır.
//
//  ═══ NEDEN BU ÜÇ SAYI — ve neden uydurulmuş değil ════════════════════════
//  Yeni bir sayı TÜRETİLMEDİ (LFA mekaniği DONUK). Ekrana çıkan üç değer,
//  PLAY'e basıldığında motorun gerçekten yüklediği üç girdinin TA KENDİSİdir.
//  Zincir ölçüldü (yorum değil, tarama):
//
//      LFAViewModel.cpsMaxLimit / mugetsuMultiplier / cpsPerTrigger
//          → LFAButton.swift:182-185
//          → LFAStore.configureEquipmentStats(...)
//
//  Yani burada gösterilen şey bir ÖZET ya da bir ayna değil, motorun kendi
//  girdisidir. Bir loadout ekranının oyuncuya borcu tam olarak budur.
//
//  ═══ ÇIPLAK HÂL GÖSTERİLİR — çünkü tez bu ═══════════════════════════════
//  Oyunun tezi "it is going to hurt more"dır ve bir ekipmanın değeri ancak
//  YOKLUĞUNA karşı okunur. Bu yüzden her kadran, taşımadığında ne olduğunu
//  da söyler: tavan ÇIPLAK · çarpan ×1 · yığın YOK.
//  ⚠ ZERO LAW: çıplak hâl "0" diye BASILMAZ — sıfır bir ölçüm gibi görünür,
//    oysa söylenmek istenen "burada bir şey yok"tur.
//
//  ═══ SINIR — NE İDDİA ETMİYOR ════════════════════════════════════════════
//  Bu şerit "eşyalarının TÜM etkisi bu" DEMEZ ve diyemez: `KunyeEtkiDali`
//  sunucuda SEKİZ dal taşıyor, iOS motoru bu üçünü okuyor. Başlık o yüzden
//  "WHAT PLAY LOADS" — kapsam iddiası değil, KAYNAK beyanı.
//
//  ═══ HAREKET ════════════════════════════════════════════════════════════
//  Kendi animasyonu YOK. Sayı, hemen üstteki yuvanın töreni (`TorenVurusu`)
//  ile AYNI ANDA değişir: kuşanırsan yükselir, çıkarırsan çıplağa düşer.
//  Tören zaten tek jesttir; ikinci bir hareket eklemek onu bölerdi.
//

import SwiftUI

struct TasinanYuk: View {
    /// Motorun PLAY'de yüklediği üç girdi (LFAViewModel'den AYNEN).
    let tapTavani: Double
    let omegatsuCarpani: Double
    let atesYigini: Double?

    /// ÇIPLAK TABANLAR — `LFAViewModel`in kuşanımsız dönüşleriyle BİREBİR.
    /// Burada tekrar yazılmalarının sebebi okunabilirlik değil KIYAS: bir
    /// kadranın çıplak olup olmadığı, tabanına EŞİT olmasıyla belirlenir.
    private static let tapCiplak: Double = 0
    private static let omegatsuCiplak: Double = 1

    private var kadranlar: [(ad: String, deger: String?, ciplak: Bool)] {
        [
            (YukMetin.t("loadout.dial.tap"),
             tapTavani > Self.tapCiplak ? TrueScale.exactAmount(tapTavani, dil: AppLocale.paraDili) : nil,
             tapTavani <= Self.tapCiplak),
            (YukMetin.t("loadout.dial.omegatsu"),
             // KARAR 62 c (I-K6-9): çarpan sayı + küçük `x`, sonda; `×` yok.
             TrueScale.exactAmount(omegatsuCarpani, dil: AppLocale.paraDili) + "x",
             omegatsuCarpani <= Self.omegatsuCiplak),
            // 🔴 KENDİ ZERO LAW'IMI İLK KAREDE ÇİĞNEDİM (2026-09-15).
            //    `atesYigini == nil` yeterli sanmıştım; motor bu kadranı
            //    `.some(0)` olarak da döndürebiliyor ve şerit cyan bir "0"
            //    basıyordu — yani "sıfırlık bir ateş yığını TAŞIYORSUN" diyordu.
            //    SIFIR BİR TAŞIMA DEĞİL, TAŞIMAMANIN ADIDIR. Çıplaklık testi
            //    artık "yok VEYA sıfır"; öteki iki kadranın tabanıyla aynı
            //    mantık ([[feedback_yokluk_sifir_degil]]).
            (YukMetin.t("loadout.dial.fire"),
             (atesYigini ?? 0) > 0 ? TrueScale.exactAmount(atesYigini ?? 0, dil: AppLocale.paraDili) : nil,
             (atesYigini ?? 0) <= 0),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(YukMetin.t("loadout.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSolukIkincil)

            VStack(spacing: normalizeHeight(4)) {
                ForEach(kadranlar, id: \.ad) { kadran in
                    HStack(spacing: normalizeWidth(8)) {
                        Text(kadran.ad)
                            .rdlYazi(.satir)
                            .foregroundStyle(Color.rdlMetin.opacity(kadran.ciplak ? 0.35 : 0.6))

                        // Noktalı köprü — göz adı değere kayıtsız bağlar.
                        Rectangle()
                            .fill(Color.colorTextDark.opacity(0.12))
                            .frame(height: 1)

                        RDLCarpanliMetin(kadran.ciplak ? YukMetin.t("loadout.bare") : (kadran.deger ?? ""))   // `3x`: kasa x'i büyütmez
                            .rdlYazi(.satir)
                            .foregroundStyle(kadran.ciplak
                                             ? Color.rdlSolukIkincil
                                             : Color.brandCyan)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(
                        kadran.ciplak
                        ? YukMetin.tf("loadout.a11y.bare", kadran.ad)
                        : YukMetin.tf("loadout.a11y.carried", kadran.ad, kadran.deger ?? "")
                    )
                }
            }

            Text(YukMetin.t("loadout.note"))
                .rdlYazi(.mantra)
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

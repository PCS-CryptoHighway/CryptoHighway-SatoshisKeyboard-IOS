//
//  TradingDisclaimerFooter.swift
//  CryptoHighway
//
//  Plan §60 PASS 6 (2026-04-27) — Apple-safe inline disclaimer footer.
//
//  Pro tab activation (Plan §60.11) ile birlikte CryptoMarket-related her
//  sayfada bu footer reachable olmak ZORUNDA — Apple Guideline 1.4.1
//  (Misleading Financial) + 3.1.5(a) (Crypto sim virtual-only) compliance.
//
//  Plan §15.5 — "every simulated price surface uses inline disclaimer".
//  Reusable component sayesinde CryptoView, CoinDetailView, ProView,
//  PnlAnalysisView, Market.swift hepsi tek edit ile aligned.
//
//  Backend `disclaimerVM.tradingFooterText` döndürüyor; fallback
//  (`disclaimer.config.ts` DEFAULT_DISCLAIMERS.tradingFooter.text):
//    "Simulated prices from public data. No real trading occurs."
//

import SwiftUI

struct TradingDisclaimerFooter: View {
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    var body: some View {
        // 🔴 ŞERİT DEĞİL, DİP ÇİZGİSİ (2026-09-15 · Reader talimatı)
        //    *"main navigatörün altındaki, üstünde 'simulated prices for
        //    gameplay only...' yazan o gereksiz şey"*.
        //
        // ⚠ METİN KALDIRILAMAZ ve bunu söylemek borcumdur: Apple 3.1.5(a)
        //   kapsamında oyunun TÜM "SIMULATED" çerçevesinin dayanağıdır;
        //   `compliance_metin_guard` + `sim_cercevesi_guard --strict` çiviler.
        //   Silmek bir düzenleme değil bir RİSK KARARIDIR.
        //
        // ⇒ Kaldırılmadı, ŞERİT OLMAKTAN ÇIKARILDI: iki satırlık ortalanmış
        //   gri slab yerine TEK satırlık, sayfanın kendi dilinde ince bir dip
        //   çizgisi. Aynı cümle, çeyreği kadar yer. Nöbetin kuralı da bu:
        //   "üslup serbesttir, ÖZ değil."
        if !disclaimerVM.tradingFooterText.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(disclaimerVM.tradingFooterText)
                .rdlYazi(.mantra)
                // 🔴 UYARI OKUNMUYORSA UYARI DEĞİLDİR (2026-09-15 · 21.237)
                //    Türetildi: α=0.28 → 2.47:1, WCAG'ın İRİ metin eşiği olan
                //    3.0'ın bile altında. Bu satır "işlemler gerçek değildir"
                //    diyen hukuki metin; sönük olması onu süse çevirir.
                //    α=0.46 → 4.5 eşiği (kendi zemininde türetildi).
                //    M1-E E1-7: açık temada aynı α 3,4:1'e düşer → adsız α
                //    yerine rol `rdlSoluk` (her temada AA, M0 `--muted`).
                .foregroundStyle(Color.rdlSoluk)
                // ⚠ TEK SATIRA ZORLAMA KALDIRILDI: kare (`karne/probe/pro.png`)
                //   metni "Price dat…" diye KIRPILMIŞ gösterdi. Yarısı görünmeyen
                //   bir compliance cümlesi, olmayan bir cümledir — Reader'ın
                //   itirazı KUTUYA'ydı, metnin tamlığına değil. Artık sayfanın
                //   sonunda, ince mono dilde, TAM hâliyle sarıyor.
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(disclaimerVM.tradingFooterText)
            // KAYNAK İZİ — dip notun "fiyat verisi kamu akışından (Binance)"
            // cümlesinin izi. Metin sarılır; kod kendi boyunda kalır.
            // X414 (TF 2017 son tarama 2 ✗A): kodun 44 pt dokunma alanı
            // simetrikti (16 üst + 16 alt) ve kod şeridin TEPESİNDE durur —
            // üst 16 pt şeridin dışına, üstteki komşuya (Piyasa'nın «Tümünü
            // Kapat» yazısının alt yarısı) taşıyor, onun dokunuşunu çalıyordu.
            // K163 (b): hücre yalnız ŞERİDİN İÇİNE taşar — üstte 0, altta kodun
            // altındaki sütun (şerit en az hücre boyundadır, aşağıda).
            SKIzKodu("FKEZ4MKK")
                .environment(\.skIzKomsuPayi, AralikKomsuPayi(ust: 0, alt: SKDokunmaHucresi.taban))
            }
            // X414 · K163 (b) «boşluk yetmezse satır yükselir»: şerit en az bir
            // dokunma hücresi boyundadır; kodun hücresi şeridin içinde biter.
            .frame(minHeight: SKDokunmaHucresi.taban, alignment: .top)
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(2))
        }
    }
}

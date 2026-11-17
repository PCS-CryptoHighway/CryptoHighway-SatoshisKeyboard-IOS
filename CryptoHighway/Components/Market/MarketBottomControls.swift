//
//  MarketBottomControls.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct MarketBottomControls: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    /// X401 Ş2: serbest bakiye (P1X) — yön tuşlarının soluk kuralı (`SKEmirTusuGorunumu`, emir sayfasıyla aynı).
    @EnvironmentObject var userVM: UserViewModel

    let selectedSymbol: String
    let pnl: String
    let currentPrice: String

    @Binding var value: Double
    @Binding var limitInput: String
    @Binding var selection: Int
    @Binding var marginUsdInput: String
    @Binding var coinValue: Double

    // Action'lar
    let onCreateShort: () -> Void
    let onCreateLong: () -> Void
    let onHarvestAction: () -> Void

    // Loading State
    let isLoading: Bool
    /// X358 tur 13 § 4 — Piyasa'nın emir fiyatı biliniyor mu (`marketVM.lastPrice > 0`). Short / Long sayfa açmadan emri
    /// DOĞRUDAN yollar (`MarketScreenViewModel.createOrder`): MARKET emri fiyat gelene dek kapalı, LIMIT (kendi fiyatı) açık.
    var fiyatBilinen: Bool = true

    var onLeverageInteraction: () -> Void = {}
    // Z-05 — equip rotası için (kökte enjekte, yeni kaynak değil).
    @EnvironmentObject var router: MainFlowRouter

    /// X358 — klavye GERÇEKTEN yok: yuva hâli geldi ve crypto yuvasında klavye yok (`LongShortSheet.keyboardMissing` kuralı).
    /// Önbellek boşken bilinmiyor; «yok» denmez.
    private var klavyeYok: Bool { !lfaVM.badgeSlots.isEmpty && !lfaVM.isKeyboardEquipped }
    /// X358 — yuva hâli henüz bilinmiyor (önbellek boş); nedeni `LeverageLimitMarket`in klavye satırı söyler.
    private var klavyeBilinmiyor: Bool { lfaVM.badgeSlots.isEmpty }
    /// X358 tur 13 § 8 — yuva isteği DÜŞTÜ (önbellek boş + nedeni var): tuşlar soluk (kapalı ve nedeni klavye satırında);
    /// istek uçarken soluk değil (emir yüklenirkenki kalıp).
    private var klavyeHatali: Bool { lfaVM.badgeSlots.isEmpty && lfaVM.badgeSlotsHali != nil }
    /// X358 tur 13 § 4 — MARKET kipi (`selection != 0`; 0 = Limit, `MarketScreenViewModel.isLimitOrder`) ve fiyat yok.
    private var fiyatBekleniyor: Bool { selection != 0 && !fiyatBilinen }

    var body: some View {
        VStack(spacing: 0) {
            CoinAction(text: selectedSymbol, pnl: pnl)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))

            ActionButton(
                shortAction: onCreateShort,
                action: onHarvestAction,
                longAction: onCreateLong,
                yonKapali: fiyatBekleniyor,   // X358 tur 13 delta: fiyat kapısı yalnız Short / Long; Harvest fiyat istemez
                // X401 (33. denetim Ş2): tutar serbest bakiyenin üstünde → yön tuşları soluk (yalnız görünüm). Gönderilen
                // sayıyla aynı: `MarketScreenViewModel.createOrder` `coinValue.rounded(.down)` × 100 P1X.
                yonSoluk: SKEmirTusuGorunumu.bakiyeyiAsiyor(
                    tutarP1x: P1XSymbol.p1x(dolarGirdisi: coinValue.rounded(.down)),
                    serbestP1x: userVM.wallet?.marketAvailableBalance
                ),
                // X401 · 33-delta ŞD3: kutudaki sayı belirsiz / okunamaz → istek yok, Onay 296 sözü.
                // 33-delta ŞE1: kesin sınırı aşan teminat da okunamaz (istek yok, söz) — sessiz `return` değil.
                yonSayiOkunamaz: SKTutarGirdisi.teminatOkunamaz(marginUsdInput)
            )
            // X358 (denetim tur 11 § 4): yuva hâli bilinmezken (önbellek boş: istek uçuyor ya da düştü) tuşlar emir
            // yüklenirkenki kalıpla kapalı — kilitli değil, soluk değil (`isLoading` aynı tuşları soluklatmadan kapatır);
            // nedeni üstteki klavye satırı söyler. «Soluk + KLAVYEYİ KUŞAN» yalnız klavyenin GERÇEKTEN olmadığı hâlde.
            .disabled(isLoading || klavyeYok || klavyeBilinmiyor)
            .opacity(klavyeYok || klavyeHatali ? 0.4 : 1.0)
            .padding(.top, normalizeHeight(12))

            // Z-05 — sessiz `disabled + opacity 0.4` çıkmazdı: oyuncu NEDEN
            // basamadığını ve NEREDE düzelteceğini görmüyordu. Sebep + rota
            // (emsal: LongShortSheet.goToEquipScreen — aynı varış).
            if klavyeYok {
                Button {
                    hapticFeedback()
                    router.pushCryptoEquipment()
                } label: {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "keyboard")
                            .font(.system(size: normalize(11), weight: .bold))
                        Text(AppLocale.t("trade.keyboard.equip"))
                            .rdlYazi(.bolum)
                    }
                    .foregroundStyle(Color.brandCyan)
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(8))
            }

            LeverageLimitMarket(
                value: $value,
                limitInput: $limitInput,
                selection: $selection,
                marginUsdInput: $marginUsdInput,
                coinValue: $coinValue,
                onSliderTouch: onLeverageInteraction
            )
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(20))
        }
        .background(Color.rdlDerinlik)
        // X355 (TF 2017 doğrulama 0be0d890 · Y2) — klavye hâlinin kaynağı `lfaVM.badgeSlots` (crypto yuvası 3) ve onu
        // yalnız Pro'nun `MarketProvenanceLine`ı istiyordu: soğuk açılışta Pro'ya girmeden Fun › Piyasa «KLAVYE YOK»
        // diyor, Short · Long kilitli kalıyordu. Aynı emsal (`MarketProvenanceLine` · `LongShortSheet`): yaprakta, tek
        // atış, yalnız önbellek boşken; `.task` kuruluş turundan sonraki tura.
        .task {
            if lfaVM.badgeSlots.isEmpty { lfaVM.fetchAllBadgeSlots() }
            // X358 tur 13 § 8 — düşen istek ekran görünürken GERİ ÇEKİLEREK yeniden istenir: uygulamanın tek yoklama
            // politikası `IstekGeriCekilme` (taban 1 sn · ×2 · tavan 30 sn · sarsıntı; iki formül yok). Uçan istek varken
            // istenmez; kalıcı hâlde (hesap yok · modül kapalı) döngü biter. `.task` ekranla iptal olur, önbellek dolunca biter.
            var deneme = 1
            while !Task.isCancelled, lfaVM.badgeSlots.isEmpty {
                let bekle = IstekGeriCekilme.gecikme(deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1))
                try? await Task.sleep(nanoseconds: UInt64(bekle * 1_000_000_000))
                guard !Task.isCancelled else { return }
                if lfaVM.badgeSlotsHali == .hesap || lfaVM.badgeSlotsHali == .kapali { return }
                // X358 tur 13 delta § 4: uygulama arka plandayken istemez; ön plana dönünce sıradaki turda sürer
                // (okuma anında `applicationState`, `SKSinyalSeridi` emsali).
                guard UIApplication.shared.applicationState == .active else { continue }
                if lfaVM.badgeSlotsHali != nil, !lfaVM.badgeSlotsUcuyor {
                    lfaVM.fetchAllBadgeSlots()
                    deneme += 1
                }
            }
        }
    }
}

//
//  HistoryDetailView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Kingfisher
import SwiftUI

struct HistoryDetailView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    let params: HistoryDetailParams

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // Bölge RDL dili — starfield backdrop (History ekranıyla hizalı).
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(starCount: 24, height: normalizeHeight(200), accent: Color.brandCyan)
                    .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // Mono HUD strip (History dilinin eşi).
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                    Text(AppLocale.t("history.tradeDetail"))
                        .foregroundStyle(Color.brandCyan)
                        .rdlYazi(.bolum)
                    Spacer()

                    // 🔴 Apple 3.1.5(a) — EKRAN DÜZEYİ SİMÜLE ÇERÇEVESİ (2026-08-22).
                    //
                    // KUSUR NEYDİ: bu ekran zincirin EN AÇIK fiyat beyanını
                    // basıyor — "Rate: 1 X = <fiyat> Y" (`formattedPrice(
                    // params.price)`) — üstelik "Status: Success" ve "Paid /
                    // Received" satırlarıyla birlikte. Yani bir MAKBUZ gibi
                    // okunuyordu ve `SIMULATED|TradingDisclaimerFooter`
                    // isabeti SIFIRDI.
                    //
                    // İKİZ EKRAN KURALI: HistoryView ile bu ekran aynı HUD
                    // şeridini paylaşan ikizlerdir. Kusur tek yerde
                    // kapatılsaydı ikizinde YAŞARDI — bu yüzden işaret
                    // ikisine de AYNI biçimde kondu.
                    //
                    // ⚠ `TradingDisclaimerFooter()` BİLEREK KULLANILMADI:
                    // metni "Price data via public market data feeds (e.g.
                    // Binance)" diyor; buradaki oran SANAL EŞYA takasıdır
                    // (`params.baseName`/`quoteName`), Binance'ten gelmez.
                    // Yanlış yüzeye konan doğru bileşen, uyumluluk metnini
                    // yanlış bir KÖKEN BEYANINA çevirirdi.
                    //
                    // Ekran kaydırılmıyor (sabit VStack) → tek rozet oran
                    // satırıyla AYNI ANDA görünür. "SIMULATED" kanonik EN →
                    // yeni i18n anahtarı YOK.
                    Text(AppLocale.t("sim.badge"))
                        // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard` · `SelectPairSheet`).
                        .rdlYazi(.rozet)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.horizontal, normalizeWidth(6))
                        .padding(.vertical, normalizeHeight(2))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.rdlMetin.opacity(0.18), lineWidth: 0.5)
                        )
                        .skTekSatir()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                ZStack {
                    // 1. Quote Image (Altta kalan)
                    ItemIcon(itemCode: nil, imageUrl: params.quoteImage, size: normalizeWidth(64))
                        .clipShape(Circle())
                        .background(Circle().fill(Color.rdlDerinlik))  // PNG arkası için

                    // 2. Base Image (Üstte kalan)
                    ItemIcon(itemCode: nil, imageUrl: params.baseImage, size: normalizeWidth(64))
                        .clipShape(Circle())
                        .background(Circle().fill(Color.rdlDerinlik))  // PNG arkası için
                        .overlay(
                            Circle()
                                .stroke(Color.rdlDerinlik, lineWidth: 4)  // Kesik efekti için stroke
                        )
                        .offset(x: normalizeWidth(24), y: normalizeWidth(24))
                }
                .padding(.top, normalizeHeight(20))

                Text("\(HistoryPara.ad(params.quoteName)) → \(HistoryPara.ad(params.baseName))")
                    .foregroundStyle(Color.rdlMetin)
                    .font(.inter(normalize(24), weight: .bold))
                    .padding(.top, normalizeHeight(48))

                Spacer()

                Label("Received", systemImage: "checkmark.circle")
                    .foregroundStyle(Color.rdlKazancCH)
                    .font(.inter(normalize(13), weight: .medium))
                    .padding(.vertical, normalizeHeight(6))
                    .padding(.horizontal, normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlKazancCH.opacity(0.1))
                    )

                VStack(spacing: normalizeHeight(24)) {
                    DetailRow(
                        title: "Paid",
                        value: "-\(HistoryPara.tutar(params.totalAmount, dolarli: HistoryPara.dolarli(params.quoteName, params.baseName)))",
                        valueColor: Color.rdlZararCH
                    )
                    DetailRow(
                        title: "Received",
                        value: params.quantity,
                        valueColor: Color.rdlKazancCH
                    )
                    DetailRow(
                        title: AppLocale.t("history.detail.rate"),
                        value:
                            HistoryPara.oranSatiri(quoteName: params.quoteName, baseName: params.baseName, price: params.price),
                        valueColor: Color.rdlMetin
                    )
                    DetailRow(
                        title: "Status",
                        value: "Success",
                        valueColor: Color.rdlKazancCH
                    )
                    DetailRow(
                        title: AppLocale.t("history.dateCreated"),
                        value: params.date,
                        valueColor: Color.rdlMetin
                    )
                }
                .padding(normalize(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .foregroundStyle(Color.rdlMetin.opacity(0.05))
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                // his:[YOK] — detaydan geri dönüş; gezinme animasyonu geri bildirimdir.
                Button {
                    router.pop()
                } label: {
                    Text("Dismiss")
                        .foregroundStyle(Color.rdlMetin)
                        .font(.inter(normalize(16), weight: .semibold))
                        .padding(.vertical, normalizeHeight(12))
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .foregroundStyle(Color.rdlMetin.opacity(0.05)))
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))
//                .padding(.bottom, normalizeHeight(20))
                .safeAreaPadding(.bottom)

            }
        }
        .pageTitle(AppLocale.t("page.tradeDetail"))
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    let valueColor: Color

    var body: some View {
        HStack {
            Text(title)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
            Spacer()
            Text(value)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(valueColor)
        }
    }
}


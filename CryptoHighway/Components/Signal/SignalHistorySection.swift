//
//  SignalHistorySection.swift
//  CryptoHighway
//

import SwiftUI

struct SignalHistorySection: View {
    @EnvironmentObject var signalVM: SignalViewModel

    /// BOŞ DURUMUN ÇIKIŞ KAPISI (2026-08-22). Boş hâl artık çıkmaz değil
    /// KAPIDIR ve kapının arkası EKRANIN KENDİ apply akışıdır — bu bölüm
    /// kendi rotasını AÇMAZ ([[feedback_route_at_birth]]: yeni rota/gesture
    /// doğurmuyoruz, var olanı çağırıyoruz).
    /// Additive-opsiyonel: verilmezse mevcut çağrı yerleri (ve #Preview)
    /// birebir aynı derlenir; `emptyState` kapıyı yalnız gerçekten
    /// uygulanacak bir sinyal VARKEN çizer.
    var onApply: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Onay 287 G4 (10): kartların ÜSTÜNDE listeyi adlandırır → bölüm başlığı (kart dışı).
            Text(AppLocale.t("signal.streakHistory"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(20))

            if signalVM.signalCards.isEmpty && !signalVM.isCardsLoading {
                // İKİ DURUM AYRI: "yükleyemedik" bir olgu iddiası DEĞİL,
                // "geçmişin yok" ise ÖYLE. İkisini aynı ekrana koymak
                // uygulamayı yalancı yapar (T4 DÜRÜST).
                if signalVM.cardsError != nil {
                    hataState
                } else {
                    emptyState
                }
            } else {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(signalVM.signalCards) { card in
                        SignalHistoryCard(card: card)
                            .onAppear {
                                if card.id == signalVM.signalCards.last?.id {
                                    signalVM.fetchSignalCards()
                                }
                            }
                    }

                    if signalVM.isCardsLoading {
                        ProgressView()
                            .tint(Color.rdlMetin)
                            .padding(.vertical, normalizeHeight(12))
                    }
                }
            }
        }
    }

    /// ULAŞILAMIYOR hâli — depo bu primitife zaten sahip (`EmptyListView`
    /// `isError:/retry:`, emsal `CryptoView`), ama bu bölüm kendi kutusunu
    /// çiziyor; aynı gramer korunur, YALNIZ dürüstlük eklenir.
    private var hataState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("signal.history.loadFail"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlZararCH)
                .multilineTextAlignment(.center)
            // 🔴 ÜÇÜNCÜ NÜSHA (2026-09-15 · hüküm 21.234 · ikiz ekran kuralı)
            //    Aynı kusur Notifications ve Signal'da kapatılmıştı; bu
            //    ÜÇÜNCÜSÜ. Oyuncu bir HATAYA çarpmış ve tek çıkışı düz metin
            //    gibi duruyordu — çıkış, çıkış gibi görünmeli.
            Button(AppLocale.t("common.retry")) {
                signalVM.cardsError = nil
                signalVM.fetchSignalCards()
            }
            .rdlTus(.ikincil)
            .buttonStyle(ScaleButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlKart)
        )
    }

    /// BOŞ hâli — ALTIN STANDART (glif → başlık → SEBEP → kapı).
    ///
    /// KUSUR (PK-gorsel-10, 2026-08-22 ölçümü): burada TEK soluk satır vardı
    /// (`signal.history.empty`, opacity 0.4). Glif YOK, sebep YOK, çıkış YOK
    /// — oyuncu "geçmişim neden boş, nasıl dolar" sorusunun cevabını EKRANDA
    /// bulamıyordu. Bu bir görme kusuru değil, bir SESSİZ KAYIPTI: depoda bu
    /// standardın beş emsali var (Inventory · History · Trade · LeaderBoard ·
    /// Forge) ve bu yüzey standardın SIFIR maddesini karşılıyordu.
    ///
    /// NEDEN BU ÇÖZÜM: kutu grameri korunur — ikizi `hataState` ile aynı
    /// kalsın ([[feedback_ikiz_ekran]]: tek yerde kapatılan kusur ikizinde
    /// yaşar; burada tersi de geçerli, tek yerde DEĞİŞEN gramer ikizi yalnız
    /// bırakır). Kanonik primitif `EmptyListView` yerine dört parça elle
    /// çizilir, çünkü primitif kendi 40pt dikey boşluğunu ve doktrin
    /// satırını getiriyor; bu bölüm bir kart-içi kutu, tam-ekran boşluk
    /// değil.
    ///
    /// KAPI KOŞULLU: uygulanacak bir sinyal yoksa (`signalData == nil`)
    /// buton ÇİZİLMEZ — `ApplySignalSheet` o hâlde "Total 0%" ile ölü açılır
    /// ve "Güncel Sinyali İncele" demek ortada sinyal yokken YALAN olurdu
    /// ([[feedback_var_olmak_anlamli_degil]]).
    private var emptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: normalize(24), weight: .light))
                .foregroundStyle(Color.rdlSolukIkincil)
                .padding(.bottom, normalizeHeight(2))

            Text(AppLocale.t("signal.history.empty"))
                .rdlYazi(.kartBasligi)
                .foregroundStyle(Color.rdlMetin.opacity(0.75))

            // SEBEP — "boş" bir olgu; oyuncunun bilmediği ŞART bu satırdadır.
            // Sahte kıtlık ya da zahmetsizlik dili YOK: yalnızca mekanik.
            Text(AppLocale.t("signal.history.empty.body"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))

            if signalVM.signalData != nil {
                Button {
                    hapticFeedback()
                    onApply()
                } label: {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: normalize(11), weight: .semibold))
                        Text(AppLocale.t("signal.history.empty.cta"))
                            .rdlYazi(.dugme)
                            .skHarfAraligi(1)
                            .skTekSatir()
                    }
                    .foregroundStyle(Color.rdlVurguUstu)
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(8))
                    .background(Capsule().fill(Color.brandCyan))
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(6))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlKart)
        )
    }
}

// MARK: - Individual Card
private struct SignalHistoryCard: View {
    let card: SignalCard

    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoFormatterNoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    private static let displayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy"
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // Top row: assets + status badge
            HStack {
                Text(card.assetsSummary)
                    .rdlYazi(.kartBasligi)
                    .foregroundStyle(Color.rdlMetin)
                    .lineLimit(1)

                Spacer()

                statusBadge
            }

            // Dates
            HStack(spacing: normalizeWidth(16)) {
                if let entry = card.officialEntryAt ?? card.entryAt {
                    dateLabel(title: AppLocale.t("signal.history.entry"), value: formatDate(entry))
                }
                if let exit = card.officialExitAt ?? card.exitAt {
                    dateLabel(title: AppLocale.t("signal.history.exit"), value: formatDate(exit))
                }
                Spacer()
            }

            // PnL row
            HStack(spacing: normalizeWidth(20)) {
                if let pnl = card.officialPnlDouble {
                    pnlLabel(title: AppLocale.t("signal.streakPnl"), value: pnl)
                }
                if let pnl = card.playerPnlDouble {
                    pnlLabel(title: AppLocale.t("signal.yourPnl"), value: pnl)
                }
                Spacer()
            }
        }
        .padding(normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlKart)
        )
    }

    // MARK: - Subviews
    private var statusBadge: some View {
        Text(card.statusLabel)
            .rdlYazi(.rozet)
            .foregroundStyle(card.isOpen ? .cyan : Color.rdlSoluk)
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
            .background(
                Capsule()
                    .fill(card.isOpen ? .cyan.opacity(0.15) : Color.rdlMetin.opacity(0.08))
            )
            .skSatirSarar(dogalEn: true)
    }

    private func dateLabel(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSolukIkincil)
            Text(value)
                .rdlYazi(.satirMetni).bold()
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
        }
    }

    private func pnlLabel(title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSolukIkincil)
            Text(verbatim: SKSayi.yuzde(value, dil: AppLocale.paraDili, hane: 2))   // EN +1.25% · TR +%1,25
                .rdlYazi(.buyukDeger)
                // X381 · Onay 292 Kalem 1: renk basılan yüzdenin yönünden; sıfır görünen «%0,00» nötr.
                .foregroundStyle(skYonRengi(SKSayi.yuzdeYonu(value, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH))
                .contentTransition(.numericText())
        }
    }

    // MARK: - Date Formatting
    private func formatDate(_ isoString: String) -> String {
        if let date = Self.isoFormatter.date(from: isoString) {
            return Self.displayFormatter.string(from: date)
        }
        if let date = Self.isoFormatterNoFrac.date(from: isoString) {
            return Self.displayFormatter.string(from: date)
        }
        return String(isoString.prefix(10))
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        ScrollView {
            SignalHistorySection()
                .padding()
        }
    }
    .environmentObject(SignalViewModel())
}

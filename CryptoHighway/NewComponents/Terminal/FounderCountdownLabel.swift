//
//  FounderCountdownLabel.swift
//  CryptoHighway
//
//  Dalga 8 (FAZ-1 Offers Rail) — dürüst geri-sayım LEAF'i. Dalga 7
//  denetiminin P7 bulgusu: 1Hz TimelineView founder kartlarının TAMAMINI
//  sarıyordu (RadialGradient crown + CTA dahil her saniye re-render).
//  Artık TimelineView yalnız bu satırı sarar; kart gövdeleri statik.
//
//  Geri-sayım server-authoritative (FounderOfferViewModel.serverOffset) —
//  cihaz saati oynatmak işe yaramaz. Süre dolunca onExpire BİR KEZ
//  ateşlenir; parent kartı gizler (sahte aciliyet yok: pencere gerçek).
//

import SwiftUI

struct FounderCountdownLabel: View {
    @ObservedObject var founderVM: FounderOfferViewModel
    /// Rail kompakt stili ("2h 11m LEFT") vs kart stili ("ENDS IN 2h 11m").
    var compact: Bool = true
    var onExpire: (() -> Void)? = nil

    @State private var expired = false

    var body: some View {
        // KADANS (PK-teknik-21): pencere 48 saat ötedeyken de saniyede bir
        // uyanılıyordu — "71:59:59"→"71:59:58" için saatte 3.600 render, hiçbir
        // karar değişmeden. Kadans artık kalan süreden türer (CountdownCadence):
        // uzakta dakikalık, son 5 dakikada saniyelik. onExpire dalı AYNEN —
        // sıfıra 1sn'lik adımlarla inilir, bitiş en fazla 1 sn'de görülür.
        SKSayacTakvimi(.countdown(secondsLeft: founderVM.remainingSeconds())) { ctx in
            if let remaining = founderVM.remainingSeconds(now: ctx.date) {
                if remaining > 0 {
                    HStack(spacing: normalizeWidth(4)) {
                        Image(systemName: "hourglass")
                            .font(.system(size: normalize(compact ? 9 : 10), weight: .bold))
                        Text(
                            compact
                                ? AppLocale.t("founder.left", FounderOfferViewModel.countdownText(remaining))
                                : AppLocale.t("founder.endsIn", FounderOfferViewModel.countdownText(remaining))
                        )
                        .font(.system(size: normalize(compact ? 10 : 11), weight: .black, design: .monospaced))
                        .skHarfAraligi(1)   // `.tracking` ile aynı çizim; tek satır ölçeri görür (X25)
                        // X347: uzak biçim («23 sa 59 dk KALDI») saat:dakika:saniyeden uzun — satır kırılmaz
                        // (tek satır sözleşmesi); VoiceOver kısaltmayı değil süreyi okur.
                        .skTekSatir()
                        .accessibilityLabel(AppLocale.t(compact ? "founder.left" : "founder.endsIn",
                                                        FounderOfferViewModel.countdownSesli(remaining)))
                    }
                    .foregroundStyle(Color.brandAmber)
                } else {
                    Color.clear
                        .frame(width: 0, height: 0)
                        .onAppear {
                            guard !expired else { return }
                            expired = true
                            onExpire?()
                        }
                }
            }
        }
    }
}

// MARK: - Rail Offer Countdown Leaf (FAZ-1 Offers Rail — dürüst pencere)
//
// FounderCountdownLabel'in 1Hz-leaf deseninin genellemesi: server GERÇEK bir
// kişisel pencere (endsAt) gönderdiği teklifler için kalan-süreyi canlı gösterir.
// TimelineView YALNIZ bu tek satırı sarar — offer kartının gövdesi statik kalır
// (P7 dersi: 1Hz tüm kartı re-render etmez). endsAt server-authoritative
// (OffersRailViewModel.serverOffset) — cihaz saatini kaydırmak işe yaramaz.
//
// Dürüstlük: yalnız server endsAt GÖNDERDİYSE (evergreen teklifte nil) VE kalan
// süre < 48h ise çizer. Uzak/yok pencerede hiçbir şey görünmez — kalıcı teklife
// asla sayaç konmaz (sıfır sahte kıtlık). Süre dolunca onExpire BİR KEZ ateşlenir;
// parent teklifi raydan gizler (available:false disiplini).
struct RailOfferCountdownLabel: View {
    @ObservedObject var offersVM: OffersRailViewModel
    /// Server-yazımı ISO pencere sonu; nil ise parent bu leaf'i hiç kurmaz.
    let endsAt: String?
    var onExpire: (() -> Void)? = nil

    /// "Act now" anı yalnız gerçekten yaklaşırken belirir — 48h'ten uzak
    /// pencerede sayaç gösterilmez (uzun/kalıcı teklife FOMO enjekte edilmez).
    private let visibleWindow: TimeInterval = 48 * 3600

    @State private var expired = false

    var body: some View {
        // KADANS (PK-teknik-21) — kardeş leaf ile aynı: kalan süreye göre
        // seyrelen tik. 48h'lik görünürlük penceresinin üst ucunda sayaç
        // zaten çizilmiyor; çizildiği aralıkta bile 47 saat boyunca saniyelik
        // uyanmanın karşılığı yoktu. `endsAt` nil ise kalan da nil → bu leaf
        // parent tarafından zaten kurulmaz.
        SKSayacTakvimi(.countdown(secondsLeft: offersVM.remainingSeconds(endsAt: endsAt))) { ctx in
            if let remaining = offersVM.remainingSeconds(endsAt: endsAt, now: ctx.date) {
                if remaining > 0 {
                    if remaining < visibleWindow {
                        HStack(spacing: normalizeWidth(4)) {
                            Image(systemName: "hourglass")
                                .font(.system(size: normalize(8), weight: .bold))
                            Text(String(format: AppLocale.t("founder.timeLeft"), FounderOfferViewModel.countdownText(remaining)))
                                .rdlYazi(.satir)
                                .monospacedDigit()   // X347b: sayaç rakamı sabit genişlik (kardeş leaf mono)
                                .skTekSatir()   // X347: kardeş leaf ile aynı sözleşme
                                .accessibilityLabel(String(format: AppLocale.t("founder.timeLeft"),
                                                           FounderOfferViewModel.countdownSesli(remaining)))
                        }
                        .foregroundStyle(Color.brandAmber)
                    }
                    // remaining >= 48h → hiçbir şey (uzak/kalıcı pencere, sayaç yok)
                } else {
                    Color.clear
                        .frame(width: 0, height: 0)
                        .onAppear {
                            guard !expired else { return }
                            expired = true
                            onExpire?()
                        }
                }
            }
        }
    }
}

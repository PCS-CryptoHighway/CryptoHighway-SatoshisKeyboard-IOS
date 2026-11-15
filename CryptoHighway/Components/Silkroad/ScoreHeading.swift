//
//  ScoreHeading.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct ScoreHeading: View, Equatable {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var realTimeVM: RealTimeViewModel

    var leaderBoardButton = false
    var signalButton = false
    var walletButton = false

    static func == (lhs: ScoreHeading, rhs: ScoreHeading) -> Bool {
        return lhs.leaderBoardButton == rhs.leaderBoardButton
            && lhs.signalButton == rhs.signalButton
            && lhs.walletButton == rhs.walletButton
    }

    /// LFA-only launch'a uyumlu kompakt strip:
    ///   - Online count (leaderboard'a tap → .lfa modülü, plan §16 ile
    ///     post-launch trading/fun-games açılınca tekrar uygun module'a)
    ///   - GOLD balance (purchase'a tap)
    ///   - P1X balance (wallet'a tap)
    ///
    /// Plan §15.4 — USD balance launch'ta yok, P1X canonical currency.
    /// Plan §16 — uPNL (Pro tab) ve MTPI/Signal score post-launch
    /// dönüşümünde geri dönecek; o zaman bu view de §16.5'e göre remap
    /// edilmeli (terminology "MTPI" → "Daily Challenge index" vb.).
    @State private var showCurrencyPrimer = false

    var body: some View {
        // K4 (Adım 4) — PARA KURALI, KALICI: oyunun iki-para dili bugüne dek
        // yalnız atlanabilir carousel panelinde + legal metindeydi. Bu strip
        // 4 ekranda yaşıyor (Profile/Market/Home/MineRift) — kural artık
        // paranın GÖRÜNDÜĞÜ her yerde bir satır altta durur ve tek dokunuş
        // primer sheet'i açar. Carousel'ı atlamak artık bedava.
        VStack(spacing: normalizeHeight(2)) {
            HStack(alignment: .top, spacing: 0) {
                Score(
                    iconName: "ellipse",
                    iconSize: 8,
                    // Kopukken sayı basılmaz — bayat/sıfır canlılık taklidi (hüküm 8).
                    number: realTimeVM.isSocketConnected
                        ? "\(formatToShortNumber(realTimeVM.onlineCount, dil: AppLocale.paraDili))" : "—",
                    color: Color.rdlKazancCH
                )
                .padding(.top, normalizeHeight(2))
                .padding(.leading, normalizeWidth(16))
                // B · KÖPRÜ — sıralamaya.
                .onTapGesture {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    router.pushLeaderBoard(context: .lfa)
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                .disabled(leaderBoardButton)
                // 26.6 — skor başlığı büyüyerek sıralamaya açılır (iOS 18 zoom; altında no-op).
                .zoomKaynagi(ZoomYeri.leaderBoard)

                Spacer()

                WalletCoin(
                    coinName: "GOLD",
                    coinValue: userVM.goldMetni,
                    color: Color.rdlAmberCH
                )
                .overlay { GoldChipIdentityHairline() }
                // E-04 (2026-08-13) — BAKİYE OKUMASI SATIN-ALMA BUTONUNA
                // DÖNÜŞMEZ. Bu çip doğrudan kasaya (Gold sekmesi) gidiyordu.
                // Asimetri kendini ele veriyordu: P1X çipine dokununca CÜZDAN
                // (okuma yüzeyi) açılıyor, GOLD çipine dokununca KASA.
                // Oyuncu bakiyesini okumak isterken satın alma akışında
                // buluyordu — istemediği bir yere götüren dokunuş güveni
                // düşürür (13-esikler).
                // Artık primer açılır: iki parayı da anlatır VE iki dürüst
                // kapı sunar (Gold → mağaza, P1X → LFA). Gold'a giden yol
                // KAPANMADI, bir adım dürüstleşti.
                .onTapGesture {
                    hapticFeedback()
                    showCurrencyPrimer = true
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                .disabled(walletButton)

                Rectangle()
                    .frame(width: normalizeWidth(1), height: normalizeHeight(30))

                // dalga-8 (h.34 + KARAR 52): kısa etiket "$", bakiye ÷100 sanal $.
                WalletCoin(
                    coinName: P1XSymbol.isaret,
                    coinValue: userVM.wallet.map {
                        P1XSymbol.dolar($0.p1xBalance, dil: AppLocale.paraDili)
                    } ?? "…",
                    color: Color.rdlMetin
                )
                .onTapGesture {
                    hapticFeedback()   // 12.0 · CÜZDANA iniş (para yüzeyi)
                    router.pushWallet()
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                .disabled(walletButton)
                // 🔴 SAĞ KENAR PAYI YOKTU (2026-09-14, `karne/probe/primer.png`):
                // solda `.padding(.leading, 16)` vardı, sağda HİÇBİR ŞEY.
                // P1X bakiyesi ekranın sağ kenarına dayanıp TAŞIYORDU.
                // Simetri bir süs değil: bir kenarı olan satırın iki kenarı olur.
                .padding(.trailing, normalizeWidth(16))
            }

            // Kural satırı — 7pt mono, sessiz; tık = primer (2× PnlInfoCard).
            Button {
                hapticFeedback()
                showCurrencyPrimer = true
            } label: {
                Text(LocalizedStringKey("currency.rule.strip"))
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    // X60-C (547 çapraz C6): efsane ekran ortasındaydı, anlattığı GOLD/$ hapları sağda —
                    // göz ikisini bağlamıyordu. Hapların sağ kenarıyla aynı hizada (aynı 16 pt pay) biter.
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, normalizeWidth(16))
                    .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityLabel(Text(LocalizedStringKey("currency.rule.title")))
        }
        // X60 (550 ölçümü, B7) — kural satırı bileşenin alt kenarına YAPIŞIKTI: altındaki kaydırılan
        // liste (Profil) bu kenarda kırpılır ve satırlar efsanenin tam altından geçip üst üste biniyordu.
        // Alt pay kırpma çizgisini efsanenin altına indirir; satır kendi şeridinde temiz okunur.
        .padding(.bottom, normalizeHeight(8))
        // X310 · G23 — üst kenar da kendi payını alır: «● 1» hapı ve GOLD / $ kutusu `Header`ın
        // çizgisine yapışıktı (kutunun üst kenarı çizginin hemen altında; TF 2017 tur 2 · 68 · 77).
        // Alt payla aynı ölçü; bileşen tek, dört ekran (Profil · Piyasa · HighwayStores · MineRift) birlikte.
        .padding(.top, normalizeHeight(8))
        .sheet(isPresented: $showCurrencyPrimer) {
            CurrencyPrimerSheet()
        }
        #if DEBUG
        // MAĞAZA KARESİ #3 ("P1X is never sold.") — primer bu mesajın
        // TASARLANMIŞ yüzeyidir: iki para kartı + iki dürüst kapı.
        // Omegatsu töreni bu kare için denendi ve tören kuyruğuna takıldı;
        // primer'in öyle bir çekişmesi yok. Probe yalnız sheet'i açar.
        .onAppear {
            let a = ProcessInfo.processInfo.arguments
            guard let i = a.firstIndex(of: "-uiProbe"), a.indices.contains(i + 1),
                  a[i + 1] == "primer", !showCurrencyPrimer else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                showCurrencyPrimer = true
            }
        }
        #endif
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserWallet()
                userVM.getUserItems()
            }
        }
    }
}

/// GOLD çipine kuşanılan doktrinin ince statik accent hairline'ı — her
/// ekranda görünen satın-alma girişine kimlik dokunuşu. brandGold DEĞİL:
/// satın-alınan Gold'a kazanılmış altın rengi verilmez, renk kaynağı
/// worn.accent (doktrin). Leaf @AppStorage: kimlik değişimi nadir + izole,
/// statik (repeatForever yok). worn=nil → hairline görünmez, çipin nötr
/// hali birebir korunur. .allowsHitTesting(false) tap rotasını korur.
private struct GoldChipIdentityHairline: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    private var accent: Color? { IdentitySet(rawValue: wornRaw)?.accent }

    var body: some View {
        if let accent {
            Rectangle()
                .strokeBorder(accent.opacity(0.30), lineWidth: normalizeWidth(1))
                .allowsHitTesting(false)
        }
    }
}

#Preview {
    ScoreHeading()
        .environmentObject(UserViewModel())
        .environmentObject(RealTimeViewModel())
        .environmentObject(SignalViewModel())
}

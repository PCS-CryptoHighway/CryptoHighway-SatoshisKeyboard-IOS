//
//  SignalView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Signal: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    // lfaStore observation kaldırıldı — Signal sayfası lfaStore okumuyor, ölü subscription'du.
    @EnvironmentObject var authVM: AuthViewModel
    var pageName: String = "Signal"
    let onOpenMarket: () -> Void

    /// 🔴 GÖMÜLÜ KİP — Reader talimatı (2026-09-15): *"Signal sayfasını
    /// Activity sayfasının İÇİNE merge et."* Gömülüyken sayfa kendi
    /// zeminini, kendi yenilemesini ve kendi kenar boşluğunu KURMAZ —
    /// onları kap sayfa (Activity) verir. Veri ve sheet'ler aynen kalır.
    var gomulu: Bool = false

    init(pageName: String = "Signal", gomulu: Bool = false, onOpenMarket: @escaping () -> Void = {}) {
        self.gomulu = gomulu
        self.pageName = pageName
        self.onOpenMarket = onOpenMarket
    }

    @State private var applySignalSheet: Bool = false
    @State private var showLeaderboard: Bool = false
    /// SK kabuğunda Signal dünyasının tuşuna tekrar basış (Reader KARARI
    /// 2026-09-23: tepeye çık + yenile). Classic bu değeri yazmaz ⇒ 0 kalır,
    /// `onChange` hiç koşmaz; Classic davranışı birebir aynı.
    @Environment(\.skTekrarBasis) private var tekrarBasis
    /// SK "tepeye" kanalı (A4 · A5): dünya girişi / çift dokunuş → gerçek
    /// tepeye, animasyonsuz, yenilemesiz. Classic yazmaz ⇒ 0 kalır.
    @Environment(\.skTepeye) private var tepeye
    /// Kaydırma kabının tepe çapası.
    private static let tepeCapasi = "signal.tepe"
    var body: some View {
        // 🔴 MERGE GÖRÜNMÜYORDU — SEBEP BURADAYDI (2026-09-15).
        //    `GeometryReader`ın içsel boyu yoktur: dikey bir `ScrollView`in
        //    içine konunca yüksekliği 0'a çöker, içeriği çizilmez. Gömülü
        //    kipte artık HİÇ kurulmuyor.
        if gomulu {
            govde
        } else {
            GeometryReader { _ in
                govde
            }
        }
    }

    private var govde: some View {
        Group {
            ZStack {
                // Gömülüyken zemin KURULMAZ: Activity'nin kendi zemini var ve
                // ikinci bir tam ekran katman, Reader'ın söktürdüğü "ekstra
                // background" kusurunun aynısı olurdu.
                if !gomulu {
                    DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))
                }

                VStack(spacing: 0) {

                    scrollContent()

                }
                .padding(.horizontal, gomulu ? 0 : normalizeWidth(16))
            }
            .listenToLiveEquity(using: userVM)
            // Gömülüyken yenileme KAP sayfanındır; iki `refreshable` üst üste
            // binerse hangisinin koştuğu belirsizleşir.
            .modifier(SignalYenileme(acik: !gomulu, eylem: { refreshView() }))
            .onAppear(perform: setupView)
            .sheet(isPresented: $applySignalSheet) {
                ApplySignalSheet(
                    // OYUNCU DAĞITIMI (2026-09-10): sheet'in kaydırıcıları `dagitim` ile
                    // gelir ve sunucuya DEĞİŞTİRİLMEDEN iner (eskiden burada ölüyordu).
                    onExecute: { dagitim in
                        signalVM.executeSignal(allocations: dagitim) {
                            applySignalSheet = false
                            // Streak Execute başarısı — coin yağmuru (winner feeling).
                            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                            DispatchQueue.main.async {
                                userVM.getUserWallet(forceRefresh: true)
                                signalVM.fetchSignalPositions(forceRefresh: true)
                                signalVM.checkCanExecute()
                                signalVM.fetchSignalProgress()
                                // Görsel feedback tek yetkili kaynakta: SignalViewModel
                                // .showExecuteToast (aksiyon-farkında $+5 merkez pop /
                                // no-op'ta pill). Ses burada .win ile çalındı.
                                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                            }
                        }
                    },
                    onCancel: {
                        applySignalSheet = false
                    }
                )
            }
            .sheet(isPresented: $showLeaderboard) {
                SignalLeaderboardSheet()
            }
        }
    }
}

#Preview {
    Signal()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(LFAStore())
        .environmentObject(AuthViewModel())
        .environmentObject(RealTimeViewModel())
}

extension Signal {
    /// Kaydırma kabı — GÖMÜLÜYKEN KURULMAZ.
    ///
    /// ⚠ Kabı kaldırmak yetmez, DİZİLİMİ korumak gerekir: `ScrollView`
    ///   çoklu çocuğa örtük bir dikey dizilim verir (bu içerikte 8 üst-düzey
    ///   çocuk var). Kabı düşürüp yerine hiçbir şey koymamak, kusuru
    ///   düzeltirken YERLEŞİMİ bozardı. Bu yüzden gömülü dal, aynı örtük
    ///   dizilimi VARSAYILAN boşluklu bir `VStack` ile birebir kurar.
    @ViewBuilder
    private func kaydirmaKabi<İcerik: View>(
        @ViewBuilder _ icerik: () -> İcerik
    ) -> some View {
        if gomulu {
            VStack { icerik() }          // kaydırma KAPSAYICININ
        } else {
            // Tekrar basış (SK) → tepeye + `refreshView`. Çapa için içerik
            // VARSAYILAN boşluklu bir `VStack`e sarılır: `ScrollView`in örtük
            // dizilimiyle birebir aynı (gömülü dalın yukarıdaki gerekçesi).
            // `ScrollViewReader`in kapanışı kaçar; `@ViewBuilder` parametresi
            // kaçamaz ⇒ içerik önce bir değere çözülür.
            let govde = icerik()
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack { govde }.id(Self.tepeCapasi)
                }
                .onChange(of: tekrarBasis) { _, _ in
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.28))) {
                        proxy.scrollTo(Self.tepeCapasi, anchor: .top)
                    }
                    refreshView(ustBarTazeler: true)
                    #if DEBUG
                    print("[skTekrarBasis] signal: tepeye + refreshView(ustBarTazeler) sayac=\(tekrarBasis)")
                    #endif
                }
                .onChange(of: tepeye) { _, _ in
                    var t = Transaction()
                    t.disablesAnimations = true
                    withTransaction(t) {
                        proxy.scrollTo(Self.tepeCapasi, anchor: .top)
                    }
                }
            }
        }
    }

    /// ⚠ `geo` parametresi 2026-09-15'te SÖKÜLDÜ: sıfır kez kullanılıyordu
    /// ve tek yaptığı şey gövdeyi bir `GeometryReader`a mecbur etmekti —
    /// o da merge'de yüksekliği 0'a çökertti.
    private func scrollContent() -> some View {
        // 🔴 İÇ İÇE KAYDIRMA — READER BULDU (2026-09-15 · hüküm 21.241)
        //    *"merge ettiğin sinyal sayfası bazen tüm activity sayfasından
        //      bağımsızmış gibi tek başına kayabiliyor."*
        //    Sebep tam buradaydı: `gomulu` bayrağı ÜÇ şeyi koruyordu
        //    (GeometryReader · zemin · yenileme) ama KAYDIRMA KABINI
        //    korumuyordu. Gömülü kipte ekranda İKİ dikey kaydırma vardı:
        //    Activity'nin kabı (ActivityView:100) + bu kap. Parmak hangisine
        //    düşerse o yakalıyordu — "bazen" demesinin sebebi bu.
        kaydirmaKabi {
            if let signal = signalVM.signalData {
                let rows: [TruePositionRow] = signal.assets.map {
                    asset in
                    // KARAR 52 i: EN 55% · TR %55 (eskiden iki dilde "%55.0"); tek biçimleyici SKSayi.
                    let percentageText = SKSayi.bps(asset.percentage * 100, dil: AppLocale.paraDili, hane: 0...1)
                    let label: String
                    if asset.symbol.buyukHarf(.kod) == "USDT" {
                        // PARA İŞARETİ (P1XSymbol.swift) — burada gerçek para
                        // YOK: bu bir simüle dağılım satırı. '$' süs olarak
                        // duruyordu ve sınırı bulanıklaştırıyordu.
                        label = "CASH"
                    } else {
                        label = "Spot \(asset.symbol)"
                    }

                    return TruePositionRow(
                        percentage: percentageText,
                        label: label
                    )
                }

                TruePositionCard(
                    // YÖN SÖZLÜĞÜ — ham DB kelimesi ("ATTACK"/"REINFORCE")
                    // burada formatSide'ı atlayarak UI'a sızıyordu; artık
                    // kanonik sözlükten geçer ("Long"/"Short").
                    positionName: formatSide(signal.truePositionLabel ?? ""),
                    imageName: "Check",
                    rows: rows,
                    description: signal.description,
                    isExecuteBlocked: isExecuteBlocked,
                    executeCount: signal.executeCount ?? 0,
                    applySignal: {
                        applySignalSheet = true
                    }
                )
                .padding(.top, normalizeHeight(16))
            } else {
                // 🔴 SİNYAL KARTI SESSİZCE KAYBOLUYORDU (2026-09-15, K1.2).
                //
                // Dal TEKTİ: `signalData` yoksa hiçbir şey çizilmiyordu.
                // Ekranın GERİSİ (tepkiler, barbell, pozisyonlar) çizilmeye
                // devam ettiği için ekran ÇALIŞIYOR gibi duruyor, yalnız ANA
                // KART yok oluyordu — yani başarısızlık, "bugün sinyal yok"
                // ile aynı şekle sahipti.
                //
                // `signalError` yazılıyordu ama HİÇBİR görünür dosya
                // okumuyordu (ölçüldü: 0 atıf).
                //
                // ⚠ ÜÇ HÂL AYRI: yükleniyor · okuma düştü · gerçekten yok.
                //   Hata METNİ varsa o basılır (uydurma yok).
                // ⚠ AD-HOC SPINNER KOYDUM VE NÖBET REDDETTİ (`tek_yukleme_dili`).
                //   Haklıydı: bu deponun TEK yükleme dili var ve o dil
                //   `ReaderLoadingView`dir. Emsali PnL ekranından kopyalamak
                //   yeterli değil — orada ZATEN duran bir spinner, yeni bir
                //   spinner eklemeye izin vermez. Boş durumda öğrendiğim
                //   dersin aynısı (hüküm 21.146): elle yazma, REÇETEYİ ÇAĞIR.
                if signalVM.isSignalLoading {
                    ReaderLoadingView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(24))
                } else if signalVM.signalYok {
                    // X251 · «gerçekten yok» (üçüncü hâl): sunucunun dürüst 404'ü.
                    // Hata kutusu DEĞİL — kırmızı ikon, «BİLİNMİYOR», RE-READ yok.
                    // Söz mevcut anahtar «No signals yet» / «Henüz sinyal yok» (yeni söz yok).
                    // Kapı (boş durum altın standardı): mevcut «BACK TO THE TERMINAL» / «TERMİNALE DÖN»,
                    // varış ekranın kendi `onOpenMarket`i (pozisyonun evi Terminal).
                    EmptyListView(
                        title: AppLocale.t("No signals yet"),
                        subtitle: "",
                        actionTitle: AppLocale.t("pnl.analysis.cta.terminal"),
                        action: { onOpenMarket() }
                    )
                    .padding(.top, normalizeHeight(12))
                } else {
                    EmptyListView(
                        title: ZeroLaw.unknown,
                        subtitle: signalVM.signalError
                            ?? AppLocale.t("signal.current.unread"),
                        isError: true,
                        retry: { signalVM.getCurrentSignal(forceRefresh: true) }
                    )
                    .padding(.top, normalizeHeight(12))
                }
            }

            // Streak / Level / XP bar + Leaderboard button
            if let progress = signalVM.signalProgress {
                HStack(alignment: .center, spacing: normalizeWidth(8)) {
                    SignalStreakBar(progress: progress)

                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .light)
                        showLeaderboard = true
                    } label: {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: normalize(16), weight: .semibold))
                            .foregroundStyle(Color.brandGold)
                            .frame(width: normalizeWidth(44), height: normalizeWidth(44))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .foregroundStyle(Color.rdlCukur(0.2))
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                }
                .padding(.top, normalizeHeight(12))
            }

            // Emoji Reactions
            if signalVM.signalData != nil {
                SignalReactionsBar()
                    .padding(.top, normalizeHeight(8))
            }

            // Barbell Strategy Toggle
            BarbellToggleCard()
                .padding(.top, normalizeHeight(8))

            if !signalVM.signalPositions.isEmpty {
                SignalPositionsList(
                    onTapPosition: { onOpenMarket() }
                )
                .padding(.horizontal, -normalizeWidth(16))
            } else if signalVM.positionsError != nil && !signalVM.isPositionsLoading {
                // 🔴 GEREKÇELİ YALAN (2026-08-17). Boş dal yalnız "pozisyonun
                // yok" demiyor, SEBEBİNİ de söylüyor (`signal.empty.reason`).
                // Çekim düştüğünde bu cümle oyuncunun durumu hakkında
                // destekleyemediğimiz GEREKÇELİ bir iddiaya dönüşüyordu.
                // "Pozisyonun yok" ≠ "yükleyemedik".
                VStack(spacing: normalizeHeight(8)) {
                    Text(AppLocale.t("signal.positions.loadFail"))
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(Color.rdlZararCH)
                        .multilineTextAlignment(.center)
                    // 🔴 HATA EKRANINDA KURTARMA TUŞU ÇIPLAKTI (2026-09-15)
                    //    Reader: *"butonlar görsel deneyim hâlâ bozuk."*
                    //    `tus_grameri_guard` 22 çıplak metin tuşu saydı;
                    //    sınıflandırınca en ağırı bunlar çıktı: oyuncu bir
                    //    HATAYA çarpmış ve tek çıkışı düz metin gibi duruyor.
                    //    Kanonun ikinci basamağı (`ikincil` — çerçeveli
                    //    kapsül) takıldı: yeni görsel dil YOK, 44pt dokunma
                    //    alanı da kanondan geliyor.
                    Button(AppLocale.t("common.retry")) {
                        signalVM.positionsError = nil
                        signalVM.fetchSignalPositions()
                    }
                    .rdlTus(.ikincil)
                    .buttonStyle(LFAPressStyle())
                }
                .padding(.vertical, normalizeHeight(16))
            } else if !signalVM.isPositionsLoading {
                Text(LocalizedStringKey("signal.empty.title"))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(16))

                Text(LocalizedStringKey("signal.empty.reason"))
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(16))
                    .padding(.bottom, normalizeHeight(16))
            }

            //MARK: Current Market and Charts

            VStack(spacing: 0) {
                Text(verbatim: signalVM.signalData.map { SignalEgilim.etiket($0.currentMarket) } ?? AppLocale.t("signal.currentMarket"))   // TR Güncel Piyasa · değer dile göre (BOĞA/AYI/NÖTR)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(8))

                Text(verbatim: signalVM.signalData.map { SignalEgilim.etiket($0.marketTrend) } ?? "—")   // veri yokken trend UYDURULMAZ ("No Trend" bir iddiaydı) · değer dile göre (YÜKSELİŞ/DÜŞÜŞ/YATAY)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(20))

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(12))

                // X251: veri yokken 0 UYDURULMAZ — iğne/dolgu çizilmez (nil).
                TrendChart(trendValue: signalVM.signalData?.trendValue)
            }
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color.rdlCukur(0.2))
            )

            Probabilities()
                .padding(.top, normalizeHeight(16))

            // Signal History Cards
            // Boş geçmişin çıkış kapısı EKRANIN KENDİ apply akışına bağlanır
            // (2026-08-22, PK-gorsel-10). Yeni rota/sheet DOĞMAZ: aynı
            // `applySignalSheet` bayrağı, TruePositionCard'ın kullandığı
            // akışın ta kendisi.
            SignalHistorySection(onApply: { applySignalSheet = true })
                .padding(.bottom, normalizeHeight(24))
        }
    }

    /// `ustBarTazeler` — SK'de Signal tuşuna tekrar basış (Reader 2026-09-24).
    /// O an üst çubuk (`SKUstBarKoprusu`) cüzdanı ve seriyi (`/intel/progress`)
    /// ZATEN tazeliyor; burada ikinci kez istenirse tek basış iki
    /// `/intel/progress` doğuruyordu (denetim 2026-09-24). Aşağı çekip yenileme
    /// (Classic ve SK) varsayılanı kullanır: davranışı birebir aynı.
    private func refreshView(ustBarTazeler: Bool = false) {
        DispatchQueue.main.async {
            if !ustBarTazeler { userVM.getUserWallet(forceRefresh: true) }
            signalVM.getCurrentSignal(forceRefresh: true) {
                signalVM.fetchReactions()
            }
            signalVM.fetchSignalPositions(forceRefresh: true)
            if !ustBarTazeler { signalVM.fetchSignalProgress() }
            signalVM.fetchSignalCards(reset: true)
        }
    }

    private func setupView() {
        DispatchQueue.main.async {
            signalVM.getCurrentSignal {
                signalVM.fetchReactions()
            }
            signalVM.fetchSignalPositions()
            signalVM.checkCanExecute()
            signalVM.fetchSignalProgress()
            signalVM.fetchSignalCards()
        }
    }

    private var isExecuteBlocked: Bool {
        if signalVM.signalData?.executeAllowed == false { return true }
        if signalVM.canExecuteData?.canExecute == false { return true }
        return false
    }
}


/// Yenilemeyi KOŞULLU takan minik sarmalayıcı — `if` ile modifier zinciri
/// dallandırmak görünüm kimliğini bozar (SwiftUI yeni bir görünüm sayar).
private struct SignalYenileme: ViewModifier {
    let acik: Bool
    let eylem: () -> Void

    func body(content: Content) -> some View {
        if acik {
            content.refreshable { eylem() }
        } else {
            content
        }
    }
}

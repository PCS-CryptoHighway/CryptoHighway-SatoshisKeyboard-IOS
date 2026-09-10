//
//  LiveEventDetailView.swift
//  CryptoHighway
//
//  FAZ-4 — Live Event detay + enroll + canlı leaderboard (§125). Ödül tablosu
//  TAM görünür (rank → Gold). Skor server-authoritative; enroll opt-in. Enroll
//  edilince skor gerçek oyun eyleminden (LFA/trade/bout) akar.
//

import SwiftUI
import Kingfisher

struct LiveEventDetailView: View {
    let code: String

    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var iapManager: IAPManager
    @StateObject private var vm = LiveEventDetailViewModel()
    @State private var purchasingPackId: String?
    // R4 — satın alma hatası SESSİZDİ (yalnız error sesi): misafir kapısı
    // dahil hiçbir ret görünmüyordu. PurchaseScreen deseni: alert.
    @State private var purchaseError: String?
    /// Hata anında PARA ALINDI mı? Başlık bunu söylemek zorunda —
    /// `PurchaseScreen`in dürüst deseninin (`purchase.fault.titlePaid` /
    /// `titleUnpaid`) bu yüzeydeki karşılığı.
    @State private var purchaseErrorPaymentTaken = false
    /// Misafir duvarı mı — ilerleten aksiyonu belirler (PurchaseAlerts.swift).
    @State private var purchaseErrorGuestWall = false
    /// Para-alındı hatasının ilerleten aksiyonu (alert sözleşmesi) — çift
    /// tetiklemeyi `isRestoring` kilitler, `PurchaseScreen:1949` deseni.
    @State private var isRestoring = false
    /// Restore SONUCU — `Bool` değil. Bayrak, taramanın hiç yapılamadığı hâlde
    /// bile "tamamlandı" diyordu; sonuç tipi o yalanı yapısal olarak imkânsız kılar.
    @State private var restoreOutcome: IAPManager.RestoreOutcome?
    /// Sahne girişi tek-atış reveal bayrağı — hero content fade + hafif ölçek (repeatForever YOK).
    @State private var heroRevealed = false

    /// Kuşanılan kimlik tınısı — kuşanılmamışsa nil (nötr; mevcut EventVisual rengi BİREBİR korunur).
    /// REAKTİF (@AppStorage) — doktrin temizlenince accent anında nötrlenir.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var wornAccent: Color? {
        IdentitySet(rawValue: wornRaw)?.accent
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            if let detail = vm.detail {
                content(detail)
            } else if vm.isLoading {
                ProgressView().tint(Color.brandPurple)
            } else {
                Text(AppLocale.t("event.detail.unavailable"))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
            }
        }
        .pageTitle(AppLocale.t("page.event"))
        // 2026-08-11 — BAŞLIK PARANIN AKIBETİNİ SÖYLEMİYORDU.
        // Gövde zaten doğruydu (`purchase.fault.paidQueued`), ama başlık
        // çıplak "Purchase" idi: oyuncu, ödemesinin alınıp alınmadığını
        // alert'in EN GÖRÜNÜR satırından okuyamıyordu. `PurchaseScreen`e
        // inen dürüst desen (`titlePaid` / `titleUnpaid`) bu yüzeye hiç
        // ulaşmamıştı — aynı hata sınıfı, iki farklı ekran.
        // TEK KAYNAK (2026-08-17): sunum + sözleşme gerekçesi
        // `PurchaseAlerts.swift`te. Bu yüzeyin bağlaması DİĞERLERİNDEN FARKLI
        // ve öyle KALIYOR: görünürlük `purchaseError != nil`den türer ve
        // kapanış İKİ state'i birden sıfırlar (para-alındı bayrağı asılı
        // kalmasın). Tek değişen: boş gövde fallback'i `""` yerine dürüst
        // varsayılan (`purchase.fault.bodyUnpaid`) — bugünkü bağlamada gövde
        // hiç nil olamadığı için davranış farkı YOK, ama üç yüzey artık aynı
        // dürüst cümleyi taşıyor.
        .purchaseFaultAlert(
            isPresented: Binding(
                get: { purchaseError != nil },
                set: { if !$0 { purchaseError = nil; purchaseErrorPaymentTaken = false } }
            ),
            paymentTaken: purchaseErrorPaymentTaken,
            body: purchaseError,
            isGuestWall: purchaseErrorGuestWall
        ) { runRestore() }
        // Restore SESSİZ OLMAZ (KALKAN §6-7) ve YALAN da söylemez: tarama
        // bitince ne olduğu DÖRT AYRI hâlle söylenir (IAPManager.RestoreOutcome).
        // Restore SESSİZ OLMAZ (KALKAN §6-7) ve YALAN da söylemez: tarama
        // bitince ne olduğu DÖRT AYRI hâlle söylenir (RestoreOutcome).
        // Sunum TEK KAYNAKTA — `PurchaseAlerts.swift`.
        .restoreOutcomeAlert($restoreOutcome) { runRestore() }
        .onAppear { if vm.detail == nil { vm.load(code: code) } }
        // AKIŞ AVI: event pack StoreKit ID'lerini hiçbir yüzey yüklemiyordu —
        // Caravan'a hiç girmemiş kullanıcıda BUY daima ürün-yok dalına düşerdi.
        .onChange(of: vm.detail?.packs?.map(\.appleProductId) ?? []) { _, ids in
            guard !ids.isEmpty else { return }
            Task { await iapManager.loadProducts(ids: ids) }
        }
        // SİNYAL AĞI adım 8 — notice hijyeni: detaya BAKAN oyuncu sinyali
        // okudu sayılır; katılmasa bile kırmızı nokta bu etkinlik için bir
        // daha yanmaz (yanan nokta duvar kâğıdına dönerse güven ölür).
        // Token startsAt'e bağlı: YENİ etkinlik (yeni kod/başlangıç) yeniden
        // yakar. Enroll zaten refetch tetikliyor → claim tarafı doğal sönüyor.
        .onChange(of: vm.detail?.startsAt) { _, startsAt in
            guard let startsAt else { return }
            PulseLedger.shared.markSeen(eventCode: code, startsAt: startsAt)
        }
    }

    @ViewBuilder
    private func content(_ detail: EventDetailData) -> some View {
        let accent = EventVisual.accent(detail.type)
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(16)) {
                header(detail, accent: accent)

                // Authenticity D1 (yasa 1,4) — event bitip settle olduktan sonra
                // oyuncu final rank'ini ve settle edilen Gold'u bu ekrandan asla
                // öğrenemiyordu. Eldeki detail verisinden (rank + rewardConfig
                // eşleşmesi) türetilen tek mono satır; yeni endpoint YOK, gold
                // tier eşleşmesi yoksa yalnız RANK basılır.
                if detail.status == "ENDED", detail.enrolled, let rank = detail.rank {
                    finalResultLine(detail, rank: rank, accent: accent)
                }

                if detail.status == "ACTIVE" && !detail.enrolled {
                    enrollButton(detail, accent: accent)
                }

                if detail.hasScore && detail.enrolled {
                    yourStandingCard(detail, accent: accent)
                    // Authenticity D1 (yasa 1,4) — KAYITTAN SONRAKİ SESSİZLİK:
                    // enroll edilince buton kaybolur, yerine "SIRALAMAN —
                    // Henüz / SKORUN — Henüz" gelir ve ekran oyuncuya skorun
                    // NEREDEN akacağını hiç söylemez. Arena hâlâ ACTIVE iken
                    // mekanik tek satırla konuşur; bitmiş etkinlikte skor
                    // artık akmadığı için satır SUSAR (o anın sözü
                    // `finalResultLine`indir).
                    if detail.status == "ACTIVE" {
                        scoreSourceLine()
                    }
                }

                if let packs = detail.packs, !packs.isEmpty {
                    eventPacksSection(packs, accent: accent)
                }

                if !detail.rewardConfig.isEmpty {
                    rewardTable(detail, accent: accent)
                }

                if detail.hasScore {
                    leaderboardSection(accent: accent)
                }
            }
            .padding(.top, normalizeHeight(8))
            .padding(.bottom, normalizeHeight(48))
        }
    }

    private func header(_ detail: EventDetailData, accent: Color) -> some View {
        ZStack {
            StarfieldBackdrop(starCount: 42, height: normalizeHeight(150), accent: accent)
            VStack(spacing: normalizeHeight(6)) {
                Image(systemName: EventVisual.icon(detail.type))
                    .font(.system(size: normalize(24), weight: .bold))
                    .foregroundStyle(accent)
                    .background(
                        // Kuşanılan kimlik halesi — hero focal glow; kuşanılmamışsa clear (nötr, statik).
                        Circle()
                            .fill((wornAccent ?? .clear).opacity(0.22))
                            .frame(width: normalize(48), height: normalize(48))
                            .blur(radius: normalize(11))
                    )
                Text(detail.title)
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                Text(headerTiming(detail))
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
            }
            .padding(.horizontal, normalizeWidth(16))
            // Sahne girişi — tek-atış hero reveal (fade + hafif ölçek). repeatForever YOK.
            .opacity(heroRevealed ? 1 : 0)
            .scaleEffect(heroRevealed ? 1 : 0.96, anchor: .center)
            .onAppear {
                guard !heroRevealed else { return }
                withAnimation(.easeOut(duration: 0.55)) { heroRevealed = true }
            }
        }
    }

    private func enrollButton(_ detail: EventDetailData, accent: Color) -> some View {
        GradientButton(
            title: vm.isEnrolling ? "Entering…" : AppLocale.t("event.enter"),
            gradientColors: [accent, accent.opacity(0.6)]
        ) {
            guard !vm.isEnrolling else { return }
            hapticFeedback()
            vm.enroll(code: code) {
                userVM.refreshAfterAction()
                // İŞLEV #5 — 30s throttle tuzağını atla: takvim throttle'sız
                // tazelenir → PulseLedger.liveEventJoin recompute → notice söner.
                LiveEventsViewModel.shared.fetch()
            }
        }
    }

    private func yourStandingCard(_ detail: EventDetailData, accent: Color) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("event.detail.yourRank"))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
                // ZERO LAW (Doktrin 2. Kural) — kayıt olmuş ama henüz skor
                // üretmemiş oyuncu "—" rank + "0" skor görüyordu.
                let rankText = ZeroLaw.rank(detail.rank)
                Text(rankText)
                    .font(.system(size: normalize(ZeroLaw.isWord(rankText) ? 13 : 20), weight: .black, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(ZeroLaw.rankVoice(detail.rank))
                    .foregroundStyle(accent)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(AppLocale.t("event.detail.yourScore"))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
                Text(detail.score > 0 ? formatToShortNumber("\(detail.score)") : ZeroLaw.notYet)
                    .font(.system(size: normalize(detail.score > 0 ? 20 : 13), weight: .black, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(ZeroLaw.countVoice(detail.score, label: AppLocale.t("event.score")))
                    .foregroundStyle(.colorTextDark)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(accent.opacity(0.1))
                .overlay(RoundedRectangle(cornerRadius: normalize(14)).strokeBorder(accent.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    /// Kayıtlı oyuncuya skorun MEKANİĞİNİ söyleyen tek satır (yeni yüzey/host
    /// yok — `event.detail.boardFirstStands` emsalinin aynısı: sessiz mono satır).
    ///
    /// ⚠ HANGİ EYLEMİN SAYDIĞI BİLEREK YAZILMAZ. O seçim sunucuda
    /// `LiveEvent.scoreMetric` kolonundadır (bugün OMEGATSU_COMPLETE ·
    /// LFA_DROP · TRADE_COMPLETE · FIGHTARENA_BOUT) ve bu ekrana HİÇ
    /// gönderilmez: `getEventDetail` yalnız `hasScore` (= `scoreMetric != null`)
    /// döndürür. `type`ten tahmin etmek (LFA_TOURNAMENT → "LFA oyna") bir
    /// İDDİA olurdu — ikisi ayrı kolonlar, tohumda eşleşmeleri sunucunun
    /// garantisi değil; yanlış tahmin oyuncuya YANLIŞ EYLEMİ öğütlerdi.
    ///
    /// Söylenen iki şeyin de sunucuda karşılığı VAR (uydurma yok):
    ///  · `tickEventScore` skoru yalnız `userLiveEventEntry` SATIRI OLANA
    ///    işler (`updateMany`); satır enroll'de doğar → kayıttan ÖNCEKİ oyun
    ///    bu etkinliğe sayılmaz.
    ///  · Sıralama `orderBy: [{ score: 'desc' }, { enrolledAt: 'asc' }]` →
    ///    eşit skorda ÖNCE KAYIT OLAN öndedir.
    private func scoreSourceLine() -> some View {
        Text(AppLocale.t("event.detail.scoreSource"))
            .font(.inter(normalize(10), weight: .medium))
            .foregroundStyle(.colorTextMutedDark2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, normalizeWidth(16))
    }

    // Authenticity D1 (yasa 1,4) — ENDED sonrası sonuç teyidi: tamamen
    // server-truth türetme. Gold, rank'in düştüğü rewardConfig aralığından
    // okunur; eşleşme yoksa yalnız RANK kısmı basılır (uydurma ödül yok).
    private func finalResultLine(_ detail: EventDetailData, rank: Int, accent: Color) -> some View {
        let gold = detail.rewardConfig
            .first(where: { rank >= $0.rankStart && rank <= $0.rankEnd })?
            .gold ?? 0
        let text = gold > 0
            // GEREK-0084 · para yüzeyi DAİMA tam: bakiyeye yazılan ödül kısaltılmaz.
            ? String(format: AppLocale.t("event.final.settled"), rank, TrueScale.exact(gold))
            : AppLocale.t("event.final", rank)
        return Text(text)
            .font(.system(size: normalize(11), weight: .black, design: .monospaced))
            .foregroundStyle(accent)
            .tracking(1)
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(9))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(accent.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
    }

    private func rewardTable(_ detail: EventDetailData, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text("REWARDS")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(accent.opacity(0.8))
                .tracking(2)
                .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(6)) {
                ForEach(detail.rewardConfig) { tier in
                    HStack {
                        Text(tier.rankStart == tier.rankEnd
                             ? AppLocale.t("event.rank.one", tier.rankStart)
                             : String(format: AppLocale.t("event.rank.range"), tier.rankStart, tier.rankEnd))
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                        if let gold = tier.gold, gold > 0 {
                            // GEREK-0084 · ödül miktarı tam (FACT-4).
                            Text("+\(TrueScale.exact(gold)) Gold")
                                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                                .foregroundStyle(Color.brandGold)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(9))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(Color.deepNavy.opacity(0.45))
                    )
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - Event-tagged packs (mevcut ITEM IAP yolu)

    private func eventPacksSection(_ packs: [EventPackDTO], accent: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("event.detail.packTitle"))
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(accent.opacity(0.8))
                .tracking(2)
                .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(8)) {
                ForEach(packs) { pack in
                    packCard(pack, accent: accent)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        // 🔴 ÖDEYEN%'in PAYDASI (2026-08-22) — EKRANA DEĞİL, RAFA BAĞLI.
        //
        // Etkinlik ekranı her oyuncuya açıktır (sıralama, ödül tablosu,
        // kayıt); ödeme yüzeyi yalnız bu raftır ve `content(...)` onu
        // SADECE `packs` boş değilken çizer. Ekranın köküne bağlansaydı
        // pack'siz her etkinlik ziyareti paydaya girer ve ÖDEYEN% olduğundan
        // düşük çıkardı.
        //
        // ✅ ASİMETRİ KAPANDI (PK-teknik-17, 2026-08-22). Bu yorum eskiden
        // *"bu rayın satış olayı farklı adla yazılıyor (`event_pack_purchase`),
        // bu yüzey paydaya girer, payı kendi adıyla ayrı okunur"* diyordu —
        // yani PAY ile PAYDA bilerek farklı kanallardaydı. Ölçüldü: kimse o
        // "ayrı payı" okumuyordu (`event_pack_purchase` grep'i sunucunun
        // src/ + tests/ + scripts/ ağacında SIFIR isabet), oysa payda
        // `funnel.service.ts` `payerRate`inin içindeydi. Bilinçli asimetri
        // pratikte tek yönlü bir kayıptı. `buyPack` artık `purchase_success`
        // (`kind: "event"`) ve `purchase_start` basıyor: bu yüzey artık
        // paydaya da paya da AYNI kanaldan giriyor.
        .paywallView(.liveEvent)
    }

    private func packCard(_ pack: EventPackDTO, accent: Color) -> some View {
        // FİYAT YALNIZ StoreKit'ten (N-13, 2026-08-11). Eskiden StoreKit ürünü
        // yüklenmemişse `pack.priceCurrency ?? "$"` ile SUNUCU sayısına uydurma
        // bir para birimi yapıştırılıyordu — Türkiye'deki oyuncuya "$4.99"
        // gösterip mağazada ₺ tahsil etmek DÜRÜST değil ve para birimi
        // sunucunun bileceği bir şey de değil. Ürün yüklenmediyse fiyat
        // BASILMAZ; buton "BUY" der ve gerçek fiyatı App Store sayfası söyler.
        let price = iapManager.products.first(where: { $0.id == pack.appleProductId })?.displayPrice
            ?? "BUY"
        let busy = purchasingPackId == pack.caravanItemId
        return Button {
            guard purchasingPackId == nil else { return }
            hapticFeedback()
            buyPack(pack)
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                ItemIcon(itemCode: nil, imageUrl: pack.imageUrl, size: normalize(34))
                VStack(alignment: .leading, spacing: 2) {
                    Text(pack.name)
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)
                    Text(AppLocale.t("event.detail.packLimited"))
                        .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                        .foregroundStyle(.colorTextMutedDark2)
                        .tracking(0.5)
                }
                Spacer()
                if busy {
                    ProgressView().tint(accent)
                } else {
                    Text(price)
                        .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                        .foregroundStyle(accent)
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(12))
                        .brandChipBackground(accent: accent)
                }
            }
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(accent.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(busy)
    }

    /// Para alındı ama teslim düştüyse tek gerçek çare: bitmemiş işlemi
    /// Apple'dan yeniden çek. Yeni mekanizma YOK — `IAPManager.restorePurchases()`
    /// zaten `Transaction.unfinished`'ı backend'e dispatch ediyor; burada
    /// yalnız o yola bir kapı açılıyor (`PurchaseScreen:1948` ikizi).
    private func runRestore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task {
            let sonuc = await iapManager.restorePurchases()
            userVM.getUserWallet(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
            isRestoring = false
            restoreOutcome = sonuc
        }
    }

    /// Mevcut ITEM IAP yolu (starter pack deseni): StoreKit purchase → backend
    /// purchaseItemAsync → finish → bakiye tazele.
    private func buyPack(_ pack: EventPackDTO) {
        purchasingPackId = pack.caravanItemId
        Task {
            defer { purchasingPackId = nil }
            guard let product = iapManager.products.first(where: { $0.id == pack.appleProductId }) else {
                // AKIŞ AVI: bu dal yalnız ses çalıyordu — sessiz ölü buton
                // (a5b1ad2 sınıfı). Ücret alınmadı; sebep artık görünür.
                SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                purchaseErrorPaymentTaken = false
                purchaseError = AppLocale.t("offer.fault.productUnavailable")
                return
            }
            var paymentTaken = false
            // SÖZLEŞMENİN İKİNCİ YARISI (PK-teknik-17, 2026-08-22).
            // Aşağıdaki başarı olayı artık `purchase_success` adını taşıyor;
            // `AnalyticsManager.trackPurchaseStart`ın mühürlü kuralı bu rayı da
            // bağlar: *"`purchase_success` basan HER RAY bunu da basmak
            // zorundadır — yalnız birini bağlamak `success > start` gibi
            // İMKÂNSIZ bir oran üretir."* Bu ray dün muaftı (başarısı farklı
            // adla yazılıyordu), bugün değil. KANONİK AN: ürün doğrulandı,
            // niyet gerçek, StoreKit çağrısı henüz yapılmadı — SONRA basılsaydı
            // iptaller paydaya hiç girmezdi. Kimlik burada EKRANIN ürünüdür
            // (`product.id`): henüz transaction YOK, imzalı kimlik ancak
            // satın alma dönünce doğar.
            AnalyticsManager.shared.trackPurchaseStart(
                productID: product.id,
                kind: "event",
                surface: .liveEvent
            )
            do {
                guard let transaction = try await iapManager.purchase(product) else { return } // iptal
                paymentTaken = true
                // T0-6 (H1 sınıfı) — GERÇEĞİ APPLE SÖYLER: backend'e giden ürün
                // kimliği EKRANIN seçtiği pack.appleProductId değil, imzalı
                // transaction'ın kendi productID'sidir. Abonelikte yaşanan
                // zehirli-kuyruk aynen buradaydı: StoreKit kuyruktan FARKLI bir
                // ürünün bitmemiş transaction'ını döndürürse ekran-kimliğiyle
                // istek productMismatch yer, transaction asla finish edilmez ve
                // her açılışta aynı ret döngüsü kurulur. Sunucu tarafı (T0-5)
                // ürün dizesini gerçek CaravanItem UUID'sine çözüyor — kimlik
                // buradan, çözüm oradan.
                try await PurchaseService.shared.purchaseItemAsync(
                    caravanItemId: transaction.productID,
                    transactionId: String(transaction.id)
                )
                await iapManager.finishTransaction(transaction)
                userVM.refreshAfterAction()
                // Ö-4 (2026-08-12) — bu olay `code`'u taşıyordu ama satılan
                // ÜRÜNÜ taşımıyordu; gelir tarafında hangi SKU'nun döndüğü
                // bilinmiyordu. Kimlik yine Apple'ın imzalı transaction'ından
                // okunur (yukarıdaki T0-6 kuralıyla aynı kaynak, ekran değil).
                // 🔴 AD BİRLEŞTİ (PK-teknik-17, 2026-08-22): `event_pack_purchase`
                // → `purchase_success`.
                //
                // KUSUR NEYDİ — ve neden tam BURADA en pahalıya mal oluyordu:
                // yukarıdaki `.paywallView(.liveEvent)` bu rafı ÖDEYEN%'in
                // PAYDASINA sokuyor, ama satış kendi adıyla yazıldığı için PAYA
                // hiç girmiyordu. `funnel.service.ts` `payerRate`i
                // `purchase_success` üzerinden okur. Yani bu yüzey oranı YALNIZ
                // aşağı çekebiliyordu: her etkinlik pack'i satıldığında payda
                // büyüyor, pay sabit kalıyordu. Kırık oranın adı yoktu ama yönü
                // belliydi — ölçü, satış arttıkça daha çok yalan söylüyordu.
                //
                // NEDEN AD DEĞİŞİMİ MEŞRU. Bu dosyanın eski yorumu adı bilerek
                // korumuştu ("geçmiş seriyi SESSİZCE başka bir şeye çevirmek
                // yasak") — ve o kural burada ÇİĞNENMİYOR: değişim sessiz değil
                // (bu yorum + sunucudaki `ALLOWED_EVENTS` defterinde LEGACY
                // kaydı), seri kaybolmuyor (`kind: "event"` ayrımı AYNEN taşır,
                // `code` de öyle), ve yasaklanan şey bir ADIN ANLAMINI genişletmek
                // idi; burada tersi yapılıyor: TEK AN'ın üç lehçesi tek ada
                // indiriliyor. `AnalyticsManager`in mühürlü kuralı: OLAY ADI = AN.
                //
                // Kimlik yine Apple'ın imzalı transaction'ından (T0-6 kuralı).
                AnalyticsManager.shared.trackPurchase(
                    "purchase_success",
                    productID: transaction.productID,
                    kind: "event",
                    price: "\(product.price)",
                    currency: product.priceFormatStyle.currencyCode,
                    extra: ["code": code]
                )
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                // MONEY IN — Ryu: Event Pack IAP artık düz .win checkmark yerine TAÇ
                // TÖRENİ (PurchaseAscension) ateşler — oyundaki coronation atmayan tek
                // satın-alma yoluydu. Ses/haptik host'ta (worn.sting) → yerel .win
                // kaldırıldı (çift ses yok). accentHex worn doktrin ya da amber —
                // event accent'i (TRADING_COMPETITION = brandGold) KULLANILMAZ
                // (brandGold earned-only). Title saf statü (compliance).
                let ascHex = IdentitySet(rawValue: wornRaw)?.accentHex ?? Color.brandAmberBrightHex
                NotificationCenter.default.post(
                    name: .purchaseAscension,
                    object: PurchaseAscensionPayload(
                        title: AppLocale.t("event.pack.secured"),
                        subtitle: AppLocale.t("event.pack.sub"),
                        accentHex: ascHex,
                        rank: 1,
                        isSpend: true  // gerçek harcama — Order-witness
                    )
                )
            } catch {
                // KALKAN §6-3 — para alındıysa doğru söz güvencedir.
                purchaseErrorPaymentTaken = paymentTaken
                purchaseErrorGuestWall = !paymentTaken && (error as? StoreError) == .accountLinkRequired
                purchaseError = paymentTaken
                    ? AppLocale.t("purchase.fault.paidQueued")
                    : error.localizedDescription
                SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
            }
        }
    }

    @ViewBuilder
    private func leaderboardSection(accent: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack {
                Text("LEADERBOARD")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(accent.opacity(0.8))
                    .tracking(2)
                Spacer()
                Button {
                    hapticFeedback()
                    vm.loadLeaderboard(code: code)
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(accent)
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            if let lb = vm.leaderboard, !lb.entries.isEmpty {
                VStack(spacing: normalizeHeight(4)) {
                    ForEach(lb.entries) { entry in
                        leaderboardRow(entry, accent: accent)
                    }
                    // Authenticity D1 (yasa 1,2) — tek-satır (yalnız ben) tablo
                    // boş dünyayı ifşa ediyordu: altına onurlu tekil mono satır;
                    // uydurma rakip asla eklenmez.
                    if lb.entries.count == 1, lb.entries[0].isMe {
                        Text(AppLocale.t("event.detail.boardFirstStands"))
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextMutedDark2)
                            .tracking(0.8)
                            .padding(.top, normalizeHeight(4))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            } else {
                Text(AppLocale.t("event.detail.beFirst"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(4))
            }
        }
    }

    private func leaderboardRow(_ entry: EventLeaderboardEntryDTO, accent: Color) -> some View {
        HStack(spacing: normalizeWidth(10)) {
            Text("\(entry.rank)")
                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                .foregroundStyle(entry.rank <= 3 ? Color.brandGold : .colorTextMutedDark2)
                .frame(width: normalizeWidth(26), alignment: .leading)

            KFImage(URL(string: entry.avatarUrl ?? ""))
                .placeholder {
                    Circle().fill(Color.colorSurfaceDark)
                }
                .cacheMemoryOnly()
                .resizable()
                .scaledToFill()
                .frame(width: normalize(28), height: normalize(28))
                .clipShape(Circle())

            Text(entry.name)
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(entry.isMe ? accent : .colorTextDark)
                .lineLimit(1)

            Spacer()

            // ZERO LAW — sıfır skorlu katılımcı satırı "0" basmaz.
            Text(entry.score > 0 ? formatToShortNumber("\(entry.score)") : ZeroLaw.notYet)
                .font(.system(size: normalize(entry.score > 0 ? 12 : 9), weight: .black, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(.colorTextDark)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(entry.isMe ? accent.opacity(0.12) : Color.deepNavy.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .strokeBorder(entry.isMe ? accent.opacity(0.4) : .clear, lineWidth: 0.5)
                )
        )
    }

    private func headerTiming(_ detail: EventDetailData) -> String {
        let target = detail.status == "SCHEDULED" ? detail.startsAt : detail.endsAt
        guard let secs = TimeWindow.secondsRemaining(iso: target) else { return "" }
        // SETTLING dürüstlüğü: süre bitti + hâlâ ACTIVE → skorlar mühürleniyor.
        if secs <= 0 { return detail.status == "ACTIVE" ? "Settling…" : "Ended" }
        let prefix = detail.status == "SCHEDULED" ? "Starts in " : "Ends in "
        return prefix + TimeWindow.ledger(secs)
    }
}

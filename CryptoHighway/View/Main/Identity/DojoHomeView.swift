//
//  DojoHomeView.swift
//  CryptoHighway
//
//  🏯 THE DŌJŌ — kimlik bir liste satırı değil, GİDİLEN BİR ODA (2026-08-25)
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  Görsel vizyonun #17 kalemi: *"Promote identity from a profile list-row
//  into a dedicated character room."* Karnesi bunu KISMEN diye işaretliyordu
//  ve gerekçesi netti:
//
//      "DojoHomeView hiç var olmamış (kod+git 0). MainFlowRouter.Screen'de
//       kimlik/taht rotası YOK. IdentityShowcaseCard hero-tap navigasyon
//       yapmıyor — kart-içi 1.8s reveal ritüeli."
//
//  Yani oyuncunun KİM OLDUĞU, bir profil listesinin içinde bir satırdı.
//  Kazanılmış bir kimliğin gidilecek bir yeri yoktu.
//
//  ═══ NE YAPILDI — İCAT DEĞİL, BİRLEŞTİRME ══════════════════════════════
//  Tek bir yeni görsel dil üretilmedi; oda deponun KENDİ parçalarından
//  kuruldu (Ryu DNA'sı: kopyalama değil authentic uyarlama):
//    · `FocusChamberEnvironment` — yaşayan zemin, ustalıkla yükselen faz
//    · `IdentityTitleNameplate`  — kazanılmış unvan (5/5'te brandGold)
//    · `ItemIcon` + set.codes    — koleksiyon yayı (`SetCompletionHost`
//                                   dizilimi: lift [8,2,-6,2,8], orta büyük)
//    · `IdentitySet`             — accent · doctrineLine · title · codes
//
//  ═══ KATMAN: ODA (§4.10.D.1) ════════════════════════════════════════════
//  "Tek amaç · giriş töreni EN FAZLA BİR · çıkış her zaman görünür."
//  ⇒ Giriş töreni yalnız `FocusChamberEnvironment`ın faz flash'ıdır (zaten
//    motorun kendi tek-atışı). Yeni `repeatForever` YOK, yeni sürücü YOK.
//
//  ═══ B0 FAKİRLEŞMEZ (kimlik merdiveni yasası) ═══════════════════════════
//  Doğrulanmış hesapların **%92'si hiç doktrin kuşanmamış** — yani kuşanmamış
//  hâl bir kenar durum değil NORM. Oda o yüzden nötr hâlde de DOLU: üç hattın
//  üçü de kendi ilerlemesiyle görünür (kaç parça / 5), RONIN adı ve
//  "kazanılmamış" dili korunur. Boş bir oda göstermek, kimliği olmayan
//  oyuncuya "burası sana ait değil" demek olurdu.
//
import SwiftUI

struct DojoHomeView: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @AppStorage(IdentitySet.setCompleteKey) private var setTam: Bool = false
    // K32 · RITUAL — TrueMind zinciri (TrueMindCard emsali desen: shared
    // singleton; environment riski yok). Karanlık kapı: available false
    // iken sigil HİÇ çizilmez.
    @ObservedObject private var trueMindVM = TrueMindViewModel.shared
    // K33 — ZARF TÖRENİ: günün İLK girişinde mühür kırılır (çentikler
    // sırayla yanar, sayı belirir). Gün anahtarı cihaz-yerel bayrak.
    @AppStorage("ritual.envelopeDay") private var torenGunu: String = ""
    @State private var sigilReveal: CGFloat = 1

    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    /// Odanın ısısı — ustalıkla yükselir. Ölçü ZATEN inmiş eksen:
    /// kuşanmamış → idle · kuşanmış → active · 5/5 → ultimate.
    private var faz: ChamberPhase {
        guard worn != nil else { return .idle }
        return setTam ? .ultimate : .active
    }

    /// Bir hattın kaç parçası sahiplenilmiş — `IdentitySet.isComplete`in
    /// SAYAN hâli. Aynı kaynak, aynı kural (ayrı bir sayım YAZILMADI).
    private func sahiplenilen(_ set: IdentitySet) -> Int {
        let owned = Set(userVM.userItems.map { $0.itemCode })
        return set.codes.filter { owned.contains($0) }.count
    }

    var body: some View {
        ZStack {
            // K28 · THE READER — dōjō ustanın evidir: kapüşonlu usta arka
            // duvarda yaşar, faz yükseldikçe yaklaşır. K33 — zincir
            // KIRIKSA (streak 0) usta buz tonuna çekilir: ekran soğur.
            FocusChamberEnvironment(
                phase: faz, readerPresence: true,
                readerCold: trueMindVM.available
                    && (trueMindVM.home?.state.streakDays ?? 1) == 0)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(28)) {
                    baslik

                    // K32 · RITUAL — kişisel mühür: zincirin görünür serveti.
                    // Ustanın (arka duvar) önünde, onun ayaklarının dibinde.
                    if trueMindVM.available,
                       let s = trueMindVM.home?.state.streakDays, s > 0 {
                        RitualSigil(
                            streak: s,
                            accent: worn?.accent ?? .brandCyan,
                            reveal: sigilReveal)
                            .frame(
                                width: normalizeWidth(96),
                                height: normalizeWidth(96))
                            .padding(.top, normalizeHeight(4))
                            // K33 — günün ilk girişi: mühür TÖRENLE açılır.
                            // Dōjō'nun ekran-girişi ceremony'si BUDUR (RDL
                            // yasa 2: giriş başına TEK ceremony ✓).
                            .onAppear {
                                let bugun = String(Int(
                                    Calendar.current.startOfDay(for: Date())
                                        .timeIntervalSince1970))
                                guard torenGunu != bugun else { return }
                                torenGunu = bugun
                                sigilReveal = 0
                                RDLMotion.akici(RDLMotion.ceremony) {
                                    sigilReveal = 1
                                }
                            }
                    }

                    if let w = worn {
                        kusanmisOda(w)
                    } else {
                        nötrOda
                    }

                    hatlarSeridi
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.bottom, normalizeHeight(40))
            }
        }
        .pageTitle(AppLocale.t("dojo.home.title"))
        // K32 — sigilin verisi bayatsa tazele (fetchIfStale kendi eşiğiyle;
        // her girişte ağ vurmaz).
        .onAppear { trueMindVM.fetchIfStale() }
    }

    // MARK: - Başlık

    private var baslik: some View {
        VStack(spacing: normalizeHeight(6)) {
            Text(AppLocale.t("dojo.home.eyebrow"))
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .tracking(3)
                .foregroundStyle(.colorTextMutedDark2)

            // Kazanılmış unvan — 5/5'te brandGold, değilse hat aksanı.
            // Kuşanmamışta bileşen kendi nötr hâlini çiziyor (RONIN dili).
            IdentityTitleNameplate(earned: setTam, size: normalize(15))
        }
        .padding(.top, normalizeHeight(18))
    }

    // MARK: - Kuşanmış oda

    private func kusanmisOda(_ set: IdentitySet) -> some View {
        VStack(spacing: normalizeHeight(18)) {
            // Doktrinin kendi cümlesi — [K] kanonu: ÇEVRİLMEZ.
            // `verbatim:` ŞART — doktrin cümlesi [K] kanonudur: ÇEVRİLMEZ
            // (`MantraVault` mührüyle aynı sınıf, F3.1). `verbatim` burada bir
            // susturma değil BEYAN: *"bu veri çevrilecek nesir değildir."*
            // C14 cırcırının kendi taban dosyası düşürme yolunu böyle yazıyor.
            Text(verbatim: set.doctrineLine)
                .font(.dmSans(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.82))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(12))

            // Koleksiyon yayı — `SetCompletionHost` dizilimi birebir.
            // Sahip olunan parça ikonuyla, eksik olan SİLÜET: eksiklik
            // gizlenmez, GÖRÜNÜR kılınır (kilitli içerik aynı listede durur).
            HStack(spacing: normalizeWidth(8)) {
                let lift: [CGFloat] = [8, 2, -6, 2, 8]
                let owned = Set(userVM.userItems.map { $0.itemCode })
                ForEach(Array(set.codes.enumerated()), id: \.offset) { i, code in
                    let var_sahip = owned.contains(code)
                    ItemIcon(itemCode: code, imageUrl: nil,
                             size: normalize(i == 2 ? 54 : 42))
                        .opacity(var_sahip ? 1 : 0.22)
                        .grayscale(var_sahip ? 0 : 1)
                        .offset(y: normalizeHeight(lift[i]))
                }
            }

            ilerlemeSatiri(set)

            envanterKoprusu(set)
        }
    }

    /// Tören köprüsü — `<durum> · <sonraki eylem>` + chevron, mono uppercase,
    /// buton DEĞİL. Gramer `drop.owned.bridge` ("SENİN · ENVANTERDE GÖR") ve
    /// `forge.success.wear` ("DAHA GÜÇLÜ · ŞİMDİ KUŞAN") ile BİREBİR aynı —
    /// yeni bir dil icat edilmedi, kanona katılındı.
    ///
    /// Bu köprü aynı zamanda showcase kartından SÖKÜLEN envanter yolunun
    /// yeni evi: yol kaybolmadı, bir halka DERİNLEŞTİ.
    private func envanterKoprusu(_ set: IdentitySet) -> some View {
        let tam = sahiplenilen(set) == set.codes.count
        return Button {
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
            router.pushInventory()
        } label: {
            HStack(spacing: normalizeWidth(5)) {
                Text(AppLocale.t(tam ? "dojo.home.bridge.complete"
                                     : "dojo.home.bridge.partial"))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1.5)
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(8), weight: .black))
            }
            .foregroundStyle(tam ? Color.brandGold : set.accent)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    /// "3 / 5 · BUSHIDŌ" — sayı ve hat, tek satırda.
    private func ilerlemeSatiri(_ set: IdentitySet) -> some View {
        let n = sahiplenilen(set)
        return HStack(spacing: normalizeWidth(8)) {
            Text("\(n) / \(set.codes.count)")
                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(n == set.codes.count ? Color.brandGold : set.accent)
            // Unvan da [K]: STILL HAND / STORMBORN / UNBROKEN çevrilmez.
            Text(verbatim: set.title)
                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                .tracking(2)
                .foregroundStyle(.colorTextMutedDark2)
        }
    }

    // MARK: - Nötr oda (kuşanmamış — NORM, kenar durum değil)

    private var nötrOda: some View {
        VStack(spacing: normalizeHeight(12)) {
            Text(AppLocale.t("dojo.home.unsworn.body"))
                .font(.dmSans(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.78))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(16))

            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                router.pushInventory()
            } label: {
                Text(AppLocale.t("dojo.home.unsworn.cta"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(.colorTabBar)
                    .padding(.horizontal, normalizeWidth(18))
                    .padding(.vertical, normalizeHeight(9))
                    .background(Capsule().fill(Color.brandCyan))
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }

    // MARK: - Üç hattın şeridi

    /// Kuşanılsın kuşanılmasın ÜÇÜ DE görünür: oyuncu neyin peşinde
    /// olduğunu tek bakışta görür. Kuşanılan hat aksanıyla, diğerleri sessiz.
    private var hatlarSeridi: some View {
        VStack(spacing: normalizeHeight(10)) {
            Text(AppLocale.t("dojo.home.lines"))
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .tracking(3)
                .foregroundStyle(.colorTextMutedDark2)

            ForEach(IdentitySet.allCases, id: \.self) { set in
                let n = sahiplenilen(set)
                // B0 DÜŞÜŞÜ AÇIK YAZILIR (`b0_dusus_guard` haklıydı):
                // `set == worn` kuşanmamışta zaten `false` verirdi — davranış
                // doğruydu ama NİYET okunmuyordu. Bu depoda B0'ın sessizce
                // fakirleşmesi kayıtlı bir kusur sınıfı; o yüzden kural
                // "doğru davran" değil "B0'da NE OLDUĞUNU KODA YAZ".
                // ⇒ Kuşanılmamışken hiçbir hat aktif değildir; üçü de eşit
                //   sessizlikte durur ve oda yine DOLU kalır.
                let aktif = worn.map { $0 == set } ?? false
                HStack(spacing: normalizeWidth(10)) {
                    Rectangle()
                        .fill(aktif ? set.accent : Color.colorTextMutedDark2.opacity(0.25))
                        .frame(width: normalize(2), height: normalizeHeight(22))

                    Text(verbatim: set.title)
                        .font(.system(size: normalize(11), weight: aktif ? .black : .medium,
                                      design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(aktif ? set.accent : .colorTextMutedDark2)

                    Spacer()

                    Text("\(n)/\(set.codes.count)")
                        .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(n == set.codes.count
                                         ? Color.brandGold
                                         : .colorTextMutedDark2)
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.colorSurfaceDark.opacity(aktif ? 0.5 : 0.28))
                )
            }
        }
    }
}

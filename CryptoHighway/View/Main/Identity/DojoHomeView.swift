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
//  ═══ 🪜 BASAMAKLARIN ODADAKİ KARŞILIĞI (2026-09-10 · 21.6, 2. tur) ══════
//  `IdentityLadderRail` üç basamak VAAT eder; ikisinin mekanizması BU
//  dosyadadır (`hatlarSeridi`): 2/5'te hattın adı kendi rengini alır (`cevap`),
//  3/5'te oda hattın [K] cümlesini tutar (`durus`). Üçüncüsü (5/5) zaten
//  `SetCompletionHost` + brandGold sayaç. Nöbet: `set_merdiveni_guard.py`
//  Y10–Y13 (vaat = mekanizma · tek eşik · 44pt).
//
import SwiftUI

struct DojoHomeView: View {
    // Ölçekli tipografi ORTAM OKUMASI ister; okunmazsa punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @AppStorage(IdentitySet.setCompleteKey) private var setTam: Bool = false
    /// K32 · RITUAL — zincirin görünür serveti. Kaynak TEK: TrueMind zinciri.
    @ObservedObject private var trueMindVM = TrueMindViewModel.shared
    /// Tören GÜNDE BİR: aynı gün ikinci girişte mühür açılmaz, durur.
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
    ///
    /// 🔴 SÜZGEÇ DÜZELTİLDİ (2026-09-10 · 21.6). Bu sayım `quantity > 0`
    /// SÜZGECİNİ ATLIYORDU, `isComplete(in:)` ise atlamıyor. Miktarı sıfıra
    /// düşmüş bir satır (harcanmış/takas edilmiş parça) burada "sahip"
    /// sayılıyordu ⇒ oda "5 / 5" derken 5/5 töreni ASLA oynamazdı ve iki
    /// gerçek aynı ekranda dururdu ([[feedback_dolu_alan_dogru_deger_degil]]).
    /// Sayım artık merdivenin TEK kaynağından gelir.
    private func sahiplenilen(_ set: IdentitySet) -> Int {
        IdentityLadder.sahiplenilen(set, items: userVM.userItems)
    }

    var body: some View {
        ZStack {
            // K33 — zincir KIRIKSA (streak 0) usta buz tonuna çekilir: ekran
            // soğur. Zincir bilinmiyorsa (kapı kapalı) soğutma YOK — bilmediğini
            // kötü haber diye göstermek sahte sinyaldir.
            FocusChamberEnvironment(
                phase: faz, readerPresence: true,
                readerCold: trueMindVM.available
                    && (trueMindVM.home?.state.streakDays ?? 1) == 0)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(24)) {
                    baslik

                    // K32 · RITUAL — kişisel mühür: her tamamlanan gün bir
                    // çentik, her 7. gün uzun ve parlak. Ustanın önünde durur.
                    // Zincir yoksa (0 ya da kapı kapalı) HİÇ doğmaz — boş
                    // mühür bir vaat değil bir yalandır.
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
                            // Günün İLK girişi: mühür törenle açılır. DŌJŌ'nun
                            // ekran-girişi ceremony'si BUDUR (RDL yasa 2 —
                            // giriş başına tek tören) ve günde bir kez oynar.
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

                    // 🔴 EKSİK OLAN FİİL (indeks:21.6): oda OKUNUYORDU ama
                    // oyuncu hiçbir yerde "bu hâli KUŞANIYORUM" diyemiyordu.
                    // Şerit o fiildir; aşağıdaki `hatlarSeridi` defter olarak
                    // kalır (biri SEÇER, öteki SAYAR — ikisi ayrı iştir).
                    WornStateRail()

                    hatlarSeridi
                }
                // 🔴 SAYFA KENARI HİZAYA ÇEKİLDİ (20pt → 16pt · 2026-09-15 · hüküm 21.233)
                //    39 sayfanın 32'si 16pt; bu sayfaya girince bütün
                //    içerik 4pt içeri kayıyordu.
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(40))
            }
        }
        .pageTitle(AppLocale.t("dojo.home.title"))
    }

    // MARK: - Başlık

    private var baslik: some View {
        VStack(spacing: normalizeHeight(6)) {
            Text(AppLocale.t("dojo.home.eyebrow"))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlSolukIkincil)

            // Kazanılmış unvan — 5/5'te brandGold, değilse hat aksanı.
            // Kuşanmamışta bileşen kendi nötr hâlini çiziyor (RONIN dili).
            // Tur 14 (2026-10-08): `setTam` SAHİPLİK köprüsüydü → Gold'la
            // alınan 5/5'te plaka altın, aşağıdaki şerit aksan. Kanıt aynı
            // kaynaktan: `isProven(in:)` = `IdentityLadder.kanitli`.
            IdentityTitleNameplate(earned: worn?.isProven(in: userVM.userItems) ?? false,
                                   size: normalize(15))
        }
        .padding(.top, normalizeHeight(16))
    }

    // MARK: - Kuşanmış oda

    private func kusanmisOda(_ set: IdentitySet) -> some View {
        VStack(spacing: normalizeHeight(16)) {
            // Doktrinin kendi cümlesi — [K] kanonu: ÇEVRİLMEZ.
            // `verbatim:` ŞART — doktrin cümlesi [K] kanonudur: ÇEVRİLMEZ
            // (`MantraVault` mührüyle aynı sınıf, F3.1). `verbatim` burada bir
            // susturma değil BEYAN: *"bu veri çevrilecek nesir değildir."*
            // C14 cırcırının kendi taban dosyası düşürme yolunu böyle yazıyor.
            Text(verbatim: set.doctrineLine)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.82))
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
            HStack(spacing: normalizeWidth(4)) {
                Text(AppLocale.t(tam ? "dojo.home.bridge.complete"
                                     : "dojo.home.bridge.partial"))
                    .rdlYazi(.satir)
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(8), weight: .black))
            }
            // Altın KANITTAN (tur 13): Gold'la alınan 5/5 hat aksanında kalır.
            .foregroundStyle(IdentityLadder.kanitli(set, items: userVM.userItems) ? Color.brandGold : set.accent)
            // 44pt — HIG asgari hedef alanı (2026-09-10, 2. tur). Bu köprü
            // Dōjō'nun tek envanter yoluydu ve 9pt metin + chevron'dan ibaretti
            // (~12pt yüksek). Görsel DEĞİŞMEDİ; yalnız dokunma çerçevesi büyüdü.
            // `44` bilerek `normalize(44)` DEĞİL: HIG eşiği mutlaktır, küçük
            // cihazda ölçeklenip altına inmemeli.
            .frame(minHeight: 44)
            .contentShape(Rectangle())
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
                .foregroundStyle(IdentityLadder.kanitli(set, items: userVM.userItems) ? Color.brandGold : set.accent)
            // Unvan da [K]: STILL HAND / STORMBORN / UNBROKEN çevrilmez.
            Text(verbatim: set.title)
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSolukIkincil)
        }
    }

    // MARK: - Nötr oda (kuşanmamış — NORM, kenar durum değil)

    private var nötrOda: some View {
        VStack(spacing: normalizeHeight(12)) {
            Text(AppLocale.t("dojo.home.unsworn.body"))
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.78))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(16))

            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                router.pushInventory()
            } label: {
                Text(AppLocale.t("dojo.home.unsworn.cta"))
                    .rdlYazi(.eylem)
                    .foregroundStyle(Color.rdlVurguUstu)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(8))
                    .background(Capsule().fill(Color.brandCyan))
                    .skTekSatir()
                    // 44pt — HIG asgari hedef alanı; kapsül görseli AYNEN kalır
                    // (29pt), yalnız dokunma çerçevesi büyür. B0'ın (%92) tek tuşu.
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }

    // MARK: - Üç hattın şeridi

    /// Kuşanılsın kuşanılmasın ÜÇÜ DE görünür: oyuncu neyin peşinde
    /// olduğunu tek bakışta görür. Kuşanılan hat aksanıyla, diğerleri sessiz.
    private var hatlarSeridi: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("dojo.home.lines"))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlSolukIkincil)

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
                // 🪜 BASAMAK = MEKANİZMA (2026-09-10, 2. tur). Merdiven "hat
                // cevap verir / hat ayakta durur" diye VAAT ediyordu ama oda
                // yalnız KUŞANILAN hattı renklendiriyor ve yalnız onun cümlesini
                // tutuyordu — vaat vardı, karşılığı yoktu
                // ([[feedback_canlida_kurulu_calisti_degil]]). İki basamağın
                // odadaki karşılığı BU İKİ DEĞİŞKENDİR:
                //   · cevap (≥2/5): hattın ADI kendi rengini alır — kuşanılsın
                //     kuşanılmasın ("carried into the game or not").
                //   · durus (≥3/5): oda hattın [K] cümlesini TUTAR — sen yokken de.
                // Çubuk ve kalın ağırlık KUŞANMANIN işareti olarak kalır: iki
                // eksen (toplama ↔ kuşanma) ayrı okunur, karışmaz. Sıfır parçada
                // ikisi de kapalıdır ⇒ B0 yasası bozulmaz (üçü eşit sessizlikte).
                let cevap = IdentityLadder.acik(.cevap, sahiplenilen: n, toplam: set.codes.count)
                let durus = IdentityLadder.acik(.durus, sahiplenilen: n, toplam: set.codes.count)
                // Altın SAHİPLİKTEN değil KANITTAN (tur 13): Gold'la alınan 5/5
                // sayaçta da şeritte de hat aksanında kalır.
                let kanitli = IdentityLadder.kanitli(set, items: userVM.userItems)
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(8)) {
                    Rectangle()
                        .fill(aktif ? set.accent : Color.colorTextMutedDark2.opacity(0.25))
                        .frame(width: normalize(2), height: normalizeHeight(22))

                    Text(verbatim: set.title)
                        .font(.system(size: normalize(11), weight: aktif ? .black : .medium,
                                      design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle((aktif || cevap) ? set.accent : Color.rdlSolukIkincil)

                    Spacer()

                    Text("\(n)/\(set.codes.count)")
                        .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(kanitli ? Color.brandGold : Color.rdlSolukIkincil)
                }

                    if durus {
                        // 3/5 — "oda hattın kendi cümlesini tutar, sen yokken de".
                        // Kuşanılmadan da durur; [K] kanonu: ÇEVRİLMEZ (`verbatim`).
                        // Gölge/gradyan/animasyon YOK — düz metin, offscreen pass sıfır.
                        Text(verbatim: set.doctrineLine)
                            .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                            .foregroundStyle(set.accent.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // 🪜 MERDİVEN — sayı ne AÇTIĞINI söylemiyordu. "3/5" bir
                    // sayaçtır; merdiven onu üç basamağa çevirir ve bir
                    // sonraki kilidi ŞARTIYLA BİRLİKTE görünür tutar.
                    // Kuşanılsın kuşanılmasın ÜÇ hatta da çizilir — B0
                    // fakirleşmez (bkz. dosya başlığı).
                    IdentityLadderRail(hat: set, sahiplenilen: n, kanitli: kanitli)
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.rdlGirdi.opacity(aktif ? 0.5 : 0.28))
                )
            }
        }
    }
}

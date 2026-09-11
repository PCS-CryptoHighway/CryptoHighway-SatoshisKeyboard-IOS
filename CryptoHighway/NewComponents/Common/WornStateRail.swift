//
//  WornStateRail.swift
//  CryptoHighway
//
//  🥋 "HÂLİNİ KUŞAN" ŞERİDİ — görünüm slotunun SEÇME yüzeyi (indeks:21.6)
//
//  ═══ NİYE AYRI BİR ŞERİT ════════════════════════════════════════════════
//  Dōjō'da zaten iki yüzey var ve İKİSİ DE OKUMA yüzeyi:
//    · `kusanmisOda(_:)`  — kuşanılan hattın koleksiyon yayı (silüetli)
//    · `hatlarSeridi`     — üç hattın n/5 defteri (dikey, sessiz)
//  Oyuncunun hiçbir yerde "ben bu hâli KUŞANIYORUM" diyebildiği bir yer
//  yoktu; hâl `syncWornDoctrine`ın hesabıydı. Bu şerit o eksik FİİLDİR.
//
//  ⚠ YATAY, ÇÜNKÜ DİKEY ZATEN DOLU: `hatlarSeridi` dikey defterdir. Aynı üç
//  satırı ikinci kez dikey basmak ekranı tekrar ettirirdi. Yatay şerit deponun
//  kendi emsalidir (`IdentityLinesRail`) — yeni bir yerleşim dili İCAT
//  EDİLMEDİ.
//
//  ═══ KARE BÜTÇESİ — DÜRÜST KAYIT ═══════════════════════════════════════
//  🔴 TABAN ALINDI VE KIRMIZI (2026-09-10, ikinci tur — ilk yazım "taban
//  yok" diyordu, bayatladı): `karne/perf-taban-2026-08-22/OLCUM.md` build
//  360 · iPhone Air · min 107 fps (kapı ≥110 ✗) · hitch 14,5 ms/s (kapı ≤5 ✗).
//  Kırmızı taban parkı KALDIRMAZ, SERTLEŞTİRİR: efekt yalnız önce/sonra
//  `perf_sample` ile iner (OLCUM.md sırası: önce BLOK A, sonra BLOK B).
//  Bu yüzeyin kendi maliyeti cihazda ÖLÇÜLMEDİ; iddia "N ms" DEĞİL, "yeni
//  maliyet sınıfı yok"tur. O yüzden bu yüzey ölçüm gerektiren HİÇBİR YENİ
//  MALİYET SINIFI açmaz:
//    · yeni katman YOK        — blur/material/gradient-mesh/Canvas/
//                               TimelineView/gölge/parçacık: sıfır
//    · yeni sürücü YOK        — `repeatForever` 0 · `Timer` 0 · `onReceive` 0
//                               ⇒ durdurulacak bir ömür de yok
//    · yerleşim değişmiyor    — seçim `.offset`/`.scaleEffect`/`.frame`
//                               oynatmaz; yalnız STROKE RENGİ + ÇİP OPAKLIĞI
//                               değişir ⇒ yeni layout pass yok
//    · hareket sınıfı         — `RDLMotion.akici(.state)` (0.14 s, var olan
//                               token, var olan çağrı sınıfı). El hızıyla
//                               tetiklenir (≤1/sn), tek atış.
//  ⇒ ÖLÇÜLMEDEN EKLENEN maliyet yok; eklenen tek şey var olan bir token'ın
//    bir çağrı yeri daha olmasıdır.
//
//  🅿 PARK-OLCUM — USTA HÂLİNİN IŞILTISI. "Parlak faz" için bir nabız/shimmer
//  doğal aday: reddedildi. Sürekli bir parlaklık `repeatForever` ister ve
//  onun bedeli tabansız savunulamaz ([[feedback_olcek_sessiz_yuvarlar]]
//  kardeşi: ölçülmemiş maliyet "muhtemelen ucuz" diye eklenmez). Usta hâli
//  bugün STATİK brandGold ile verilir — kanıt görünür, bedel sıfır. Işıltı,
//  hitch/FPS tabanı yeşile döndüğünde ayrı bir dalgadır.
//
//  ═══ REDUCE MOTION ══════════════════════════════════════════════════════
//  `RDLMotion.akici` tek kapıdan geçer: Reduce Motion açıkken 0.12 s
//  çapraz-geçiş. Ve hareket YÜK TAŞIMAZ — seçili hâl halkadan ve "WORN"
//  çipinden OKUNUR. Kapalıyken görünen şey boşluk değil, aynı kartın
//  seçili hâlidir (dürüst hâl).
//
//  ═══ KAZANILAN ≠ SATIN ALINAN ═══════════════════════════════════════════
//  `Color.brandGold` bu dosyada YALNIZ kanıt taşıyan iki rütbede geçer
//  (`.kanitli` · `.usta`). Açılış (3/5) köken sormaz ⇒ hat aksanı, altın
//  DEĞİL. Gerekçe `IdentityAppearanceSlot` başlığında.
//
//  ═══ ALMADIĞIMIZ — kopyalama değil İLKE-ÇIKARMA ════════════════════════
//  Referanstan alınan tek şey MEKANİZMADIR: "görünüm ayrı bir slottur".
//  Alınmayan dört şey ve gerekçeleri (bu liste bir süs değil bir SINIRDIR):
//
//  ① KOSTÜM SATIŞ RAYI — referansta hâl 6 ödeme-arkası ekranda "Limit 1/1"
//     + iki katmanlı geri sayımla satılıyor. Bizde hâl YALNIZ hattın
//     relic'leriyle açılır: pakete konmaz, teklif rayına girmez, premium
//     raya ASLA. Konsaydı gösterge emeğe değil PARAYA bağlanırdı.
//  ② 3B GÖVDE GİYDİRME + döndürülebilir model önizlemesi — bizde karakter
//     yuvarlak bir portre, gövde yok. Ölçülmemiş bir render bütçesi eklemek
//     "ölçülmeden maliyet eklenmez" hükmüne çarpar. ⚠ Depodaki ölü MineRift
//     gövde-giydirme kodu SİLİNMEZ (dönüştür-silme): ileride altyapı.
//  ③ ÖZEL İSİMLER — karakter/hamle/şehir adlarının hiçbiri taşınmadı. Bu
//     dosyadaki üç dünya adı deponun KENDİ `WorldConfig` adlarıdır.
//  ④ AURA SEKMESİNİN SIĞLIĞI (1 sahip · 1 kilitli) — hâl seçimi ancak üç
//     hattın üçü de gerçek bir varyant taşıdığında anlamlıdır; şerit üçünü
//     birden, kendi ilerlemesiyle gösterir.
//
//  Nöbet (metin, 8 yasa): `tools/numbers/gorunum_slotu_guard.py`
//  Nöbet (mantık, derlenir+koşar): `tools/numbers/gorunum_slotu_fikstur_guard.py`
//  Mutasyon: `gorunum_slotu_mutasyon.py` (12 + 2 kontrol) ·
//            `gorunum_slotu_fikstur_mutasyon.py` (10 + 2 kontrol)
//  İçerik paketi: `ContentPacks/gorunum-slotu-content-pack.md` ·
//  makine aynası `ContentPacks/gorunum-slotu/gorunum-slotu-icerik.json`
//

import SwiftUI

// MARK: - Dünya adı ([K] — çevrilmez)

extension IdentitySet {
    /// Hattın DÜNYASI — `FocusChamberEnvironment`ın `WorldConfig` adları.
    ///
    /// DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ. `set.title` (STILL HAND /
    /// STORMBORN / UNBROKEN) ve `doctrineLine` ile aynı sınıf: bunlar nesir
    /// değil KANONİK ADLARDIR. Ad tek olmazsa oyuncunun kuşandığı dünya
    /// ekranın diline göre başka bir şey olur.
    ///
    /// ⚠ İKİNCİ BİR SÖZLÜK DEĞİL: adlar `FocusChamberEnvironment` başlığında
    /// zaten yazılıydı — orada YORUMDU, burada VERİ oldu. Yorum kodu taklit
    /// eder ([[feedback_yorum_kodu_taklit_eder]]); ad artık okunabilir.
    var dunyaAdi: String {
        switch self {
        case .bushido: return "THE STILL DŌJŌ"
        case .tempest: return "THE STORM"
        case .tetsu:   return "THE FORGE"
        }
    }

    /// Dünyanın bir cümlesi — çevrilebilir nesir ([K] DEĞİL).
    var dunyaCumlesiAnahtari: String {
        switch self {
        case .bushido: return "dojo.worn.desc.bushido"
        case .tempest: return "dojo.worn.desc.tempest"
        case .tetsu:   return "dojo.worn.desc.tetsu"
        }
    }
}

// MARK: - Şerit

struct WornStateRail: View {
    // Ölçekli tipografi ORTAM OKUMASI ister; okunmazsa punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    @EnvironmentObject var userVM: UserViewModel

    /// Seçim — yalnız BU şerit yazar.
    @AppStorage(IdentityAppearanceSlot.secimAnahtari) private var secim: String = ""
    /// Yürürlükteki hat — okunur (hangi kart "kuşanılı" görünecek).
    @AppStorage(IdentityAppearanceSlot.yururlukAnahtari) private var yururluk: String = ""

    private var durumlar: [IdentityAppearanceSlot.HatDurumu] {
        IdentityAppearanceSlot.tumDurumlar(userVM.userItems)
    }

    private var acikVarMi: Bool { durumlar.contains(where: \.acikMi) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            baslik

            ScrollView(.horizontal, showsIndicators: false) {
                // `.top`: açık kartta usta-ilerleme satırı var, kilitlide yok —
                // boylar ayrışınca ortalama hizası kartları "yüzdürür".
                HStack(alignment: .top, spacing: normalizeWidth(10)) {
                    ForEach(durumlar, id: \.set.rawValue) { d in
                        halKarti(d)
                    }
                }
                .padding(.horizontal, normalizeWidth(2))
            }

            if acikVarMi {
                kanalSatiri
                if !secim.isEmpty { birakDugmesi }
            } else {
                bosDurum
            }
        }
        .onAppear {
            // Açıklık önbelleğini tazele — envanter bu ekrana gelmeden
            // değişmiş olabilir (kervanda satış). Kural yüzeyde değil
            // `IdentityAppearanceSlot`ta; burası yalnız TETİK.
            IdentityAppearanceSlot.kalibiTazele(items: userVM.userItems)
            if userVM.userItems.isEmpty { userVM.getUserItems(forceRefresh: false) }
        }
    }

    // MARK: - Başlık + yasa

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(AppLocale.t("dojo.worn.eyebrow"))
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .tracking(3)
                .foregroundStyle(.colorTextMutedDark2)

            // SLOTUN YASASI — tek cümlede: görünüm gücün yan ürünü değil.
            Text(AppLocale.t("dojo.worn.law"))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// 🔴 KANAL SATIRI — "kanalsız içerik yok" yasasının GÖRÜNEN hâli.
    /// Bu hâl nereden gelir sorusunun cevabı ekranda durur: LFA düşüşü ve
    /// sıralama dilimi. Geri sayım YOK, "son şans" YOK — kural, aciliyet değil.
    private var kanalSatiri: some View {
        Text(AppLocale.t("dojo.worn.channel"))
            .font(.system(size: normalize(8.5), weight: .black, design: .monospaced))
            .tracking(1.5)
            .foregroundStyle(.colorTextMutedDark2.opacity(0.9))
    }

    // MARK: - Boş durum (B0 — oda FAKİRLEŞMEZ)

    /// Hiçbir hat açık değilken: oda boş kalmaz, kartlar yine üç ilerlemeyle
    /// durur. Metin kuralı söyler ve BUGÜNKÜ davranışın sürdüğünü yazar —
    /// "burası sana ait değil" demez.
    private var bosDurum: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(AppLocale.t("dojo.worn.empty"))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
            kanalSatiri
        }
    }

    // MARK: - Kart

    @ViewBuilder
    private func halKarti(_ d: IdentityAppearanceSlot.HatDurumu) -> some View {
        let set = d.set
        let kusanili = (yururluk == set.rawValue)
        let secili = (secim == set.rawValue)
        let kanit = rutbeAltini(d.rutbe)

        Button {
            guard d.acikMi else { return }
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
            AnalyticsManager.shared.track(
                "worn_state_pick",
                props: ["line": set.rawValue, "rank": "\(d.rutbe.rawValue)"]
            )
            // TEK HAREKET — var olan token, var olan sınıf. Yeni sürücü yok.
            RDLMotion.akici(RDLMotion.state) {
                IdentityAppearanceSlot.sec(secili ? nil : set, items: userVM.userItems)
            }
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(verbatim: set.dunyaAdi)
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(d.acikMi ? set.accent : .colorTextMutedDark2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(AppLocale.t(set.dunyaCumlesiAnahtari))
                    .font(.inter(normalize(9.5), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(d.acikMi ? 0.66 : 0.38))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                rutbeCipi(d, kusanili: kusanili, kanit: kanit)
                ustaIlerlemesi(d)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(10))
            .frame(width: normalizeWidth(168), alignment: .leading)
            // ≥44pt hedef alanı — kart yüksekliği tabandan kilitli.
            .frame(minHeight: normalizeHeight(76), alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.colorSurfaceDark.opacity(secili ? 0.55 : 0.28))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(halkaRengi(d, secili: secili, kanit: kanit),
                                          lineWidth: secili ? 1.4 : 1.0)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!d.acikMi)
        // VoiceOver: kart bir DÜĞMEDİR ve durumunu SÖYLER.
        .accessibilityLabel(Text(verbatim: set.dunyaAdi))
        .accessibilityValue(Text(a11yDurum(d, kusanili: kusanili)))
        .accessibilityHint(Text(AppLocale.t(d.acikMi ? "dojo.worn.a11y.hint"
                                                     : "dojo.worn.a11y.hint.locked")))
    }

    // MARK: - Rütbe dili

    /// 🔴 KANIT-ROZETİ KAPISI — brandGold YALNIZ burada doğar.
    /// `.acik` (3/5) köken sormaz ⇒ altın ALAMAZ. Nöbet bu fonksiyonun ADINI
    /// çapa alır ([[feedback_satir_referansi_curur]] — satır kayar, sembol
    /// kalır).
    private func rutbeAltini(_ r: IdentityAppearanceSlot.Rutbe) -> Bool {
        r >= .kanitli
    }

    private func halkaRengi(_ d: IdentityAppearanceSlot.HatDurumu,
                            secili: Bool,
                            kanit: Bool) -> Color {
        guard d.acikMi else { return Color.colorTextMutedDark2.opacity(0.18) }
        if kanit { return Color.brandGold.opacity(secili ? 0.85 : 0.45) }
        return d.set.accent.opacity(secili ? 0.8 : 0.32)
    }

    @ViewBuilder
    private func rutbeCipi(_ d: IdentityAppearanceSlot.HatDurumu,
                           kusanili: Bool,
                           kanit: Bool) -> some View {
        HStack(spacing: normalizeWidth(5)) {
            if !d.acikMi {
                // DÜRÜST İLERLEME — kilit değil MESAFE; kural açıkça yazılı.
                Text(String(format: AppLocale.t("dojo.worn.locked"),
                            d.sahiplenilen, d.toplam, IdentityAppearanceSlot.acikEsik))
                    .font(.system(size: normalize(8.5), weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(.colorTextMutedDark2)
            } else {
                // 🔴 `.acik` ÇİPİ NÖTRDÜR — hat aksanı DEĞİL (2026-09-10, ikinci
                // tur). İlk yazımda çip aksanla çiziliyordu; BUSHIDŌ'nun aksanı
                // (D9A441) brandGold'a (FFD700) o kadar yakın ki satın alınmış
                // bir hâlin çipi KANIT gibi okunurdu. Rozet dili İKİ jetondur:
                //   · kanıt      → `Color.brandGold`          (yalnız .kanitli/.usta)
                //   · nötr       → `Color.colorTextMutedDark2` (.acik — köken sorulmadı)
                // Hat rengi kartın BAŞLIĞINDA kalır: o KİMLİKTİR, kanıt değil.
                Text(AppLocale.t(rutbeAnahtari(d.rutbe)))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(kanit ? Color.inkOnAccent : Color.colorTextMutedDark2)
                    .padding(.horizontal, normalizeWidth(5))
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(kanit
                                       ? Color.brandGold.opacity(d.rutbe == .usta ? 1.0 : 0.55)
                                       : Color.colorTextMutedDark2.opacity(0.14))
                    )

                if kusanili {
                    Text(AppLocale.t("dojo.worn.chip.worn"))
                        .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(.colorTextDark.opacity(0.85))
                }
            }
        }
    }

    private func rutbeAnahtari(_ r: IdentityAppearanceSlot.Rutbe) -> String {
        switch r {
        case .kilitli:  return "dojo.worn.chip.open"
        case .acik:     return "dojo.worn.chip.open"
        case .kanitli:  return "dojo.worn.chip.proof"
        case .usta:     return "dojo.worn.chip.master"
        }
    }

    // MARK: - Usta hâlinin kanalı (ekranda — kanalsız içerik yok)

    /// 🔴 USTA HÂLİNİN KANALI DA GÖRÜNÜR. İlk yazımda `ustaEsik` ve `zincir`
    /// hesaplanıyor ama HİÇ ÇİZİLMİYORDU: parlak fazın tek yolu (relic
    /// takılıyken tamamlanan Omegatsu zinciri, sunucuda `GILD_THRESHOLD`)
    /// oyuncuya söylenmiyordu — "kanalsız içerik" yasağının usta varyantı
    /// için ihlali. Şimdi açık kartta mesafe + kanal adı durur; eşik koddan
    /// gelir (`ustaEsik`), metne gömülmez (`dojo.worn.locked` ile aynı yasa).
    /// Kilitli kartta çizilmez: açık olmayan hâlin ustası yoktur. Usta kartta
    /// çizilmez: kanıt çipin kendisidir (dolu brandGold).
    /// Sayı `zincir` = hattın en ileri relic'i; `min` ile eşiğe kırpılır —
    /// sunucu verisi eşiği aşıp yaldız gecikmişse "27/25" yazılmaz.
    @ViewBuilder
    private func ustaIlerlemesi(_ d: IdentityAppearanceSlot.HatDurumu) -> some View {
        if d.acikMi && d.rutbe != .usta {
            Text(ustaIlerlemeMetni(d))
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.colorTextMutedDark2.opacity(0.85))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func ustaIlerlemeMetni(_ d: IdentityAppearanceSlot.HatDurumu) -> String {
        String(format: AppLocale.t("dojo.worn.master.progress"),
               min(d.zincir, IdentityAppearanceSlot.ustaEsik),
               IdentityAppearanceSlot.ustaEsik)
    }

    private func a11yDurum(_ d: IdentityAppearanceSlot.HatDurumu, kusanili: Bool) -> String {
        guard d.acikMi else {
            return String(format: AppLocale.t("dojo.worn.locked"),
                          d.sahiplenilen, d.toplam, IdentityAppearanceSlot.acikEsik)
        }
        var parcalar = [AppLocale.t(rutbeAnahtari(d.rutbe))]
        if kusanili { parcalar.append(AppLocale.t("dojo.worn.chip.worn")) }
        // VoiceOver da usta kanalını duyar — gören oyuncudan fazlasını değil,
        // azını da değil (ikiz kural: çizilen her şey okunur).
        if d.rutbe != .usta { parcalar.append(ustaIlerlemeMetni(d)) }
        return parcalar.joined(separator: " · ")
    }

    // MARK: - Bırakma (geri dönüş HER ZAMAN açık)

    /// Seçimi bırakmak bir CEZA değil bir GERİ DÖNÜŞTÜR: dünya yine ekipmanı
    /// izler. Tek yönlü kapı koymak, oyuncuyu kendi seçiminin içine kilitler.
    private var birakDugmesi: some View {
        Button {
            SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
            RDLMotion.akici(RDLMotion.state) {
                IdentityAppearanceSlot.sec(nil, items: userVM.userItems)
            }
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Text(AppLocale.t("dojo.worn.release"))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1.5)
                Text(AppLocale.t("dojo.worn.release.note"))
                    .font(.inter(normalize(9.5), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            .foregroundStyle(.colorTextDark.opacity(0.8))
            .frame(maxWidth: .infinity, alignment: .leading)
            // ≥44pt — metin küçük, HEDEF değil.
            .frame(minHeight: normalizeHeight(44), alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityLabel(Text(AppLocale.t("dojo.worn.release")))
        .accessibilityHint(Text(AppLocale.t("dojo.worn.release.note")))
    }
}

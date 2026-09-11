//
//  KanitRafiView.swift
//  CryptoHighway
//
//  KANIT KOZMETİKLERİ — üç rafın YÜZEYİ (2026-09-10)
//
//  ═══ NEREDE DURUR ═════════════════════════════════════════════════════════
//  Kendi sayfası: `KanitKozmetikleriView` (Profil → PROOF COSMETICS satırı).
//  Profil'den TEK dokunuş, sekme çubuğundan İKİ. Raf hiçbir kapının
//  arkasında değildir; boş raf da çizilir, çünkü hedefi saklamak zorluğu
//  gizlemektir. (PROOF SHELF'in içine montaj DÜŞÜNÜLDÜ, ölçüldü, vazgeçildi:
//  o dosya aynı dakikalarda kardeş hattın elindeydi — gerekçe sayfa
//  dosyasının künyesinde.)
//
//  ═══ ÜÇ HÂL, İKİ DİL ══════════════════════════════════════════════════════
//  Her karo üç hâlden birindedir ve ÜÇÜ DE ÇİZİLİR — kilitli karo silinmez:
//    · KİLİTLİ   → kesik çizgili karo + NOT YET + ŞART (sayı koddan, `%d`)
//                  + KAPI (karonun kendisi düğmedir, VoiceOver'a düğme der).
//    · ELDE      → çerçeve açık, çip YOK, cümle YOK. Satın alınan
//                  aşağılanmaz — sessizdir. (Yalnız forge rafında mümkün.)
//    · KAZANILDI → altın kanıt çipi + altın zemin. `Color.brandGold` bu
//                  dosyada YALNIZ `kanitCipi` ve `acikZemin` içinde doğar;
//                  nöbet Y3 bildirim haritasıyla ölçer.
//
//  ═══ HAREKET ─ NE VAR, NE YOK ═════════════════════════════════════════════
//  VAR : üç rafın tek atışlık varışı — `RDLMotion.reveal` + `staggerDelay`
//        (0 / 35 / 70 ms), yalnız opaklık + 6pt kayma. Kardeş kaidelerin
//        varışıyla AYNI sınıf; yeni maliyet sınıfı yok. Panelin kendi
//        340 ms'inin içinde biter ⇒ iki animasyon değil TEK jest.
//  YOK : `repeatForever` yok · `TimelineView` yok · `Canvas` yok · blur yok ·
//        gölge yığını yok · `Timer` yok. Ekran girişi başına `.ceremony`
//        sınıfı animasyon sıfırdır.
//  PARK: (a) yeni kazanılan karoda tek atışlık altın süpürme, (b) kesik
//        çizgili karoda nefes (breathPeriod 4.0 s), (c) tier çerçevesinde
//        parıltı — üçü de kare-başına-iş sınıfıdır ve bu hatta taban ölçümü
//        YOK. Ölçülmemiş maliyet eklenmez; içerik ve UX parkta değil.
//  🔴 ms RAKAMI İDDİA EDİLMİYOR: cihaz izi (iPhone Air · 120 Hz · 8,33 ms)
//        olmadan bir ms yazmak "muhtemelen ucuz" demektir.
//  REDUCE MOTION: kayma SIFIRLANIR (`azHareket`), opaklık `RDLMotion.honest`
//        kapısında 120 ms çapraz-geçişe iner. Kapalıyken görünen şey BOŞLUK
//        DEĞİL: aynı üç raf, aynı sayaçlar, aynı şartlar — hareketin içinde
//        hiçbir bilgi yoktur.
//  YAŞAM DÖNGÜSÜ: `onAppear` varışı başlatır ve mühür kaydını okur;
//        `onDisappear` varışı sıfırlar. Durdurulacak süregiden animasyon yok.
//  KUTLAMA YOK — ve bu bir karar: raf bir ödül değil bir SİCİLDİR. Yaldız
//        ve mühür törenleri zaten kendi host'larında (`AchievementCelebration-
//        Host`, `lfa.seal.*`); buraya izole bir ses koymak gürültü olurdu.
//
//  ═══ LFA'YA SIFIR TEMAS ═══════════════════════════════════════════════════
//  Tap zone'a jest EKLENMEDİ. Bu dosya `LFAViewModel`/`LFAStore` okumaz,
//  combo/drop/tier hesabı yapmaz; yalnız `userVM.userItems` ve istatistiğin
//  `sealed` listesini sayar.
//
import SwiftUI

struct KanitRafiView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @StateObject private var statsVM = StatisticsViewModel()

    @Environment(\.accessibilityReduceMotion) private var azHareket
    /// Punto kapısı `KanitTip` oyuncunun Dynamic Type hâlini buradan okur;
    /// ortam okunduğu için ayar değişince gövde yeniden çizilir.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @State private var varildi = false

    /// Raflar her `userItems` / `statistics` değişiminde BİR KEZ kurulur;
    /// karolar hazır diziler alır. Görünüm gövdesinde filtre işi YOK.
    private var raflar: [KanitRafDurumu] {
        KanitKozmetikleri.raflar(items: userVM.userItems,
                                 sealed: statsVM.statistics?.sealed)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(14)) {
            baslikBlogu

            ForEach(Array(raflar.enumerated()), id: \.element.id) { indeks, raf in
                rafKarti(raf)
                    .opacity(varildi ? 1 : 0)
                    .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                    .animation(
                        RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                        value: varildi
                    )
            }

            Text(KanitMetin.t("kanit.mantra"))
                .font(KanitTip.mono(9, weight: .black, olcek: dinamikTip))
                .tracking(1.4)
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear {
            varildi = true
            statsVM.fetchStatistics(title: "lfa")
        }
        .onDisappear { varildi = false }
    }

    // MARK: - Başlık

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(KanitMetin.t("kanit.title"))
                .font(KanitTip.mono(11, weight: .black, olcek: dinamikTip))
                .tracking(2.2)
                .foregroundStyle(.colorTextDark)

            Text(KanitMetin.t("kanit.subtitle"))
                .font(KanitTip.inter(12, weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, normalizeHeight(6))
    }

    // MARK: - Raf kartı

    private func rafKarti(_ raf: KanitRafDurumu) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: raf.raf.glif)
                    .font(KanitTip.simge(12, weight: .bold, olcek: dinamikTip))
                    .foregroundStyle(.colorTextMutedDark2)

                Text(KanitMetin.t(raf.raf.adKey))
                    .font(KanitTip.mono(11, weight: .black, olcek: dinamikTip))
                    .tracking(2.2)
                    .foregroundStyle(.colorTextDark)

                Spacer(minLength: 0)

                sayacMetni(raf)
            }

            Text(KanitMetin.t(raf.raf.kuralKey))
                .font(KanitTip.inter(12, weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)

            // KANAL SATIRI — bu raf NASIL kazanılır, adıyla. Kanalsız raf
            // ölü raftır; nöbet Y1 bu satırın çizildiğini ölçer.
            Text(KanitMetin.t(raf.raf.kanalKey))
                .font(KanitTip.mono(8, weight: .bold, olcek: dinamikTip))
                .tracking(1.2)
                .foregroundStyle(Color.brandCyan.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                ForEach(raf.karolar) { karo in
                    karoGorunumu(karo)
                }
            }

            if raf.elde > 0 {
                eldeSeridi(raf.elde)
            }
        }
        .padding(normalizeWidth(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(Color.colorSurfaceDark2)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .stroke(Color.colorTextMutedDark2.opacity(0.16), lineWidth: 1)
                )
        )
    }

    /// n/N SAYACI — NÖTRDÜR: bir sayıdır, kanıt rozeti değil. Sıfırda ZERO
    /// LAW: "0 / 3" yerine hedef ("TO 3"). Mühür rafı kaydı henüz
    /// okumadıysa ya da okuyamadıysa SAYI BASMAZ — "0" bir cevap değil,
    /// bir yokluk iddiasıdır ve yokluk iddiası pahalıdır.
    private func sayacMetni(_ raf: KanitRafDurumu) -> some View {
        Text(sayacDegeri(raf))
            .font(KanitTip.mono(9, weight: .bold, olcek: dinamikTip))
            .tracking(1.0)
            .foregroundStyle(.colorTextMutedDark2)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    /// Sayacın METNİ — görünümden ayrı, çünkü bir `@ViewBuilder` gövdesinde
    /// `if/else` dalları ATAMA yapamaz (ilk yazım tam bunu yapıyordu ve
    /// `swiftc -parse` geçtiği hâlde derleme düşüyordu: "type '()' cannot
    /// conform to 'View'" — 2026-09-10 sim derlemesinde yakalandı. Parse
    /// geçen kod derlenen kod değildir; kanıt derlemedir).
    private func sayacDegeri(_ raf: KanitRafDurumu) -> String {
        if raf.raf == .muhur, statsVM.statistics == nil {
            return statsVM.isLoading
                ? KanitMetin.t("kanit.record.reading")
                : KanitMetin.t("kanit.record.silent")
        }
        if raf.kazanilan == 0 {
            return ZeroLaw.toTarget(raf.toplam)
        }
        return KanitMetin.tf("kanit.count", raf.kazanilan, raf.toplam)
    }

    // MARK: - Karo — üç hâl

    @ViewBuilder
    private func karoGorunumu(_ karo: KanitKarosu) -> some View {
        switch karo.durum {
        case .kazanildi: acikKaro(karo)
        case .elde:      eldeKaro(karo)
        case .kilitli:   kilitliKaro(karo)
        }
    }

    /// KAZANILMIŞ KARO — altın çip + altın zemin. Bakılır, dokunulmaz.
    private func acikKaro(_ karo: KanitKarosu) -> some View {
        VStack(spacing: normalizeHeight(6)) {
            karoGorseli(karo, acik: true)
            karoAdMetni(karo)
            Text(altSatir(karo))
                .font(KanitTip.mono(8, weight: .semibold, olcek: dinamikTip))
                .foregroundStyle(.colorTextDark.opacity(0.62))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
            kanitCipi
        }
        .padding(.horizontal, normalizeWidth(6))
        .padding(.vertical, normalizeHeight(10))
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(acikZemin)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(KanitMetin.tf("kanit.a11y.earned", karoAdi(karo)))
    }

    /// ELDE KARO — çerçeve açık, kanıt YOK. Ne çip, ne cümle, ne gri
    /// "mühürsüz" rozeti: satın alınan aşağılanmaz, sessizdir. Nötr zemin.
    private func eldeKaro(_ karo: KanitKarosu) -> some View {
        VStack(spacing: normalizeHeight(6)) {
            karoGorseli(karo, acik: true)
            karoAdMetni(karo)
            Text(altSatir(karo))
                .font(KanitTip.mono(8, weight: .semibold, olcek: dinamikTip))
                .foregroundStyle(Color.brandMuted)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, normalizeWidth(6))
        .padding(.vertical, normalizeHeight(10))
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.colorSurfaceDark2.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .stroke(Color.brandMuted.opacity(0.25), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(KanitMetin.tf("kanit.a11y.held", karoAdi(karo)))
    }

    /// KİLİTLİ KARO — SİLİNMEZ. Kesik çizgi + NOT YET + ŞART + KAPI.
    /// Karonun kendisi düğmedir (≥44pt), VoiceOver'a DÜĞME der ve kapının
    /// nereye açıldığını ipucuyla söyler. Altın YOK: hedef ışığı bile nötr —
    /// kanıt olmayan yerde kanıt rengi olmaz.
    private func kilitliKaro(_ karo: KanitKarosu) -> some View {
        Button {
            hapticFeedback()
            kapiyiAc(karo.raf)
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                karoGorseli(karo, acik: false)
                karoAdMetni(karo)
                // `verbatim:` — bu bir VERİDİR, çevrilecek nesir değil: ZeroLaw
                // sözlüğü depo-geneli EN kanon (`ZeroLaw.notYet` = "NOT YET",
                // QuestStrip · CharacterHero ile aynı damga). strings_doctor
                // C14 "çevrilmeyen model metni" sayacına düşmez, karar kodda.
                Text(verbatim: ZeroLaw.notYet)
                    .font(KanitTip.mono(7, weight: .black, olcek: dinamikTip))
                    .tracking(1.0)
                    .foregroundStyle(.colorTextMutedDark2)
                Text(sart(karo))
                    .font(KanitTip.mono(8, weight: .semibold, olcek: dinamikTip))
                    .foregroundStyle(.colorTextDark.opacity(0.55))
                    .lineLimit(3)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "arrow.up.right")
                    .font(KanitTip.simge(8, weight: .bold, olcek: dinamikTip))
                    .foregroundStyle(Color.brandCyan.opacity(0.8))
            }
            .padding(.horizontal, normalizeWidth(6))
            .padding(.vertical, normalizeHeight(10))
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: normalize(8))
                    .stroke(
                        Color.colorTextMutedDark2.opacity(0.35),
                        style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(KanitMetin.tf("kanit.a11y.locked", karoAdi(karo), sart(karo)))
        .accessibilityHint(KanitMetin.t(karo.raf.kapiIpucuKey))
    }

    // MARK: - Altın YALNIZ burada doğar

    /// KANIT ÇİPİ — kazanılmış karonun tek rozeti. brandGold meşru.
    private var kanitCipi: some View {
        Text(KanitMetin.t("kanit.state.earned"))
            .font(KanitTip.mono(7, weight: .black, olcek: dinamikTip))
            .tracking(1.0)
            .foregroundStyle(Color.brandGold)
            .padding(.horizontal, normalizeWidth(6))
            .padding(.vertical, normalizeHeight(2))
            .background(Capsule().stroke(Color.brandGold.opacity(0.7), lineWidth: 1))
    }

    /// KAZANILMIŞ KARONUN ZEMİNİ — statik, tek katman; kare başına sıfır iş.
    private var acikZemin: some View {
        RoundedRectangle(cornerRadius: normalize(8))
            .fill(Color.brandGold.opacity(0.07))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(8))
                    .stroke(Color.brandGold.opacity(0.35), lineWidth: 1)
            )
    }

    // MARK: - Nötr şerit (ELDE — sahip olunan ama KAZANILMAMIŞ)

    /// SAHİP OLMAK ≠ KAZANMAK. Kardeş rafın (`SicilNotrOzet`) grameri; kendi
    /// tablosunda (kardeş hat aynı dakikalarda kendi tablosunu yeniden
    /// yazıyor — ölçüldü, bağ kurulmadı). Altın YOK.
    private func eldeSeridi(_ adet: Int) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "square.stack")
                .font(KanitTip.simge(11, weight: .semibold, olcek: dinamikTip))
                .foregroundStyle(Color.brandMuted)
            Text(KanitMetin.tf("kanit.held.count", adet))
                .font(KanitTip.mono(10, weight: .bold, olcek: dinamikTip))
                .foregroundStyle(Color.brandMuted)
            Text(KanitMetin.t("kanit.held.rule"))
                .font(KanitTip.inter(11, weight: .regular))
                .foregroundStyle(Color.brandMuted.opacity(0.75))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    // MARK: - Karo parçaları

    /// Karonun görseli: çerçeve (tier dili) · plaka (sıra) · zemin (hat).
    /// Kilitliyken aynı görsel SÖNÜK durur — silüet, sahte kıtlık değil.
    @ViewBuilder
    private func karoGorseli(_ karo: KanitKarosu, acik: Bool) -> some View {
        switch karo.govde {
        case let .forge(tier, _, itemCode, imageUrl):
            if acik, let itemCode {
                // Çerçeve = deponun kendi tier dili; yeni görsel icat edilmedi.
                TierFrameView(tier: tier, size: .small, motif: TierFrameMotif.forItemCode(itemCode)) {
                    ItemIcon(itemCode: itemCode, imageUrl: imageUrl, tier: tier)
                }
            } else {
                TierFrameView(tier: tier, size: .small) {
                    Image(systemName: "circle.dashed")
                        .font(KanitTip.simge(16, weight: .semibold, olcek: dinamikTip))
                        .foregroundStyle(.colorTextMutedDark2)
                }
                .opacity(0.45)
            }

        case let .muhur(_, enIyiSira, _, _):
            ZStack {
                RoundedRectangle(cornerRadius: normalize(8))
                    .fill(Color.colorSurfaceDark2)
                    .frame(width: normalize(40), height: normalize(40))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .stroke(Color.colorTextMutedDark2.opacity(acik ? 0.5 : 0.25), lineWidth: 1)
                    )
                if let enIyiSira {
                    Text("#\(enIyiSira)")
                        .font(KanitTip.mono(12, weight: .black, olcek: dinamikTip))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                } else {
                    Image(systemName: "seal")
                        .font(KanitTip.simge(16, weight: .semibold, olcek: dinamikTip))
                        .foregroundStyle(.colorTextMutedDark2)
                }
            }

        case let .yaldiz(set, heroCode, _, _):
            ItemIcon(itemCode: heroCode, imageUrl: nil, size: normalize(40), gilded: acik)
                .opacity(acik ? 1 : 0.25)
                .padding(normalize(4))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(set.accent.opacity(acik ? 0.18 : 0.06))
                )
        }
    }

    private func karoAdMetni(_ karo: KanitKarosu) -> some View {
        Text(karoAdi(karo))
            .font(KanitTip.mono(8, weight: .black, olcek: dinamikTip))
            .tracking(1.0)
            .foregroundStyle(.colorTextDark)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    /// Karonun ADI. Tier adları ve hat adları [K] (deponun kanon sözlüğü);
    /// dönem adı çevrilir (`stats.period.*`).
    private func karoAdi(_ karo: KanitKarosu) -> String {
        switch karo.govde {
        case let .forge(_, esik, _, _):
            // i18n:[K] 2026-09-10 — tier adı deponun kanon sözlüğünden (TierDisplayInfo), çevrilmez.
            return TierDisplayInfo.from(internalLevel: esik).prefix.uppercased()
        case let .muhur(periodType, _, _, _):
            return donemAdi(periodType)
        case let .yaldiz(set, _, _, _):
            // i18n:[K] 2026-09-10 — hat adı (BUSHIDO · TEMPEST · TETSU) kanon, codexRow ile aynı.
            return set.rawValue.uppercased()
        }
    }

    /// AÇIK / ELDE karonun alt satırı — sunucu gerçeği, olduğu gibi.
    private func altSatir(_ karo: KanitKarosu) -> String {
        switch karo.govde {
        case let .forge(_, esik, _, _):
            return KanitMetin.tf("kanit.forge.rung", esik)
        case let .muhur(_, enIyiSira, sonMuhur, _):
            var parcalar: [String] = []
            if let enIyiSira { parcalar.append(KanitMetin.tf("kanit.seal.best", enIyiSira)) }
            if let sonMuhur { parcalar.append(AppLocale.t("stats.sealed.at", sonMuhur)) }
            return parcalar.joined(separator: "\n")
        case let .yaldiz(_, _, zincir, _):
            return KanitMetin.tf("kanit.gilt.chains", zincir)
        }
    }

    /// KİLİTLİ karonun ŞARTI — sayı koddan gelir (`%d`), metne gömülmez.
    private func sart(_ karo: KanitKarosu) -> String {
        switch karo.govde {
        case let .forge(tier, esik, _, _):
            var metin = KanitMetin.tf("kanit.cond.forge", esik)
            // Yalnız Paragon +0 için %100 yolu KOD-KANITLI (calcBaseChance
            // level<10 → 100). Öteki basamaklar için garanti YAZILMAZ.
            if tier == .paragon {
                metin += "\n" + KanitMetin.t("kanit.cond.forge.paragon")
            }
            return metin
        case let .muhur(_, _, _, bekliyor):
            // Dönem kapandı ama defter yazmadı: tarih UYDURULMAZ, "bekliyor".
            return bekliyor
                ? AppLocale.t("stats.sealed.pending")
                : KanitMetin.t("kanit.cond.seal")
        case let .yaldiz(_, _, zincir, sahiplenilen):
            if sahiplenilen == 0 {
                return KanitMetin.t("kanit.cond.gilt.noPiece")
            }
            return KanitMetin.tf("kanit.cond.gilt", zincir, IdentityAppearanceSlot.ustaEsik)
        }
    }

    /// Dönem adı — `SealedRankEntry.periodLabel` ile AYNI üç anahtar.
    private func donemAdi(_ periodType: String) -> String {
        switch periodType {
        case "DAILY":   return AppLocale.t("stats.period.daily")
        case "WEEKLY":  return AppLocale.t("stats.period.weekly")
        case "MONTHLY": return AppLocale.t("stats.period.monthly")
        default:        return periodType
        }
    }

    // MARK: - Kapı

    /// Kilitli karonun kapısı. Rota haritası TEK YERDE.
    private func kapiyiAc(_ raf: KanitRafi) {
        switch raf {
        case .yaldiz: router.pushLFAPlay()
        case .muhur:  router.pushLeaderBoard(context: .lfa)
        case .forge:  router.pushQuantumForge()
        }
    }
}

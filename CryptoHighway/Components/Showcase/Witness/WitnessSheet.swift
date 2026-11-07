//
//  WitnessSheet.swift
//  CryptoHighway
//
//  THE WITNESS — başkasının vitrini (F21.6 · yeni sistem, 2026-09-10).
//  "Vitrini değerli yapan şey bedeli değil SEYİRCİSİDİR."
//
//  İçerik paketi: ContentPacks/vitrin-seyirci-content-pack.md
//  Tek gerçek kaynak (iOS aynası): ContentPacks/vitrin-seyirci/vitrin-seyirci-icerik.json
//  Sunucu kaynağı: CryptoHighwayServer src/features/showcase/seyirci/seyirci.icerik.ts
//  Nöbet: tools/numbers/vitrin_seyirci_guard.py (Y1–Y13)
//
//  ═══ NEREYE DÜŞER · KAÇ DOKUNUŞ ═════════════════════════════════════════
//  · Sıralama satırı (`LeaderBoardListView` → `RankUserScore`) → 1 dokunuş.
//  · Arkadaş satırı (`Friends` → `FriendsDetailItem` avatar+ad alanı) → 1 dokunuş.
//  İki yüzey TEK uçtan (`GET /showcases/:username`) ve TEK yapraktan beslenir:
//  iki farklı okuma ucu iki farklı gerçek anlatır (ikiz ekran).
//  · Kendi profilin: `IdentityShowcaseCard` DOKUNULMADI (başka hat).
//  ⚠ LFA tap zone'a HİÇBİR ŞEY eklenmedi. Bu yaprak LFA'nın ETRAFINDA durur.
//
//  ═══ HAREKET — PARK-OLCUM (efekt EKLENMEDİ, sebebi ÖLÇÜLDÜ) ═════════════
//  Taban: `karne/perf-taban-2026-08-22/OLCUM.md` (BUILD 360, 2026-09-10) —
//  ölçülen 6 okumanın 6'sı KIRMIZI (min fps 102-113 · hitch 36-83 ms/s;
//  kapı ≥110 VE ≤5). Taban kırmızıyken görsel maliyet EKLENMEZ: "muhtemelen
//  ucuz" bu deponun yasak listesindedir. Bu yüzden:
//    · Yaprağın tek hareketi SİSTEMİN kendi sunum geçişidir (ek maliyet 0).
//    · İçeride animasyon çağrısı YOK. Zemin DÜZ (`bgDeepEnd`) — blur/material yok.
//    · Reduce Motion: sistem geçişini iOS kendisi kısaltır; içerik zaten
//      hareketsiz ve TAM (boşluk değil — dürüst statik hâl).
//    · Yaşam döngüsü: ambient yok → durdurulacak şey yok; yaprak kapanınca
//      `WitnessViewModel` ile birlikte serbest kalır.
//    · Kutlama YOK, ses YOK: izleyiciye açılmak bir KAZANIM ANI değil bir
//      DURUM'dur; sıralama ödülü zaten kendi host'unda kutlanır.
//  Taban yeşile dönünce açılacak hâl (ölçümle, önce/sonra):
//      relic'lerin kademeli varışı — RDL `reveal` (0.22 s) + `staggerDelay(i)`
//      (≤6×35 ms), yalnız opaklık + 6pt offset; Reduce Motion'da tek çapraz-geçiş.
//  Nöbet bu parkı MEKANİK okur (Y8): tabanı `plan_hijyen_guard.taban_olcumu_ayristir`
//  ile çözer; kırmızıyken bu klasörde animasyon çağrısı = KIRMIZI.
//
//  ═══ KAZANILAN ≠ SATIN ALINAN — TON SUNUCUDAN ══════════════════════════
//  `SeyirciTonu.renk` bu klasördeki TEK altın bağlamasıdır. İstemci
//  "kazanıldı mı" diye sormaz; sunucunun `tone` kelimesini boyar. Tanınmayan
//  ton NÖTR'e düşer (fail-closed). Satın alınmış parça: mühür YOK, gri
//  rozet YOK — sessizlik nötrlüğün tek dürüst biçimidir.
//  Unvan kapsülü kanonik `UnvanMuhruKapsulu` (kazanılmış altın / nötr).
//
//  ═══ ERİŞİLEBİLİRLİK ═══════════════════════════════════════════════════
//  · Satır jesti her iki yüzeyde `Button` (VoiceOver "düğme" der) + ipucu.
//  · Kapat düğmesi 44×44 pt (mutlak; normalize edilmez — HIG tabanı).
//  · Mühür rengi TEK sinyal değildir: mühür metni her zaman yazılır ve
//    kabartma etiketine girer (renk körlüğünde kanıt kaybolmaz).
//  · Punto Dynamic Type ile büyür — TEK kapı `WitnessTip` (sabit punto YOK).
//
import SwiftUI

/// Ton haritası — TEK YER. Altın YALNIZ sunucu "brandGold" dediğinde; başka
/// her kelime `brandMuted`. Bilinmeyen bir tonu altına çevirmek kanıt uydurmaktır.
enum SeyirciTonu {
    static func renk(_ ton: String) -> Color {
        ton == "brandGold" ? Color.brandGold : Color.brandMuted
    }
}

struct WitnessSheet: View {
    let username: String

    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    @Environment(\.dismiss) private var dismiss
    /// Dynamic Type — okunur ki ayar değişince gövde yeniden çizilsin.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @StateObject private var vm = WitnessViewModel()

    var body: some View {
        ZStack {
            // Düz zemin — blur/material YOK (taban kırmızı, PARK-OLCUM).
            (TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlZemin).ignoresSafeArea()

            VStack(spacing: 0) {
                ustBar

                if let zarf = vm.zarf {
                    ScrollView(showsIndicators: false) {
                        govde(zarf)
                    }
                } else if vm.errorMessage != nil {
                    EmptyListView(
                        title: AppLocale.t("witness.error.title"),
                        subtitle: AppLocale.t("witness.error.body"),
                        isError: true,
                        retry: { vm.oku(username: username) }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // TEK YÜKLEME DİLİ: tam sayfa bekleme markanın imza
                    // perdesiyle çizilir, sistem çarkıyla değil.
                    ReaderLoadingView(note: AppLocale.t("loading.witness"))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .onAppear {
            if vm.zarf == nil { vm.oku(username: username) }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.medium, .large])
    }

    // MARK: - Üst bar

    private var ustBar: some View {
        HStack(spacing: normalizeWidth(8)) {
            Avatar(imageName: vm.zarf?.player.avatarUrl ?? "", frame: normalizeWidth(40))
            VStack(alignment: .leading, spacing: 0) {
                Text(gorunenAd)
                    .font(WitnessTip.inter(14, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .lineLimit(1)
                if gorunenAd.caseInsensitiveCompare(username) != .orderedSame {
                    Text(verbatim: "@\(username)")
                        .font(WitnessTip.inter(11))
                        .foregroundStyle(Color.rdlSoluk)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Button {
                hapticFeedback()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(WitnessTip.simge(13, weight: .bold, olcek: dinamikTip))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))
                    // 44×44 pt MUTLAK — HIG tabanı; küçük ekranda normalize ile altına inmez.
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("witness.a11y.close"))
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(12))
        .padding(.bottom, normalizeHeight(6))
    }

    private var gorunenAd: String {
        if let ad = vm.zarf?.player.name, !ad.isEmpty { return ad }
        return username
    }

    // MARK: - Gövde

    @ViewBuilder
    private func govde(_ zarf: WitnessEnvelope) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if zarf.witnessed || zarf.viewerIsOwner {
                baslik(zarf)

                if zarf.relics.isEmpty {
                    relicsEmptyState
                } else {
                    relicRafi(zarf)
                }

                if !zarf.lines.isEmpty {
                    hatlar(zarf)
                }

                if zarf.viewerIsOwner && !zarf.witnessed {
                    // Sahip KAPALI vitrinine bakıyor: bugün bir ayna. Kapı, kanalın
                    // kendisidir — sırada durmak. Satın alınacak bir şey yok.
                    kapi(AppLocale.t("witness.cta.stand"), glif: "scope") {
                        dismiss()
                        router.pushLFA()
                    }
                }
            } else {
                unwitnessedEmptyState
            }

            mantra(zarf)
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(6))
        .padding(.bottom, normalizeHeight(24))
    }

    /// Başlık: sunucunun eyebrow'u + (açıksa) duruş satırı + durum cümlesi.
    private func baslik(_ zarf: WitnessEnvelope) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(WitnessMetin.sec(zarf.copy.heading))
                .font(WitnessTip.mono(11, weight: .black, olcek: dinamikTip))
                .tracking(1.5)
                .foregroundStyle(Color.rdlMetin.opacity(0.85))

            if let s = zarf.standing {
                // Duruş bir KONUM cümlesidir (kendi-satırın dili), rozet değil:
                // nötr mürekkep + cyan glif. Altın yalnız sunucunun tonuyla yanar.
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "location.circle")
                        .font(WitnessTip.simge(11, weight: .bold, olcek: dinamikTip))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                    Text(String(format: AppLocale.t("witness.standing.line"), s.rank, donemAdi(s.periodType)))
                        .font(WitnessTip.mono(10, weight: .black, olcek: dinamikTip))
                        .tracking(1)
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))
                }
            }

            Text(WitnessMetin.sec(zarf.copy.body))
                .font(WitnessTip.inter(12, weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func donemAdi(_ periodType: String) -> String {
        switch periodType {
        case "DAILY": return AppLocale.t("witness.period.daily")
        case "WEEKLY": return AppLocale.t("witness.period.weekly")
        case "MONTHLY": return AppLocale.t("witness.period.monthly")
        default: return periodType
        }
    }

    // MARK: - Relic rafı

    private func relicRafi(_ zarf: WitnessEnvelope) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            eyebrow("CARRIED")

            HStack(alignment: .top, spacing: normalizeWidth(12)) {
                ForEach(Array(zarf.relics.enumerated()), id: \.offset) { _, relic in
                    WitnessRelicTile(relic: relic)
                }
                Spacer(minLength: 0)
            }

            Text(WitnessMetin.sec(zarf.copy.legend))
                .font(WitnessTip.inter(10, weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Hatlar (unvanlar)

    private func hatlar(_ zarf: WitnessEnvelope) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            eyebrow("LINES")
            HStack(spacing: normalizeWidth(6)) {
                ForEach(Array(zarf.lines.enumerated()), id: \.offset) { _, hat in
                    // Kanonik kapsül: kazanılmış altın / satın alınmış nötr. Hüküm sunucunun.
                    UnvanMuhruKapsulu(unvan: hat.title, kazanilmis: hat.earned)
                }
            }
        }
    }

    /// Mono eyebrow — EN kanonik doktrin şeridi (RANK · USERNAME · SCORE
    /// kardeşleri gibi `verbatim:`); çevrilmez.
    private func eyebrow(_ metin: String) -> some View {
        Text(verbatim: metin)
            .font(WitnessTip.mono(9, weight: .black, olcek: dinamikTip))
            .tracking(1.5)
            .foregroundStyle(Color.rdlSolukIkincil)
    }

    // MARK: - Mantra (damga — EN kalır, çevrilmez)

    private func mantra(_ zarf: WitnessEnvelope) -> some View {
        Text(verbatim: zarf.copy.mantra.en)
            .font(WitnessTip.mono(10, weight: .medium, olcek: dinamikTip))
            .italic()
            .foregroundStyle(Color.rdlSolukIkincil)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, normalizeHeight(4))
    }

    // MARK: - Kapı düğmesi (tek kalıp — kapılar ayrışmasın)

    /// Her kapı aynı kalıptan çıkar: cyan kapsül · ≥44pt · `Button` (VoiceOver
    /// "düğme" der). Bu yaprakta üç kapı vardır ve ÜÇÜ DE KAZANIMA götürür
    /// (LFA'ya · vitrini dizmeye); satın almaya götüren kapı YOKTUR.
    private func kapi(_ baslik: String, glif: String, action: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback()
            action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: glif)
                    .font(WitnessTip.simge(11, weight: .semibold, olcek: dinamikTip))
                Text(baslik)
                    .font(WitnessTip.inter(11, weight: .black))
                    .skHarfAraligi(1)
                    .skTekSatir()
            }
            .foregroundStyle(Color.rdlVurguUstu)
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .frame(minHeight: 44)
            .background(Capsule().fill(Color.brandCyan))
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Boş durumlar (altın standart: glif · başlık · sebep · kapı)

    /// Vitrin AÇIK ama relic YOK — "boşluk" bir hâl değildir. Sebep sunucunun
    /// cümlesi ("ne taşıyorsan onu okurlar"); kapı izleyeni KENDİ vitrinini
    /// dizmeye götürür. Satın alınacak bir şey yok.
    private var relicsEmptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "square.dashed")
                .font(WitnessTip.simge(28, weight: .light, olcek: dinamikTip))
                .foregroundStyle(Color.rdlSolukIkincil)

            eyebrow("CARRIED")

            if let zarf = vm.zarf {
                Text(WitnessMetin.sec(zarf.copy.legend))
                    .font(WitnessTip.inter(11, weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            kapi(AppLocale.t("witness.cta.arrange"), glif: "square.grid.3x1.below.line.grid.1x2") {
                dismiss()
                router.pushShowcaseManagement()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(12))
    }

    /// Vitrin GÖRÜLMEMİŞ ve izleyen yabancı — "gizlenmiş" değil, HENÜZ
    /// AÇILMAMIŞ. Kural AÇIKÇA yazılır (sunucu cümlesi), geri sayım YOK,
    /// "satın al" YOK, kilit ikonu YOK (kilit "ödersen açılır" der). Kapı,
    /// izleyenin KENDİ yolunu gösterir: tahtada durmak.
    private var unwitnessedEmptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "eye.slash")
                .font(WitnessTip.simge(28, weight: .light, olcek: dinamikTip))
                .foregroundStyle(Color.rdlSolukIkincil)

            if let zarf = vm.zarf {
                Text(WitnessMetin.sec(zarf.copy.heading))
                    .font(WitnessTip.mono(11, weight: .black, olcek: dinamikTip))
                    .tracking(1.5)
                    .foregroundStyle(Color.rdlMetin.opacity(0.85))

                Text(WitnessMetin.sec(zarf.copy.body))
                    .font(WitnessTip.inter(11, weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            kapi(AppLocale.t("witness.cta.stand"), glif: "scope") {
                dismiss()
                router.pushLFA()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(12))
    }
}

// MARK: - Relic karesi

/// Tek relic karesi — çerçeve `TierFrameView` (forge merdiveni), ikon `ItemIcon`
/// (yaldız yıldızı kanon), ad rengi = sunucu tonu, mühür kapsülü YALNIZ
/// kazanılmışta (nil ise HİÇBİR ŞEY çizilmez — gri rozet de bir rozettir).
struct WitnessRelicTile: View {
    let relic: WitnessRelic

    @Environment(\.dynamicTypeSize) private var dinamikTip

    private var tier: ItemTier { TierDisplayInfo.from(internalLevel: relic.level).tier }
    private var ton: Color { SeyirciTonu.renk(relic.tone) }

    var body: some View {
        VStack(spacing: normalizeHeight(4)) {
            TierFrameView(tier: tier, size: .large, motif: nil) {
                ItemIcon(itemCode: nil, imageUrl: relic.imageUrl, tier: tier, gilded: relic.gild != nil)
            }

            Text(formatItemName(relic.name, level: relic.level))
                .font(WitnessTip.mono(9, weight: .bold, olcek: dinamikTip))
                .foregroundStyle(ton)
                .lineLimit(2)
                .multilineTextAlignment(.center)

            if let seal = relic.seal {
                Text(WitnessMetin.sec(en: seal.en, tr: seal.tr))
                    .font(WitnessTip.mono(7, weight: .black, olcek: dinamikTip))
                    .skHarfAraligi(0.5)
                    .foregroundStyle(Color.inkOnAccent)
                    .padding(.horizontal, normalizeWidth(4))
                    .padding(.vertical, 2)
                    .background(Capsule().fill(ton))
                    .skTekSatir()
            }

            if let gild = relic.gild {
                Text(WitnessMetin.sec(en: gild.en, tr: gild.tr))
                    .font(WitnessTip.mono(7, weight: .bold, olcek: dinamikTip))
                    .tracking(0.5)
                    .foregroundStyle(SeyirciTonu.renk(gild.tone))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(width: normalizeWidth(92))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sesliEtiket)
    }

    /// Sesli hâl — renk tek sinyal değildir: mühür ve yaldız KELİMEYLE okunur.
    private var sesliEtiket: String {
        var parcalar = [formatItemName(relic.name, level: relic.level)]
        if let seal = relic.seal { parcalar.append(WitnessMetin.sec(en: seal.en, tr: seal.tr)) }
        if let gild = relic.gild { parcalar.append(WitnessMetin.sec(en: gild.en, tr: gild.tr)) }
        return parcalar.joined(separator: ", ")
    }
}

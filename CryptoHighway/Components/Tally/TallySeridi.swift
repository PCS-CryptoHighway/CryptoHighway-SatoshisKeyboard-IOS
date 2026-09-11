//
//  TallySeridi.swift
//  CryptoHighway
//
//  THE TALLY — ÇETELE ŞERİDİ, yüzeyin kendisi (2026-09-10 · indeks 21.6)
//
//  ═══ NEREDE DURACAK ═══════════════════════════════════════════════════════
//  AchievementsView → heroSection ile categoryFilters ARASI. Başarım ekranı
//  22 sayacın evidir; çetele o sayaçların ilk kez bir kasaya bağlandığı
//  yerdir. Kökten 2 dokunuş (Side Navigator → ACHIEVEMENTS ya da Profil →
//  Başarımlar); nişan çekimi 3. dokunuş.
//
//  ═══ ÜÇ HÂL, TEK ROZET ════════════════════════════════════════════════════
//  Sekiz düğümün SEKİZİ DE çizilir — kilitli düğüm silinmez, eşiğini taşır.
//    · KİLİTLİ   → nötr işaret + "AT %d" (sayı koddan).
//    · BEKLİYOR  → altın halka + WAITING + DRAW THE SIGIL düğmesi (≥44pt,
//                  native Button ⇒ VoiceOver'a DÜĞME). Tek meşru rozet budur:
//                  kazanılmış hak, süreli baskı değil; hiçbir zaman kapanmaz.
//    · ÇEKİLDİ   → altın dolu işaret + DRAWN; nişan dolap satırında.
//  `Color.brandGold` bu dosyada YALNIZ `dugumIsareti` (ulaşılmış dal),
//  `bekleyenKarti` ve `dolapKarosu` içinde doğar; `kilitliEtiket` ve
//  `kaynakBlogu` gövdelerinde altın ailesinden hiçbir token yok (nöbet Y2).
//
//  ═══ HAREKET — ÖLÇÜM BORCU ════════════════════════════════════════════════
//  Bu dosyada SIFIR animasyon vardır ve bu bir karar: taban var ve KIRMIZI
//  (karne/perf-taban-2026-08-22/OLCUM.md — build 360, min 107 fps, hitch
//  14,5 ms/s; park efektleri BLOK B'ye bağlı). Tasarlanan iki tek atış
//  (düğüm dolusu opaklık · nişanın dolaba varışı, `RDLMotion.reveal` sınıfı)
//  sözleşmede yazılı (`toplama-hatti-icerik.json` → hareket) ve cihaz
//  önce/sonra örneğiyle iner. Reduce Motion hâli = bugünkü sevk hâli (snap).
//  `ÖLÇÜM BORCU` literali dururken bu dosyaya giren her animasyon sembolü
//  nöbet Y7'de kırmızı yanar.
//
//  ═══ KUTLAMA GRAMERİ ══════════════════════════════════════════════════════
//  Çekim töreni ÜRETİLMEDİ; `kutlamaYuku(_:)` çekirdeğin kartını
//  `AchievementUnlockPayload`a çevirir ve montaj yeri sunucu onayından SONRA
//  `.achievementUnlocked` ile KANONİK host'a gönderir (PnLCelebration DNA'sı;
//  8. düğüm `isMilestone`). İzole ses YOK.
//
//  ═══ LFA'YA SIFIR TEMAS ═══════════════════════════════════════════════════
//  Tap zone'a jest EKLENMEDİ. Bu dosya LFA okumaz, combo/drop/tier hesabı
//  yapmaz; yalnız sunucunun defterini (`TallyDefteri`) çizer.
//
import SwiftUI

// ⚠️ MÜHÜRLÜ — ULAŞILAMAZ YÜZEY (2026-09-10, kasa sunucuda YOK)
// MÜHÜR 2026-09-10 — `TallySeridi` kendi klasörü dışında HİÇBİR yerden
// çağrılmıyor (dış=0) ve çağrılMAMALI: kasa (`src/features/tally/`, GET /tally,
// POST /tally/draw) sunucuda henüz yok. Defter inmeden monte edilen şerit
// oyuncuyu ulaştığı düğümde HİÇBİR ŞEYE vardırır — ölü varış. SİLİNMEZ
// ([[feedback_transform_dont_delete]]). AÇILIŞ: kasa iner → AchievementsView
// bağlar → `toplama-hatti-icerik.json` durum CANLI, yuzey dolu → yuzeyler.json
// halka gerçek halkasına döner. Nöbet Y4 üçünü birden ölçer; biri geri
// kalırsa kırmızı.

struct TallySeridi: View {
    // Ölçekli tipografi ORTAM OKUMASI ister: `monoOlcekli`/`interOlcekli`
    // `UIFontMetrics`i gövde çizilirken sorar; ortam okunmazsa SwiftUI
    // ayar değişince gövdeyi yeniden çizmez ve punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    /// Sunucu defteri — `nil` = okunamadı (sayı uydurulmaz, sıfır basılmaz).
    let defter: TallyDefteri?
    /// Okuma sürüyor mu — `defter == nil` iken hangi cümlenin basılacağı.
    let okunuyor: Bool
    /// Çekim NİYETİ. Montaj yeri POST /tally/draw'ı çağırır; onay gelince
    /// `kutlamaYuku(_:)` ile töreni host'a verir. Şerit kendisi yazmaz.
    let cekmeIstegi: (TallyDugumu) -> Void

    private var vurus: Int { defter?.strokes ?? 0 }
    private var cekilenler: Set<Int> { defter.map(TallyDogrulama.cekilenler) ?? [] }
    private var bekleyenler: [TallyDugumu] { TallyHatti.bekleyenler(vurus: vurus, cekilenler: cekilenler) }
    private var sonrakiDugum: TallyDugumu? { TallyHatti.sonraki(vurus: vurus) }
    private var kirilimTutarli: Bool { defter.map(TallyDogrulama.tutarliMi) ?? false }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            baslikBlogu
            if defter == nil {
                kayitDurumu
            } else {
                hatBlogu
                if !kirilimTutarli { toplamNotu }
                bekleyenBlogu
            }
            kaynakBlogu
            dolapBlogu
            mantraSatiri
        }
        .padding(normalize(14))
        .cardStyle()
    }

    // MARK: - Başlık

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(TallyMetin.t("tally.title"))
                .font(.monoOlcekli(normalize(11), relativeTo: .caption, weight: .black))
                .tracking(2.2)
                .foregroundStyle(.colorTextDark)

            Text(TallyMetin.t("tally.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Kayıt durumu (defter yok)

    /// Sunucu okunamadıysa sayı UYDURULMAZ: "okunuyor" ya da "cevap vermedi".
    private var kayitDurumu: some View {
        Text(TallyMetin.t(okunuyor ? "tally.record.reading" : "tally.record.silent"))
            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
            .tracking(1.4)
            .foregroundStyle(.colorTextMutedDark2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Satırlar toplamı tutmadı — yalnız toplam gösterildi, sebebi yazılı.
    private var toplamNotu: some View {
        Text(TallyMetin.t("tally.record.total"))
            .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
            .foregroundStyle(.colorTextMutedDark2)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Hat (sekiz düğüm) — TEK erişilebilirlik öğesi

    private var hatBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(TallyMetin.tf("tally.count", vurus))
                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                    .tracking(1.6)
                    .foregroundStyle(.colorTextDark)
                Spacer(minLength: 0)
                Text(sonrakiMetni)
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.trailing)
            }

            HStack(alignment: .top, spacing: normalizeWidth(4)) {
                ForEach(TallyHatti.dugumler) { dugum in
                    dugumIsareti(dugum)
                        .frame(maxWidth: .infinity)
                }
            }

            Text(TallyMetin.tf("tally.knot", TallyHatti.ulasilan(vurus: vurus), TallyHatti.sayi))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                .tracking(1.2)
                .foregroundStyle(.colorTextMutedDark2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sesliCumle)
    }

    /// Tavan görünür; sayım tavanı geçince de yazar.
    private var sonrakiMetni: String {
        if let sonraki = sonrakiDugum {
            return TallyMetin.tf("tally.next", sonraki.esik)
        }
        return TallyMetin.tf("tally.ceiling", TallyHatti.sonEsik)
    }

    /// VoiceOver cümlesi — kanal cümlesi BURADA DA geçer (gören oyuncuya
    /// `kaynakBlogu` çizer; ikisi ayrı ayrı ölçülür, set-merdiveni M2 dersi).
    private var sesliCumle: String {
        let sonraki: String
        if let dugum = sonrakiDugum {
            sonraki = TallyMetin.tf("tally.a11y.next", dugum.esik)
        } else {
            sonraki = TallyMetin.tf("tally.a11y.ceiling", TallyHatti.sonEsik)
        }
        return TallyMetin.tf(
            "tally.a11y.line",
            vurus,
            TallyHatti.ulasilan(vurus: vurus),
            TallyHatti.sayi,
            sonraki,
            bekleyenler.count
        )
    }

    /// Tek düğüm işareti. Ulaşılmış dal ALTIN; kilitli dal nötr — iki dil
    /// aynı işarette buluşmaz.
    private func dugumIsareti(_ dugum: TallyDugumu) -> some View {
        let durum = TallyHatti.durum(dugum, vurus: vurus, cekilenler: cekilenler)
        return VStack(spacing: normalizeHeight(4)) {
            switch durum {
            case .cekildi:
                Circle()
                    .fill(Color.brandGold)
                    .frame(width: normalize(8), height: normalize(8))
                Text(TallyMetin.t("tally.knot.mark.drawn"))
                    .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.brandGold.opacity(0.85))
            case .bekliyor:
                Circle()
                    .stroke(Color.brandGold, lineWidth: 1.5)
                    .frame(width: normalize(8), height: normalize(8))
                Text(TallyMetin.t("tally.knot.mark.waiting"))
                    .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.brandGold.opacity(0.85))
            case .kilitli:
                kilitliEtiket(dugum.esik)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(dugumSesi(dugum, durum))
    }

    /// KİLİTLİ düğüm — nötr sessizlik. Altın ailesinden hiçbir token YOK.
    private func kilitliEtiket(_ esik: Int) -> some View {
        VStack(spacing: normalizeHeight(4)) {
            Circle()
                .stroke(Color.colorTextMutedDark2.opacity(0.35), lineWidth: 1)
                .frame(width: normalize(8), height: normalize(8))
            Text(TallyMetin.tf("tally.locked", esik))
                .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(Color.colorTextMutedDark2.opacity(0.7))
        }
    }

    private func dugumSesi(_ dugum: TallyDugumu, _ durum: TallyDugumDurumu) -> String {
        let ad = TallyMetin.sigilAdi(dugum.sigilId)
        switch durum {
        case .cekildi:  return TallyMetin.tf("tally.a11y.knot.drawn", ad)
        case .bekliyor: return TallyMetin.tf("tally.a11y.knot.pending", ad)
        case .kilitli:  return TallyMetin.tf("tally.a11y.knot.locked", ad, dugum.esik)
        }
    }

    // MARK: - Bekleyen nişanlar (tek meşru rozet)

    @ViewBuilder
    private var bekleyenBlogu: some View {
        if !bekleyenler.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(bekleyenler.count == 1
                     ? TallyMetin.t("tally.pending.one")
                     : TallyMetin.tf("tally.pending.many", bekleyenler.count))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                    .tracking(1.6)
                    .foregroundStyle(Color.brandGold)

                ForEach(bekleyenler) { dugum in
                    bekleyenKarti(dugum)
                }
            }
        }
    }

    /// Ulaşılmış, çekilmemiş düğümün kartı — ALTIN kanıt dili + çekim düğmesi.
    private func bekleyenKarti(_ dugum: TallyDugumu) -> some View {
        HStack(alignment: .center, spacing: normalizeWidth(10)) {
            Image(systemName: TallySigilleri.glif(dugum.sigilId))
                .font(.glifOlcekli(normalize(14), relativeTo: .footnote, weight: .bold))
                .foregroundStyle(Color.brandGold)

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(TallyMetin.sigilAdi(dugum.sigilId))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .tracking(1.4)
                    .foregroundStyle(Color.brandGold)
                Text(TallyMetin.sigilLore(dugum.sigilId))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            cekmeDugmesi(dugum)
        }
        .padding(normalize(10))
        .cardStyle(accent: .brandGold)
    }

    /// DRAW THE SIGIL — native `Button` (VoiceOver rolü DÜĞME), hedef alanı
    /// ≥44pt; `44` bilerek normalize edilmez, HIG eşiği mutlaktır.
    private func cekmeDugmesi(_ dugum: TallyDugumu) -> some View {
        // Çetelenin kendi yasası (Y16 KUTLAMA) "Tally dosyalarında izole
        // ses/haptik YOK" der: çekme bir KAZANIM anıdır ve duyusu kanonik
        // başarım host'unun DNA'sından gelir (`AchievementUnlockPayload`).
        // Buraya ayrı haptik koymak aynı anı İKİ KEZ duyurur — clutter.
        // his:[YOK] — his kaldırılmadı, DOĞRU YERE bırakıldı (yukarı bak).
        Button {
            cekmeIstegi(dugum)
        } label: {
            Text(TallyMetin.t("tally.draw"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(1.4)
                .foregroundStyle(.colorTextDark)
                .padding(.horizontal, normalizeWidth(10))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(TallyMetin.t("tally.draw"))
        .accessibilityHint(TallyMetin.tf("tally.a11y.draw", TallyMetin.sigilAdi(dugum.sigilId)))
    }

    // MARK: - Kaynaklar (kanal — gören oyuncuya çizilir)

    /// Buraya NE yazar: dört aile, sayıları koddan. Kanalsız hat ölü hattır;
    /// nöbet Y1 bu bloğun çizildiğini ölçer. Renk `brandCyan` — kanal rengi,
    /// Kanıt rafıyla aynı; altın DEĞİL.
    private var kaynakBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            Text(TallyMetin.t("tally.source.header"))
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                .tracking(1.6)
                .foregroundStyle(.colorTextMutedDark2)

            kaynakSatiri(TallyMetin.t("tally.source.chain"), zincirBasamakMetni)
            kaynakSatiri(TallyMetin.tf("tally.source.gild", IdentityAppearanceSlot.ustaEsik),
                         TallyMetin.tf("tally.source.each", TallyTablosu.yaldizVurusu))
            kaynakSatiri(TallyMetin.t("tally.source.relic"),
                         TallyMetin.tf("tally.source.each", TallyTablosu.relikVurusu))
            kaynakSatiri(TallyMetin.t("tally.source.line"),
                         TallyMetin.tf("tally.source.each", TallyTablosu.hatVurusu))

            Text(TallyMetin.t("tally.channel"))
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(Color.brandCyan.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            Text(TallyMetin.t("tally.bought.rule"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// "1 · 10 · 100 · 500 · 1000 → +10 · +20 · +40 · +60 · +80" — tablo koddan.
    private var zincirBasamakMetni: String {
        let esikler = TallyTablosu.zincirBasamaklari.map { String($0.esik) }.joined(separator: " · ")
        let vuruslar = TallyTablosu.zincirBasamaklari.map { "+\($0.vurus)" }.joined(separator: " · ")
        return TallyMetin.tf("tally.source.steps", esikler, vuruslar)
    }

    private func kaynakSatiri(_ ad: String, _ deger: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(8)) {
            Text(ad)
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(Color.brandCyan.opacity(0.85))
            Spacer(minLength: 0)
            Text(deger)
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.trailing)
        }
    }

    // MARK: - Dolap defteri (çekilen nişanlar)

    /// Dolabın boş durumu — DÖRT PARÇA (glif · başlık · SEBEP · kapı).
    ///
    /// Kapı yeni bir rota DEĞİL, şeridin kendi eylemidir: bekleyen bir düğüm
    /// varsa ilk sigili çekmek tam da oyuncunun yapması gereken şeydir.
    /// Bekleyen yoksa düğme çizilmez — olmayan bir eyleme kapı koymak sahte
    /// kapıdır ve boş durumu bir vaade çevirir.
    ///
    /// Hissin mührü burada DEĞİL `cekmeDugmesi`dedir — kapı odur.
    private var dolapEmptyState: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            Image(systemName: "square.dashed")
                .font(.glifOlcekli(normalize(16), relativeTo: .subheadline, weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.35))

            Text(TallyMetin.t("tally.cabinet.empty.title"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(1.2)
                .foregroundStyle(.colorTextDark.opacity(0.7))

            // SEBEP — mekaniğin kendisi: ilk düğüm kaç vuruş uzakta.
            Text(TallyMetin.t("tally.cabinet.empty"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // KAPI — YENİ bir düğme çizilmez: bekleyen düğümün çekme
            // düğmesi zaten bu eylemin kanonik hâlidir. Aynı eylemi iki ayrı
            // düğmeyle çizmek hem altını izinli dalların dışına sızdırır
            // (Y2) hem ikinci bir `his:[YOK]` mührü doğururdu.
            if let ilk = bekleyenler.first {
                cekmeDugmesi(ilk)
                    .padding(.top, normalizeHeight(2))
            }
        }
    }

    private var dolapBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(TallyMetin.t("tally.cabinet.title"))
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                .tracking(1.6)
                .foregroundStyle(.colorTextMutedDark2)

            let kayitlar = (defter?.drawn ?? []).sorted { $0.knot < $1.knot }
            if kayitlar.isEmpty {
                dolapEmptyState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: normalizeWidth(8)) {
                        ForEach(kayitlar, id: \.knot) { kayit in
                            dolapKarosu(kayit)
                        }
                    }
                }
            }
        }
    }

    /// Çekilmiş nişan — ALTIN çip. Yalnız kazanılan buraya düşer.
    private func dolapKarosu(_ kayit: TallySigilKaydi) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: TallySigilleri.glif(kayit.sigilId))
                .font(.glifOlcekli(normalize(11), relativeTo: .caption, weight: .bold))
                .foregroundStyle(Color.brandGold)
            Text(TallyMetin.sigilAdi(kayit.sigilId))
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                .tracking(1.2)
                .foregroundStyle(Color.brandGold)
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .cardStyle(cornerRadius: 8, accent: .brandGold)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TallyMetin.tf("tally.a11y.knot.drawn", TallyMetin.sigilAdi(kayit.sigilId)))
    }

    // MARK: - Mantra

    private var mantraSatiri: some View {
        Text(TallyMetin.t("tally.mantra"))
            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
            .tracking(1.4)
            .foregroundStyle(.colorTextMutedDark2)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Kutlama köprüsü (kanonik host)

    /// Çekim onaylanınca montaj yeri bunu `.achievementUnlocked` ile gönderir.
    /// Yeni tören YOK: başarım host'unun kendi DNA'sı çalar; izole ses yok.
    static func kutlamaYuku(_ kart: TallyKutlamaKarti) -> AchievementUnlockPayload {
        AchievementUnlockPayload(
            id: kart.id,
            title: TallyMetin.t(kart.titleKey),
            description: TallyMetin.t(kart.descKey),
            // KAZANILAN RENGİ defterden gelir; çekirdek renk BİLMEZ
            // (ham kopya orada yasak — hiçbir şey import etmiyor).
            categoryColor: Color.brandGoldHex,
            icon: kart.icon,
            headerLabel: TallyMetin.t(kart.headerKey),
            isMilestone: kart.isMilestone
        )
    }
}

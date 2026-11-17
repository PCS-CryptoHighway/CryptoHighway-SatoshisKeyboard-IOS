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

// ✅ MÜHÜR KALKTI (2026-09-11) — kasa indi, şerit bağlandı.
//
// 2026-09-10 mührü şu şartı yazmıştı: "AÇILIŞ: kasa iner → AchievementsView
// bağlar → durum CANLI". Üçü de oldu: sunucuda `src/features/tally/`
// (GET /tally + POST /tally/draw) doğdu — YENİ TABLO YOK, iz
// `EconomyMutation.idempotencyKey` ile tutuluyor (`defter` hattının kanonu) —
// on yasalı nöbet ve yedi mutasyon yeşil, şerit `AchievementsView`de.
//
// ⚠ KASA CANLIYA İNENE KADAR uç 404 döner ve bu DOĞRU davranıştır: şerit
//   `defter == nil` hâlinde "cevap vermedi" der, SIFIR BASMAZ.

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
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - Başlık

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(TallyMetin.t("tally.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin)

            Text(TallyMetin.t("tally.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Kayıt durumu (defter yok)

    /// Sunucu okunamadıysa sayı UYDURULMAZ: "okunuyor" ya da "cevap vermedi".
    private var kayitDurumu: some View {
        Text(TallyMetin.t(okunuyor ? "tally.record.reading" : "tally.record.silent"))
            .rdlYazi(.satir)
            .foregroundStyle(Color.rdlSolukIkincil)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Satırlar toplamı tutmadı — yalnız toplam gösterildi, sebebi yazılı.
    private var toplamNotu: some View {
        Text(TallyMetin.t("tally.record.total"))
            .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
            .foregroundStyle(Color.rdlSolukIkincil)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Hat (sekiz düğüm) — önce özet, ayrıntı istenince (KARAR 87)
    //
    // VoiceOver: ilk odak ÖZET (`sesliCumle`, üst satır), sonra sekiz düğüm
    // kendi etiketiyle (`dugumSesi`) sırayla. Eskiden hat `.ignore` idi ve
    // düğüm etiketleri ağaçtan silinmişti (RN Blok 130 ölçümü). Alttaki
    // "düğüm N / 8" satırı özetin tekrarıdır → gizli.

    private var hatBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(TallyMetin.tf("tally.count", vurus))
                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                    .tracking(1.5)
                    .foregroundStyle(Color.rdlMetin)
                Spacer(minLength: 0)
                Text(sonrakiMetni)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.trailing)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(sesliCumle)
            .accessibilityHint(TallyMetin.t("tally.channel"))

            // X415 ✗C: eşik artık gruplu («1.000'DE» · «AT 1,000»); büyük metin boyunda sekiz eşit sütuna sığmayan etiket
            // sözcük ortasından kırılıyordu («1000'D / E», «BEKLİ / YOR» — AX1 karesi). Sütun sayısını ÖLÇÜM verir
            // (`TallyDugumIzgarasi`): en geniş etiketin ideali sığıyorsa sekizi tek sırada (bugünkü hat), sığmıyorsa dengeli
            // sıralar (4 + 4). Tek `ForEach`, tek kimlik (ViewThatFits'te iki `ForEach` çöküyordu — `LongShortSheet` notu).
            TallyDugumIzgarasi(aralik: normalizeWidth(4), satirAraligi: normalizeHeight(8)) {
                ForEach(TallyHatti.dugumler) { dugum in
                    dugumIsareti(dugum)
                        .frame(maxWidth: .infinity)
                }
            }

            Text(TallyMetin.tf("tally.knot", TallyHatti.ulasilan(vurus: vurus), TallyHatti.sayi))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlSolukIkincil)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .contain)
    }

    /// Tavan görünür; sayım tavanı geçince de yazar.
    private var sonrakiMetni: String {
        if let sonraki = sonrakiDugum {
            return TallyMetin.tf("tally.next", sonraki.esik)
        }
        return TallyMetin.tf("tally.ceiling", TallyHatti.sonEsik)
    }

    /// VoiceOver özeti — yalnız karar bilgisi (KARAR 87 e): çetele · sonraki
    /// düğüm · bekleyen nişan. "Düğüm N / 8" düşer (sekiz düğüm zaten ayrı
    /// odakta); kanal cümlesi özetin `accessibilityHint`idir (VoiceOver
    /// duraklamadan sonra okur). 0 nişanda yan cümle kurulmaz (ZeroLaw).
    private var sesliCumle: String {
        let sonraki: String
        if let dugum = sonrakiDugum {
            sonraki = TallyMetin.tf("tally.a11y.next", dugum.esik)
        } else {
            sonraki = TallyMetin.tf("tally.a11y.ceiling", TallyHatti.sonEsik)
        }
        if bekleyenler.isEmpty {
            return TallyMetin.tf("tally.a11y.line", vurus, sonraki)
        }
        return TallyMetin.tf(
            "tally.a11y.line.pending",
            vurus,
            sonraki,
            TallyMetin.cogul("tally.a11y.pending", bekleyenler.count)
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
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
            case .bekliyor:
                Circle()
                    .stroke(Color.brandGold, lineWidth: 1.5)
                    .frame(width: normalize(8), height: normalize(8))
                Text(TallyMetin.t("tally.knot.mark.waiting"))
                    .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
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
                .stroke(Color.rdlSolukIkincil.opacity(0.35), lineWidth: 1)
                .frame(width: normalize(8), height: normalize(8))
            Text(TallyMetin.tf("tally.locked", esik))
                .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(Color.rdlSolukIkincil.opacity(0.7))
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
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlAltinMetin)

                ForEach(bekleyenler) { dugum in
                    bekleyenKarti(dugum)
                }
            }
        }
    }

    /// Ulaşılmış, çekilmemiş düğümün kartı — ALTIN kanıt dili + çekim düğmesi.
    private func bekleyenKarti(_ dugum: TallyDugumu) -> some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            Image(systemName: TallySigilleri.glif(dugum.sigilId))
                .font(.glifOlcekli(normalize(14), relativeTo: .footnote, weight: .bold))
                .foregroundStyle(Color.rdlAltinMetin)

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(TallyMetin.sigilAdi(dugum.sigilId))
                    .rdlYazi(.ad)
                    .foregroundStyle(Color.rdlAltinMetin)
                Text(TallyMetin.sigilLore(dugum.sigilId))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            cekmeDugmesi(dugum)
        }
        .padding(normalize(8))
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
                .rdlYazi(.eylem)
                .foregroundStyle(Color.rdlMetin)
                .padding(.horizontal, normalizeWidth(8))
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
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(TallyMetin.t("tally.source.header"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSolukIkincil)

            kaynakSatiri(TallyMetin.t("tally.source.chain"), zincirBasamakMetni)
            kaynakSatiri(TallyMetin.tf("tally.source.gild", IdentityAppearanceSlot.ustaEsik),
                         TallyMetin.tf("tally.source.each", TallyTablosu.yaldizVurusu))
            kaynakSatiri(TallyMetin.t("tally.source.relic"),
                         TallyMetin.tf("tally.source.each", TallyTablosu.relikVurusu))
            kaynakSatiri(TallyMetin.t("tally.source.line"),
                         TallyMetin.tf("tally.source.each", TallyTablosu.hatVurusu))

            Text(TallyMetin.t("tally.channel"))
                .rdlYazi(.satir)
                .foregroundStyle(Color.brandCyan.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            Text(TallyMetin.t("tally.bought.rule"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// "1 · 10 · 100 · 500 · 1.000 → +10 · +20 · +40 · +60 · +80" — tablo koddan.
    ///
    /// X415 (TF 2017 tarama 2 ✗C): eşik binlik ayraçla, uygulama dilinden (TR «1.000» · EN «1,000»; X313 G21 · X340
    /// `formattedQuantity`). Bir yarının İÇİNDEKİ ayraç bölünmez (`basamakAyraci`, U+00A0 · U+00A0): satır yalnız okun
    /// yanında kırılır — «+80» tek başına alt satıra düşmez (kare `son-tarama-ae87f5b3/tr/w6-basarilar.png`).
    private var zincirBasamakMetni: String {
        let dil = AppLocale.paraDili
        let esikler = TallyTablosu.zincirBasamaklari.map { formattedQuantity($0.esik, dil: dil) }
            .joined(separator: Self.basamakAyraci)
        let vuruslar = TallyTablosu.zincirBasamaklari.map { "+\(formattedQuantity($0.vurus, dil: dil))" }
            .joined(separator: Self.basamakAyraci)
        return TallyMetin.tf("tally.source.steps", esikler, vuruslar)
    }

    /// « · » — iki yanı bölünmez boşluk (görünüm ve VoiceOver aynı; kırılma yalnız okta).
    static let basamakAyraci = "\u{00A0}·\u{00A0}"

    /// Kaynak satırı: değer TEK SATIRDA adın sağına sığıyorsa orada; sığmıyorsa adın ALTINDA tam enle (emsal
    /// `CryptoMarketActivityCard.topRow`: sığıp sığmadığını `ViewThatFits` ÖLÇER, dil / cihaz / metin boyu değişince yeniden).
    /// Küçültme yok — dört satırın değeri aynı puntoda (rol kuralı).
    private func kaynakSatiri(_ ad: String, _ deger: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                kaynakAdi(ad)
                Spacer(minLength: 0)
                kaynakDegeri(deger)
                    .lineLimit(1)
                    .multilineTextAlignment(.trailing)
            }
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                kaynakAdi(ad)
                kaynakDegeri(deger)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func kaynakAdi(_ ad: String) -> some View {
        Text(ad)
            .rdlYazi(.satir)
            .foregroundStyle(Color.brandCyan.opacity(0.85))
    }

    private func kaynakDegeri(_ deger: String) -> some View {
        Text(deger)
            .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
            .foregroundStyle(Color.rdlSolukIkincil)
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
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Image(systemName: "square.dashed")
                .font(.glifOlcekli(normalize(16), relativeTo: .subheadline, weight: .light))
                .foregroundStyle(Color.rdlSolukIkincil)

            Text(TallyMetin.t("tally.cabinet.empty.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin.opacity(0.7))

            // SEBEP — mekaniğin kendisi: ilk düğüm kaç vuruş uzakta.
            Text(TallyMetin.t("tally.cabinet.empty"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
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
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSolukIkincil)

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
                .foregroundStyle(Color.rdlAltinMetin)
            Text(TallyMetin.sigilAdi(kayit.sigilId))
                .rdlYazi(.ad)
                .foregroundStyle(Color.rdlAltinMetin)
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
            .rdlYazi(.mantra)
            .foregroundStyle(Color.rdlSolukIkincil)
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

/// X415 — Çetele düğümlerinin dizilimi. Bütün düğümler eşit sütun alır (eski `HStack` + `.frame(maxWidth: .infinity)`
/// ile aynı); sütun sayısı en geniş düğümün İDEAL eninin sığdığı en çok sütundur, sıralar dengelenir (8 → 8 · 4 + 4 ·
/// 3 + 3 + 2 …). Varsayılan boyda tek sıra = bugünkü hat. Emsal `SKEsitIkiliDuzen` (eşit pay, ideal ölçüm).
struct TallyDugumIzgarasi: Layout {
    let aralik: CGFloat
    let satirAraligi: CGFloat

    private func duzen(_ w: CGFloat, _ subviews: Subviews) -> (sutun: Int, pay: CGFloat, boylar: [CGFloat]) {
        let enGenis = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let sutun = TallySayi.sutunSayisi(adet: subviews.count, enGenis: enGenis, aralik: aralik, genislik: w)
        let pay = max(0, (w - aralik * CGFloat(sutun - 1)) / CGFloat(sutun))
        var boylar: [CGFloat] = []
        for (i, s) in subviews.enumerated() {
            let h = s.sizeThatFits(ProposedViewSize(width: pay, height: nil)).height
            if i % sutun == 0 { boylar.append(h) } else { boylar[boylar.count - 1] = max(boylar[boylar.count - 1], h) }
        }
        return (sutun, pay, boylar)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        guard let w = proposal.width else {
            let idealler = subviews.map { $0.sizeThatFits(.unspecified) }
            let n = CGFloat(subviews.count)
            let enGenis = idealler.map(\.width).max() ?? 0
            return CGSize(width: enGenis * n + aralik * (n - 1), height: idealler.map(\.height).max() ?? 0)
        }
        let d = duzen(w, subviews)
        let boy = d.boylar.reduce(0, +) + satirAraligi * CGFloat(max(0, d.boylar.count - 1))
        return CGSize(width: w, height: boy)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let d = duzen(bounds.width, subviews)
        var y = bounds.minY
        for (i, s) in subviews.enumerated() {
            let satir = i / d.sutun
            if i > 0, i % d.sutun == 0 { y += d.boylar[satir - 1] + satirAraligi }
            let x = bounds.minX + CGFloat(i % d.sutun) * (d.pay + aralik)
            s.place(at: CGPoint(x: x, y: y), anchor: .topLeading,
                    proposal: ProposedViewSize(width: d.pay, height: d.boylar[satir]))
        }
    }
}

//
//  IdentityLadderRail.swift
//  CryptoHighway
//
//  🪜 KİMLİK MERDİVENİ — set tamamlama bir ANAHTAR değil bir MERDİVENDİR.
//  (2026-09-10 · 21.6 / set-merdiveni)
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  Bugün bir kimlik hattının 5 parçası TEK bir kilidi açıyor: 5/5 töreni
//  (`SetCompletionHost`). Yani ilk dört parça, beşincisi gelene kadar
//  hiçbir şey AÇMIYOR — yalnız bir sayacı ilerletiyor. Kazanım eğrisi
//  (tur 13, 2026-10-08 — Server `set-merdiveni.icerik.ts` bildirimi; formül
//  ve Monte Carlo sunucu nöbetinde yeniden hesaplanır):
//
//      belirli hat  2/5 ≈ 15. gün · 3/5 ≈ 25 · 5/5 ≈ 74 (her gün tabloda;
//                   yalnız günlük tabloyla 17 / 30 / 87) · herhangi hat 7/14/45
//
//  Yani oyuncunun ilk iki haftası bugün GÖRÜNMEZ. Merdiven o görünmez
//  emeği basamağa çevirir: her kademe kendi kilidini açar ve bir sonraki
//  kilit ŞARTIYLA BİRLİKTE görünür durur.
//
//  ═══ ÜÇ BASAMAK — VE HER BİRİ NE AÇAR ═══════════════════════════════════
//    2/5  HAT CEVAP VERİR   → hattın ADI odada kendi rengini alır; parçayı
//                             bir slota takmış olman GEREKMEZ.
//                             (mekanizma: `DojoHomeView.hatlarSeridi` → `cevap`)
//    3/5  HAT AYAKTA DURUR  → hâl KUŞANILABİLİR olur (`IdentityAppearanceSlot`,
//                             komşu hattın canlı slotu) VE oda hattın KENDİ
//                             CÜMLESİNİ ([K] doktrin satırı) tutar — sen
//                             yokken de. (mekanizma: `hatlarSeridi` → `durus`)
//    5/5  HAT ADINI ALIR    → unvan + kabul töreni (zaten canlı,
//                             `SetCompletionHost`; burada YALNIZ okunur).
//                             brandGold + mühür glifi YALNIZ beşi de kazanılmışsa
//                             (`IdentityLadder.kanitli`); Gold'la alınan 5/5 hat
//                             aksanında kalır ve `effect.named.unproven` okur.
//
//  ═══ 🔴 3/5 YENİDEN ÖLÇÜLDÜ — İLK TURUN HÜKMÜ GERİ ÇEKİLDİ (2026-09-10, 2. tur) ═
//  İlk tur 3/5'i "kuşanma değil DURUŞ hakkı" diye daraltmıştı; gerekçesi
//  P2W'ydi: *hâli slotsuz yapmak oyuncuya bir ekipman slotu geri verir, o
//  slot stat taşır, parça kervanda Gold'la satılır ⇒ USD → güç.* Aynı gün
//  komşu hat (`IdentityAppearanceSlot`, aynı commit) 3/5'te hâli kuşanılabilir
//  yaptı ve TestFlight 347/362 onu taşıyor. İki karar aynı ekrana indi; şerit
//  "yalnız cümle" derken üstündeki şerit "OPENS AT 3" diyordu. Zincir
//  YENİDEN ölçüldü ve P2W iddiası DÜŞTÜ — üç sebeple, üçü de koddan:
//
//    ① TAVAN DEĞİŞMİYOR. Atmosfer istemeyen oyuncu hiçbir slotu kozmetiğe
//       harcamıyordu; bütün slotları zaten stat'taydı. Görünüm slotu güç
//       tavanını YÜKSELTMEZ, kozmetik VERGİSİNİ kaldırır.
//    ② SKOR ÇİĞ APS. Sıralamada item çarpanı yok (`project_lfacore_score_truth`);
//       "boşalan slot" rakibe karşı değil, kendi P1X'ine çalışır.
//    ③ USD → Gold → parça yolu ESKİ ve AYRI bir karardır (relic kervanı);
//       görünüm slotu o yola yeni bir halka eklemez. Ödemeyen oyuncu aynı
//       3/5'e LFA düşüşüyle varır (~265 Omegatsu · 1M combo) — aynı hâl.
//
//  ⇒ Şerit artık gerçeği söyler: 3/5'te hâl kuşanılabilir olur VE oda cümleyi
//    tutar. Eşik TEK kaynaktan türer (`IdentityAppearanceSlot.acikEsik`);
//    merdiven eşiği OKUR, seçimi yazmaz. Slot ekonomisine, LFA'ya, drop
//    tablosuna hâlâ DOKUNULMAZ. Karar SKILL yetkisinde (copy/eşik); Reader
//    vetosu açık — hüküm gelirse `effect.stands` dizesi ve bu başlık döner.
//
//  ═══ KANAL — KANALSIZ İÇERİK ÜRETİLMEZ ══════════════════════════════════
//  Bu merdivenin kazanım kanalı TABLO KAPANIŞIDIR (RANK_SLICE) ve kanal
//  CANLI: `run-worker.ts` `startLFALeaderboardRewardWorker();` koşulsuz;
//  `lfa-leaderboard-reward.worker.ts` `REWARD_TABLE` 1–25. sıraya eşya verir,
//  `grantRewardItem` relik DIŞLAMAZ, satır `acquisition:'EARNED_RANK'` doğar.
//  LFA düşüşü kanal DEĞİL: `lfa.drop.ts:kademeliDropHavuzu` `NOT: RELIK_DISLAMA`
//  ile kimlik reliklerini dışlar (tur 13'e kadar şerit "Pieces fall in LFA"
//  diyordu — ölü kanal; Server `set-merdiveni/rank-slice/SEVK-NOTU.md`).
//  Kanal cümlesi oyuncuya AÇIKÇA yazılır (`identity.ladder.channel`) —
//  bir merdiveni gösterip nasıl tırmanılacağını söylememek bir tuzaktır.
//
//  ⚠ SATILMAZ: bu merdivenin hiçbir basamağı bir SKU'ya, pakete, jetona ya
//    da hızlandırıcıya bağlı DEĞİLDİR ve bağlanamaz (nöbet: Y6).
//
//  ═══ 🔴 ÖLÇÜM BORCU — HAREKET BİLEREK YOK ═══════════════════════════════
//  Bu dosyada TEK BİR animasyon yoktur ve bu bir eksiklik değil bir KARARDIR.
//  Basamak dolumu için tasarlanan efektin (bkz. ContentPacks/
//  set-merdiveni-content-pack.md §2) ana iş parçacığı maliyeti ÖLÇÜLMEDİ —
//  cihazda koşulmadan ms verilemez.
//  2. TUR (2026-09-10 akşamı): taban artık VAR ve KIRMIZI —
//  `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min 107 fps
//  (kapı ≥110 ✗) · hitch 14,5 ms/s (kapı ≤5 ✗). Belge park efektlerini
//  BLOK B'ye bağlıyor: yalnız "önce/sonra" cihaz örnekleriyle iner, ve önce
//  BLOK A (piksel değiştirmeyen performans işi) gelir. Yani borç kapanmadı,
//  ADRESİ netleşti. Sevk edilen hâl, Reduce Motion hâlinin TA KENDİSİDİR:
//  basamak dolduğunda snap eder. Ölçüm indiğinde yalnız HAREKETLİ hâl
//  eklenir; dürüst hâl zaten canlıdır. Nöbet (Y7) bu borcu kırmızıyla korur.
//

import SwiftUI

// MARK: - Merdivenin kendisi (saf mantık — görünümsüz, test edilebilir)

/// Bir kimlik hattının üç basamağı. Her basamak KENDİ kilidini açar.
///
/// 🔴 İKİNCİ BİR KOD LİSTESİ YAZILMADI (`kozmetikParcaMi` emsali): eşikler
/// `IdentitySet.codes.count`ten TÜRETİLİR. Elle yazılan bir "5" ilk yeni
/// parçada sessizce ayrışır ve son basamak ASLA açılmaz.
enum KimlikBasamagi: CaseIterable {
    case cevap   // 2/5 — hat cevap verir
    case durus   // 3/5 — hat ayakta durur
    case ad      // toplam/toplam — hat adını alır

    /// Bu basamağın açılma eşiği. `ad` ve `durus` TÜRETİLİR — sabit değildir.
    ///
    /// 🔴 `durus` NİYE `IdentityAppearanceSlot.acikEsik` (2026-09-10, ikinci tur):
    /// aynı ekranda aynı eşik İKİ literal olarak yaşıyordu — burada `3`,
    /// görünüm slotunda `acikEsik = 3`. Biri değişse öteki sessizce yalan
    /// söylerdi: şerit "bir parça kaldı" derken hâl açılmaz (ya da tersi).
    /// Merdiven eşiği OKUR; seçimi/kuşanmayı asla yazmaz (Y8 bu ayrımı ölçer).
    func esik(toplam: Int) -> Int {
        switch self {
        case .cevap: return 2
        case .durus: return IdentityAppearanceSlot.acikEsik
        case .ad: return toplam
        }
    }

    var basligiAnahtari: String {
        switch self {
        case .cevap: return "identity.ladder.rung.answers"
        case .durus: return "identity.ladder.rung.stands"
        case .ad: return "identity.ladder.rung.named"
        }
    }

    /// 5/5'in etki cümlesi KANITA bağlı: "beşi de kazanıldı" yalnız kanıtlıda.
    func etkisiAnahtari(kanitli: Bool) -> String {
        switch self {
        case .cevap: return "identity.ladder.effect.answers"
        case .durus: return "identity.ladder.effect.stands"
        case .ad: return kanitli ? "identity.ladder.effect.named" : "identity.ladder.effect.named.unproven"
        }
    }
}

enum IdentityLadder {
    // DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ: "— The Reader" imzalı doktrin
    // satırı, `IdentitySet.doctrineLine` ve MantraVault ile AYNI sınıf (F3.1).
    // Merdivenin kendi mantrası: basamak bir kapı değil, kazanılmış bir odadır.
    static let mantra = "A ladder is not a door. Every rung is a room you already earned. — The Reader"

    /// Bir hattın kaç parçası SAHİPLENİLMİŞ.
    ///
    /// ⚠ `quantity > 0` ŞART — ve bu bir üslup tercihi değil bir HİZALAMA:
    /// `SetCompletionHost.isComplete(in:)` tam olarak bu süzgeci kullanır.
    /// Süzgeçsiz bir sayım, miktarı sıfıra düşmüş bir satırı "sahip" sayar
    /// ⇒ Dōjō "5/5" derken tören ASLA oynamaz. Aynı ekranda iki gerçek
    /// olurdu ([[feedback_dolu_alan_dogru_deger_degil]]).
    static func sahiplenilen(_ hat: IdentitySet, items: [UserItem]) -> Int {
        let owned = Set(items.filter { $0.quantity > 0 }.map(\.itemCode))
        return hat.codes.filter { owned.contains($0) }.count
    }

    /// Hattın beş parçası da KAZANILMIŞ mı — altının tek kanıtı.
    ///
    /// Sunucu `unvanHesapla` `every` kuralının aynası: her kod için sahip
    /// olunan (`quantity > 0`) bir satır `KazanimIzi.rozetBasar` taşır. Yeni
    /// eşik YOK; bilinmeyen iz kazanılmamış sayılır (fail-closed).
    static func kanitli(_ hat: IdentitySet, items: [UserItem]) -> Bool {
        let kazanilan = Set(items
            .filter { $0.quantity > 0 && KazanimIzi.coz($0.acquisition).rozetBasar }
            .map(\.itemCode))
        return hat.codes.allSatisfy { kazanilan.contains($0) }
    }

    /// Bu basamak AÇILDI mı.
    static func acik(_ basamak: KimlikBasamagi, sahiplenilen: Int, toplam: Int) -> Bool {
        sahiplenilen >= basamak.esik(toplam: toplam)
    }

    /// Ulaşılan EN ÜST basamak (hiçbiri açılmadıysa `nil`).
    static func ulasilan(sahiplenilen: Int, toplam: Int) -> KimlikBasamagi? {
        KimlikBasamagi.allCases.last { acik($0, sahiplenilen: sahiplenilen, toplam: toplam) }
    }

    /// 🔴 KAZANILAN ≠ SATIN ALINAN — kanıt rozetinin TEK renk kapısı.
    ///
    /// `brandGold` bu dosyada YALNIZ BURADA ve YALNIZ `.ad` dalında geçer.
    /// Alt basamaklar hattın kendi accent'ini kullanır. Sebebi kozmetik
    /// değil: brandGold bu oyunda "kazanıldı" demektir ve 2/5'e de altın
    /// vermek, kanıt rozetinin dilini sulandırırdı — o zaman altın artık
    /// hiçbir şey söylemezdi. Kilitli basamak NÖTR gri: satın alınabilir
    /// olanla aynı sessiz dil.
    static func rozetRengi(_ basamak: KimlikBasamagi, hat: IdentitySet, acik: Bool,
                           kanitli: Bool) -> Color {
        guard acik else { return Color.colorTextMutedDark2.opacity(0.35) }
        switch basamak {
        case .ad: return kanitli ? Color.brandGold : hat.accent
        case .cevap, .durus: return hat.accent
        }
    }

    /// Kilitli basamağın ŞARTI — "3/5 · İKİ PARÇA KALDI".
    ///
    /// ⚠ Şart GİZLENMEZ, YAZILIR. Kilidi göstermeyip yalnız kilidi göstermek
    /// bir kıtlık numarasıdır; şartı yazmak onu STATÜYE çevirir
    /// ([[user_zorluk_gece_bekcisi]] — zorluk gizlenemez).
    static func sartCumlesi(_ basamak: KimlikBasamagi, sahiplenilen: Int, toplam: Int) -> String {
        let esik = basamak.esik(toplam: toplam)
        let kalan = max(0, esik - sahiplenilen)
        if kalan == 1 {
            return AppLocale.t("identity.ladder.remain.one", esik, toplam)
        }
        return AppLocale.t("identity.ladder.remain.many", esik, toplam, kalan)
    }
}

// MARK: - Şerit (READOUT — dokunma hedefi YOK, bilerek)

/// Bir hattın merdivenini çizer: üç basamak, AÇILANIYLA KİLİTLİSİYLE BİRLİKTE.
///
/// ⚠ TAP YOK ve bu bir karar: bu şerit bir okumadır, bir kapı değil. Dōjō'nun
/// zaten canlı olan `envanterKoprusu` düğmesi tek dokunma hedefidir; kaydırılan
/// bir satırın içine ikinci bir hedef koymak `olu_tap_guard`ın kayıtlı kusur
/// sınıfıdır. VoiceOver şeridi TEK öğe olarak, tam cümleyle okur — DÜĞME
/// DEMEZ, çünkü düğme değildir.
struct IdentityLadderRail: View {
    let hat: IdentitySet
    let sahiplenilen: Int
    /// Beşi de kazanılmış mı (`IdentityLadder.kanitli`) — oda hesaplar.
    let kanitli: Bool

    private var toplam: Int { hat.codes.count }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("identity.ladder.header"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSolukIkincil)

            ForEach(Array(KimlikBasamagi.allCases.enumerated()), id: \.offset) { _, basamak in
                basamakSatiri(basamak)
            }

            // KANAL — merdiveni gösterip yolunu söylememek bir tuzaktır.
            Text(AppLocale.t("identity.ladder.channel"))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
            // TEMPO — eğri gün cinsinden; tutmadığın gün hiçbir şey vermez.
            Text(AppLocale.t("identity.ladder.channel.pace"))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)

            // BOŞ DURUM — hiç parça yokken oda FAKİRLEŞMEZ: şartı ve
            // satılmadığını aynı cümlede söyler.
            if sahiplenilen == 0 {
                Text(AppLocale.t("identity.ladder.empty"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
                // LORE — yalnız 0 parçada, boş durumun ikinci satırı.
                Text(AppLocale.t("identity.ladder.lore"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Merdivenin kendi mantrası — [K], çevrilmez.
            Text(verbatim: IdentityLadder.mantra)
                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                .foregroundStyle(hat.accent.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(sesliCumle)
    }

    /// TEK basamak satırı — açık da olsa KİLİTLİ de olsa ÇİZİLİR.
    ///
    /// ⚠ Kilitli basamak `EmptyView()` DÖNMEZ. Merdivenin bütün tezi budur:
    /// bir sonraki kilit, şartıyla birlikte GÖRÜNÜR durur.
    private func basamakSatiri(_ basamak: KimlikBasamagi) -> some View {
        let acik = IdentityLadder.acik(basamak, sahiplenilen: sahiplenilen, toplam: toplam)
        let renk = IdentityLadder.rozetRengi(basamak, hat: hat, acik: acik, kanitli: kanitli)
        let muhur = acik && basamak == .ad && kanitli
        return HStack(alignment: .top, spacing: normalizeWidth(8)) {
            // Basamak işareti — dolu (açık) / boş (kilitli). Gölge/blur/
            // gradyan YOK: offscreen pass üretmez.
            Circle()
                .fill(acik ? renk : Color.clear)
                .overlay(Circle().stroke(renk, lineWidth: acik ? 0 : 1))
                .frame(width: normalize(7), height: normalize(7))
                .padding(.top, normalizeHeight(2))

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                HStack(spacing: normalizeWidth(4)) {
                    Text(AppLocale.t(basamak.basligiAnahtari))
                        .rdlYazi(.bolum)
                        .foregroundStyle(renk)
                    // Kanıtlı 5/5 — renkten bağımsız ikinci kanal (mühür şekli).
                    if muhur {
                        Image(systemName: UnvanMuhruDili.kazanilmisGlif)
                            .font(.system(size: normalize(9), weight: .bold))
                            .foregroundStyle(renk)
                    }
                }

                if acik {
                    Text(AppLocale.t(basamak.etkisiAnahtari(kanitli: kanitli)))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(IdentityLadder.sartCumlesi(basamak,
                                                    sahiplenilen: sahiplenilen,
                                                    toplam: toplam))
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
        }
    }

    /// VoiceOver TEK cümle okur — üç ayrı sessiz nokta yerine merdivenin
    /// tamamı: nerede duruyorsun, ne açıldı, ne kaldı, nasıl kazanılır.
    private var sesliCumle: String {
        var parcalar: [String] = ["\(sahiplenilen)/\(toplam)", hat.title]
        for basamak in KimlikBasamagi.allCases {
            let acik = IdentityLadder.acik(basamak, sahiplenilen: sahiplenilen, toplam: toplam)
            parcalar.append(AppLocale.t(basamak.basligiAnahtari))
            if acik && basamak == .ad && kanitli { parcalar.append(UnvanMuhruDili.damga) }
            parcalar.append(acik
                            ? AppLocale.t(basamak.etkisiAnahtari(kanitli: kanitli))
                            : IdentityLadder.sartCumlesi(basamak,
                                                         sahiplenilen: sahiplenilen,
                                                         toplam: toplam))
        }
        parcalar.append(AppLocale.t("identity.ladder.channel"))
        parcalar.append(AppLocale.t("identity.ladder.channel.pace"))
        return parcalar.joined(separator: ". ")
    }
}

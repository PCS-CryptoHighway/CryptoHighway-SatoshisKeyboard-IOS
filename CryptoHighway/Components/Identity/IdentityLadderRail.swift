//
//  IdentityLadderRail.swift
//  CryptoHighway
//
//  🪜 KİMLİK MERDİVENİ — set tamamlama bir ANAHTAR değil bir MERDİVENDİR.
//  (2026-09-10 · 21.6 / set-merdiveni)
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  Bugün bir kimlik hattının 5 parçası TEK bir kilidi açıyor: 5/5 töreni
//  (`SetCompletionHost`). Yani ilk dört parça, beşincisi düşene kadar
//  hiçbir şey AÇMIYOR — yalnız bir sayacı ilerletiyor. Ölçülen kazanım
//  eğrisiyle bu bir tasarım kusuru değil bir DUVAR:
//
//      1M harcanan combo'da  2/5 ≈ 152 Omegatsu · 3/5 ≈ 265 · 5/5 ≈ 772
//      10k combo'da 2/5 bile ≈ 7.700 Omegatsu ister.
//
//  Yani oyuncunun ilk 150 Omegatsu'su bugün GÖRÜNMEZ. Merdiven o görünmez
//  emeği basamağa çevirir: her kademe kendi kilidini açar ve bir sonraki
//  kilit ŞARTIYLA BİRLİKTE görünür durur.
//
//  ═══ ÜÇ BASAMAK — VE HER BİRİ NE AÇAR ═══════════════════════════════════
//    2/5  HAT CEVAP VERİR   → hat KENDİ RENGİYLE bu odada durur; parçayı
//                             bir slota takmış olman GEREKMEZ.
//    3/5  HAT AYAKTA DURUR  → oda hattın KENDİ CÜMLESİNİ ([K] doktrin
//                             satırı) kalıcı olarak tutar.
//    5/5  HAT ADINI ALIR    → unvan + brandGold + kabul töreni (zaten canlı,
//                             `SetCompletionHost`; burada YALNIZ okunur).
//
//  ═══ 🔴 ADAYIN 3/5'İ DARALTILDI — VE NİYE (ölçüm, iddia değil) ══════════
//  Aday metni 3/5 için *"hattın hâli KALICI OLARAK KUŞANILABİLİR olur"*
//  diyordu. Ölçüldü ve REDDEDİLDİ:
//
//    · `LFAViewModel.syncWornDoctrine()` — kuşanılan doktrin YALNIZ
//      `equippedSlot != nil` olan kimlik eşyasından türer. Yani bugün bir
//      hattın atmosferini taşımak BİR EKİPMAN SLOTUNA mal olur.
//    · Kimlik parçalarının stat'ı YOK; o slotta duran bir stat eşyası
//      olabilirdi. Demek ki atmosfer bugün STAT KARŞILIĞINDA alınıyor.
//    · 3/5'te atmosferi "slotsuz" yapmak = oyuncuya BİR SLOT GERİ VERMEK
//      = dolaylı GÜÇ.
//    · Ve o güç satın alınabilir olurdu: parçalar kervanda Gold'la satılıyor
//      (25k–120k), Gold IAP TOPUP ile geliyor ⇒ USD → Gold → 3 parça →
//      boşalan slot → stat. **Pay-to-win yapısal imkânsızlığı delinirdi.**
//
//  ⇒ 3/5 bu yüzden bir KUŞANMA hakkı değil bir DURUŞ hakkıdır: oda hattın
//    cümlesini tutar. Slot ekonomisine, LFA'ya, drop tablosuna DOKUNULMAZ.
//    Merdiven yalnız GÖRÜNÜRLÜK açar — güç açmaz.
//
//  ═══ KANAL — KANALSIZ İÇERİK ÜRETİLMEZ ══════════════════════════════════
//  Bu merdivenin TEK kazanım kanalı LFA düşüşüdür ve kanal CANLI:
//  `src/features/lfa/lfa.drop.ts:resolveTieredDrop` havuzu
//  `status:'ACTIVE', consumable:false` üzerinde düzgün rastgele seçer;
//  15 kimlik parçası tam bu filtreye giriyor ve düşen satır
//  `origin:'EARNED', acquisition:'EARNED_DROP'` doğuyor. Bayrak YOK.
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
//  cihazda koşulmadan ms verilemez. Bu depoda bugün üç ayrı kalemde aynı
//  karar verildi: taban ölçümü yokken görsel maliyet EKLENMEZ.
//  Dolayısıyla sevk edilen hâl, Reduce Motion hâlinin TA KENDİSİDİR: basamak
//  dolduğunda snap eder. Ölçüm indiğinde yalnız HAREKETLİ hâl eklenir;
//  dürüst hâl zaten canlıdır. Nöbet (Y7) bu borcu kırmızıyla korur.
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

    /// Bu basamağın açılma eşiği. `ad` TÜRETİLİR — sabit değildir.
    func esik(toplam: Int) -> Int {
        switch self {
        case .cevap: return 2
        case .durus: return 3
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

    var etkisiAnahtari: String {
        switch self {
        case .cevap: return "identity.ladder.effect.answers"
        case .durus: return "identity.ladder.effect.stands"
        case .ad: return "identity.ladder.effect.named"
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
    static func rozetRengi(_ basamak: KimlikBasamagi, hat: IdentitySet, acik: Bool) -> Color {
        guard acik else { return Color.colorTextMutedDark2.opacity(0.35) }
        switch basamak {
        case .ad: return Color.brandGold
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

    private var toplam: Int { hat.codes.count }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("identity.ladder.header"))
                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                .tracking(2)
                .foregroundStyle(.colorTextMutedDark2)

            ForEach(Array(KimlikBasamagi.allCases.enumerated()), id: \.offset) { _, basamak in
                basamakSatiri(basamak)
            }

            // KANAL — merdiveni gösterip yolunu söylememek bir tuzaktır.
            Text(AppLocale.t("identity.ladder.channel"))
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)

            // BOŞ DURUM — hiç parça yokken oda FAKİRLEŞMEZ: şartı ve
            // satılmadığını aynı cümlede söyler.
            if sahiplenilen == 0 {
                Text(AppLocale.t("identity.ladder.empty"))
                    .font(.dmSans(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.55))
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
        let renk = IdentityLadder.rozetRengi(basamak, hat: hat, acik: acik)
        return HStack(alignment: .top, spacing: normalizeWidth(8)) {
            // Basamak işareti — dolu (açık) / boş (kilitli). Gölge/blur/
            // gradyan YOK: offscreen pass üretmez.
            Circle()
                .fill(acik ? renk : Color.clear)
                .overlay(Circle().stroke(renk, lineWidth: acik ? 0 : 1))
                .frame(width: normalize(7), height: normalize(7))
                .padding(.top, normalizeHeight(3))

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(AppLocale.t(basamak.basligiAnahtari))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(renk)

                if acik {
                    Text(AppLocale.t(basamak.etkisiAnahtari))
                        .font(.dmSans(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(IdentityLadder.sartCumlesi(basamak,
                                                    sahiplenilen: sahiplenilen,
                                                    toplam: toplam))
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(.colorTextMutedDark2)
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
            parcalar.append(acik
                            ? AppLocale.t(basamak.etkisiAnahtari)
                            : IdentityLadder.sartCumlesi(basamak,
                                                         sahiplenilen: sahiplenilen,
                                                         toplam: toplam))
        }
        parcalar.append(AppLocale.t("identity.ladder.channel"))
        return parcalar.joined(separator: ". ")
    }
}

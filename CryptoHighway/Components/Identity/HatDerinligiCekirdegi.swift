//
//  HatDerinligiCekirdegi.swift
//  CryptoHighway
//
//  LINE DEPTH — HAT DERİNLİĞİ · iOS tarafının SAF çekirdeği
//  (2026-09-10 · indeks 21.6 · iç ad hat-ocagi)
//
//  Bu dosya bilerek BAĞIMLILIKSIZ: yalnız Foundation. Ne SwiftUI, ne
//  ViewModel, ne ağ. Envanter satırlarını ve streak gününü alır, ekranın
//  basacağı DERİNLİĞİ döndürür. Nöbet (`tools/numbers/hat_ocagi_guard.py`)
//  bu dosyayı `tools/hat-ocagi/hat_derinligi_sinav.swift` ile birlikte
//  `swiftc` ile DERLER ve ÇALIŞTIRIR — derlenmeyen çekirdek kanıt değildir.
//
//  ═══ TEZ — YATIRIM PARÇAYA DEĞİL AİLEYE ═══════════════════════════════════
//  Sunucuda `masteryCount` relic BAŞINA birikir (takılıyken kapanan her
//  Omegatsu zinciri +1). Aynı hattın başka bir parçasına geçen oyuncu bugün
//  SIFIRDAN başlıyor. Hat derinliği bunu bitirir: hattın derinliği, o hattaki
//  SAHİP OLUNAN parçaların masteryCount TOPLAMIDIR. Sayı parçanın değil HATTIN.
//
//  ═══ "SERBEST GERİ ALMA" BİR DÜĞMEYLE DEĞİL, YAPIYLA ═══════════════════════
//  Harcanacak para birimi YOK (P1X satılamaz · GOLD gerçek parayla alınıyor).
//  Derinlik bir DAĞITIM değil bir TÜREVDİR: dağıtım olmayınca yanlış dağıtım
//  da olmaz; "reset" bir düğme değil bir YOKLUKTUR ve ekranda YAZILIDIR
//  (`identity.depth.reset`). Bu dosyada hiçbir şey yazılmaz, hiçbir şey
//  harcanmaz; her çağrı bugünkü envanterden yeniden hesaplar.
//
//  ═══ İKİ EKSEN, İKİSİ DE CANLI VE BAYRAKSIZ ═══════════════════════════════
//  YAKIT  = ZİNCİR  · sunucu `registerIdentityMasteryTick` (lfa.socket.ts,
//                    drop teslimi BİTTİKTEN sonra, `*_ENABLED` yok) →
//                    `UserItem.masteryCount` (iOS'a `user.item.service.ts`
//                    ile gelir; ItemStageView bugün "m/25" basıyor).
//  TAVAN  = STREAK  · sunucu `recordActivity` → `currentStreak`
//                    (`SignalProgress.currentStreak`).
//
//  🔴 TAVAN NEDEN `signalLevel`/`paidTier` DEĞİL: `mission.progress.service.ts`
//     içinde `if (paidTier === 4) return 4;` — abonelik seviyeyi ANINDA satın
//     alıyor. Tavan yalnız `currentStreak`ten okunur; bu dosya `paidTier`,
//     `signalLevel` adlarını TANIMAZ (nöbet Y3 kodda arar).
//
//  ═══ 🔴 ÇIKTI EKONOMİYE DÜŞMEZ ══════════════════════════════════════════════
//  Hattın giriş bileti bugün Gold'la alınabiliyor (kervan, 25k–120k) ve Gold
//  gerçek parayla alınıyor. Derinliğe ekonomik bir çarpan bağlansaydı o çarpan
//  gerçek parayla alınmış olurdu ⇒ ÇIKTI YALNIZ KİMLİK/KANIT EKSENİ: kademe adı
//  (unvan derinliği) · yaldız grameri · CODEX satırı. Bu dosya sıralamayı,
//  combo'yu, drop'u, tier'ı, quantum'u, pasifi OKUMAZ ve YAZMAZ.
//
//  ═══ KAZANILAN ≠ SATIN ALINAN ═════════════════════════════════════════════
//  Satın alınan parça da SAYILIR (gizlemek yalan olurdu) ama ALTIN GİYMEZ:
//  toplam ancak TAMAMI kazanılmış parçalardan geliyorsa `brandGold`, karışımda
//  `brandMuted`. Kazanım kuralı sunucuda TEK satır (`kazanim.ts#kazanilmisMi`
//  → `startsWith('EARNED_')`); `kazanilmisMi` onun aynasıdır, ikinci bir eşik
//  eklenmez. `nil`/boş/sözlük dışı iz KAZANILMAMIŞ sayılır (fail-closed —
//  kanıt uydurulmaz).
//
//  ═══ EŞİK TEK KAYNAK — İKİZ SAYI YASAK ════════════════════════════════════
//  Bir düğüm kaç zincir eder sorusunun cevabı BU DOSYADA YAZILI DEĞİLDİR.
//  Çağıran, `IdentityAppearanceSlot.ustaEsik`i (sunucu `GILD_THRESHOLD`
//  aynası) `maliyet:` olarak geçirir. Buraya bir literal yazılırsa aynı ekranda
//  iki eşik yaşar ve biri sessizce yalan söyler.
//
//  ⚠ ÖLÇÜM BORCU — HAREKET BİLEREK YOK. Bu dosyada ve `LineDepthRail.swift`te
//    tek bir animasyon satırı yoktur. Taban ölçümü VAR ve KIRMIZI
//    (`karne/perf-taban-2026-08-22/OLCUM.md` build 360 · min 107 fps ·
//    hitch 14,5 ms/s); efektler BLOK B'ye park. Sevk edilen hâl, Reduce
//    Motion hâlinin ta kendisidir: sayı değişince SNAP eder.
//
//  ⚠ TAP ZONE'A SIFIR TEMAS. LFA'nın ETRAFINA kurulur, İÇİNE değil.
//

import Foundation

// MARK: - Girdi

/// Envanterin hat için gereken dört alanı. `UserItem`in kendisi SwiftUI
/// dosyasında yaşar; çekirdek ona bağlanmaz, görünüm bu dörtlüyü çıkarır.
struct HatParcasi: Equatable {
    let itemCode: String
    /// Sunucu `masteryCount` — takılıyken kapanan zincir sayısı.
    let masteryCount: Int
    let quantity: Int
    /// Sunucu `acquisition` — `EARNED_*` | `PURCHASED_*` | `GRANT_SUB` | `UNKNOWN` | nil.
    let acquisition: String?
    /// KARAR 105 (Blok 306 eki): envanter satırının sunucu katalog adı
    /// (`UserItem.name`). `var` + varsayılan: hesap sınavı kurucusu kırılmaz.
    /// Çekirdek saf kalır (tek başına derlenir); ad kuralı (`EsyaAdi`)
    /// çizimde, `LineDepthRail`de uygulanır.
    var name: String? = nil
}

// MARK: - Çıktı

/// Bir hattın derinliği — TÜREV, dağıtım değil.
struct HatDerinligiSonucu: Equatable {
    /// Sahiplenilen parça sayısı (quantity > 0).
    let sahiplenilen: Int
    /// Hattaki TÜM zincirler (aile toplamı — asıl fikir budur).
    let zincir: Int
    /// Bunun KAZANILMIŞ parçalardan gelen kısmı.
    let kazanilmisZincir: Int
    /// Tavan olmasaydı hak edilecek düğüm.
    let dugumHakki: Int
    /// `currentStreak` — gün sayısı doğrudan tavandır.
    let tavan: Int
    /// Fiilen açık düğüm = min(hak, tavan).
    let dugum: Int
    /// Tavanın tuttuğu düğüm — GİZLENMEZ, ekranda yazılır.
    let tavaninTuttugu: Int
    /// Yalnız kazanılmış zincirlerden gelen düğüm — altın sayaç budur.
    let kazanilmisDugum: Int
    /// `"brandGold"` yalnız tamamı kazanılmışsa; karışımda `"brandMuted"`.
    let ton: String

    static let bos = HatDerinligiSonucu(
        sahiplenilen: 0, zincir: 0, kazanilmisZincir: 0, dugumHakki: 0,
        tavan: 0, dugum: 0, tavaninTuttugu: 0, kazanilmisDugum: 0,
        ton: HatDerinligi.notrToken)
}

// MARK: - Çekirdek

enum HatDerinligi {
    /// KAZANIM tarafı — kanıt-rozeti kanonu. Görünüm bu adı `Color.brandGold`a
    /// çevirir ve BAŞKA hiçbir yerde altın kullanmaz.
    static let altinToken = "brandGold"
    /// SATIN ALIM / karışım tarafı — nötr.
    static let notrToken = "brandMuted"

    /// Kademelerin oturduğu düğüm sayıları — kesin artan, zar YOK, gizli YOK.
    /// Sunucu bildirimi `KADEME_DUGUMLERI` ile birebir (nöbet Y4 karşılaştırır).
    static let kademeDugumleri: [Int] = [1, 3, 5, 8, 12]

    /// Sunucu `kazanilmisMi`nin aynası. `nil` / boş / sözlük dışı → `false`.
    static func kazanilmisMi(_ acquisition: String?) -> Bool {
        guard let iz = acquisition, !iz.isEmpty else { return false }
        return iz.hasPrefix("EARNED_")
    }

    /// Bir parçanın hattaki KATKISININ tonu. Kazanılmışsa altın, değilse nötr.
    static func katkiTonu(acquisition: String?) -> String {
        kazanilmisMi(acquisition) ? altinToken : notrToken
    }

    /// TAVAN — `currentStreak` gün sayısı doğrudan tavandır. Taban yok,
    /// abonelik yok, başka hiçbir alan okunmaz.
    static func tavan(currentStreak: Int) -> Int {
        max(0, currentStreak)
    }

    /// Zincir toplamı kaç düğüm eder — aşağı yuvarlar, yarım düğüm YOKTUR.
    /// `maliyet` çağırandan gelir; sıfır/negatif maliyet FAIL-CLOSED (0 düğüm).
    static func dugumSayisi(zincir: Int, maliyet: Int) -> Int {
        guard maliyet > 0, zincir > 0 else { return 0 }
        return zincir / maliyet
    }

    /// Toplam sayının tonu: sıfır altın değildir; karışım altın değildir.
    static func toplamTonu(zincir: Int, kazanilmisZincir: Int) -> String {
        zincir > 0 && kazanilmisZincir == zincir ? altinToken : notrToken
    }

    /// Hattın SAHİP OLUNAN parçaları — `quantity > 0` şart
    /// (`SetCompletionHost.isComplete` ile aynı süzgeç; süzgeçsiz sayım
    /// miktarı sıfıra düşmüş satırı "sahip" sayar).
    static func parcalar(kodlar: [String], envanter: [HatParcasi]) -> [HatParcasi] {
        let kume = Set(kodlar)
        return envanter.filter { $0.quantity > 0 && kume.contains($0.itemCode) }
    }

    /// Bir sonraki düğüm için gereken zincir toplamı.
    static func sonrakiDugumZinciri(zincir: Int, maliyet: Int) -> Int {
        guard maliyet > 0 else { return 0 }
        return (dugumSayisi(zincir: zincir, maliyet: maliyet) + 1) * maliyet
    }

    /// HAT DERİNLİĞİ — türev. `kodlar` hattın parça kodları
    /// (`IdentitySet.codes`; ikinci bir liste yazılmaz), `maliyet` düğüm eşiği
    /// (`IdentityAppearanceSlot.ustaEsik`).
    static func hesapla(kodlar: [String],
                        envanter: [HatParcasi],
                        currentStreak: Int,
                        maliyet: Int) -> HatDerinligiSonucu {
        let sahip = parcalar(kodlar: kodlar, envanter: envanter)
        let zincir = sahip.reduce(0) { $0 + max(0, $1.masteryCount) }
        let kazanilmis = sahip
            .filter { kazanilmisMi($0.acquisition) }
            .reduce(0) { $0 + max(0, $1.masteryCount) }

        let hak = dugumSayisi(zincir: zincir, maliyet: maliyet)
        let t = tavan(currentStreak: currentStreak)
        let acik = min(hak, t)

        return HatDerinligiSonucu(
            sahiplenilen: sahip.count,
            zincir: zincir,
            kazanilmisZincir: kazanilmis,
            dugumHakki: hak,
            tavan: t,
            dugum: acik,
            tavaninTuttugu: max(0, hak - acik),
            kazanilmisDugum: min(dugumSayisi(zincir: kazanilmis, maliyet: maliyet), t),
            ton: toplamTonu(zincir: zincir, kazanilmisZincir: kazanilmis))
    }

    /// Açılmış kademe düğümleri — gizli eşik YOK.
    static func acikKademeler(dugum: Int) -> [Int] {
        kademeDugumleri.filter { $0 <= dugum }
    }

    /// Bir sonraki kademe düğümü (varsa) — "ne kadar kaldı" dürüstçe.
    static func sonrakiKademe(dugum: Int) -> Int? {
        kademeDugumleri.first { $0 > dugum }
    }
}

// MARK: - Kademeler — [K], çevrilmez

/// Unvan DERİNLİĞİ: set unvanının (STILL HAND / STORMBORN / UNBROKEN)
/// ALTINA yazılan kademe adları ve cümleleri.
///
/// DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ: `IdentitySet.title`,
/// `IdentitySet.doctrineLine` ve MantraVault ile AYNI sınıf (F3.1). Görünüm
/// bunları `Text(verbatim:)` ile basar; Localizable'a KOPYALANMAZ (kural iki
/// yerde durursa mutasyon yeşil kalır). Sunucu bildirimi
/// `src/content/hat-ocagi/hat-ocagi.icerik.ts` → `KADEMELER` / `HATLAR` ile
/// birebir; nöbet Y4 karşılaştırır.
///
/// TON: TME. Zorluk bir bedel değil bir MÜLKİYET KANITIDIR. Sakinleştirme
/// dili yok; sahte aciliyet yok; referansın özel adı yok.
enum HatDerinligiKademeleri {
    struct Kademe: Equatable {
        /// `IdentitySet.rawValue` — bushido · tempest · tetsu.
        let hat: String
        let dugum: Int
        let ad: String
        let cumle: String
    }

    static let hepsi: [Kademe] = [
        // ── BUSHIDO — durgunluk ──────────────────────────────────────────
        Kademe(hat: "bushido", dugum: 1, ad: "UNSHAKEN GRIP",
               cumle: "Twenty-five chains, one grip. The hand learned before you did."),
        Kademe(hat: "bushido", dugum: 3, ad: "QUIET EDGE",
               cumle: "You stopped hunting the peak. The peak began arriving on time."),
        Kademe(hat: "bushido", dugum: 5, ad: "NO WASTED MOTION",
               cumle: "Five nodes deep. Nothing in the run is decoration any more."),
        Kademe(hat: "bushido", dugum: 8, ad: "THE HAND THAT WAITS",
               cumle: "Waiting is the hardest thing you have practised. It shows."),
        Kademe(hat: "bushido", dugum: 12, ad: "ONE CUT, NO SECOND",
               cumle: "Twelve nodes. The line answers before the thought finishes."),

        // ── TEMPEST — fırtına ────────────────────────────────────────────
        Kademe(hat: "tempest", dugum: 1, ad: "FIRST GUST",
               cumle: "The first twenty-five were the loudest. They always are."),
        Kademe(hat: "tempest", dugum: 3, ad: "THE FORK",
               cumle: "The strike split and both halves landed. That was not luck."),
        Kademe(hat: "tempest", dugum: 5, ad: "EYE OF THE TURN",
               cumle: "You found the still centre of your own speed."),
        Kademe(hat: "tempest", dugum: 8, ad: "THUNDER BEFORE THE COUNT",
               cumle: "Eight nodes. The sound arrives before the number does."),
        Kademe(hat: "tempest", dugum: 12, ad: "THE STORM DOES NOT ASK",
               cumle: "Twelve nodes. Nobody gave you this weather."),

        // ── TETSU — demir ────────────────────────────────────────────────
        Kademe(hat: "tetsu", dugum: 1, ad: "COLD IRON",
               cumle: "It hurt and you came back. That is the whole entry."),
        Kademe(hat: "tetsu", dugum: 3, ad: "THE SECOND STRIKE",
               cumle: "The first blow proves nothing. The second one is the line."),
        Kademe(hat: "tetsu", dugum: 5, ad: "NO CRACK REPORTED",
               cumle: "Five nodes under load. The metal kept its shape."),
        Kademe(hat: "tetsu", dugum: 8, ad: "WEIGHT THAT STAYS",
               cumle: "Eight nodes. The weight did not leave — you grew under it."),
        Kademe(hat: "tetsu", dugum: 12, ad: "IT HOLDS LONGER THAN YOU",
               cumle: "Twelve nodes deep. It is going to hurt more, and you know it now."),
    ]

    /// Sistemin mantrası.
    ///
    /// i18n:[K] — BİLEREK çevrilmez (ustanın sesi). Kademe adları ve
    /// cümleleriyle aynı sınıf; `Text(verbatim:)` ile basılır ve dize
    /// tablosuna SIZMAZ (hat_ocagi Y9).
    static let sistemMantrasi =
        "Nothing here was ever spent, so nothing here can be lost. The line only remembers."

    /// Hattın mantrası. Bilinmeyen hat → `nil` (uydurulmaz).
    ///
    /// Üçü de BİLEREK İngilizce: kademe adları/cümleleriyle aynı sınıf —
    /// ustanın sesi, çeviri katmanına ASLA girmez. `hat_ocagi` Y9 bunu ayrıca
    /// yasa olarak tutar: canlı tabloda `identity.depth.*` anahtarı görünürse
    /// kırmızı yanar ("kural iki yerde duramaz"). 2026-09-11'de bir kez çeviri
    /// katmanına taşındı ve mühür kırıldı; geri alındı.
    static func hatMantrasi(_ hat: String) -> String? {
        // i18n:[K] — üç dal da mühürlü; mühür 8 satırlık pencereye sığsın
        // diye gerekçenin değil switch'in yanında durur.
        switch hat {
        case "bushido": return "You do not sharpen one blade. You sharpen the hand that holds them all."
        case "tempest": return "One strike is weather. A season of strikes is a climate."
        case "tetsu":   return "Iron does not count the days. It carries them."
        default:        return nil
        }
    }

    static func hattin(_ hat: String) -> [Kademe] {
        hepsi.filter { $0.hat == hat }.sorted { $0.dugum < $1.dugum }
    }

    static func kademe(hat: String, dugum: Int) -> Kademe? {
        hepsi.first { $0.hat == hat && $0.dugum == dugum }
    }

    /// Ulaşılan EN DERİN kademe (hiçbiri açılmadıysa `nil`).
    static func ulasilan(hat: String, dugum: Int) -> Kademe? {
        hattin(hat).last { $0.dugum <= dugum }
    }

    /// Bir sonraki kademe (varsa) — şartıyla birlikte GÖRÜNÜR durur.
    static func sonraki(hat: String, dugum: Int) -> Kademe? {
        hattin(hat).first { $0.dugum > dugum }
    }
}

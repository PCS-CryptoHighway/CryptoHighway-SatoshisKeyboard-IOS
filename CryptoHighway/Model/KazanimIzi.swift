//
//  KazanimIzi.swift
//  CryptoHighway
//
//  KAZANIM SİCİLİ — sunucunun `acquisition` / `sourceLabel` alanlarının
//  iOS AYNASI ve rafın ÜÇ HATTININ tek kaynağı (2026-09-10).
//
//  ═══ NİYE VAR — SUNUCU CÜMLEYİ KURUYOR, TELEFON OKUMUYORDU ═══════════════
//  Ölçüm (2026-09-10): sunucu `user.item.service.ts:116-117` cevaba
//  `acquisition` + `sourceLabel` YAZIYOR ve rota oyuncu ucudur
//  (`user.item.route.ts` → `router.get('/')`). iOS deposunda ise
//  `acquisition` ve `sourceLabel` için TOPLAM 0 isabet vardı.
//  Yani kanıt üretiliyor, taşınıyor, ve telefonda ÇÖPE GİDİYORDU.
//  [[feedback_ios_once_gelir]]'in TERSİ bir vaka: burada eksik olan iOS.
//
//  ═══ KURAL İKİ YERDE DURMAZ — BU DOSYA BİR AYNADIR, İKİNCİ BİR YASA DEĞİL ═
//  Rozet kuralı sunucuda `src/features/user/item/kazanim.ts:kazanilmisMi`
//  ile TEK satırdır: `a.startsWith('EARNED_')`. Aşağıdaki `rozetBasar`
//  onun birebir aynasıdır — yeni bir eşik, yeni bir istisna, yeni bir
//  "ama şu da sayılsın" EKLENMEZ. İki yerde duran kural mutasyonu yeşil
//  bırakır ([[feedback_mutasyon_yesil_kalirsa]]).
//
//  ═══ ⚠ ETİKETİ İSTEMCİ YAZMAZ ════════════════════════════════════════════
//  Kaynak etiketi ("LFA düşüşü · Ancient") SUNUCUNUN cümlesidir ve olduğu
//  gibi yankılanır. Canlı sözlük 2026-09-10 ölçümünde TAM OLARAK BEŞ
//  cümledir ve beşincisi rozet BASMAZ:
//      "LFA düşüşü"              → EARNED_DROP   (lfa.drop.ts:124)
//      "LFA düşüşü · <tier>"     → EARNED_DROP   (lfa.drop.ts:169)
//      "Sıralama · <tierName>"   → EARNED_RANK   (lfa-leaderboard-reward.worker.ts:130)
//      "İlk 10.000 oyuncu"       → EARNED_EVENT  (early-user-reward.service.ts:261)
//      "Abonelik"                → GRANT_SUB     (subscription-grant.service.ts:259-283)
//  İstemcide etiket ÜRETMEK — ör. sunucunun hiç yazmadığı bir sezon/rütbe
//  cümlesini ekrana basmak — bir KANIT UYDURMAKTIR ve
//  `kazanim_sicili_guard.py` 3. yasası tam bunu kırmızıya çeker.
//
//  ═══ 🔴 BİR KANALIN TEK ADI VARDIR — RAF `KokenKanali`Yİ YANKILAR ═════════
//  İlk yazımda (aynı gün) raf üç hattını "THE CHAIN / THE THRESHOLD / THE
//  OPENING" diye anıyordu. Ölçüldü ve DÜŞÜRÜLDÜ:
//    · "THE THRESHOLD / EŞİK" bu depoda L2 EKONOMİK KAPI demek
//      (`Doctrine/TRUE_POWER_CHAIN_NESTING.md` "L2 — EŞİK" + "I — LFA: eşik
//      yok, olamaz"; `esik_adlandirmasi_guard.py`). Anteroom paketi aynı adı
//      aynı gün aynı gerekçeyle REDDETMİŞTİ. LFA'nın sıralama satırına
//      "eşik" demek doktrinle çelişir.
//    · Aynı üç kanal envanter sahnesinde `KokenKanali.ad` ile
//      "LFA DROP / LEADERBOARD / EVENT" diye anılıyor. Aynı parça sahnede
//      bir adla, rafta başka bir adla görünüyordu — tek mekaniğe iki ad, iki
//      mekanik gibi okunur (T18 Quantum Reforge dersi; glossary_naming).
//  ⇒ Rafın hat adı `KokenKanali.ad`ın AYNASIDIR, kayıt cümlesi
//    `KokenKanali.sicilSatiri`dir, kayıt perdesinin kapısı `KokenKanali.kapi`
//    haritasından yürür. İki kopya bir kural değil bir AYNADIR ve nöbet
//    (`kazanim_sicili_guard.py` Y7) onları eşitler.
//
import SwiftUI

// MARK: - Kazanım izi

/// Sunucudaki `ItemAcquisition` kafesinin iOS aynası. Ham değer bilinmiyorsa
/// `.unknown` — ve `.unknown` ROZET BASMAZ (göçte kanıt uydurulmadı).
enum KazanimIzi: String, CaseIterable {
    case unknown       = "UNKNOWN"
    case purchasedCash = "PURCHASED_CASH"
    case grantSub      = "GRANT_SUB"
    case purchasedGold = "PURCHASED_GOLD"
    case earnedEvent   = "EARNED_EVENT"
    case earnedDrop    = "EARNED_DROP"
    case earnedRank    = "EARNED_RANK"

    /// Alan hiç gelmediyse (eski sunucu gövdesi) `.unknown` — "yok" değil
    /// "bilinmiyor". Kanıt uydurmayız.
    static func coz(_ ham: String?) -> KazanimIzi {
        guard let ham, let iz = KazanimIzi(rawValue: ham) else { return .unknown }
        return iz
    }

    /// Rozet basar mı. Sunucu `kazanilmisMi` ile AYNI tek satır.
    var rozetBasar: Bool { rawValue.hasPrefix("EARNED_") }
}

// MARK: - Rafın üç hattı

/// KAZANIM SİCİLİNİN ÜÇ HATTI — yedi paralel puan merdiveni DEĞİL.
///
/// Hattı çoğaltmak derinlik değil DAĞITIMDIR: tek bir kazanım merdiveni
/// (`KAZANIM_SIRASI`) vardır, üç KAYNAĞI vardır. Bu üç kutu o üç kaynaktır;
/// dördüncüsü ancak dördüncü bir CANLI YAZICI doğduğunda eklenir.
///
/// Case adları `KokenKanali` ile BİREBİR (dusus · rutbe · olay): iki enum,
/// tek sözlük. `iz` / `kanalKaynagi` / `glif` haritaları burada LİTERAL durur
/// çünkü `koken_muhru_guard.py` onları bu dosyadan ayrıştırır; `KokenKanali`
/// ile eşitliklerini `kazanim_sicili_guard.py` Y7 ölçer.
///
/// 🔴 `kanalKaynagi` BOŞ OLAMAZ — nöbetin 1. yasası ("kanalsız içerik yok").
/// Kanalı olmayan bir hat ölü içeriktir; güzel olması onu kurtarmaz.
enum SicilHatti: String, CaseIterable, Identifiable {
    /// EARNED_DROP — Omegatsu zinciri tamamlanır, parça düşer.
    case dusus
    /// EARNED_RANK — tahtanın ödül dilimine girilir, ertesi gün yazılır.
    case rutbe
    /// EARNED_EVENT — kapıda yazılır; on bin koltuk.
    case olay

    var id: String { rawValue }

    /// Bu hattı DOLDURAN kazanım izi.
    var iz: KazanimIzi {
        switch self {
        case .dusus: return .earnedDrop
        case .rutbe: return .earnedRank
        case .olay:  return .earnedEvent
        }
    }

    /// Envanter sahnesindeki İKİZ — ad, kayıt cümlesi ve kapı haritası
    /// oradan okunur; burada ikinci bir sözlük KURULMAZ.
    var kanal: KokenKanali {
        switch self {
        case .dusus: return .dusus
        case .rutbe: return .rutbe
        case .olay:  return .olay
        }
    }

    /// 🔴 KANAL KANITI — bu hattı yazan CANLI sunucu sembolü.
    /// Nöbet bu yolu diskte AÇAR ve izin ham değerini İÇİNDE ARAR.
    /// Bayrak yok, kapı yok: üçü de koşulsuz çalışıyor (2026-09-10 ölçümü).
    /// `KokenKanali.sunucuYazari` ile birebir — Y7 eşitler.
    var kanalKaynagi: String {
        switch self {
        case .dusus: return "src/features/lfa/lfa.drop.ts"
        case .rutbe: return "src/workers/lfa-leaderboard-reward.worker.ts"
        case .olay:  return "src/features/reward/early-user-reward.service.ts"
        }
    }

    /// Hattın ADI — `KokenKanali.ad`ın tablo anahtarı (EN değeri birebir
    /// aynı; TR paritesi tabloda). Doktrin damgası, EN kanonik.
    var adKey: String {
        switch self {
        case .dusus: return "sicil.line.drop"
        case .rutbe: return "sicil.line.rank"
        case .olay:  return "sicil.line.event"
        }
    }

    /// KURAL SATIRI — kaide BOŞKEN de yazılıdır. Hedef gizlenmez.
    var kuralKey: String {
        switch self {
        case .dusus: return "sicil.rule.drop"
        case .rutbe: return "sicil.rule.rank"
        case .olay:  return "sicil.rule.event"
        }
    }

    /// Boş kaidenin BAŞLIĞI. `.olay` ayrı: o kapı geriye kalmıştır,
    /// "yakında" demek yalan olurdu.
    var bosBaslikKey: String {
        switch self {
        case .dusus, .rutbe: return "sicil.empty.title"
        // Anahtar `event`tir, `opening` değil — `.olay` dalının sözlükteki
        // karşılığı iki dilde de `sicil.empty.event.title`.
        case .olay:          return "sicil.empty.event.title"
        }
    }

    /// Boş kaidenin ÇIKIŞ KAPISI. `.olay`ın kendi kapısı yok — açık olan
    /// hatta yollanır; bu bir teselli değil, tek dürüst yön.
    var kapiKey: String {
        switch self {
        case .dusus, .olay: return "sicil.gate.lfa"
        case .rutbe:        return "sicil.gate.board"
        }
    }

    /// KAYIT PERDESİNİN KAPISI — "bunu nerede kazandım, oraya git".
    /// Harita TEK YERDE (`KokenKapisi.yurut`): `.olay` için `.yok` — kapı
    /// arkada kalmıştır ve kapalı kapıya düğme konmaz (ölü varış yok).
    var kayitKapisi: KokenKapisi { kanal.kapi }

    var glif: String {
        switch self {
        case .dusus: return "link"
        case .rutbe: return "chart.bar.fill"
        case .olay:  return "figure.walk.arrival"
        }
    }
}

// MARK: - Raf satırı

/// Rafa DÜŞEN satır. Tören bir ANDIR; bu satır o anın KANITIDIR.
struct SicilSatiri: Identifiable, Equatable {
    let id: String
    let ad: String
    let hat: SicilHatti
    /// Sunucunun cümlesi — OLDUĞU GİBİ. İstemci burada metin ÜRETMEZ.
    let kaynakEtiketi: String?
    let yazildi: String?
    let yaldizli: Bool
    let zincirSayaci: Int
}

// MARK: - Raf kurucu

enum KazanimSicili {
    /// Sunucu `kokenEtiketiGosterilir` aynası: etiket YALNIZ kazanılmışsa ve
    /// gerçekten doluysa görünür. Bilinmeyen bir kökeni etiketlemek,
    /// uydurmanın kibar hâlidir.
    static func etiketGorunur(_ iz: KazanimIzi, _ etiket: String?) -> Bool {
        guard iz.rozetBasar, let etiket else { return false }
        return !etiket.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Envanterden RAFI kurar. Kazanılmamış hiçbir satır rafa DÜŞMEZ —
    /// para envanterdeki ADEDİ artırır, KANITI değil.
    static func raf(_ items: [UserItem]) -> [SicilHatti: [SicilSatiri]] {
        var kova: [SicilHatti: [SicilSatiri]] = [:]
        for hat in SicilHatti.allCases { kova[hat] = [] }

        for item in items {
            let iz = KazanimIzi.coz(item.acquisition)
            guard iz.rozetBasar else { continue }
            guard let hat = SicilHatti.allCases.first(where: { $0.iz == iz }) else { continue }
            kova[hat]?.append(
                SicilSatiri(
                    id: item.id,
                    ad: item.displayName,
                    hat: hat,
                    kaynakEtiketi: etiketGorunur(iz, item.sourceLabel) ? item.sourceLabel : nil,
                    yazildi: tarihMetni(item.createdAt),
                    yaldizli: item.isGilded,
                    zincirSayaci: item.masteryCount ?? 0
                )
            )
        }
        return kova
    }

    /// Tarih BİR KEZ biçimlenir (raf kurulurken), her karede değil.
    static func tarihMetni(_ ham: String?) -> String? {
        guard let ham else { return nil }
        let giris = ISO8601DateFormatter()
        giris.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let cozulen = giris.date(from: ham) ?? ISO8601DateFormatter().date(from: ham)
        guard let cozulen else { return nil }
        let cikis = DateFormatter()
        cikis.dateStyle = .medium
        cikis.timeStyle = .none
        return cikis.string(from: cozulen)
    }
}

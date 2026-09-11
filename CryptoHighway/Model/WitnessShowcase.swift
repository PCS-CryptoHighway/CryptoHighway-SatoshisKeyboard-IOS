//
//  WitnessShowcase.swift
//  CryptoHighway
//
//  THE WITNESS — vitrine SEYİRCİ (F21.6 · yeni sistem, LFA'nın ETRAFINDA).
//  Sunucu ucu: `GET /showcases/:username`
//  (CryptoHighwayServer · src/features/showcase/seyirci/seyirci.cevap.ts →
//  `SeyirciZarfi`). Bu dosya o zarfın İSTEMCİ AYNASIDIR — ve aynanın
//  çerçevesi sunucununkinden GENİŞ değil, AYNIDIR.
//
//  ═══ BEYAZ LİSTE İSTEMCİDE DE GEÇERLİ ═══════════════════════════════════
//  Aşağıdaki tipler sunucunun İZİNLİ alanlarının birebir listesidir
//  (`ZARF_IZINLI_ALANLAR` · `OYUNCU_IZINLI_ALANLAR` · `RELIC_IZINLI_ALANLAR`).
//  Envanter miktarı · ham iç anahtar (id / itemId / userId) · bakiye ·
//  e-posta BURADA DA YOKTUR. Sunucu bir gün yanlışlıkla bir alan sızdırsa
//  bile istemci onu decode ETMEZ: `Decodable` tanımadığı anahtarı düşürür.
//  Bir izleyicinin SAYABİLECEĞİ hiçbir şey bu modele giremez.
//  Nöbet: tools/numbers/vitrin_seyirci_guard.py (Y3).
//
//  ═══ TON İSTEMCİDE SEÇİLMEZ ═════════════════════════════════════════════
//  `tone` sunucudan gelir ("brandGold" | "brandMuted") ve `kazanim.ts`
//  sözlüğünden türer. İstemci "bu kazanıldı mı" sorusunu YENİDEN SORMAZ —
//  kural iki yerde durursa yanlış taraf sessizce kayar (ikiz ekran).
//  Kazanılan ile satın alınan AYNI görsel dili konuşamaz; o ayrımı yapan
//  sözlük sunucudadır, burada yalnız TAŞINIR.
//
import Foundation

/// `{ data: SeyirciZarfi }` — sunucu `res.json({ data })` ile sarar.
struct WitnessResponse: Decodable {
    let data: WitnessEnvelope
}

struct WitnessEnvelope: Decodable {
    /// "WITNESSED" | "UNWITNESSED" — kapalı vitrin 404 DEĞİL, bir durumdur.
    let state: String
    let witnessed: Bool
    /// İzleyen kişi vitrinin SAHİBİ mi — sahibe gerçeği söyleyen zarf farklıdır.
    let viewerIsOwner: Bool
    /// Vitrin NİYE açık: hangi tahtada kaçıncı. Kapalıysa nil (kapı gizli değil).
    let standing: WitnessStanding?
    let player: WitnessPlayer
    let title: WitnessLine?
    let lines: [WitnessLine]
    let relics: [WitnessRelic]
    let copy: WitnessCopy
}

struct WitnessStanding: Decodable {
    /// DAILY | WEEKLY | MONTHLY — canlı dönemler; ALL_TIME kasıtlı yok.
    let periodType: String
    let rank: Int
}

/// Oyuncu bloğu — `OYUNCU_IZINLI_ALANLAR`: avatarUrl · name · username. Başka
/// hiçbir şey: e-posta yok, iç anahtar yok, bakiye yok.
struct WitnessPlayer: Decodable {
    let username: String
    let name: String?
    let avatarUrl: String
}

/// Kimlik hattı — `earned` ve `tone` SUNUCUNUN hükmüdür (`unvanHesapla`).
struct WitnessLine: Decodable {
    let title: String
    let earned: Bool
    let tone: String
}

/// Köken mührü — yalnız KAZANILMIŞ izde gelir; satın alınan sessiz kalır (nil).
struct WitnessSeal: Decodable {
    let code: String
    let en: String
    let tr: String
}

/// Yaldız — kökenden BAĞIMSIZ ayrı kanal (25 zincir, takılıyken).
struct WitnessGild: Decodable {
    let en: String
    let tr: String
    let tone: String
}

/// `RELIC_IZINLI_ALANLAR` birebir: gild · imageUrl · level · name · seal · tone.
struct WitnessRelic: Decodable {
    let name: String
    let imageUrl: String
    let level: Int
    let tone: String
    let seal: WitnessSeal?
    let gild: WitnessGild?
}

/// Dil çifti — damga (`tr == nil`) EN kalır, çevrilmez.
struct WitnessText: Decodable {
    let en: String
    let tr: String?
}

struct WitnessCopy: Decodable {
    let heading: WitnessText
    let body: WitnessText
    let mantra: WitnessText
    let legend: WitnessText
}

/// Tek modal yuvası için hedef. Çapa `username`dir — ham `userId` taşınmaz;
/// sunucu şeması onu ne ister ne kabul eder (`seyirci.schema.ts`).
struct WitnessTarget: Identifiable, Equatable {
    let username: String
    var id: String { "witness-\(username.lowercased())" }
}

/// Sunucu dil çiftinden ekran metni. Damga EN kalır: `tr` nil ise EN döner.
enum WitnessMetin {
    static func sec(_ cift: WitnessText) -> String {
        guard AppLocale.code == "tr", let tr = cift.tr, !tr.isEmpty else { return cift.en }
        return tr
    }

    static func sec(en: String, tr: String) -> String {
        (AppLocale.code == "tr" && !tr.isEmpty) ? tr : en
    }
}

//
//  SKKesimKayitlariServisi.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS — kesim kayıtları (tur 19)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `GET /sk/cutoff/history` (Server `sk-kesim/kesim.service.ts › kesimGecmisi`):
//  oyuncunun kendi kesim kayıtları, yeni → eski, ilk sayfa (sunucunun
//  varsayılanı 20). Web aynı ucu iki yerde okur: tablonun "· WINNER RECORDS
//  OPEN AFTER EACH CUTOFF" satırı (son kayıt varsa) ve CUTOFF REWARDS kartı.
//
//  ═══ SAYI YALNIZ SUNUCUDAN ════════════════════════════════════════════════
//  Toplamlar sayfadaki kayıtların `totalKeyUnits` · `h2o` · `goldPaid`
//  alanlarından (web `Profile.tsx` ile aynı). Sunucunun `summary` alanı
//  okunmaz (Server Blok 105'ten beri `Accept-Language` dilinde, KARAR 79);
//  satır aynı kaydın sayılarından seçili dille kurulur (KARAR 52 h). KEYS
//  keyUnits, `SKKeysBicim` 4 hane = Server `keysMetni` (KARAR 52 i · 79).
//  Nöbet: `tools/numbers/sk_kesim_kayitlari_guard.py`.
//
//  ═══ HÂLLER ═══════════════════════════════════════════════════════════════
//  404 = modül bayrağı kapalı; çözülemeyen 200 = cevap okunamadı (offline
//  DEĞİL); gerisi OFFLINE. Sıfır kayıt `.kayitlar` içinde boş liste.
//

import SwiftUI

// MARK: - DTO (Server `KesimKaydiDto`)

/// Kaydın kulvar satırı (`lines[]`). Sıra yoksa `rank` nil.
struct SKKesimSatiriDTO: Decodable, Equatable {
    let lane: String
    let label: String
    let rank: Int?
}

struct SKKesimKaydiDTO: Decodable, Equatable, Identifiable {
    let windowStart: String
    let cutoffAt: String
    let lines: [SKKesimSatiriDTO]
    /// keyUnits, sunucu BigInt'i metin olarak yollar.
    let totalKeyUnits: String
    let h2o: Double
    /// Oyuncuya verilen gold (tam sayı; kuralın ondalığı `goldQty` değil).
    let goldPaid: Int
    var id: String { windowStart }

    var keyUnits: Int { Int(totalKeyUnits) ?? 0 }
}

struct SKKesimGecmisiDTO: Decodable, Equatable {
    let records: [SKKesimKaydiDTO]
    let nextCursor: String?
}

// MARK: - Özet (web `Profile.tsx` toplamları)

struct SKKesimOzeti: Equatable {
    let keyUnits: Int
    let h2o: Double
    let gold: Int
    /// En iyi sıra: sırası olan satırlar içinde en küçük rank.
    let enIyi: SKKesimSatiriDTO?

    init(_ kayitlar: [SKKesimKaydiDTO]) {
        keyUnits = kayitlar.reduce(0) { $0 + $1.keyUnits }
        h2o = kayitlar.reduce(0) { $0 + $1.h2o }
        gold = kayitlar.reduce(0) { $0 + $1.goldPaid }
        enIyi = kayitlar.flatMap(\.lines).filter { $0.rank != nil }.min { ($0.rank ?? 0) < ($1.rank ?? 0) }
    }
}

enum SKKesimMetni {
    /// Kaydın tek satırı: `+120.4800 KEYS · +24.10 H2O · +12 gold`; ödül
    /// yoksa "ödüllü ilk 100'de sıran yok".
    static func satir(_ k: SKKesimKaydiDTO, dil: SKParaDili) -> String {
        var parcalar: [String] = []
        if k.keyUnits > 0 { parcalar.append("+" + SKKeysBicim.metin(k.keyUnits, dil: dil)) }
        if k.h2o > 0 { parcalar.append(AppLocale.t("sk.kesimKayit.h2oArti", SKSayi.sayi(k.h2o, hane: 2, dil: dil))) }
        if k.goldPaid > 0 { parcalar.append(AppLocale.t("sk.kesimKayit.goldArti", SKSayi.sayi(Double(k.goldPaid), hane: 0, dil: dil))) }
        guard !parcalar.isEmpty else {
            return AppLocale.t("sk.kesimKayit.odulYok", value: "No rank in a paid top 100 this time.")
        }
        return parcalar.joined(separator: " · ")
    }

    /// Kulvar adı (web `fx:cutoff.lane.<lane>`); bilinmeyen kimlik → sunucunun `label`ı.
    static func kulvar(_ s: SKKesimSatiriDTO) -> String {
        guard let anahtar = kulvarAnahtari[s.lane] else { return s.label }
        return AppLocale.t(anahtar, value: s.label)
    }

    /// Server `KULVARLAR` + dönem kulvarları (13; web `fx.json` `cutoff.lane.*`).
    private static let kulvarAnahtari: [String: String] = [
        "tradeAvg": "sk.kesimKayit.kulvar.tradeAvg",
        "account": "sk.kesimKayit.kulvar.account",
        "team": "sk.kesimKayit.kulvar.team",
        "play": "sk.kesimKayit.kulvar.play",
        "arcade": "sk.kesimKayit.kulvar.arcade",
        "manip": "sk.kesimKayit.kulvar.manip",
        "lfa": "sk.kesimKayit.kulvar.lfa",
        "mergeFall": "sk.kesimKayit.kulvar.mergeFall",
        "arena": "sk.kesimKayit.kulvar.arena",
        "weeklyTradeAvg": "sk.kesimKayit.kulvar.weeklyTradeAvg",
        "weeklyAccount": "sk.kesimKayit.kulvar.weeklyAccount",
        "monthlyTradeAvg": "sk.kesimKayit.kulvar.monthlyTradeAvg",
        "monthlyAccount": "sk.kesimKayit.kulvar.monthlyAccount",
    ]

    /// Kesim günü `YYYY-MM-DD` (UTC; web/M0 ile aynı, dil bağımsız).
    static func gun(_ iso: String) -> String { String(iso.prefix(10)) }
}

// MARK: - Hâl

enum SKKesimKayitHali: Equatable {
    case soruluyor
    case offline
    /// 404 — `SK_CUTOFF_ENABLED` kapalı.
    case kapali
    /// 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED` — sunucu
    /// cevap verdi, önce hesap bağlanmalı (Blok 210; OFFLINE değil).
    case hesap
    /// Tanınmayan 4xx — sunucu cevap verdi, isteği kabul etmedi (KARAR 97; satır `SKM3KokDurumu.istekReddi`).
    case istekReddi
    /// 429 — sunucu sınırladı, istek işlenmedi (satır `SKM3KokDurumu.sinirli`, kapılı).
    case sinirli
    /// Sunucu cevap verdi ama şekil çözülemedi.
    case okunamadi
    case kayitlar([SKKesimKaydiDTO])

    var metin: String? {
        switch self {
        case .soruluyor: return AppLocale.t("sk.m3.durum.soruluyor", value: "CONNECTING…")
        case .offline: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")
        case .kapali: return AppLocale.t("sk.m3.durum.kapali", value: "NOT OPEN ON THIS SERVER")
        case .hesap: return SKM3KokDurumu.hesap.metin
        case .istekReddi: return SKM3KokDurumu.istekReddi.metin
        case .sinirli: return SKM3KokDurumu.sinirli.metin
        case .okunamadi: return AppLocale.t("sk.boards.okunamadi", value: "THE SERVER'S ANSWER COULDN'T BE READ")
        case .kayitlar: return nil
        }
    }

    /// Tablonun WINNER RECORDS satırı için: en az bir kesim kaydı var mı.
    var sonKayitVar: Bool {
        if case .kayitlar(let k) = self { return !k.isEmpty }
        return false
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKKesimKayitlariServisi {
    private(set) var hal: SKKesimKayitHali = .soruluyor
    @ObservationIgnored private let client = APIClient()

    func yukle() async {
        guard SKM3Istemci.istenebilir else { hal = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        let yeni: SKKesimKayitHali
        do {
            let d: SKKesimGecmisiDTO = try await SKM3Istemci.al("/sk/cutoff/history", client: client)
            yeni = .kayitlar(d.records)
        } catch {
            yeni = Self.sinifla(error)
        }
        hal = yeni
    }

    /// Saf, sınanabilir.
    static func sinifla(_ e: Error) -> SKKesimKayitHali {
        if case APIError.server(let status, _) = e, status == 404 { return .kapali }
        if SKM3KokSiniflama.hesapIster(e) { return .hesap }
        if case APIError.decoding = e { return .okunamadi }
        if case APIError.server(let status, _) = e, status == 429 { return .sinirli }
        // Tanınmayan 4xx (404 · hesap kodları · 429 yukarıda): OFFLINE yalan (KARAR 97; 4xx-satiri-3).
        if case APIError.server(let status, _) = e, (400...499).contains(status) { return .istekReddi }
        return .offline
    }
}
